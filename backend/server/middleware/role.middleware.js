const configKeys = require("../config/keys");

function isAdmin(req, res, next) {
  if (!req.user) return res.status(401).json({ error: "Unauthorized" });
  
  const adminEmail = process.env.ADMIN_EMAIL || configKeys.adminEmail;
  const isEmailAdmin = req.user.email === adminEmail;
  const hasRoleAdmin = req.user.roles && req.user.roles.includes("admin");

  if (isEmailAdmin || hasRoleAdmin) {
    next();
  } else {
    return res.status(403).json({ error: "Forbidden - admin only" });
  }
}

function hasRole(role) {
  return (req, res, next) => {
    if (!req.user) return res.status(401).json({ error: "Unauthorized" });
    if (req.user.roles && req.user.roles.includes(role)) {
        next();
    } else {
        // Fallback for super admin
        const adminEmail = process.env.ADMIN_EMAIL || configKeys.adminEmail;
        if (req.user.email === adminEmail) {
            return next();
        }
        return res.status(403).json({ error: `Forbidden - ${role} role required` });
    }
  };
}

module.exports = { isAdmin, hasRole };
