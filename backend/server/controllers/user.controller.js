// user controller
const User = require("../models/User");
const { success, error } = require("../utils/response");

async function me(req, res) {
  const user = req.user;
  return success(res, { user: { id: user._id, email: user.email, username: user.username, points: user.points } });
}

async function getById(req, res) {
  const { id } = req.params;
  const user = await User.findById(id).select("-passwordHash");
  if (!user) return error(res, "User not found", 404);
  return success(res, { user });
}

async function listAll(req, res) {
  const users = await User.find().select("-passwordHash");
  return success(res, { users });
}

module.exports = { me, getById, listAll };
