-- IELTS Nghe & Đọc: chạy một lần trong SQL Editor của project MỚI
create table public.profiles(
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null, full_name text not null, class_name text not null default '',
  role text not null default 'student' check(role in('student','teacher')), created_at timestamptz not null default now());
create table public.results(
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  skill text not null check(skill in('nghe','doc','tu','chep')), lesson int not null default 1 check(lesson between 1 and 50),
  item text not null check(length(item) between 1 and 60), score int not null check(score>=0), total int not null check(total between 1 and 60),
  created_at timestamptz not null default now(), check(score<=total));
create index on public.results(user_id,created_at desc);

-- Hai bảng tổng hợp, vẫn theo đúng quyền xem của người đang đăng nhập
create view public.best with(security_invoker=true) as
  select user_id,skill,item,max(score) as score,max(total) as total from public.results where skill in('nghe','doc') group by user_id,skill,item;
create view public.summary with(security_invoker=true) as
  select p.id,p.full_name,p.class_name,max(r.created_at) as last_at,
    count(distinct r.item) filter(where r.skill='nghe') as nghe,count(distinct r.item) filter(where r.skill='doc') as doc,
    count(distinct (r.created_at at time zone 'Asia/Ho_Chi_Minh')::date) filter(where r.created_at>now()-interval '7 days') as days7
  from public.profiles p left join public.results r on r.user_id=p.id where p.role='student' group by p.id,p.full_name,p.class_name;

create function public.is_teacher() returns boolean language sql stable security definer set search_path='' as
$$select exists(select 1 from public.profiles where id=(select auth.uid()) and role='teacher')$$;
-- Tạo user trong Supabase là tự có hồ sơ học sinh. Vai trò không lấy từ dữ liệu người dùng gửi lên.
create function public.new_user() returns trigger language plpgsql security definer set search_path='' as
$$begin insert into public.profiles(id,username,full_name) values(new.id,lower(new.email),split_part(new.email,'@',1)); return new; end$$;
create trigger on_new_user after insert on auth.users for each row execute function public.new_user();
revoke execute on function public.new_user() from public,anon,authenticated;
revoke execute on function public.is_teacher() from public,anon; grant execute on function public.is_teacher() to authenticated;

alter table public.profiles enable row level security; alter table public.results enable row level security;
revoke all on public.profiles,public.results,public.best,public.summary from anon,authenticated;
grant select on public.profiles,public.results,public.best,public.summary to authenticated;
grant update(full_name,class_name) on public.profiles to authenticated;
grant insert(skill,lesson,item,score,total) on public.results to authenticated;
create policy p_read on public.profiles for select to authenticated using(id=(select auth.uid()) or (select public.is_teacher()));
create policy p_edit on public.profiles for update to authenticated using((select public.is_teacher())) with check((select public.is_teacher()));
create policy r_read on public.results for select to authenticated using(user_id=(select auth.uid()) or (select public.is_teacher()));
create policy r_add on public.results for insert to authenticated with check(user_id=(select auth.uid()));
-- Sau khi tạo tài khoản của bạn, đổi thành giáo viên:
-- update public.profiles set role='teacher', full_name='Tên của bạn' where username='email-cua-ban@gmail.com';
