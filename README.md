# Rackhouse: gym desk

Next.js 15 (App Router) and Supabase. Staff sign in, then manage members, plans, payments, attendance,
workouts, equipment, issues and staff, and read reports built from SQL views and functions.

## Database
All SQL lives in `/database/`. See `DB_README.md` for the run order and the requirement map.

## Run locally
```bash
npm install
cp .env.example .env.local   # fill in the project URL and publishable key (Supabase > Project Settings > API Keys)
npm run dev                  # http://localhost:3000
```

## Deploy
Push to GitHub and import the repo in Vercel. Add `NEXT_PUBLIC_SUPABASE_URL` and
`NEXT_PUBLIC_SUPABASE_ANON_KEY` as environment variables. Never add the secret key.
