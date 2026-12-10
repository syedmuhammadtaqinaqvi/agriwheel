# Supabase setup for local admin + Flutter app

Both apps use **one** Supabase project. Keys must match between the Flutter root `.env` and `admin/.env`.

## Environment parity

| Flutter (root `.env`) | Admin (`admin/.env`) |
|----------------------|----------------------|
| `SUPABASE_URL` | `VITE_SUPABASE_URL` (same URL) |
| `SUPABASE_ANON_KEY` | `VITE_SUPABASE_ANON_KEY` (same anon key) |
| `AUTH_REDIRECT_BASE=http://localhost:5173` (optional; password reset / email links) | `VITE_PUBLIC_SITE_URL=http://localhost:5173` |

There is **no admin sign-up page**. Moderators log in at `/login` with an account that has `profiles.is_admin = true`. New marketplace users register only in the **mobile app**; they appear under **Users** in admin.

## Authentication (recommended for localhost)

In **Supabase Dashboard → Authentication → Providers → Email**:

- Turn **Confirm email OFF** so app sign-up returns a session immediately (no inbox step).

**Authentication → URL configuration**:

- **Site URL**: `http://localhost:5173` (local dev)
- **Redirect URLs**: `http://localhost:5173/**`

With confirm OFF, `/auth/confirm-email` is rarely used; keep the route for production or when you re-enable confirmation.

## SQL scripts (run in order in SQL Editor)

Apply on the **same** project your `.env` points to:

1. [`supabase/admin_rls.sql`](../supabase/admin_rls.sql) — `is_admin`, `is_admin()`, admin RLS policies
2. [`supabase/admin_rls_v2.sql`](../supabase/admin_rls_v2.sql) — `profiles.email`, `handle_new_user` trigger, email sync from `auth.users`
3. [`supabase/admin_rls_v3.sql`](../supabase/admin_rls_v3.sql) — admin create/delete users and listings (if not already applied)
4. Optional: [`supabase/migrations/20261210_listing_type.sql`](../supabase/migrations/20261210_listing_type.sql) — `listing_type` for rent listings in the app

Base schema and triggers: [`supabase/schema.sql`](../supabase/schema.sql) (profile row on sign-up).

## Promote a moderator

[`supabase/promote_admin_user.sql`](../supabase/promote_admin_user.sql) or:

```sql
update public.profiles
set is_admin = true
where email = 'your-admin@email.com';
```

Use the **same email and password** in the Flutter app and at `http://localhost:5173/login`.

## Troubleshooting

| Symptom | Check |
|--------|--------|
| Invalid API key on login | `VITE_SUPABASE_*` in `admin/.env` matches Flutter `.env` |
| Login works, “not an admin” | `profiles.is_admin = true` for that user |
| App sign-up OK, no row in Users | **Authentication → Users** and **Table Editor → profiles**; run `admin_rls_v2` if `email` column missing |
| Admin delete user | Removes `profiles` (and related data per RLS); `auth.users` row may remain — delete in Supabase Auth if needed |

See [LOCALHOST_TEST.md](./LOCALHOST_TEST.md) for the full app sign-up → admin Users test loop.