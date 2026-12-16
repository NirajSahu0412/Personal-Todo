const mongoose = require("mongoose");

const taskSchema = new mongoose.Schema(
  {
    // Ownership: every task belongs to exactly one user, set server-side from the JWT
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
      index: true,
    },
    title: {
      type: String,
      required: [true, "Title is required"],
      trim: true,
      maxlength: 120,
    },
    description: { type: String, trim: true, maxlength: 1000, default: "" },
    priority: {
      type: String,
      enum: ["low", "medium", "high"],
      default: "medium",
    },
    dueDate: { type: Date, required: [true, "Due date is required"] },
    completed: { type: Boolean, default: false },
    completedAt: { type: Date, default: null },
  },
  { timestamps: true },
);

taskSchema.index({ user: 1, completed: 1, dueDate: 1 });

taskSchema.set("toJSON", {
  transform: (doc, ret) => ({
    id: ret._id.toString(),
    title: ret.title,
    description: ret.description,
    priority: ret.priority,
    dueDate: ret.dueDate,
    completed: ret.completed,
    completedAt: ret.completedAt,
    createdAt: ret.createdAt,
    updatedAt: ret.updatedAt,
  }),
});

module.exports = mongoose.model("Task", taskSchema);
