// user model
const mongoose = require("mongoose");

const UserSchema = new mongoose.Schema({
  email: { type: String, unique: true, sparse: true },
  username: { type: String },
  passwordHash: { type: String },
  googleId: { type: String, index: true, sparse: true },
  walletAddress: { type: String },
  points: { type: Number, default: 0 },
  roles: { type: [String], default: [] },
  createdAt: { type: Date, default: Date.now }
});

module.exports = mongoose.model("User", UserSchema);
