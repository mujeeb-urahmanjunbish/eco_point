// points routes
const router = require("express").Router();
const ctrl = require("../controllers/points.controller");
const auth = require("../middleware/auth.middleware");
const { requireFields } = require("../middleware/validate.middleware");
const { isAdmin } = require("../middleware/role.middleware");

// Protected routes
router.post("/add", auth, isAdmin, requireFields(["userId", "amount"]), ctrl.addPoints);
router.post("/redeem", auth, requireFields(["userId", "amount"]), ctrl.redeemPoints);
router.get("/balance/:userId", auth, ctrl.getBalance);
router.get("/history", auth, ctrl.getHistory);
router.get("/verify/:txHash", auth, ctrl.verifyTxEndpoint);

// QR endpoints (unprotected for scanning device if needed)
router.post("/qr/generate", auth, ctrl.generateQr);
router.post("/qr/scan", auth, ctrl.scanQr);

module.exports = router;
