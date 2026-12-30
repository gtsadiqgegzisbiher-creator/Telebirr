# Telebirr — Super App Demo

An independent, Telebirr-inspired Ethiopian super-app learning project built with HTML, CSS, JavaScript and Supabase.

> **Important:** This is a clearly labelled simulation. It is not made by, affiliated with, or endorsed by Ethio telecom. It does not store or transfer real money, connect to mobile-money rails, or send official SMS/payment receipts. Demo credits are unlimited and are never deducted.

## Features
- Responsive desktop/mobile dashboard inspired by modern Ethiopian digital-wallet UX.
- Supabase email/password authentication and user profiles.
- Unlimited practice-credit display (ETB ∞).
- Send a demo notification to another registered demo user by phone number.
- Sender and receiver activity history.
- Realtime in-app notification for the recipient.
- Row Level Security on all exposed tables.

## 1. Create a Supabase project
1. Create a project at https://supabase.com/dashboard.
2. Open **SQL Editor** and run the complete contents of `supabase/schema.sql`.
3. In **Project Settings → API**, copy the Project URL and the publishable key (or legacy anon key).
4. Copy `config.example.js` to `config.js` (or edit `config.js`) and add those two public values.
5. In `index.html`, add `<script src="config.js"></script>` immediately before the module script `app.js`.
6. In Supabase Authentication settings, configure your local and deployed site URLs. For the demo, turn off email confirmation if you want immediate account creation, or keep it on and confirm each account.

**Never put a Supabase service_role/secret key in browser code.**

## 2. Run locally
This is a static site. Use VS Code Live Server, or any static HTTP server. Opening index.html directly may prevent ES module imports from loading.

## 3. Test the two-user flow
1. Create demo account A with a unique email and phone number.
2. Create demo account B with another unique email and phone number (use a separate browser profile/private window).
3. Sign in as A, open **Send money**, and enter B's exact registered phone number and profile name.
4. Send an amount. The recipient sees a realtime in-app demo notification and the transaction in Activity.
5. Confirm A's displayed practice balance remains ETB ∞. No balance is debited.

## 4. Deploy to Vercel
1. Push this repository to GitHub.
2. Import the repository in https://vercel.com/new.
3. Framework preset: **Other**. Build command: leave empty. Output directory: `.`.
4. Ensure `config.js` is included in the deployment with the Supabase URL and publishable key.
5. Add the deployed domain to Supabase Auth → URL Configuration → Redirect URLs / Site URL.

## Notes
- The recipient must have an account in this demo before a notification can be addressed to their number.
- SMS delivery is not implemented. Notifications are in-app only.
- The UI intentionally avoids official logos, receipt formats, and wording that could be mistaken for a genuine payment confirmation.
