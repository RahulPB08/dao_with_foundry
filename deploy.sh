#!/bin/bash

# ===============================
# Deployment script for DAO contracts
# ===============================

RPC_URL="http://127.0.0.1:8545"
PRIVATE_KEY="0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80"

echo "🚀 Deploying Governance Token..."
forge script script/deploy/01-deploy-governor-token.s.sol:deployGovernanceToken \
    --rpc-url $RPC_URL \
    --private-key $PRIVATE_KEY \
    --broadcast

echo "⏳ Deploying TimeLock..."
forge script script/deploy/02-deploy-time-lock.s.sol:deployTimeLock \
    --rpc-url $RPC_URL \
    --private-key $PRIVATE_KEY \
    --broadcast

echo "⚖️ Deploying Governor Contract..."
forge script script/deploy/03-deploy-governor-contract.s.sol:DeployGovernor \
    --rpc-url $RPC_URL \
    --private-key $PRIVATE_KEY \
    --broadcast

echo "🔧 Setting up Governance Roles..."
forge script script/deploy/04-setup-governance-contracts.s.sol:SetupRoles \
    --rpc-url $RPC_URL \
    --private-key $PRIVATE_KEY \
    --broadcast

echo "📦 Deploying Box Contract..."
forge script script/deploy/05-deploy-box.s.sol:DeployBoxScript \
    --rpc-url $RPC_URL \
    --private-key $PRIVATE_KEY \
    --broadcast -vv

echo "script ran"

# Run propose script and capture all output
PROPOSAL_OUTPUT=$(forge script script/Propose.s.sol:ProposeBoxChange \
  --rpc-url $RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast -vvv)

# Strip ANSI codes and extract the returned proposal ID
PROPOSAL_ID=$(echo "$PROPOSAL_OUTPUT" | sed -E 's/\x1b\[[0-9;]*m//g' | grep -A1 "== Return ==" | tail -n1 | awk '{print $3}')

echo "✅ Proposal created with ID: $PROPOSAL_ID"
if [ -z "$PROPOSAL_ID" ]; then
    echo "❌ Failed to extract proposal ID"
    exit 1
fi


# Mine enough blocks for voting to start
echo "⛏️ Mining blocks for voting period..."
cast rpc evm_mine
cast rpc evm_mine

# Vote on the proposal using the captured proposal ID
echo "🗳️ Voting on proposal..."
forge script script/Vote.s.sol:VoteProposal \
  --rpc-url $RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast \
  --sig "run(uint256)" \
  $PROPOSAL_ID \
  -vvvv

  echo "⛏️ Mining blocks for voting period..."
cast rpc evm_mine
cast rpc evm_mine
cast rpc evm_mine
cast rpc evm_mine
cast rpc evm_mine
cast rpc evm_mine

echo "📋 Queueing proposal..."
forge script script/queue.s.sol:Queue \
  --rpc-url $RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast \

echo "⚡ Executing proposal..."
forge script script/execute.s.sol:execute \
  --rpc-url $RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast \

echo "✅ All contracts deployed and proposal executed successfully!"
