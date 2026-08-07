// rewards routes
const router = require("express").Router();
const ctrl = require("../controllers/rewards.controller");
const auth = require("../middleware/auth.middleware");

router.get("/", auth, ctrl.listRewards);
router.post("/redeem", auth, ctrl.claimReward);
router.post("/add", auth, ctrl.addReward); // Admin-only logic inside controller or add middleware

module.exports = router;
