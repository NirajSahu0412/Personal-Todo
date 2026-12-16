const router = require("express").Router();
const { body } = require("express-validator");
const validate = require("../middleware/validate");
const { register, login } = require("../controllers/authController");

const email = body("email")
  .isString()
  .withMessage("Email is required")
  .trim()
  .toLowerCase()
  .isEmail()
  .withMessage("Enter a valid email address");

router.post(
  "/register",
  [
    body("name")
      .isString()
      .withMessage("Name is required")
      .trim()
      .notEmpty()
      .withMessage("Name is required")
      .isLength({ max: 60 })
      .withMessage("Name must be at most 60 characters"),
    email,
    body("password")
      .isString()
      .withMessage("Password is required")
      .isLength({ min: 8, max: 72 })
      .withMessage("Password must be 8 to 72 characters"),
  ],
  validate,
  register,
);

router.post(
  "/login",
  [
    email,
    body("password").isString().withMessage("Password is required").notEmpty(),
  ],
  validate,
  login,
);

module.exports = router;
