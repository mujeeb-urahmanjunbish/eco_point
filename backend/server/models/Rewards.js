// rewards model
const mongoose = require("mongoose");

const RewardSchema = new mongoose.Schema({
  title: { type: String },
  description: { type: String },
  pointsRequired: { type: Number },
  imageUrl: { type: String },
  createdAt: { type: Date, default: Date.now }
});

module.exports = mongoose.model("Reward", RewardSchema);
