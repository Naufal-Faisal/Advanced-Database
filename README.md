# Rackhouse – gym desk frontend

Next.js 15 (App Router) + Supabase. Staff sign in, then manage members, plans, payments,
attendance, workouts, equipment, issues and staff. All data access goes through your existing
Supabase tables and is enforced by Row Level Security.

## 1. Database (once)
1. Supabase → SQL Editor → run `supabase/fix_rls.sql` (fixes a recursion bug in the RLS policies and adds admin write policies).
2. Create your first admin. Supabase → Authentication → Users → Add user (email + password), then run:
```sql
insert into personnel (full_name, email, role) values ('Your Name', 'you@example.com', 'admin')
on conflict (email) do update set role = 'admin';
update personnel set auth_user_id = (select id from auth.users where email = 'you@example.com')
where email = 'you@example.com';
```
Other staff: add the auth user the same way, then link `auth_user_id` (or add them in the Staff page and link by SQL).

## 2. Run locally
```bash
npm install
cp .env.example .env.local   # fill in URL + anon key (Supabase → Project Settings → API)
npm run dev                  # http://localhost:3000
npm run build                # check it builds before deploying
```

## 3. Deploy on Vercel
```bash
git init && git add . && git commit -m "Rackhouse"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/rackhouse.git
git push -u origin main
```
1. vercel.com → Add New → Project → import the repo (framework: Next.js, no changes needed).
2. Environment Variables: `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY`. Do **not** add the service role key; this app does not need it.
3. Deploy, then Supabase → Authentication → URL Configuration: set Site URL to your Vercel URL and add `https://YOUR-APP.vercel.app/**` to Redirect URLs.

Currency symbol: edit `CURRENCY` in `src/lib/format.ts`.
