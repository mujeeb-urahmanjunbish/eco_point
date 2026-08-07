// express server entry
const path = require("path");
const express = require("express");
const cors = require("cors");
const helmet = require("helmet");
const mongoose = require("mongoose");
const dotenv = require("dotenv");

const envPath = path.resolve(__dirname, "..", ".env");
console.log(`Loading env from ${envPath}`);
dotenv.config({ path: envPath });

process.on('unhandledRejection', (reason, promise) => {
  console.error('Unhandled Rejection at:', promise, 'reason:', reason);
});
process.on('uncaughtException', (err) => {
  console.error('Uncaught Exception:', err);
});

const authRoutes = require("./routes/auth.routes");
const pointsRoutes = require("./routes/points.routes");
const rewardsRoutes = require("./routes/rewards.routes");
const userRoutes = require("./routes/user.routes");
const iotRoutes = require("./routes/iot.routes"); // Add IoT routes

const PORT = process.env.PORT || 5000;

async function start() {
  const app = express();
  
  // Security headers
  app.use(helmet());
  
  // CORS - Allow all for development/emulator
  app.use(cors({
    origin: '*', // Allow all origins (web, emulator, device)
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS', 'PATCH'],
    allowedHeaders: ['Content-Type', 'Authorization', 'X-Requested-With', 'Accept'],
    exposedHeaders: ['Content-Type', 'Authorization'],
    optionsSuccessStatus: 204
  }));
  app.options('*', cors());
  
  // Body parsing
  app.use(express.json({ limit: "5mb" }));

  // Logger middleware - Log every request
  app.use((req, res, next) => {
    console.log(`[${new Date().toISOString()}] ${req.method} ${req.url}`);
    // Log body for debugging (be careful with sensitive data in prod)
    if (req.method === 'POST' || req.method === 'PUT') {
       // Avoid logging passwords
       const body = { ...req.body };
       if (body.password) body.password = '***';
       console.log('Body:', JSON.stringify(body));
    }
    next();
  });

  // Response status logger
  app.use((req, res, next) => {
    res.on('finish', () => {
      console.log(`[${new Date().toISOString()}] ${req.method} ${req.originalUrl} -> ${res.statusCode}`);
    });
    next();
  });

  // Connect Mongo
  if (!process.env.MONGO_URI) {
    console.warn("MONGO_URI not set in env - continuing without DB. Auth endpoints will return errors.");
  } else {
    try {
      await mongoose.connect(process.env.MONGO_URI);
      console.log("MongoDB connected");
    } catch (err) {
      console.error("MongoDB connection error:", err);
      console.warn("Continuing startup without DB connection. Some features will be disabled.");
    }
  }

  // Routes
  app.use("/api/auth", authRoutes);
  app.use("/api/points", pointsRoutes);
  app.use("/api/rewards", rewardsRoutes);
  app.use("/api/user", userRoutes);
  app.use("/api/iot", iotRoutes); // Register IoT routes

  // Base routes
  app.get("/", (req, res) => res.json({ ok: true, message: "EcoPoints Backend" }));
  app.get("/health", (req, res) => res.status(200).json({ status: "ok" })); // Simplified health check

  // Not found fallback - always return JSON
  app.use((req, res) => {
    res.status(404).json({
      success: false,
      message: `Endpoint ${req.originalUrl} not found`,
    });
  });

  // Global Error Middleware - always return JSON
  app.use((err, req, res, next) => {
    console.error("Unhandled Error:", err);
    const status = err.status || 500;
    const message = err.type === 'entity.parse.failed'
      ? 'Invalid JSON payload'
      : err.message || 'Internal Server Error';

    res.status(status).json({
      success: false,
      message,
      error: err.message,
      stack: process.env.NODE_ENV === 'development' ? err.stack : undefined,
    });
  });

  // Bind to 0.0.0.0 to allow access from emulator/external
  app.listen(PORT, "0.0.0.0", () => console.log(`Server running on port ${PORT}`));
}

start().catch((err) => {
  console.error(err);
  process.exit(1);
});
