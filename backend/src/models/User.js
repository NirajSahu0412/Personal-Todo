const mongoose = require("mongoose");

const userSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: [true, "Name is required"],
      trim: true,
      maxlength: 60,
    },
    email: {
      type: String,
      required: [true, "Email is required"],
      unique: true,
      lowercase: true,
      trim: true,
    },
    phone: { type: String, trim: true, maxlength: 20, default: "" },
    // Hidden from every query unless explicitly requested with .select('+password')
    password: { type: String, required: true, select: false },
    // Bumped when the password changes so older tokens stop working
    tokenVersion: { type: Number, default: 0, select: false },
  },
  { timestamps: true },
);

// Never leak the password hash or internal fields in API responses
userSchema.set("toJSON", {
  transform: (doc, ret) => ({
    id: ret._id.toString(),
    name: ret.name,
    email: ret.email,
    phone: ret.phone || "",
    createdAt: ret.createdAt,
  }),
});

module.exports = mongoose.model("User", userSchema);
