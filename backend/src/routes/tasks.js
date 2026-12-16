const router = require("express").Router();
const { body, query } = require("express-validator");
const auth = require("../middleware/auth");
const validate = require("../middleware/validate");
const ctrl = require("../controllers/taskController");

const PRIORITIES = ["low", "medium", "high"];
const STATUSES = ["all", "pending", "upcoming", "overdue", "completed"];

// Every task route requires a signed-in user
router.use(auth);

// Malformed ids get the same 404 as ids that belong to someone else
router.param("id", (req, res, next, id) =>
  /^[a-f\d]{24}$/i.test(id)
    ? next()
    : res.status(404).json({ message: "Task not found" }),
);

const taskRules = (isCreate) => {
  const field = (name) => (isCreate ? body(name) : body(name).optional());
  return [
    field("title")
      .isString()
      .withMessage("Title is required")
      .trim()
      .notEmpty()
      .withMessage("Title is required")
      .isLength({ max: 120 })
      .withMessage("Title must be at most 120 characters"),
    body("description")
      .optional()
      .isString()
      .withMessage("Description must be text")
      .trim()
      .isLength({ max: 1000 })
      .withMessage("Description must be at most 1000 characters"),
    body("priority")
      .optional()
      .isIn(PRIORITIES)
      .withMessage("Priority must be low, medium or high"),
    field("dueDate")
      .isISO8601()
      .withMessage("A valid due date and time is required")
      .toDate(),
  ];
};

router.get(
  "/",
  [
    query("status")
      .optional()
      .isIn(STATUSES)
      .withMessage("Invalid status filter"),
    query("priority")
      .optional()
      .isIn(PRIORITIES)
      .withMessage("Invalid priority filter"),
    query("search")
      .optional()
      .isString()
      .withMessage("Invalid search")
      .isLength({ max: 100 }),
  ],
  validate,
  ctrl.list,
);
router.get("/summary", ctrl.summary); // must stay above '/:id'
router.post("/", taskRules(true), validate, ctrl.create);
router.get("/:id", ctrl.getOne);
router.put("/:id", taskRules(false), validate, ctrl.update);
router.patch(
  "/:id/completed",
  [
    body("completed")
      .isBoolean({ strict: true })
      .withMessage("completed must be true or false"),
  ],
  validate,
  ctrl.setCompleted,
);
router.delete("/:id", ctrl.remove);

module.exports = router;
