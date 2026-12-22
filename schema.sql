-- ระบบลดการใช้กระดาษ เทศบาลเมืองสตูล
-- วางทั้งไฟล์นี้ใน Supabase > SQL Editor แล้วกด Run

create table if not exists public.months (
  id         text primary key,            -- รูปแบบ 2569-11
  y          int  not null,               -- ปี พ.ศ.
  m          int  not null check (m between 1 and 12),
  units      jsonb not null default '{}', -- {"รหัสหน่วยงาน": {"paper": 0, "edoc": 0}}
  sample     boolean not null default false,
  updated_at timestamptz not null default now()
);

create table if not exists public.settings (
  id   text primary key,                  -- ใช้ค่า main
  data jsonb not null default '{}'        -- ค่ากระดาษต่อแผ่น หน้าต่อเอกสาร และรายชื่อหน่วยงาน
);

alter table public.months   enable row level security;
alter table public.settings enable row level security;

-- ผู้ที่ล็อกอินแล้วอ่านและแก้ไขได้ (ปิดการสมัครเองใน Auth แล้วสร้างบัญชีให้เจ้าหน้าที่เท่านั้น)
drop policy if exists "staff all months"   on public.months;
drop policy if exists "staff all settings" on public.settings;
create policy "staff all months"   on public.months   for all to authenticated using (true) with check (true);
create policy "staff all settings" on public.settings for all to authenticated using (true) with check (true);

-- สิทธิ์ระดับตาราง (จำเป็นใน Supabase รุ่นใหม่ ถ้าไม่มี จะขึ้นข้อความ "permission denied for table")
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.months   to authenticated;
grant select, insert, update, delete on public.settings to authenticated;

-- ให้หน้าเว็บอัปเดตอัตโนมัติเมื่อมีคนอื่นกรอกข้อมูล
alter publication supabase_realtime add table public.months;
alter publication supabase_realtime add table public.settings;
