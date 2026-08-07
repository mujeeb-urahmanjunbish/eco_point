// keys config
module.exports = {
  jwtSecret: process.env.JWT_SECRET || "dev_secret",
  adminEmail: process.env.ADMIN_EMAIL || "",
  googleClientId: process.env.GOOGLE_CLIENT_ID || ""
};
