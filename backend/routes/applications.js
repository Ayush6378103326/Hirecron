const express = require("express");
const router = express.Router();
const Application = require("../models/Application");

router.post("/submit", async (req, res) => {
  try {
    const app = new Application(req.body);
    await app.save();
    res.status(201).json({ message: "Application submitted successfully!" });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
