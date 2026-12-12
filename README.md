# RosieLib 🌸

A cozy 3D bookshelf for tracking a little one's books. Friends can browse the shelf and tap **"I will buy this"** on wishlist books so nobody doubles up. Only the owner can add or edit books.

## Features

- 3D shelf with hand-drawn spines and 18 cover styles, including child-friendly ones (crayon, polka dots, rainbow, animal friends, alphabet blocks)
- Statuses: owned in rotation, borrowed in rotation, owned to read, read history, wishlist
- Age groups: board books, picture books, early readers, chapter books, middle grade, young adult
- Optional "gift from" and a free-form note per book
- Bulk add, bulk edit, and backup/import (owner only)
- Public wishlist view where friends claim a book without an account
- Light and dark mode, pastel theme, keyboard friendly

## How it works

| Part | What it is |
| --- | --- |
| `index.html` | The whole app: one static file, no build step. Uses three.js from a CDN. |
| `config.js` | Your Supabase project URL and public key. |
| `setup.sql` | Creates the tables, privacy rules, and the claim functions. |
| Supabase | Free Postgres database plus owner login. |
| Netlify or GitHub Pages | Free static hosting for the page. |

Visitors read a public view of the shelf (without gift names or notes) and call two small database functions to claim or un-claim a book. The owner signs in with email and password to read and write everything.

## Set up your own copy

### 1. Database (Supabase)

1. Create a free project at [supabase.com](https://supabase.com).
   In the security options, keep **Enable Data API** on (the page needs it). "Automatically expose new tables" and "Enable automatic RLS" can be on or off; `setup.sql` works either way.
2. **Authentication > Users > Add user**: create your own login and tick "Auto confirm user".
3. **Authentication > Sign In / Providers**: turn **off** "Allow new users to sign up".
4. In `setup.sql`, replace both `YOUR_EMAIL_HERE` values with your login email.
5. **SQL Editor > New query**: paste `setup.sql` and run it.
6. **Project Settings > API**: copy the Project URL and the anon (publishable) key.

### 2. Connect the page

Paste both values into `config.js`:

```js
window.ROSIELIB = {
  url: 'https://YOUR-PROJECT.supabase.co',
  key: 'YOUR-ANON-PUBLIC-KEY'
};
```

If you leave both empty, the app runs in local-only mode (data stays in that browser and nothing is shared).

### 3. Publish

- **GitHub Pages:** push these files, then **Settings > Pages > Deploy from branch > main / root**.
- **Netlify:** drag the folder onto [app.netlify.com/drop](https://app.netlify.com/drop).

### 4. Use it

Open your site and press the lock icon (bottom left) to sign in. Share the same link with friends. Use **⋯ > Download backup** now and then.

## Privacy and security

- The anon key in `config.js` is **meant to be public**. Access is controlled by Row Level Security in `setup.sql`, not by hiding the key.
- Never commit your `service_role` key or database password.
- Friends cannot see gift names, notes, or who claimed a book. Only the owner can.
- Sign-ups must stay disabled in Supabase, otherwise anyone could create an account. The policies also check your email as a second lock.
- Anyone with the link can claim a wishlist book. The owner can Release a claim from the wishlist.
- The page includes `noindex`, so search engines are asked not to list it.

## Troubleshooting

| Problem | Fix |
| --- | --- |
| "Could not reach the shelf" | Check `config.js` values, then confirm the Supabase project is not paused. |
| Sign-in fails | Check the user exists and is confirmed under Authentication > Users. |
| Books won't save | You are signed out; reload and sign in again. Confirm your email in `setup.sql` matches your login exactly. |
| Blank shelf for friends | Add books while signed in. Visitors see only what's in the database. |
| Free project paused | Open the Supabase dashboard and press Restore. |

## Local preview

Open `index.html` directly in a browser, or serve the folder with `python3 -m http.server`.

## Tech

Plain HTML, CSS and JavaScript, three.js r128, and Supabase (Postgres, PostgREST, Auth) called with `fetch`. No framework and no build step.
