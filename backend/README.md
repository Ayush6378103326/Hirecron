# Crew Bella - Backend

This backend provides API endpoints for storing job applications and a scheduled task to send unsent applications via WhatsApp (Twilio) and email (Nodemailer).

## Setup

1. Copy `.env.example` to `.env` and fill values (MongoDB Atlas URI, Twilio creds, Email creds, recipients).

2. Install dependencies:

   npm install

3. Run locally:

   npm run dev

## Endpoints

- POST /api/apply
  - Body: { name, email, phone, skills, resumeUrl }

- GET /api/applications
  - Returns list of all applications

- POST /api/cron/run
  - Manually trigger the cron job (used for testing)

## Cron schedule

The cron job runs at 09:00 and 21:00 India time (Asia/Kolkata) and will:
- fetch all applications where sent=false
- send WhatsApp message via Twilio
- send HTML email via Nodemailer to RECIPIENT_EMAILS
- mark records as sent=true only when both sends succeed

## Deployment

This app can be deployed to Render/Railway. Set environment variables in the platform and ensure MONGO_URI points to MongoDB Atlas.

## Testing

Use Postman or the included tests to POST a sample application and then run the /api/cron/run endpoint to simulate the scheduled job.
