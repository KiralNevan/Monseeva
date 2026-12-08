-- RLS regression tests untuk Monseeva.
--
-- Jalankan dengan Supabase CLI lokal:
--   supabase start
--   supabase test db
--
-- File ini membuat helper `tests.create_supabase_user` dan
-- `tests.authenticate_as` sendiri supaya tidak bergantung pada helper CLI.

begin;

create schema if not exists tests;

create or replace function tests.create_supabase_user(identifier text)
returns uuid
language plpgsql
security definer
as $$
declare
  uid uuid := gen_random_uuid();
begin
  insert into auth.users (
    id, email, aud, role, email_confirmed_at, created_at, updated_at
  ) values (
    uid,
    identifier || '@example.com',
    'authenticated',
    'authenticated',
    now(),
    now(),
    now()
  );
  return uid;
end;
$$;

create or replace function tests.authenticate_as(identifier text)
returns void
language plpgsql
security definer
as $$
declare
  uid uuid;
begin
  select id into uid
  from auth.users
  where email = identifier || '@example.com';

  perform set_config(
    'request.jwt.claims',
    json_build_object(
      'sub', uid,
      'role', 'authenticated',
      'aud', 'authenticated'
    )::text,
    true
  );
end;
$$;

select plan(7);

select tests.create_supabase_user('monseeva_user_a');
select tests.create_supabase_user('monseeva_user_b');

-- User A bisa membuat & membaca datanya sendiri.
select tests.authenticate_as('monseeva_user_a');
set local role authenticated;

insert into public.categories (id, name, icon, color, type)
values (
  '11111111-1111-1111-1111-111111111111',
  'Makan/Minum',
  '🍜',
  '#F2B84B',
  'expense'
);

select results_eq(
  'select count(*)::int from public.categories',
  array[1],
  'User A melihat satu baris miliknya'
);

select results_eq(
  'select count(*)::int from public.categories where user_id = auth.uid()',
  array[1],
  'User A hanya melihat baris dengan user_id sendiri'
);

-- User B tidak boleh melihat, mengubah, atau menghapus data User A.
reset role;
select tests.authenticate_as('monseeva_user_b');
set local role authenticated;

select results_eq(
  'select count(*)::int from public.categories',
  array[0],
  'User B tidak melihat data User A'
);

select results_eq(
  $$ update public.categories
     set name = 'hacked'
     where id = '11111111-1111-1111-1111-111111111111'
     returning id $$,
  array[]::uuid[],
  'User B tidak bisa mengubah data User A'
);

select results_eq(
  $$ delete from public.categories
     where id = '11111111-1111-1111-1111-111111111111'
     returning id $$,
  array[]::uuid[],
  'User B tidak bisa menghapus data User A'
);

-- User A tetap bisa mengubah datanya sendiri.
reset role;
select tests.authenticate_as('monseeva_user_a');
set local role authenticated;

select results_eq(
  $$ update public.categories
     set name = 'Makan/Minum'
     where id = '11111111-1111-1111-1111-111111111111'
     returning id $$,
  array['11111111-1111-1111-1111-111111111111'::uuid],
  'User A bisa mengubah datanya sendiri'
);

select results_eq(
  'select count(*)::int from public.categories',
  array[1],
  'Data User A masih ada setelah percobaan User B'
);

reset role;
select * from finish();

rollback;
