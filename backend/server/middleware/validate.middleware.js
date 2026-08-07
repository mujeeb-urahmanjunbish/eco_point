const { body, validationResult } = require('express-validator');

function validate(validations) {
  return async (req, res, next) => {
    await Promise.all(validations.map(validation => validation.run(req)));

    const errors = validationResult(req);
    if (errors.isEmpty()) {
      return next();
    }

    res.status(400).json({ errors: errors.array() });
  };
}

function requireFields(fields = []) {
  return (req, res, next) => {
    for (const f of fields) {
      if (typeof req.body[f] === "undefined") {
        return res.status(400).json({ error: `${f} is required` });
      }
    }
    next();
  };
}

const registerValidation = [
    body('email').isEmail().withMessage('Invalid email address'),
    body('password').isLength({ min: 6 }).withMessage('Password must be at least 6 characters long'),
    body('username').optional().isString()
];

const loginValidation = [
    body('email').isEmail().withMessage('Invalid email address'),
    body('password').exists().withMessage('Password is required')
];

module.exports = { requireFields, validate, registerValidation, loginValidation };
