const Device = require("../models/Device");
const RecycleEvent = require("../models/RecycleEvent");
const User = require("../models/User");
const Tx = require("../models/ScanHistory");
const blockchainService = require("../services/blockchain.service");

async function receiveRecycleEvent(req, res) {
  try {
    const { deviceId, materialType, weight } = req.body;
    const user = req.user; // From auth middleware

    if (!deviceId || !materialType || !weight) {
      return res.status(400).json({ error: "Missing required fields: deviceId, materialType, weight" });
    }

    // Check if device exists
    let device = await Device.findOne({ deviceId });
    if (!device) {
      device = await Device.create({ deviceId, location: "Unknown" });
    }

    // Calculate points
    let points = 0;
    const weightNum = parseFloat(weight);
    
    if (isNaN(weightNum) || weightNum <= 0) {
      return res.status(400).json({ error: "Invalid weight" });
    }

    switch (materialType.toLowerCase()) {
      case 'plastic':
        points = weightNum * 10;
        break;
      case 'glass':
        points = weightNum * 5;
        break;
      case 'metal':
      case 'aluminum':
        points = weightNum * 15;
        break;
      case 'paper':
        points = weightNum * 2;
        break;
      default:
        points = weightNum * 1;
    }

    points = Math.round(points);

    const event = await RecycleEvent.create({
      deviceId,
      materialType,
      weight: weightNum,
      pointsCalculated: points,
      user: user ? user._id : null
    });

    // Update device last active
    device.lastActive = new Date();
    await device.save();

    // Assign points to user if authenticated
    let txHash = null;
    if (user) {
      user.points += points;
      await user.save();

      const tx = new Tx({ 
        user: user._id, 
        amount: points, 
        source: "recycle_scan",
        metadata: { eventId: event._id, deviceId, materialType } 
      });

      // Log to blockchain
      try {
        if (user.walletAddress) {
          txHash = await blockchainService.logAddPointsOnChain(user.walletAddress, points);
          tx.txHash = txHash;
        }
      } catch (e) {
        console.error("Blockchain error:", e.message);
      }
      await tx.save();
    }

    return res.status(201).json({
      success: true,
      message: "Recycle event recorded",
      data: {
        eventId: event._id,
        points,
        pointsEarned: points, // For frontend compatibility
        txHash
      }
    });

  } catch (err) {
    console.error("IoT Event Error:", err);
    return res.status(500).json({ error: "Internal Server Error" });
  }
}

module.exports = { receiveRecycleEvent };
