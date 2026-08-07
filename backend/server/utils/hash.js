// hash utils
const bcrypt = require("bcryptjs");
async function hash(password) {
  const s = await bcrypt.genSalt(10);
  return bcrypt.hash(password, s);
}
async function compare(password, hashStr) {
  return bcrypt.compare(password, hashStr);
}
module.exports = { hash, compare };
