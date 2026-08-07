const mongoose = require("mongoose");

const RecycleEventSchema = new mongoose.Schema({
  deviceId: { type: String, required: true },
  materialType: { type: String, required: true },
  weight: { type: Number, required: true },
  pointsCalculated: { type: Number, required: true },
  processed: { type: Boolean, default: false },
  createdAt: { type: Date, default: Date.now }
});

module.exports = mongoose.model("RecycleEvent", RecycleEventSchema);
