# Energy Bank v0.2
Pilot only; use fictional users. Not production audited.

1. npm install
2. npx wrangler login
3. npm run migrate
4. npx wrangler secret put SETUP_SECRET (choose a long random secret)
5. npm run build
6. npm run deploy
7. Open the returned URL, expand initial setup, create Super Admin, then remove SETUP_SECRET using wrangler secret delete SETUP_SECRET.

Implemented: login, school creation, user creation, reserve, teacher budgets, transfers, history. Not implemented: classes, shop, cards, subscriptions, notifications. No real money.
