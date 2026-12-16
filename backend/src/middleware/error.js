module.exports = (err, req, res, next) => {
  if (err.type === "entity.parse.failed")
    return res.status(400).json({ message: "Invalid JSON body" });
  if (err.code === 11000)
    return res.status(409).json({ message: "Email is already registered" });
  if (err.name === "ValidationError") {
    return res
      .status(422)
      .json({ message: Object.values(err.errors)[0].message });
  }
  if (err.name === "CastError")
    return res.status(400).json({ message: "Invalid value supplied" });
  console.error(err);
  return res.status(500).json({ message: "Internal server error" });
};
