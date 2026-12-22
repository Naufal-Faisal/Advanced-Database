-- 04_queries_views.sql: joins, subqueries, CTEs and views used by the Reports and Overview pages

-- INNER JOIN + LEFT JOIN
create view v_payment_ledger with (security_invoker = true) as
select p.payment_id, p.payment_date, m.full_name as member_name, pl.plan_name,
       p.amount_paid, p.payment_method, p.valid_until,
       coalesce(s.full_name, 'Not recorded') as recorded_by
from payments p
join members m on m.member_id = p.member_id
join membership_plans pl on pl.plan_id = p.plan_id
left join personnel s on s.staff_id = p.recorded_by;

-- LEFT JOIN + GROUP BY + COALESCE
create view v_member_summary with (security_invoker = true) as
select m.member_id, m.full_name, m.status, m.expiry_date,
       coalesce(t.full_name, 'Unassigned') as trainer_name,
       count(p.payment_id) as payments_made,
       coalesce(sum(p.amount_paid), 0) as total_paid,
       (select max(a.check_in_time) from member_attendance a where a.member_id = m.member_id) as last_visit
from members m
left join personnel t on t.staff_id = m.trainer_id
left join payments p on p.member_id = m.member_id
group by m.member_id, t.full_name;

-- SELF JOIN (employee and manager)
create view v_staff_hierarchy with (security_invoker = true) as
select e.staff_id, e.full_name as employee, e.role,
       coalesce(b.full_name, 'No manager') as manager
from personnel e
left join personnel b on b.staff_id = e.manager_id;

-- FULL OUTER JOIN (trainers without members and members without a trainer)
create view v_trainer_assignments with (security_invoker = true) as
select coalesce(t.full_name, 'No trainer') as trainer_name,
       coalesce(m.full_name, 'No members') as member_name
from (select staff_id, full_name from personnel where role = 'trainer' and is_active) t
full outer join members m on m.trainer_id = t.staff_id;

-- GROUP BY + HAVING
create view v_repeat_payers with (security_invoker = true) as
select m.member_id, m.full_name,
       count(p.payment_id) as payments_made,
       sum(p.amount_paid) as total_paid
from members m
join payments p on p.member_id = m.member_id
group by m.member_id, m.full_name
having count(p.payment_id) > 1;

-- Correlated subquery with NOT EXISTS
create view v_members_without_workout with (security_invoker = true) as
select m.member_id, m.full_name, m.fitness_goal,
       coalesce(t.full_name, 'Unassigned') as trainer_name
from members m
left join personnel t on t.staff_id = m.trainer_id
where m.status = 'active'
  and not exists (select 1 from workout_plans w where w.member_id = m.member_id);

-- Regular CTE
create view v_plan_revenue with (security_invoker = true) as
with plan_totals as (
  select plan_id, count(*) as sales, sum(amount_paid) as revenue
  from payments
  group by plan_id
)
select pl.plan_name, pl.price,
       coalesce(pt.sales, 0) as sales,
       coalesce(pt.revenue, 0) as revenue
from membership_plans pl
left join plan_totals pt on pt.plan_id = pl.plan_id;

-- Recursive CTE (reporting chain, guarded against cycles)
create view v_staff_tree with (security_invoker = true) as
with recursive tree as (
  select staff_id, full_name, role, 0 as depth, full_name::text as path
  from personnel
  where manager_id is null
  union all
  select p.staff_id, p.full_name, p.role, t.depth + 1, t.path || ' > ' || p.full_name
  from personnel p
  join tree t on p.manager_id = t.staff_id
  where t.depth < 10
)
select staff_id, full_name, role, depth, path from tree;

create view v_monthly_revenue with (security_invoker = true) as
select date_trunc('month', payment_date)::date as month,
       count(*) as payments,
       sum(amount_paid) as revenue
from payments
group by date_trunc('month', payment_date);

create view v_equipment_health with (security_invoker = true) as
select e.equipment_id, e.equipment_name, e.category, e.condition_status,
       count(l.log_id) filter (where not l.resolved) as open_issues,
       coalesce(sum(l.repair_cost), 0) as total_repair_cost
from equipment e
left join equipment_logs l on l.equipment_id = e.equipment_id
group by e.equipment_id;
