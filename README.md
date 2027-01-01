# Study Todo — รายการเรียน

เว็บ to-do list สำหรับเรียน เก็บข้อมูลใน Supabase

## ฟีเจอร์

- สร้างหมวดหมู่เรียน
- ใส่ลิงก์เนื้อหา (คลิกเปิดได้)
- ติ๊กว่าเรียนแล้ว พร้อม progress bar
- ทุกคนดูได้โดยไม่ต้องล็อกอิน แต่เพิ่ม ติ๊ก และลบได้เฉพาะเจ้าของที่ล็อกอิน

## เริ่มใช้งาน

### 1. ตั้งค่าฐานข้อมูล Supabase

เปิด [SQL Editor](https://supabase.com/dashboard/project/rwsyiiulfbolymxppvmy/sql/new) แล้วรันไฟล์ `supabase/schema.sql` (รันซ้ำได้)

ถ้าฐานข้อมูลใช้ร่วมกับแอปอื่นและมีตาราง `app_access` ให้จัดการคนที่แก้ไขได้ในตารางนั้น (`app` = `StudyCouse`)

ถ้าไม่มี ให้เพิ่มอีเมลของคนที่แก้ไขได้ใน SQL Editor โดยอีเมลนั้นต้องมีบัญชีใน Supabase Authentication แล้ว

```sql
insert into public.study_editors (email) values ('อีเมลตัวพิมพ์เล็ก') on conflict do nothing;
```

อย่า commit อีเมลจริงลง repo นี้ เพราะเป็น public

### 2. รันแอป

```bash
npm install
npm run dev
```

เปิด http://localhost:5173

## Environment

คัดลอกจาก `.env.example` เป็น `.env` แล้วใส่ค่า Supabase URL และ Anon Key
