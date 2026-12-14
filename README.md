# RosieLib 🌸

A cozy 3D bookshelf for tracking a little one's books. Friends can browse the shelf and tap **"I will buy this"** on wishlist books so nobody doubles up. Only the owner can add or edit books.

## Features

- 3D shelf with 18 cover styles for spines, including child-friendly ones (crayon, polka dots, rainbow, animal friends, alphabet blocks)
- Statuses: owned in rotation, borrowed in rotation, owned to read, read history, wishlist
- Age groups: board books, picture books, early readers, chapter books, middle grade, young adult
- Optional "gift from" and a private free-form note per book
- **Book search** (Open Library) to fill in author, pages and cover
- **Real covers:** shown on the book card and wishlist, on the front of the book when you pull it out, and optionally face-out on the shelf. Books are sized to their cover's proportions
- **Upload your own cover** for books the search can't find
- **Spine colour matched to the cover** while keeping the spine's style
- **Quick search** in the header: type a title or author to see whether a book is on the shelf or the wishlist (and whether someone is already getting it). Click a result to pull that book out
- Public wishlist where friends claim a book without an account
- Bulk add (with optional automatic lookup), bulk edit, backup and import (owner only)
- Light and dark mode, pastel theme

## How it works

| Part | What it is |
| --- | --- |
| `index.html` | The whole app: one static file, no build step. Uses three.js from a CDN. |
| `config.js` | Your Supabase project URL and public key. |
| `setup.sql` | Creates the tables, privacy rules and claim functions. Use for a brand-new project. |
| `upgrade-covers.sql` | Only for projects created before covers were added (see "Updating"). |
| Supabase | Free Postgres database plus the owner login. |
| Netlify or GitHub Pages | Free static hosting for the page. |

Visitors read a public view of the shelf (without gift names or private notes) and call two small database functions to claim or un-claim a book. The owner signs in with email and password to read and write everything.

## Set up your own copy

### 1. Database (Supabase)

1. Create a free project at [supabase.com](https://supabase.com). In the security options, keep **Enable Data API** on. "Automatically expose new tables" and "Enable automatic RLS" can be on or off; `setup.sql` works either way.
2. **Authentication > Users > Add user**: create your own login and tick "Auto confirm user".
3. **Authentication > Sign In / Providers**: turn **off** "Allow new users to sign up".
4. In `setup.sql`, replace both `YOUR_EMAIL_HERE` values with your login email (keep the quotes).
5. **SQL Editor > New query**: paste `setup.sql` and press **Run**. "Success. No rows returned" is the expected result.
6. **Project Settings > API**: copy the **Project URL** (or build it as `https://` + Project ID + `.supabase.co`) and the **publishable** key (or the legacy anon key). Never use the secret or `service_role` key.

### 2. Connect the page

Paste the values into `config.js`:

```js
window.ROSIELIB = {
  url: 'https://YOUR-PROJECT.supabase.co',
  key: 'sb_publishable_...'
};
```

If `url` and `key` are empty, the app runs in local-only mode (data stays in that browser and nothing is shared).

### 3. Publish

- **Netlify:** drag the folder onto [app.netlify.com/drop](https://app.netlify.com/drop).
- **GitHub Pages:** push these files, then **Settings > Pages > Deploy from branch > main / root**.

### 4. Use it

Open your site and press the **lock** icon (bottom left) to sign in. Then **+** adds a book and **⋯** has bulk add, bulk edit, backup, import and sign out. Share the same link with friends; they see the shelf and the gift icon (top right) for the wishlist. Use **⋯ > Download backup** now and then.

## Book search and covers

- In the add/edit form, type a title, author or ISBN under **Find the book online**, pick a result, and the form fills in author, pages, description and cover.
- Search uses [Open Library](https://openlibrary.org): free, no account and no key. It supplies title, author, pages, ISBN and cover, but not descriptions (type one in yourself if you want it).
- If search fails, the message shows the reason it was given. Open Library is sometimes slow; try again in a moment.
- **No cover found?** Press **Upload a cover picture** and choose an image. It is shrunk and saved with the book, with no extra setup. JPG and PNG always work.
- Tick **Show the cover face-out on the shelf** to display a book cover-forward. Other books stay spine-out, and show their cover on the front board when pulled out.
- **Bulk add** has a "Look up covers and details online" box (on by default). It only fills empty fields, and the Undo button reverses it.
- Descriptions are visible to friends. The private note and gift-from never are.
- If a cover can't be loaded onto the 3D shelf, the book shows a plain title card when face-out, and the real cover still appears on its card.
- A book with a cover keeps its spine style, but the spine's main colour is matched to the cover. This works for uploaded pictures always, and for found covers when the picture host allows it. Choosing a colour by hand in the cover designer overrides the match.

## On a phone

- All pop-ups (add/edit, bulk add, wishlist, sign in) scroll with your finger, and the Save/Cancel bar stays reachable at the bottom.
- **Scan a barcode:** in the add/edit form, tap **Scan** next to the search box and point the camera at the ISBN barcode on the back of the book (the one starting 978 or 979). The form fills in automatically. Chrome and Android use the phone's built-in scanner; other browsers (such as iPhone Safari) load a small scanner library from `cdn.jsdelivr.net` the first time. The camera only works on a secure (https) address, which Netlify and GitHub Pages provide, and you must allow camera access when asked.
- **Photo of the cover:** tap **Take a photo of the cover**, snap it, then drag the box to frame just the cover (or press **Use whole picture**). It is shrunk and saved with the book. Choosing an existing picture from your files goes through the same crop step.
- Searching by looking at a cover photo is not supported; use the barcode, or type the title.

## Updating an existing site

1. If your project was set up before covers existed, run `upgrade-covers.sql` once in the Supabase SQL Editor. Your books are not touched.
2. Run the SQL **before** replacing the page, otherwise saving will fail until the new columns exist.
3. Replace `index.html` on your host. **Keep your own `config.js`**; the one in this folder is a blank template.

## Privacy and security

- The publishable/anon key in `config.js` is meant to be public. Access is controlled by Row Level Security in `setup.sql`, not by hiding the key. Never commit your secret or `service_role` key or your database password.
- Friends cannot see gift names, private notes, or who claimed a book. Only the owner can.
- Sign-ups must stay disabled in Supabase, otherwise anyone could create an account. The policies also check your email as a second lock.
- Anyone with the link can claim a wishlist book. The owner can press Release from the wishlist.
- Covers are loaded from Open Library, so visitors' browsers contact that site to show them. Uploaded covers are stored in your own database.
- The page includes `noindex`, so search engines are asked not to list it.

## Troubleshooting

| Problem | Fix |
| --- | --- |
| "Could not reach the shelf" | Check the `config.js` values and that the Supabase project is not paused. |
| Sign-in fails | Check the user exists and is confirmed under Authentication > Users. |
| Books won't save | You may be signed out; reload and sign in again. Confirm the email in `setup.sql` matches your login exactly. If you just updated, make sure `upgrade-covers.sql` has been run. |
| "Permission denied" on books | Re-run the grant line near the top of `setup.sql` (the `grant select, insert, update, delete ... to authenticated` line). |
| Book search says it is not working | Read the reason shown. Open Library is sometimes slow or briefly down; try again in a minute. You can always type the details or upload a cover yourself. |
| Spine colour doesn't match a found cover | The picture host doesn't allow the page to read it. Upload the same image instead. |
| Blank shelf for friends | Add books while signed in. Visitors only see what is in the database. |
| Free Supabase project paused | Open the Supabase dashboard and press Restore. |

## Local preview

Open `index.html` directly in a browser, or serve the folder with `python3 -m http.server`.

## Tech

Plain HTML, CSS and JavaScript, three.js r128, and Supabase (Postgres, PostgREST, Auth) called with `fetch`. Book data from Open Library. No framework and no build step.
