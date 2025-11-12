// backend/cron.js
require("dotenv").config();
const express = require("express");
const router = express.Router();
const mongoose = require("mongoose");
const cron = require("node-cron");
const PDFDocument = require("pdfkit");
const fs = require("fs");
const nodemailer = require("nodemailer");
const path = require("path");

// ✅ MongoDB Connection (only if not already connected)
if (mongoose.connection.readyState === 0) {
  mongoose.connect(process.env.MONGO_URI);
}

// ✅ Applicant Schema
const applicantSchema = new mongoose.Schema({
  name: String,
  email: String,
  phone: String,
  position: String,
  date: { type: Date, default: Date.now },
});

const Applicant = mongoose.model("Applicant", applicantSchema);

// ✅ Gmail Transporter Setup
const transporter = nodemailer.createTransport({
  service: "gmail",
  auth: {
    user: process.env.EMAIL_USER, // your Gmail
    pass: process.env.EMAIL_PASS, // your app password
  },
});

// ✅ Function to generate PDF and send it
async function sendApplicationsReport() {
  try {
    console.log("⏳ Fetching applications...");

    const applicants = await Applicant.find();

    if (!applicants || applicants.length === 0) {
      console.log("⚠️ No applications found to send.");
      return { success: false, message: "No applications found." };
    }

    const pdfPath = path.join(__dirname, "applications_report.pdf");
    const doc = new PDFDocument();

    doc.pipe(fs.createWriteStream(pdfPath));

    doc.fontSize(22).text("CrewBella Applicant Report", { align: "center" });
    doc.moveDown();

    applicants.forEach((applicant, index) => {
      doc.fontSize(14).text(`Applicant ${index + 1}`, { underline: true });
      doc.text(`Name: ${applicant.name}`);
      doc.text(`Email: ${applicant.email}`);
      doc.text(`Phone: ${applicant.phone}`);
      doc.text(`Role: ${applicant.role}`);
      doc.text(`Experience: ${applicant.experience}`);
      doc.text(`Date: ${new Date(applicant.date).toLocaleString()}`);
      doc.moveDown();
    });

    doc.end();

    console.log("📄 PDF generated successfully:", pdfPath);

    // Send email with PDF
    const mailOptions = {
      from: process.env.EMAIL_USER,
      to: process.env.CLIENT_EMAIL,
      subject: "CrewBella - Applicant List Report",
      text: "Hi, please find attached the latest applicant list report from CrewBella.",
      attachments: [
        {
          filename: "applications_report.pdf",
          path: pdfPath,
        },
      ],
    };

    await transporter.sendMail(mailOptions);
    console.log("✅ Application report sent successfully via Gmail!");

    return { success: true, message: "Report sent successfully!" };
  } catch (error) {
    console.error("❌ Error in sendApplicationsReport:", error);
    return { success: false, message: error.message };
  }
}

// ✅ Schedule the task (Every 5 minutes for testing)
cron.schedule("*/5 * * * *", () => {
  console.log("⏰ Running automatic 5-minute report...");
  sendApplicationsReport();
});

// ✅ Manual trigger from Flutter app
router.get("/run", async (req, res) => {
  console.log("🟢 Manual cron trigger from app...");
  const result = await sendApplicationsReport();
  if (result.success) {
    res.status(200).json({ message: "✅ Report sent successfully!" });
  } else {
    res.status(500).json({ message: "❌ " + result.message });
  }
});

module.exports = router;
