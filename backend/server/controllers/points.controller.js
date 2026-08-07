// points controller
const User = require("../models/User");
const Tx = require("../models/ScanHistory");
const qrService = require("../services/qr.service");
const ethService = require("../services/blockchain.service");
const { success, error } = require("../utils/response");
const configKeys = require("../config/keys");

async function addPoints(req, res) {
  try {
    const { userId, amount, source } = req.body;
    const user = await User.findById(userId);
    if (!user) return error(res, "User not found", 404);

    user.points += Number(amount);
    await user.save();

    const tx = new Tx({ user: user._id, qrId: null, amount, source });
    // try logging on chain
    if (ethService.getContract()) {
      const addr = user.walletAddress || user._id.toString().slice(0, 42);
      const txHash = await ethService.logAddPointsOnChain(addr, Number(amount));
      tx.txHash = txHash;
    }
    await tx.save();

    return success(res, { points: user.points, txHash: tx.txHash || null });
  } catch (err) {
    console.error(err);
    return error(res, "Server error", 500);
  }
}

async function redeemPoints(req, res) {
  try {
    const { userId, amount, source } = req.body;
    const user = await User.findById(userId);
    if (!user) return error(res, "User not found", 404);
    if (user.points < Number(amount)) return error(res, "Not enough points", 400);

    user.points -= Number(amount);
    await user.save();

    const tx = new Tx({ user: user._id, qrId: null, amount, source: source || "redeem" });
    if (ethService.getContract()) {
      const addr = user.walletAddress || user._id.toString().slice(0, 42);
      const txHash = await ethService.logRedeemOnChain(addr, Number(amount));
      tx.txHash = txHash;
    }
    await tx.save();

    return success(res, { points: user.points, txHash: tx.txHash || null });
  } catch (err) {
    console.error(err);
    return error(res, "Server error", 500);
  }
}

async function getBalance(req, res) {
  try {
    const { userId } = req.params;
    const user = await User.findById(userId);
    if (!user) return error(res, "User not found", 404);
    return success(res, { points: user.points });
  } catch (err) {
    console.error(err);
    return error(res, "Server error", 500);
  }
}

async function getHistory(req, res) {
  try {
    const userId = req.user._id;
    const history = await Tx.find({ user: userId }).sort({ createdAt: -1 });
    return success(res, { history });
  } catch (err) {
    console.error(err);
    return error(res, "Server error", 500);
  }
}

async function verifyTxEndpoint(req, res) {
  try {
    const { txHash } = req.params;
    const receipt = await ethService.verifyTx(txHash);
    if (!receipt) return error(res, "Transaction not found or provider error", 404);
    return success(res, { receipt });
  } catch (err) {
    console.error(err);
    return error(res, "Server error", 500);
  }
}

// QR handling: generate signed QR payload for user reward
async function generateQr(req, res) {
  try {
    const { userId, amount, source } = req.body;
    if (!userId || !amount) return error(res, "userId and amount required", 400);
    const payload = {
      userId,
      amount,
      source: source || "qr_scan",
      createdAt: Date.now()
    };
    const signed = qrService.generateQr(payload);
    const dataUrl = await qrService.toDataURL(signed);
    return success(res, { payload: signed, dataUrl });
  } catch (err) {
    console.error(err);
    return error(res, "Server error", 500);
  }
}

// QR scan: verify signed payload and award points to user
async function scanQr(req, res) {
  try {
    const { scanned } = req.body; // scanned should be parsed object { payload, signature }
    if (!scanned) return error(res, "scanned payload required", 400);
    const ok = qrService.verifyQr(scanned);
    if (!ok) return error(res, "Invalid QR", 400);

    const payloadObj = JSON.parse(scanned.payload);
    const user = await User.findById(payloadObj.userId);
    if (!user) return error(res, "User not found", 404);

    const amount = Number(payloadObj.amount || 0);
    user.points += amount;
    await user.save();

    const tx = new Tx({ user: user._id, qrId: payloadObj.qrId || null, amount, source: payloadObj.source || "qr_scan" });
    if (ethService.getContract()) {
      const addr = user.walletAddress || user._id.toString().slice(0, 42);
      const txHash = await ethService.logAddPointsOnChain(addr, amount);
      tx.txHash = txHash;
    }
    await tx.save();

    return success(res, { points: user.points, txHash: tx.txHash || null });
  } catch (err) {
    console.error(err);
    return error(res, "Server error", 500);
  }
}

module.exports = { addPoints, redeemPoints, getBalance, getHistory, verifyTxEndpoint, generateQr, scanQr };
