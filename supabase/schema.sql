-- รัน SQL นี้ใน Supabase Dashboard → SQL Editor
-- https://supabase.com/dashboard/project/rwsyiiulfbolymxppvmy/sql/new

create table if not exists public.study_categories (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.study_links (
  id uuid primary key default gen_random_uuid(),
  category_id uuid not null references public.study_categories (id) on delete cascade,
  title text not null,
  url text not null,
  completed boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists study_links_category_id_idx on public.study_links (category_id);

-- ถ้าฐานข้อมูลนี้มีตารางสิทธิ์รวม app_access อยู่แล้ว ให้ใช้รายชื่อจากตารางนั้น และข้ามส่วนนี้
do $do$
begin
  if to_regclass('public.app_access') is not null and to_regprocedure('public.study_can_edit()') is not null then
    return;
  end if;

  -- รายชื่อคนที่แก้ไขได้ (ไม่มี policy จึงอ่าน/แก้ผ่านแอปไม่ได้)
  create table if not exists public.study_editors (
    email text primary key check (email = lower(email))
  );
  alter table public.study_editors enable row level security;
  revoke all on public.study_editors from public, anon, authenticated;
  -- เพิ่มอีเมลใน SQL Editor ตาม README อย่าใส่อีเมลจริงในไฟล์นี้ เพราะ repo เป็น public

  -- บัญชีที่ล็อกอินอยู่ แก้ไขได้ไหม
  create or replace function public.study_can_edit()
  returns boolean language sql stable security definer set search_path = '' as $$
    select exists (
      select 1 from auth.users u join public.study_editors e on e.email = lower(u.email)
      where u.id = auth.uid() and u.email_confirmed_at is not null
    );
  $$;
  revoke all on function public.study_can_edit() from public, anon;
  grant execute on function public.study_can_edit() to authenticated;
end $do$;

-- ล้างกฎเดิมทุกข้อของสองตารางนี้ แล้วให้ทุกคนอ่านได้ แต่แก้ได้เฉพาะคนในรายชื่อ
alter table public.study_categories enable row level security;
alter table public.study_links enable row level security;
do $$
declare r record; t text;
begin
  for r in select tablename, policyname from pg_policies
           where schemaname = 'public' and tablename in ('study_categories', 'study_links') loop
    execute format('drop policy %I on public.%I', r.policyname, r.tablename);
  end loop;
  foreach t in array array['study_categories', 'study_links'] loop
    execute format('revoke all on public.%I from public, anon, authenticated', t);
    execute format('grant select on public.%I to anon, authenticated', t);
    execute format('grant insert, update, delete on public.%I to authenticated', t);
    execute format('create policy "everyone - select" on public.%I for select to anon, authenticated using (true)', t);
    execute format('create policy "editors - insert" on public.%I for insert to authenticated with check ((select public.study_can_edit()))', t);
    execute format('create policy "editors - update" on public.%I for update to authenticated using ((select public.study_can_edit())) with check ((select public.study_can_edit()))', t);
    execute format('create policy "editors - delete" on public.%I for delete to authenticated using ((select public.study_can_edit()))', t);
  end loop;
end $$;
