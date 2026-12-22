-- 06_seed.sql: sample data for testing only
-- Create your Supabase login first: the admin row links to the oldest auth user.
insert into personnel (staff_id, auth_user_id, manager_id, full_name, email, phone, role, specialization, shift, salary) values
('a0000000-0000-0000-0000-000000000001', (select id from auth.users order by created_at limit 1), null,
  'Gym Admin', 'admin@rackhouse.test', '0300-1111111', 'admin', null, 'Morning', 120000),
('a0000000-0000-0000-0000-000000000002', null, 'a0000000-0000-0000-0000-000000000001',
  'Hamza Qureshi', 'hamza@rackhouse.test', '0300-2222222', 'trainer', 'Strength', 'Morning', 70000),
('a0000000-0000-0000-0000-000000000003', null, 'a0000000-0000-0000-0000-000000000001',
  'Ayesha Malik', 'ayesha@rackhouse.test', '0300-3333333', 'trainer', 'Cardio', 'Evening', 68000),
('a0000000-0000-0000-0000-000000000004', null, 'a0000000-0000-0000-0000-000000000001',
  'Bilal Raza', 'bilal@rackhouse.test', '0300-4444444', 'receptionist', null, 'Morning', 45000),
('a0000000-0000-0000-0000-000000000005', null, 'a0000000-0000-0000-0000-000000000002',
  'Sana Iqbal', 'sana@rackhouse.test', '0300-5555555', 'trainer', 'Yoga', 'Evening', 55000);

insert into membership_plans (plan_id, plan_name, duration_days, price, includes_personal_trainer) values
('b0000000-0000-0000-0000-000000000001', 'Monthly', 30, 3000, false),
('b0000000-0000-0000-0000-000000000002', 'Quarterly', 90, 8000, false),
('b0000000-0000-0000-0000-000000000003', 'Monthly with trainer', 30, 6000, true);

insert into members (member_id, trainer_id, full_name, email, phone, gender, date_of_birth, fitness_goal, join_date) values
('c0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000002', 'Ali Hassan', 'ali@member.test', '0311-0000001', 'male', '2001-03-14', 'Bulk', current_date - 120),
('c0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000003', 'Sara Khan', 'sara@member.test', '0311-0000002', 'female', '1999-07-02', 'Fat loss', current_date - 90),
('c0000000-0000-0000-0000-000000000003', null, 'Usman Tariq', 'usman@member.test', '0311-0000003', 'male', '2000-11-21', 'Stamina', current_date - 150),
('c0000000-0000-0000-0000-000000000004', 'a0000000-0000-0000-0000-000000000002', 'Hira Noor', 'hira@member.test', '0311-0000004', 'female', '2002-01-30', 'Strength', current_date - 5),
('c0000000-0000-0000-0000-000000000005', null, 'Zain Abbas', 'zain@member.test', '0311-0000005', 'male', '1998-09-09', 'General fitness', current_date - 20),
('c0000000-0000-0000-0000-000000000006', null, 'Maryam Aslam', 'maryam@member.test', '0311-0000006', 'female', '2003-05-18', 'Flexibility', current_date - 1);

insert into payments (member_id, plan_id, recorded_by, amount_paid, payment_method, payment_date, valid_until) values
('c0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000004', 3000, 'cash', current_date - 75, current_date - 45),
('c0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000004', 3000, 'cash', current_date - 45, current_date - 15),
('c0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000004', 3000, 'card', current_date - 15, current_date + 15),
('c0000000-0000-0000-0000-000000000002', 'b0000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000004', 6000, 'online', current_date - 50, current_date - 20),
('c0000000-0000-0000-0000-000000000002', 'b0000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000004', 6000, 'online', current_date - 20, current_date + 10),
('c0000000-0000-0000-0000-000000000003', 'b0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000004', 3000, 'cash', current_date - 100, current_date - 70),
('c0000000-0000-0000-0000-000000000004', 'b0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000001', 8000, 'bank_transfer', current_date, current_date + 90),
('c0000000-0000-0000-0000-000000000005', 'b0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000004', 3000, 'cash', current_date - 5, current_date + 25);

insert into member_attendance (member_id, check_in_time, check_out_time) values
('c0000000-0000-0000-0000-000000000001', now() - interval '1 day', now() - interval '1 day' + interval '90 minutes'),
('c0000000-0000-0000-0000-000000000001', now() - interval '3 days', now() - interval '3 days' + interval '80 minutes'),
('c0000000-0000-0000-0000-000000000001', now() - interval '5 days', now() - interval '5 days' + interval '70 minutes'),
('c0000000-0000-0000-0000-000000000001', now() - interval '8 days', now() - interval '8 days' + interval '60 minutes'),
('c0000000-0000-0000-0000-000000000002', now() - interval '2 days', now() - interval '2 days' + interval '60 minutes'),
('c0000000-0000-0000-0000-000000000002', now() - interval '4 days', now() - interval '4 days' + interval '55 minutes'),
('c0000000-0000-0000-0000-000000000002', now() - interval '6 days', now() - interval '6 days' + interval '65 minutes'),
('c0000000-0000-0000-0000-000000000004', now() - interval '2 hours', null),
('c0000000-0000-0000-0000-000000000005', now() - interval '10 days', now() - interval '10 days' + interval '45 minutes');

insert into workout_plans (member_id, trainer_id, title, routine_details, daily_calorie_target, diet_notes) values
('c0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000002', 'Push pull legs', '3 day split, progressive overload', 3200, 'High protein'),
('c0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000003', 'Cardio and core', '4 days cardio, 2 days core', 1800, 'Calorie deficit');

insert into equipment (equipment_id, equipment_name, category, purchase_date, condition_status) values
('e0000000-0000-0000-0000-000000000001', 'Treadmill T1', 'Cardio', '2024-02-10', 'operational'),
('e0000000-0000-0000-0000-000000000002', 'Treadmill T2', 'Cardio', '2024-02-10', 'needs_maintenance'),
('e0000000-0000-0000-0000-000000000003', 'Power rack', 'Strength', '2023-08-01', 'operational'),
('e0000000-0000-0000-0000-000000000004', 'Rowing machine', 'Cardio', '2025-01-20', 'out_of_order');

insert into equipment_logs (equipment_id, reported_by, issue_description, repair_cost, resolved) values
('e0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000004', 'Belt slips at high speed', 0, false),
('e0000000-0000-0000-0000-000000000004', 'a0000000-0000-0000-0000-000000000004', 'Display not working', 4500, false),
('e0000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000002', 'Safety pin replaced', 800, true);
