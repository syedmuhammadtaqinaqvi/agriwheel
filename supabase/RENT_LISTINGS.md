# Enable buy / sell / rent listing types

Run this in **Supabase Dashboard → SQL Editor** once (same SQL as `migrations/20261210_listing_type.sql`):

```sql
alter table public.listings
  add column if not exists listing_type text not null default 'sale'
    check (listing_type in ('sale', 'rent'));

alter table public.listings
  add column if not exists rent_period text
    check (rent_period is null or rent_period in ('day', 'week', 'month'));
```

Until you run this, the app still works: it avoids filtering on `listing_type` and treats titles starting with `Rent:` as rentals.