const jwt = require("jsonwebtoken");
const { jwtSecret, jwtExpiresIn } = require("../config/env");

exports.signToken = (user) =>
  jwt.sign({ sub: user._id.toString(), v: user.tokenVersion || 0 }, jwtSecret, {
    algorithm: "HS256",
    expiresIn: jwtExpiresIn,
  });
