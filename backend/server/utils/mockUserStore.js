const { randomUUID } = require('crypto');

// Simple in-memory user store for dev when DB is unavailable.
const users = new Map();

async function findOne(query) {
  if (!query) return null;
  if (query.email) {
    for (const user of users.values()) {
      if (user.email === query.email) return user;
    }
  }
  if (query.$or && Array.isArray(query.$or)) {
    for (const cond of query.$or) {
      const u = await findOne(cond);
      if (u) return u;
    }
  }
  return null;
}

async function create(doc) {
  const id = randomUUID();
  const user = Object.assign({ _id: id, points: 0, roles: ['user'] }, doc);
  users.set(id, user);
  return user;
}

module.exports = { findOne, create };
