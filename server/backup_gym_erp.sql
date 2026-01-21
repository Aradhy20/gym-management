--
-- PostgreSQL database dump
--

\restrict cJpGihkXea2NiCPOBFvPVBWhbKx6Eqg0HfzKy2jegmE5leqzScFUiGTpAJNVkEG

-- Dumped from database version 18.1
-- Dumped by pg_dump version 18.1

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

ALTER TABLE IF EXISTS ONLY public.workout_plans DROP CONSTRAINT IF EXISTS workout_plans_creator_id_fkey;
ALTER TABLE IF EXISTS ONLY public.workout_plan_details DROP CONSTRAINT IF EXISTS workout_plan_details_workout_plan_id_fkey;
ALTER TABLE IF EXISTS ONLY public.workout_plan_details DROP CONSTRAINT IF EXISTS workout_plan_details_exercise_id_fkey;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_shift_id_fkey;
ALTER TABLE IF EXISTS ONLY public.user_roles DROP CONSTRAINT IF EXISTS user_roles_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.user_roles DROP CONSTRAINT IF EXISTS user_roles_role_id_fkey;
ALTER TABLE IF EXISTS ONLY public.user_branches DROP CONSTRAINT IF EXISTS user_branches_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.user_branches DROP CONSTRAINT IF EXISTS user_branches_branch_id_fkey;
ALTER TABLE IF EXISTS ONLY public.user_branches DROP CONSTRAINT IF EXISTS user_branches_assigned_by_fkey;
ALTER TABLE IF EXISTS ONLY public.user_branch_access DROP CONSTRAINT IF EXISTS user_branch_access_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.user_branch_access DROP CONSTRAINT IF EXISTS user_branch_access_branch_id_fkey;
ALTER TABLE IF EXISTS ONLY public.subscriptions DROP CONSTRAINT IF EXISTS subscriptions_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.subscriptions DROP CONSTRAINT IF EXISTS subscriptions_package_id_fkey;
ALTER TABLE IF EXISTS ONLY public.subscription_freezes DROP CONSTRAINT IF EXISTS subscription_freezes_subscription_id_fkey;
ALTER TABLE IF EXISTS ONLY public.shifts DROP CONSTRAINT IF EXISTS shifts_branch_id_fkey;
ALTER TABLE IF EXISTS ONLY public.role_permissions DROP CONSTRAINT IF EXISTS role_permissions_role_id_fkey;
ALTER TABLE IF EXISTS ONLY public.role_permissions DROP CONSTRAINT IF EXISTS role_permissions_permission_id_fkey;
ALTER TABLE IF EXISTS ONLY public.payments DROP CONSTRAINT IF EXISTS payments_invoice_id_fkey;
ALTER TABLE IF EXISTS ONLY public.packages DROP CONSTRAINT IF EXISTS packages_branch_id_fkey;
ALTER TABLE IF EXISTS ONLY public.member_workout_assignments DROP CONSTRAINT IF EXISTS member_workout_assignments_workout_plan_id_fkey;
ALTER TABLE IF EXISTS ONLY public.member_workout_assignments DROP CONSTRAINT IF EXISTS member_workout_assignments_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.member_workout_assignments DROP CONSTRAINT IF EXISTS member_workout_assignments_assigned_by_fkey;
ALTER TABLE IF EXISTS ONLY public.member_diet_assignments DROP CONSTRAINT IF EXISTS member_diet_assignments_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.member_diet_assignments DROP CONSTRAINT IF EXISTS member_diet_assignments_diet_plan_id_fkey;
ALTER TABLE IF EXISTS ONLY public.member_diet_assignments DROP CONSTRAINT IF EXISTS member_diet_assignments_assigned_by_fkey;
ALTER TABLE IF EXISTS ONLY public.invoices DROP CONSTRAINT IF EXISTS invoices_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.invoices DROP CONSTRAINT IF EXISTS invoices_subscription_id_fkey;
ALTER TABLE IF EXISTS ONLY public.diet_plans DROP CONSTRAINT IF EXISTS diet_plans_creator_id_fkey;
ALTER TABLE IF EXISTS ONLY public.diet_plan_details DROP CONSTRAINT IF EXISTS diet_plan_details_food_id_fkey;
ALTER TABLE IF EXISTS ONLY public.diet_plan_details DROP CONSTRAINT IF EXISTS diet_plan_details_diet_plan_id_fkey;
ALTER TABLE IF EXISTS ONLY public.device_shift_groups DROP CONSTRAINT IF EXISTS device_shift_groups_shift_id_fkey;
ALTER TABLE IF EXISTS ONLY public.device_shift_groups DROP CONSTRAINT IF EXISTS device_shift_groups_device_id_fkey;
ALTER TABLE IF EXISTS ONLY public.device_membership DROP CONSTRAINT IF EXISTS device_membership_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.device_membership DROP CONSTRAINT IF EXISTS device_membership_shift_id_fkey;
ALTER TABLE IF EXISTS ONLY public.device_membership DROP CONSTRAINT IF EXISTS device_membership_device_id_fkey;
ALTER TABLE IF EXISTS ONLY public.cancellation_requests DROP CONSTRAINT IF EXISTS cancellation_requests_subscription_id_fkey;
ALTER TABLE IF EXISTS ONLY public.cancellation_requests DROP CONSTRAINT IF EXISTS cancellation_requests_requested_by_fkey;
ALTER TABLE IF EXISTS ONLY public.cancellation_requests DROP CONSTRAINT IF EXISTS cancellation_requests_approved_by_fkey;
ALTER TABLE IF EXISTS ONLY public.branch_devices DROP CONSTRAINT IF EXISTS branch_devices_device_id_fkey;
ALTER TABLE IF EXISTS ONLY public.branch_devices DROP CONSTRAINT IF EXISTS branch_devices_branch_id_fkey;
ALTER TABLE IF EXISTS ONLY public.attendance_logs DROP CONSTRAINT IF EXISTS attendance_logs_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.attendance_logs DROP CONSTRAINT IF EXISTS attendance_logs_device_id_fkey;
DROP INDEX IF EXISTS public.users_email_key;
DROP INDEX IF EXISTS public.users_biometric_id_key;
DROP INDEX IF EXISTS public.users_auth_user_id_key;
DROP INDEX IF EXISTS public.roles_name_key;
DROP INDEX IF EXISTS public.permissions_slug_key;
DROP INDEX IF EXISTS public.invoices_invoice_number_key;
DROP INDEX IF EXISTS public.idx_users_member_type;
DROP INDEX IF EXISTS public.idx_users_email;
DROP INDEX IF EXISTS public.idx_subscriptions_user;
DROP INDEX IF EXISTS public.idx_subscriptions_status;
DROP INDEX IF EXISTS public.idx_subscription_freezes_subscription_id;
DROP INDEX IF EXISTS public.idx_payments_invoice_id;
DROP INDEX IF EXISTS public.idx_invoices_user_id;
DROP INDEX IF EXISTS public.idx_invoices_subscription_id;
DROP INDEX IF EXISTS public.idx_invoices_invoice_number;
DROP INDEX IF EXISTS public.idx_cancellation_requests_subscription_id;
DROP INDEX IF EXISTS public.idx_cancellation_requests_status;
DROP INDEX IF EXISTS public.gym_branches_code_key;
DROP INDEX IF EXISTS public.device_shift_groups_device_id_shift_id_key;
DROP INDEX IF EXISTS public.device_shift_groups_device_id_group_id_key;
DROP INDEX IF EXISTS public.device_membership_user_id_device_id_key;
DROP INDEX IF EXISTS public.attendance_logs_user_id_punch_time_key;
ALTER TABLE IF EXISTS ONLY public.workout_plans DROP CONSTRAINT IF EXISTS workout_plans_pkey;
ALTER TABLE IF EXISTS ONLY public.workout_plan_details DROP CONSTRAINT IF EXISTS workout_plan_details_pkey;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_pkey;
ALTER TABLE IF EXISTS ONLY public.user_roles DROP CONSTRAINT IF EXISTS user_roles_pkey;
ALTER TABLE IF EXISTS ONLY public.user_branches DROP CONSTRAINT IF EXISTS user_branches_pkey;
ALTER TABLE IF EXISTS ONLY public.user_branch_access DROP CONSTRAINT IF EXISTS user_branch_access_pkey;
ALTER TABLE IF EXISTS ONLY public.subscriptions DROP CONSTRAINT IF EXISTS subscriptions_pkey;
ALTER TABLE IF EXISTS ONLY public.subscription_freezes DROP CONSTRAINT IF EXISTS subscription_freezes_pkey;
ALTER TABLE IF EXISTS ONLY public.shifts DROP CONSTRAINT IF EXISTS shifts_pkey;
ALTER TABLE IF EXISTS ONLY public.roles DROP CONSTRAINT IF EXISTS roles_pkey;
ALTER TABLE IF EXISTS ONLY public.role_permissions DROP CONSTRAINT IF EXISTS role_permissions_pkey;
ALTER TABLE IF EXISTS ONLY public.permissions DROP CONSTRAINT IF EXISTS permissions_pkey;
ALTER TABLE IF EXISTS ONLY public.payments DROP CONSTRAINT IF EXISTS payments_pkey;
ALTER TABLE IF EXISTS ONLY public.packages DROP CONSTRAINT IF EXISTS packages_pkey;
ALTER TABLE IF EXISTS ONLY public.member_workout_assignments DROP CONSTRAINT IF EXISTS member_workout_assignments_pkey;
ALTER TABLE IF EXISTS ONLY public.member_diet_assignments DROP CONSTRAINT IF EXISTS member_diet_assignments_pkey;
ALTER TABLE IF EXISTS ONLY public.invoices DROP CONSTRAINT IF EXISTS invoices_pkey;
ALTER TABLE IF EXISTS ONLY public.gym_branches DROP CONSTRAINT IF EXISTS gym_branches_pkey;
ALTER TABLE IF EXISTS ONLY public.food_library DROP CONSTRAINT IF EXISTS food_library_pkey;
ALTER TABLE IF EXISTS ONLY public.exercise_library DROP CONSTRAINT IF EXISTS exercise_library_pkey;
ALTER TABLE IF EXISTS ONLY public.diet_plans DROP CONSTRAINT IF EXISTS diet_plans_pkey;
ALTER TABLE IF EXISTS ONLY public.diet_plan_details DROP CONSTRAINT IF EXISTS diet_plan_details_pkey;
ALTER TABLE IF EXISTS ONLY public.device_sync_logs DROP CONSTRAINT IF EXISTS device_sync_logs_pkey;
ALTER TABLE IF EXISTS ONLY public.device_shift_groups DROP CONSTRAINT IF EXISTS device_shift_groups_pkey;
ALTER TABLE IF EXISTS ONLY public.device_membership DROP CONSTRAINT IF EXISTS device_membership_pkey;
ALTER TABLE IF EXISTS ONLY public.cancellation_requests DROP CONSTRAINT IF EXISTS cancellation_requests_pkey;
ALTER TABLE IF EXISTS ONLY public.branch_devices DROP CONSTRAINT IF EXISTS branch_devices_pkey;
ALTER TABLE IF EXISTS ONLY public.biometric_devices DROP CONSTRAINT IF EXISTS biometric_devices_pkey;
ALTER TABLE IF EXISTS ONLY public.attendance_logs DROP CONSTRAINT IF EXISTS attendance_logs_pkey;
ALTER TABLE IF EXISTS ONLY public._prisma_migrations DROP CONSTRAINT IF EXISTS _prisma_migrations_pkey;
ALTER TABLE IF EXISTS public.workout_plans ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.workout_plan_details ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.users ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.subscriptions ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.subscription_freezes ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.shifts ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.roles ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.permissions ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.payments ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.packages ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.member_workout_assignments ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.member_diet_assignments ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.invoices ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.gym_branches ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.food_library ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.exercise_library ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.diet_plans ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.diet_plan_details ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.device_sync_logs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.device_shift_groups ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.device_membership ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.cancellation_requests ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.biometric_devices ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.attendance_logs ALTER COLUMN id DROP DEFAULT;
DROP SEQUENCE IF EXISTS public.workout_plans_id_seq;
DROP TABLE IF EXISTS public.workout_plans;
DROP SEQUENCE IF EXISTS public.workout_plan_details_id_seq;
DROP TABLE IF EXISTS public.workout_plan_details;
DROP SEQUENCE IF EXISTS public.users_id_seq;
DROP TABLE IF EXISTS public.users;
DROP TABLE IF EXISTS public.user_roles;
DROP TABLE IF EXISTS public.user_branches;
DROP TABLE IF EXISTS public.user_branch_access;
DROP SEQUENCE IF EXISTS public.subscriptions_id_seq;
DROP TABLE IF EXISTS public.subscriptions;
DROP SEQUENCE IF EXISTS public.subscription_freezes_id_seq;
DROP TABLE IF EXISTS public.subscription_freezes;
DROP SEQUENCE IF EXISTS public.shifts_id_seq;
DROP TABLE IF EXISTS public.shifts;
DROP SEQUENCE IF EXISTS public.roles_id_seq;
DROP TABLE IF EXISTS public.roles;
DROP TABLE IF EXISTS public.role_permissions;
DROP SEQUENCE IF EXISTS public.permissions_id_seq;
DROP TABLE IF EXISTS public.permissions;
DROP SEQUENCE IF EXISTS public.payments_id_seq;
DROP TABLE IF EXISTS public.payments;
DROP SEQUENCE IF EXISTS public.packages_id_seq;
DROP TABLE IF EXISTS public.packages;
DROP SEQUENCE IF EXISTS public.member_workout_assignments_id_seq;
DROP TABLE IF EXISTS public.member_workout_assignments;
DROP SEQUENCE IF EXISTS public.member_diet_assignments_id_seq;
DROP TABLE IF EXISTS public.member_diet_assignments;
DROP SEQUENCE IF EXISTS public.invoices_id_seq;
DROP TABLE IF EXISTS public.invoices;
DROP SEQUENCE IF EXISTS public.gym_branches_id_seq;
DROP TABLE IF EXISTS public.gym_branches;
DROP SEQUENCE IF EXISTS public.food_library_id_seq;
DROP TABLE IF EXISTS public.food_library;
DROP SEQUENCE IF EXISTS public.exercise_library_id_seq;
DROP TABLE IF EXISTS public.exercise_library;
DROP SEQUENCE IF EXISTS public.diet_plans_id_seq;
DROP TABLE IF EXISTS public.diet_plans;
DROP SEQUENCE IF EXISTS public.diet_plan_details_id_seq;
DROP TABLE IF EXISTS public.diet_plan_details;
DROP SEQUENCE IF EXISTS public.device_sync_logs_id_seq;
DROP TABLE IF EXISTS public.device_sync_logs;
DROP SEQUENCE IF EXISTS public.device_shift_groups_id_seq;
DROP TABLE IF EXISTS public.device_shift_groups;
DROP SEQUENCE IF EXISTS public.device_membership_id_seq;
DROP TABLE IF EXISTS public.device_membership;
DROP SEQUENCE IF EXISTS public.cancellation_requests_id_seq;
DROP TABLE IF EXISTS public.cancellation_requests;
DROP TABLE IF EXISTS public.branch_devices;
DROP SEQUENCE IF EXISTS public.biometric_devices_id_seq;
DROP TABLE IF EXISTS public.biometric_devices;
DROP SEQUENCE IF EXISTS public.attendance_logs_id_seq;
DROP TABLE IF EXISTS public.attendance_logs;
DROP TABLE IF EXISTS public._prisma_migrations;
DROP TYPE IF EXISTS public.user_role;
DROP TYPE IF EXISTS public.unit_type;
DROP TYPE IF EXISTS public.sub_status;
DROP TYPE IF EXISTS public.payment_method;
DROP TYPE IF EXISTS public.member_type;
DROP TYPE IF EXISTS public.gender_type;
DROP TYPE IF EXISTS public.device_direction;
DROP TYPE IF EXISTS public.day_of_week;
-- *not* dropping schema, since initdb creates it
--
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

-- *not* creating schema, since initdb creates it


--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA public IS '';


--
-- Name: day_of_week; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.day_of_week AS ENUM (
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday'
);


--
-- Name: device_direction; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.device_direction AS ENUM (
    'IN',
    'OUT',
    'BOTH'
);


--
-- Name: gender_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.gender_type AS ENUM (
    'Male',
    'Female',
    'Other'
);


--
-- Name: member_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.member_type AS ENUM (
    'Student',
    'Employee',
    'Relative'
);


--
-- Name: payment_method; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.payment_method AS ENUM (
    'cash',
    'card',
    'upi',
    'bank_transfer'
);


--
-- Name: sub_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.sub_status AS ENUM (
    'active',
    'frozen',
    'expired',
    'cancelled',
    'upcoming'
);


--
-- Name: unit_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.unit_type AS ENUM (
    'g',
    'ml',
    'piece',
    'cup'
);


--
-- Name: user_role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.user_role AS ENUM (
    'super_admin',
    'branch_manager',
    'trainer',
    'member'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: _prisma_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public._prisma_migrations (
    id character varying(36) NOT NULL,
    checksum character varying(64) NOT NULL,
    finished_at timestamp with time zone,
    migration_name character varying(255) NOT NULL,
    logs text,
    rolled_back_at timestamp with time zone,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    applied_steps_count integer DEFAULT 0 NOT NULL
);


--
-- Name: attendance_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.attendance_logs (
    id integer NOT NULL,
    user_id integer,
    device_id integer,
    punch_time timestamp(6) with time zone NOT NULL,
    punch_type character varying(50) DEFAULT 'General'::character varying,
    raw_data text,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: attendance_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.attendance_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: attendance_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.attendance_logs_id_seq OWNED BY public.attendance_logs.id;


--
-- Name: biometric_devices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.biometric_devices (
    id integer NOT NULL,
    device_name character varying(100) NOT NULL,
    device_type character varying(50),
    location character varying(100),
    ip_address character varying(50),
    port integer DEFAULT 4370,
    username character varying(100),
    password character varying(100),
    is_active boolean DEFAULT true,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP,
    serial_number character varying(100),
    last_sync_time timestamp(6) with time zone,
    direction public.device_direction DEFAULT 'BOTH'::public.device_direction,
    backup_ip_address character varying(50)
);


--
-- Name: biometric_devices_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.biometric_devices_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: biometric_devices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.biometric_devices_id_seq OWNED BY public.biometric_devices.id;


--
-- Name: branch_devices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.branch_devices (
    branch_id integer NOT NULL,
    device_id integer NOT NULL,
    is_primary boolean DEFAULT false,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: cancellation_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cancellation_requests (
    id integer NOT NULL,
    subscription_id integer NOT NULL,
    reason text,
    requested_by integer NOT NULL,
    status character varying(20) DEFAULT 'pending'::character varying,
    approved_by integer,
    request_proof_url text,
    approval_proof_url text,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: cancellation_requests_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.cancellation_requests_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: cancellation_requests_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.cancellation_requests_id_seq OWNED BY public.cancellation_requests.id;


--
-- Name: device_membership; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.device_membership (
    id integer NOT NULL,
    user_id integer NOT NULL,
    device_id integer NOT NULL,
    group_id integer DEFAULT 1,
    is_blocked boolean DEFAULT false,
    last_synced_at timestamp(6) with time zone,
    last_push_result text,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP,
    shift_id integer
);


--
-- Name: device_membership_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.device_membership_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: device_membership_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.device_membership_id_seq OWNED BY public.device_membership.id;


--
-- Name: device_shift_groups; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.device_shift_groups (
    id integer NOT NULL,
    device_id integer NOT NULL,
    shift_id integer NOT NULL,
    group_id integer NOT NULL,
    is_active boolean DEFAULT true,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: device_shift_groups_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.device_shift_groups_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: device_shift_groups_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.device_shift_groups_id_seq OWNED BY public.device_shift_groups.id;


--
-- Name: device_sync_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.device_sync_logs (
    id integer NOT NULL,
    biometric_id character varying(50),
    command_type character varying(50),
    status character varying(20),
    response_message text,
    synced_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP,
    request_xml text,
    endpoint character varying(200)
);


--
-- Name: device_sync_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.device_sync_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: device_sync_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.device_sync_logs_id_seq OWNED BY public.device_sync_logs.id;


--
-- Name: diet_plan_details; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.diet_plan_details (
    id integer NOT NULL,
    diet_plan_id integer NOT NULL,
    food_id integer,
    custom_food_name character varying(150),
    day_name public.day_of_week NOT NULL,
    meal_time character varying(50) NOT NULL,
    quantity_amount numeric(5,2),
    quantity_unit public.unit_type,
    instructions text,
    sort_order integer
);


--
-- Name: diet_plan_details_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.diet_plan_details_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: diet_plan_details_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.diet_plan_details_id_seq OWNED BY public.diet_plan_details.id;


--
-- Name: diet_plans; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.diet_plans (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    creator_id integer,
    target_calories integer,
    description text,
    status boolean DEFAULT true,
    priority integer DEFAULT 0,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: diet_plans_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.diet_plans_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: diet_plans_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.diet_plans_id_seq OWNED BY public.diet_plans.id;


--
-- Name: exercise_library; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.exercise_library (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    muscle_group character varying(50),
    video_url text,
    instructions text,
    status boolean DEFAULT true,
    priority integer DEFAULT 0,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: exercise_library_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.exercise_library_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: exercise_library_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.exercise_library_id_seq OWNED BY public.exercise_library.id;


--
-- Name: food_library; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.food_library (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    base_quantity numeric(5,2) DEFAULT 100.00,
    base_unit public.unit_type DEFAULT 'g'::public.unit_type,
    calories numeric(6,2),
    protein_g numeric(5,2),
    carbs_g numeric(5,2),
    fats_g numeric(5,2),
    is_vegetarian boolean DEFAULT true,
    status boolean DEFAULT true,
    priority integer DEFAULT 0,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: food_library_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.food_library_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: food_library_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.food_library_id_seq OWNED BY public.food_library.id;


--
-- Name: gym_branches; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.gym_branches (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    code character varying(20) NOT NULL,
    address text,
    phone character varying(20),
    email character varying(100),
    manager_name character varying(100),
    status boolean DEFAULT true,
    priority integer DEFAULT 0,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: gym_branches_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.gym_branches_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: gym_branches_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.gym_branches_id_seq OWNED BY public.gym_branches.id;


--
-- Name: invoices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.invoices (
    id integer NOT NULL,
    invoice_number character varying(50) NOT NULL,
    user_id integer NOT NULL,
    subscription_id integer,
    subtotal numeric(10,2) NOT NULL,
    tax_amount numeric(10,2) DEFAULT 0.00,
    discount_amount numeric(10,2) DEFAULT 0.00,
    total_amount numeric(10,2) NOT NULL,
    paid_amount numeric(10,2) DEFAULT 0.00,
    due_amount numeric(10,2) DEFAULT 0.00,
    status character varying(20) DEFAULT 'Unpaid'::character varying,
    generated_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP,
    taxes jsonb DEFAULT '[]'::jsonb
);


--
-- Name: invoices_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.invoices_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: invoices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.invoices_id_seq OWNED BY public.invoices.id;


--
-- Name: member_diet_assignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.member_diet_assignments (
    id integer NOT NULL,
    user_id integer NOT NULL,
    diet_plan_id integer NOT NULL,
    assigned_by integer,
    start_date date NOT NULL,
    end_date date,
    is_active boolean DEFAULT true,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: member_diet_assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.member_diet_assignments_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: member_diet_assignments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.member_diet_assignments_id_seq OWNED BY public.member_diet_assignments.id;


--
-- Name: member_workout_assignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.member_workout_assignments (
    id integer NOT NULL,
    user_id integer NOT NULL,
    workout_plan_id integer NOT NULL,
    assigned_by integer,
    start_date date NOT NULL,
    end_date date,
    is_active boolean DEFAULT true,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: member_workout_assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.member_workout_assignments_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: member_workout_assignments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.member_workout_assignments_id_seq OWNED BY public.member_workout_assignments.id;


--
-- Name: packages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages (
    id integer NOT NULL,
    branch_id integer,
    name character varying(100) NOT NULL,
    duration_days integer NOT NULL,
    base_price numeric(10,2) NOT NULL,
    description text,
    status boolean DEFAULT true,
    priority integer DEFAULT 0,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: packages_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.packages_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: packages_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.packages_id_seq OWNED BY public.packages.id;


--
-- Name: payments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payments (
    id integer NOT NULL,
    invoice_id integer NOT NULL,
    amount numeric(10,2) NOT NULL,
    method public.payment_method NOT NULL,
    transaction_ref character varying(100),
    paid_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: payments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.payments_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: payments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.payments_id_seq OWNED BY public.payments.id;


--
-- Name: permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.permissions (
    id integer NOT NULL,
    slug character varying(100) NOT NULL,
    resource character varying(50) NOT NULL,
    action character varying(50) NOT NULL,
    description text,
    status boolean DEFAULT true,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.permissions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.permissions_id_seq OWNED BY public.permissions.id;


--
-- Name: role_permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.role_permissions (
    role_id integer NOT NULL,
    permission_id integer NOT NULL,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roles (
    id integer NOT NULL,
    name character varying(50) NOT NULL,
    display_name character varying(100),
    description text,
    status boolean DEFAULT true,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- Name: shifts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.shifts (
    id integer NOT NULL,
    branch_id integer,
    name character varying(100) NOT NULL,
    start_time time(6) without time zone NOT NULL,
    end_time time(6) without time zone NOT NULL,
    description text,
    status boolean DEFAULT true,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: shifts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.shifts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: shifts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.shifts_id_seq OWNED BY public.shifts.id;


--
-- Name: subscription_freezes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.subscription_freezes (
    id integer NOT NULL,
    subscription_id integer NOT NULL,
    freeze_date timestamp(6) with time zone NOT NULL,
    unfreeze_date timestamp(6) with time zone,
    days_frozen integer,
    reason text,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: subscription_freezes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.subscription_freezes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: subscription_freezes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.subscription_freezes_id_seq OWNED BY public.subscription_freezes.id;


--
-- Name: subscriptions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.subscriptions (
    id integer NOT NULL,
    user_id integer NOT NULL,
    package_id integer NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    status public.sub_status DEFAULT 'active'::public.sub_status,
    frozen_start_date date,
    frozen_end_date date,
    freeze_reason text,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: subscriptions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.subscriptions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: subscriptions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.subscriptions_id_seq OWNED BY public.subscriptions.id;


--
-- Name: user_branch_access; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_branch_access (
    user_id integer NOT NULL,
    branch_id integer NOT NULL,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: user_branches; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_branches (
    user_id integer NOT NULL,
    branch_id integer NOT NULL,
    assigned_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP,
    assigned_by integer
);


--
-- Name: user_roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_roles (
    user_id integer NOT NULL,
    role_id integer NOT NULL,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id integer NOT NULL,
    auth_user_id uuid,
    email character varying(150) NOT NULL,
    password_hash character varying(255),
    first_name character varying(50) NOT NULL,
    last_name character varying(50),
    phone character varying(20),
    member_type public.member_type,
    university_code character varying(50),
    sponsor_employee_code character varying(50),
    relationship_type character varying(100),
    dob date,
    gender public.gender_type,
    address text,
    emergency_contact_name character varying(100),
    emergency_contact_phone character varying(20),
    height_cm numeric(5,2),
    weight_kg numeric(5,2),
    blood_group character varying(5),
    medical_history text,
    profile_photo_url text,
    is_active boolean DEFAULT true,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP,
    shift_id integer,
    biometric_id character varying(50),
    current_year character varying(20),
    department character varying(100),
    designation character varying(100),
    enrollment_no character varying(50),
    father_name character varying(100),
    program character varying(100)
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: workout_plan_details; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.workout_plan_details (
    id integer NOT NULL,
    workout_plan_id integer NOT NULL,
    exercise_id integer NOT NULL,
    day_name public.day_of_week NOT NULL,
    sets integer DEFAULT 3,
    reps character varying(20) DEFAULT '12'::character varying,
    rest_seconds integer DEFAULT 60,
    notes text,
    sort_order integer
);


--
-- Name: workout_plan_details_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.workout_plan_details_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: workout_plan_details_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.workout_plan_details_id_seq OWNED BY public.workout_plan_details.id;


--
-- Name: workout_plans; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.workout_plans (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    creator_id integer,
    difficulty_level character varying(20),
    status boolean DEFAULT true,
    priority integer DEFAULT 0,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: workout_plans_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.workout_plans_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: workout_plans_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.workout_plans_id_seq OWNED BY public.workout_plans.id;


--
-- Name: attendance_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs ALTER COLUMN id SET DEFAULT nextval('public.attendance_logs_id_seq'::regclass);


--
-- Name: biometric_devices id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.biometric_devices ALTER COLUMN id SET DEFAULT nextval('public.biometric_devices_id_seq'::regclass);


--
-- Name: cancellation_requests id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cancellation_requests ALTER COLUMN id SET DEFAULT nextval('public.cancellation_requests_id_seq'::regclass);


--
-- Name: device_membership id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_membership ALTER COLUMN id SET DEFAULT nextval('public.device_membership_id_seq'::regclass);


--
-- Name: device_shift_groups id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_shift_groups ALTER COLUMN id SET DEFAULT nextval('public.device_shift_groups_id_seq'::regclass);


--
-- Name: device_sync_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_sync_logs ALTER COLUMN id SET DEFAULT nextval('public.device_sync_logs_id_seq'::regclass);


--
-- Name: diet_plan_details id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plan_details ALTER COLUMN id SET DEFAULT nextval('public.diet_plan_details_id_seq'::regclass);


--
-- Name: diet_plans id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plans ALTER COLUMN id SET DEFAULT nextval('public.diet_plans_id_seq'::regclass);


--
-- Name: exercise_library id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exercise_library ALTER COLUMN id SET DEFAULT nextval('public.exercise_library_id_seq'::regclass);


--
-- Name: food_library id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.food_library ALTER COLUMN id SET DEFAULT nextval('public.food_library_id_seq'::regclass);


--
-- Name: gym_branches id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gym_branches ALTER COLUMN id SET DEFAULT nextval('public.gym_branches_id_seq'::regclass);


--
-- Name: invoices id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices ALTER COLUMN id SET DEFAULT nextval('public.invoices_id_seq'::regclass);


--
-- Name: member_diet_assignments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_diet_assignments ALTER COLUMN id SET DEFAULT nextval('public.member_diet_assignments_id_seq'::regclass);


--
-- Name: member_workout_assignments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_workout_assignments ALTER COLUMN id SET DEFAULT nextval('public.member_workout_assignments_id_seq'::regclass);


--
-- Name: packages id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages ALTER COLUMN id SET DEFAULT nextval('public.packages_id_seq'::regclass);


--
-- Name: payments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments ALTER COLUMN id SET DEFAULT nextval('public.payments_id_seq'::regclass);


--
-- Name: permissions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permissions ALTER COLUMN id SET DEFAULT nextval('public.permissions_id_seq'::regclass);


--
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- Name: shifts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shifts ALTER COLUMN id SET DEFAULT nextval('public.shifts_id_seq'::regclass);


--
-- Name: subscription_freezes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_freezes ALTER COLUMN id SET DEFAULT nextval('public.subscription_freezes_id_seq'::regclass);


--
-- Name: subscriptions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscriptions ALTER COLUMN id SET DEFAULT nextval('public.subscriptions_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Name: workout_plan_details id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plan_details ALTER COLUMN id SET DEFAULT nextval('public.workout_plan_details_id_seq'::regclass);


--
-- Name: workout_plans id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plans ALTER COLUMN id SET DEFAULT nextval('public.workout_plans_id_seq'::regclass);


--
-- Data for Name: _prisma_migrations; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public._prisma_migrations VALUES ('0a763817-6eba-4984-8790-661a1ff72332', 'cfc76e71e5d63babd2107d77c637b49ec951ee6a56a6966a037f25950f1ac00c', '2026-01-21 11:29:46.972991+05:30', '20260108082830_add_auth_user_id', NULL, NULL, '2026-01-21 11:29:46.858219+05:30', 1);
INSERT INTO public._prisma_migrations VALUES ('8c8728af-4c7b-4c61-bb63-03e5d912a15a', 'aa45c62ebbe36a9cd47bc3e904687895c1fa96d3676deae01348e7c45fe61182', '2026-01-21 11:29:46.983356+05:30', '20260113110713_add_biometric_direction', NULL, NULL, '2026-01-21 11:29:46.973578+05:30', 1);
INSERT INTO public._prisma_migrations VALUES ('e987e0af-03d4-46b4-8614-7ece82c83b7a', '3f111f27505300c89809a7c66afb8ec21cf4a701e98c3306d2c52d4fe1dd93a8', '2026-01-21 11:29:46.988017+05:30', '20260113122444_add_backup_ip_address', NULL, NULL, '2026-01-21 11:29:46.984263+05:30', 1);
INSERT INTO public._prisma_migrations VALUES ('4c98ff2d-0906-4cba-943c-b6b3b3cb1c35', '61cea9edcfcb83adc150a5a7000cf14c6b4e2868f219241d41e9dab4e7476c43', '2026-01-21 11:29:46.991229+05:30', '20260115053045_add_upcoming_status', NULL, NULL, '2026-01-21 11:29:46.988774+05:30', 1);
INSERT INTO public._prisma_migrations VALUES ('7ffd5d1c-9fc6-4a27-b78b-8f625befaac4', 'cfc76e71e5d63babd2107d77c637b49ec951ee6a56a6966a037f25950f1ac00c', '2026-01-08 13:58:30.759902+05:30', '20260108082830_add_auth_user_id', NULL, NULL, '2026-01-08 13:58:30.64605+05:30', 1);
INSERT INTO public._prisma_migrations VALUES ('4c089112-f1be-4c98-9375-7ad8b5ffd7f9', '10e29d8f16cc6133e86f3190f8fee12d2f5020511ff69f38790149b88de1a828', '2026-01-21 11:39:12.390794+05:30', '20260121060912_add_user_reporting_fields', NULL, NULL, '2026-01-21 11:39:12.374059+05:30', 1);


--
-- Data for Name: attendance_logs; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: biometric_devices; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: branch_devices; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: cancellation_requests; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: device_membership; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: device_shift_groups; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: device_sync_logs; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.device_sync_logs VALUES (1, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:37</GetTransactionsLogResult><strDataList>1241015\\t2026-01-08 08:28:11\\t\\r\\n1241015\\t2026-01-08 08:28:14\\t\\r\\n1241016\\t2026-01-08 08:27:45\\t\\r\\n1241016\\t2026-01-08 08:27:48\\t\\r\\n1251218\\t2026-01-08 08:23:18\\t\\r\\n1251395\\t2026-01-08 08:20:26\\t\\r\\n1251395\\t2026-01-08 08:20:45\\t\\r\\n1251463\\t2026-01-08 08:20:07\\t\\r\\n1251463\\t2026-01-08 08:20:11\\t\\r\\n283\\t2026-01-08 08:10:11\\t\\r\\n283\\t2026-01-08 08:10:14\\t\\r\\n283\\t2026-01-08 08:10:16\\t\\r\\n283\\t2026-01-08 08:10:21\\t\\r\\n283\\t2026-01-08 08:10:25\\t\\r\\n283\\t2026-01-08 08:10:27\\t\\r\\n283\\t2026-01-08 08:10:30\\t\\r\\n283\\t2026-01-08 08:10:34\\t\\r\\n283\\t2026-01-08 08:10:36\\t\\r\\n43489\\t2026-01-08 08:23:53\\t\\r\\n43489\\t2026-01-08 08:24:12', '2026-01-08 14:05:00.138+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 07:55:00</FromDateTime>\n      <ToDateTime>2026-01-08 08:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (2, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:4</GetTransactionsLogResult><strDataList>43923\\t2026-01-08 08:36:58\\t\\r\\n43923\\t2026-01-08 08:37:09\\t\\r\\n44336\\t2026-01-08 08:37:56\\t\\r\\n44336\\t2026-01-08 08:38:15\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 14:10:00.067+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 08:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 08:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (3, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:32</GetTransactionsLogResult><strDataList>110\\t2026-01-08 08:48:59\\t\\r\\n110\\t2026-01-08 08:49:01\\t\\r\\n1251437\\t2026-01-08 08:44:34\\t\\r\\n1251437\\t2026-01-08 08:44:36\\t\\r\\n33042\\t2026-01-08 08:49:23\\t\\r\\n33042\\t2026-01-08 08:49:35\\t\\r\\n3430\\t2026-01-08 08:48:55\\t\\r\\n3482\\t2026-01-08 08:43:20\\t\\r\\n3482\\t2026-01-08 08:43:23\\t\\r\\n41653\\t2026-01-08 08:43:14\\t\\r\\n41653\\t2026-01-08 08:43:16\\t\\r\\n42054\\t2026-01-08 08:43:08\\t\\r\\n42728\\t2026-01-08 08:45:20\\t\\r\\n42728\\t2026-01-08 08:45:23\\t\\r\\n43569\\t2026-01-08 08:43:01\\t\\r\\n43569\\t2026-01-08 08:43:04\\t\\r\\n44446\\t2026-01-08 08:44:26\\t\\r\\n44446\\t2026-01-08 08:44:28\\t\\r\\n44548\\t2026-01-08 08:49:53\\t\\r\\n44548\\t2026-01-08 08:50:00\\t\\', '2026-01-08 14:20:00.14+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 08:40:00</FromDateTime>\n      <ToDateTime>2026-01-08 08:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (4, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:33</GetTransactionsLogResult><strDataList>1251027\\t2026-01-08 08:54:51\\t\\r\\n1252013\\t2026-01-08 08:50:19\\t\\r\\n1252013\\t2026-01-08 08:50:21\\t\\r\\n1252015\\t2026-01-08 08:50:39\\t\\r\\n1252015\\t2026-01-08 08:50:42\\t\\r\\n1252015\\t2026-01-08 08:50:44\\t\\r\\n1252017\\t2026-01-08 08:50:25\\t\\r\\n1252017\\t2026-01-08 08:50:29\\t\\r\\n1252029\\t2026-01-08 08:51:59\\t\\r\\n1252029\\t2026-01-08 08:52:02\\t\\r\\n1252030\\t2026-01-08 08:54:30\\t\\r\\n33035\\t2026-01-08 08:52:49\\t\\r\\n33035\\t2026-01-08 08:52:53\\t\\r\\n33039\\t2026-01-08 08:52:33\\t\\r\\n33039\\t2026-01-08 08:52:36\\t\\r\\n3590\\t2026-01-08 08:54:00\\t\\r\\n43352\\t2026-01-08 08:54:18\\t\\r\\n43352\\t2026-01-08 08:54:21\\t\\r\\n43721\\t2026-01-08 08:50:10\\t\\r\\n43721', '2026-01-08 14:25:00.128+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 08:50:00</FromDateTime>\n      <ToDateTime>2026-01-08 08:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (22, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 15:55:00.071+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 10:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 10:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (9, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:11</GetTransactionsLogResult><strDataList>312\\t2026-01-08 09:19:05\\t\\r\\n312\\t2026-01-08 09:19:07\\t\\r\\n32440\\t2026-01-08 09:15:49\\t\\r\\n32440\\t2026-01-08 09:15:52\\t\\r\\n42753\\t2026-01-08 09:19:12\\t\\r\\n42995\\t2026-01-08 09:18:56\\t\\r\\n42995\\t2026-01-08 09:18:59\\t\\r\\n43711\\t2026-01-08 09:15:18\\t\\r\\n43711\\t2026-01-08 09:15:20\\t\\r\\n44677\\t2026-01-08 09:19:18\\t\\r\\n44677\\t2026-01-08 09:19:21\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 14:50:00.054+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 09:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 09:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (5, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:34</GetTransactionsLogResult><strDataList>1251056\\t2026-01-08 08:56:08\\t\\r\\n1251056\\t2026-01-08 08:56:12\\t\\r\\n1251116\\t2026-01-08 08:58:28\\t\\r\\n1251116\\t2026-01-08 08:58:30\\t\\r\\n1251227\\t2026-01-08 08:59:17\\t\\r\\n1251385\\t2026-01-08 08:56:29\\t\\r\\n1251385\\t2026-01-08 08:56:31\\t\\r\\n1251438\\t2026-01-08 08:57:30\\t\\r\\n1251438\\t2026-01-08 08:57:33\\t\\r\\n1253035\\t2026-01-08 08:59:11\\t\\r\\n234\\t2026-01-08 08:59:28\\t\\r\\n234\\t2026-01-08 08:59:30\\t\\r\\n32988\\t2026-01-08 08:58:02\\t\\r\\n32990\\t2026-01-08 08:55:55\\t\\r\\n32990\\t2026-01-08 08:56:01\\t\\r\\n33023\\t2026-01-08 08:58:43\\t\\r\\n33040\\t2026-01-08 08:57:53\\t\\r\\n33040\\t2026-01-08 08:57:56\\t\\r\\n33041\\t2026-01-08 08:55:48\\t\\r\\n33041\\t202', '2026-01-08 14:30:00.09+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 08:55:00</FromDateTime>\n      <ToDateTime>2026-01-08 09:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (6, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:23</GetTransactionsLogResult><strDataList>1251105\\t2026-01-08 09:01:30\\t\\r\\n1251105\\t2026-01-08 09:01:33\\t\\r\\n1251200\\t2026-01-08 09:03:17\\t\\r\\n1251200\\t2026-01-08 09:03:19\\t\\r\\n1251317\\t2026-01-08 09:01:47\\t\\r\\n1251317\\t2026-01-08 09:01:49\\t\\r\\n1251379\\t2026-01-08 09:02:20\\t\\r\\n1251379\\t2026-01-08 09:02:23\\t\\r\\n1251465\\t2026-01-08 09:02:54\\t\\r\\n1252006\\t2026-01-08 09:04:18\\t\\r\\n1252006\\t2026-01-08 09:04:25\\t\\r\\n32960\\t2026-01-08 09:00:40\\t\\r\\n33012\\t2026-01-08 09:03:53\\t\\r\\n33038\\t2026-01-08 09:01:21\\t\\r\\n33038\\t2026-01-08 09:01:24\\t\\r\\n42132\\t2026-01-08 09:02:33\\t\\r\\n43521\\t2026-01-08 09:01:14\\t\\r\\n43521\\t2026-01-08 09:01:16\\t\\r\\n43689\\t2026-01-08 09:00:33\\t\\r\\n4371', '2026-01-08 14:35:00.093+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 09:00:00</FromDateTime>\n      <ToDateTime>2026-01-08 09:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (7, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:21</GetTransactionsLogResult><strDataList>1251103\\t2026-01-08 09:07:40\\t\\r\\n1251223\\t2026-01-08 09:09:38\\t\\r\\n1251223\\t2026-01-08 09:09:40\\t\\r\\n1251408\\t2026-01-08 09:07:45\\t\\r\\n1251420\\t2026-01-08 09:06:05\\t\\r\\n1251420\\t2026-01-08 09:06:08\\t\\r\\n31520\\t2026-01-08 09:08:06\\t\\r\\n31520\\t2026-01-08 09:08:08\\t\\r\\n43188\\t2026-01-08 09:05:31\\t\\r\\n43238\\t2026-01-08 09:05:37\\t\\r\\n43524\\t2026-01-08 09:07:58\\t\\r\\n43830\\t2026-01-08 09:08:12\\t\\r\\n43830\\t2026-01-08 09:08:14\\t\\r\\n44330\\t2026-01-08 09:05:45\\t\\r\\n44408\\t2026-01-08 09:05:50\\t\\r\\n44408\\t2026-01-08 09:05:52\\t\\r\\n44513\\t2026-01-08 09:09:00\\t\\r\\n44513\\t2026-01-08 09:09:03\\t\\r\\n44724\\t2026-01-08 09:08:35\\t\\r\\n44724\\t2026-01', '2026-01-08 14:40:00.123+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 09:05:00</FromDateTime>\n      <ToDateTime>2026-01-08 09:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (8, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:10</GetTransactionsLogResult><strDataList>1251033\\t2026-01-08 09:12:30\\t\\r\\n1251033\\t2026-01-08 09:12:33\\t\\r\\n1251356\\t2026-01-08 09:12:59\\t\\r\\n1251356\\t2026-01-08 09:13:01\\t\\r\\n3541\\t2026-01-08 09:11:43\\t\\r\\n3541\\t2026-01-08 09:11:45\\t\\r\\n43525\\t2026-01-08 09:12:46\\t\\r\\n43525\\t2026-01-08 09:12:48\\t\\r\\n43900\\t2026-01-08 09:14:37\\t\\r\\n44014\\t2026-01-08 09:10:07\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 14:45:00.07+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 09:10:00</FromDateTime>\n      <ToDateTime>2026-01-08 09:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (25, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:1</GetTransactionsLogResult><strDataList>44491\\t2026-01-08 10:36:43\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:10:00.097+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 10:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 10:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (10, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:16</GetTransactionsLogResult><strDataList>1251094\\t2026-01-08 09:22:05\\t\\r\\n1251243\\t2026-01-08 09:24:56\\t\\r\\n1251243\\t2026-01-08 09:24:58\\t\\r\\n1251391\\t2026-01-08 09:20:10\\t\\r\\n1251391\\t2026-01-08 09:20:12\\t\\r\\n1261004\\t2026-01-08 09:24:21\\t\\r\\n1261008\\t2026-01-08 09:24:26\\t\\r\\n1261008\\t2026-01-08 09:24:40\\t\\r\\n43105\\t2026-01-08 09:23:48\\t\\r\\n43858\\t2026-01-08 09:24:03\\t\\r\\n43858\\t2026-01-08 09:24:05\\t\\r\\n44202\\t2026-01-08 09:23:13\\t\\r\\n44612\\t2026-01-08 09:23:53\\t\\r\\n44809\\t2026-01-08 09:23:58\\t\\r\\nTKCE0001\\t2026-01-08 09:21:56\\t\\r\\nTKCE0001\\t2026-01-08 09:21:59\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 14:55:00.061+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 09:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 09:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (11, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:19</GetTransactionsLogResult><strDataList>10\\t2026-01-08 09:27:52\\t\\r\\n10\\t2026-01-08 09:27:55\\t\\r\\n1241012\\t2026-01-08 09:26:59\\t\\r\\n1251093\\t2026-01-08 09:27:46\\t\\r\\n1251254\\t2026-01-08 09:29:44\\t\\r\\n1251366\\t2026-01-08 09:30:00\\t\\r\\n1251424\\t2026-01-08 09:29:01\\t\\r\\n1251424\\t2026-01-08 09:29:08\\t\\r\\n41818\\t2026-01-08 09:27:40\\t\\r\\n41818\\t2026-01-08 09:27:42\\t\\r\\n41891\\t2026-01-08 09:29:22\\t\\r\\n44192\\t2026-01-08 09:28:49\\t\\r\\n44192\\t2026-01-08 09:28:51\\t\\r\\n44414\\t2026-01-08 09:29:29\\t\\r\\n44414\\t2026-01-08 09:29:31\\t\\r\\n44424\\t2026-01-08 09:29:34\\t\\r\\n44424\\t2026-01-08 09:29:36\\t\\r\\n44483\\t2026-01-08 09:25:54\\t\\r\\n44760\\t2026-01-08 09:26:47\\t\\r\\n</strDataList></GetT', '2026-01-08 15:00:00.061+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 09:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 09:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (16, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>1241011\\t2026-01-08 09:50:42\\t\\r\\n1241011\\t2026-01-08 09:50:45\\t\\r\\n44539\\t2026-01-08 09:51:57\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 15:25:00.064+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 09:50:00</FromDateTime>\n      <ToDateTime>2026-01-08 09:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (12, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:18</GetTransactionsLogResult><strDataList>1251211\\t2026-01-08 09:30:30\\t\\r\\n1251366\\t2026-01-08 09:30:00\\t\\r\\n2358\\t2026-01-08 09:32:13\\t\\r\\n42539\\t2026-01-08 09:34:32\\t\\r\\n43515\\t2026-01-08 09:30:37\\t\\r\\n43515\\t2026-01-08 09:30:39\\t\\r\\n43732\\t2026-01-08 09:30:10\\t\\r\\n44423\\t2026-01-08 09:31:02\\t\\r\\n44448\\t2026-01-08 09:31:45\\t\\r\\n44462\\t2026-01-08 09:32:27\\t\\r\\n44477\\t2026-01-08 09:34:57\\t\\r\\n44477\\t2026-01-08 09:35:00\\t\\r\\n44733\\t2026-01-08 09:32:02\\t\\r\\n44781\\t2026-01-08 09:30:23\\t\\r\\n44781\\t2026-01-08 09:30:45\\t\\r\\n44851\\t2026-01-08 09:34:46\\t\\r\\n44859\\t2026-01-08 09:34:10\\t\\r\\n44859\\t2026-01-08 09:34:12\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body>', '2026-01-08 15:05:00.086+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 09:30:00</FromDateTime>\n      <ToDateTime>2026-01-08 09:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (13, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:22</GetTransactionsLogResult><strDataList>1251165\\t2026-01-08 09:36:48\\t\\r\\n1251210\\t2026-01-08 09:38:21\\t\\r\\n1251210\\t2026-01-08 09:38:24\\t\\r\\n1251252\\t2026-01-08 09:36:41\\t\\r\\n1251320\\t2026-01-08 09:36:29\\t\\r\\n1251399\\t2026-01-08 09:36:56\\t\\r\\n1251436\\t2026-01-08 09:37:20\\t\\r\\n1251451\\t2026-01-08 09:37:05\\t\\r\\n3491\\t2026-01-08 09:35:27\\t\\r\\n3752\\t2026-01-08 09:36:34\\t\\r\\n43659\\t2026-01-08 09:39:23\\t\\r\\n43659\\t2026-01-08 09:39:27\\t\\r\\n44057\\t2026-01-08 09:38:29\\t\\r\\n44477\\t2026-01-08 09:35:00\\t\\r\\n44500\\t2026-01-08 09:38:35\\t\\r\\n44516\\t2026-01-08 09:35:44\\t\\r\\n44516\\t2026-01-08 09:35:46\\t\\r\\n44655\\t2026-01-08 09:35:35\\t\\r\\n44710\\t2026-01-08 09:36:18\\t\\r\\n44727\\t2026-', '2026-01-08 15:10:00.072+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 09:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 09:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (32, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:40:00.157+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:05:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (14, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:10</GetTransactionsLogResult><strDataList>1251177\\t2026-01-08 09:40:28\\t\\r\\n1251274\\t2026-01-08 09:40:44\\t\\r\\n1251297\\t2026-01-08 09:41:32\\t\\r\\n1251297\\t2026-01-08 09:41:35\\t\\r\\n41433\\t2026-01-08 09:40:33\\t\\r\\n43340\\t2026-01-08 09:42:21\\t\\r\\n44824\\t2026-01-08 09:44:14\\t\\r\\n44829\\t2026-01-08 09:41:24\\t\\r\\n511\\t2026-01-08 09:40:17\\t\\r\\n511\\t2026-01-08 09:40:20\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 15:15:00.073+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 09:40:00</FromDateTime>\n      <ToDateTime>2026-01-08 09:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (15, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:10</GetTransactionsLogResult><strDataList>1251060\\t2026-01-08 09:45:23\\t\\r\\n18\\t2026-01-08 09:45:43\\t\\r\\n18\\t2026-01-08 09:45:46\\t\\r\\n42661\\t2026-01-08 09:46:45\\t\\r\\n42661\\t2026-01-08 09:46:54\\t\\r\\n42904\\t2026-01-08 09:49:53\\t\\r\\n42904\\t2026-01-08 09:49:56\\t\\r\\n43059\\t2026-01-08 09:47:34\\t\\r\\n43059\\t2026-01-08 09:47:37\\t\\r\\n43825\\t2026-01-08 09:45:38\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 15:20:00.098+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 09:45:00</FromDateTime>\n      <ToDateTime>2026-01-08 09:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (17, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>1251427\\t2026-01-08 09:56:36\\t\\r\\n42924\\t2026-01-08 09:56:41\\t\\r\\n43036\\t2026-01-08 09:56:27\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 15:30:00.09+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 09:55:00</FromDateTime>\n      <ToDateTime>2026-01-08 10:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (18, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:4</GetTransactionsLogResult><strDataList>1241013\\t2026-01-08 10:02:12\\t\\r\\n43068\\t2026-01-08 10:03:05\\t\\r\\n44828\\t2026-01-08 10:02:34\\t\\r\\n44828\\t2026-01-08 10:02:37\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 15:35:00.076+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 10:00:00</FromDateTime>\n      <ToDateTime>2026-01-08 10:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (33, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:40:00.174+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:05:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (19, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:11</GetTransactionsLogResult><strDataList>1251270\\t2026-01-08 10:06:36\\t\\r\\n1251270\\t2026-01-08 10:06:40\\t\\r\\n1251471\\t2026-01-08 10:07:37\\t\\r\\n1251471\\t2026-01-08 10:07:39\\t\\r\\n3725\\t2026-01-08 10:08:09\\t\\r\\n3801\\t2026-01-08 10:07:00\\t\\r\\n44167\\t2026-01-08 10:05:27\\t\\r\\n44472\\t2026-01-08 10:08:33\\t\\r\\n44472\\t2026-01-08 10:08:35\\t\\r\\n44846\\t2026-01-08 10:05:15\\t\\r\\n44846\\t2026-01-08 10:05:18\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 15:40:00.104+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 10:05:00</FromDateTime>\n      <ToDateTime>2026-01-08 10:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (20, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>1251367\\t2026-01-08 10:14:59\\t\\r\\n43126\\t2026-01-08 10:12:26\\t\\r\\n43126\\t2026-01-08 10:12:29\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 15:45:00.09+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 10:10:00</FromDateTime>\n      <ToDateTime>2026-01-08 10:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (21, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:1</GetTransactionsLogResult><strDataList>1251411\\t2026-01-08 10:18:39\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 15:50:00.075+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 10:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 10:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (23, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>44731\\t2026-01-08 10:27:53\\t\\r\\n702\\t2026-01-08 10:26:14\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:00:00.101+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 10:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 10:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (24, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>43285\\t2026-01-08 10:31:40\\t\\r\\n43285\\t2026-01-08 10:31:42\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:05:00.079+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 10:30:00</FromDateTime>\n      <ToDateTime>2026-01-08 10:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (26, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:4</GetTransactionsLogResult><strDataList>1251035\\t2026-01-08 10:42:49\\t\\r\\n1251035\\t2026-01-08 10:43:15\\t\\r\\n1251035\\t2026-01-08 10:43:17\\t\\r\\n44514\\t2026-01-08 10:42:13\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:20:00.104+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 10:40:00</FromDateTime>\n      <ToDateTime>2026-01-08 10:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (27, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:6</GetTransactionsLogResult><strDataList>3459\\t2026-01-08 10:53:54\\t\\r\\n3459\\t2026-01-08 10:53:58\\t\\r\\n44931\\t2026-01-08 10:52:30\\t\\r\\n44931\\t2026-01-08 10:52:46\\t\\r\\n44931\\t2026-01-08 10:52:48\\t\\r\\n44931\\t2026-01-08 10:52:50\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:25:00.059+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 10:50:00</FromDateTime>\n      <ToDateTime>2026-01-08 10:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (28, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:30:00.08+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 10:55:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (29, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:35:00.069+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:00:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (30, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:40:00.122+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:05:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (31, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:40:00.122+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:05:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (34, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:45:00.091+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:10:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (35, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:45:00.143+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:10:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (36, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:45:00.143+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:10:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (37, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:45:00.189+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (38, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:45:00.175+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:10:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (39, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:50:00.084+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (40, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:50:00.086+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (41, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:50:00.107+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (42, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:50:00.113+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (43, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:50:00.121+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (44, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:55:00.095+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (45, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:55:00.105+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (46, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:55:00.105+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (47, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:55:00.076+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (48, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 16:55:00.108+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (49, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:05:00.096+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (50, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:05:00.133+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (51, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:05:00.134+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (52, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:05:00.157+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (53, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:05:00.158+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (54, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:05:00.159+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (55, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:05:00.192+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (56, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:05:00.249+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (57, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:05:00.25+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (58, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:05:00.133+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (59, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:05:00.19+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (60, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:10:00.077+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (61, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:10:00.118+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (62, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:10:00.12+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (63, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:10:00.144+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (64, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:10:00.144+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (65, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:10:00.154+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (66, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:10:00.158+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (67, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:10:00.161+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (68, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:10:00.177+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (69, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:10:00.168+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (70, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:10:00.168+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (71, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:15:00.087+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:40:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (72, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:15:00.095+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:40:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (73, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:15:00.116+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:40:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (74, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:15:00.118+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:40:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (75, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:15:00.121+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:40:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (76, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:15:00.128+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:40:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (77, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:15:00.128+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:40:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (78, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:15:00.147+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:40:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (79, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:15:00.147+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:40:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (80, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:15:00.116+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:40:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (81, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:15:00.142+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:40:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (82, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:20:00.078+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:45:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (83, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:20:00.114+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:45:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (84, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:20:00.135+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:45:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (85, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:20:00.133+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:45:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (86, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:20:00.149+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:45:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (87, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:20:00.149+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:45:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (88, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:20:00.159+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:45:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (89, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:20:00.113+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:45:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (90, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:20:00.13+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:45:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (91, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:20:00.224+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:50:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (92, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:20:00.139+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:45:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (93, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:25:00.064+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:50:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (94, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:25:00.061+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:50:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (95, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:25:00.134+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:50:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (96, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:25:00.138+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:50:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (97, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:25:00.149+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:50:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (98, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:25:00.153+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:50:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (99, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:25:00.155+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:50:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (100, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:25:00.134+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:50:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (101, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:25:00.137+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:50:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (102, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:25:00.138+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:50:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (103, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:25:00.157+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:50:00</FromDateTime>\n      <ToDateTime>2026-01-08 11:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (104, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:30:00.062+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:55:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (105, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:30:00.063+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:55:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (106, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:30:00.11+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:55:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (107, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:30:00.112+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:55:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (108, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:30:00.117+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:55:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (109, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:30:00.117+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:55:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (110, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:30:00.139+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:55:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (111, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:30:00.159+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:55:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (112, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:30:00.16+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:55:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (113, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:30:00.124+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:55:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (114, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:30:00.134+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 11:55:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (115, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:35:00.104+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:00:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (116, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:35:00.084+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:00:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (117, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:35:00.142+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:00:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (118, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:35:00.196+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:00:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (119, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:35:00.168+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:00:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (120, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:35:00.169+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:00:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (121, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:35:00.173+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:00:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (122, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:35:00.173+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:00:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (123, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:35:00.178+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:00:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (124, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:35:00.189+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:00:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (125, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:35:00.14+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:00:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (126, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:45:00.159+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:05:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (127, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:45:00.171+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:05:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (128, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:45:00.2+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:05:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (129, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:45:00.214+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:05:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (131, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:45:00.221+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:05:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (130, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:45:00.221+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:05:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (132, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:45:00.234+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:05:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (133, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:45:00.2+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:05:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (134, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:45:00.243+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:05:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (135, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:45:00.207+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:05:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (136, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:45:00.244+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:05:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (137, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:50:00.064+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (138, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:50:00.064+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (139, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:50:00.082+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (140, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:50:00.111+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (141, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:50:00.134+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (142, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:50:00.105+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (143, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:50:00.141+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (144, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:50:00.143+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (145, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:50:00.111+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (146, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:50:00.147+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (147, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:50:00.136+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (148, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:55:00.072+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (149, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:55:00.072+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (150, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:55:00.13+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (151, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:55:00.133+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (152, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:55:00.148+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (153, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:55:00.153+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (154, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:55:00.153+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (155, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:55:00.162+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (156, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:55:00.133+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (157, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:55:00.146+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (158, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 17:55:00.166+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (159, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:00:00.091+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (160, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:00:00.102+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (161, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:00:00.123+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (162, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:00:00.123+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (163, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:00:00.148+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (164, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:00:00.115+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (165, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:00:00.158+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (166, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:00:00.127+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (167, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:00:00.139+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (168, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:00:00.145+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (169, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:00:00.157+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (170, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:05:00.105+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:30:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (171, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:05:00.164+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:30:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (172, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:05:00.197+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:30:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (173, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:05:00.198+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:30:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (174, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:05:00.199+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (175, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:05:00.234+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (176, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:05:00.235+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (177, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:05:00.198+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:30:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (178, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:05:00.236+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:30:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (179, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:05:00.245+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:30:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (180, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:05:00.216+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:30:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (181, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:10:00.07+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (182, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:10:00.123+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (183, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:10:00.123+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (184, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:10:00.087+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (185, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:10:00.143+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (186, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:10:00.15+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (187, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:10:00.159+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (188, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:10:00.178+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:40:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (189, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:10:00.143+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (190, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:10:00.15+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (191, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:10:00.169+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (192, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-08 18:10:00.166+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 12:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (193, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:397</GetTransactionsLogResult><strDataList>10\\t2026-01-08 18:04:26\\t\\r\\n10\\t2026-01-08 18:04:29\\t\\r\\n110\\t2026-01-08 17:22:24\\t\\r\\n110\\t2026-01-08 17:22:27\\t\\r\\n1241011\\t2026-01-08 18:51:35\\t\\r\\n1241011\\t2026-01-08 18:51:38\\t\\r\\n1241012\\t2026-01-08 18:29:04\\t\\r\\n1241012\\t2026-01-08 18:30:29\\t\\r\\n1241013\\t2026-01-08 18:38:07\\t\\r\\n1241015\\t2026-01-08 17:31:00\\t\\r\\n1241015\\t2026-01-08 17:31:02\\t\\r\\n1241016\\t2026-01-08 17:30:50\\t\\r\\n1241016\\t2026-01-08 17:30:52\\t\\r\\n1251027\\t2026-01-08 18:02:42\\t\\r\\n1251033\\t2026-01-08 18:02:11\\t\\r\\n1251033\\t2026-01-08 18:02:13\\t\\r\\n1251035\\t2026-01-08 17:44:15\\t\\r\\n1251035\\t2026-01-08 17:44:21\\t\\r\\n1251056\\t2026-01-08 18:04:12\\t\\r\\n12510', '2026-01-09 10:40:00.175+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 12:40:00</FromDateTime>\n      <ToDateTime>2026-01-09 05:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (194, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 10:45:00.063+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 05:10:00</FromDateTime>\n      <ToDateTime>2026-01-09 05:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (195, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 10:50:00.135+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 05:15:00</FromDateTime>\n      <ToDateTime>2026-01-09 05:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (196, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 10:55:00.068+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 05:20:00</FromDateTime>\n      <ToDateTime>2026-01-09 05:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (197, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 11:00:00.068+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 05:25:00</FromDateTime>\n      <ToDateTime>2026-01-09 05:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (198, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 11:05:00.091+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 05:30:00</FromDateTime>\n      <ToDateTime>2026-01-09 05:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (199, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 11:10:00.057+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 05:35:00</FromDateTime>\n      <ToDateTime>2026-01-09 05:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (200, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 11:15:00.074+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 05:40:00</FromDateTime>\n      <ToDateTime>2026-01-09 05:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (201, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 11:20:00.074+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 05:45:00</FromDateTime>\n      <ToDateTime>2026-01-09 05:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (202, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>44999\\t2026-01-09 05:52:32\\t\\r\\n44999\\t2026-01-09 05:52:35\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 11:25:00.092+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 05:50:00</FromDateTime>\n      <ToDateTime>2026-01-09 05:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (203, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>44965\\t2026-01-09 05:57:13\\t\\r\\n44965\\t2026-01-09 05:57:35\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 11:30:00.095+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 05:55:00</FromDateTime>\n      <ToDateTime>2026-01-09 06:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (204, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>44677\\t2026-01-09 06:03:11\\t\\r\\n44677\\t2026-01-09 06:03:21\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 11:35:00.056+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 06:00:00</FromDateTime>\n      <ToDateTime>2026-01-09 06:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (205, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:5</GetTransactionsLogResult><strDataList>1251219\\t2026-01-09 06:08:26\\t\\r\\n1251219\\t2026-01-09 06:08:30\\t\\r\\n1251219\\t2026-01-09 06:08:33\\t\\r\\n3977\\t2026-01-09 06:15:46\\t\\r\\n3977\\t2026-01-09 06:15:49\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 11:50:00.113+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 06:05:00</FromDateTime>\n      <ToDateTime>2026-01-09 06:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (206, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 11:55:00.069+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 06:20:00</FromDateTime>\n      <ToDateTime>2026-01-09 06:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (207, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 12:00:00.082+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 06:25:00</FromDateTime>\n      <ToDateTime>2026-01-09 06:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (208, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 12:05:00.07+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 06:30:00</FromDateTime>\n      <ToDateTime>2026-01-09 06:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (209, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 12:10:00.093+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 06:35:00</FromDateTime>\n      <ToDateTime>2026-01-09 06:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (210, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 12:15:00.064+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 06:40:00</FromDateTime>\n      <ToDateTime>2026-01-09 06:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (211, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 12:20:00.08+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 06:45:00</FromDateTime>\n      <ToDateTime>2026-01-09 06:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (212, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 12:25:00.076+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 06:50:00</FromDateTime>\n      <ToDateTime>2026-01-09 06:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (213, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>44574\\t2026-01-09 06:58:14\\t\\r\\n44574\\t2026-01-09 06:58:17\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 12:30:00.118+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 06:55:00</FromDateTime>\n      <ToDateTime>2026-01-09 07:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (214, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:10</GetTransactionsLogResult><strDataList>43716\\t2026-01-09 07:04:46\\t\\r\\n43716\\t2026-01-09 07:04:49\\t\\r\\n43716\\t2026-01-09 07:04:51\\t\\r\\n43829\\t2026-01-09 07:02:46\\t\\r\\n43829\\t2026-01-09 07:02:51\\t\\r\\n43829\\t2026-01-09 07:02:54\\t\\r\\n43829\\t2026-01-09 07:02:56\\t\\r\\n44634\\t2026-01-09 07:01:12\\t\\r\\n44634\\t2026-01-09 07:01:15\\t\\r\\n44634\\t2026-01-09 07:01:18\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 12:35:00.075+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 07:00:00</FromDateTime>\n      <ToDateTime>2026-01-09 07:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (215, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 12:40:00.205+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 07:05:00</FromDateTime>\n      <ToDateTime>2026-01-09 07:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (216, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 12:45:00.067+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 07:10:00</FromDateTime>\n      <ToDateTime>2026-01-09 07:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (217, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 12:50:00.066+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 07:15:00</FromDateTime>\n      <ToDateTime>2026-01-09 07:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (218, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 12:55:00.208+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 07:20:00</FromDateTime>\n      <ToDateTime>2026-01-09 07:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (219, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 13:05:00.088+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 07:25:00</FromDateTime>\n      <ToDateTime>2026-01-09 07:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (220, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 13:10:00.096+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 07:35:00</FromDateTime>\n      <ToDateTime>2026-01-09 07:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (221, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 13:15:00.077+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 07:40:00</FromDateTime>\n      <ToDateTime>2026-01-09 07:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (222, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 13:20:00.071+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 07:45:00</FromDateTime>\n      <ToDateTime>2026-01-09 07:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (223, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 13:25:00.13+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 07:50:00</FromDateTime>\n      <ToDateTime>2026-01-09 07:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (224, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:1</GetTransactionsLogResult><strDataList>570\\t2026-01-09 07:59:39\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 13:30:00.075+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 07:55:00</FromDateTime>\n      <ToDateTime>2026-01-09 08:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (225, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 13:35:00.093+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 08:00:00</FromDateTime>\n      <ToDateTime>2026-01-09 08:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (226, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>44354\\t2026-01-09 08:05:22\\t\\r\\n44354\\t2026-01-09 08:05:28\\t\\r\\n44354\\t2026-01-09 08:05:32\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 13:40:00.08+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 08:05:00</FromDateTime>\n      <ToDateTime>2026-01-09 08:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (227, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:10</GetTransactionsLogResult><strDataList>283\\t2026-01-09 08:10:22\\t\\r\\n283\\t2026-01-09 08:10:25\\t\\r\\n283\\t2026-01-09 08:10:27\\t\\r\\n283\\t2026-01-09 08:10:30\\t\\r\\n283\\t2026-01-09 08:10:32\\t\\r\\n283\\t2026-01-09 08:10:35\\t\\r\\n283\\t2026-01-09 08:10:38\\t\\r\\n283\\t2026-01-09 08:10:40\\t\\r\\n283\\t2026-01-09 08:10:43\\t\\r\\n283\\t2026-01-09 08:10:45\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 13:45:00.081+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 08:10:00</FromDateTime>\n      <ToDateTime>2026-01-09 08:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (228, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 13:50:00.08+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 08:15:00</FromDateTime>\n      <ToDateTime>2026-01-09 08:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (246, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>1251471\\t2026-01-09 10:05:41\\t\\r\\n3725\\t2026-01-09 10:08:13\\t\\r\\n3801\\t2026-01-09 10:09:07\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 15:40:00.065+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 10:05:00</FromDateTime>\n      <ToDateTime>2026-01-09 10:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (229, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:36</GetTransactionsLogResult><strDataList>1241015\\t2026-01-09 08:26:31\\t\\r\\n1241015\\t2026-01-09 08:26:36\\t\\r\\n1241016\\t2026-01-09 08:34:11\\t\\r\\n1241016\\t2026-01-09 08:34:13\\t\\r\\n1243003\\t2026-01-09 08:33:49\\t\\r\\n1243003\\t2026-01-09 08:34:05\\t\\r\\n1251395\\t2026-01-09 08:26:46\\t\\r\\n1251395\\t2026-01-09 08:26:48\\t\\r\\n1251463\\t2026-01-09 08:26:20\\t\\r\\n1251463\\t2026-01-09 08:26:22\\t\\r\\n3482\\t2026-01-09 08:44:48\\t\\r\\n3482\\t2026-01-09 08:44:51\\t\\r\\n41653\\t2026-01-09 08:44:54\\t\\r\\n42364\\t2026-01-09 08:33:18\\t\\r\\n42364\\t2026-01-09 08:33:21\\t\\r\\n43489\\t2026-01-09 08:21:00\\t\\r\\n43489\\t2026-01-09 08:21:10\\t\\r\\n43747\\t2026-01-09 08:44:03\\t\\r\\n43747\\t2026-01-09 08:44:08\\t\\r\\n43790\\t2', '2026-01-09 14:15:00.132+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 08:20:00</FromDateTime>\n      <ToDateTime>2026-01-09 08:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (230, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:13</GetTransactionsLogResult><strDataList>3541\\t2026-01-09 08:48:27\\t\\r\\n3541\\t2026-01-09 08:48:42\\t\\r\\n42728\\t2026-01-09 08:47:20\\t\\r\\n43569\\t2026-01-09 08:47:32\\t\\r\\n43569\\t2026-01-09 08:47:35\\t\\r\\n43721\\t2026-01-09 08:48:33\\t\\r\\n43721\\t2026-01-09 08:48:36\\t\\r\\n44554\\t2026-01-09 08:47:26\\t\\r\\n44554\\t2026-01-09 08:47:29\\t\\r\\n44938\\t2026-01-09 08:48:11\\t\\r\\n44938\\t2026-01-09 08:48:17\\t\\r\\n597\\t2026-01-09 08:48:59\\t\\r\\n597\\t2026-01-09 08:49:05\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 14:20:00.154+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 08:45:00</FromDateTime>\n      <ToDateTime>2026-01-09 08:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (231, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:28</GetTransactionsLogResult><strDataList>110\\t2026-01-09 08:52:21\\t\\r\\n110\\t2026-01-09 08:52:24\\t\\r\\n1251027\\t2026-01-09 08:53:27\\t\\r\\n1251218\\t2026-01-09 08:53:47\\t\\r\\n1251437\\t2026-01-09 08:50:36\\t\\r\\n1251437\\t2026-01-09 08:50:38\\t\\r\\n31520\\t2026-01-09 08:54:56\\t\\r\\n33038\\t2026-01-09 08:54:33\\t\\r\\n33038\\t2026-01-09 08:54:37\\t\\r\\n33039\\t2026-01-09 08:53:10\\t\\r\\n33039\\t2026-01-09 08:53:12\\t\\r\\n33040\\t2026-01-09 08:52:57\\t\\r\\n33040\\t2026-01-09 08:52:59\\t\\r\\n33041\\t2026-01-09 08:54:41\\t\\r\\n33041\\t2026-01-09 08:54:44\\t\\r\\n3430\\t2026-01-09 08:52:08\\t\\r\\n43352\\t2026-01-09 08:53:17\\t\\r\\n43352\\t2026-01-09 08:53:20\\t\\r\\n43874\\t2026-01-09 08:53:40\\t\\r\\n43874\\t2026-01-09 08:53', '2026-01-09 14:25:00.086+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 08:50:00</FromDateTime>\n      <ToDateTime>2026-01-09 08:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (232, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:20</GetTransactionsLogResult><strDataList>1251033\\t2026-01-09 08:58:40\\t\\r\\n1251033\\t2026-01-09 08:58:42\\t\\r\\n1251317\\t2026-01-09 08:59:48\\t\\r\\n1252015\\t2026-01-09 08:59:22\\t\\r\\n1252015\\t2026-01-09 08:59:25\\t\\r\\n1252038\\t2026-01-09 08:59:53\\t\\r\\n1253035\\t2026-01-09 08:56:46\\t\\r\\n33009\\t2026-01-09 08:59:38\\t\\r\\n43711\\t2026-01-09 08:57:49\\t\\r\\n43711\\t2026-01-09 08:57:52\\t\\r\\n43900\\t2026-01-09 08:55:59\\t\\r\\n44498\\t2026-01-09 08:55:09\\t\\r\\n44548\\t2026-01-09 08:57:30\\t\\r\\n44548\\t2026-01-09 08:57:32\\t\\r\\n44557\\t2026-01-09 08:59:43\\t\\r\\n44755\\t2026-01-09 08:57:22\\t\\r\\n44776\\t2026-01-09 08:58:15\\t\\r\\n44776\\t2026-01-09 08:58:17\\t\\r\\n961\\t2026-01-09 08:55:14\\t\\r\\n961\\t2026-01-0', '2026-01-09 14:30:00.074+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 08:55:00</FromDateTime>\n      <ToDateTime>2026-01-09 09:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (233, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:30</GetTransactionsLogResult><strDataList>1251056\\t2026-01-09 09:03:48\\t\\r\\n1251056\\t2026-01-09 09:03:51\\t\\r\\n1251105\\t2026-01-09 09:01:47\\t\\r\\n1251200\\t2026-01-09 09:01:13\\t\\r\\n1251227\\t2026-01-09 09:02:48\\t\\r\\n1251379\\t2026-01-09 09:03:00\\t\\r\\n1251385\\t2026-01-09 09:04:02\\t\\r\\n1251385\\t2026-01-09 09:04:04\\t\\r\\n1251420\\t2026-01-09 09:03:14\\t\\r\\n1251420\\t2026-01-09 09:03:17\\t\\r\\n234\\t2026-01-09 09:03:05\\t\\r\\n234\\t2026-01-09 09:03:08\\t\\r\\n32440\\t2026-01-09 09:01:05\\t\\r\\n32440\\t2026-01-09 09:01:08\\t\\r\\n3590\\t2026-01-09 09:00:33\\t\\r\\n3590\\t2026-01-09 09:00:35\\t\\r\\n3927\\t2026-01-09 09:03:21\\t\\r\\n3927\\t2026-01-09 09:03:24\\t\\r\\n42132\\t2026-01-09 09:00:39\\t\\r\\n42995\\t2026-01', '2026-01-09 14:35:00.118+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 09:00:00</FromDateTime>\n      <ToDateTime>2026-01-09 09:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (234, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:22</GetTransactionsLogResult><strDataList>1251103\\t2026-01-09 09:07:40\\t\\r\\n1251103\\t2026-01-09 09:07:51\\t\\r\\n1251408\\t2026-01-09 09:08:18\\t\\r\\n1251465\\t2026-01-09 09:06:14\\t\\r\\n32988\\t2026-01-09 09:06:18\\t\\r\\n32990\\t2026-01-09 09:05:41\\t\\r\\n32990\\t2026-01-09 09:05:46\\t\\r\\n33005\\t2026-01-09 09:06:03\\t\\r\\n33035\\t2026-01-09 09:08:27\\t\\r\\n43393\\t2026-01-09 09:05:32\\t\\r\\n43393\\t2026-01-09 09:05:34\\t\\r\\n43521\\t2026-01-09 09:08:32\\t\\r\\n43521\\t2026-01-09 09:08:34\\t\\r\\n43525\\t2026-01-09 09:05:09\\t\\r\\n44014\\t2026-01-09 09:07:16\\t\\r\\n44691\\t2026-01-09 09:06:36\\t\\r\\n44893\\t2026-01-09 09:06:28\\t\\r\\n44893\\t2026-01-09 09:06:30\\t\\r\\n44962\\t2026-01-09 09:08:00\\t\\r\\n44962\\t2026-01-09 ', '2026-01-09 14:40:00.242+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 09:05:00</FromDateTime>\n      <ToDateTime>2026-01-09 09:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (235, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:10</GetTransactionsLogResult><strDataList>1252030\\t2026-01-09 09:11:08\\t\\r\\n2358\\t2026-01-09 09:14:39\\t\\r\\n33012\\t2026-01-09 09:13:10\\t\\r\\n33012\\t2026-01-09 09:13:14\\t\\r\\n41934\\t2026-01-09 09:12:39\\t\\r\\n41934\\t2026-01-09 09:12:41\\t\\r\\n41999\\t2026-01-09 09:11:32\\t\\r\\n42497\\t2026-01-09 09:10:13\\t\\r\\n43334\\t2026-01-09 09:12:32\\t\\r\\n44724\\t2026-01-09 09:13:34\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 14:45:00.082+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 09:10:00</FromDateTime>\n      <ToDateTime>2026-01-09 09:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (236, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:13</GetTransactionsLogResult><strDataList>1241012\\t2026-01-09 09:17:34\\t\\r\\n1241012\\t2026-01-09 09:17:37\\t\\r\\n1251223\\t2026-01-09 09:16:47\\t\\r\\n1251223\\t2026-01-09 09:16:49\\t\\r\\n1251438\\t2026-01-09 09:16:28\\t\\r\\n1251438\\t2026-01-09 09:16:30\\t\\r\\n312\\t2026-01-09 09:18:48\\t\\r\\n42753\\t2026-01-09 09:18:53\\t\\r\\n43524\\t2026-01-09 09:16:06\\t\\r\\n44130\\t2026-01-09 09:19:04\\t\\r\\n44414\\t2026-01-09 09:17:45\\t\\r\\nTKCE0001\\t2026-01-09 09:16:21\\t\\r\\nTKCE0001\\t2026-01-09 09:16:24\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 14:50:00.105+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 09:15:00</FromDateTime>\n      <ToDateTime>2026-01-09 09:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (278, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:05:00.075+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:30:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (247, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>1251411\\t2026-01-09 10:14:38\\t\\r\\n43126\\t2026-01-09 10:11:39\\t\\r\\n43126\\t2026-01-09 10:11:42\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 15:45:00.087+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 10:10:00</FromDateTime>\n      <ToDateTime>2026-01-09 10:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (237, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:12</GetTransactionsLogResult><strDataList>43515\\t2026-01-09 09:23:57\\t\\r\\n43515\\t2026-01-09 09:24:01\\t\\r\\n43862\\t2026-01-09 09:24:46\\t\\r\\n43862\\t2026-01-09 09:24:49\\t\\r\\n44192\\t2026-01-09 09:24:09\\t\\r\\n44483\\t2026-01-09 09:24:57\\t\\r\\n44612\\t2026-01-09 09:21:26\\t\\r\\n44612\\t2026-01-09 09:21:29\\t\\r\\n44760\\t2026-01-09 09:22:39\\t\\r\\n44781\\t2026-01-09 09:23:47\\t\\r\\n44781\\t2026-01-09 09:23:50\\t\\r\\n44781\\t2026-01-09 09:23:53\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 14:55:00.063+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 09:20:00</FromDateTime>\n      <ToDateTime>2026-01-09 09:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (238, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:15</GetTransactionsLogResult><strDataList>10\\t2026-01-09 09:27:37\\t\\r\\n10\\t2026-01-09 09:27:40\\t\\r\\n1251094\\t2026-01-09 09:26:23\\t\\r\\n1251252\\t2026-01-09 09:25:38\\t\\r\\n1261004\\t2026-01-09 09:27:26\\t\\r\\n1261008\\t2026-01-09 09:28:28\\t\\r\\n1261008\\t2026-01-09 09:28:31\\t\\r\\n41433\\t2026-01-09 09:29:03\\t\\r\\n41818\\t2026-01-09 09:25:31\\t\\r\\n43105\\t2026-01-09 09:28:48\\t\\r\\n43105\\t2026-01-09 09:28:50\\t\\r\\n43858\\t2026-01-09 09:25:44\\t\\r\\n43858\\t2026-01-09 09:25:48\\t\\r\\n44448\\t2026-01-09 09:27:52\\t\\r\\n44824\\t2026-01-09 09:27:21\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 15:00:00.065+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 09:25:00</FromDateTime>\n      <ToDateTime>2026-01-09 09:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (239, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:23</GetTransactionsLogResult><strDataList>1251093\\t2026-01-09 09:34:43\\t\\r\\n1251165\\t2026-01-09 09:34:04\\t\\r\\n1251391\\t2026-01-09 09:34:29\\t\\r\\n1251391\\t2026-01-09 09:34:32\\t\\r\\n3752\\t2026-01-09 09:31:21\\t\\r\\n3752\\t2026-01-09 09:31:23\\t\\r\\n42539\\t2026-01-09 09:33:13\\t\\r\\n43340\\t2026-01-09 09:33:35\\t\\r\\n43732\\t2026-01-09 09:31:41\\t\\r\\n43732\\t2026-01-09 09:31:43\\t\\r\\n44424\\t2026-01-09 09:31:30\\t\\r\\n44424\\t2026-01-09 09:31:33\\t\\r\\n44539\\t2026-01-09 09:32:49\\t\\r\\n44710\\t2026-01-09 09:32:28\\t\\r\\n44727\\t2026-01-09 09:32:20\\t\\r\\n44733\\t2026-01-09 09:30:32\\t\\r\\n44733\\t2026-01-09 09:30:35\\t\\r\\n44809\\t2026-01-09 09:33:19\\t\\r\\n44851\\t2026-01-09 09:34:37\\t\\r\\n511\\t2026-01-09 09:3', '2026-01-09 15:05:00.074+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 09:30:00</FromDateTime>\n      <ToDateTime>2026-01-09 09:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (244, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>43692\\t2026-01-09 09:59:24\\t\\r\\n43692\\t2026-01-09 09:59:27\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 15:30:00.076+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 09:55:00</FromDateTime>\n      <ToDateTime>2026-01-09 10:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (240, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:23</GetTransactionsLogResult><strDataList>1251177\\t2026-01-09 09:39:00\\t\\r\\n1251211\\t2026-01-09 09:37:25\\t\\r\\n1251243\\t2026-01-09 09:36:19\\t\\r\\n1251297\\t2026-01-09 09:39:40\\t\\r\\n1251297\\t2026-01-09 09:39:43\\t\\r\\n1251297\\t2026-01-09 09:39:45\\t\\r\\n1251356\\t2026-01-09 09:36:10\\t\\r\\n1251356\\t2026-01-09 09:36:12\\t\\r\\n1251399\\t2026-01-09 09:37:06\\t\\r\\n1251424\\t2026-01-09 09:35:06\\t\\r\\n1251436\\t2026-01-09 09:35:25\\t\\r\\n1251451\\t2026-01-09 09:35:14\\t\\r\\n1251451\\t2026-01-09 09:35:17\\t\\r\\n3491\\t2026-01-09 09:36:54\\t\\r\\n41891\\t2026-01-09 09:38:38\\t\\r\\n44057\\t2026-01-09 09:39:33\\t\\r\\n44423\\t2026-01-09 09:39:26\\t\\r\\n44462\\t2026-01-09 09:38:41\\t\\r\\n44477\\t2026-01-09 09:35:42\\t\\r\\n4', '2026-01-09 15:10:00.075+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 09:35:00</FromDateTime>\n      <ToDateTime>2026-01-09 09:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (248, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 15:50:00.071+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 10:15:00</FromDateTime>\n      <ToDateTime>2026-01-09 10:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (241, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:12</GetTransactionsLogResult><strDataList>1251060\\t2026-01-09 09:43:19\\t\\r\\n1251210\\t2026-01-09 09:40:52\\t\\r\\n1251210\\t2026-01-09 09:40:55\\t\\r\\n1251320\\t2026-01-09 09:43:28\\t\\r\\n1251320\\t2026-01-09 09:43:33\\t\\r\\n1251417\\t2026-01-09 09:44:50\\t\\r\\n1251417\\t2026-01-09 09:44:57\\t\\r\\n18\\t2026-01-09 09:42:03\\t\\r\\n18\\t2026-01-09 09:42:09\\t\\r\\n43825\\t2026-01-09 09:42:15\\t\\r\\n43825\\t2026-01-09 09:42:18\\t\\r\\n44500\\t2026-01-09 09:41:10\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 15:15:00.068+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 09:40:00</FromDateTime>\n      <ToDateTime>2026-01-09 09:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (242, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:5</GetTransactionsLogResult><strDataList>1251274\\t2026-01-09 09:48:50\\t\\r\\n1251274\\t2026-01-09 09:48:53\\t\\r\\n43059\\t2026-01-09 09:45:49\\t\\r\\n43059\\t2026-01-09 09:45:54\\t\\r\\n44859\\t2026-01-09 09:45:10\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 15:20:00.073+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 09:45:00</FromDateTime>\n      <ToDateTime>2026-01-09 09:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (243, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:5</GetTransactionsLogResult><strDataList>1241011\\t2026-01-09 09:54:12\\t\\r\\n1241011\\t2026-01-09 09:54:14\\t\\r\\n1251427\\t2026-01-09 09:53:28\\t\\r\\n42661\\t2026-01-09 09:51:12\\t\\r\\n42661\\t2026-01-09 09:51:16\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 15:25:00.074+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 09:50:00</FromDateTime>\n      <ToDateTime>2026-01-09 09:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (245, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:13</GetTransactionsLogResult><strDataList>1241013\\t2026-01-09 10:01:17\\t\\r\\n1241013\\t2026-01-09 10:01:20\\t\\r\\n1251270\\t2026-01-09 10:01:53\\t\\r\\n1251270\\t2026-01-09 10:01:55\\t\\r\\n1251365\\t2026-01-09 10:01:46\\t\\r\\n43036\\t2026-01-09 10:04:42\\t\\r\\n43068\\t2026-01-09 10:01:12\\t\\r\\n44167\\t2026-01-09 10:01:37\\t\\r\\n44472\\t2026-01-09 10:03:02\\t\\r\\n44472\\t2026-01-09 10:03:08\\t\\r\\n44828\\t2026-01-09 10:02:05\\t\\r\\n44828\\t2026-01-09 10:02:08\\t\\r\\n44846\\t2026-01-09 10:01:29\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 15:35:00.084+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 10:00:00</FromDateTime>\n      <ToDateTime>2026-01-09 10:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (249, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 15:55:00.141+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 10:20:00</FromDateTime>\n      <ToDateTime>2026-01-09 10:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (250, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:4</GetTransactionsLogResult><strDataList>1251035\\t2026-01-09 10:28:17\\t\\r\\n1251035\\t2026-01-09 10:28:19\\t\\r\\n1251367\\t2026-01-09 10:26:44\\t\\r\\n702\\t2026-01-09 10:27:16\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:00:00.083+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 10:25:00</FromDateTime>\n      <ToDateTime>2026-01-09 10:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (251, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:4</GetTransactionsLogResult><strDataList>1251035\\t2026-01-09 10:28:17\\t\\r\\n1251035\\t2026-01-09 10:28:19\\t\\r\\n1251367\\t2026-01-09 10:26:44\\t\\r\\n702\\t2026-01-09 10:27:16\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:00:00.111+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 10:25:00</FromDateTime>\n      <ToDateTime>2026-01-09 10:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (252, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>44514\\t2026-01-09 10:34:33\\t\\r\\n44731\\t2026-01-09 10:32:14\\t\\r\\n44731\\t2026-01-09 10:32:16\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:05:00.081+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 10:30:00</FromDateTime>\n      <ToDateTime>2026-01-09 10:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (259, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:20:00.096+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 10:45:00</FromDateTime>\n      <ToDateTime>2026-01-09 10:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (253, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>44514\\t2026-01-09 10:34:33\\t\\r\\n44731\\t2026-01-09 10:32:14\\t\\r\\n44731\\t2026-01-09 10:32:16\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:05:00.091+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 10:30:00</FromDateTime>\n      <ToDateTime>2026-01-09 10:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (254, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:1</GetTransactionsLogResult><strDataList>44491\\t2026-01-09 10:35:40\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:10:00.067+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 10:35:00</FromDateTime>\n      <ToDateTime>2026-01-09 10:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (255, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:1</GetTransactionsLogResult><strDataList>44491\\t2026-01-09 10:35:40\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:10:00.115+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 10:35:00</FromDateTime>\n      <ToDateTime>2026-01-09 10:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (256, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:15:00.067+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 10:40:00</FromDateTime>\n      <ToDateTime>2026-01-09 10:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (257, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:15:00.106+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 10:40:00</FromDateTime>\n      <ToDateTime>2026-01-09 10:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (258, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:20:00.073+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 10:45:00</FromDateTime>\n      <ToDateTime>2026-01-09 10:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (260, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>232\\t2026-01-09 10:53:50\\t\\r\\n232\\t2026-01-09 10:53:52\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:25:00.067+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 10:50:00</FromDateTime>\n      <ToDateTime>2026-01-09 10:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (267, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:40:00.118+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:05:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (261, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>232\\t2026-01-09 10:53:50\\t\\r\\n232\\t2026-01-09 10:53:52\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:25:00.079+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 10:50:00</FromDateTime>\n      <ToDateTime>2026-01-09 10:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (262, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>44861\\t2026-01-09 10:55:45\\t\\r\\n44861\\t2026-01-09 10:55:48\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:30:00.106+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 10:55:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (263, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>44861\\t2026-01-09 10:55:45\\t\\r\\n44861\\t2026-01-09 10:55:48\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:30:00.11+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 10:55:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (264, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>43285\\t2026-01-09 11:01:06\\t\\r\\n43285\\t2026-01-09 11:01:10\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:35:00.067+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:00:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (265, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>43285\\t2026-01-09 11:01:06\\t\\r\\n43285\\t2026-01-09 11:01:10\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:35:00.067+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:00:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (266, 'BRM9203460596', 'BlockUnblockUser', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><BlockUnblockUserResponse xmlns=\\"http://tempuri.org/\\"><BlockUnblockUserResult>success</BlockUnblockUserResult><CommandId>1297066</CommandId></BlockUnblockUserResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:36:48.328+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <BlockUnblockUser xmlns="http://tempuri.org/">\n      <APIKey></APIKey>\n      <EmployeeCode>44824</EmployeeCode>\n      <EmployeeName>undefined</EmployeeName>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <IsBlock>false</IsBlock>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <CommandId>1767956808</CommandId>\n    </BlockUnblockUser>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (268, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:40:00.12+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:05:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (269, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:45:00.064+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:10:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (270, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:45:00.105+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:10:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (271, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>43830\\t2026-01-09 11:16:22\\t\\r\\n43830\\t2026-01-09 11:16:25\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:50:00.074+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:15:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (272, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>43830\\t2026-01-09 11:16:22\\t\\r\\n43830\\t2026-01-09 11:16:25\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:50:00.074+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:15:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (273, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:55:00.062+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:20:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (274, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 16:55:00.062+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:20:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (275, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:00:00.07+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:25:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (276, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:00:00.128+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:25:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (277, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:05:00.075+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:30:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (279, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:10:00.076+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (280, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:10:00.125+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (281, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:15:00.075+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:40:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (282, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:15:00.118+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:40:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (283, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:20:00.072+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:45:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (284, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:20:00.072+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:45:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (285, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:25:00.074+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:50:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (286, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:25:00.207+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:55:00</FromDateTime>\n      <ToDateTime>2026-01-09 11:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (287, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:30:00.067+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:55:00</FromDateTime>\n      <ToDateTime>2026-01-09 12:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (288, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:30:00.067+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 11:55:00</FromDateTime>\n      <ToDateTime>2026-01-09 12:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (289, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:35:00.068+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 12:00:00</FromDateTime>\n      <ToDateTime>2026-01-09 12:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (290, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:35:00.122+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 12:00:00</FromDateTime>\n      <ToDateTime>2026-01-09 12:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (291, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:40:00.072+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 12:05:00</FromDateTime>\n      <ToDateTime>2026-01-09 12:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (292, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:40:00.072+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 12:05:00</FromDateTime>\n      <ToDateTime>2026-01-09 12:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (293, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:45:00.064+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 12:10:00</FromDateTime>\n      <ToDateTime>2026-01-09 12:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (294, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:45:00.107+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 12:10:00</FromDateTime>\n      <ToDateTime>2026-01-09 12:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (295, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:50:00.077+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 12:15:00</FromDateTime>\n      <ToDateTime>2026-01-09 12:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (296, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:50:00.072+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 12:15:00</FromDateTime>\n      <ToDateTime>2026-01-09 12:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (297, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:55:00.115+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 12:20:00</FromDateTime>\n      <ToDateTime>2026-01-09 12:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (298, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 17:55:00.115+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 12:20:00</FromDateTime>\n      <ToDateTime>2026-01-09 12:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (299, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 18:00:00.215+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 12:25:00</FromDateTime>\n      <ToDateTime>2026-01-09 12:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (300, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-09 18:00:00.215+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 12:25:00</FromDateTime>\n      <ToDateTime>2026-01-09 12:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (301, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:392</GetTransactionsLogResult><strDataList>10\\t2026-01-09 18:07:22\\t\\r\\n10\\t2026-01-09 18:07:25\\t\\r\\n110\\t2026-01-09 17:28:12\\t\\r\\n110\\t2026-01-09 17:28:15\\t\\r\\n110\\t2026-01-09 17:28:18\\t\\r\\n1241011\\t2026-01-09 18:51:33\\t\\r\\n1241011\\t2026-01-09 18:51:36\\t\\r\\n1241012\\t2026-01-09 18:34:23\\t\\r\\n1241012\\t2026-01-09 18:34:26\\t\\r\\n1241013\\t2026-01-09 18:35:55\\t\\r\\n1241015\\t2026-01-09 17:16:04\\t\\r\\n1241015\\t2026-01-09 17:16:07\\t\\r\\n1241016\\t2026-01-09 17:23:46\\t\\r\\n1241016\\t2026-01-09 17:23:49\\t\\r\\n1243003\\t2026-01-09 15:46:46\\t\\r\\n1243003\\t2026-01-09 15:46:49\\t\\r\\n1251027\\t2026-01-09 17:45:25\\t\\r\\n1251027\\t2026-01-09 17:45:27\\t\\r\\n1251033\\t2026-01-09 18:49:07\\t\\r\\n1251033\\t', '2026-01-10 10:45:00.194+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-09 12:30:00</FromDateTime>\n      <ToDateTime>2026-01-10 05:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (302, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 10:50:00.073+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 05:15:00</FromDateTime>\n      <ToDateTime>2026-01-10 05:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (303, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 10:55:00.106+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 05:20:00</FromDateTime>\n      <ToDateTime>2026-01-10 05:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (304, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 11:00:00.069+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 05:25:00</FromDateTime>\n      <ToDateTime>2026-01-10 05:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (305, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 11:03:12.969+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 05:30:00</FromDateTime>\n      <ToDateTime>2026-01-10 05:33:12</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (306, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 11:05:00.057+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 05:33:12</FromDateTime>\n      <ToDateTime>2026-01-10 05:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (307, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 11:10:00.107+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 05:35:00</FromDateTime>\n      <ToDateTime>2026-01-10 05:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (308, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 11:15:00.066+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 05:40:00</FromDateTime>\n      <ToDateTime>2026-01-10 05:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (309, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 11:20:00.065+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 05:45:00</FromDateTime>\n      <ToDateTime>2026-01-10 05:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (310, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>44677\\t2026-01-10 05:50:55\\t\\r\\n44677\\t2026-01-10 05:50:57\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 11:25:00.095+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 05:50:00</FromDateTime>\n      <ToDateTime>2026-01-10 05:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (311, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:4</GetTransactionsLogResult><strDataList>44967\\t2026-01-10 05:58:53\\t\\r\\n44967\\t2026-01-10 05:58:55\\t\\r\\n44999\\t2026-01-10 05:55:50\\t\\r\\n44999\\t2026-01-10 05:55:53\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 11:30:00.06+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 05:55:00</FromDateTime>\n      <ToDateTime>2026-01-10 06:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (312, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 11:35:00.072+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 06:00:00</FromDateTime>\n      <ToDateTime>2026-01-10 06:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (313, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:5</GetTransactionsLogResult><strDataList>1251219\\t2026-01-10 06:11:59\\t\\r\\n1251219\\t2026-01-10 06:12:02\\t\\r\\n1251219\\t2026-01-10 06:12:07\\t\\r\\n3977\\t2026-01-10 06:06:45\\t\\r\\n3977\\t2026-01-10 06:06:48\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 11:45:00.116+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 06:05:00</FromDateTime>\n      <ToDateTime>2026-01-10 06:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (314, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 11:50:00.075+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 06:15:00</FromDateTime>\n      <ToDateTime>2026-01-10 06:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (315, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 11:55:00.076+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 06:20:00</FromDateTime>\n      <ToDateTime>2026-01-10 06:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (316, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 12:00:00.064+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 06:25:00</FromDateTime>\n      <ToDateTime>2026-01-10 06:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (317, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 12:05:00.068+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 06:30:00</FromDateTime>\n      <ToDateTime>2026-01-10 06:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (318, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 12:10:00.072+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 06:35:00</FromDateTime>\n      <ToDateTime>2026-01-10 06:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (319, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 12:15:00.074+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 06:40:00</FromDateTime>\n      <ToDateTime>2026-01-10 06:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (320, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 12:20:00.102+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 06:45:00</FromDateTime>\n      <ToDateTime>2026-01-10 06:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (321, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 12:25:00.079+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 06:50:00</FromDateTime>\n      <ToDateTime>2026-01-10 06:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (322, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>44574\\t2026-01-10 06:55:10\\t\\r\\n44574\\t2026-01-10 06:55:13\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 12:30:00.065+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 06:55:00</FromDateTime>\n      <ToDateTime>2026-01-10 07:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (323, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>43829\\t2026-01-10 07:01:52\\t\\r\\n43829\\t2026-01-10 07:01:55\\t\\r\\n43829\\t2026-01-10 07:01:58\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 12:35:00.1+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 07:00:00</FromDateTime>\n      <ToDateTime>2026-01-10 07:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (324, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 12:40:00.066+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 07:05:00</FromDateTime>\n      <ToDateTime>2026-01-10 07:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (325, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 12:45:00.071+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 07:10:00</FromDateTime>\n      <ToDateTime>2026-01-10 07:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (326, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 12:50:00.063+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 07:15:00</FromDateTime>\n      <ToDateTime>2026-01-10 07:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (327, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 12:55:00.168+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 07:20:00</FromDateTime>\n      <ToDateTime>2026-01-10 07:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (328, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>44962\\t2026-01-10 07:25:17\\t\\r\\n44962\\t2026-01-10 07:25:54\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 13:00:00.118+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 07:25:00</FromDateTime>\n      <ToDateTime>2026-01-10 07:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (329, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 13:05:00.066+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 07:30:00</FromDateTime>\n      <ToDateTime>2026-01-10 07:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (330, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 13:10:00.067+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 07:35:00</FromDateTime>\n      <ToDateTime>2026-01-10 07:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (331, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 13:15:00.115+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 07:40:00</FromDateTime>\n      <ToDateTime>2026-01-10 07:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (332, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>42055\\t2026-01-10 07:47:07\\t\\r\\n42055\\t2026-01-10 07:47:10\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 13:20:00.123+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 07:45:00</FromDateTime>\n      <ToDateTime>2026-01-10 07:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (333, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 13:25:00.077+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 07:50:00</FromDateTime>\n      <ToDateTime>2026-01-10 07:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (334, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>570\\t2026-01-10 07:59:52\\t\\r\\n570\\t2026-01-10 07:59:54\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 13:30:00.09+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 07:55:00</FromDateTime>\n      <ToDateTime>2026-01-10 08:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (335, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>44888\\t2026-01-10 08:02:41\\t\\r\\n44888\\t2026-01-10 08:02:44\\t\\r\\n44888\\t2026-01-10 08:02:46\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 13:35:00.066+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 08:00:00</FromDateTime>\n      <ToDateTime>2026-01-10 08:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (336, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:6</GetTransactionsLogResult><strDataList>1253004\\t2026-01-10 08:09:08\\t\\r\\n1253004\\t2026-01-10 08:09:14\\t\\r\\n44269\\t2026-01-10 08:07:14\\t\\r\\n44354\\t2026-01-10 08:06:37\\t\\r\\n44354\\t2026-01-10 08:06:43\\t\\r\\n44354\\t2026-01-10 08:06:51\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 13:40:00.128+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 08:05:00</FromDateTime>\n      <ToDateTime>2026-01-10 08:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (337, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:11</GetTransactionsLogResult><strDataList>283\\t2026-01-10 08:10:22\\t\\r\\n283\\t2026-01-10 08:10:24\\t\\r\\n283\\t2026-01-10 08:10:27\\t\\r\\n283\\t2026-01-10 08:10:29\\t\\r\\n283\\t2026-01-10 08:10:31\\t\\r\\n283\\t2026-01-10 08:10:34\\t\\r\\n283\\t2026-01-10 08:10:36\\t\\r\\n283\\t2026-01-10 08:10:38\\t\\r\\n283\\t2026-01-10 08:10:41\\t\\r\\n283\\t2026-01-10 08:10:43\\t\\r\\n283\\t2026-01-10 08:10:46\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 13:45:00.125+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 08:10:00</FromDateTime>\n      <ToDateTime>2026-01-10 08:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (338, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>1251395\\t2026-01-10 08:18:42\\t\\r\\n1251395\\t2026-01-10 08:18:48\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 13:50:00.063+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 08:15:00</FromDateTime>\n      <ToDateTime>2026-01-10 08:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (339, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:5</GetTransactionsLogResult><strDataList>1251463\\t2026-01-10 08:20:42\\t\\r\\n1251463\\t2026-01-10 08:20:44\\t\\r\\n1251463\\t2026-01-10 08:20:47\\t\\r\\n43489\\t2026-01-10 08:24:40\\t\\r\\n43489\\t2026-01-10 08:24:43\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 13:55:00.074+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 08:20:00</FromDateTime>\n      <ToDateTime>2026-01-10 08:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (340, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>1241016\\t2026-01-10 08:27:55\\t\\r\\n1241016\\t2026-01-10 08:27:57\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 14:00:00.066+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 08:25:00</FromDateTime>\n      <ToDateTime>2026-01-10 08:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (372, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 16:40:00.117+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 11:05:00</FromDateTime>\n      <ToDateTime>2026-01-10 11:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (341, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:7</GetTransactionsLogResult><strDataList>1243003\\t2026-01-10 08:31:29\\t\\r\\n1243003\\t2026-01-10 08:31:31\\t\\r\\n44348\\t2026-01-10 08:31:46\\t\\r\\n44348\\t2026-01-10 08:31:48\\t\\r\\n44849\\t2026-01-10 08:33:47\\t\\r\\n44849\\t2026-01-10 08:33:50\\t\\r\\n44849\\t2026-01-10 08:33:52\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 14:05:00.063+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 08:30:00</FromDateTime>\n      <ToDateTime>2026-01-10 08:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (342, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:11</GetTransactionsLogResult><strDataList>110\\t2026-01-10 08:39:23\\t\\r\\n110\\t2026-01-10 08:39:25\\t\\r\\n3430\\t2026-01-10 08:39:17\\t\\r\\n3541\\t2026-01-10 08:36:23\\t\\r\\n3541\\t2026-01-10 08:36:25\\t\\r\\n43747\\t2026-01-10 08:35:16\\t\\r\\n43747\\t2026-01-10 08:35:18\\t\\r\\n43790\\t2026-01-10 08:37:58\\t\\r\\n43790\\t2026-01-10 08:38:01\\t\\r\\n44446\\t2026-01-10 08:39:06\\t\\r\\n44446\\t2026-01-10 08:39:08\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 14:10:00.065+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 08:35:00</FromDateTime>\n      <ToDateTime>2026-01-10 08:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (343, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:7</GetTransactionsLogResult><strDataList>42364\\t2026-01-10 08:41:11\\t\\r\\n42364\\t2026-01-10 08:41:13\\t\\r\\n44548\\t2026-01-10 08:43:00\\t\\r\\n44548\\t2026-01-10 08:43:02\\t\\r\\n961\\t2026-01-10 08:42:32\\t\\r\\n961\\t2026-01-10 08:42:35\\t\\r\\n961\\t2026-01-10 08:42:37\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 14:15:00.068+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 08:40:00</FromDateTime>\n      <ToDateTime>2026-01-10 08:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (344, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:22</GetTransactionsLogResult><strDataList>1251027\\t2026-01-10 08:47:03\\t\\r\\n1251027\\t2026-01-10 08:47:05\\t\\r\\n1251438\\t2026-01-10 08:48:51\\t\\r\\n1251438\\t2026-01-10 08:48:54\\t\\r\\n33038\\t2026-01-10 08:47:54\\t\\r\\n33038\\t2026-01-10 08:47:56\\t\\r\\n33041\\t2026-01-10 08:49:13\\t\\r\\n33041\\t2026-01-10 08:49:16\\t\\r\\n3482\\t2026-01-10 08:45:47\\t\\r\\n3482\\t2026-01-10 08:45:49\\t\\r\\n41653\\t2026-01-10 08:45:56\\t\\r\\n42728\\t2026-01-10 08:45:41\\t\\r\\n42728\\t2026-01-10 08:45:44\\t\\r\\n43721\\t2026-01-10 08:49:21\\t\\r\\n43721\\t2026-01-10 08:49:24\\t\\r\\n44554\\t2026-01-10 08:45:34\\t\\r\\n44554\\t2026-01-10 08:45:37\\t\\r\\n44584\\t2026-01-10 08:46:02\\t\\r\\n44584\\t2026-01-10 08:46:16\\t\\r\\n44938\\t2026-01-10 08', '2026-01-10 14:20:00.068+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 08:45:00</FromDateTime>\n      <ToDateTime>2026-01-10 08:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (358, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:1</GetTransactionsLogResult><strDataList>1241013\\t2026-01-10 09:58:56\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 15:30:00.049+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 09:55:00</FromDateTime>\n      <ToDateTime>2026-01-10 10:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (345, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:29</GetTransactionsLogResult><strDataList>1251056\\t2026-01-10 08:50:47\\t\\r\\n1251056\\t2026-01-10 08:50:49\\t\\r\\n1251218\\t2026-01-10 08:50:29\\t\\r\\n1251223\\t2026-01-10 08:52:38\\t\\r\\n1251227\\t2026-01-10 08:55:00\\t\\r\\n1251437\\t2026-01-10 08:54:18\\t\\r\\n1252038\\t2026-01-10 08:52:44\\t\\r\\n32988\\t2026-01-10 08:53:42\\t\\r\\n32990\\t2026-01-10 08:53:36\\t\\r\\n33039\\t2026-01-10 08:54:04\\t\\r\\n33039\\t2026-01-10 08:54:07\\t\\r\\n33040\\t2026-01-10 08:50:01\\t\\r\\n33040\\t2026-01-10 08:50:03\\t\\r\\n42054\\t2026-01-10 08:54:52\\t\\r\\n42054\\t2026-01-10 08:54:54\\t\\r\\n42489\\t2026-01-10 08:53:58\\t\\r\\n42489\\t2026-01-10 08:54:00\\t\\r\\n43352\\t2026-01-10 08:52:10\\t\\r\\n43352\\t2026-01-10 08:52:12\\t\\r\\n44130\\t2026-', '2026-01-10 14:25:00.136+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 08:50:00</FromDateTime>\n      <ToDateTime>2026-01-10 08:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (346, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:33</GetTransactionsLogResult><strDataList>1251227\\t2026-01-10 08:55:00\\t\\r\\n1251227\\t2026-01-10 08:55:03\\t\\r\\n1251385\\t2026-01-10 08:55:38\\t\\r\\n1251385\\t2026-01-10 08:55:40\\t\\r\\n1251420\\t2026-01-10 08:59:51\\t\\r\\n1251420\\t2026-01-10 08:59:53\\t\\r\\n1252035\\t2026-01-10 08:58:02\\t\\r\\n1253035\\t2026-01-10 08:56:27\\t\\r\\n33005\\t2026-01-10 08:55:31\\t\\r\\n33005\\t2026-01-10 08:55:33\\t\\r\\n33009\\t2026-01-10 08:55:46\\t\\r\\n42132\\t2026-01-10 08:55:11\\t\\r\\n43238\\t2026-01-10 08:58:38\\t\\r\\n43393\\t2026-01-10 08:55:16\\t\\r\\n43393\\t2026-01-10 08:55:18\\t\\r\\n43689\\t2026-01-10 08:57:15\\t\\r\\n43689\\t2026-01-10 08:57:20\\t\\r\\n43689\\t2026-01-10 08:57:23\\t\\r\\n43711\\t2026-01-10 08:56:10\\t\\r\\n44355\\t202', '2026-01-10 14:30:00.124+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 08:55:00</FromDateTime>\n      <ToDateTime>2026-01-10 09:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (347, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:28</GetTransactionsLogResult><strDataList>1251103\\t2026-01-10 09:01:18\\t\\r\\n1251103\\t2026-01-10 09:01:21\\t\\r\\n1251200\\t2026-01-10 09:00:18\\t\\r\\n1251200\\t2026-01-10 09:00:20\\t\\r\\n1251317\\t2026-01-10 09:02:13\\t\\r\\n1251379\\t2026-01-10 09:02:56\\t\\r\\n1251379\\t2026-01-10 09:02:58\\t\\r\\n234\\t2026-01-10 09:01:07\\t\\r\\n234\\t2026-01-10 09:01:10\\t\\r\\n31520\\t2026-01-10 09:01:57\\t\\r\\n31520\\t2026-01-10 09:02:00\\t\\r\\n3927\\t2026-01-10 09:02:30\\t\\r\\n3927\\t2026-01-10 09:02:33\\t\\r\\n42753\\t2026-01-10 09:01:43\\t\\r\\n42995\\t2026-01-10 09:01:26\\t\\r\\n42995\\t2026-01-10 09:01:28\\t\\r\\n43497\\t2026-01-10 09:02:06\\t\\r\\n43521\\t2026-01-10 09:01:01\\t\\r\\n43521\\t2026-01-10 09:01:03\\t\\r\\n43525\\t2026-01-10 ', '2026-01-10 14:35:00.1+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 09:00:00</FromDateTime>\n      <ToDateTime>2026-01-10 09:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (348, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:9</GetTransactionsLogResult><strDataList>1251408\\t2026-01-10 09:05:21\\t\\r\\n1251408\\t2026-01-10 09:05:24\\t\\r\\n1251465\\t2026-01-10 09:06:26\\t\\r\\n3590\\t2026-01-10 09:07:31\\t\\r\\n3590\\t2026-01-10 09:07:33\\t\\r\\n44202\\t2026-01-10 09:06:37\\t\\r\\n44202\\t2026-01-10 09:06:39\\t\\r\\n44691\\t2026-01-10 09:08:11\\t\\r\\n44691\\t2026-01-10 09:08:14\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 14:40:00.062+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 09:05:00</FromDateTime>\n      <ToDateTime>2026-01-10 09:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (349, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:15</GetTransactionsLogResult><strDataList>1251033\\t2026-01-10 09:13:35\\t\\r\\n1251033\\t2026-01-10 09:13:37\\t\\r\\n1251356\\t2026-01-10 09:14:36\\t\\r\\n1251356\\t2026-01-10 09:14:39\\t\\r\\n1251391\\t2026-01-10 09:13:50\\t\\r\\n1251391\\t2026-01-10 09:13:52\\t\\r\\n41999\\t2026-01-10 09:11:21\\t\\r\\n43923\\t2026-01-10 09:13:10\\t\\r\\n43923\\t2026-01-10 09:13:13\\t\\r\\n44014\\t2026-01-10 09:13:42\\t\\r\\n44352\\t2026-01-10 09:10:29\\t\\r\\n44352\\t2026-01-10 09:10:33\\t\\r\\n44352\\t2026-01-10 09:10:36\\t\\r\\nTKCE0001\\t2026-01-10 09:12:36\\t\\r\\nTKCE0001\\t2026-01-10 09:12:41\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 14:45:00.082+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 09:10:00</FromDateTime>\n      <ToDateTime>2026-01-10 09:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (350, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:8</GetTransactionsLogResult><strDataList>1241012\\t2026-01-10 09:19:01\\t\\r\\n1241012\\t2026-01-10 09:19:04\\t\\r\\n1251105\\t2026-01-10 09:18:46\\t\\r\\n1251105\\t2026-01-10 09:18:50\\t\\r\\n1261008\\t2026-01-10 09:19:48\\t\\r\\n1261008\\t2026-01-10 09:19:51\\t\\r\\n1261008\\t2026-01-10 09:19:53\\t\\r\\n312\\t2026-01-10 09:16:12\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 14:50:00.072+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 09:15:00</FromDateTime>\n      <ToDateTime>2026-01-10 09:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (351, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:12</GetTransactionsLogResult><strDataList>1251060\\t2026-01-10 09:24:19\\t\\r\\n1251094\\t2026-01-10 09:22:01\\t\\r\\n1251210\\t2026-01-10 09:24:54\\t\\r\\n1251210\\t2026-01-10 09:24:56\\t\\r\\n41818\\t2026-01-10 09:21:23\\t\\r\\n41818\\t2026-01-10 09:21:27\\t\\r\\n43858\\t2026-01-10 09:21:15\\t\\r\\n43858\\t2026-01-10 09:21:17\\t\\r\\n43862\\t2026-01-10 09:24:25\\t\\r\\n43862\\t2026-01-10 09:24:33\\t\\r\\n44483\\t2026-01-10 09:24:40\\t\\r\\n44760\\t2026-01-10 09:23:58\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 14:55:00.074+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 09:20:00</FromDateTime>\n      <ToDateTime>2026-01-10 09:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (352, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:28</GetTransactionsLogResult><strDataList>10\\t2026-01-10 09:26:04\\t\\r\\n10\\t2026-01-10 09:26:06\\t\\r\\n10\\t2026-01-10 09:26:09\\t\\r\\n1251093\\t2026-01-10 09:25:19\\t\\r\\n1251211\\t2026-01-10 09:25:25\\t\\r\\n1251417\\t2026-01-10 09:28:09\\t\\r\\n1261004\\t2026-01-10 09:25:38\\t\\r\\n41433\\t2026-01-10 09:28:15\\t\\r\\n41934\\t2026-01-10 09:26:22\\t\\r\\n41934\\t2026-01-10 09:26:28\\t\\r\\n43515\\t2026-01-10 09:27:28\\t\\r\\n43515\\t2026-01-10 09:27:31\\t\\r\\n44414\\t2026-01-10 09:26:33\\t\\r\\n44414\\t2026-01-10 09:26:35\\t\\r\\n44500\\t2026-01-10 09:25:01\\t\\r\\n44612\\t2026-01-10 09:25:46\\t\\r\\n44612\\t2026-01-10 09:25:49\\t\\r\\n44733\\t2026-01-10 09:26:40\\t\\r\\n44781\\t2026-01-10 09:27:07\\t\\r\\n44781\\t2026-01-10 09:27:10\\', '2026-01-10 15:00:00.061+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 09:25:00</FromDateTime>\n      <ToDateTime>2026-01-10 09:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (359, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:4</GetTransactionsLogResult><strDataList>43126\\t2026-01-10 10:03:37\\t\\r\\n43126\\t2026-01-10 10:03:40\\t\\r\\n44472\\t2026-01-10 10:01:14\\t\\r\\n44472\\t2026-01-10 10:01:16\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 15:35:00.093+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 10:00:00</FromDateTime>\n      <ToDateTime>2026-01-10 10:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (353, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:17</GetTransactionsLogResult><strDataList>1251252\\t2026-01-10 09:32:16\\t\\r\\n1251274\\t2026-01-10 09:34:11\\t\\r\\n1251274\\t2026-01-10 09:34:13\\t\\r\\n1251350\\t2026-01-10 09:31:55\\t\\r\\n1251350\\t2026-01-10 09:31:57\\t\\r\\n1251424\\t2026-01-10 09:32:46\\t\\r\\n2358\\t2026-01-10 09:31:25\\t\\r\\n41891\\t2026-01-10 09:34:44\\t\\r\\n42539\\t2026-01-10 09:32:25\\t\\r\\n43105\\t2026-01-10 09:32:52\\t\\r\\n43659\\t2026-01-10 09:34:40\\t\\r\\n43825\\t2026-01-10 09:32:02\\t\\r\\n43825\\t2026-01-10 09:32:05\\t\\r\\n44448\\t2026-01-10 09:30:26\\t\\r\\n44448\\t2026-01-10 09:30:35\\t\\r\\n44516\\t2026-01-10 09:33:20\\t\\r\\n44851\\t2026-01-10 09:32:31\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 15:05:00.072+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 09:30:00</FromDateTime>\n      <ToDateTime>2026-01-10 09:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (354, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:16</GetTransactionsLogResult><strDataList>1251243\\t2026-01-10 09:38:49\\t\\r\\n1251297\\t2026-01-10 09:35:01\\t\\r\\n1251297\\t2026-01-10 09:35:03\\t\\r\\n1251399\\t2026-01-10 09:35:53\\t\\r\\n1251436\\t2026-01-10 09:37:44\\t\\r\\n1251451\\t2026-01-10 09:37:37\\t\\r\\n3491\\t2026-01-10 09:35:16\\t\\r\\n43340\\t2026-01-10 09:38:29\\t\\r\\n43732\\t2026-01-10 09:35:20\\t\\r\\n43732\\t2026-01-10 09:35:25\\t\\r\\n44057\\t2026-01-10 09:36:23\\t\\r\\n44192\\t2026-01-10 09:35:40\\t\\r\\n44710\\t2026-01-10 09:38:41\\t\\r\\n44727\\t2026-01-10 09:38:24\\t\\r\\n44736\\t2026-01-10 09:37:24\\t\\r\\n511\\t2026-01-10 09:39:01\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 15:10:00.052+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 09:35:00</FromDateTime>\n      <ToDateTime>2026-01-10 09:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (355, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:12</GetTransactionsLogResult><strDataList>1251177\\t2026-01-10 09:41:51\\t\\r\\n1251254\\t2026-01-10 09:43:15\\t\\r\\n1251254\\t2026-01-10 09:43:17\\t\\r\\n1251320\\t2026-01-10 09:44:53\\t\\r\\n1251320\\t2026-01-10 09:44:55\\t\\r\\n1251366\\t2026-01-10 09:43:23\\t\\r\\n44423\\t2026-01-10 09:41:19\\t\\r\\n44424\\t2026-01-10 09:43:30\\t\\r\\n44424\\t2026-01-10 09:43:32\\t\\r\\n44462\\t2026-01-10 09:40:07\\t\\r\\n44477\\t2026-01-10 09:41:54\\t\\r\\n44848\\t2026-01-10 09:41:31\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 15:15:00.128+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 09:40:00</FromDateTime>\n      <ToDateTime>2026-01-10 09:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (356, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:5</GetTransactionsLogResult><strDataList>1251365\\t2026-01-10 09:47:02\\t\\r\\n42661\\t2026-01-10 09:46:50\\t\\r\\n42661\\t2026-01-10 09:46:57\\t\\r\\n44911\\t2026-01-10 09:49:54\\t\\r\\n44911\\t2026-01-10 09:49:56\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 15:20:00.073+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 09:45:00</FromDateTime>\n      <ToDateTime>2026-01-10 09:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (365, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:1</GetTransactionsLogResult><strDataList>44491\\t2026-01-10 10:30:36\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 16:05:00.107+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 10:30:00</FromDateTime>\n      <ToDateTime>2026-01-10 10:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (357, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:11</GetTransactionsLogResult><strDataList>1241011\\t2026-01-10 09:53:23\\t\\r\\n1241011\\t2026-01-10 09:53:25\\t\\r\\n3752\\t2026-01-10 09:52:23\\t\\r\\n3752\\t2026-01-10 09:52:26\\t\\r\\n42904\\t2026-01-10 09:52:44\\t\\r\\n42904\\t2026-01-10 09:52:46\\t\\r\\n42924\\t2026-01-10 09:54:35\\t\\r\\n42924\\t2026-01-10 09:54:37\\t\\r\\n43059\\t2026-01-10 09:51:35\\t\\r\\n43059\\t2026-01-10 09:52:03\\t\\r\\n44539\\t2026-01-10 09:53:00\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 15:25:00.105+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 09:50:00</FromDateTime>\n      <ToDateTime>2026-01-10 09:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (360, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:10</GetTransactionsLogResult><strDataList>1251367\\t2026-01-10 10:05:34\\t\\r\\n3725\\t2026-01-10 10:08:24\\t\\r\\n3801\\t2026-01-10 10:06:55\\t\\r\\n43036\\t2026-01-10 10:06:32\\t\\r\\n43068\\t2026-01-10 10:09:22\\t\\r\\n43692\\t2026-01-10 10:06:26\\t\\r\\n44167\\t2026-01-10 10:07:36\\t\\r\\n44167\\t2026-01-10 10:07:38\\t\\r\\n44828\\t2026-01-10 10:08:39\\t\\r\\n44828\\t2026-01-10 10:08:45\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 15:40:00.081+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 10:05:00</FromDateTime>\n      <ToDateTime>2026-01-10 10:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (361, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 15:45:00.066+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 10:10:00</FromDateTime>\n      <ToDateTime>2026-01-10 10:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (362, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 15:50:00.054+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 10:15:00</FromDateTime>\n      <ToDateTime>2026-01-10 10:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (363, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>1251411\\t2026-01-10 10:21:14\\t\\r\\n44731\\t2026-01-10 10:20:44\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 15:55:00.101+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 10:20:00</FromDateTime>\n      <ToDateTime>2026-01-10 10:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (364, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>1251270\\t2026-01-10 10:25:35\\t\\r\\n1251270\\t2026-01-10 10:25:41\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 16:00:00.069+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 10:25:00</FromDateTime>\n      <ToDateTime>2026-01-10 10:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (366, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>43285\\t2026-01-10 10:38:15\\t\\r\\n43285\\t2026-01-10 10:38:18\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 16:10:00.101+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 10:35:00</FromDateTime>\n      <ToDateTime>2026-01-10 10:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (367, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 16:15:00.078+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 10:40:00</FromDateTime>\n      <ToDateTime>2026-01-10 10:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (368, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>44931\\t2026-01-10 10:48:43\\t\\r\\n44931\\t2026-01-10 10:48:46\\t\\r\\n44931\\t2026-01-10 10:48:48\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 16:20:00.083+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 10:45:00</FromDateTime>\n      <ToDateTime>2026-01-10 10:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (369, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 16:25:00.118+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 10:50:00</FromDateTime>\n      <ToDateTime>2026-01-10 10:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (370, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:7</GetTransactionsLogResult><strDataList>232\\t2026-01-10 10:59:31\\t\\r\\n232\\t2026-01-10 10:59:33\\t\\r\\n3459\\t2026-01-10 10:55:27\\t\\r\\n3459\\t2026-01-10 10:55:29\\t\\r\\n44861\\t2026-01-10 10:55:34\\t\\r\\n44861\\t2026-01-10 10:55:37\\t\\r\\n702\\t2026-01-10 10:57:55\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 16:30:00.062+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 10:55:00</FromDateTime>\n      <ToDateTime>2026-01-10 11:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (371, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:1</GetTransactionsLogResult><strDataList>44396\\t2026-01-10 11:03:24\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 16:35:00.069+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 11:00:00</FromDateTime>\n      <ToDateTime>2026-01-10 11:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (373, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 16:45:00.049+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 11:10:00</FromDateTime>\n      <ToDateTime>2026-01-10 11:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (374, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 16:50:00.098+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 11:15:00</FromDateTime>\n      <ToDateTime>2026-01-10 11:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (375, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 16:55:00.051+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 11:20:00</FromDateTime>\n      <ToDateTime>2026-01-10 11:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (376, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 17:00:00.187+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 11:25:00</FromDateTime>\n      <ToDateTime>2026-01-10 11:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (377, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 17:05:00.098+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 11:30:00</FromDateTime>\n      <ToDateTime>2026-01-10 11:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (378, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 17:10:00.189+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-10 11:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (379, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 17:15:00.053+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 11:40:00</FromDateTime>\n      <ToDateTime>2026-01-10 11:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (380, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 17:20:00.1+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 11:45:00</FromDateTime>\n      <ToDateTime>2026-01-10 11:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (381, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 17:25:00.052+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 11:50:00</FromDateTime>\n      <ToDateTime>2026-01-10 11:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (382, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 17:30:00.064+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 11:55:00</FromDateTime>\n      <ToDateTime>2026-01-10 12:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (383, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 17:35:00.075+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 12:00:00</FromDateTime>\n      <ToDateTime>2026-01-10 12:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (384, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 17:40:00.07+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 12:05:00</FromDateTime>\n      <ToDateTime>2026-01-10 12:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (385, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 17:45:00.095+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 12:10:00</FromDateTime>\n      <ToDateTime>2026-01-10 12:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (386, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 17:50:00.075+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 12:15:00</FromDateTime>\n      <ToDateTime>2026-01-10 12:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (387, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 17:55:00.063+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 12:20:00</FromDateTime>\n      <ToDateTime>2026-01-10 12:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (388, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 18:00:00.075+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 12:25:00</FromDateTime>\n      <ToDateTime>2026-01-10 12:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (389, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 18:05:00.078+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 12:30:00</FromDateTime>\n      <ToDateTime>2026-01-10 12:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (390, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 18:10:00.085+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 12:35:00</FromDateTime>\n      <ToDateTime>2026-01-10 12:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (391, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 18:15:00.057+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 12:40:00</FromDateTime>\n      <ToDateTime>2026-01-10 12:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (392, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 18:20:00.056+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 12:45:00</FromDateTime>\n      <ToDateTime>2026-01-10 12:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (399, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-12 11:05:00.073+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-12 05:30:00</FromDateTime>\n      <ToDateTime>2026-01-12 05:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (393, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>43524\\t2026-01-10 12:53:16\\t\\r\\n43524\\t2026-01-10 12:53:19\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-10 18:25:00.085+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 12:50:00</FromDateTime>\n      <ToDateTime>2026-01-10 12:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (394, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:554</GetTransactionsLogResult><strDataList>10\\t2026-01-10 18:03:54\\t\\r\\n10\\t2026-01-10 18:03:57\\t\\r\\n110\\t2026-01-10 16:55:33\\t\\r\\n110\\t2026-01-10 16:55:37\\t\\r\\n1241011\\t2026-01-10 19:18:31\\t\\r\\n1241011\\t2026-01-10 19:18:33\\t\\r\\n1241012\\t2026-01-10 18:36:50\\t\\r\\n1241013\\t2026-01-10 18:20:35\\t\\r\\n1241015\\t2026-01-11 08:28:24\\t\\r\\n1241015\\t2026-01-11 08:28:26\\t\\r\\n1241015\\t2026-01-11 17:21:18\\t\\r\\n1241015\\t2026-01-11 17:21:21\\t\\r\\n1241016\\t2026-01-10 17:46:54\\t\\r\\n1241016\\t2026-01-10 17:46:57\\t\\r\\n1243003\\t2026-01-10 15:42:07\\t\\r\\n1251027\\t2026-01-10 18:00:55\\t\\r\\n1251027\\t2026-01-11 08:15:38\\t\\r\\n1251027\\t2026-01-11 08:15:40\\t\\r\\n1251027\\t2026-01-11 16:56:14\\t\\r\\n12510', '2026-01-12 10:45:00.125+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-10 12:55:00</FromDateTime>\n      <ToDateTime>2026-01-12 05:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (395, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-12 10:46:41.488+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-12 05:15:00</FromDateTime>\n      <ToDateTime>2026-01-12 05:16:41</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (396, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-12 10:50:00.066+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-12 05:16:41</FromDateTime>\n      <ToDateTime>2026-01-12 05:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (397, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-12 10:55:00.089+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-12 05:20:00</FromDateTime>\n      <ToDateTime>2026-01-12 05:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');
INSERT INTO public.device_sync_logs VALUES (398, 'BRM9203460596', 'GetTransactionsLog', 'success', '"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"', '2026-01-12 11:00:00.059+05:30', '<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-12 05:25:00</FromDateTime>\n      <ToDateTime>2026-01-12 05:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>', 'http://14.139.238.133:92/iclock/WebAPIService.asmx');


--
-- Data for Name: diet_plan_details; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: diet_plans; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: exercise_library; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.exercise_library VALUES (1, 'Bench Press', 'Chest', NULL, 'Lie on bench, lower bar to chest, press up', true, 0, '2025-12-27 13:26:10.479+05:30');
INSERT INTO public.exercise_library VALUES (2, 'Squats', 'Legs', NULL, 'Stand with feet shoulder-width, lower hips, stand up', true, 0, '2025-12-27 13:26:10.479+05:30');
INSERT INTO public.exercise_library VALUES (3, 'Deadlift', 'Back', NULL, 'Lift barbell from ground to hip level', true, 0, '2025-12-27 13:26:10.479+05:30');
INSERT INTO public.exercise_library VALUES (4, 'Pull-ups', 'Back', NULL, 'Hang from bar, pull body up until chin over bar', true, 0, '2025-12-27 13:26:10.479+05:30');
INSERT INTO public.exercise_library VALUES (5, 'Shoulder Press', 'Shoulders', NULL, 'Press dumbbells overhead from shoulder level', true, 0, '2025-12-27 13:26:10.479+05:30');
INSERT INTO public.exercise_library VALUES (6, 'Bicep Curls', 'Biceps', NULL, 'Curl dumbbells from thigh to shoulder', true, 0, '2025-12-27 13:26:10.479+05:30');
INSERT INTO public.exercise_library VALUES (7, 'Tricep Dips', 'Triceps', NULL, 'Lower and raise body using parallel bars', true, 0, '2025-12-27 13:26:10.479+05:30');
INSERT INTO public.exercise_library VALUES (8, 'Plank', 'Core', NULL, 'Hold body straight in push-up position', true, 0, '2025-12-27 13:26:10.479+05:30');


--
-- Data for Name: food_library; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.food_library VALUES (1, 'Paneer', 100.00, 'g', 265.00, 18.30, 1.20, 20.80, true, true, 0, '2025-12-27 13:26:10.478+05:30');
INSERT INTO public.food_library VALUES (2, 'Chicken Breast', 100.00, 'g', 165.00, 31.00, 0.00, 3.60, false, true, 0, '2025-12-27 13:26:10.478+05:30');
INSERT INTO public.food_library VALUES (3, 'Brown Rice', 100.00, 'g', 111.00, 2.60, 23.00, 0.90, true, true, 0, '2025-12-27 13:26:10.478+05:30');
INSERT INTO public.food_library VALUES (4, 'Egg (Whole)', 100.00, 'g', 155.00, 13.00, 1.10, 11.00, true, true, 0, '2025-12-27 13:26:10.478+05:30');
INSERT INTO public.food_library VALUES (5, 'Banana', 100.00, 'g', 89.00, 1.10, 22.80, 0.30, true, true, 0, '2025-12-27 13:26:10.478+05:30');
INSERT INTO public.food_library VALUES (6, 'Almonds', 100.00, 'g', 579.00, 21.20, 21.60, 49.90, true, true, 0, '2025-12-27 13:26:10.478+05:30');
INSERT INTO public.food_library VALUES (7, 'Sweet Potato', 100.00, 'g', 86.00, 1.60, 20.10, 0.10, true, true, 0, '2025-12-27 13:26:10.478+05:30');
INSERT INTO public.food_library VALUES (8, 'Oats', 100.00, 'g', 389.00, 16.90, 66.30, 6.90, true, true, 0, '2025-12-27 13:26:10.478+05:30');


--
-- Data for Name: gym_branches; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.gym_branches VALUES (1, 'Main Campus Gym', 'MAIN-GYM', 'University Main Campus, Building A', '+91-1234567890', 'main@gym.edu', 'Rajesh Kumar', true, 0, '2025-12-27 13:26:10.215+05:30', '2025-12-27 13:26:10.215+05:30');
INSERT INTO public.gym_branches VALUES (2, 'Hostel Gym', 'HOSTEL-GYM', 'Student Hostel Complex, Block B', '+91-1234567891', 'hostel@gym.edu', 'Priya Sharma', true, 0, '2025-12-27 13:26:10.215+05:30', '2025-12-27 13:26:10.215+05:30');
INSERT INTO public.gym_branches VALUES (3, 'Faculty Gym', 'FACULTY-GYM', 'Faculty Residential Area', '+91-1234567892', 'faculty@gym.edu', 'Amit Patel', true, 0, '2025-12-27 13:26:10.215+05:30', '2025-12-27 13:26:10.215+05:30');


--
-- Data for Name: invoices; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.invoices VALUES (6, 'INV-20260121-0001', 17, 9, 650.00, 0.00, 0.00, 650.00, 650.00, 0.00, 'Paid', '2026-01-21 16:18:18.208+05:30', '[]');


--
-- Data for Name: member_diet_assignments; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: member_workout_assignments; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: packages; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.packages VALUES (2, 1, 'Quarterly Premium', 90, 1350.00, 'Premium access with trainer support for 90 days', true, 0, '2025-12-27 13:26:10.476+05:30');
INSERT INTO public.packages VALUES (3, 1, 'Annual Gold', 365, 5000.00, 'Complete access with diet and workout plans', true, 0, '2025-12-27 13:26:10.476+05:30');
INSERT INTO public.packages VALUES (5, 2, 'Hostel Semester', 180, 1500.00, 'Full semester access for students', true, 0, '2025-12-27 13:26:10.476+05:30');
INSERT INTO public.packages VALUES (1, 1, 'Monthly Basic', 30, 650.00, 'Basic gym access for 30 days', true, 0, '2025-12-27 13:26:10.476+05:30');
INSERT INTO public.packages VALUES (4, 2, 'Hostel Monthly', 30, 300.00, 'Special student rate for hostel gym', true, 0, '2025-12-27 13:26:10.476+05:30');
INSERT INTO public.packages VALUES (6, 3, 'Monthly Basic', 30, 5000.00, 'For Faculty gym', true, 0, '2026-01-02 14:54:57.588+05:30');


--
-- Data for Name: payments; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.payments VALUES (6, 6, 650.00, 'cash', NULL, '2026-01-21 16:18:18.21+05:30');


--
-- Data for Name: permissions; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.permissions VALUES (3, 'biometric.read', 'biometric', 'read', 'View biometric devices and logs', true, '2025-12-30 17:39:32.669+05:30', '2025-12-30 17:39:32.669+05:30');
INSERT INTO public.permissions VALUES (4, 'biometric.create', 'biometric', 'create', 'Register biometric devices', true, '2025-12-30 17:39:32.669+05:30', '2025-12-30 17:39:32.669+05:30');
INSERT INTO public.permissions VALUES (6, 'report.read', 'report', 'read', 'View reports', true, '2025-12-30 17:39:32.669+05:30', '2025-12-30 17:39:32.669+05:30');
INSERT INTO public.permissions VALUES (7, 'branch.view', 'branch', 'view', 'View branch details', true, '2025-12-30 17:39:32.669+05:30', '2025-12-30 17:39:32.669+05:30');
INSERT INTO public.permissions VALUES (8, 'member.view', 'member', 'view', 'View members', true, '2025-12-30 17:39:32.669+05:30', '2025-12-30 17:39:32.669+05:30');
INSERT INTO public.permissions VALUES (17, 'package.create', 'package', 'create', 'Permission to create package', true, '2025-12-30 17:47:56.793+05:30', '2025-12-30 17:47:56.793+05:30');
INSERT INTO public.permissions VALUES (18, 'package.read', 'package', 'read', 'Permission to read package', true, '2025-12-30 17:47:56.794+05:30', '2025-12-30 17:47:56.794+05:30');
INSERT INTO public.permissions VALUES (19, 'package.update', 'package', 'update', 'Permission to update package', true, '2025-12-30 17:47:56.794+05:30', '2025-12-30 17:47:56.794+05:30');
INSERT INTO public.permissions VALUES (21, 'subscription.create', 'subscription', 'create', 'Permission to create subscription', true, '2025-12-30 17:47:56.795+05:30', '2025-12-30 17:47:56.795+05:30');
INSERT INTO public.permissions VALUES (5, 'biometric.block', 'biometric', 'block', 'Block/Unblock users', true, '2025-12-30 17:39:32.669+05:30', '2025-12-30 17:39:32.669+05:30');
INSERT INTO public.permissions VALUES (23, 'subscription.update', 'subscription', 'update', 'Permission to update subscription', true, '2025-12-30 17:47:56.797+05:30', '2025-12-30 17:47:56.797+05:30');
INSERT INTO public.permissions VALUES (30, 'biometric.manage', 'biometric', 'manage', 'Permission to manage biometric', true, '2025-12-30 17:47:56.801+05:30', '2025-12-30 17:47:56.801+05:30');
INSERT INTO public.permissions VALUES (116, 'invoice.create', 'invoice', 'create', 'Permission to create invoice', true, '2025-12-30 18:21:44.456+05:30', '2025-12-30 18:21:44.456+05:30');
INSERT INTO public.permissions VALUES (24, 'diet.create', 'diet', 'create', 'Permission to create diet', true, '2025-12-30 17:47:56.797+05:30', '2025-12-30 17:47:56.797+05:30');
INSERT INTO public.permissions VALUES (9, 'branch.create', 'branch', 'create', 'Permission to create branch', true, '2025-12-30 17:47:56.78+05:30', '2025-12-30 17:47:56.78+05:30');
INSERT INTO public.permissions VALUES (11, 'branch.update', 'branch', 'update', 'Permission to update branch', true, '2025-12-30 17:47:56.789+05:30', '2025-12-30 17:47:56.789+05:30');
INSERT INTO public.permissions VALUES (12, 'branch.delete', 'branch', 'delete', 'Permission to delete branch', true, '2025-12-30 17:47:56.79+05:30', '2025-12-30 17:47:56.79+05:30');
INSERT INTO public.permissions VALUES (26, 'diet.assign', 'diet', 'assign', 'Permission to assign diet', true, '2025-12-30 17:47:56.799+05:30', '2025-12-30 17:47:56.799+05:30');
INSERT INTO public.permissions VALUES (27, 'workout.create', 'workout', 'create', 'Permission to create workout', true, '2025-12-30 17:47:56.799+05:30', '2025-12-30 17:47:56.799+05:30');
INSERT INTO public.permissions VALUES (29, 'workout.assign', 'workout', 'assign', 'Permission to assign workout', true, '2025-12-30 17:47:56.8+05:30', '2025-12-30 17:47:56.8+05:30');
INSERT INTO public.permissions VALUES (14, 'member.read', 'member', 'read', 'Permission to read member', true, '2025-12-30 17:47:56.791+05:30', '2025-12-30 17:47:56.791+05:30');
INSERT INTO public.permissions VALUES (57, 'profile.read', 'profile', 'read', 'Permission to read profile', true, '2025-12-30 18:18:44.364+05:30', '2025-12-30 18:18:44.364+05:30');
INSERT INTO public.permissions VALUES (16, 'member.delete', 'member', 'delete', 'Permission to delete member', true, '2025-12-30 17:47:56.792+05:30', '2025-12-30 17:47:56.792+05:30');
INSERT INTO public.permissions VALUES (58, 'profile.update', 'profile', 'update', 'Permission to update profile', true, '2025-12-30 18:18:44.367+05:30', '2025-12-30 18:18:44.367+05:30');
INSERT INTO public.permissions VALUES (20, 'package.delete', 'package', 'delete', 'Permission to delete package', true, '2025-12-30 17:47:56.795+05:30', '2025-12-30 17:47:56.795+05:30');
INSERT INTO public.permissions VALUES (22, 'subscription.read', 'subscription', 'read', 'Permission to read subscription', true, '2025-12-30 17:47:56.796+05:30', '2025-12-30 17:47:56.796+05:30');
INSERT INTO public.permissions VALUES (115, 'invoice.read', 'invoice', 'read', 'Permission to read invoice', true, '2025-12-30 18:21:44.454+05:30', '2025-12-30 18:21:44.454+05:30');
INSERT INTO public.permissions VALUES (10, 'branch.read', 'branch', 'read', 'Permission to read branch', true, '2025-12-30 17:47:56.787+05:30', '2025-12-30 17:47:56.787+05:30');
INSERT INTO public.permissions VALUES (13, 'member.create', 'member', 'create', 'Permission to create member', true, '2025-12-30 17:47:56.791+05:30', '2025-12-30 17:47:56.791+05:30');
INSERT INTO public.permissions VALUES (25, 'diet.read', 'diet', 'read', 'Permission to read diet', true, '2025-12-30 17:47:56.798+05:30', '2025-12-30 17:47:56.798+05:30');
INSERT INTO public.permissions VALUES (28, 'workout.read', 'workout', 'read', 'Permission to read workout', true, '2025-12-30 17:47:56.8+05:30', '2025-12-30 17:47:56.8+05:30');
INSERT INTO public.permissions VALUES (353, 'employee.create', 'employee', 'create', 'Permission to create employee', true, '2026-01-03 13:05:39.637+05:30', '2026-01-03 13:05:39.637+05:30');
INSERT INTO public.permissions VALUES (354, 'employee.read', 'employee', 'read', 'Permission to read employee', true, '2026-01-03 13:05:39.637+05:30', '2026-01-03 13:05:39.637+05:30');
INSERT INTO public.permissions VALUES (355, 'employee.update', 'employee', 'update', 'Permission to update employee', true, '2026-01-03 13:05:39.638+05:30', '2026-01-03 13:05:39.638+05:30');
INSERT INTO public.permissions VALUES (356, 'employee.delete', 'employee', 'delete', 'Permission to delete employee', true, '2026-01-03 13:05:39.639+05:30', '2026-01-03 13:05:39.639+05:30');
INSERT INTO public.permissions VALUES (31, 'attendance.read', 'attendance', 'read', 'Permission to read attendance', true, '2025-12-30 17:47:56.802+05:30', '2026-01-01 16:15:34.919+05:30');
INSERT INTO public.permissions VALUES (1, 'data.access_all', 'data', 'bypass_ownership', 'Access data across all branches', true, '2025-12-30 17:39:32.669+05:30', '2025-12-30 17:39:32.669+05:30');
INSERT INTO public.permissions VALUES (358, 'shift.manage', 'shift', 'manage', 'Permission to manage shift', true, '2026-01-03 13:05:39.64+05:30', '2026-01-03 13:05:39.64+05:30');
INSERT INTO public.permissions VALUES (2, 'biometric.sync', 'biometric', 'sync', 'Sync biometric devices', true, '2025-12-30 17:39:32.669+05:30', '2025-12-30 17:39:32.669+05:30');
INSERT INTO public.permissions VALUES (15, 'member.update', 'member', 'update', 'Permission to update member', true, '2025-12-30 17:47:56.792+05:30', '2025-12-30 17:47:56.792+05:30');
INSERT INTO public.permissions VALUES (359, 'test-2', 'test-2', 'test-2', '', true, '2026-01-21 15:34:34.762+05:30', '2026-01-21 15:34:34.762+05:30');


--
-- Data for Name: role_permissions; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.role_permissions VALUES (2, 15, '2025-12-30 18:41:18.719+05:30');
INSERT INTO public.role_permissions VALUES (2, 17, '2025-12-30 18:41:18.719+05:30');
INSERT INTO public.role_permissions VALUES (2, 18, '2025-12-30 18:41:18.719+05:30');
INSERT INTO public.role_permissions VALUES (2, 19, '2025-12-30 18:41:18.719+05:30');
INSERT INTO public.role_permissions VALUES (2, 21, '2025-12-30 18:41:18.719+05:30');
INSERT INTO public.role_permissions VALUES (2, 23, '2025-12-30 18:41:18.719+05:30');
INSERT INTO public.role_permissions VALUES (2, 30, '2025-12-30 18:41:18.719+05:30');
INSERT INTO public.role_permissions VALUES (2, 14, '2025-12-30 18:41:18.719+05:30');
INSERT INTO public.role_permissions VALUES (2, 57, '2025-12-30 18:41:18.719+05:30');
INSERT INTO public.role_permissions VALUES (2, 58, '2025-12-30 18:41:18.719+05:30');
INSERT INTO public.role_permissions VALUES (2, 22, '2025-12-30 18:41:18.719+05:30');
INSERT INTO public.role_permissions VALUES (2, 31, '2025-12-30 18:41:18.719+05:30');
INSERT INTO public.role_permissions VALUES (2, 13, '2025-12-30 18:41:18.719+05:30');
INSERT INTO public.role_permissions VALUES (2, 10, '2026-01-03 13:05:39.619+05:30');
INSERT INTO public.role_permissions VALUES (2, 115, '2026-01-03 13:05:39.623+05:30');
INSERT INTO public.role_permissions VALUES (1, 353, '2026-01-03 13:05:39.637+05:30');
INSERT INTO public.role_permissions VALUES (1, 354, '2026-01-03 13:05:39.638+05:30');
INSERT INTO public.role_permissions VALUES (1, 355, '2026-01-03 13:05:39.638+05:30');
INSERT INTO public.role_permissions VALUES (1, 356, '2026-01-03 13:05:39.639+05:30');
INSERT INTO public.role_permissions VALUES (1, 358, '2026-01-03 13:05:39.64+05:30');
INSERT INTO public.role_permissions VALUES (3, 14, '2025-12-30 17:47:56.809+05:30');
INSERT INTO public.role_permissions VALUES (3, 24, '2025-12-30 17:47:56.81+05:30');
INSERT INTO public.role_permissions VALUES (3, 25, '2025-12-30 17:47:56.81+05:30');
INSERT INTO public.role_permissions VALUES (3, 26, '2025-12-30 17:47:56.811+05:30');
INSERT INTO public.role_permissions VALUES (3, 27, '2025-12-30 17:47:56.811+05:30');
INSERT INTO public.role_permissions VALUES (3, 28, '2025-12-30 17:47:56.812+05:30');
INSERT INTO public.role_permissions VALUES (3, 29, '2025-12-30 17:47:56.813+05:30');
INSERT INTO public.role_permissions VALUES (3, 31, '2025-12-30 17:47:56.813+05:30');
INSERT INTO public.role_permissions VALUES (3, 57, '2025-12-30 18:18:44.401+05:30');
INSERT INTO public.role_permissions VALUES (3, 58, '2025-12-30 18:18:44.403+05:30');
INSERT INTO public.role_permissions VALUES (1, 2, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 3, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 4, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 5, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 6, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 7, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 8, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 1, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 116, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 9, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 15, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 10, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 11, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 17, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 18, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 19, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 21, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 12, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 23, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 30, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 16, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 24, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 20, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 26, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 27, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 29, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 14, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 57, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 58, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 22, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 25, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 28, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 31, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 13, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (1, 115, '2025-12-30 18:26:14.254+05:30');
INSERT INTO public.role_permissions VALUES (4, 57, '2026-01-09 14:32:06.866+05:30');
INSERT INTO public.role_permissions VALUES (4, 58, '2026-01-09 14:32:06.866+05:30');
INSERT INTO public.role_permissions VALUES (4, 22, '2026-01-09 14:32:06.866+05:30');
INSERT INTO public.role_permissions VALUES (4, 115, '2026-01-09 14:32:06.866+05:30');
INSERT INTO public.role_permissions VALUES (4, 25, '2026-01-09 14:32:06.866+05:30');
INSERT INTO public.role_permissions VALUES (4, 28, '2026-01-09 14:32:06.866+05:30');
INSERT INTO public.role_permissions VALUES (4, 31, '2026-01-09 14:32:06.866+05:30');


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.roles VALUES (1, 'super_admin', 'Super Administrator', 'Full access to all system features', true, '2025-12-30 17:32:50.443+05:30', '2025-12-30 17:32:50.443+05:30');
INSERT INTO public.roles VALUES (2, 'branch_manager', 'Branch Manager', 'Manages specific branch operations', true, '2025-12-30 17:32:50.443+05:30', '2025-12-30 17:32:50.443+05:30');
INSERT INTO public.roles VALUES (3, 'trainer', 'Trainer', 'Gym trainer with access to assigned members and workouts', true, '2025-12-30 17:32:50.443+05:30', '2025-12-30 17:32:50.443+05:30');
INSERT INTO public.roles VALUES (4, 'member', 'Member', 'Standard gym member', true, '2025-12-30 17:32:50.443+05:30', '2025-12-30 17:32:50.443+05:30');


--
-- Data for Name: shifts; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.shifts VALUES (1, 1, 'M1', '05:00:00', '06:30:00', 'Morning Male Shift', true, '2026-01-21 16:17:53.183+05:30', '2026-01-21 16:17:53.183+05:30');


--
-- Data for Name: subscription_freezes; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: subscriptions; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.subscriptions VALUES (9, 17, 1, '2026-01-21', '2026-02-20', 'active', NULL, NULL, NULL, '2026-01-21 16:18:18.205+05:30', '2026-01-21 16:18:18.205+05:30');


--
-- Data for Name: user_branch_access; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.user_branch_access VALUES (1, 1, '2026-01-01 12:52:37.367+05:30');
INSERT INTO public.user_branch_access VALUES (17, 1, '2026-01-21 16:16:32.628+05:30');
INSERT INTO public.user_branch_access VALUES (17, 2, '2026-01-21 16:16:32.628+05:30');
INSERT INTO public.user_branch_access VALUES (17, 3, '2026-01-21 16:16:32.628+05:30');


--
-- Data for Name: user_branches; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.user_branches VALUES (1, 1, '2026-01-03 13:13:59.032+05:30', NULL);
INSERT INTO public.user_branches VALUES (17, 1, '2026-01-21 16:16:32.63+05:30', NULL);


--
-- Data for Name: user_roles; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.user_roles VALUES (1, 1, '2026-01-21 11:34:51.744115+05:30');
INSERT INTO public.user_roles VALUES (17, 4, '2026-01-21 16:16:32.626+05:30');


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.users VALUES (1, '5d65a8fd-7fd3-49b7-9394-628e0cedd084', 'akashgirotra1992@gmail.com', '$2b$10$kApGdJq8JoCTgwJ3qB06.e/3hxf2t3o4MuCntrCb6JJ/sXYgq8Zxa', 'Akash', 'Girotra', '918218658334', NULL, NULL, NULL, NULL, '1990-05-12', 'Male', 'University Administration Block, Main Campus', 'Admin Emergency', '+91-9999999999', 175.00, 75.00, 'O+', NULL, '/api/uploads/profile-pictures/user-1-1767178550588.png', true, '2025-12-27 13:26:10.288+05:30', '2026-01-01 10:41:02.084+05:30', NULL, NULL, NULL, 'Digital Marketing', 'Senior Developer', 'EMP001', NULL, NULL);
INSERT INTO public.users VALUES (17, '20d8f1d4-509b-4d93-b021-2d3f63b4ef4c', 'samkit.webdev@tmu.ac.in', '$2b$10$ZhS6dSRWeO7M.XXA5S8/D.F8X8O9MCkvX4uPsSucykEYkPm0S4Npm', 'Samkit', 'Modi', '8889995219', 'Student', 'TMU08568', NULL, NULL, '2000-10-28', 'Male', 'TMU', 'Samkit Modi', '7999827452', 169.99, 80.00, 'O-', NULL, NULL, true, '2026-01-21 16:16:32.616+05:30', '2026-01-21 16:16:32.616+05:30', 1, NULL, '2', NULL, NULL, NULL, 'Sudesh Modi', 'Digital Marketing');


--
-- Data for Name: workout_plan_details; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: workout_plans; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Name: attendance_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.attendance_logs_id_seq', 1, false);


--
-- Name: biometric_devices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.biometric_devices_id_seq', 1, false);


--
-- Name: cancellation_requests_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cancellation_requests_id_seq', 1, false);


--
-- Name: device_membership_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.device_membership_id_seq', 1, false);


--
-- Name: device_shift_groups_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.device_shift_groups_id_seq', 1, false);


--
-- Name: device_sync_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.device_sync_logs_id_seq', 400, false);


--
-- Name: diet_plan_details_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.diet_plan_details_id_seq', 1, false);


--
-- Name: diet_plans_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.diet_plans_id_seq', 1, false);


--
-- Name: exercise_library_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.exercise_library_id_seq', 9, false);


--
-- Name: food_library_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.food_library_id_seq', 9, false);


--
-- Name: gym_branches_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.gym_branches_id_seq', 4, false);


--
-- Name: invoices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.invoices_id_seq', 6, true);


--
-- Name: member_diet_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.member_diet_assignments_id_seq', 1, false);


--
-- Name: member_workout_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.member_workout_assignments_id_seq', 1, false);


--
-- Name: packages_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.packages_id_seq', 7, false);


--
-- Name: payments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.payments_id_seq', 6, true);


--
-- Name: permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.permissions_id_seq', 359, true);


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.roles_id_seq', 5, false);


--
-- Name: shifts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.shifts_id_seq', 1, true);


--
-- Name: subscription_freezes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.subscription_freezes_id_seq', 25, false);


--
-- Name: subscriptions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.subscriptions_id_seq', 9, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 17, true);


--
-- Name: workout_plan_details_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.workout_plan_details_id_seq', 1, false);


--
-- Name: workout_plans_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.workout_plans_id_seq', 1, false);


--
-- Name: _prisma_migrations _prisma_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public._prisma_migrations
    ADD CONSTRAINT _prisma_migrations_pkey PRIMARY KEY (id);


--
-- Name: attendance_logs attendance_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT attendance_logs_pkey PRIMARY KEY (id);


--
-- Name: biometric_devices biometric_devices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.biometric_devices
    ADD CONSTRAINT biometric_devices_pkey PRIMARY KEY (id);


--
-- Name: branch_devices branch_devices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch_devices
    ADD CONSTRAINT branch_devices_pkey PRIMARY KEY (branch_id, device_id);


--
-- Name: cancellation_requests cancellation_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cancellation_requests
    ADD CONSTRAINT cancellation_requests_pkey PRIMARY KEY (id);


--
-- Name: device_membership device_membership_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_membership
    ADD CONSTRAINT device_membership_pkey PRIMARY KEY (id);


--
-- Name: device_shift_groups device_shift_groups_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_shift_groups
    ADD CONSTRAINT device_shift_groups_pkey PRIMARY KEY (id);


--
-- Name: device_sync_logs device_sync_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_sync_logs
    ADD CONSTRAINT device_sync_logs_pkey PRIMARY KEY (id);


--
-- Name: diet_plan_details diet_plan_details_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plan_details
    ADD CONSTRAINT diet_plan_details_pkey PRIMARY KEY (id);


--
-- Name: diet_plans diet_plans_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plans
    ADD CONSTRAINT diet_plans_pkey PRIMARY KEY (id);


--
-- Name: exercise_library exercise_library_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exercise_library
    ADD CONSTRAINT exercise_library_pkey PRIMARY KEY (id);


--
-- Name: food_library food_library_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.food_library
    ADD CONSTRAINT food_library_pkey PRIMARY KEY (id);


--
-- Name: gym_branches gym_branches_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gym_branches
    ADD CONSTRAINT gym_branches_pkey PRIMARY KEY (id);


--
-- Name: invoices invoices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_pkey PRIMARY KEY (id);


--
-- Name: member_diet_assignments member_diet_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_diet_assignments
    ADD CONSTRAINT member_diet_assignments_pkey PRIMARY KEY (id);


--
-- Name: member_workout_assignments member_workout_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_workout_assignments
    ADD CONSTRAINT member_workout_assignments_pkey PRIMARY KEY (id);


--
-- Name: packages packages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages
    ADD CONSTRAINT packages_pkey PRIMARY KEY (id);


--
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (id);


--
-- Name: permissions permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_pkey PRIMARY KEY (id);


--
-- Name: role_permissions role_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_pkey PRIMARY KEY (role_id, permission_id);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: shifts shifts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shifts
    ADD CONSTRAINT shifts_pkey PRIMARY KEY (id);


--
-- Name: subscription_freezes subscription_freezes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_freezes
    ADD CONSTRAINT subscription_freezes_pkey PRIMARY KEY (id);


--
-- Name: subscriptions subscriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscriptions
    ADD CONSTRAINT subscriptions_pkey PRIMARY KEY (id);


--
-- Name: user_branch_access user_branch_access_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branch_access
    ADD CONSTRAINT user_branch_access_pkey PRIMARY KEY (user_id, branch_id);


--
-- Name: user_branches user_branches_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branches
    ADD CONSTRAINT user_branches_pkey PRIMARY KEY (user_id, branch_id);


--
-- Name: user_roles user_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_pkey PRIMARY KEY (user_id, role_id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: workout_plan_details workout_plan_details_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plan_details
    ADD CONSTRAINT workout_plan_details_pkey PRIMARY KEY (id);


--
-- Name: workout_plans workout_plans_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plans
    ADD CONSTRAINT workout_plans_pkey PRIMARY KEY (id);


--
-- Name: attendance_logs_user_id_punch_time_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX attendance_logs_user_id_punch_time_key ON public.attendance_logs USING btree (user_id, punch_time);


--
-- Name: device_membership_user_id_device_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX device_membership_user_id_device_id_key ON public.device_membership USING btree (user_id, device_id);


--
-- Name: device_shift_groups_device_id_group_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX device_shift_groups_device_id_group_id_key ON public.device_shift_groups USING btree (device_id, group_id);


--
-- Name: device_shift_groups_device_id_shift_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX device_shift_groups_device_id_shift_id_key ON public.device_shift_groups USING btree (device_id, shift_id);


--
-- Name: gym_branches_code_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX gym_branches_code_key ON public.gym_branches USING btree (code);


--
-- Name: idx_cancellation_requests_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_cancellation_requests_status ON public.cancellation_requests USING btree (status);


--
-- Name: idx_cancellation_requests_subscription_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_cancellation_requests_subscription_id ON public.cancellation_requests USING btree (subscription_id);


--
-- Name: idx_invoices_invoice_number; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_invoices_invoice_number ON public.invoices USING btree (invoice_number);


--
-- Name: idx_invoices_subscription_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_invoices_subscription_id ON public.invoices USING btree (subscription_id);


--
-- Name: idx_invoices_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_invoices_user_id ON public.invoices USING btree (user_id);


--
-- Name: idx_payments_invoice_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payments_invoice_id ON public.payments USING btree (invoice_id);


--
-- Name: idx_subscription_freezes_subscription_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_subscription_freezes_subscription_id ON public.subscription_freezes USING btree (subscription_id);


--
-- Name: idx_subscriptions_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_subscriptions_status ON public.subscriptions USING btree (status);


--
-- Name: idx_subscriptions_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_subscriptions_user ON public.subscriptions USING btree (user_id);


--
-- Name: idx_users_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_email ON public.users USING btree (email);


--
-- Name: idx_users_member_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_member_type ON public.users USING btree (member_type);


--
-- Name: invoices_invoice_number_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX invoices_invoice_number_key ON public.invoices USING btree (invoice_number);


--
-- Name: permissions_slug_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX permissions_slug_key ON public.permissions USING btree (slug);


--
-- Name: roles_name_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX roles_name_key ON public.roles USING btree (name);


--
-- Name: users_auth_user_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_auth_user_id_key ON public.users USING btree (auth_user_id);


--
-- Name: users_biometric_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_biometric_id_key ON public.users USING btree (biometric_id);


--
-- Name: users_email_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_email_key ON public.users USING btree (email);


--
-- Name: attendance_logs attendance_logs_device_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT attendance_logs_device_id_fkey FOREIGN KEY (device_id) REFERENCES public.biometric_devices(id);


--
-- Name: attendance_logs attendance_logs_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT attendance_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: branch_devices branch_devices_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch_devices
    ADD CONSTRAINT branch_devices_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id) ON DELETE CASCADE;


--
-- Name: branch_devices branch_devices_device_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch_devices
    ADD CONSTRAINT branch_devices_device_id_fkey FOREIGN KEY (device_id) REFERENCES public.biometric_devices(id) ON DELETE CASCADE;


--
-- Name: cancellation_requests cancellation_requests_approved_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cancellation_requests
    ADD CONSTRAINT cancellation_requests_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES public.users(id);


--
-- Name: cancellation_requests cancellation_requests_requested_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cancellation_requests
    ADD CONSTRAINT cancellation_requests_requested_by_fkey FOREIGN KEY (requested_by) REFERENCES public.users(id);


--
-- Name: cancellation_requests cancellation_requests_subscription_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cancellation_requests
    ADD CONSTRAINT cancellation_requests_subscription_id_fkey FOREIGN KEY (subscription_id) REFERENCES public.subscriptions(id);


--
-- Name: device_membership device_membership_device_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_membership
    ADD CONSTRAINT device_membership_device_id_fkey FOREIGN KEY (device_id) REFERENCES public.biometric_devices(id);


--
-- Name: device_membership device_membership_shift_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_membership
    ADD CONSTRAINT device_membership_shift_id_fkey FOREIGN KEY (shift_id) REFERENCES public.shifts(id);


--
-- Name: device_membership device_membership_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_membership
    ADD CONSTRAINT device_membership_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: device_shift_groups device_shift_groups_device_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_shift_groups
    ADD CONSTRAINT device_shift_groups_device_id_fkey FOREIGN KEY (device_id) REFERENCES public.biometric_devices(id) ON DELETE CASCADE;


--
-- Name: device_shift_groups device_shift_groups_shift_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_shift_groups
    ADD CONSTRAINT device_shift_groups_shift_id_fkey FOREIGN KEY (shift_id) REFERENCES public.shifts(id) ON DELETE CASCADE;


--
-- Name: diet_plan_details diet_plan_details_diet_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plan_details
    ADD CONSTRAINT diet_plan_details_diet_plan_id_fkey FOREIGN KEY (diet_plan_id) REFERENCES public.diet_plans(id) ON DELETE CASCADE;


--
-- Name: diet_plan_details diet_plan_details_food_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plan_details
    ADD CONSTRAINT diet_plan_details_food_id_fkey FOREIGN KEY (food_id) REFERENCES public.food_library(id);


--
-- Name: diet_plans diet_plans_creator_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plans
    ADD CONSTRAINT diet_plans_creator_id_fkey FOREIGN KEY (creator_id) REFERENCES public.users(id);


--
-- Name: invoices invoices_subscription_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_subscription_id_fkey FOREIGN KEY (subscription_id) REFERENCES public.subscriptions(id);


--
-- Name: invoices invoices_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: member_diet_assignments member_diet_assignments_assigned_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_diet_assignments
    ADD CONSTRAINT member_diet_assignments_assigned_by_fkey FOREIGN KEY (assigned_by) REFERENCES public.users(id);


--
-- Name: member_diet_assignments member_diet_assignments_diet_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_diet_assignments
    ADD CONSTRAINT member_diet_assignments_diet_plan_id_fkey FOREIGN KEY (diet_plan_id) REFERENCES public.diet_plans(id);


--
-- Name: member_diet_assignments member_diet_assignments_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_diet_assignments
    ADD CONSTRAINT member_diet_assignments_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: member_workout_assignments member_workout_assignments_assigned_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_workout_assignments
    ADD CONSTRAINT member_workout_assignments_assigned_by_fkey FOREIGN KEY (assigned_by) REFERENCES public.users(id);


--
-- Name: member_workout_assignments member_workout_assignments_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_workout_assignments
    ADD CONSTRAINT member_workout_assignments_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: member_workout_assignments member_workout_assignments_workout_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_workout_assignments
    ADD CONSTRAINT member_workout_assignments_workout_plan_id_fkey FOREIGN KEY (workout_plan_id) REFERENCES public.workout_plans(id);


--
-- Name: packages packages_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages
    ADD CONSTRAINT packages_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id);


--
-- Name: payments payments_invoice_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_invoice_id_fkey FOREIGN KEY (invoice_id) REFERENCES public.invoices(id);


--
-- Name: role_permissions role_permissions_permission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_permission_id_fkey FOREIGN KEY (permission_id) REFERENCES public.permissions(id) ON DELETE CASCADE;


--
-- Name: role_permissions role_permissions_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- Name: shifts shifts_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shifts
    ADD CONSTRAINT shifts_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id);


--
-- Name: subscription_freezes subscription_freezes_subscription_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_freezes
    ADD CONSTRAINT subscription_freezes_subscription_id_fkey FOREIGN KEY (subscription_id) REFERENCES public.subscriptions(id);


--
-- Name: subscriptions subscriptions_package_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscriptions
    ADD CONSTRAINT subscriptions_package_id_fkey FOREIGN KEY (package_id) REFERENCES public.packages(id);


--
-- Name: subscriptions subscriptions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscriptions
    ADD CONSTRAINT subscriptions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: user_branch_access user_branch_access_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branch_access
    ADD CONSTRAINT user_branch_access_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id) ON DELETE CASCADE;


--
-- Name: user_branch_access user_branch_access_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branch_access
    ADD CONSTRAINT user_branch_access_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_branches user_branches_assigned_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branches
    ADD CONSTRAINT user_branches_assigned_by_fkey FOREIGN KEY (assigned_by) REFERENCES public.users(id);


--
-- Name: user_branches user_branches_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branches
    ADD CONSTRAINT user_branches_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id) ON DELETE CASCADE;


--
-- Name: user_branches user_branches_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branches
    ADD CONSTRAINT user_branches_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_roles user_roles_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- Name: user_roles user_roles_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: users users_shift_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_shift_id_fkey FOREIGN KEY (shift_id) REFERENCES public.shifts(id);


--
-- Name: workout_plan_details workout_plan_details_exercise_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plan_details
    ADD CONSTRAINT workout_plan_details_exercise_id_fkey FOREIGN KEY (exercise_id) REFERENCES public.exercise_library(id);


--
-- Name: workout_plan_details workout_plan_details_workout_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plan_details
    ADD CONSTRAINT workout_plan_details_workout_plan_id_fkey FOREIGN KEY (workout_plan_id) REFERENCES public.workout_plans(id) ON DELETE CASCADE;


--
-- Name: workout_plans workout_plans_creator_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plans
    ADD CONSTRAINT workout_plans_creator_id_fkey FOREIGN KEY (creator_id) REFERENCES public.users(id);


--
-- PostgreSQL database dump complete
--

\unrestrict cJpGihkXea2NiCPOBFvPVBWhbKx6Eqg0HfzKy2jegmE5leqzScFUiGTpAJNVkEG

