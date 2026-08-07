// auth controller
const User = require("../models/User");
const { hash, compare } = require("../utils/hash");
const { sign } = require("../utils/jwt");
const { OAuth2Client } = require("google-auth-library");
const { jwtSecret } = require("../config/keys");
const googleClient = new OAuth2Client(process.env.GOOGLE_CLIENT_ID || "");
const mongoose = require('mongoose');
const mockStore = require('../utils/mockUserStore');

function useMock() {
  return mongoose.connection.readyState !== 1;
}

async function findUser(query) {
  if (useMock()) return mockStore.findOne(query);
  return User.findOne(query);
}

async function createUser(doc) {
  if (useMock()) return mockStore.create(doc);
  return User.create(doc);
}

function sendSuccess(res, status, payload) {
  res.type("application/json");
  return res.status(status).json({ success: true, ...payload });
}

function sendError(res, status, message, errorDetail) {
  res.type("application/json");
  return res.status(status).json({
    success: false,
    message,
    error: errorDetail || message,
  });
}

async function register(req, res) {
  console.log(`[auth/register] request body: ${JSON.stringify(req.body)}`);
  try {
    const { email, username, password } = req.body;
    
    if (!email || !password || !username) {
      return sendError(res, 400, "Email, username, and password are required");
    }
    
    const exists = await findUser({ email });
    if (exists) {
      return sendError(res, 400, "User already exists");
    }
    
    const passwordHash = await hash(password);
    const user = await createUser({ 
      email, 
      username, 
      passwordHash,
      points: 0,
      roles: ["user"]
    });
    
    const token = sign({ id: user._id, email: user.email });
    const payload = {
      message: "Registration successful",
      token,
      user: {
        id: user._id,
        email: user.email,
        username: user.username,
        points: user.points,
      },
    };
    console.log("[auth/register] response payload:", payload);
    return sendSuccess(res, 201, payload);
  } catch (err) {
    console.error("Register Error:", err);
    return sendError(res, 500, "Registration failed", err.message);
  }
}

async function login(req, res) {
  console.log(`[auth/login] request body: ${JSON.stringify(req.body)}`);
  try {
    const { email, password } = req.body;
    
    if (!email || !password) {
      return sendError(res, 400, "Email and password are required");
    }
    
    const user = await findUser({ email });
    if (!user) {
      return sendError(res, 400, "Invalid credentials");
    }
    
    const ok = await compare(password, user.passwordHash || "");
    if (!ok) {
      return sendError(res, 400, "Invalid credentials");
    }
    
    const token = sign({ id: user._id, email: user.email });
    const payload = {
      message: "Login successful",
      token,
      user: {
        id: user._id,
        email: user.email,
        username: user.username,
        points: user.points,
      },
    };
    console.log("[auth/login] response payload:", payload);
    return sendSuccess(res, 200, payload);
  } catch (err) {
    console.error("Login Error:", err);
    return sendError(res, 500, "Login failed", err.message);
  }
}

async function googleLogin(req, res) {
  console.log(`[auth/google] request body: ${JSON.stringify(req.body)}`);
  try {
    const { idToken } = req.body;
    
    if (!idToken) {
       return sendError(res, 400, "idToken is required");
    }
    
    const ticket = await googleClient.verifyIdToken({ idToken, audience: process.env.GOOGLE_CLIENT_ID });
    const ticketPayload = ticket.getPayload();
    const email = ticketPayload.email;
    const googleId = ticketPayload.sub;
    
    let user = await findUser({ $or: [{ email }, { googleId }] });
    if (!user) {
      user = await createUser({ 
        email, 
        username: ticketPayload.name || email, 
        googleId,
        roles: ["user"]
      });
    } else if (!user.googleId) {
      user.googleId = googleId;
      if (!useMock()) await user.save();
    }
    
    const token = sign({ id: user._id, email: user.email });
    const payload = {
      message: "Google login successful",
      token,
      user: {
        id: user._id,
        email: user.email,
        username: user.username,
        points: user.points,
      },
    };
    console.log("[auth/google] response payload:", payload);
    return sendSuccess(res, 200, payload);
  } catch (err) {
    console.error("Google Login Error:", err);
    return sendError(res, 500, "Google login failed", err.message);
  }
}

module.exports = { register, login, googleLogin };
