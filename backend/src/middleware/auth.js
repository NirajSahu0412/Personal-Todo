const jwt = require("jsonwebtoken");
const User = require("../models/User");
const { jwtSecret } = require("../config/env");

const unauthorized = (res, message = "Invalid or expired token") =>
  res.status(401).json({ message });

/**
 * Verifies the Bearer token and attaches the authenticated user to req.user.
 * The user id ALWAYS comes from the verified token, never from the request body or URL.
 */
module.exports = async (req, res, next) => {
  try {
    const [scheme, token] = (req.headers.authorization || "").split(" ");
    if (scheme !== "Bearer" || !token)
      return unauthorized(res, "Authentication required");

    let payload;
    try {
      payload = jwt.verify(token, jwtSecret, { algorithms: ["HS256"] });
    } catch (err) {
      return unauthorized(res);
    }

    const user = await User.findById(payload.sub).select("+tokenVersion");
    if (!user || user.tokenVersion !== payload.v) return unauthorized(res);

    req.user = user;
    next();
  } catch (err) {
    next(err);
  }
};
