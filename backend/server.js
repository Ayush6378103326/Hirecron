const express = require("express");
const mongoose = require("mongoose");
const cors = require("cors");
require("dotenv").config();

const app = express();
app.use(cors());
app.use(express.json());

// ✅ 1️⃣ MongoDB connection - same as yours
mongoose.connect(process.env.MONGO_URI)
  .then(() => console.log("✅ MongoDB Connected"))
  .catch(err => console.error("❌ MongoDB Error:", err));

// ✅ 2️⃣ Existing application routes - same as yours
const applicationRoutes = require("./routes/applications");
app.use("/api/applications", applicationRoutes);

// ✅ 3️⃣ NEW: Added route for cron API
const cronRoute = require("./cron");
app.use("/api/cron", cronRoute);

// ✅ 4️⃣ NEW: Optional default route (for testing in browser)
app.get("/", (req, res) => {
  res.send("Server is running...");
});

// ✅ 5️⃣ Same as yours
app.listen(5000, () => console.log("🚀 Server running on port 5000"));
