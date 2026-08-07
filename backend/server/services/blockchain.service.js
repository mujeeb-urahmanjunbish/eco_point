// blockchain service
const { ethers } = require("ethers");
const fs = require("fs");
const path = require("path");
const config = require("../config/blockchain");

let provider = null;
let wallet = null;

try {
  provider = new ethers.JsonRpcProvider(config.polygonRpc);
  if (config.privateKey) {
    wallet = new ethers.Wallet(config.privateKey, provider);
  }
} catch (e) {
  console.warn("Blockchain init failed:", e.message);
}

let abi = null;
const artifactsPath = path.join(__dirname, "..", "..", "artifacts", "contracts", "EcoPoints.sol", "EcoPoints.json");
if (fs.existsSync(artifactsPath)) {
  try {
    const raw = fs.readFileSync(artifactsPath);
    const parsed = JSON.parse(raw);
    abi = parsed.abi;
  } catch (e) {
    console.error("Failed to load ABI:", e.message);
  }
}

function getContract() {
  const addr = config.contractAddress;
  if (!addr || !abi || !wallet) return null;
  return new ethers.Contract(addr, abi, wallet);
}

// Log points addition on chain (Admin action)
async function logAddPointsOnChain(userAddr, amount) {
  const c = getContract();
  if (!c) throw new Error("Contract not initialized or wallet missing");
  const tx = await c.addPoints(userAddr, amount);
  console.log("Tx sent:", tx.hash);
  const rcpt = await tx.wait();
  return rcpt.hash; // ethers v6 use hash, v5 transactionHash
}

// Log redemption on chain
async function logRedeemOnChain(userAddr, amount) {
  const c = getContract();
  if (!c) throw new Error("Contract not initialized");
  const tx = await c.redeemPoints(userAddr, amount);
  const rcpt = await tx.wait();
  return rcpt.hash;
}

// Just verify a tx exists
async function verifyTx(txHash) {
  if (!provider) return null;
  return await provider.getTransactionReceipt(txHash);
}

// As per requirement: logReward(userId, points, txHash)
// This sounds like recording it in our DB, but the service is "blockchain".
// Maybe the requirement means "record ON blockchain"?
// If the input contains txHash, maybe it's "log that a reward happened with this txHash".
// I will assume the intention is to interact with the contract.
async function distributeRewardOnChain(walletAddress, points) {
  return await logAddPointsOnChain(walletAddress, points);
}

module.exports = { 
  getContract, 
  logAddPointsOnChain, 
  logRedeemOnChain, 
  verifyTx, 
  provider, 
  wallet,
  distributeRewardOnChain 
};
