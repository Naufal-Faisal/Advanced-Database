-- 03_rules.sql: named UNIQUE and CHECK constraints
alter table personnel
  add constraint uq_personnel_email unique (email),
  add constraint uq_personnel_auth_user unique (auth_user_id),
  add constraint chk_personnel_salary check (salary is null or salary >= 0),
  add constraint chk_personnel_not_own_manager check (manager_id <> staff_id);

alter table membership_plans
  add constraint uq_plan_name unique (plan_name),
  add constraint chk_plan_duration check (duration_days > 0),
  add constraint chk_plan_price check (price >= 0);

alter table members
  add constraint uq_members_email unique (email),
  add constraint uq_members_auth_user unique (auth_user_id),
  add constraint chk_members_gender check (gender is null or gender in ('male', 'female', 'other')),
  add constraint chk_members_expiry check (expiry_date is null or expiry_date >= join_date);

alter table payments
  add constraint chk_payment_amount check (amount_paid >= 0),
  add constraint chk_payment_method check (payment_method in ('cash', 'card', 'bank_transfer', 'online')),
  add constraint chk_payment_validity check (valid_until >= payment_date);

alter table member_attendance
  add constraint chk_attendance_times check (check_out_time is null or check_out_time >= check_in_time);

alter table workout_plans
  add constraint chk_workout_calories check (daily_calorie_target is null or daily_calorie_target > 0);

alter table equipment_logs
  add constraint chk_repair_cost check (repair_cost >= 0);
