-- Run this once in Supabase: Project > SQL Editor > New query > paste all > Run

create table sizes (
  size int primary key,
  count int not null default 0
);

create table sessions (
  id text primary key,
  date date not null,
  time text not null,
  label text not null
);

create table bookings (
  id text primary key,
  session_id text references sessions(id) on delete cascade,
  size int not null,
  name text not null,
  telegram text not null,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  created_at timestamptz not null default now()
);

alter table sizes enable row level security;
alter table sessions enable row level security;
alter table bookings enable row level security;

-- Everyone can read sizes/sessions/bookings (needed for availability + "my bookings" lookup)
create policy "public read sizes" on sizes for select using (true);
create policy "public read sessions" on sessions for select using (true);
create policy "public read bookings" on bookings for select using (true);

-- Only signed-in admin can change sizes/sessions
create policy "admin write sizes" on sizes for all using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');
create policy "admin write sessions" on sessions for all using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');

-- Anyone can create a booking, but only as 'pending' (can't self-approve)
create policy "public insert bookings" on bookings for insert with check (status = 'pending');
-- Only signed-in admin can approve/reject
create policy "admin update bookings" on bookings for update using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');
-- Only signed-in admin can delete a booking
create policy "admin delete bookings" on bookings for delete using (auth.role() = 'authenticated');

-- Live updates for everyone watching the page
alter publication supabase_realtime add table sizes, sessions, bookings;

-- Seed starting data
insert into sizes (size, count) values
(36,2),(37,3),(38,1),(39,8),(40,3),(41,5),(42,5),(43,1),(44,2),(45,1);

insert into sessions (id, date, time, label) values
('sess-1','2026-07-13','09:00 - 10:30','Morning Session'),
('sess-2','2026-07-13','14:00 - 15:30','Afternoon Session'),
('sess-3','2026-07-14','09:00 - 10:30','Morning Session');
