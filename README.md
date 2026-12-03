# NU-Q Admissions inventory

Live site: https://maruft56.github.io/nuq-admissions/

- Anyone with the link can see stock. Staff sign in to take out or add stock.
- Data lives in Supabase (free plan). Changes show up for everyone within a second.
- If Supabase can't be reached, the page shows the last snapshot (`data.json`) read-only.

Staff accounts: Supabase > Authentication > Users > Add user > Create new user (tick "Auto Confirm User").
Database setup: run `setup.sql` once in Supabase > SQL Editor.
