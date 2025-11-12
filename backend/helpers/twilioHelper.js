const twilio = require('twilio');

const accountSid = process.env.TWILIO_ACCOUNT_SID;
const authToken = process.env.TWILIO_AUTH_TOKEN;
const fromNumber = process.env.TWILIO_WHATSAPP_FROM; // e.g. whatsapp:+1415...
const toNumber = process.env.TWILIO_WHATSAPP_TO; // e.g. whatsapp:+91...

if (!accountSid || !authToken) {
  console.warn('Twilio credentials are not set in environment');
}

const client = twilio(accountSid, authToken);

async function sendWhatsAppSummary(applications) {
  if (!client) {
    throw new Error('Twilio client not configured');
  }
  if (!fromNumber || !toNumber) {
    throw new Error('Twilio numbers are not configured (TWILIO_WHATSAPP_FROM/TO)');
  }

  const header = '📋 *New Job Applications Summary*\n\n';
  const lines = applications.map((a, idx) => {
    return `Name: ${a.name}\nEmail: ${a.email}\nPhone: ${a.phone}\nSkills: ${a.skills}\n---`;
  });

  const totalLine = `\nTotal: ${applications.length} Applications`;

  const body = header + lines.join('\n') + totalLine;

  try {
    const msg = await client.messages.create({
      from: fromNumber,
      to: toNumber,
      body: body,
    });
    console.log('Twilio message SID:', msg.sid);
    return { success: true, sid: msg.sid };
  } catch (err) {
    console.error('Error sending WhatsApp via Twilio:', err);
    throw err;
  }
}

module.exports = { sendWhatsAppSummary };
