// auth middleware
const { verify } = require("../utils/jwt");
const User = require("../models/User");

module.exports = async function (req, res, next) {
  try {
    const token = req.header("Authorization")?.replace("Bearer ", "") || req.query.token;
    if (!token) return res.status(401).json({ error: "No token" });
    const decoded = verify(token);
    const user = await User.findById(decoded.id);
    if (!user) return res.status(401).json({ error: "Unauthorized" });
    req.user = user;
    next();
  } catch (err) {
    return res.status(401).json({ error: "Invalid token" });
  }
};
