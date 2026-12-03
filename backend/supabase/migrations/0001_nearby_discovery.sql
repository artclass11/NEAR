-- NEAR public discovery schema. Apply using a privileged migration role.
create extension if not exists pgcrypto;
create extension if not exists postgis with schema extensions;

create table if not exists public.listings (
  id uuid primary key default gen_random_uuid(),
  listing_type text not null check (listing_type in ('product', 'service')),
  title text not null check (char_length(trim(title)) between 2 and 120),
  description text not null default '' check (char_length(description) <= 4000),
  category text not null check (char_length(trim(category)) between 2 and 80),
  price_label text check (price_label is null or char_length(price_label) <= 80),
  seller_name text not null check (char_length(trim(seller_name)) between 2 and 120),
  contact_phone text check (contact_phone is null or char_length(contact_phone) <= 32),
  contact_url text check (contact_url is null or contact_url like 'https://%' or contact_url like 'http://%'),
  locality text not null check (char_length(trim(locality)) between 2 and 160),
  location extensions.geography(point, 4326) not null,
  status text not null default 'pending'
    check (status in ('pending', 'published', 'rejected', 'suspended')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '90 days')
);

create index if not exists listings_location_gix
  on public.listings using gist (location);
create index if not exists listings_published_created_idx
  on public.listings (created_at desc) where status = 'published';

alter table public.listings enable row level security;
revoke all on table public.listings from anon, authenticated;
revoke all on table public.listings from public;

create or replace function public.search_listings(
  p_lat double precision default null,
  p_lng double precision default null,
  p_radius_meters integer default 10000,
  p_search_text text default null,
  p_listing_type text default null,
  p_limit integer default 50
)
returns table (
  id uuid,
  listing_type text,
  title text,
  description text,
  category text,
  price_label text,
  seller_name text,
  contact_phone text,
  contact_url text,
  locality text,
  distance_meters integer,
  created_at timestamptz
)
language plpgsql
stable
security definer
set search_path = public, extensions, pg_temp
as $$
declare
  search_point extensions.geography;
  clean_query text := nullif(trim(p_search_text), '');
begin
  if (p_lat is null) <> (p_lng is null) then
    raise exception 'Latitude and longitude must be supplied together';
  end if;
  if p_lat is not null and (p_lat < -90 or p_lat > 90) then
    raise exception 'Latitude is out of range';
  end if;
  if p_lng is not null and (p_lng < -180 or p_lng > 180) then
    raise exception 'Longitude is out of range';
  end if;
  if p_radius_meters < 100 or p_radius_meters > 50000 then
    raise exception 'Radius must be between 100 and 50000 metres';
  end if;
  if p_limit < 1 or p_limit > 100 then
    raise exception 'Limit must be between 1 and 100';
  end if;
  if clean_query is not null and char_length(clean_query) > 120 then
    raise exception 'Search text is too long';
  end if;
  if p_listing_type is not null and p_listing_type not in ('product', 'service') then
    raise exception 'Invalid listing type';
  end if;

  if p_lat is not null then
    search_point := extensions.st_setsrid(
      extensions.st_makepoint(p_lng, p_lat), 4326
    )::extensions.geography;
  end if;

  return query
  select
    l.id, l.listing_type, l.title, l.description, l.category, l.price_label,
    l.seller_name, l.contact_phone, l.contact_url, l.locality,
    case when search_point is null then null
      else round(extensions.st_distance(l.location, search_point))::integer
    end as distance_meters,
    l.created_at
  from public.listings as l
  where l.status = 'published'
    and l.expires_at > now()
    and (p_listing_type is null or l.listing_type = p_listing_type)
    and (
      clean_query is null
      or position(lower(clean_query) in lower(concat_ws(
        ' ', l.title, l.description, l.category, l.seller_name, l.locality
      ))) > 0
    )
    and (
      search_point is null
      or extensions.st_dwithin(l.location, search_point, p_radius_meters)
    )
  order by
    case when search_point is null then null
      else extensions.st_distance(l.location, search_point)
    end asc nulls last,
    l.created_at desc
  limit p_limit;
end;
$$;

revoke all on function public.search_listings(
  double precision, double precision, integer, text, text, integer
) from public;
grant execute on function public.search_listings(
  double precision, double precision, integer, text, text, integer
) to anon, authenticated;

comment on function public.search_listings(
  double precision, double precision, integer, text, text, integer
) is 'Public, bounded read-only search. Returns locality and distance, never raw coordinates.';

-- No public INSERT, UPDATE, or DELETE policy. Seller intake must be a
-- server-side, rate-limited, moderated endpoint.
