// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script, console} from "forge-std/Script.sol";
import {DevOpsTools} from "../../lib/foundry-devops/src/DevOpsTools.sol";
import {Box} from "../../src/Box.sol";
import {TimeLock} from "../../src/governance_standard/TimeLock.sol";

contract DeployBoxScript is Script {
    function run() external {
        // Replace with your deployer private key
        uint256 deployerPrivateKey = 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80;

        vm.startBroadcast(deployerPrivateKey);

        console.log("----------------------------------------------------");
        console.log("Deploying Box contract...");

        // Deploy Box
        Box box = new Box();
        console.log("Box deployed at:", address(box));

        // Get the most recent TimeLock deployment
        TimeLock timeLock = TimeLock(
            payable(
                DevOpsTools.get_most_recent_deployment("TimeLock", block.chainid)
            )
        );

        console.log("Transferring ownership of Box to TimeLock at:", address(timeLock));
        box.transferOwnership(address(timeLock));

        console.log("Ownership transfer complete!");
        vm.stopBroadcast();
    }
}
