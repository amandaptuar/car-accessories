# AutoParts Hub — Maruti Suzuki Spare Parts E-Commerce Platform

A unified **React + TypeScript + Tailwind CSS** storefront & admin application backed by **Supabase** (PostgreSQL, Auth, Row Level Security, Atomic RPC Transactions, Storage, and Deno Edge Functions for Razorpay signature verification).

## Architecture Overview

- **Single React App (`/src`)**:
  - 25+ storefront, checkout, customer dashboard, policy, and admin routes.
  - Strictly structured Maruti Suzuki vehicle compatibility (Car → Generation → Variant → Model Year → Fuel Type).
  - Real database-backed search (car name, part name, internal SKU, OEM number, MPN, category).
  - Local Preview Adapter (`src/services/localStore.ts`) automatically activates when `.env` Supabase keys are empty so all UI flows can be previewed locally; live Supabase PostgreSQL + Auth + Storage + Razorpay Edge Functions activate automatically once `.env` is configured.
- **Supabase Backend (`/supabase`)**:
  - `supabase/migrations/001_schema.sql`: 28+ normalized tables covering roles, users, cars, generations, variants, configurations, categories, subcategories, products, images, compatibility, inventory, inventory transactions, carts, wishlists, addresses, orders, order items, payments, coupons, returns, refunds, shipments, shipping rules, reviews, notifications, support requests, admin logs, and website settings.
  - `supabase/migrations/002_rls_and_functions.sql`: Row Level Security policies + atomic PostgreSQL RPC functions (`place_order_atomic` with `FOR UPDATE` stock locking to prevent overselling, `adjust_inventory_admin`, `update_order_status_admin` with stock restoration, `validate_coupon`).
  - `supabase/migrations/003_seed.sql`: Seed data for 6 editable categories + subcategories, 29 Maruti Suzuki models with verified Wikimedia Commons photos, configurations, shipping rules, and clearly flagged demo sample spare parts (`is_demo = TRUE`).
  - `supabase/migrations/004_storage.sql`: `autoparts-media` public-read, admin-write storage bucket with 5 MB limit and JPEG/PNG/WebP MIME restrictions.
  - `supabase/functions/`:
    - `razorpay-create-order`: Server-side Razorpay order creation using authoritative DB order totals.
    - `razorpay-verify-payment`: Server-side HMAC-SHA256 signature verification, idempotency check, and Razorpay API confirmation.
    - `razorpay-webhook`: Signed Razorpay webhook handler.

## Setup & Deployment

1. Install dependencies:
   ```bash
   npm install
   ```
2. Copy `.env.example` to `.env` and fill in:
   - `VITE_SUPABASE_URL`
   - `VITE_SUPABASE_ANON_KEY`
   - `VITE_RAZORPAY_KEY_ID`
3. Apply SQL migrations (`001` through `004`) in your Supabase SQL Editor or via `supabase db push`.
4. Deploy Edge Functions and set server secrets (`RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, `RAZORPAY_WEBHOOK_SECRET`, `SUPABASE_SERVICE_ROLE_KEY`):
   ```bash
   supabase functions deploy razorpay-create-order
   supabase functions deploy razorpay-verify-payment
   supabase functions deploy razorpay-webhook
   ```
5. Promote your first admin account in Supabase SQL Editor:
   ```sql
   UPDATE public.users
   SET role_id = (SELECT id FROM public.roles WHERE name = 'super_admin')
   WHERE email = 'your-admin@example.com';
   ```
6. Run unit tests & production build:
   ```bash
   npm test
   npm run build
   ```
