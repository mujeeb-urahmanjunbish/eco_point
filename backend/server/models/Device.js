const mongoose = require("mongoose");

const DeviceSchema = new mongoose.Schema({
  deviceId: { type: String, required: true, unique: true },
  location: { type: String, required: true },
  status: { type: String, enum: ['active', 'inactive', 'maintenance'], default: 'active' },
  lastActive: { type: Date, default: Date.now }
});

module.exports = mongoose.model("Device", DeviceSchema);
