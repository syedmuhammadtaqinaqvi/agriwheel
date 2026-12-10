# Localhost test checklist

Admin UI uses the **navy / action blue** theme to match the Flutter app (cosmetic only).

Full Supabase setup: [SUPABASE_LOCAL.md](./SUPABASE_LOCAL.md) — confirm email **OFF**, `admin_rls` v1–v3, promote admin, `.env` parity.

## One-time Supabase

1. **Authentication → Providers → Email** — **Confirm email OFF** (recommended for local app sign-up).
2. **Authentication → URL configuration** — Redirect URLs: `http://localhost:5173/**`; Site URL: `http://localhost:5173`.
3. SQL Editor (in order): `admin_rls.sql` → `admin_rls_v2.sql` → `admin_rls_v3.sql` (paths under repo `supabase/`).
4. Promote moderator: [`supabase/promote_admin_user.sql`](../supabase/promote_admin_user.sql) or:

```sql
update public.profiles set is_admin = true where email = 'your-admin@email.com';
```

Admin login uses the **same email and password** as the Flutter app (no separate admin password). There is **no admin sign-up** page.

## Admin `.env`

```powershell
cd admin
Copy-Item .env.example .env
```

Set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` from the Flutter root `.env` (`SUPABASE_URL` / `SUPABASE_ANON_KEY`). Set `VITE_PUBLIC_SITE_URL=http://localhost:5173`.

Flutter root (optional for reset links): `AUTH_REDIRECT_BASE=http://localhost:5173`

```powershell
npm install
npm run dev
```

Open **http://localhost:5173**

Smoke: `npm test` (optional).

## End-to-end: app sign-up → admin Users

1. [ ] Open `http://localhost:5173/login` — no "Invalid API key" / configuration error.
2. [ ] Log in with **admin** account (`profiles.is_admin = true`) → **Dashboard**.
3. [ ] Note **Buyers** / **Sellers** counts on Dashboard.
4. [ ] On phone or emulator: Flutter app — **sign up** as **buyer** or **seller** (new email).
5. [ ] Complete app onboarding (name, phone, etc.).
6. [ ] Admin: **Users** → **Buyers** or **Sellers** tab → **Refresh** — new row (name, email after v2, phone, city, **Joined** date).
7. [ ] App: **sign in** with the same user — should work with confirm email OFF.
8. [ ] Optional: post a listing from the app → **Listings** in admin.

**Sellers** tab on **Users** vs **Sellers** page: new **seller** sign-ups appear under **Users → Sellers** and **Sellers**; new **buyers** only under **Users → Buyers**.

After sign-up, if no profile row appears, check Supabase **Authentication → Users** and **Table Editor → profiles**; apply `admin_rls_v2.sql` if the `email` column is missing.

## Admin UI checklist

1. [ ] `/users` — buyers/sellers with email (after admin_rls_v2), Refresh, empty-state hint
2. [ ] `/` — Dashboard Refresh updates counts
3. [ ] `/sellers` — Verify, CNIC modal, Ads link
4. [ ] `/listings` — feature, sold, delete, thumbnails
5. [ ] `/listings/:id` — detail + gallery
6. [ ] `/auth/confirm-email` — page loads (rare with confirm OFF)
7. [ ] `/auth/reset-password` — page loads

## Sample listing (SQL)

```sql
insert into public.listings (seller_id, title, category, price, city, status, is_featured, image_urls)
values (
  'YOUR-SELLER-UUID',
  'MF 385 Tractor',
  'Tractor',
  2500000,
  'Lahore',
  'active',
  true,
  array['https://picsum.photos/seed/agri1/800/600']
);
```

When all pass → deploy Vercel per [README.md](./README.md).