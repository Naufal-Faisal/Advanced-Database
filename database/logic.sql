-- 05_logic.sql: access helpers, functions, RPC action, trigger and row level security

create function is_staff() returns boolean
language sql security definer stable set search_path = public as $$
  select exists (select 1 from personnel where auth_user_id = auth.uid() and is_active)
$$;

create function is_admin() returns boolean
language sql security definer stable set search_path = public as $$
  select exists (select 1 from personnel where auth_user_id = auth.uid() and is_active and role = 'admin')
$$;

-- Scalar function: plan price with a 10% loyalty discount after 3 earlier payments
create function calc_plan_price(p_member_id uuid, p_plan_id uuid) returns numeric
language plpgsql stable as $$
declare
  v_price numeric;
  v_paid  integer;
begin
  select price into v_price from membership_plans where plan_id = p_plan_id;
  if v_price is null then
    raise exception 'Plan not found';
  end if;
  select count(*) into v_paid from payments where member_id = p_member_id;
  if v_paid >= 3 then
    v_price := v_price * 0.90;
  end if;
  return round(v_price, 2);
end;
$$;

-- Table-valued function: members with at least N check-ins in the last D days
create function get_frequent_visitors(p_min_visits integer default 3, p_days integer default 30)
returns table (member_id uuid, full_name text, visits bigint, last_visit timestamptz)
language plpgsql stable as $$
begin
  return query
  select m.member_id, m.full_name, count(a.attendance_id), max(a.check_in_time)
  from members m
  join member_attendance a on a.member_id = m.member_id
  where a.check_in_time >= now() - make_interval(days => p_days)
  group by m.member_id, m.full_name
  having count(a.attendance_id) >= p_min_visits
  order by count(a.attendance_id) desc, m.full_name;
end;
$$;

-- Multi-step action called from the app with supabase.rpc('record_payment')
create function record_payment(p_member_id uuid, p_plan_id uuid, p_method text default 'cash')
returns jsonb
language plpgsql as $$
declare
  v_member      members%rowtype;
  v_plan        membership_plans%rowtype;
  v_staff       uuid;
  v_price       numeric(10, 2);
  v_valid_until date;
  v_payment_id  uuid;
begin
  if not is_staff() then
    raise exception 'Only active staff can record payments';
  end if;

  select * into v_member from members where member_id = p_member_id for update;
  if not found then
    raise exception 'Member not found';
  end if;
  if v_member.status = 'suspended' then
    raise exception 'Suspended members cannot renew';
  end if;

  select * into v_plan from membership_plans where plan_id = p_plan_id;
  if not found then
    raise exception 'Plan not found';
  end if;

  select staff_id into v_staff from personnel where auth_user_id = auth.uid();
  v_price := calc_plan_price(p_member_id, p_plan_id);
  v_valid_until := greatest(current_date, coalesce(v_member.expiry_date, current_date)) + v_plan.duration_days;

  insert into payments (member_id, plan_id, recorded_by, amount_paid, payment_method, valid_until)
  values (p_member_id, p_plan_id, v_staff, v_price, p_method, v_valid_until)
  returning payment_id into v_payment_id;

  return jsonb_build_object(
    'payment_id', v_payment_id,
    'amount_paid', v_price,
    'valid_until', v_valid_until,
    'discount_applied', v_price < v_plan.price
  );
end;
$$;

revoke execute on function record_payment(uuid, uuid, text) from public, anon;
grant execute on function record_payment(uuid, uuid, text) to authenticated;

-- Trigger: every payment extends the member and is written to the audit log
create function after_payment_insert() returns trigger
language plpgsql security definer set search_path = public, audit as $$
declare
  v_expiry date;
begin
  update members m
  set expiry_date = greatest(coalesce(m.expiry_date, new.valid_until), new.valid_until)
  where m.member_id = new.member_id
  returning m.expiry_date into v_expiry;

  update members m
  set status = case
        when m.status = 'suspended' then m.status
        when v_expiry >= current_date then 'active'::member_status
        else 'expired'::member_status
      end
  where m.member_id = new.member_id;

  insert into audit.payment_log (payment_id, member_id, amount_paid)
  values (new.payment_id, new.member_id, new.amount_paid);
  return new;
end;
$$;

create trigger trg_payment_after_insert
after insert on payments
for each row execute function after_payment_insert();

-- Row level security
alter table personnel         enable row level security;
alter table membership_plans  enable row level security;
alter table members           enable row level security;
alter table payments          enable row level security;
alter table member_attendance enable row level security;
alter table workout_plans     enable row level security;
alter table equipment         enable row level security;
alter table equipment_logs    enable row level security;

create policy "Staff manage members"    on members           for all using (is_staff()) with check (is_staff());
create policy "Staff manage payments"   on payments          for all using (is_staff()) with check (is_staff());
create policy "Staff manage attendance" on member_attendance for all using (is_staff()) with check (is_staff());
create policy "Staff manage workouts"   on workout_plans     for all using (is_staff()) with check (is_staff());
create policy "Staff manage equipment"  on equipment         for all using (is_staff()) with check (is_staff());
create policy "Staff manage issue log"  on equipment_logs    for all using (is_staff()) with check (is_staff());

create policy "Read own or staff personnel" on personnel for select using (auth_user_id = auth.uid() or is_staff());
create policy "Admins manage personnel"     on personnel for all using (is_admin()) with check (is_admin());

create policy "Anyone reads plans"  on membership_plans for select using (true);
create policy "Admins manage plans" on membership_plans for all using (is_admin()) with check (is_admin());

create policy "Members read own profile"    on members           for select using (auth_user_id = auth.uid());
create policy "Members read own workouts"   on workout_plans     for select using (member_id in (select member_id from members where auth_user_id = auth.uid()));
create policy "Members read own attendance" on member_attendance for select using (member_id in (select member_id from members where auth_user_id = auth.uid()));
create policy "Members read own payments"   on payments          for select using (member_id in (select member_id from members where auth_user_id = auth.uid()));
