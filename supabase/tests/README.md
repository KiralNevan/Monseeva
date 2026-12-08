# RLS Tests

Test ini memastikan user hanya bisa mengakses datanya sendiri.

## Prasyarat

- Supabase CLI
- Docker Desktop

## Menjalankan

Dari root repo:

```bash
supabase start
supabase test db
```

Test memakai helper lokal yang didefinisikan sendiri di dalam
`rls_test.sql` (`tests.create_supabase_user` dan `tests.authenticate_as`),
jadi tidak bergantung pada helper eksternal.

## Cakupan

`rls_test.sql` memeriksa:

- User A bisa insert & select datanya.
- User B tidak melihat data User A.
- User B tidak bisa update data User A.
- User B tidak bisa delete data User A.
- User A tetap bisa update datanya.
- Data User A tidak berubah setelah percobaan User B.

Test ini sengaja tidak memakai service role; semua query berjalan sebagai
role `authenticated` dengan JWT user.
