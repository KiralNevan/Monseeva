-- Monseeva sync schema (v1)
--
-- Semua tabel memakai (user_id, id) sebagai primary key dan dilindungi RLS.
-- Client hanya memakai anon key; service role tidak pernah masuk aplikasi.

create table if not exists public.categories (
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  id uuid not null,
  name text not null,
  icon text not null,
  color text not null,
  type text not null default 'expense'
    check (type in ('income', 'expense')),
  is_default boolean not null default false,
  is_archived boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (user_id, id)
);

create table if not exists public.transactions (
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  id uuid not null,
  type text not null check (type in ('income', 'expense')),
  amount bigint not null check (amount > 0),
  category_id uuid not null,
  note text not null default '',
  date timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (user_id, id)
);

create table if not exists public.budgets (
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  id uuid not null,
  category_id uuid not null,
  amount bigint not null check (amount >= 0),
  year integer not null check (year between 2000 and 2100),
  month integer not null check (month between 1 and 12),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (user_id, id),
  unique (user_id, category_id, year, month)
);

create table if not exists public.goals (
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  id uuid not null,
  name text not null,
  target_amount bigint not null check (target_amount > 0),
  saved_amount bigint not null default 0 check (saved_amount >= 0),
  deadline timestamptz,
  icon text not null default '🎯',
  color text not null default '#4C6FFF',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (user_id, id)
);

create index if not exists categories_user_updated_idx
  on public.categories (user_id, updated_at);

create index if not exists transactions_user_updated_idx
  on public.transactions (user_id, updated_at);

create index if not exists transactions_user_date_idx
  on public.transactions (user_id, date desc);

create index if not exists budgets_user_updated_idx
  on public.budgets (user_id, updated_at);

create index if not exists goals_user_updated_idx
  on public.goals (user_id, updated_at);

-- Row Level Security -------------------------------------------------------

alter table public.categories enable row level security;
alter table public.transactions enable row level security;
alter table public.budgets enable row level security;
alter table public.goals enable row level security;

create policy "categories_own_rows"
  on public.categories for all
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "transactions_own_rows"
  on public.transactions for all
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "budgets_own_rows"
  on public.budgets for all
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "goals_own_rows"
  on public.goals for all
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- Hanya user login yang boleh mengakses tabel lewat API.
revoke all on public.categories from anon;
revoke all on public.transactions from anon;
revoke all on public.budgets from anon;
revoke all on public.goals from anon;

grant select, insert, update, delete on public.categories to authenticated;
grant select, insert, update, delete on public.transactions to authenticated;
grant select, insert, update, delete on public.budgets to authenticated;
grant select, insert, update, delete on public.goals to authenticated;
