-- RLS regression tests untuk Monseeva.
--
-- Jalankan dengan Supabase CLI lokal:
--   supabase start
--   supabase test db
--
-- Helper `tests.create_supabase_user` / `tests.authenticate_as` disediakan
-- oleh Supabase local development.

begin;

select plan(7);

select tests.create_supabase_user('monseeva_user_a');
select tests.create_supabase_user('monseeva_user_b');

-- User A bisa membuat & membaca datanya sendiri.
select tests.authenticate_as('monseeva_user_a');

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
select tests.authenticate_as('monseeva_user_b');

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
select tests.authenticate_as('monseeva_user_a');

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

select * from finish();

rollback;
