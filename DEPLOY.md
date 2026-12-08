# Deploying Factory ERP (staging first, then production)

**Status:** logic, security rules, screens and concurrency are tested (see docs/TESTING.md). What is *not* yet proven is your hosting, your phones and your staff.
So: deploy to **staging** first, run Phases 1–9 of `docs/TESTING.md`, and only then point real business data at it.

Plan: **Supabase** (PostgreSQL database) + **Render** (the app, via Docker) + optional custom domain. Any host that runs Docker and any PostgreSQL 14+ will work the same way.

## 0. Accounts you need
GitHub (private repo) · Supabase · Render · (later) Meta Business for WhatsApp · (optional) a domain name.

## 1. Database (Supabase)
1. New project → region **Mumbai / ap-south-1** (or nearest to your factory) → set a long database password and save it in your password manager.
2. Project Settings → Database → **Connection string**. Use **Direct connection** (port 5432) or **Session pooler** (port 5432). Do *not* use the Transaction pooler (6543): `pg_dump` backups need a session connection.
3. Copy it as `postgres://postgres:YOUR-PASSWORD@HOST:5432/postgres`.
You do not need to paste any SQL in Supabase: step 3 creates every table for you.

## 2. Put the code on GitHub
Unzip `factory-erp.zip`, then in that folder:
```
git init && git add . && git commit -m "Factory ERP"
git branch -M main && git remote add origin https://github.com/YOU/factory-erp.git && git push -u origin main
```
Make the repository **private**. `.gitignore` already keeps `.env` and backups out.

## 3. Create the tables and the Owner (from your laptop, Node 20+)
```
cd server && npm install
export DATABASE_URL='postgres://postgres:YOUR-PASSWORD@HOST:5432/postgres'
npm run migrate                       # creates all tables; safe to run again; prints "applied …" for 4 files
export OWNER_USERNAME=owner OWNER_PASSWORD='a-long-passphrase-12+chars'
npm run seed:owner                    # creates the ONE owner account
unset OWNER_PASSWORD
```
(`004_lockdown.sql` also closes Supabase's public REST API to these tables and functions, so only your server can reach the data.)

## 4. The app (Render)
1. Render → **New → Blueprint** → choose your repo (it reads `render.yaml`), or **New → Web Service → Docker**.
2. Environment variables:
| Name | Value |
|---|---|
| `NODE_ENV` | `production` (makes cookies Secure) |
| `DATABASE_URL` | your connection string from step 1 |
| `WHATSAPP_TOKEN`, `WHATSAPP_PHONE_NUMBER_ID`, `WHATSAPP_TEMPLATE` | leave empty until Phase 7 of the test plan |
| `BACKUP_DIR` | `/tmp/backups` (see "Backups" below) |
3. Health check path: `/healthz`. Use a **paid** instance for a business system (free instances sleep when idle). Check current pricing.
4. Deploy. When it is live you get an `https://…onrender.com` address.

## 5. Check it works
```
cd server
BASE_URL=https://YOUR-APP.onrender.com SMOKE_USER=owner SMOKE_PASS='…' node scripts/smoke.mjs
```
Every line must say PASS. Then open the site, log in as Owner, go to **Settings**, fill company/bank/GSTIN/logo, and create a **Manager** account for daily use.

## 6. Custom domain (optional)
Render → Settings → Custom Domains → add `erp.yourdomain.com` → add the CNAME it shows at your domain provider. HTTPS is automatic.

## 7. Backups – read this carefully
- The in-app **Run backup now** button writes to the server's disk. On Render that disk is **temporary** and disappears on redeploy, so treat that button as a convenience only (or attach a Render persistent disk and set `BACKUP_DIR` to it).
- Your real protection is the **database provider's backups**: Supabase paid plans include daily backups (and point-in-time recovery as an add-on). Turn it on **before** entering real data.
- Do the **restore drill** (docs/TESTING.md, Phase 6) once. Until you have restored a backup successfully, assume you have none.

## 8. Updating later
Push changes to GitHub → Render "Manual Deploy". If a release adds SQL files in `database/`, run `npm run migrate` (step 3) before or right after deploying. Take a backup first.

## 9. If something goes wrong
- Render → Logs shows errors. Render → Deploys → "Rollback" returns to the previous version of the app.
- Data problems: restore the latest provider backup into a scratch database first, compare, then decide.
- Suspect a leaked password: change the Supabase database password, update `DATABASE_URL` on Render, redeploy; the Owner can reset any Manager password in Settings.

## 10. Staging vs production
Use **two** of everything: `staging` (a Supabase project + a Render service) for learning and tests, and `production` for real data. Never run tests against production.
