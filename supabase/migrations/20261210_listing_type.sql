alter table public.listings
  add column if not exists listing_type text not null default 'sale'
    check (listing_type in ('sale', 'rent'));

alter table public.listings
  add column if not exists rent_period text
    check (rent_period is null or rent_period in ('day', 'week', 'month'));