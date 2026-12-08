# Factory ERP

START HERE: DEPLOY.md (hosting steps) → docs/TESTING.md (real-world test plan).
Run every automated test on your own machine:  cd server && npm install && ADMIN_URL=postgres://user:pass@localhost:5432/postgres sh scripts/test-all.sh

demo/index.html          One-file CLICKABLE DEMO of the real screens with sample data (open in any browser; nothing is saved).
                         Rebuild with: node server/scripts/build-demo.mjs (needs a running server with demo data).
prototype/index.html     OLD front end (staff, attendance, products, stock, godowns, purchase, production,
                         packing, sales + multi-item invoices, payments, expenses, dispatch, returns,
                         reports, notifications, audit, settings, backup, CSV import).
                         Saves data only when run inside Claude (artifact database).
                         Live demo link: https://claude.ai/artifact/1UgAtWcgt1TsXNYoq27mJJ
database/erp_schema.sql  PostgreSQL schema + atomic business functions. Tested on PostgreSQL 16.
tests/01_workflows.sql   Purchase -> production -> packing -> transfer -> sale -> payment -> returns.
tests/02_controls.sql    Adjustment, cancellation, expense, immutability, one-owner, audit, alerts.
server/test/*.test.mjs   API (89), UI (48) and concurrency (11) tests.   server/scripts/smoke.mjs = read-only check for a deployed site.
docs/screenshots/       What the real front end looks like (desktop, dark mode, phone).
server/scripts/demo-seed.mjs  Fills a STAGING site with realistic demo data (never run on production).
docs/TESTING.md         REAL-WORLD test plan: staging, 25 workflows with exact numbers, phones, backup restore drill, WhatsApp, parallel run, go-live.
docs/ARCHITECTURE.md     Stack, permissions, security, backups, phases, Claude Code kickoff prompt.

Run the SQL tests:  psql -d yourdb -f database/erp_schema.sql
                    psql -d yourdb -f tests/01_workflows.sql
                    psql -d yourdb -f tests/02_controls.sql   (prints "ALL OK")
                    psql -d yourdb -f database/002_auth.sql   (then see server/README.md)

server/                  Production app: API + real front end (server/public). See server/README.md.
                         89 API checks + 48 UI checks pass on PostgreSQL 16.
database/002_auth.sql    Session table for the API.
database/003_files.sql   Uploaded files table (photos, bills, logo, signature).
database/004_lockdown.sql Closes Supabase's public REST API to these tables/functions (only the server can reach data).
Dockerfile, render.yaml  Deployment files. server/scripts/migrate.js creates the database with one command.

To deploy: follow server/README.md (about 15 minutes). Still open: real-world trial, WhatsApp with your Meta account,
e-invoice/GST integrations. prototype/index.html is the older in-Claude demo.
