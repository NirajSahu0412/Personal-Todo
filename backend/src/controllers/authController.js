const bcrypt = require("bcryptjs");
const User = require("../models/User");
const { signToken } = require("../utils/token");

const SALT_ROUNDS = 12;
// Used so a login for an unknown email takes about as long as a real one
const DUMMY_HASH = bcrypt.hashSync("not-a-real-password", SALT_ROUNDS);

exports.register = async (req, res, next) => {
  try {
    const { name, email, password } = req.body;
    if (await User.exists({ email })) {
      return res.status(409).json({ message: "Email is already registered" });
    }
    const hash = await bcrypt.hash(password, SALT_ROUNDS);
    const user = await User.create({ name, email, password: hash });
    res.status(201).json({ token: signToken(user), user });
  } catch (err) {
    next(err);
  }
};

exports.login = async (req, res, next) => {
  try {
    const { email, password } = req.body;
    const user = await User.findOne({ email }).select(
      "+password +tokenVersion",
    );
    const matches = await bcrypt.compare(
      password,
      user ? user.password : DUMMY_HASH,
    );
    if (!user || !matches) {
      return res.status(401).json({ message: "Invalid email or password" });
    }
    res.json({ token: signToken(user), user });
  } catch (err) {
    next(err);
  }
};
