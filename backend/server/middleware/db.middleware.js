const mongoose = require('mongoose');

function ensureDb(req, res, next) {
  const state = mongoose.connection.readyState; // 0 disconnected, 1 connected, 2 connecting, 3 disconnecting
  if (state !== 1) {
    res.type('application/json');
    return res.status(503).json({
      success: false,
      message: 'Database unavailable',
      detail: 'Server is not connected to the database. Please try again later.'
    });
  }
  return next();
}

module.exports = { ensureDb };
