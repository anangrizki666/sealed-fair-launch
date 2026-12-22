// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "../contracts/SealedFairLaunch.sol";

interface Vm {
    function warp(uint256) external;
    function prank(address) external;
    function deal(address, uint256) external;
    function expectRevert() external;
}

/// Dependency-free Foundry tests (no forge-std needed).
contract SealedFairLaunchTest {
    Vm constant vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);
    address creator = address(0xC0FFEE);
    address alice = address(0xA11CE);
    address bob = address(0xB0B);
    address whale = address(0xBEEF);

    MockERC20 token;
    SealedFairLaunch launch;
    // 1000 tokens (18dp scaled down: use whole units), price 0.001 BNB/token-unit
    uint256 constant SALE = 1000;
    uint256 constant PRICE = 0.001 ether; // raise target = 1 BNB

    function setUp() public {
        vm.deal(creator, 10 ether);
        vm.deal(alice, 10 ether);
        vm.deal(bob, 10 ether);
        vm.deal(whale, 100 ether);
        vm.prank(creator);
        token = new MockERC20(1_000_000);
        vm.prank(creator);
        token.transfer(address(this), SALE);
        launch = new SealedFairLaunch(
            address(token), SALE, PRICE,
            0.01 ether, 0.6 ether, 1 days, 1 days, 1000
        );
        token.approve(address(launch), SALE);
        launch.depositTokens();
    }

    function _nonce(address a) internal view returns (uint256 n) {
        // read via extcodesize trick not available; use vm cheatcode load? fallback: track manually
        n = _nonces[a];
    }
    mapping(address => uint256) _nonces;

    function _predicted(address deployer, uint256 nonce) internal pure returns (address) {
        // RLP(deployer, nonce) for nonce < 128
        bytes memory rlp;
        if (nonce == 0) {
            rlp = abi.encodePacked(bytes1(0xd6), bytes1(0x94), deployer, bytes1(0x80));
        } else if (nonce < 128) {
            rlp = abi.encodePacked(bytes1(0xd6), bytes1(0x94), deployer, bytes1(uint8(nonce)));
        } else {
            revert("nonce");
        }
        return address(uint160(uint256(keccak256(rlp))));
    }

    function _commit(address who, uint256 bid, uint256 deposit, bytes32 salt) internal {
        bytes32 c = launch.commitmentFor(who, bid, salt);
        vm.prank(who);
        launch.commit{value: deposit}(c);
    }

    function testProRataAndRefund() public {
        // Alice 0.6 (at cap), Bob 0.6 -> total 1.2 > target 1.0, pro-rata 500 each, spend 0.5
        _commit(alice, 0.6 ether, 0.8 ether, bytes32("a")); // over-deposit blurs size
        _commit(bob, 0.6 ether, 0.6 ether, bytes32("b"));
        vm.warp(block.timestamp + 1 days);
        uint256 aliceBefore = alice.balance;
        vm.prank(alice);
        launch.reveal(0.6 ether, bytes32("a"));
        require(alice.balance == aliceBefore + 0.2 ether, "excess refund");
        vm.prank(bob);
        launch.reveal(0.6 ether, bytes32("b"));
        vm.warp(block.timestamp + 1 days);
        launch.finalize();
        require(launch.allocationOf(alice) == 500, "alice alloc");
        require(launch.allocationOf(bob) == 500, "bob alloc");
        uint256 bobBefore = bob.balance;
        vm.prank(bob);
        launch.claim();
        require(token.balanceOf(bob) == 500, "bob tokens");
        require(bob.balance == bobBefore + 0.1 ether, "bob refund unfilled");
    }

    function testAntiWhaleCap() public {
        _commit(whale, 5 ether, 5 ether, bytes32("w"));
        vm.warp(block.timestamp + 1 days);
        uint256 before = whale.balance;
        vm.prank(whale);
        launch.reveal(5 ether, bytes32("w"));
        require(whale.balance == before + 4.4 ether, "capped excess refunded");
        (, , uint256 revealed, ) = launch.bids(whale);
        require(revealed == 0.6 ether, "cap enforced");
    }

    function testBadRevealAndDoubleCommit() public {
        _commit(alice, 0.5 ether, 0.5 ether, bytes32("a"));
        vm.prank(alice);
        vm.expectRevert();
        launch.commit{value: 0.5 ether}(bytes32("x"));
        vm.warp(block.timestamp + 1 days);
        vm.prank(alice);
        vm.expectRevert();
        launch.reveal(0.5 ether, bytes32("wrong"));
    }

    function testNonRevealPenalty() public {
        _commit(alice, 0.5 ether, 0.5 ether, bytes32("a"));
        vm.warp(block.timestamp + 2 days);
        launch.finalize();
        uint256 before = alice.balance;
        vm.prank(alice);
        launch.claim();
        require(alice.balance == before + 0.45 ether, "90% refunded, 10% penalty");
    }

    function testUndersubscribedCreatorWithdraw() public {
        _commit(alice, 0.5 ether, 0.5 ether, bytes32("a"));
        vm.warp(block.timestamp + 2 days);
        // reveal window missed if warp 2 days from start? commit 1d + reveal 1d = exactly end; reveal first
        launch.finalize();
        uint256 before = address(this).balance;
        launch.creatorWithdraw();
        require(token.balanceOf(address(this)) == SALE, "unsold returned (no reveals)");
        require(address(this).balance == before, "no proceeds");
    }

    receive() external payable {}
}
