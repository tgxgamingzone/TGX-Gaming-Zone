# TGX Gaming Zone — secure admin + database setup

This package contains a static website for GitHub Pages and a Supabase backend.
The website is public; admin operations are protected by Supabase Authentication
and PostgreSQL Row Level Security (RLS).

## Files
- `index.html` — website and admin login/control panel
- `supabase-schema.sql` — database tables, RLS policies, and initial categories

## 1. Create your Supabase project
1. Open https://supabase.com/ and create a project.
2. In the project dashboard, open **SQL Editor**.
3. Open `supabase-schema.sql`, copy all of its contents, paste into SQL Editor, and run it.
4. Go to **Project Settings → API** (or **Data API / API Keys**, depending on dashboard version).
5. Copy the **Project URL** and the **publishable key** (or legacy `anon` key).

Never use the `service_role` key in `index.html`. It bypasses RLS and must remain secret.

## 2. Configure the website
Open `index.html` in a text editor and replace:
- `YOUR_SUPABASE_PROJECT_URL` with your Supabase Project URL
- `YOUR_SUPABASE_ANON_OR_PUBLISHABLE_KEY` with your publishable/anon key

Keep the quotation marks. The publishable/anon key is intended for browser use; security
comes from the RLS policies in the SQL script.

## 3. Create your admin login
1. In Supabase, open **Authentication → Users**.
2. Choose **Add user** / **Create new user**.
3. Enter the email and a strong password you control. Confirm the user if the dashboard asks.
4. Copy that user's UUID from the Users table.
5. In **SQL Editor**, run this statement, replacing the UUID with the real user UUID:

```sql
insert into public.user_roles (user_id, role)
values ('PASTE-ADMIN-USER-UUID-HERE', 'admin')
on conflict (user_id) do update set role = excluded.role;
```

Only grant the `admin` role to people you trust. Do not create a public sign-up form
unless you intentionally want anyone to be able to create accounts. This website has
login only; user creation is managed from the Supabase dashboard.

## 4. Publish on GitHub Pages
1. Create a **public** GitHub repository, for example `tgx-gaming-zone`.
2. Upload `index.html` to the repository root. Keep the filename exactly `index.html`.
3. Open **Settings → Pages**.
4. Under Build and deployment, choose **Deploy from a branch**.
5. Choose branch `main` and folder `/ (root)`, then Save.
6. Wait for GitHub Pages to publish. Your URL will look like:
   `https://YOUR-GITHUB-USERNAME.github.io/tgx-gaming-zone/`

You can also keep `supabase-schema.sql` and this README in the repo, but only `index.html`
is needed by the live site.

## 5. Test it
- Open the GitHub Pages URL. The category grid should load all 12 categories.
- Click **Admin**, sign in with the Supabase admin account.
- Add, edit, and delete a test category. Confirm it appears on the public list.
- Sign out and confirm the admin controls are no longer shown.

## Security notes
- Do not put a database password, Supabase service-role key, or other secret in the HTML.
- RLS protects inserts, updates, and deletes even if someone calls the database API directly.
- Admin role assignment is intentionally manual through the trusted Supabase SQL Editor.
- Use HTTPS (GitHub Pages provides it) and a strong, unique admin password.
- If the project uses Supabase Auth email/password settings, configure allowed redirect URLs
  for your GitHub Pages domain in **Authentication → URL Configuration** if prompted.
