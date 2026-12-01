# Joe — WhatsApp Scheduling Assistant

Joe turns a WhatsApp scheduling request into a Google Calendar event. It uses Azure OpenAI to understand natural-language meeting requests and asks for explicit confirmation before it creates anything.

## Core user flow

1. A user messages Joe on WhatsApp.
2. On first contact, Joe collects their name and work email once.
3. The user shares a meeting topic, attendee email, date, time, and duration.
4. Joe extracts the details, asks for any missing information, and shows a preview.
5. Only after the user replies `confirm`, Joe sends the event payload to Make.com.
6. Make.com creates the Google Calendar event and sends invitations from the shared organizer calendar.

Users do not need Google OAuth or their own WhatsApp QR. The single Joe WhatsApp account is linked by the service administrator.

## What is implemented

- WhatsApp-first onboarding and scheduling conversation.
- Azure OpenAI-powered intent extraction and conversational responses.
- Topic, attendee, date, time, duration, and timezone collection.
- Per-chat profile and short rolling context while the service is running.
- Explicit confirmation before any event creation.
- Make.com webhook integration for Google Calendar event creation.
- Availability checking before the preview and immediately before event creation, with alternative slots when a conflict is found.
- Per-business configuration for description, services, FAQs, hours, owner handoff, and default duration.
- Owner handoff alerts plus a protected lead, handoff, and booking dashboard.
- A public Joe sales flow: Azure OpenAI answers product questions, qualifies genuine business enquiries, and offers a demo only when a prospect explicitly asks to book one.

## Run locally

```bash
cd "/Users/kapishchawla/Desktop/joe-backend"
npm install
npm run dev
```

Link the **single Joe account** by scanning the terminal QR in WhatsApp: **Settings → Linked devices → Link a device**.

Then send a request such as:

```text
Schedule a product demo with alex@example.com tomorrow at 3 PM for 30 minutes.
```

Joe will show the proposed event. Reply `confirm` to create it, or `cancel` to discard it.

## Configuration

Copy `.env.example` to `.env` and set the following values:

| Variable | Purpose |
| --- | --- |
| `MAKE_WEBHOOK_URL` | Make.com custom webhook that creates the calendar event. |
| `MAKE_AVAILABILITY_WEBHOOK_URL` | Optional Make.com scenario that checks the Google Calendar and returns availability before a booking preview. |
| `AZURE_OPENAI_API_KEY` | Azure OpenAI API key. |
| `AZURE_OPENAI_ENDPOINT` | Azure OpenAI resource endpoint. |
| `AZURE_OPENAI_DEPLOYMENT_NAME` | Azure deployment name. |
| `ADMIN_WHATSAPP_JID` | WhatsApp JID of the Joe account owner. |
| `DASHBOARD_TOKEN` | Protects the QR-linking page in deployed environments. |
| `TIMEZONE` | Default scheduling timezone, such as `Asia/Kolkata`. |
| `DATABASE_URL` | PostgreSQL connection for the isolated `joe` schema in `svt-ppf-db`. |
| `REQUIRE_WORKSPACE_CODE` | When `true`, a new lead must use a business entry code such as `JOIN acme`. |
| `JOE_SALES_MODE` | Allows the shared Joe number to answer public product enquiries that do not arrive through a business workspace link. |
| `JOE_SALES_CALENDAR_EMAIL` | Internal email included on Joe product-demo invitations; falls back to `MAIN_USER_EMAIL`. |
| `JOE_OWNER_WHATSAPP_JID` | Business owner JID for qualified-lead handoffs; falls back to `ADMIN_WHATSAPP_JID`. |
| `JOE_HANDOFF_ENABLED` | Set to `false` to disable owner handoff messages. |

## Public Joe demo flow

When `JOE_SALES_MODE=true`, a visitor who messages the public Joe number can ask what the product does. Azure OpenAI answers only from Joe's supported capabilities, records a qualified business need, and asks for a work email and a time only when the visitor explicitly requests a demo. Joe still shows the calendar preview and requires `confirm` before it sends anything to Make.com.

## Make.com payload

On confirmation, Joe posts this shape to the configured Make webhook:

```json
{
  "meeting_title": "Product demo",
  "attendees": [{ "email": "alex@example.com" }],
  "attendee_emails": ["alex@example.com"],
  "start_time": "2026-11-27T15:00:00+05:30",
  "end_time": "2026-11-27T15:30:00+05:30"
}
```

In Make, map `meeting_title`, `start_time`, and `end_time` to **Google Calendar → Create an Event**. Map `attendees[]` to the module’s **Attendees** collection.

## Business setup and owner dashboard

Run every SQL migration in `db/migrations/` once. The protected dashboard is available at `/dashboard?token=YOUR_DASHBOARD_TOKEN`; its JSON equivalent is `/api/dashboard`.

Use `POST /api/workspace-settings` with the dashboard token to configure the default workspace. Example body:

```json
{
  "businessDescription": "RA Physiotherapy offers appointment-led physiotherapy services in Gurgaon.",
  "services": ["Consultation", "Sports physiotherapy"],
  "faqs": ["Open Monday to Saturday", "Appointments are required"],
  "ownerWhatsappJid": "9198XXXXXXXX@s.whatsapp.net",
  "handoffEnabled": true,
  "defaultBookingMinutes": 30
}
```

Joe uses this information only to answer customers accurately for that workspace. When a lead is qualified, Joe records it and sends the configured owner one handoff notification; the dashboard shows its status alongside leads and bookings.

## Prototype boundaries

- This is a case-study prototype using Baileys, an unofficial WhatsApp Web connector.
- The free Render deployment does not persist the WhatsApp session after a restart or redeploy, so Joe may need to be linked again.
- With `DATABASE_URL` configured, profiles, conversation summaries, messages, meeting drafts, events, and reminders are stored in the isolated `joe` schema. No existing `public` table is modified.
- For a production rollout, replace Baileys with the official WhatsApp Cloud API and add durable storage, job processing, consent controls, and audit logs.

## Future direction

The next product layer is opt-in proactive assistance: availability checks, reminders, rescheduling, and identifying missed commitments from user-authorized conversations. These capabilities should remain user-controlled and request confirmation before any external change.
