// jwt utils
const jwt = require("jsonwebtoken");
const { jwtSecret } = require("../config/keys");

function sign(payload, opts = {}) {
  return jwt.sign(payload, jwtSecret, { expiresIn: "30d", ...opts });
}

function verify(token) {
  return jwt.verify(token, jwtSecret);
}

module.exports = { sign, verify };
