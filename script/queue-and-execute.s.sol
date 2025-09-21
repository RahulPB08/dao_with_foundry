// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script, console} from "forge-std/Script.sol";
import {DevOpsTools} from "../../lib/foundry-devops/src/DevOpsTools.sol";
import {GovernorContract} from "../../src/governance_standard/GovernorContract.sol";
import {Box} from "../../src/Box.sol";
import {Vm} from "forge-std/Vm.sol";
import {TimeLock} from "../../src/governance_standard/TimeLock.sol";

contract QueueAndExecute is Script {
    uint256 constant NEW_STORE_VALUE = 24; // Replace with your value
    string constant FUNC = "store"; // Function to call on Box
     string constant PROPOSAL_DESCRIPTION =
        "Proposal #1: Store new value in Box";
    uint256 constant MIN_DELAY = 3600; // Seconds for timelock delay
    uint256 constant LOCAL_CHAIN_ID = 31337;

    function run() external {
        uint256 deployerPrivateKey = 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80;
        vm.startBroadcast(deployerPrivateKey);

        // Fetch deployed contracts
        GovernorContract governor = GovernorContract(
            payable(
                DevOpsTools.get_most_recent_deployment(
                    "GovernorContract",
                    block.chainid
                )
            )
        );
        Box box = Box(
            payable(
                DevOpsTools.get_most_recent_deployment("Box", block.chainid)
            )
        );
        
    //  console.log("Min Delay:", timelock.getMinDelay());
        // Encode function call
        bytes memory encodedFunctionCall = abi.encodeWithSignature(
            "store(uint256)",
            NEW_STORE_VALUE
        );
        bytes32 descriptionHash = keccak256(bytes(PROPOSAL_DESCRIPTION));

        // console.log("Queueing proposal...");
        governor.queue(
            _toArray(address(box)),
            _toArray(0),
            _toArrayBytes(encodedFunctionCall),
            descriptionHash
        );

        // On local development chain, advance time and blocks
        // if (block.chainid == LOCAL_CHAIN_ID) {
        //     vm.warp(block.timestamp + MIN_DELAY + 1);
        //     vm.roll(block.number + 1);
        //     console.log("Advanced time and block for local chain");
        // }

        // console.log("Executing proposal...");
        governor.execute(
            _toArray(address(box)),
            _toArray(0),
            _toArrayBytes(encodedFunctionCall),
            descriptionHash
        );

        // console.log("Box value after execution:", box.retrieve());

        vm.stopBroadcast();
    }

    // Helper functions to create single-element arrays
    function _toArray(address a) internal pure returns (address[] memory arr) {
        arr = new address[](1);
        arr[0] = a;
    }

    function _toArray(uint256 v) internal pure returns (uint256[] memory arr) {
        arr = new uint256[](1);
        arr[0] = v;
    }

    function _toArrayBytes(
        bytes memory b
    ) internal pure returns (bytes[] memory arr) {
        arr = new bytes[](1);
        arr[0] = b;
    }
}

// 63084453624945727710859176580515596522793234424672590643024718896593418858877
