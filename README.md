# Telebirr-inspired SuperApp Demo

An independent educational prototype inspired by the all-in-one mobile wallet and digital services concept. It is not an official Ethio telecom or telebirr application.

## Included
- Wallet-style homepage and guest entry.
- Phone OTP entry when Supabase Phone Auth and an SMS provider are configured.
- Demo transfer notifications; no real money is moved or deducted.
- Service discovery for airtime, utility and government payment concepts.
- Mini-app previews for transport, delivery, tickets and digital banking.
- Advanced feature previews for group send, scheduled payments, offline fuel mode and virtual card.

## Run locally
Serve the repository as a static site (for example with VS Code Live Server). The project uses HTML, CSS and browser JavaScript.

## Supabase setup
1. Run `supabase/schema.sql` in the Supabase SQL editor.
2. Put the project URL and public publishable/anon key in `config.js`.
3. Enable Anonymous Sign-ins for Continue as Guest.
4. Enable Phone Auth and configure a supported SMS provider only if phone OTP is needed.
5. Enable Realtime for `demo_notifications`.

Never put a service-role key or provider secret in browser code.

## Important limitations
All service tiles other than the demo notification flow are previews. Real money movement, deposits, cash-in/cash-out, merchant and utility payments, government services, third-party mini-apps, offline fuel payments and Mastercard issuance require official authorization, security review and partner integrations. The virtual balance is unlimited demo credit with no cash value.
