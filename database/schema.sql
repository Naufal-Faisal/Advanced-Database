-- 01_schema.sql: custom schema and ENUM types
create schema audit;

create type staff_role as enum ('admin', 'trainer', 'receptionist', 'maintenance');
create type member_status as enum ('active', 'expired', 'suspended');
create type equipment_condition as enum ('operational', 'needs_maintenance', 'out_of_order');
