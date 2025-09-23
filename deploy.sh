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
# Propose Box change and get proposalId
# Propose Box change and get proposalId reliably
forge script script/Propose.s.sol:ProposeBoxChange \
  --rpc-url $RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast 



# Mine enough blocks for voting to start
cast rpc evm_mine
cast rpc evm_mine

# Vote on the proposal
# forge script script/Vote.s.sol:VoteProposal \
#   --rpc-url $RPC_URL \
#   --private-key $PRIVATE_KEY \
#   --broadcast \
#   --sig "run(uint256)" \
#   $PROPOSAL_ID \
#   -vvvv

# cast send   --from proxyaddresss   0x1613beB3B2C4f22Ee086B2b38C1476A3cE7f78E8   "transferOwnership(address)"   TIMELOCK_ADDRESS   --rpc-url http://localhost:8545   --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

# forge script script/execute.s.sol:execute --rpc-url http://127.0.0.1:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --broadcast     -vvvv

# forge script script/queue.s.sol:Queue --rpc-url http://127.0.0.1:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --broadcast 


echo "✅ All contracts deployed successfully!"
