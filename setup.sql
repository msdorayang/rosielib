-- RosieLib database setup. Paste into Supabase > SQL Editor > New query, change the email below, press Run.
-- Safe to run once on a fresh project.

create table public.books (
  id uuid primary key default gen_random_uuid(),
  pos int not null default 0,
  title text not null,
  author text not null default '',
  pages int,
  status text not null default 'toread' check (status in ('rotation','borrowed','toread','history','wishlist')),
  age text not null default '' check (age in ('','board','picture','early','chapter','middle','ya')),
  gift text not null default '',
  note text not null default '',
  cover int not null default -1,
  v int not null default 0,
  col int not null default -1,
  font int not null default -1,
  motif int not null default -1,
  scn int not null default -1,
  finish text not null default '',
  isbn text not null default '',
  cover_url text not null default '',
  descr text not null default '',
  face boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.claims (
  book_id uuid primary key references public.books(id) on delete cascade,
  claimer text not null default 'A friend',
  token uuid not null default gen_random_uuid(),
  created_at timestamptz not null default now()
);

alter table public.books enable row level security;
alter table public.claims enable row level security;

-- Only YOU (the signed-in owner) can read or change the tables directly.
-- >>> CHANGE THIS EMAIL to the one you use to sign in <<<
create policy owner_books on public.books for all to authenticated
  using ((auth.jwt() ->> 'email') = 'dora.yang@live.com') with check ((auth.jwt() ->> 'email') = 'dora.yang@live.com');
create policy owner_claims on public.claims for all to authenticated
  using ((auth.jwt() ->> 'email') = 'dora.yang@live.com') with check ((auth.jwt() ->> 'email') = 'dora.yang@live.com');

revoke all on public.books from anon;
revoke all on public.claims from anon;
-- Explicit permissions, so this works whatever the project's "automatically expose new tables" setting is.
grant select, insert, update, delete on public.books, public.claims to authenticated;

-- What friends can see: the books WITHOUT the private gift and note fields,
-- and only which books are claimed (never who claimed them).
create view public.public_books as
   select id, pos, title, author, pages, status, age, cover, v, col, font, motif, scn, finish, isbn, cover_url, descr, face from public.books;
create view public.claimed_books as
  select book_id from public.claims;
grant select on public.public_books, public.claimed_books to anon, authenticated;

-- Claiming a wishlist book (friends, no account needed).
create function public.claim_book(p_book uuid, p_name text) returns uuid
language plpgsql security definer set search_path = public as $$
declare t uuid;
begin
  if not exists (select 1 from public.books where id = p_book and status = 'wishlist') then
    raise exception 'That book is not on the wishlist';
  end if;
  begin
    insert into public.claims(book_id, claimer)
    values (p_book, coalesce(nullif(left(trim(coalesce(p_name,'')), 60), ''), 'A friend'))
    returning token into t;
  exception when unique_violation then
    raise exception 'Someone has already claimed this book';
  end;
  return t;
end $$;

create function public.unclaim_book(p_book uuid, p_token uuid) returns void
language sql security definer set search_path = public as $$
  delete from public.claims where book_id = p_book and token = p_token;
$$;

revoke all on function public.claim_book(uuid, text), public.unclaim_book(uuid, uuid) from public;
grant execute on function public.claim_book(uuid, text), public.unclaim_book(uuid, uuid) to anon, authenticated;
