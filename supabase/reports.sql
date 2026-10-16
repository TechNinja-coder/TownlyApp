create table if not exists public."User" (
    user_id uuid primary key,
    created_at timestamptz not null default now(),
    email text not null,
    phone text null,
    active boolean not null default true,
    name text null,
    constraint User_user_id_fkey foreign key (user_id) references auth.users(id) on delete cascade
);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public."User" (user_id, email, phone, active, name)
  values (new.id, coalesce(new.email, new.id::text || '@anonymous.local'), null, true, null)
  on conflict (user_id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row
execute procedure public.handle_new_user();

create table if not exists public."Reports" (
    id uuid primary key default gen_random_uuid(),
    created_at timestamptz not null default now(),
    user_id uuid not null,
    name varchar(255) not null,
    description text not null,
    location text not null,
    is_resolved boolean not null default false,
    resolved_at timestamptz null,
    constraint reports_user_id_fkey foreign key (user_id) references public."User"(user_id) on delete cascade
);

alter table public."Reports" enable row level security;

drop policy if exists "Users can insert their own reports" on public."Reports";
create policy "Users can insert their own reports"
on public."Reports"
for insert
with check (user_id = auth.uid());

drop policy if exists "Users can view their own reports" on public."Reports";
create policy "Users can view their own reports"
on public."Reports"
for select
using (user_id = auth.uid());

drop policy if exists "Users can update their own reports" on public."Reports";
create policy "Users can update their own reports"
on public."Reports"
for update
using (user_id = auth.uid());
