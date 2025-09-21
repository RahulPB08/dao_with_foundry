// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script, console} from "forge-std/Script.sol";
import {DevOpsTools} from "../../lib/foundry-devops/src/DevOpsTools.sol";
import {GovernorContract} from "../../src/governance_standard/GovernorContract.sol";
import {Box} from "../../src/Box.sol";
import {Vm} from "forge-std/Vm.sol";

contract ProposeBoxChange is Script {
    uint8 constant VOTE_FOR = 1;
    string constant REASON = "I lika do da cha cha";
    uint256 constant NEW_STORE_VALUE = 24; // replace with your value
    string constant PROPOSAL_DESCRIPTION =
        "Proposal #1: Store new value in Box";
    string constant FUNC = "store"; // the function to call in Box
    uint256 constant VOTING_DELAY = 1; // blocks to wait before voting starts
    uint256 constant VOTING_PERIOD = 5;
    address[] targetAddresses;
    uint256[] values;
    bytes[] calldatas;

    event myEvent(uint256 indexed one, uint256 indexed two);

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

        console.log("Proposing function call to Box contract...");

        // Encode function call
        bytes memory encodedFunctionCall = abi.encodeWithSignature(
            "store(uint256)",
            NEW_STORE_VALUE
        );

        targetAddresses.push(address(box));
        values.push(0);
        calldatas.push(encodedFunctionCall);

        // Submit proposal
        uint256 proposalId = governor.propose(
            targetAddresses,
            values,
            calldatas,
            PROPOSAL_DESCRIPTION
        );

        uint256 voteStart = governor.proposalSnapshot(proposalId);
        uint256 voteEnd = governor.proposalDeadline(proposalId);

        GovernorContract.ProposalState stateEnum = governor.state(proposalId);
        uint256 proposalState = uint256(stateEnum);

        uint256 proposalSnapshot = governor.proposalSnapshot(proposalId);
        uint256 proposalDeadline = governor.proposalDeadline(proposalId);

        vm.stopBroadcast();
    }
}
//88981403473477056966426876584031694823708616827395945882431255320850588973213
