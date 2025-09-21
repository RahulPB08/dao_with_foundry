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
    --broadcast

echo "script ran"
forge script script/Propose.s.sol:ProposeBoxChange --rpc-url http://127.0.0.1:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --broadcast -vvvv

cast rpc evm_mine
cast rpc evm_mine

echo "✅ All contracts deployed successfully!"
