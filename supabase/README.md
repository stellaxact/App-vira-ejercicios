# Supabase setup

1. Copy `.env.example` to `.env` and set the Supabase project URL and public client key. Never put a service role key in the app.
2. Run `migrations/202612160001_initial_auth_and_workouts.sql` in the project's Supabase SQL Editor.
3. Enable the email provider and choose the email confirmation setting in Supabase Auth. When confirmation is required, register, open the email link, then sign in.

Supabase Auth stores credentials and maintains the login session. The migration creates a minimal profile row and workout history tables protected by row level security. Health profile values and nutrition stay on the device. Routines, nutrition, community and exercise catalog do not yet have cloud migrations/sync.
