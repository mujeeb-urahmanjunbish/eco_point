// user routes
const router = require("express").Router();
const ctrl = require("../controllers/user.controller");
const auth = require("../middleware/auth.middleware");
const { isAdmin } = require("../middleware/role.middleware");

router.get("/me", auth, ctrl.me);
router.get("/all", auth, isAdmin, ctrl.listAll);
router.get("/:id", auth, ctrl.getById);
module.exports = router;
