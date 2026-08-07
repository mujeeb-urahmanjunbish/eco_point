// db config
const mongoose = require("mongoose");

async function connect(uri) {
  return mongoose.connect(uri, { autoIndex: true });
}

module.exports = { connect };
