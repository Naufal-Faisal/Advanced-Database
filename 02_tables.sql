-- 02_tables.sql: table definitions (PK, FK, NOT NULL, DEFAULT)
create table personnel (
  staff_id       uuid primary key default gen_random_uuid(),
  auth_user_id   uuid references auth.users (id) on delete set null,
  manager_id     uuid references personnel (staff_id) on delete set null,
  full_name      text not null,
  email          text not null,
  phone          text,
  role           staff_role not null,
  specialization text,
  shift          text,
  salary         numeric(10, 2),
  is_active      boolean not null default true,
  hire_date      date not null default current_date
);

create table membership_plans (
  plan_id                   uuid primary key default gen_random_uuid(),
  plan_name                 text not null,
  duration_days             integer not null,
  price                     numeric(10, 2) not null,
  includes_personal_trainer boolean not null default false
);

create table members (
  member_id     uuid primary key default gen_random_uuid(),
  auth_user_id  uuid references auth.users (id) on delete set null,
  trainer_id    uuid references personnel (staff_id) on delete set null,
  full_name     text not null,
  email         text not null,
  phone         text,
  gender        text,
  date_of_birth date,
  fitness_goal  text,
  join_date     date not null default current_date,
  expiry_date   date,
  status        member_status not null default 'active'
);

create table payments (
  payment_id     uuid primary key default gen_random_uuid(),
  member_id      uuid not null references members (member_id) on delete cascade,
  plan_id        uuid not null references membership_plans (plan_id) on delete restrict,
  recorded_by    uuid references personnel (staff_id) on delete set null,
  amount_paid    numeric(10, 2) not null,
  payment_method text not null,
  payment_date   date not null default current_date,
  valid_until    date not null
);

create table member_attendance (
  attendance_id  uuid primary key default gen_random_uuid(),
  member_id      uuid not null references members (member_id) on delete cascade,
  check_in_time  timestamptz not null default now(),
  check_out_time timestamptz
);

create table workout_plans (
  workout_plan_id      uuid primary key default gen_random_uuid(),
  member_id            uuid not null references members (member_id) on delete cascade,
  trainer_id           uuid references personnel (staff_id) on delete set null,
  title                text not null,
  routine_details      text,
  daily_calorie_target integer,
  diet_notes           text,
  created_at           timestamptz not null default now()
);

create table equipment (
  equipment_id     uuid primary key default gen_random_uuid(),
  equipment_name   text not null,
  category         text,
  purchase_date    date,
  condition_status equipment_condition not null default 'operational'
);

create table equipment_logs (
  log_id            uuid primary key default gen_random_uuid(),
  equipment_id      uuid not null references equipment (equipment_id) on delete cascade,
  reported_by       uuid references personnel (staff_id) on delete set null,
  issue_description text not null,
  repair_cost       numeric(10, 2) not null default 0,
  resolved          boolean not null default false,
  reported_at       timestamptz not null default now()
);

create table audit.payment_log (
  log_id      bigint generated always as identity primary key,
  payment_id  uuid not null,
  member_id   uuid not null,
  amount_paid numeric(10, 2) not null,
  logged_at   timestamptz not null default now()
);
