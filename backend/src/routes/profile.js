const router = require("express").Router();
const { body } = require("express-validator");
const auth = require("../middleware/auth");
const validate = require("../middleware/validate");
const {
  getProfile,
  updateProfile,
  changePassword,
} = require("../controllers/profileController");

router.use(auth);

router.get("/", getProfile);

router.put(
  "/",
  [
    body("name")
      .optional()
      .isString()
      .trim()
      .notEmpty()
      .withMessage("Name cannot be empty")
      .isLength({ max: 60 })
      .withMessage("Name must be at most 60 characters"),
    body("phone")
      .optional()
      .isString()
      .trim()
      .isLength({ max: 20 })
      .withMessage("Phone must be at most 20 characters"),
  ],
  validate,
  updateProfile,
);

router.put(
  "/password",
  [
    body("currentPassword")
      .isString()
      .withMessage("Current password is required")
      .notEmpty(),
    body("newPassword")
      .isString()
      .withMessage("New password is required")
      .isLength({ min: 8, max: 72 })
      .withMessage("New password must be 8 to 72 characters"),
  ],
  validate,
  changePassword,
);

module.exports = router;
