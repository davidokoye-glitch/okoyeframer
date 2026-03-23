-- Supabase setup for okoyeframer
-- Run once in Supabase SQL editor.

create table if not exists cms_settings (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz default now()
);

create table if not exists waitlist (
  id bigint generated always as identity primary key,
  created_at timestamptz default now(),
  email text not null,
  plugin_experience text,
  pain_points text[],
  willingness_to_pay text,
  note text,
  status text default 'new',
  constraint waitlist_email_len check (char_length(email) <= 255),
  constraint waitlist_note_len check (note is null or char_length(note) <= 2000),
  constraint waitlist_email_format check (
    email ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$'
  )
);

-- Prevent duplicate signups (case-insensitive)
create unique index if not exists waitlist_email_unique on waitlist (lower(email));

-- Allow anonymous reads/writes (for the public site & admin UI)
alter table cms_settings enable row level security;
create policy "public read"  on cms_settings for select using (true);
create policy "public write" on cms_settings for all    using (true);

alter table waitlist enable row level security;
create policy "public insert" on waitlist for insert with check (true);
create policy "public read"   on waitlist for select using (true);
create policy "public delete" on waitlist for delete using (true);
create policy "public update" on waitlist for update using (true);
