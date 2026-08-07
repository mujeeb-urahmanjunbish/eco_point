const express = require("express");
const router = express.Router();
const auth = require("../middleware/auth.middleware");
const { receiveRecycleEvent } = require("../controllers/iot.controller");

router.post("/recycle-event", auth, receiveRecycleEvent);

module.exports = router;
