const bcrypt = require("bcryptjs");
const User = require("../models/User");
const { signToken } = require("../utils/token");

exports.getProfile = (req, res) => {
  res.json({ user: req.user });
};

exports.updateProfile = async (req, res, next) => {
  try {
    const { name, phone } = req.body;
    if (name !== undefined) req.user.name = name;
    if (phone !== undefined) req.user.phone = phone;
    await req.user.save();
    res.json({ user: req.user });
  } catch (err) {
    next(err);
  }
};

exports.changePassword = async (req, res, next) => {
  try {
    const { currentPassword, newPassword } = req.body;
    const user = await User.findById(req.user._id).select(
      "+password +tokenVersion",
    );

    if (!(await bcrypt.compare(currentPassword, user.password))) {
      // 400 (not 401) so the mobile client does not treat it as an expired session
      return res.status(400).json({ message: "Current password is incorrect" });
    }
    if (currentPassword === newPassword) {
      return res.status(400).json({
        message: "New password must be different from the current one",
      });
    }

    user.password = await bcrypt.hash(newPassword, 12);
    user.tokenVersion += 1; // invalidates every previously issued token
    await user.save();

    res.json({
      message: "Password changed successfully",
      token: signToken(user),
    });
  } catch (err) {
    next(err);
  }
};
