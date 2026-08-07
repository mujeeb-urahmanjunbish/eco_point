// user service
const User = require("../models/User");

async function findByEmail(email) {
  return User.findOne({ email });
}

async function findById(id) {
  return User.findById(id);
}

async function createUser(obj) {
  const u = new User(obj);
  return u.save();
}

module.exports = { findByEmail, findById, createUser };
