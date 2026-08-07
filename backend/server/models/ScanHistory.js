// scan history model
const mongoose = require("mongoose");

const ScanSchema = new mongoose.Schema({
  user: { type: mongoose.Schema.Types.ObjectId, ref: "User" },
  qrId: { type: String },
  amount: { type: Number },
  source: { type: String },
  txHash: { type: String },
  createdAt: { type: Date, default: Date.now }
});

module.exports = mongoose.model("ScanHistory", ScanSchema);
