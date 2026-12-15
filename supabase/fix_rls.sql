-- Run once in Supabase SQL Editor.
-- Why: your existing policies check staff status with a subquery on "personnel"
-- INSIDE a policy on "personnel", which makes Postgres raise
-- "infinite recursion detected in policy". These SECURITY DEFINER helpers avoid that.
-- It also adds the write policies the Plans and Staff pages need (admin only).

create or replace function public.is_staff() returns boolean
language sql security definer set search_path = public stable as $$
  select exists (select 1 from personnel where auth_user_id = auth.uid() and is_active = true)
$$;

create or replace function public.is_admin() returns boolean
language sql security definer set search_path = public stable as $$
  select exists (select 1 from personnel where auth_user_id = auth.uid() and is_active = true and role = 'admin')
$$;

grant execute on function public.is_staff() to authenticated;
grant execute on function public.is_admin() to authenticated;

do $$
declare t text;
begin
  foreach t in array array['members','payments','member_attendance','workout_plans','equipment','equipment_logs'] loop
    execute format('drop policy if exists "Staff full access %s" on %I', t, t);
    execute format('create policy "Staff full access %s" on %I for all using (public.is_staff()) with check (public.is_staff())', t, t);
  end loop;
end $$;

-- old name used on members in the first script
drop policy if exists "Staff full access" on members;
drop policy if exists "Staff full access members" on members;
create policy "Staff full access members" on members for all using (public.is_staff()) with check (public.is_staff());
drop policy if exists "Staff full access payments" on payments;
create policy "Staff full access payments" on payments for all using (public.is_staff()) with check (public.is_staff());
drop policy if exists "Staff full access attendance" on member_attendance;
drop policy if exists "Staff full access workouts" on workout_plans;
create policy "Staff full access workouts" on workout_plans for all using (public.is_staff()) with check (public.is_staff());
drop policy if exists "Staff full access equipment" on equipment;
create policy "Staff full access equipment" on equipment for all using (public.is_staff()) with check (public.is_staff());
drop policy if exists "Staff full access equipment_logs" on equipment_logs;
create policy "Staff full access equipment_logs" on equipment_logs for all using (public.is_staff()) with check (public.is_staff());

-- personnel: everyone signed in can read their own row; staff read all; admins write
drop policy if exists "Staff read personnel" on personnel;
drop policy if exists "Personnel read own or staff" on personnel;
drop policy if exists "Admin write personnel" on personnel;
create policy "Personnel read own or staff" on personnel for select using (auth_user_id = auth.uid() or public.is_staff());
create policy "Admin write personnel" on personnel for all using (public.is_admin()) with check (public.is_admin());

-- membership plans: public read (already exists), admin write
drop policy if exists "Admin write plans" on membership_plans;
create policy "Admin write plans" on membership_plans for all using (public.is_admin()) with check (public.is_admin());
