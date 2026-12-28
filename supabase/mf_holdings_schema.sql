-- =============================================================================
-- mfcompare.aananya.in — Mutual Fund Monthly Scrip Holdings Table & RLS
--
-- How to apply:
--   Open Supabase Dashboard -> SQL Editor -> New Query -> Paste & Run.
--   Safe to re-run (idempotent).
--
-- Access model:
--   - Public read (anon & authenticated): monthly mutual fund disclosures are
--     public SEBI filings, so mfcompare.aananya.in works without login.
--   - Writes: restricted exclusively to service_role (used by the monthly
--     Python ingestion pipeline / GitHub Action, never exposed in Flutter).
-- =============================================================================

create table if not exists public.mf_scheme_portfolios (
  normalized_scheme_name text not null,
  as_of_month text not null,
  scheme_code_or_id text not null,
  scheme_name text not null,
  amc_name text not null,
  category text not null default 'Equity',
  equity_pct double precision not null default 0.0,
  cash_or_debt_pct double precision not null default 0.0,
  scheme_isins text[] not null default '{}',
  holdings_json jsonb not null default '[]'::jsonb,
  holdings_count int not null default 0,
  source_url text,
  updated_at timestamptz not null default now(),
  primary key (normalized_scheme_name, as_of_month)
);

create index if not exists idx_mf_scheme_portfolios_isins
  on public.mf_scheme_portfolios using gin (scheme_isins);

create index if not exists idx_mf_scheme_portfolios_month
  on public.mf_scheme_portfolios (as_of_month desc);

create index if not exists idx_mf_scheme_portfolios_amc_category
  on public.mf_scheme_portfolios (amc_name, category);

alter table public.mf_scheme_portfolios enable row level security;

drop policy if exists "Anyone can read MF scheme portfolios"
  on public.mf_scheme_portfolios;
create policy "Anyone can read MF scheme portfolios"
  on public.mf_scheme_portfolios
  for select
  to anon, authenticated
  using (true);

-- Latest disclosure snapshot per normalized scheme for fast web catalog queries.
create or replace view public.mf_scheme_portfolios_latest
with (security_invoker = true) as
select distinct on (normalized_scheme_name)
  normalized_scheme_name,
  as_of_month,
  scheme_code_or_id,
  scheme_name,
  amc_name,
  category,
  equity_pct,
  cash_or_debt_pct,
  scheme_isins,
  holdings_json,
  holdings_count,
  source_url,
  updated_at
from public.mf_scheme_portfolios
order by normalized_scheme_name, as_of_month desc;

grant select on public.mf_scheme_portfolios to anon, authenticated;
grant select on public.mf_scheme_portfolios_latest to anon, authenticated;
grant select, insert, update, delete on public.mf_scheme_portfolios to service_role;
grant select on public.mf_scheme_portfolios_latest to service_role;
