const mongoose = require("mongoose");
const { port, mongoUri } = require("./config/env");
const app = require("./app");

mongoose.set("strictQuery", true);

mongoose
  .connect(mongoUri)
  .then(() => {
    console.log("Connected to MongoDB");
    app.listen(port, () =>
      console.log(`API listening on http://localhost:${port}`),
    );
  })
  .catch((err) => {
    console.error("MongoDB connection failed:", err.message);
    process.exit(1);
  });
