// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "../contracts/SealedFairLaunch.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
    function envUint(string calldata) external returns (uint256);
}

/// BSC TESTNET ONLY (chain 97). Never run against mainnet without Sanctus' word.
/// Usage:
///   forge script script/Deploy.s.sol --rpc-url https://data-seed-prebsc-1-s1.bnbchain.org:8545 \
///     --broadcast --private-key $TESTNET_KEY   (testnet key only, never paste in chat)
contract Deploy {
    Vm constant vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);

    function run() external {
        require(block.chainid == 97, "BSC testnet only");
        vm.startBroadcast();
        MockERC20 token = new MockERC20(1_000_000);
        SealedFairLaunch launch = new SealedFairLaunch(
            address(token),
            100_000,         // token units for sale
            0.00001 ether,   // price per token unit -> raise target = 1 tBNB
            0.01 ether,      // min bid
            0.6 ether,       // anti-whale cap
            1 days, 1 days, 1000
        );
        token.approve(address(launch), 100_000);
        launch.depositTokens();
        vm.stopBroadcast();
    }
}
