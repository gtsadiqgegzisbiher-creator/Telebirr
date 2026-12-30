-- Telebirr-inspired learning project: demo-only virtual credits.
-- No real money, payment rail, SMS or official Ethio telecom integration.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default 'Demo User',
  phone text unique,
  created_at timestamptz not null default now()
);
-- Guest profiles do not have a phone number.
alter table public.profiles alter column phone drop not null;
create table if not exists public.demo_transfers (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references public.profiles(id) on delete cascade,
  receiver_id uuid not null references public.profiles(id) on delete cascade,
  amount numeric(12,2) not null check (amount > 0 and amount <= 1000000),
  note text check (note is null or char_length(note) <= 100),
  created_at timestamptz not null default now(),
  constraint different_demo_users check (sender_id <> receiver_id)
);
create table if not exists public.demo_notifications (
  id uuid primary key default gen_random_uuid(),
  recipient_id uuid not null references public.profiles(id) on delete cascade,
  actor_id uuid not null references public.profiles(id) on delete cascade,
  transfer_id uuid not null references public.demo_transfers(id) on delete cascade,
  title text not null default 'Demo transfer notification',
  body text not null,
  is_read boolean not null default false,
  created_at timestamptz not null default now(),
  unique(transfer_id, recipient_id)
);
create index if not exists demo_transfers_sender_created on public.demo_transfers(sender_id, created_at desc);
create index if not exists demo_transfers_receiver_created on public.demo_transfers(receiver_id, created_at desc);
create index if not exists demo_notifications_recipient_created on public.demo_notifications(recipient_id, created_at desc);

alter table public.profiles enable row level security;
alter table public.demo_transfers enable row level security;
alter table public.demo_notifications enable row level security;

grant select, insert, update on public.profiles to authenticated;
grant select, insert on public.demo_transfers to authenticated;
grant select, insert, update on public.demo_notifications to authenticated;

drop policy if exists "profiles are visible to signed-in users" on public.profiles;
create policy "profiles are visible to signed-in users" on public.profiles for select to authenticated using (true);
drop policy if exists "users can create own profile" on public.profiles;
create policy "users can create own profile" on public.profiles for insert to authenticated with check (id = (select auth.uid()));
drop policy if exists "users can update own profile" on public.profiles;
create policy "users can update own profile" on public.profiles for update to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));

drop policy if exists "sender can create demo transfers" on public.demo_transfers;
create policy "sender can create demo transfers" on public.demo_transfers for insert to authenticated with check ((select auth.uid()) = sender_id);
drop policy if exists "participants can read demo transfers" on public.demo_transfers;
create policy "participants can read demo transfers" on public.demo_transfers for select to authenticated using ((select auth.uid()) = sender_id or (select auth.uid()) = receiver_id);
drop policy if exists "sender can create recipient demo notification" on public.demo_notifications;
create policy "sender can create recipient demo notification" on public.demo_notifications for insert to authenticated with check ((select auth.uid()) = actor_id);
drop policy if exists "recipients can read their demo notifications" on public.demo_notifications;
create policy "recipients can read their demo notifications" on public.demo_notifications for select to authenticated using ((select auth.uid()) = recipient_id);
drop policy if exists "recipients can mark notifications read" on public.demo_notifications;
create policy "recipients can mark notifications read" on public.demo_notifications for update to authenticated using ((select auth.uid()) = recipient_id) with check ((select auth.uid()) = recipient_id);

create or replace function public.create_demo_transfer(
  p_receiver_phone text,
  p_receiver_name text,
  p_amount numeric,
  p_note text default null
) returns uuid
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_sender uuid := auth.uid();
  v_receiver uuid;
  v_receiver_name text;
  v_transfer uuid;
begin
  if v_sender is null then raise exception 'Please sign in first.'; end if;
  if p_amount is null or p_amount <= 0 or p_amount > 1000000 then raise exception 'Enter a valid demo amount.'; end if;
  if length(trim(coalesce(p_receiver_name,''))) < 2 then raise exception 'Enter the receiver name.'; end if;
  select id, full_name into v_receiver, v_receiver_name
    from public.profiles where phone = trim(p_receiver_phone);
  if v_receiver is null then raise exception 'No demo account is registered with that phone number.'; end if;
  if v_receiver = v_sender then raise exception 'Choose another demo account.'; end if;
  insert into public.demo_transfers(sender_id,receiver_id,amount,note)
    values(v_sender,v_receiver,round(p_amount,2),nullif(trim(p_note),'')) returning id into v_transfer;
  insert into public.demo_notifications(recipient_id,actor_id,transfer_id,title,body)
    values(v_receiver,v_sender,v_transfer,'Demo money notification',
      'DEMO ONLY — ' || trim(p_receiver_name) || ', you have received a demo transfer notification for ETB ' || to_char(round(p_amount,2),'FM999999990.00') || '. No real money was transferred.');
  return v_transfer;
end;
$$;

revoke all on function public.create_demo_transfer(text,text,numeric,text) from public, anon;
grant execute on function public.create_demo_transfer(text,text,numeric,text) to authenticated;

-- Required because new public tables are not automatically exposed through the Data API.
grant usage on schema public to authenticated;
