const nodemailer = require('nodemailer');

const host = process.env.EMAIL_HOST || 'smtp.gmail.com';
const port = process.env.EMAIL_PORT ? parseInt(process.env.EMAIL_PORT) : 587;
const user = process.env.EMAIL_USER;
const pass = process.env.EMAIL_PASS;
const recipients = (process.env.RECIPIENT_EMAILS || '').split(',').map(s => s.trim()).filter(Boolean);

if (!user || !pass || recipients.length === 0) {
  console.warn('Email settings are incomplete. Set EMAIL_USER, EMAIL_PASS, and RECIPIENT_EMAILS');
}

const transporter = nodemailer.createTransport({
  host,
  port,
  secure: port === 465,
  auth: {
    user,
    pass,
  },
});

function buildHtmlTable(applications) {
  const rows = applications.map(a => `
    <tr>
      <td>${a.name}</td>
      <td>${a.email}</td>
      <td>${a.phone}</td>
      <td>${a.skills}</td>
      <td>${new Date(a.createdAt).toLocaleString()}</td>
    </tr>
  `).join('');

  return `
    <h2>Crew Bella - Daily Applicant Summary</h2>
    <table border="1" cellpadding="6" cellspacing="0">
      <thead>
        <tr>
          <th>Name</th>
          <th>Email</th>
          <th>Phone</th>
          <th>Skills</th>
          <th>Applied At</th>
        </tr>
      </thead>
      <tbody>
        ${rows}
      </tbody>
    </table>
  `;
}

async function sendEmailSummary(applications) {
  if (!user || !pass || recipients.length === 0) {
    throw new Error('Email configuration incomplete');
  }

  const html = buildHtmlTable(applications);

  const info = await transporter.sendMail({
    from: user,
    to: recipients,
    subject: 'Crew Bella - Daily Applicant Summary',
    html,
  });

  console.log('Email sent:', info.messageId);
  return { success: true, messageId: info.messageId };
}

module.exports = { sendEmailSummary };
