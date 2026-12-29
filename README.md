# Sunova Pharma SaaS — Production Multi-Tenant White-Label Platform

Production-ready Node.js 22+ / Express 5 / SQLite (`node:sqlite`, WAL mode) multi-tenant SaaS for pharmacies and hospitals.

## Architecture
- **Public White-Label Storefront (`/`)** — Clean client-facing pharmacy website with medicine search, categories, price list CSV export, drug licences, pharmacists, and online order cart. Zero mentions or links to Superadmin.
- **Hidden Superadmin Console (`SUPERADMIN_PATH` in `.env`)** — Restricted multi-tenant control plane blocked (`404`) everywhere else and served with `X-Robots-Tag: noindex, nofollow`. Manage multiple client pharmacies, custom domains, logos, color themes, Admin accounts, and **AES-256-GCM encrypted** Payment Gateway (Razorpay), SMTP Email (`nodemailer`), and WhatsApp Cloud API credentials.
- **Pharmacy Admin Portal (`#/login` → Pharmacy Admin)** — Orders dashboard, atomic POS GST Billing with **customer mobile-number auto-lookup** & direct print, Medicines CRUD with magic-byte-verified disk image uploads (`/uploads/`), Customers directory, and QR Posters.
- **Customer Portal (`#/login` → Customer)** — Protected by Mobile Number + salted `scrypt` password hashing. View bills & receipts (auto-linked from walk-in POS bills by mobile number), email receipts, reorder previous medicines, and pay pending bills online via Razorpay server-side signature verification.

## Quick Production Deploy (VPS / Hostinger / DigitalOcean / Docker)
1. Copy `.env.example` to `.env`:
   ```sh
   cp .env.example .env
   ```
2. Generate strong secrets and paste into `.env`:
   ```sh
   node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
   ```
   Set `SESSION_SECRET`, `ENCRYPTION_KEY`, a secret `SUPERADMIN_PATH` (e.g. `/ops-x7k9m2-root`), `SUPERADMIN_EMAIL`, `SUPERADMIN_PASSWORD`, `DEFAULT_TENANT_ADMIN_EMAIL`, and `DEFAULT_TENANT_ADMIN_PASSWORD`.
3. Install & run (or use Docker Compose):
   ```sh
   npm ci --omit=dev
   npm start
   ```
   **With Docker:**
   ```sh
   docker compose up -d --build
   ```
4. Place Nginx (`nginx.conf.example`) or Cloudflare in front with HTTPS enabled, keeping `TRUST_PROXY=true` and `COOKIE_SECURE=true` in `.env`.
5. Back up `./data/sunova-saas.db` and `./uploads/` regularly, and store `.env` (`ENCRYPTION_KEY`) separately — losing `ENCRYPTION_KEY` makes encrypted API secrets unreadable.

## Managing Superadmin Accounts via CLI
```sh
npm run create-superadmin -- operator@yourdomain.com "StrongUniquePassword!" "Operator Name"
```

## Security Checklist
- Never commit `.env`, `./data/`, or `./uploads/`.
- Keep `SUPERADMIN_PATH` secret and rotate passwords regularly.
- Always run behind HTTPS so `HttpOnly; Secure; SameSite=Lax` cookies are enforced.
- Note: Razorpay checkout supports live & test modes; configure real keys inside the Hidden Superadmin Console.
