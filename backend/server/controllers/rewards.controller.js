// rewards controller
const Reward = require("../models/Rewards");
const User = require("../models/User");
const Tx = require("../models/ScanHistory");
const { success, error } = require("../utils/response");
const blockchainService = require("../services/blockchain.service");

// list rewards
async function listRewards(req, res) {
  try {
    const items = await Reward.find().sort({ pointsRequired: 1 });
    return success(res, { rewards: items });
  } catch (err) {
    return error(res, "Server error", 500);
  }
}

// claim reward
async function claimReward(req, res) {
  try {
    const { rewardId } = req.body;
    const user = req.user;
    const reward = await Reward.findById(rewardId);
    if (!reward) return error(res, "Reward not found", 404);
    if (user.points < reward.pointsRequired) return error(res, "Not enough points", 400);

    user.points -= reward.pointsRequired;
    await user.save();

    const tx = new Tx({ user: user._id, amount: reward.pointsRequired, source: "reward_claim" });
    
    // Log redemption on chain
    try {
       const userAddr = user.walletAddress || user._id.toString();
       // Note: userAddr must be a valid address for ethers, using _id might fail if not hex. 
       // Ideally we should have a real address. For now, we try/catch.
       if (user.walletAddress) {
          tx.txHash = await blockchainService.logRedeemOnChain(user.walletAddress, reward.pointsRequired);
       }
    } catch (e) {
       console.error("Blockchain error:", e.message);
    }
    
    await tx.save();

    return success(res, { points: user.points, txHash: tx.txHash });
  } catch (err) {
    console.error(err);
    return error(res, "Server error", 500);
  }
}

// Add reward (Admin or QR scan)
async function addReward(req, res) {
  try {
    const { userId, points, source } = req.body;

    // If a userId is provided, treat as admin/manual grant and require admin role
    if (userId) {
      if (!req.user || !req.user.roles || !req.user.roles.includes('admin')) {
        return error(res, "Admin only", 403);
      }

      const user = await User.findById(userId);
      if (!user) return error(res, "User not found", 404);

      const amount = Number(points);
      if (!amount) return error(res, "Missing or invalid points", 400);

      user.points += amount;
      await user.save();

      const tx = new Tx({ user: user._id, amount, source: source || "admin_reward" });
      try {
        if (user.walletAddress) {
          tx.txHash = await blockchainService.logAddPointsOnChain(user.walletAddress, amount);
        }
      } catch (e) {
        console.error("Blockchain logging failed:", e.message);
      }
      await tx.save();

      return res.status(200).json({ success: true, pointsAdded: amount, totalPoints: user.points, txHash: tx.txHash || null });
    }

    // No userId: treat as QR scan adding points to the authenticated user
    if (!req.user) return error(res, "Not authenticated", 401);

    // Default fixed points for QR scan if not provided
    const amount = Number(points || 10);

    // Log the scan (simple logs required by spec)
    console.log('QR scanned');

    const user = await User.findById(req.user._id);
    if (!user) return error(res, "User not found", 404);

    user.points += amount;
    await user.save();

    const tx = new Tx({ user: user._id, amount, source: source || 'qr_scan' });
    await tx.save();

    console.log(`Points added: ${amount}`);
    console.log(`User updated: ${user._id}`);

    return res.status(200).json({ success: true, pointsAdded: amount, totalPoints: user.points });
  } catch (err) {
    console.error("Add Reward Error:", err);
    return error(res, "Server error", 500);
  }
}

module.exports = { listRewards, claimReward, addReward };
