const Task = require("../models/Task");

const escapeRegex = (value) => value.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");

/**
 * Builds a Mongo filter. The `user` condition is ALWAYS part of it, so no query
 * in this file can ever reach another user's tasks.
 *
 * status: pending   = not completed (includes overdue)
 *         upcoming  = not completed, due now or later
 *         overdue   = not completed, due before now
 *         completed = completed
 */
const buildFilter = (userId, { status, priority, search } = {}) => {
  const filter = { user: userId };
  const now = new Date();

  switch (status) {
    case "pending":
      filter.completed = false;
      break;
    case "completed":
      filter.completed = true;
      break;
    case "overdue":
      filter.completed = false;
      filter.dueDate = { $lt: now };
      break;
    case "upcoming":
      filter.completed = false;
      filter.dueDate = { $gte: now };
      break;
    default:
      break;
  }

  if (priority) filter.priority = priority;

  if (search && search.trim()) {
    const rx = new RegExp(escapeRegex(search.trim()), "i");
    filter.$or = [{ title: rx }, { description: rx }];
  }
  return filter;
};

const notFound = (res) => res.status(404).json({ message: "Task not found" });

exports.list = async (req, res, next) => {
  try {
    const tasks = await Task.find(buildFilter(req.user._id, req.query)).sort({
      completed: 1,
      dueDate: 1,
      _id: 1,
    });
    res.json({ tasks });
  } catch (err) {
    next(err);
  }
};

exports.summary = async (req, res, next) => {
  try {
    const uid = req.user._id;
    const [pending, completed, overdue, upcoming] = await Promise.all(
      ["pending", "completed", "overdue", "upcoming"].map((status) =>
        Task.countDocuments(buildFilter(uid, { status })),
      ),
    );
    res.json({ summary: { pending, completed, overdue, upcoming } });
  } catch (err) {
    next(err);
  }
};

exports.create = async (req, res, next) => {
  try {
    const { title, description, priority, dueDate } = req.body;
    // `user` is taken from the token; any `user` field in the body is ignored
    const task = await Task.create({
      user: req.user._id,
      title,
      description,
      priority,
      dueDate,
    });
    res.status(201).json({ task });
  } catch (err) {
    next(err);
  }
};

exports.getOne = async (req, res, next) => {
  try {
    const task = await Task.findOne({ _id: req.params.id, user: req.user._id });
    if (!task) return notFound(res);
    res.json({ task });
  } catch (err) {
    next(err);
  }
};

exports.update = async (req, res, next) => {
  try {
    const updates = {};
    for (const key of ["title", "description", "priority", "dueDate"]) {
      if (req.body[key] !== undefined) updates[key] = req.body[key];
    }
    const task = await Task.findOneAndUpdate(
      { _id: req.params.id, user: req.user._id },
      { $set: updates },
      { new: true, runValidators: true },
    );
    if (!task) return notFound(res);
    res.json({ task });
  } catch (err) {
    next(err);
  }
};

exports.setCompleted = async (req, res, next) => {
  try {
    const { completed } = req.body;
    const task = await Task.findOneAndUpdate(
      { _id: req.params.id, user: req.user._id },
      { $set: { completed, completedAt: completed ? new Date() : null } },
      { new: true },
    );
    if (!task) return notFound(res);
    res.json({ task });
  } catch (err) {
    next(err);
  }
};

exports.remove = async (req, res, next) => {
  try {
    const task = await Task.findOneAndDelete({
      _id: req.params.id,
      user: req.user._id,
    });
    if (!task) return notFound(res);
    res.status(204).end();
  } catch (err) {
    next(err);
  }
};
