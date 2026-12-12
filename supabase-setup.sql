-- Apronbook: tips table with per-person privacy rules.
-- Each signed-in person can only ever read or change their own rows.

create table if not exists public.tips (
  user_id    uuid not null default auth.uid() references auth.users (id) on delete cascade,
  day        date not null,
  amount     numeric(10,2) not null default 0 check (amount >= 0),
  hours      numeric(5,2)  not null default 0 check (hours >= 0),
  note       text          not null default '' check (char_length(note) <= 120),
  deleted    boolean       not null default false,
  updated_at timestamptz   not null default now(),
  primary key (user_id, day)
);

alter table public.tips enable row level security;

create policy "Read own tips"   on public.tips for select to authenticated using ((select auth.uid()) = user_id);
create policy "Add own tips"    on public.tips for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "Change own tips" on public.tips for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "Remove own tips" on public.tips for delete to authenticated using ((select auth.uid()) = user_id);
