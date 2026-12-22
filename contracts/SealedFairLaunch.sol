// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title Sealed Fair Launch
/// @notice Commit–reveal fair launch for Flap-style token launches on BNB Chain.
/// @dev Bids are sealed (hash commitment) during the commit window, so snipers
///      cannot see or front-run other bids and there is no advantage to being
///      first. After reveal, everyone pays the same fixed price and allocation
///      is pro-rata if oversubscribed. A per-wallet cap limits whales.
///      Privacy note: the deposit amount is visible on-chain; bidders may
///      over-deposit (deposit >= bid) and are refunded the difference at
///      reveal, which blurs the exact bid size until reveal. Full amount
///      privacy would need fixed-denomination buckets or ZK — see README.

interface IERC20 {
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

contract SealedFairLaunch {
    enum Phase { Commit, Reveal, Finalized }

    struct Bid {
        bytes32 commitment; // keccak256(abi.encodePacked(bidder, bidAmount, salt))
        uint256 deposit;    // BNB locked at commit (>= bidAmount)
        uint256 revealed;   // bid amount after reveal (0 = not revealed)
        bool claimed;
    }

    address public immutable creator;
    IERC20 public immutable token;
    uint256 public immutable tokensForSale;
    uint256 public immutable priceWeiPerToken; // fixed price, wei per whole token unit (token base units)
    uint256 public immutable minBid;
    uint256 public immutable maxBidPerWallet;  // anti-whale cap
    uint256 public commitEnd; // set when creator funds the launch
    uint256 public revealEnd;
    uint256 public immutable commitDuration;
    uint256 public immutable revealDuration;
    bool public funded;
    uint256 public immutable nonRevealPenaltyBps; // <= 2000 (20%)

    uint256 public totalRevealed;   // sum of revealed bids (capped)
    uint256 public totalFilled;     // BNB actually spent after pro-rata
    bool public finalized;
    bool public creatorWithdrawn;
    uint256 private _lock;

    mapping(address => Bid) public bids;
    address[] public bidders;

    event Committed(address indexed bidder, uint256 deposit);
    event Revealed(address indexed bidder, uint256 bidAmount, uint256 refundedExcess);
    event Finalized(uint256 totalRevealed, uint256 totalFilled);
    event Claimed(address indexed bidder, uint256 tokens, uint256 refund);
    event CreatorWithdrawn(uint256 proceeds, uint256 unsoldTokens);
    event NonRevealerRefunded(address indexed bidder, uint256 refund, uint256 penalty);

    error WrongPhase();
    error AlreadyCommitted();
    error NoCommitment();
    error BadReveal();
    error BidTooSmall();
    error AlreadyClaimed();
    error NotFinalized();
    error TransferFailed();
    error Reentrant();

    modifier nonReentrant() {
        if (_lock == 1) revert Reentrant();
        _lock = 1;
        _;
        _lock = 0;
    }

    /// @param _token ERC20 being launched (already minted, e.g. a Flap token)
    /// @param _tokensForSale amount pulled from creator at construction
    /// @param _priceWeiPerToken wei per token base unit
    /// @param _commitDuration seconds of sealed bidding
    /// @param _revealDuration seconds to reveal after commit closes
    constructor(
        address _token,
        uint256 _tokensForSale,
        uint256 _priceWeiPerToken,
        uint256 _minBid,
        uint256 _maxBidPerWallet,
        uint256 _commitDuration,
        uint256 _revealDuration,
        uint256 _nonRevealPenaltyBps
    ) {
        require(_token != address(0) && _tokensForSale > 0 && _priceWeiPerToken > 0, "bad params");
        require(_maxBidPerWallet >= _minBid && _minBid > 0, "bad caps");
        require(_commitDuration > 0 && _revealDuration > 0, "bad durations");
        require(_nonRevealPenaltyBps <= 2000, "penalty too high");
        creator = msg.sender;
        token = IERC20(_token);
        tokensForSale = _tokensForSale;
        priceWeiPerToken = _priceWeiPerToken;
        minBid = _minBid;
        maxBidPerWallet = _maxBidPerWallet;
        commitDuration = _commitDuration;
        revealDuration = _revealDuration;
        nonRevealPenaltyBps = _nonRevealPenaltyBps;
    }

    /// @notice Creator funds the sale tokens; this starts the commit clock.
    function depositTokens() external {
        require(msg.sender == creator, "only creator");
        if (funded) revert AlreadyCommitted();
        funded = true;
        commitEnd = block.timestamp + commitDuration;
        revealEnd = commitEnd + revealDuration;
        if (!token.transferFrom(msg.sender, address(this), tokensForSale)) revert TransferFailed();
    }

    function phase() public view returns (Phase) {
        if (finalized || block.timestamp >= revealEnd) return Phase.Finalized;
        if (block.timestamp >= commitEnd) return Phase.Reveal;
        return Phase.Commit;
    }

    /// @notice Helper for frontends: build the commitment hash off-chain the same way.
    function commitmentFor(address bidder, uint256 bidAmount, bytes32 salt) public pure returns (bytes32) {
        return keccak256(abi.encodePacked(bidder, bidAmount, salt));
    }

    /// @notice Seal a bid. Send deposit >= bid amount; excess is refunded at reveal.
    function commit(bytes32 commitment) external payable {
        if (!funded || block.timestamp >= commitEnd) revert WrongPhase();
        if (bids[msg.sender].commitment != bytes32(0)) revert AlreadyCommitted();
        if (msg.value < minBid) revert BidTooSmall();
        bids[msg.sender] = Bid(commitment, msg.value, 0, false);
        bidders.push(msg.sender);
        emit Committed(msg.sender, msg.value);
    }

    /// @notice Reveal a sealed bid. Bids above the anti-whale cap are capped, excess refunded.
    function reveal(uint256 bidAmount, bytes32 salt) external nonReentrant {
        if (block.timestamp < commitEnd || block.timestamp >= revealEnd) revert WrongPhase();
        Bid storage b = bids[msg.sender];
        if (b.commitment == bytes32(0)) revert NoCommitment();
        if (b.revealed != 0) revert BadReveal();
        if (commitmentFor(msg.sender, bidAmount, salt) != b.commitment) revert BadReveal();
        if (bidAmount < minBid || bidAmount > b.deposit) revert BadReveal();
        uint256 capped = bidAmount > maxBidPerWallet ? maxBidPerWallet : bidAmount;
        b.revealed = capped;
        totalRevealed += capped;
        uint256 refund = b.deposit - capped;
        b.deposit = capped;
        emit Revealed(msg.sender, capped, refund);
        if (refund > 0) _sendBNB(msg.sender, refund);
    }

    /// @notice Close the launch after the reveal window. Anyone may call.
    function finalize() external {
        if (block.timestamp < revealEnd) revert WrongPhase();
        if (finalized) revert WrongPhase();
        finalized = true;
        uint256 raiseTarget = tokensForSale * priceWeiPerToken;
        totalFilled = totalRevealed > raiseTarget ? raiseTarget : totalRevealed;
        emit Finalized(totalRevealed, totalFilled);
    }

    /// @notice Tokens a revealed bidder receives (pro-rata if oversubscribed).
    function allocationOf(address bidder) public view returns (uint256) {
        uint256 bid = bids[bidder].revealed;
        if (bid == 0 || totalRevealed == 0) return 0;
        uint256 raiseTarget = tokensForSale * priceWeiPerToken;
        if (totalRevealed <= raiseTarget) return bid / priceWeiPerToken;
        return (tokensForSale * bid) / totalRevealed;
    }

    /// @notice BNB a revealed bidder actually spends (rest is refunded on claim).
    function spentOf(address bidder) public view returns (uint256) {
        return allocationOf(bidder) * priceWeiPerToken;
    }

    /// @notice Claim allocated tokens + refund of unfilled BNB. Also handles
    ///         non-revealers: deposit back minus the non-reveal penalty.
    function claim() external nonReentrant {
        if (!finalized) revert NotFinalized();
        Bid storage b = bids[msg.sender];
        if (b.commitment == bytes32(0)) revert NoCommitment();
        if (b.claimed) revert AlreadyClaimed();
        b.claimed = true;
        if (b.revealed == 0) {
            uint256 penalty = (b.deposit * nonRevealPenaltyBps) / 10_000;
            uint256 refundNr = b.deposit - penalty;
            b.deposit = 0;
            if (penalty > 0) _sendBNB(creator, penalty);
            emit NonRevealerRefunded(msg.sender, refundNr, penalty);
            if (refundNr > 0) _sendBNB(msg.sender, refundNr);
            return;
        }
        uint256 tokens = allocationOf(msg.sender);
        uint256 refund = b.revealed - spentOf(msg.sender);
        b.deposit = 0;
        emit Claimed(msg.sender, tokens, refund);
        if (tokens > 0 && !token.transfer(msg.sender, tokens)) revert TransferFailed();
        if (refund > 0) _sendBNB(msg.sender, refund);
    }

    /// @notice Creator collects filled proceeds + unsold tokens after finalize.
    function creatorWithdraw() external nonReentrant {
        if (!finalized) revert NotFinalized();
        require(msg.sender == creator, "only creator");
        if (creatorWithdrawn) revert AlreadyClaimed();
        creatorWithdrawn = true;
        uint256 sold = totalFilled / priceWeiPerToken;
        uint256 unsold = tokensForSale - sold;
        emit CreatorWithdrawn(totalFilled, unsold);
        if (unsold > 0 && !token.transfer(creator, unsold)) revert TransferFailed();
        if (totalFilled > 0) _sendBNB(creator, totalFilled);
    }

    function bidderCount() external view returns (uint256) {
        return bidders.length;
    }

    function _sendBNB(address to, uint256 amount) internal {
        (bool ok, ) = payable(to).call{value: amount}("");
        if (!ok) revert TransferFailed();
    }

    receive() external payable {}
}

/// @notice Minimal ERC20 for testnet demo / tests. Not for production launches.
contract MockERC20 {
    string public name = "Flap Semarang Demo";
    string public symbol = "FLAPSMG-DEMO";
    uint8 public decimals = 18;
    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    constructor(uint256 supply) {
        totalSupply = supply;
        balanceOf[msg.sender] = supply;
        emit Transfer(address(0), msg.sender, supply);
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        _move(msg.sender, to, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        uint256 a = allowance[from][msg.sender];
        require(a >= amount, "allowance");
        if (a != type(uint256).max) allowance[from][msg.sender] = a - amount;
        _move(from, to, amount);
        return true;
    }

    function _move(address from, address to, uint256 amount) internal {
        require(balanceOf[from] >= amount, "balance");
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
    }
}
