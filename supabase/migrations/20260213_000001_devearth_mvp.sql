create extension if not exists pgcrypto;

create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  app_type text not null default 'タスク管理',
  theme text not null default '業務',
  config_json jsonb not null,
  is_public boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  title text not null,
  description text,
  status text not null default 'todo',
  created_by_user_id uuid references auth.users(id) on delete set null,
  created_by_guest_uuid text,
  created_at timestamptz not null default now()
);

create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  task_id uuid not null references public.tasks(id) on delete cascade,
  content text not null,
  created_by_user_id uuid references auth.users(id) on delete set null,
  created_by_guest_uuid text,
  created_at timestamptz not null default now()
);

create table if not exists public.device_tokens (
  token text primary key,
  user_id uuid references auth.users(id) on delete cascade,
  guest_uuid text,
  platform text,
  updated_at timestamptz not null default now()
);

alter table public.projects enable row level security;
alter table public.tasks enable row level security;
alter table public.comments enable row level security;
alter table public.device_tokens enable row level security;

drop policy if exists projects_select_public_or_owner on public.projects;
create policy projects_select_public_or_owner on public.projects
for select
to anon, authenticated
using (
  is_public = true
  or auth.uid() = owner_id
);

drop policy if exists projects_insert_owner_only on public.projects;
create policy projects_insert_owner_only on public.projects
for insert
to authenticated
with check (auth.uid() = owner_id);

drop policy if exists projects_update_owner_only on public.projects;
create policy projects_update_owner_only on public.projects
for update
to authenticated
using (auth.uid() = owner_id)
with check (auth.uid() = owner_id);

drop policy if exists tasks_select_public on public.tasks;
create policy tasks_select_public on public.tasks
for select
to anon, authenticated
using (
  exists (
    select 1
    from public.projects p
    where p.id = tasks.project_id
      and (p.is_public = true or p.owner_id = auth.uid())
  )
);

drop policy if exists tasks_insert_public on public.tasks;
create policy tasks_insert_public on public.tasks
for insert
to anon, authenticated
with check (
  exists (
    select 1
    from public.projects p
    where p.id = tasks.project_id
      and p.is_public = true
  )
  or exists (
    select 1
    from public.projects p
    where p.id = tasks.project_id
      and p.owner_id = auth.uid()
  )
);

drop policy if exists comments_select_public on public.comments;
create policy comments_select_public on public.comments
for select
to anon, authenticated
using (
  exists (
    select 1
    from public.tasks t
    join public.projects p on p.id = t.project_id
    where t.id = comments.task_id
      and (p.is_public = true or p.owner_id = auth.uid())
  )
);

drop policy if exists comments_insert_public on public.comments;
create policy comments_insert_public on public.comments
for insert
to anon, authenticated
with check (
  exists (
    select 1
    from public.tasks t
    join public.projects p on p.id = t.project_id
    where t.id = comments.task_id
      and (p.is_public = true or p.owner_id = auth.uid())
  )
);

drop policy if exists device_tokens_select_self on public.device_tokens;
create policy device_tokens_select_self on public.device_tokens
for select
to authenticated
using (user_id = auth.uid());

drop policy if exists device_tokens_upsert_any on public.device_tokens;
create policy device_tokens_upsert_any on public.device_tokens
for insert
to anon, authenticated
with check (true);

drop policy if exists device_tokens_update_self_or_guest on public.device_tokens;
create policy device_tokens_update_self_or_guest on public.device_tokens
for update
to anon, authenticated
using (true)
with check (true);
