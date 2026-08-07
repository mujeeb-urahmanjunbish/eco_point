// auth routes
const router = require("express").Router();
const ctrl = require("../controllers/auth.controller");
const userCtrl = require("../controllers/user.controller");
const auth = require("../middleware/auth.middleware");
const { requireFields, validate, registerValidation, loginValidation } = require("../middleware/validate.middleware");

const asyncHandler = (fn) => (req, res, next) => {
  Promise.resolve(fn(req, res, next)).catch(next);
};

router.post("/register", validate(registerValidation), asyncHandler(ctrl.register));
router.post("/login", validate(loginValidation), asyncHandler(ctrl.login));
router.post("/google", requireFields(["idToken"]), asyncHandler(ctrl.googleLogin));
router.get("/me", auth, asyncHandler(userCtrl.me));

module.exports = router;
