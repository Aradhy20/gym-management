--
-- PostgreSQL database dump
--

\restrict OeBzPvMn01f9nH5UQA28j9BBQ6ZoPkC74aXvCxUyTDtGfIyqaEJl9veh0e6aZSY

-- Dumped from database version 18.1
-- Dumped by pg_dump version 18.0

-- Started on 2026-01-08 13:51:43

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

--
-- TOC entry 920 (class 1247 OID 22044)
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
-- TOC entry 908 (class 1247 OID 22006)
-- Name: gender_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.gender_type AS ENUM (
    'Male',
    'Female',
    'Other'
);


--
-- TOC entry 905 (class 1247 OID 21998)
-- Name: member_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.member_type AS ENUM (
    'Student',
    'Employee',
    'Relative'
);


--
-- TOC entry 914 (class 1247 OID 22024)
-- Name: payment_method; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.payment_method AS ENUM (
    'cash',
    'card',
    'upi',
    'bank_transfer'
);


--
-- TOC entry 911 (class 1247 OID 22014)
-- Name: sub_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.sub_status AS ENUM (
    'active',
    'frozen',
    'expired',
    'cancelled'
);


--
-- TOC entry 917 (class 1247 OID 22034)
-- Name: unit_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.unit_type AS ENUM (
    'g',
    'ml',
    'piece',
    'cup'
);


--
-- TOC entry 902 (class 1247 OID 21989)
-- Name: user_role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.user_role AS ENUM (
    'super_admin',
    'branch_manager',
    'trainer',
    'member'
);


--
-- TOC entry 269 (class 1255 OID 22059)
-- Name: update_updated_at_column(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_updated_at_column() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  NEW.updated_at = CURRENT_TIMESTAMP;
  RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 268 (class 1259 OID 22745)
-- Name: attendance_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.attendance_logs (
    id integer NOT NULL,
    user_id integer,
    device_id integer,
    punch_time timestamp with time zone NOT NULL,
    punch_type character varying(50) DEFAULT 'General'::character varying,
    raw_data text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 267 (class 1259 OID 22744)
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
-- TOC entry 5433 (class 0 OID 0)
-- Dependencies: 267
-- Name: attendance_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.attendance_logs_id_seq OWNED BY public.attendance_logs.id;


--
-- TOC entry 260 (class 1259 OID 22617)
-- Name: biometric_devices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.biometric_devices (
    id integer NOT NULL,
    branch_id integer,
    device_name character varying(100) NOT NULL,
    device_type character varying(50),
    location character varying(100),
    ip_address character varying(50),
    port integer DEFAULT 4370,
    username character varying(100),
    password character varying(100),
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    serial_number character varying(100),
    last_sync_time timestamp with time zone
);


--
-- TOC entry 259 (class 1259 OID 22616)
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
-- TOC entry 5434 (class 0 OID 0)
-- Dependencies: 259
-- Name: biometric_devices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.biometric_devices_id_seq OWNED BY public.biometric_devices.id;


--
-- TOC entry 264 (class 1259 OID 22693)
-- Name: branch_devices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.branch_devices (
    branch_id integer NOT NULL,
    device_id integer NOT NULL,
    is_primary boolean DEFAULT false,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 262 (class 1259 OID 22637)
-- Name: device_membership; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.device_membership (
    id integer NOT NULL,
    user_id integer NOT NULL,
    device_id integer NOT NULL,
    group_id integer DEFAULT 1,
    is_blocked boolean DEFAULT false,
    last_synced_at timestamp with time zone,
    last_push_result text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    shift_id integer
);


--
-- TOC entry 261 (class 1259 OID 22636)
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
-- TOC entry 5435 (class 0 OID 0)
-- Dependencies: 261
-- Name: device_membership_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.device_membership_id_seq OWNED BY public.device_membership.id;


--
-- TOC entry 266 (class 1259 OID 22713)
-- Name: device_shift_groups; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.device_shift_groups (
    id integer NOT NULL,
    device_id integer NOT NULL,
    shift_id integer NOT NULL,
    group_id integer NOT NULL,
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 265 (class 1259 OID 22712)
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
-- TOC entry 5436 (class 0 OID 0)
-- Dependencies: 265
-- Name: device_shift_groups_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.device_shift_groups_id_seq OWNED BY public.device_shift_groups.id;


--
-- TOC entry 232 (class 1259 OID 22238)
-- Name: device_sync_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.device_sync_logs (
    id integer NOT NULL,
    biometric_id character varying(50),
    command_type character varying(50),
    status character varying(20),
    response_message text,
    synced_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    request_xml text,
    endpoint character varying(200)
);


--
-- TOC entry 231 (class 1259 OID 22237)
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
-- TOC entry 5437 (class 0 OID 0)
-- Dependencies: 231
-- Name: device_sync_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.device_sync_logs_id_seq OWNED BY public.device_sync_logs.id;


--
-- TOC entry 238 (class 1259 OID 22285)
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
-- TOC entry 237 (class 1259 OID 22284)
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
-- TOC entry 5438 (class 0 OID 0)
-- Dependencies: 237
-- Name: diet_plan_details_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.diet_plan_details_id_seq OWNED BY public.diet_plan_details.id;


--
-- TOC entry 236 (class 1259 OID 22264)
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
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 235 (class 1259 OID 22263)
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
-- TOC entry 5439 (class 0 OID 0)
-- Dependencies: 235
-- Name: diet_plans_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.diet_plans_id_seq OWNED BY public.diet_plans.id;


--
-- TOC entry 242 (class 1259 OID 22336)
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
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 241 (class 1259 OID 22335)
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
-- TOC entry 5440 (class 0 OID 0)
-- Dependencies: 241
-- Name: exercise_library_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.exercise_library_id_seq OWNED BY public.exercise_library.id;


--
-- TOC entry 234 (class 1259 OID 22249)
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
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 233 (class 1259 OID 22248)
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
-- TOC entry 5441 (class 0 OID 0)
-- Dependencies: 233
-- Name: food_library_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.food_library_id_seq OWNED BY public.food_library.id;


--
-- TOC entry 220 (class 1259 OID 22061)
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
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 219 (class 1259 OID 22060)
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
-- TOC entry 5442 (class 0 OID 0)
-- Dependencies: 219
-- Name: gym_branches_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.gym_branches_id_seq OWNED BY public.gym_branches.id;


--
-- TOC entry 228 (class 1259 OID 22167)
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
    due_amount numeric(10,2) GENERATED ALWAYS AS ((total_amount - paid_amount)) STORED,
    status character varying(20) DEFAULT 'Unpaid'::character varying,
    generated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    taxes jsonb DEFAULT '[]'::jsonb
);


--
-- TOC entry 227 (class 1259 OID 22166)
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
-- TOC entry 5443 (class 0 OID 0)
-- Dependencies: 227
-- Name: invoices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.invoices_id_seq OWNED BY public.invoices.id;


--
-- TOC entry 240 (class 1259 OID 22308)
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
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 239 (class 1259 OID 22307)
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
-- TOC entry 5444 (class 0 OID 0)
-- Dependencies: 239
-- Name: member_diet_assignments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.member_diet_assignments_id_seq OWNED BY public.member_diet_assignments.id;


--
-- TOC entry 248 (class 1259 OID 22395)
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
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 247 (class 1259 OID 22394)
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
-- TOC entry 5445 (class 0 OID 0)
-- Dependencies: 247
-- Name: member_workout_assignments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.member_workout_assignments_id_seq OWNED BY public.member_workout_assignments.id;


--
-- TOC entry 224 (class 1259 OID 22118)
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
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 223 (class 1259 OID 22117)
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
-- TOC entry 5446 (class 0 OID 0)
-- Dependencies: 223
-- Name: packages_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.packages_id_seq OWNED BY public.packages.id;


--
-- TOC entry 230 (class 1259 OID 22197)
-- Name: payments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payments (
    id integer NOT NULL,
    invoice_id integer NOT NULL,
    amount numeric(10,2) NOT NULL,
    method public.payment_method NOT NULL,
    transaction_ref character varying(100),
    paid_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 229 (class 1259 OID 22196)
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
-- TOC entry 5447 (class 0 OID 0)
-- Dependencies: 229
-- Name: payments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.payments_id_seq OWNED BY public.payments.id;


--
-- TOC entry 254 (class 1259 OID 22536)
-- Name: permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.permissions (
    id integer NOT NULL,
    slug character varying(100) NOT NULL,
    resource character varying(50) NOT NULL,
    action character varying(50) NOT NULL,
    description text,
    status boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 253 (class 1259 OID 22535)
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
-- TOC entry 5448 (class 0 OID 0)
-- Dependencies: 253
-- Name: permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.permissions_id_seq OWNED BY public.permissions.id;


--
-- TOC entry 255 (class 1259 OID 22553)
-- Name: role_permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.role_permissions (
    role_id integer NOT NULL,
    permission_id integer NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 252 (class 1259 OID 22497)
-- Name: roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roles (
    id integer NOT NULL,
    name character varying(50) NOT NULL,
    display_name character varying(100),
    description text,
    status boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 251 (class 1259 OID 22496)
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
-- TOC entry 5449 (class 0 OID 0)
-- Dependencies: 251
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- TOC entry 258 (class 1259 OID 22595)
-- Name: shifts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.shifts (
    id integer NOT NULL,
    branch_id integer,
    name character varying(100) NOT NULL,
    start_time time without time zone NOT NULL,
    end_time time without time zone NOT NULL,
    description text,
    status boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 257 (class 1259 OID 22594)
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
-- TOC entry 5450 (class 0 OID 0)
-- Dependencies: 257
-- Name: shifts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.shifts_id_seq OWNED BY public.shifts.id;


--
-- TOC entry 250 (class 1259 OID 22433)
-- Name: subscription_freezes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.subscription_freezes (
    id integer NOT NULL,
    subscription_id integer NOT NULL,
    freeze_date timestamp with time zone NOT NULL,
    unfreeze_date timestamp with time zone,
    days_frozen integer,
    reason text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 249 (class 1259 OID 22432)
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
-- TOC entry 5451 (class 0 OID 0)
-- Dependencies: 249
-- Name: subscription_freezes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.subscription_freezes_id_seq OWNED BY public.subscription_freezes.id;


--
-- TOC entry 226 (class 1259 OID 22139)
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
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 225 (class 1259 OID 22138)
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
-- TOC entry 5452 (class 0 OID 0)
-- Dependencies: 225
-- Name: subscriptions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.subscriptions_id_seq OWNED BY public.subscriptions.id;


--
-- TOC entry 256 (class 1259 OID 22576)
-- Name: user_branch_access; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_branch_access (
    user_id integer NOT NULL,
    branch_id integer NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 263 (class 1259 OID 22670)
-- Name: user_branches; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_branches (
    user_id integer NOT NULL,
    branch_id integer NOT NULL,
    assigned_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    assigned_by integer
);


--
-- TOC entry 222 (class 1259 OID 22080)
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id integer NOT NULL,
    email character varying(150) NOT NULL,
    password_hash character varying(255),
    first_name character varying(50) NOT NULL,
    last_name character varying(50),
    phone character varying(20),
    role public.user_role DEFAULT 'member'::public.user_role,
    home_branch_id integer,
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
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    role_id integer,
    shift_id integer
);


--
-- TOC entry 221 (class 1259 OID 22079)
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
-- TOC entry 5453 (class 0 OID 0)
-- Dependencies: 221
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- TOC entry 246 (class 1259 OID 22369)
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
-- TOC entry 245 (class 1259 OID 22368)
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
-- TOC entry 5454 (class 0 OID 0)
-- Dependencies: 245
-- Name: workout_plan_details_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.workout_plan_details_id_seq OWNED BY public.workout_plan_details.id;


--
-- TOC entry 244 (class 1259 OID 22350)
-- Name: workout_plans; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.workout_plans (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    creator_id integer,
    difficulty_level character varying(20),
    status boolean DEFAULT true,
    priority integer DEFAULT 0,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 243 (class 1259 OID 22349)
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
-- TOC entry 5455 (class 0 OID 0)
-- Dependencies: 243
-- Name: workout_plans_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.workout_plans_id_seq OWNED BY public.workout_plans.id;


--
-- TOC entry 5098 (class 2604 OID 22748)
-- Name: attendance_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs ALTER COLUMN id SET DEFAULT nextval('public.attendance_logs_id_seq'::regclass);


--
-- TOC entry 5082 (class 2604 OID 22620)
-- Name: biometric_devices id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.biometric_devices ALTER COLUMN id SET DEFAULT nextval('public.biometric_devices_id_seq'::regclass);


--
-- TOC entry 5087 (class 2604 OID 22640)
-- Name: device_membership id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_membership ALTER COLUMN id SET DEFAULT nextval('public.device_membership_id_seq'::regclass);


--
-- TOC entry 5095 (class 2604 OID 22716)
-- Name: device_shift_groups id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_shift_groups ALTER COLUMN id SET DEFAULT nextval('public.device_shift_groups_id_seq'::regclass);


--
-- TOC entry 5032 (class 2604 OID 22241)
-- Name: device_sync_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_sync_logs ALTER COLUMN id SET DEFAULT nextval('public.device_sync_logs_id_seq'::regclass);


--
-- TOC entry 5046 (class 2604 OID 22288)
-- Name: diet_plan_details id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plan_details ALTER COLUMN id SET DEFAULT nextval('public.diet_plan_details_id_seq'::regclass);


--
-- TOC entry 5041 (class 2604 OID 22267)
-- Name: diet_plans id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plans ALTER COLUMN id SET DEFAULT nextval('public.diet_plans_id_seq'::regclass);


--
-- TOC entry 5050 (class 2604 OID 22339)
-- Name: exercise_library id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exercise_library ALTER COLUMN id SET DEFAULT nextval('public.exercise_library_id_seq'::regclass);


--
-- TOC entry 5034 (class 2604 OID 22252)
-- Name: food_library id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.food_library ALTER COLUMN id SET DEFAULT nextval('public.food_library_id_seq'::regclass);


--
-- TOC entry 5004 (class 2604 OID 22064)
-- Name: gym_branches id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gym_branches ALTER COLUMN id SET DEFAULT nextval('public.gym_branches_id_seq'::regclass);


--
-- TOC entry 5022 (class 2604 OID 22170)
-- Name: invoices id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices ALTER COLUMN id SET DEFAULT nextval('public.invoices_id_seq'::regclass);


--
-- TOC entry 5047 (class 2604 OID 22311)
-- Name: member_diet_assignments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_diet_assignments ALTER COLUMN id SET DEFAULT nextval('public.member_diet_assignments_id_seq'::regclass);


--
-- TOC entry 5063 (class 2604 OID 22398)
-- Name: member_workout_assignments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_workout_assignments ALTER COLUMN id SET DEFAULT nextval('public.member_workout_assignments_id_seq'::regclass);


--
-- TOC entry 5014 (class 2604 OID 22121)
-- Name: packages id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages ALTER COLUMN id SET DEFAULT nextval('public.packages_id_seq'::regclass);


--
-- TOC entry 5030 (class 2604 OID 22200)
-- Name: payments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments ALTER COLUMN id SET DEFAULT nextval('public.payments_id_seq'::regclass);


--
-- TOC entry 5072 (class 2604 OID 22539)
-- Name: permissions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permissions ALTER COLUMN id SET DEFAULT nextval('public.permissions_id_seq'::regclass);


--
-- TOC entry 5068 (class 2604 OID 22500)
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- TOC entry 5078 (class 2604 OID 22598)
-- Name: shifts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shifts ALTER COLUMN id SET DEFAULT nextval('public.shifts_id_seq'::regclass);


--
-- TOC entry 5066 (class 2604 OID 22436)
-- Name: subscription_freezes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_freezes ALTER COLUMN id SET DEFAULT nextval('public.subscription_freezes_id_seq'::regclass);


--
-- TOC entry 5018 (class 2604 OID 22142)
-- Name: subscriptions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscriptions ALTER COLUMN id SET DEFAULT nextval('public.subscriptions_id_seq'::regclass);


--
-- TOC entry 5009 (class 2604 OID 22083)
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- TOC entry 5059 (class 2604 OID 22372)
-- Name: workout_plan_details id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plan_details ALTER COLUMN id SET DEFAULT nextval('public.workout_plan_details_id_seq'::regclass);


--
-- TOC entry 5054 (class 2604 OID 22353)
-- Name: workout_plans id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plans ALTER COLUMN id SET DEFAULT nextval('public.workout_plans_id_seq'::regclass);


--
-- TOC entry 5427 (class 0 OID 22745)
-- Dependencies: 268
-- Data for Name: attendance_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.attendance_logs (id, user_id, device_id, punch_time, punch_type, raw_data, created_at) FROM stdin;
38	12	1	2025-12-30 09:59:12+05:30	0	{"PIN":"44824","Time":"2025-12-30 09:59:12","Status":"0","Verify":"1"}	2026-01-06 14:07:30.88+05:30
39	12	1	2025-12-30 18:43:48+05:30	0	{"PIN":"44824","Time":"2025-12-30 18:43:48","Status":"0","Verify":"1"}	2026-01-06 14:07:30.88+05:30
40	12	1	2026-01-01 09:31:51+05:30	0	{"PIN":"44824","Time":"2026-01-01 09:31:51","Status":"0","Verify":"1"}	2026-01-06 14:07:30.88+05:30
41	12	1	2026-01-01 18:36:21+05:30	0	{"PIN":"44824","Time":"2026-01-01 18:36:21","Status":"0","Verify":"1"}	2026-01-06 14:07:30.88+05:30
42	12	1	2026-01-02 09:37:15+05:30	0	{"PIN":"44824","Time":"2026-01-02 09:37:15","Status":"0","Verify":"1"}	2026-01-06 14:07:30.88+05:30
43	12	1	2026-01-02 18:22:37+05:30	0	{"PIN":"44824","Time":"2026-01-02 18:22:37","Status":"0","Verify":"1"}	2026-01-06 14:07:30.88+05:30
44	12	1	2026-01-03 09:04:44+05:30	0	{"PIN":"44824","Time":"2026-01-03 09:04:44","Status":"0","Verify":"1"}	2026-01-06 14:07:30.88+05:30
45	12	1	2026-01-03 18:03:18+05:30	0	{"PIN":"44824","Time":"2026-01-03 18:03:18","Status":"0","Verify":"1"}	2026-01-06 14:07:30.88+05:30
46	12	1	2026-01-05 09:31:55+05:30	0	{"PIN":"44824","Time":"2026-01-05 09:31:55","Status":"0","Verify":"1"}	2026-01-06 14:07:30.88+05:30
47	12	1	2026-01-05 16:16:44+05:30	0	{"PIN":"44824","Time":"2026-01-05 16:16:44","Status":"0","Verify":"1"}	2026-01-06 14:07:30.88+05:30
48	12	1	2026-01-05 18:08:16+05:30	0	{"PIN":"44824","Time":"2026-01-05 18:08:16","Status":"0","Verify":"1"}	2026-01-06 14:07:30.88+05:30
49	12	1	2026-01-06 09:31:03+05:30	0	{"PIN":"44824","Time":"2026-01-06 09:31:03","Status":"0","Verify":"1"}	2026-01-06 15:05:00.08+05:30
50	11	1	2026-01-06 18:06:33+05:30	0	{"PIN":"1251243","Time":"2026-01-06 18:06:33","Status":"0","Verify":"1"}	2026-01-07 11:05:00.313+05:30
51	12	1	2026-01-06 18:06:43+05:30	0	{"PIN":"44824","Time":"2026-01-06 18:06:43","Status":"0","Verify":"1"}	2026-01-07 11:05:00.313+05:30
52	11	1	2026-01-07 09:33:41+05:30	0	{"PIN":"1251243","Time":"2026-01-07 09:33:41","Status":"0","Verify":"1"}	2026-01-07 15:05:00.103+05:30
53	11	1	2026-01-07 09:33:43+05:30	0	{"PIN":"1251243","Time":"2026-01-07 09:33:43","Status":"0","Verify":"1"}	2026-01-07 15:05:00.103+05:30
54	12	1	2026-01-07 09:31:41+05:30	0	{"PIN":"44824","Time":"2026-01-07 09:31:41","Status":"0","Verify":"1"}	2026-01-07 15:05:00.103+05:30
55	11	1	2026-01-07 10:57:21+05:30	0	{"PIN":"1251243","Time":"2026-01-07 10:57:21","Status":"0","Verify":"1"}	2026-01-07 16:30:00.212+05:30
56	11	1	2026-01-07 10:57:23+05:30	0	{"PIN":"1251243","Time":"2026-01-07 10:57:23","Status":"0","Verify":"1"}	2026-01-07 16:30:00.212+05:30
57	11	1	2026-01-07 11:00:22+05:30	0	{"PIN":"1251243","Time":"2026-01-07 11:00:22","Status":"0","Verify":"1"}	2026-01-07 16:35:00.1+05:30
58	11	1	2026-01-07 11:02:55+05:30	0	{"PIN":"1251243","Time":"2026-01-07 11:02:55","Status":"0","Verify":"1"}	2026-01-07 16:35:00.1+05:30
59	11	1	2026-01-07 11:02:58+05:30	0	{"PIN":"1251243","Time":"2026-01-07 11:02:58","Status":"0","Verify":"1"}	2026-01-07 16:35:00.1+05:30
60	11	1	2026-01-07 11:03:35+05:30	0	{"PIN":"1251243","Time":"2026-01-07 11:03:35","Status":"0","Verify":"1"}	2026-01-07 16:35:00.1+05:30
61	11	1	2026-01-07 11:03:38+05:30	0	{"PIN":"1251243","Time":"2026-01-07 11:03:38","Status":"0","Verify":"1"}	2026-01-07 16:35:00.1+05:30
62	11	1	2026-01-07 11:14:58+05:30	0	{"PIN":"1251243","Time":"2026-01-07 11:14:58","Status":"0","Verify":"1"}	2026-01-07 16:45:00.079+05:30
63	11	1	2026-01-07 11:15:01+05:30	0	{"PIN":"1251243","Time":"2026-01-07 11:15:01","Status":"0","Verify":"1"}	2026-01-07 16:50:00.108+05:30
64	11	1	2026-01-07 18:04:27+05:30	0	{"PIN":"1251243","Time":"2026-01-07 18:04:27","Status":"0","Verify":"1"}	2026-01-08 10:39:52.954+05:30
65	12	1	2026-01-07 18:04:37+05:30	0	{"PIN":"44824","Time":"2026-01-07 18:04:37","Status":"0","Verify":"1"}	2026-01-08 10:39:52.954+05:30
\.


--
-- TOC entry 5419 (class 0 OID 22617)
-- Dependencies: 260
-- Data for Name: biometric_devices; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.biometric_devices (id, branch_id, device_name, device_type, location, ip_address, port, username, password, is_active, created_at, updated_at, serial_number, last_sync_time) FROM stdin;
1	3	E-BTC	Face	Clock Tower	http://14.139.238.133	92	web	Web@1234	t	2026-01-05 15:42:03.975779+05:30	2026-01-05 15:56:38.766469+05:30	BRM9203460596	2026-01-08 13:25:00.055+05:30
\.


--
-- TOC entry 5423 (class 0 OID 22693)
-- Dependencies: 264
-- Data for Name: branch_devices; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.branch_devices (branch_id, device_id, is_primary, created_at) FROM stdin;
3	1	t	2026-01-05 15:42:03.980999+05:30
\.


--
-- TOC entry 5421 (class 0 OID 22637)
-- Dependencies: 262
-- Data for Name: device_membership; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.device_membership (id, user_id, device_id, group_id, is_blocked, last_synced_at, last_push_result, created_at, updated_at, shift_id) FROM stdin;
1	12	1	1	f	\N	Success	2026-01-05 15:58:23.793444+05:30	2026-01-05 16:13:07.611912+05:30	\N
7	13	1	1	f	2026-01-05 18:02:33.323428+05:30	Success	2026-01-05 16:57:28.420975+05:30	2026-01-05 18:02:33.323428+05:30	\N
16	11	1	1	f	\N	Success	2026-01-07 11:02:26.092+05:30	2026-01-07 11:14:16.606142+05:30	\N
\.


--
-- TOC entry 5425 (class 0 OID 22713)
-- Dependencies: 266
-- Data for Name: device_shift_groups; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.device_shift_groups (id, device_id, shift_id, group_id, is_active, created_at) FROM stdin;
\.


--
-- TOC entry 5391 (class 0 OID 22238)
-- Dependencies: 232
-- Data for Name: device_sync_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.device_sync_logs (id, biometric_id, command_type, status, response_message, synced_at, request_xml, endpoint) FROM stdin;
1	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-05 17:30:00.169537+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 11:55:00</FromDateTime>\n      <ToDateTime>2026-01-05 12:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
2	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-05 17:30:00.196107+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 11:55:00</FromDateTime>\n      <ToDateTime>2026-01-05 12:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
3	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-05 17:35:00.164793+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 12:00:00</FromDateTime>\n      <ToDateTime>2026-01-05 12:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
4	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-05 17:35:00.263924+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 12:00:00</FromDateTime>\n      <ToDateTime>2026-01-05 12:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
5	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-05 17:40:00.150258+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 12:05:00</FromDateTime>\n      <ToDateTime>2026-01-05 12:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
6	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-05 17:40:00.253111+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 12:05:00</FromDateTime>\n      <ToDateTime>2026-01-05 12:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
7	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-05 17:45:00.196631+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 12:10:00</FromDateTime>\n      <ToDateTime>2026-01-05 12:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
8	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-05 17:45:00.200579+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 12:10:00</FromDateTime>\n      <ToDateTime>2026-01-05 12:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
9	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-05 17:50:00.134579+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 12:15:00</FromDateTime>\n      <ToDateTime>2026-01-05 12:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
10	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-05 17:50:00.224733+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 12:15:00</FromDateTime>\n      <ToDateTime>2026-01-05 12:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
11	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>44354\\t2026-01-05 12:23:02\\t\\r\\n44354\\t2026-01-05 12:23:05\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-05 17:55:00.136506+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 12:20:00</FromDateTime>\n      <ToDateTime>2026-01-05 12:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
12	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>44354\\t2026-01-05 12:23:02\\t\\r\\n44354\\t2026-01-05 12:23:05\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-05 17:55:00.177183+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 12:20:00</FromDateTime>\n      <ToDateTime>2026-01-05 12:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
13	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-05 18:00:00.161093+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 12:25:00</FromDateTime>\n      <ToDateTime>2026-01-05 12:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
14	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-05 18:00:00.192121+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 12:25:00</FromDateTime>\n      <ToDateTime>2026-01-05 12:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
15	\N	SetUserInfo	error	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><soap:Fault><faultcode>soap:Client</faultcode><faultstring>System.Web.Services.Protocols.SoapException: Server did not recognize the value of HTTP Header SOAPAction: http://tempuri.org/SetUserInfo.\\r\\n   at System.Web.Services.Protocols.Soap11ServerProtocolHelper.RouteRequest()\\r\\n   at System.Web.Services.Protocols.SoapServerProtocol.RouteRequest(SoapServerMessage message)\\r\\n   at System.Web.Services.Protocols.SoapServerProtocol.Initialize()\\r\\n   at System.Web.Services.Protocols.ServerProtocolFactory.Create(Type type, HttpContext context, HttpRequest request, HttpResponse response, Boolean&amp; abortProcessing)</faultstring><detail /></soap:Fault></soap:Body></soap:Envelope>"	2026-01-05 18:02:33.34206+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <SetUserInfo xmlns="http://tempuri.org/">\n      <ArgComKey>0</ArgComKey>\n      <ArgID>TCA210023</ArgID>\n      <ArgName>Shagun  Kumar</ArgName>\n      <ArgPassword></ArgPassword>\n      <ArgPrivilege>0</ArgPrivilege>\n      <ArgEnabled>true</ArgEnabled>\n      <ArgCardNo></ArgCardNo>\n    </SetUserInfo>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
16	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:396</GetTransactionsLogResult><strDataList>10\\t2026-01-05 18:10:51\\t\\r\\n10\\t2026-01-05 18:10:54\\t\\r\\n110\\t2026-01-05 17:20:34\\t\\r\\n110\\t2026-01-05 17:20:37\\t\\r\\n1241011\\t2026-01-05 18:46:09\\t\\r\\n1241011\\t2026-01-05 18:46:12\\t\\r\\n1241012\\t2026-01-05 18:30:18\\t\\r\\n1241013\\t2026-01-05 18:09:07\\t\\r\\n1241015\\t2026-01-05 17:31:14\\t\\r\\n1241015\\t2026-01-05 17:31:16\\t\\r\\n1241016\\t2026-01-05 17:38:33\\t\\r\\n1241016\\t2026-01-05 17:38:43\\t\\r\\n1241016\\t2026-01-05 17:38:45\\t\\r\\n1251027\\t2026-01-05 18:44:27\\t\\r\\n1251027\\t2026-01-05 18:47:06\\t\\r\\n1251033\\t2026-01-05 18:01:37\\t\\r\\n1251033\\t2026-01-05 18:01:40\\t\\r\\n1251035\\t2026-01-05 17:43:20\\t\\r\\n1251035\\t2026-01-05 17:43:23\\t\\r\\n12510	2026-01-06 12:15:00.327+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 12:30:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
17	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:396</GetTransactionsLogResult><strDataList>10\\t2026-01-05 18:10:51\\t\\r\\n10\\t2026-01-05 18:10:54\\t\\r\\n110\\t2026-01-05 17:20:34\\t\\r\\n110\\t2026-01-05 17:20:37\\t\\r\\n1241011\\t2026-01-05 18:46:09\\t\\r\\n1241011\\t2026-01-05 18:46:12\\t\\r\\n1241012\\t2026-01-05 18:30:18\\t\\r\\n1241013\\t2026-01-05 18:09:07\\t\\r\\n1241015\\t2026-01-05 17:31:14\\t\\r\\n1241015\\t2026-01-05 17:31:16\\t\\r\\n1241016\\t2026-01-05 17:38:33\\t\\r\\n1241016\\t2026-01-05 17:38:43\\t\\r\\n1241016\\t2026-01-05 17:38:45\\t\\r\\n1251027\\t2026-01-05 18:44:27\\t\\r\\n1251027\\t2026-01-05 18:47:06\\t\\r\\n1251033\\t2026-01-05 18:01:37\\t\\r\\n1251033\\t2026-01-05 18:01:40\\t\\r\\n1251035\\t2026-01-05 17:43:20\\t\\r\\n1251035\\t2026-01-05 17:43:23\\t\\r\\n12510	2026-01-06 12:15:00.331+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 12:30:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
18	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:396</GetTransactionsLogResult><strDataList>10\\t2026-01-05 18:10:51\\t\\r\\n10\\t2026-01-05 18:10:54\\t\\r\\n110\\t2026-01-05 17:20:34\\t\\r\\n110\\t2026-01-05 17:20:37\\t\\r\\n1241011\\t2026-01-05 18:46:09\\t\\r\\n1241011\\t2026-01-05 18:46:12\\t\\r\\n1241012\\t2026-01-05 18:30:18\\t\\r\\n1241013\\t2026-01-05 18:09:07\\t\\r\\n1241015\\t2026-01-05 17:31:14\\t\\r\\n1241015\\t2026-01-05 17:31:16\\t\\r\\n1241016\\t2026-01-05 17:38:33\\t\\r\\n1241016\\t2026-01-05 17:38:43\\t\\r\\n1241016\\t2026-01-05 17:38:45\\t\\r\\n1251027\\t2026-01-05 18:44:27\\t\\r\\n1251027\\t2026-01-05 18:47:06\\t\\r\\n1251033\\t2026-01-05 18:01:37\\t\\r\\n1251033\\t2026-01-05 18:01:40\\t\\r\\n1251035\\t2026-01-05 17:43:20\\t\\r\\n1251035\\t2026-01-05 17:43:23\\t\\r\\n12510	2026-01-06 12:15:00.346+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 12:30:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
24	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:20:00.084+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:45:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
19	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:396</GetTransactionsLogResult><strDataList>10\\t2026-01-05 18:10:51\\t\\r\\n10\\t2026-01-05 18:10:54\\t\\r\\n110\\t2026-01-05 17:20:34\\t\\r\\n110\\t2026-01-05 17:20:37\\t\\r\\n1241011\\t2026-01-05 18:46:09\\t\\r\\n1241011\\t2026-01-05 18:46:12\\t\\r\\n1241012\\t2026-01-05 18:30:18\\t\\r\\n1241013\\t2026-01-05 18:09:07\\t\\r\\n1241015\\t2026-01-05 17:31:14\\t\\r\\n1241015\\t2026-01-05 17:31:16\\t\\r\\n1241016\\t2026-01-05 17:38:33\\t\\r\\n1241016\\t2026-01-05 17:38:43\\t\\r\\n1241016\\t2026-01-05 17:38:45\\t\\r\\n1251027\\t2026-01-05 18:44:27\\t\\r\\n1251027\\t2026-01-05 18:47:06\\t\\r\\n1251033\\t2026-01-05 18:01:37\\t\\r\\n1251033\\t2026-01-05 18:01:40\\t\\r\\n1251035\\t2026-01-05 17:43:20\\t\\r\\n1251035\\t2026-01-05 17:43:23\\t\\r\\n12510	2026-01-06 12:15:00.351+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 12:30:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
20	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:396</GetTransactionsLogResult><strDataList>10\\t2026-01-05 18:10:51\\t\\r\\n10\\t2026-01-05 18:10:54\\t\\r\\n110\\t2026-01-05 17:20:34\\t\\r\\n110\\t2026-01-05 17:20:37\\t\\r\\n1241011\\t2026-01-05 18:46:09\\t\\r\\n1241011\\t2026-01-05 18:46:12\\t\\r\\n1241012\\t2026-01-05 18:30:18\\t\\r\\n1241013\\t2026-01-05 18:09:07\\t\\r\\n1241015\\t2026-01-05 17:31:14\\t\\r\\n1241015\\t2026-01-05 17:31:16\\t\\r\\n1241016\\t2026-01-05 17:38:33\\t\\r\\n1241016\\t2026-01-05 17:38:43\\t\\r\\n1241016\\t2026-01-05 17:38:45\\t\\r\\n1251027\\t2026-01-05 18:44:27\\t\\r\\n1251027\\t2026-01-05 18:47:06\\t\\r\\n1251033\\t2026-01-05 18:01:37\\t\\r\\n1251033\\t2026-01-05 18:01:40\\t\\r\\n1251035\\t2026-01-05 17:43:20\\t\\r\\n1251035\\t2026-01-05 17:43:23\\t\\r\\n12510	2026-01-06 12:15:00.345+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 12:30:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
21	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:396</GetTransactionsLogResult><strDataList>10\\t2026-01-05 18:10:51\\t\\r\\n10\\t2026-01-05 18:10:54\\t\\r\\n110\\t2026-01-05 17:20:34\\t\\r\\n110\\t2026-01-05 17:20:37\\t\\r\\n1241011\\t2026-01-05 18:46:09\\t\\r\\n1241011\\t2026-01-05 18:46:12\\t\\r\\n1241012\\t2026-01-05 18:30:18\\t\\r\\n1241013\\t2026-01-05 18:09:07\\t\\r\\n1241015\\t2026-01-05 17:31:14\\t\\r\\n1241015\\t2026-01-05 17:31:16\\t\\r\\n1241016\\t2026-01-05 17:38:33\\t\\r\\n1241016\\t2026-01-05 17:38:43\\t\\r\\n1241016\\t2026-01-05 17:38:45\\t\\r\\n1251027\\t2026-01-05 18:44:27\\t\\r\\n1251027\\t2026-01-05 18:47:06\\t\\r\\n1251033\\t2026-01-05 18:01:37\\t\\r\\n1251033\\t2026-01-05 18:01:40\\t\\r\\n1251035\\t2026-01-05 17:43:20\\t\\r\\n1251035\\t2026-01-05 17:43:23\\t\\r\\n12510	2026-01-06 12:15:00.364+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 12:30:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
22	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:396</GetTransactionsLogResult><strDataList>10\\t2026-01-05 18:10:51\\t\\r\\n10\\t2026-01-05 18:10:54\\t\\r\\n110\\t2026-01-05 17:20:34\\t\\r\\n110\\t2026-01-05 17:20:37\\t\\r\\n1241011\\t2026-01-05 18:46:09\\t\\r\\n1241011\\t2026-01-05 18:46:12\\t\\r\\n1241012\\t2026-01-05 18:30:18\\t\\r\\n1241013\\t2026-01-05 18:09:07\\t\\r\\n1241015\\t2026-01-05 17:31:14\\t\\r\\n1241015\\t2026-01-05 17:31:16\\t\\r\\n1241016\\t2026-01-05 17:38:33\\t\\r\\n1241016\\t2026-01-05 17:38:43\\t\\r\\n1241016\\t2026-01-05 17:38:45\\t\\r\\n1251027\\t2026-01-05 18:44:27\\t\\r\\n1251027\\t2026-01-05 18:47:06\\t\\r\\n1251033\\t2026-01-05 18:01:37\\t\\r\\n1251033\\t2026-01-05 18:01:40\\t\\r\\n1251035\\t2026-01-05 17:43:20\\t\\r\\n1251035\\t2026-01-05 17:43:23\\t\\r\\n12510	2026-01-06 12:15:00.368+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 12:30:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
23	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:20:00.083+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:45:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
25	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:20:00.121+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:45:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
26	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:20:00.121+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:45:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
27	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:20:00.124+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:45:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
28	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:20:00.14+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:45:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
29	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:20:00.124+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:45:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
30	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:25:00.058+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:50:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
31	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:25:00.068+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:50:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
32	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:25:00.11+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:50:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
33	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:25:00.111+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:50:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
34	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:25:00.111+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:50:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
35	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:25:00.117+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:50:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
36	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:25:00.126+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:50:00</FromDateTime>\n      <ToDateTime>2026-01-06 06:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
37	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:30:00.083+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:55:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
38	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:30:00.103+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:55:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
39	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:30:00.103+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:55:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
40	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:30:00.11+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:55:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
41	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:30:00.079+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:55:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
42	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:30:00.129+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:55:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
43	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:30:00.133+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 06:55:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
44	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:9</GetTransactionsLogResult><strDataList>44634\\t2026-01-06 07:01:23\\t\\r\\n44634\\t2026-01-06 07:01:26\\t\\r\\n44634\\t2026-01-06 07:01:28\\t\\r\\n44677\\t2026-01-06 07:00:31\\t\\r\\n44677\\t2026-01-06 07:00:38\\t\\r\\n44574\\t2026-01-06 07:03:19\\t\\r\\n44574\\t2026-01-06 07:03:22\\t\\r\\n43716\\t2026-01-06 07:01:11\\t\\r\\n43716\\t2026-01-06 07:01:13\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:35:00.066+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:00:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
45	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:9</GetTransactionsLogResult><strDataList>44634\\t2026-01-06 07:01:23\\t\\r\\n44634\\t2026-01-06 07:01:26\\t\\r\\n44634\\t2026-01-06 07:01:28\\t\\r\\n44677\\t2026-01-06 07:00:31\\t\\r\\n44677\\t2026-01-06 07:00:38\\t\\r\\n44574\\t2026-01-06 07:03:19\\t\\r\\n44574\\t2026-01-06 07:03:22\\t\\r\\n43716\\t2026-01-06 07:01:11\\t\\r\\n43716\\t2026-01-06 07:01:13\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:35:00.082+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:00:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
46	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:9</GetTransactionsLogResult><strDataList>44634\\t2026-01-06 07:01:23\\t\\r\\n44634\\t2026-01-06 07:01:26\\t\\r\\n44634\\t2026-01-06 07:01:28\\t\\r\\n44677\\t2026-01-06 07:00:31\\t\\r\\n44677\\t2026-01-06 07:00:38\\t\\r\\n44574\\t2026-01-06 07:03:19\\t\\r\\n44574\\t2026-01-06 07:03:22\\t\\r\\n43716\\t2026-01-06 07:01:11\\t\\r\\n43716\\t2026-01-06 07:01:13\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:35:00.112+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:00:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
47	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:9</GetTransactionsLogResult><strDataList>44634\\t2026-01-06 07:01:23\\t\\r\\n44634\\t2026-01-06 07:01:26\\t\\r\\n44634\\t2026-01-06 07:01:28\\t\\r\\n44677\\t2026-01-06 07:00:31\\t\\r\\n44677\\t2026-01-06 07:00:38\\t\\r\\n44574\\t2026-01-06 07:03:19\\t\\r\\n44574\\t2026-01-06 07:03:22\\t\\r\\n43716\\t2026-01-06 07:01:11\\t\\r\\n43716\\t2026-01-06 07:01:13\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:35:00.112+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:00:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
48	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:9</GetTransactionsLogResult><strDataList>44634\\t2026-01-06 07:01:23\\t\\r\\n44634\\t2026-01-06 07:01:26\\t\\r\\n44634\\t2026-01-06 07:01:28\\t\\r\\n44677\\t2026-01-06 07:00:31\\t\\r\\n44677\\t2026-01-06 07:00:38\\t\\r\\n44574\\t2026-01-06 07:03:19\\t\\r\\n44574\\t2026-01-06 07:03:22\\t\\r\\n43716\\t2026-01-06 07:01:11\\t\\r\\n43716\\t2026-01-06 07:01:13\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:35:00.114+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:00:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
49	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:9</GetTransactionsLogResult><strDataList>44634\\t2026-01-06 07:01:23\\t\\r\\n44634\\t2026-01-06 07:01:26\\t\\r\\n44634\\t2026-01-06 07:01:28\\t\\r\\n44677\\t2026-01-06 07:00:31\\t\\r\\n44677\\t2026-01-06 07:00:38\\t\\r\\n44574\\t2026-01-06 07:03:19\\t\\r\\n44574\\t2026-01-06 07:03:22\\t\\r\\n43716\\t2026-01-06 07:01:11\\t\\r\\n43716\\t2026-01-06 07:01:13\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:35:00.116+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:00:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
50	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:9</GetTransactionsLogResult><strDataList>44634\\t2026-01-06 07:01:23\\t\\r\\n44634\\t2026-01-06 07:01:26\\t\\r\\n44634\\t2026-01-06 07:01:28\\t\\r\\n44677\\t2026-01-06 07:00:31\\t\\r\\n44677\\t2026-01-06 07:00:38\\t\\r\\n44574\\t2026-01-06 07:03:19\\t\\r\\n44574\\t2026-01-06 07:03:22\\t\\r\\n43716\\t2026-01-06 07:01:11\\t\\r\\n43716\\t2026-01-06 07:01:13\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:35:00.145+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:00:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
51	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:40:00.112+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:05:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
52	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:45:00.121+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:10:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
53	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>42055\\t2026-01-06 07:17:07\\t\\r\\n42055\\t2026-01-06 07:17:10\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:50:00.156+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:15:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
54	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:55:00.129+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:20:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
55	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:55:00.136+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:20:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
56	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 12:55:00.176+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:20:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
57	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 13:00:00.117+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:25:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
58	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 13:00:00.126+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:25:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
59	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 13:00:00.161+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:25:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
60	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 13:00:00.167+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:25:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
61	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 13:00:00.149+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:25:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
62	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 13:05:00.087+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:30:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
63	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 13:10:00.119+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:35:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
64	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 13:15:00.08+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:40:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
65	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 13:20:00.077+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:45:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
66	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 13:25:00.069+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:50:00</FromDateTime>\n      <ToDateTime>2026-01-06 07:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
67	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:1</GetTransactionsLogResult><strDataList>570\\t2026-01-06 07:58:01\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 13:30:00.098+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 07:55:00</FromDateTime>\n      <ToDateTime>2026-01-06 08:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
68	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>44354\\t2026-01-06 08:00:55\\t\\r\\n44354\\t2026-01-06 08:01:01\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 13:35:00.057+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 08:00:00</FromDateTime>\n      <ToDateTime>2026-01-06 08:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
69	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:4</GetTransactionsLogResult><strDataList>44965\\t2026-01-06 08:07:05\\t\\r\\n44965\\t2026-01-06 08:07:14\\t\\r\\n44966\\t2026-01-06 08:06:49\\t\\r\\n44966\\t2026-01-06 08:06:52\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 13:40:00.123+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 08:05:00</FromDateTime>\n      <ToDateTime>2026-01-06 08:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
70	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>44269\\t2026-01-06 08:10:28\\t\\r\\n44269\\t2026-01-06 08:10:31\\t\\r\\n44269\\t2026-01-06 08:10:33\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 13:45:00.13+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 08:10:00</FromDateTime>\n      <ToDateTime>2026-01-06 08:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
71	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:4634</GetTransactionsLogResult><strDataList>1251019\\t2025-12-30 09:33:17\\t\\r\\n1251019\\t2025-12-30 18:30:54\\t\\r\\n1251019\\t2025-12-30 18:30:57\\t\\r\\n1251019\\t2025-12-31 09:36:35\\t\\r\\n1251019\\t2025-12-31 09:36:38\\t\\r\\n1251019\\t2025-12-31 18:39:53\\t\\r\\n1251019\\t2025-12-31 18:40:00\\t\\r\\n1251027\\t2025-12-30 08:50:37\\t\\r\\n1251027\\t2025-12-30 17:45:26\\t\\r\\n1251027\\t2025-12-31 08:35:29\\t\\r\\n1251027\\t2025-12-31 08:35:32\\t\\r\\n1251027\\t2025-12-31 17:45:08\\t\\r\\n1251033\\t2025-12-30 09:06:57\\t\\r\\n1251033\\t2025-12-30 09:07:03\\t\\r\\n1251033\\t2025-12-30 18:01:13\\t\\r\\n1251033\\t2025-12-30 18:01:16\\t\\r\\n1251033\\t2025-12-31 09:11:14\\t\\r\\n1251033\\t2025-12-31 09:11:16\\t\\r\\n1251033\\t2025-12-31 	2026-01-06 13:45:07.115+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2025-12-30 08:15:06</FromDateTime>\n      <ToDateTime>2026-01-06 08:15:06</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
82	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 14:00:00.068+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 08:27:33</FromDateTime>\n      <ToDateTime>2026-01-06 08:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
72	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:4632</GetTransactionsLogResult><strDataList>1251019\\t2025-12-30 09:33:17\\t\\r\\n1251019\\t2025-12-30 18:30:54\\t\\r\\n1251019\\t2025-12-30 18:30:57\\t\\r\\n1251019\\t2025-12-31 09:36:35\\t\\r\\n1251019\\t2025-12-31 09:36:38\\t\\r\\n1251019\\t2025-12-31 18:39:53\\t\\r\\n1251019\\t2025-12-31 18:40:00\\t\\r\\n1251027\\t2025-12-30 08:50:37\\t\\r\\n1251027\\t2025-12-30 17:45:26\\t\\r\\n1251027\\t2025-12-31 08:35:29\\t\\r\\n1251027\\t2025-12-31 08:35:32\\t\\r\\n1251027\\t2025-12-31 17:45:08\\t\\r\\n1251033\\t2025-12-30 09:06:57\\t\\r\\n1251033\\t2025-12-30 09:07:03\\t\\r\\n1251033\\t2025-12-30 18:01:13\\t\\r\\n1251033\\t2025-12-30 18:01:16\\t\\r\\n1251033\\t2025-12-31 09:11:14\\t\\r\\n1251033\\t2025-12-31 09:11:16\\t\\r\\n1251033\\t2025-12-31 	2026-01-06 13:49:43.513+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2025-12-30 08:18:03</FromDateTime>\n      <ToDateTime>2026-01-06 08:19:42</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
73	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 13:49:56.442+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 08:19:43</FromDateTime>\n      <ToDateTime>2026-01-06 08:19:56</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
74	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 13:50:00.084+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 08:19:56</FromDateTime>\n      <ToDateTime>2026-01-06 08:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
75	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:751</GetTransactionsLogResult><strDataList>10\\t2026-01-05 09:24:37\\t\\r\\n10\\t2026-01-05 09:24:39\\t\\r\\n10\\t2026-01-05 18:10:51\\t\\r\\n10\\t2026-01-05 18:10:54\\t\\r\\n110\\t2026-01-05 08:52:51\\t\\r\\n110\\t2026-01-05 08:52:53\\t\\r\\n110\\t2026-01-05 17:20:34\\t\\r\\n110\\t2026-01-05 17:20:37\\t\\r\\n1241011\\t2026-01-05 09:49:32\\t\\r\\n1241011\\t2026-01-05 09:49:34\\t\\r\\n1241011\\t2026-01-05 18:46:09\\t\\r\\n1241011\\t2026-01-05 18:46:12\\t\\r\\n1241012\\t2026-01-05 09:12:09\\t\\r\\n1241012\\t2026-01-05 18:30:18\\t\\r\\n1241013\\t2026-01-05 09:47:10\\t\\r\\n1241013\\t2026-01-05 18:09:07\\t\\r\\n1241015\\t2026-01-05 08:26:21\\t\\r\\n1241015\\t2026-01-05 08:26:25\\t\\r\\n1241015\\t2026-01-05 08:26:28\\t\\r\\n1241015\\t2026-01-05 17:	2026-01-06 13:51:23.502+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-05 08:21:23</FromDateTime>\n      <ToDateTime>2026-01-06 08:21:23</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
76	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:942</GetTransactionsLogResult><strDataList>10\\t2026-01-05 09:24:37\\t\\r\\n10\\t2026-01-05 09:24:39\\t\\r\\n10\\t2026-01-05 18:10:51\\t\\r\\n10\\t2026-01-05 18:10:54\\t\\r\\n110\\t2026-01-05 08:52:51\\t\\r\\n110\\t2026-01-05 08:52:53\\t\\r\\n110\\t2026-01-05 17:20:34\\t\\r\\n110\\t2026-01-05 17:20:37\\t\\r\\n1241011\\t2026-01-05 09:49:32\\t\\r\\n1241011\\t2026-01-05 09:49:34\\t\\r\\n1241011\\t2026-01-05 18:46:09\\t\\r\\n1241011\\t2026-01-05 18:46:12\\t\\r\\n1241012\\t2026-01-05 09:12:09\\t\\r\\n1241012\\t2026-01-05 18:30:18\\t\\r\\n1241013\\t2026-01-05 09:47:10\\t\\r\\n1241013\\t2026-01-05 18:09:07\\t\\r\\n1241015\\t2026-01-04 08:25:18\\t\\r\\n1241015\\t2026-01-04 08:25:20\\t\\r\\n1241015\\t2026-01-04 17:16:04\\t\\r\\n1241015\\t2026-01-04 17:	2026-01-06 13:51:48.715+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-04 08:21:48</FromDateTime>\n      <ToDateTime>2026-01-06 08:21:48</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
77	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:944</GetTransactionsLogResult><strDataList>10\\t2026-01-05 09:24:37\\t\\r\\n10\\t2026-01-05 09:24:39\\t\\r\\n10\\t2026-01-05 18:10:51\\t\\r\\n10\\t2026-01-05 18:10:54\\t\\r\\n110\\t2026-01-05 08:52:51\\t\\r\\n110\\t2026-01-05 08:52:53\\t\\r\\n110\\t2026-01-05 17:20:34\\t\\r\\n110\\t2026-01-05 17:20:37\\t\\r\\n1241011\\t2026-01-05 09:49:32\\t\\r\\n1241011\\t2026-01-05 09:49:34\\t\\r\\n1241011\\t2026-01-05 18:46:09\\t\\r\\n1241011\\t2026-01-05 18:46:12\\t\\r\\n1241012\\t2026-01-05 09:12:09\\t\\r\\n1241012\\t2026-01-05 18:30:18\\t\\r\\n1241013\\t2026-01-05 09:47:10\\t\\r\\n1241013\\t2026-01-05 18:09:07\\t\\r\\n1241015\\t2026-01-04 08:25:18\\t\\r\\n1241015\\t2026-01-04 08:25:20\\t\\r\\n1241015\\t2026-01-04 17:16:04\\t\\r\\n1241015\\t2026-01-04 17:	2026-01-06 13:52:56.449+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-04 08:22:56</FromDateTime>\n      <ToDateTime>2026-01-06 08:22:56</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
78	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:944</GetTransactionsLogResult><strDataList>10\\t2026-01-05 09:24:37\\t\\r\\n10\\t2026-01-05 09:24:39\\t\\r\\n10\\t2026-01-05 18:10:51\\t\\r\\n10\\t2026-01-05 18:10:54\\t\\r\\n110\\t2026-01-05 08:52:51\\t\\r\\n110\\t2026-01-05 08:52:53\\t\\r\\n110\\t2026-01-05 17:20:34\\t\\r\\n110\\t2026-01-05 17:20:37\\t\\r\\n1241011\\t2026-01-05 09:49:32\\t\\r\\n1241011\\t2026-01-05 09:49:34\\t\\r\\n1241011\\t2026-01-05 18:46:09\\t\\r\\n1241011\\t2026-01-05 18:46:12\\t\\r\\n1241012\\t2026-01-05 09:12:09\\t\\r\\n1241012\\t2026-01-05 18:30:18\\t\\r\\n1241013\\t2026-01-05 09:47:10\\t\\r\\n1241013\\t2026-01-05 18:09:07\\t\\r\\n1241015\\t2026-01-04 08:25:18\\t\\r\\n1241015\\t2026-01-04 08:25:20\\t\\r\\n1241015\\t2026-01-04 17:16:04\\t\\r\\n1241015\\t2026-01-04 17:	2026-01-06 13:53:27.676+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-04 08:23:27</FromDateTime>\n      <ToDateTime>2026-01-06 08:23:27</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
79	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:7</GetTransactionsLogResult><strDataList>44350\\t2026-01-06 08:20:18\\t\\r\\n44350\\t2026-01-06 08:20:21\\t\\r\\n44350\\t2026-01-06 08:20:23\\t\\r\\n1251463\\t2026-01-06 08:21:19\\t\\r\\n1251463\\t2026-01-06 08:21:21\\t\\r\\n1241015\\t2026-01-06 08:24:14\\t\\r\\n1241015\\t2026-01-06 08:24:19\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 13:55:00.118+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 08:20:00</FromDateTime>\n      <ToDateTime>2026-01-06 08:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
80	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 13:55:26.808+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 08:25:00</FromDateTime>\n      <ToDateTime>2026-01-06 08:25:26</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
81	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:4642</GetTransactionsLogResult><strDataList>1251019\\t2025-12-30 09:33:17\\t\\r\\n1251019\\t2025-12-30 18:30:54\\t\\r\\n1251019\\t2025-12-30 18:30:57\\t\\r\\n1251019\\t2025-12-31 09:36:35\\t\\r\\n1251019\\t2025-12-31 09:36:38\\t\\r\\n1251019\\t2025-12-31 18:39:53\\t\\r\\n1251019\\t2025-12-31 18:40:00\\t\\r\\n1251027\\t2025-12-30 08:50:37\\t\\r\\n1251027\\t2025-12-30 17:45:26\\t\\r\\n1251027\\t2025-12-31 08:35:29\\t\\r\\n1251027\\t2025-12-31 08:35:32\\t\\r\\n1251027\\t2025-12-31 17:45:08\\t\\r\\n1251033\\t2025-12-30 09:06:57\\t\\r\\n1251033\\t2025-12-30 09:07:03\\t\\r\\n1251033\\t2025-12-30 18:01:13\\t\\r\\n1251033\\t2025-12-30 18:01:16\\t\\r\\n1251033\\t2025-12-31 09:11:14\\t\\r\\n1251033\\t2025-12-31 09:11:16\\t\\r\\n1251033\\t2025-12-31 	2026-01-06 13:57:33.322+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2025-12-30 08:27:32</FromDateTime>\n      <ToDateTime>2026-01-06 08:27:32</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
83	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:4</GetTransactionsLogResult><strDataList>1241016\\t2026-01-06 08:33:17\\t\\r\\n1241016\\t2026-01-06 08:33:20\\t\\r\\n44849\\t2026-01-06 08:34:13\\t\\r\\n44849\\t2026-01-06 08:34:24\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 14:05:00.075+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 08:30:00</FromDateTime>\n      <ToDateTime>2026-01-06 08:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
84	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 14:06:36.324+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 08:35:00</FromDateTime>\n      <ToDateTime>2026-01-06 08:36:36</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
85	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:4634</GetTransactionsLogResult><strDataList>1251019\\t2025-12-30 09:33:17\\t\\r\\n1251019\\t2025-12-30 18:30:54\\t\\r\\n1251019\\t2025-12-30 18:30:57\\t\\r\\n1251019\\t2025-12-31 09:36:35\\t\\r\\n1251019\\t2025-12-31 09:36:38\\t\\r\\n1251019\\t2025-12-31 18:39:53\\t\\r\\n1251019\\t2025-12-31 18:40:00\\t\\r\\n1251027\\t2025-12-30 08:50:37\\t\\r\\n1251027\\t2025-12-30 17:45:26\\t\\r\\n1251027\\t2025-12-31 08:35:29\\t\\r\\n1251027\\t2025-12-31 08:35:32\\t\\r\\n1251027\\t2025-12-31 17:45:08\\t\\r\\n1251033\\t2025-12-30 09:06:57\\t\\r\\n1251033\\t2025-12-30 09:07:03\\t\\r\\n1251033\\t2025-12-30 18:01:13\\t\\r\\n1251033\\t2025-12-30 18:01:16\\t\\r\\n1251033\\t2025-12-31 09:11:14\\t\\r\\n1251033\\t2025-12-31 09:11:16\\t\\r\\n1251033\\t2025-12-31 	2026-01-06 14:07:30.876+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2025-12-30 08:37:08</FromDateTime>\n      <ToDateTime>2026-01-06 08:37:30</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
86	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>3541\\t2026-01-06 08:37:11\\t\\r\\n3541\\t2026-01-06 08:37:14\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 14:10:00.072+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 08:37:30</FromDateTime>\n      <ToDateTime>2026-01-06 08:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
87	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:10</GetTransactionsLogResult><strDataList>33042\\t2026-01-06 08:44:07\\t\\r\\n33042\\t2026-01-06 08:44:10\\t\\r\\n3482\\t2026-01-06 08:44:31\\t\\r\\n41653\\t2026-01-06 08:44:41\\t\\r\\n43689\\t2026-01-06 08:40:43\\t\\r\\n43747\\t2026-01-06 08:40:24\\t\\r\\n43790\\t2026-01-06 08:40:52\\t\\r\\n43790\\t2026-01-06 08:41:02\\t\\r\\n44355\\t2026-01-06 08:43:12\\t\\r\\n44355\\t2026-01-06 08:43:15\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 14:15:00.11+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 08:40:00</FromDateTime>\n      <ToDateTime>2026-01-06 08:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
108	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 16:00:00.064+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 10:25:00</FromDateTime>\n      <ToDateTime>2026-01-06 10:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
88	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:21</GetTransactionsLogResult><strDataList>1251437\\t2026-01-06 08:46:49\\t\\r\\n1251437\\t2026-01-06 08:46:51\\t\\r\\n33038\\t2026-01-06 08:47:35\\t\\r\\n33038\\t2026-01-06 08:47:37\\t\\r\\n42364\\t2026-01-06 08:46:54\\t\\r\\n42364\\t2026-01-06 08:46:57\\t\\r\\n42728\\t2026-01-06 08:45:18\\t\\r\\n42728\\t2026-01-06 08:45:21\\t\\r\\n44389\\t2026-01-06 08:46:43\\t\\r\\n44554\\t2026-01-06 08:45:06\\t\\r\\n44584\\t2026-01-06 08:45:45\\t\\r\\n44584\\t2026-01-06 08:45:47\\t\\r\\n44893\\t2026-01-06 08:48:49\\t\\r\\n44893\\t2026-01-06 08:49:00\\t\\r\\n44893\\t2026-01-06 08:49:03\\t\\r\\n44938\\t2026-01-06 08:48:04\\t\\r\\n44938\\t2026-01-06 08:48:06\\t\\r\\n44938\\t2026-01-06 08:48:13\\t\\r\\n961\\t2026-01-06 08:46:18\\t\\r\\n961\\t2026-01-06 08:46:22	2026-01-06 14:20:00.119+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 08:45:00</FromDateTime>\n      <ToDateTime>2026-01-06 08:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
89	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:21</GetTransactionsLogResult><strDataList>110\\t2026-01-06 08:52:33\\t\\r\\n110\\t2026-01-06 08:52:36\\t\\r\\n1251027\\t2026-01-06 08:50:32\\t\\r\\n1251027\\t2026-01-06 08:50:43\\t\\r\\n33041\\t2026-01-06 08:51:34\\t\\r\\n33041\\t2026-01-06 08:51:38\\t\\r\\n3430\\t2026-01-06 08:52:28\\t\\r\\n42132\\t2026-01-06 08:50:49\\t\\r\\n43352\\t2026-01-06 08:54:36\\t\\r\\n43352\\t2026-01-06 08:54:39\\t\\r\\n44408\\t2026-01-06 08:51:53\\t\\r\\n44408\\t2026-01-06 08:51:56\\t\\r\\n44755\\t2026-01-06 08:54:08\\t\\r\\n44755\\t2026-01-06 08:54:10\\t\\r\\n550\\t2026-01-06 08:51:12\\t\\r\\n550\\t2026-01-06 08:51:14\\t\\r\\n597\\t2026-01-06 08:54:28\\t\\r\\n597\\t2026-01-06 08:54:30\\t\\r\\n969\\t2026-01-06 08:51:27\\t\\r\\n969\\t2026-01-06 08:51:43\\t\\r\\n969\\t20	2026-01-06 14:25:00.087+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 08:50:00</FromDateTime>\n      <ToDateTime>2026-01-06 08:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
90	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:26</GetTransactionsLogResult><strDataList>1251105\\t2026-01-06 08:59:08\\t\\r\\n1251105\\t2026-01-06 08:59:10\\t\\r\\n1251116\\t2026-01-06 08:56:10\\t\\r\\n1251116\\t2026-01-06 08:56:14\\t\\r\\n1251223\\t2026-01-06 08:56:44\\t\\r\\n1251223\\t2026-01-06 08:56:47\\t\\r\\n1251227\\t2026-01-06 08:57:27\\t\\r\\n1251227\\t2026-01-06 08:57:30\\t\\r\\n1253035\\t2026-01-06 08:59:21\\t\\r\\n33023\\t2026-01-06 08:55:16\\t\\r\\n33023\\t2026-01-06 08:55:18\\t\\r\\n33039\\t2026-01-06 08:55:01\\t\\r\\n33039\\t2026-01-06 08:55:04\\t\\r\\n33040\\t2026-01-06 08:57:35\\t\\r\\n33040\\t2026-01-06 08:57:38\\t\\r\\n43521\\t2026-01-06 08:56:36\\t\\r\\n43521\\t2026-01-06 08:56:38\\t\\r\\n43900\\t2026-01-06 08:58:25\\t\\r\\n44250\\t2026-01-06 08:59:46\\t\\r\\n44261\\t2	2026-01-06 14:30:00.083+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 08:55:00</FromDateTime>\n      <ToDateTime>2026-01-06 09:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
91	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:44</GetTransactionsLogResult><strDataList>1251056\\t2026-01-06 09:00:55\\t\\r\\n1251056\\t2026-01-06 09:00:58\\t\\r\\n1251200\\t2026-01-06 09:01:34\\t\\r\\n1251200\\t2026-01-06 09:01:36\\t\\r\\n1251317\\t2026-01-06 09:03:07\\t\\r\\n1251356\\t2026-01-06 09:03:55\\t\\r\\n1251356\\t2026-01-06 09:03:59\\t\\r\\n1251365\\t2026-01-06 09:01:04\\t\\r\\n1251379\\t2026-01-06 09:02:33\\t\\r\\n1251379\\t2026-01-06 09:02:36\\t\\r\\n1251385\\t2026-01-06 09:04:58\\t\\r\\n1251420\\t2026-01-06 09:01:28\\t\\r\\n1251420\\t2026-01-06 09:01:31\\t\\r\\n1252030\\t2026-01-06 09:00:06\\t\\r\\n1261008\\t2026-01-06 09:02:59\\t\\r\\n1261008\\t2026-01-06 09:03:01\\t\\r\\n234\\t2026-01-06 09:00:45\\t\\r\\n234\\t2026-01-06 09:00:48\\t\\r\\n32988\\t2026-01-06 09:04:08\\t\\r	2026-01-06 14:35:00.076+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 09:00:00</FromDateTime>\n      <ToDateTime>2026-01-06 09:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
127	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 11:25:00.083+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 05:50:00</FromDateTime>\n      <ToDateTime>2026-01-07 05:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
92	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:24</GetTransactionsLogResult><strDataList>1251033\\t2026-01-06 09:05:48\\t\\r\\n1251033\\t2026-01-06 09:05:51\\t\\r\\n1251385\\t2026-01-06 09:05:01\\t\\r\\n1251438\\t2026-01-06 09:09:08\\t\\r\\n1251438\\t2026-01-06 09:09:11\\t\\r\\n1251465\\t2026-01-06 09:06:56\\t\\r\\n1251465\\t2026-01-06 09:06:59\\t\\r\\n1252006\\t2026-01-06 09:08:33\\t\\r\\n1252006\\t2026-01-06 09:08:35\\t\\r\\n33012\\t2026-01-06 09:06:20\\t\\r\\n33035\\t2026-01-06 09:09:00\\t\\r\\n43188\\t2026-01-06 09:08:14\\t\\r\\n43238\\t2026-01-06 09:08:25\\t\\r\\n43525\\t2026-01-06 09:06:05\\t\\r\\n43874\\t2026-01-06 09:07:36\\t\\r\\n43874\\t2026-01-06 09:07:58\\t\\r\\n44330\\t2026-01-06 09:06:51\\t\\r\\n44513\\t2026-01-06 09:08:20\\t\\r\\n44548\\t2026-01-06 09:05:27\\t\\r\\n44548\\t2	2026-01-06 14:40:00.089+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 09:05:00</FromDateTime>\n      <ToDateTime>2026-01-06 09:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
93	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:9</GetTransactionsLogResult><strDataList>1251103\\t2026-01-06 09:13:39\\t\\r\\n1251103\\t2026-01-06 09:13:44\\t\\r\\n1251252\\t2026-01-06 09:12:46\\t\\r\\n1261008\\t2026-01-06 09:13:58\\t\\r\\n1261008\\t2026-01-06 09:14:01\\t\\r\\n43830\\t2026-01-06 09:11:57\\t\\r\\n43830\\t2026-01-06 09:12:00\\t\\r\\nTKCE0001\\t2026-01-06 09:10:03\\t\\r\\nTKCE0001\\t2026-01-06 09:10:07\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 14:45:00.06+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 09:10:00</FromDateTime>\n      <ToDateTime>2026-01-06 09:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
94	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:8</GetTransactionsLogResult><strDataList>1251391\\t2026-01-06 09:15:48\\t\\r\\n1251391\\t2026-01-06 09:15:51\\t\\r\\n42995\\t2026-01-06 09:19:10\\t\\r\\n42995\\t2026-01-06 09:19:13\\t\\r\\n42995\\t2026-01-06 09:19:15\\t\\r\\n42995\\t2026-01-06 09:19:18\\t\\r\\n43702\\t2026-01-06 09:16:23\\t\\r\\n43702\\t2026-01-06 09:16:26\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 14:50:00.055+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 09:15:00</FromDateTime>\n      <ToDateTime>2026-01-06 09:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
95	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:17</GetTransactionsLogResult><strDataList>10\\t2026-01-06 09:24:58\\t\\r\\n1241012\\t2026-01-06 09:21:19\\t\\r\\n1251093\\t2026-01-06 09:21:15\\t\\r\\n1251094\\t2026-01-06 09:20:41\\t\\r\\n1251165\\t2026-01-06 09:24:31\\t\\r\\n1251211\\t2026-01-06 09:24:03\\t\\r\\n1251424\\t2026-01-06 09:21:04\\t\\r\\n43515\\t2026-01-06 09:23:33\\t\\r\\n43515\\t2026-01-06 09:23:36\\t\\r\\n44414\\t2026-01-06 09:23:56\\t\\r\\n44414\\t2026-01-06 09:23:59\\t\\r\\n44612\\t2026-01-06 09:22:57\\t\\r\\n44612\\t2026-01-06 09:22:59\\t\\r\\n44760\\t2026-01-06 09:20:21\\t\\r\\n44781\\t2026-01-06 09:24:09\\t\\r\\n44781\\t2026-01-06 09:24:12\\t\\r\\n44809\\t2026-01-06 09:24:53\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 14:55:00.067+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 09:20:00</FromDateTime>\n      <ToDateTime>2026-01-06 09:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
100	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:12</GetTransactionsLogResult><strDataList>1241011\\t2026-01-06 09:48:48\\t\\r\\n1241011\\t2026-01-06 09:48:51\\t\\r\\n1251270\\t2026-01-06 09:49:16\\t\\r\\n18\\t2026-01-06 09:45:18\\t\\r\\n3725\\t2026-01-06 09:46:39\\t\\r\\n3725\\t2026-01-06 09:46:41\\t\\r\\n42904\\t2026-01-06 09:46:18\\t\\r\\n42904\\t2026-01-06 09:46:20\\t\\r\\n43340\\t2026-01-06 09:49:32\\t\\r\\n44192\\t2026-01-06 09:45:07\\t\\r\\n44192\\t2026-01-06 09:45:09\\t\\r\\n44423\\t2026-01-06 09:48:02\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 15:20:00.071+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 09:45:00</FromDateTime>\n      <ToDateTime>2026-01-06 09:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
96	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:18</GetTransactionsLogResult><strDataList>10\\t2026-01-06 09:25:01\\t\\r\\n1251243\\t2026-01-06 09:27:57\\t\\r\\n1251436\\t2026-01-06 09:29:28\\t\\r\\n1251451\\t2026-01-06 09:29:23\\t\\r\\n1261004\\t2026-01-06 09:29:17\\t\\r\\n16\\t2026-01-06 09:26:12\\t\\r\\n2358\\t2026-01-06 09:29:58\\t\\r\\n312\\t2026-01-06 09:26:20\\t\\r\\n42753\\t2026-01-06 09:26:30\\t\\r\\n43732\\t2026-01-06 09:29:49\\t\\r\\n43732\\t2026-01-06 09:29:52\\t\\r\\n43858\\t2026-01-06 09:26:36\\t\\r\\n43858\\t2026-01-06 09:26:38\\t\\r\\n43923\\t2026-01-06 09:26:51\\t\\r\\n44014\\t2026-01-06 09:25:08\\t\\r\\n44130\\t2026-01-06 09:28:47\\t\\r\\n44448\\t2026-01-06 09:29:10\\t\\r\\n44483\\t2026-01-06 09:27:51\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></so	2026-01-06 15:00:00.063+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 09:25:00</FromDateTime>\n      <ToDateTime>2026-01-06 09:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
97	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:19</GetTransactionsLogResult><strDataList>1251060\\t2026-01-06 09:32:43\\t\\r\\n1251254\\t2026-01-06 09:30:47\\t\\r\\n1251320\\t2026-01-06 09:34:11\\t\\r\\n1251366\\t2026-01-06 09:31:09\\t\\r\\n2358\\t2026-01-06 09:30:02\\t\\r\\n3491\\t2026-01-06 09:32:22\\t\\r\\n41433\\t2026-01-06 09:33:28\\t\\r\\n43825\\t2026-01-06 09:34:19\\t\\r\\n43825\\t2026-01-06 09:34:25\\t\\r\\n44057\\t2026-01-06 09:33:46\\t\\r\\n44057\\t2026-01-06 09:33:49\\t\\r\\n44710\\t2026-01-06 09:30:57\\t\\r\\n44727\\t2026-01-06 09:30:53\\t\\r\\n44733\\t2026-01-06 09:32:56\\t\\r\\n44824\\t2026-01-06 09:31:03\\t\\r\\n44851\\t2026-01-06 09:34:51\\t\\r\\n511\\t2026-01-06 09:34:36\\t\\r\\n511\\t2026-01-06 09:34:39\\t\\r\\n511\\t2026-01-06 09:34:43\\t\\r\\n</strDataList></GetTransac	2026-01-06 15:05:00.079+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 09:30:00</FromDateTime>\n      <ToDateTime>2026-01-06 09:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
98	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:18</GetTransactionsLogResult><strDataList>1251274\\t2026-01-06 09:39:08\\t\\r\\n1251297\\t2026-01-06 09:35:13\\t\\r\\n1251297\\t2026-01-06 09:35:15\\t\\r\\n3752\\t2026-01-06 09:39:17\\t\\r\\n41891\\t2026-01-06 09:38:04\\t\\r\\n42539\\t2026-01-06 09:38:32\\t\\r\\n43105\\t2026-01-06 09:36:27\\t\\r\\n43105\\t2026-01-06 09:36:29\\t\\r\\n44462\\t2026-01-06 09:39:34\\t\\r\\n44477\\t2026-01-06 09:35:32\\t\\r\\n44477\\t2026-01-06 09:35:35\\t\\r\\n44516\\t2026-01-06 09:36:56\\t\\r\\n44516\\t2026-01-06 09:36:59\\t\\r\\n44655\\t2026-01-06 09:36:51\\t\\r\\n44655\\t2026-01-06 09:36:54\\t\\r\\n44736\\t2026-01-06 09:39:13\\t\\r\\n44829\\t2026-01-06 09:39:23\\t\\r\\n44911\\t2026-01-06 09:37:09\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Bod	2026-01-06 15:10:00.067+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 09:35:00</FromDateTime>\n      <ToDateTime>2026-01-06 09:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
99	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:18</GetTransactionsLogResult><strDataList>1251177\\t2026-01-06 09:40:52\\t\\r\\n1251177\\t2026-01-06 09:40:55\\t\\r\\n1251210\\t2026-01-06 09:40:10\\t\\r\\n1251210\\t2026-01-06 09:40:12\\t\\r\\n1251399\\t2026-01-06 09:40:23\\t\\r\\n1251417\\t2026-01-06 09:44:22\\t\\r\\n1251417\\t2026-01-06 09:44:25\\t\\r\\n18\\t2026-01-06 09:44:48\\t\\r\\n18\\t2026-01-06 09:44:51\\t\\r\\n41818\\t2026-01-06 09:40:36\\t\\r\\n41818\\t2026-01-06 09:40:39\\t\\r\\n43059\\t2026-01-06 09:44:55\\t\\r\\n43059\\t2026-01-06 09:44:58\\t\\r\\n44424\\t2026-01-06 09:43:16\\t\\r\\n44424\\t2026-01-06 09:43:19\\t\\r\\n44500\\t2026-01-06 09:40:17\\t\\r\\n44859\\t2026-01-06 09:44:30\\t\\r\\n44859\\t2026-01-06 09:44:33\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:	2026-01-06 15:15:00.063+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 09:40:00</FromDateTime>\n      <ToDateTime>2026-01-06 09:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
107	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 15:55:00.067+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 10:20:00</FromDateTime>\n      <ToDateTime>2026-01-06 10:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
101	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:6</GetTransactionsLogResult><strDataList>1251367\\t2026-01-06 09:53:52\\t\\r\\n1251414\\t2026-01-06 09:53:47\\t\\r\\n42661\\t2026-01-06 09:53:32\\t\\r\\n42661\\t2026-01-06 09:53:34\\t\\r\\n43692\\t2026-01-06 09:53:10\\t\\r\\n43692\\t2026-01-06 09:53:13\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 15:25:00.07+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 09:50:00</FromDateTime>\n      <ToDateTime>2026-01-06 09:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
102	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 15:30:00.065+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 09:55:00</FromDateTime>\n      <ToDateTime>2026-01-06 10:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
103	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:7</GetTransactionsLogResult><strDataList>44167\\t2026-01-06 10:05:00\\t\\r\\n44472\\t2026-01-06 10:02:17\\t\\r\\n44472\\t2026-01-06 10:02:19\\t\\r\\n44539\\t2026-01-06 10:03:12\\t\\r\\n44828\\t2026-01-06 10:00:18\\t\\r\\n44828\\t2026-01-06 10:00:20\\t\\r\\n44846\\t2026-01-06 10:04:51\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 15:35:00.069+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 10:00:00</FromDateTime>\n      <ToDateTime>2026-01-06 10:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
104	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>1251411\\t2026-01-06 10:06:24\\t\\r\\n44167\\t2026-01-06 10:05:00\\t\\r\\n44167\\t2026-01-06 10:05:03\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 15:40:00.057+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 10:05:00</FromDateTime>\n      <ToDateTime>2026-01-06 10:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
105	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:8</GetTransactionsLogResult><strDataList>3801\\t2026-01-06 10:12:13\\t\\r\\n43036\\t2026-01-06 10:10:44\\t\\r\\n43068\\t2026-01-06 10:10:13\\t\\r\\n43126\\t2026-01-06 10:13:59\\t\\r\\n43126\\t2026-01-06 10:14:01\\t\\r\\n44731\\t2026-01-06 10:12:21\\t\\r\\n44731\\t2026-01-06 10:12:24\\t\\r\\n702\\t2026-01-06 10:14:26\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 15:45:00.083+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 10:10:00</FromDateTime>\n      <ToDateTime>2026-01-06 10:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
106	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 15:50:00.058+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 10:15:00</FromDateTime>\n      <ToDateTime>2026-01-06 10:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
109	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:1</GetTransactionsLogResult><strDataList>44491\\t2026-01-06 10:33:52\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 16:05:00.068+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 10:30:00</FromDateTime>\n      <ToDateTime>2026-01-06 10:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
110	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 16:10:00.085+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 10:35:00</FromDateTime>\n      <ToDateTime>2026-01-06 10:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
111	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:11</GetTransactionsLogResult><strDataList>3459\\t2026-01-06 10:58:26\\t\\r\\n3459\\t2026-01-06 10:58:30\\t\\r\\n43285\\t2026-01-06 10:52:00\\t\\r\\n43285\\t2026-01-06 10:52:03\\t\\r\\n44514\\t2026-01-06 10:44:43\\t\\r\\n44514\\t2026-01-06 10:44:46\\t\\r\\n44861\\t2026-01-06 10:53:22\\t\\r\\n44861\\t2026-01-06 10:53:26\\t\\r\\n44931\\t2026-01-06 11:01:04\\t\\r\\n44931\\t2026-01-06 11:01:06\\t\\r\\n44931\\t2026-01-06 11:01:08\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 17:20:00.084+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 10:40:00</FromDateTime>\n      <ToDateTime>2026-01-06 11:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
112	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 17:25:00.103+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 11:50:00</FromDateTime>\n      <ToDateTime>2026-01-06 11:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
113	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 17:30:00.077+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 11:55:00</FromDateTime>\n      <ToDateTime>2026-01-06 12:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
114	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 17:35:00.076+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 12:00:00</FromDateTime>\n      <ToDateTime>2026-01-06 12:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
115	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:1</GetTransactionsLogResult><strDataList>1251218\\t2026-01-06 12:08:00\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 17:40:00.068+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 12:05:00</FromDateTime>\n      <ToDateTime>2026-01-06 12:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
116	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 17:45:00.072+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 12:10:00</FromDateTime>\n      <ToDateTime>2026-01-06 12:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
117	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 17:50:00.079+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 12:15:00</FromDateTime>\n      <ToDateTime>2026-01-06 12:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
118	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 17:53:21.963+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 12:20:00</FromDateTime>\n      <ToDateTime>2026-01-06 12:23:21</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
119	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-06 17:55:00.06+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 12:23:21</FromDateTime>\n      <ToDateTime>2026-01-06 12:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
120	BRM9203460596	BlockUnblockUser	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><BlockUnblockUserResponse xmlns=\\"http://tempuri.org/\\"><BlockUnblockUserResult>success</BlockUnblockUserResult><CommandId>1296175</CommandId></BlockUnblockUserResponse></soap:Body></soap:Envelope>"	2026-01-07 11:02:26.092+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <BlockUnblockUser xmlns="http://tempuri.org/">\n      <APIKey></APIKey>\n      <EmployeeCode>1251243</EmployeeCode>\n      <EmployeeName>undefined</EmployeeName>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <IsBlock>true</IsBlock>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <CommandId>1767763946</CommandId>\n    </BlockUnblockUser>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
128	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 11:30:00.073+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 05:55:00</FromDateTime>\n      <ToDateTime>2026-01-07 06:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
121	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:364</GetTransactionsLogResult><strDataList>10\\t2026-01-06 18:05:32\\t\\r\\n10\\t2026-01-06 18:05:35\\t\\r\\n110\\t2026-01-06 17:26:12\\t\\r\\n110\\t2026-01-06 17:26:15\\t\\r\\n1241011\\t2026-01-06 18:50:45\\t\\r\\n1241011\\t2026-01-06 18:50:55\\t\\r\\n1241012\\t2026-01-06 18:33:54\\t\\r\\n1241015\\t2026-01-06 17:30:42\\t\\r\\n1241015\\t2026-01-06 17:30:45\\t\\r\\n1241016\\t2026-01-06 18:05:40\\t\\r\\n1241016\\t2026-01-06 18:05:43\\t\\r\\n1251027\\t2026-01-06 18:00:05\\t\\r\\n1251033\\t2026-01-06 18:02:57\\t\\r\\n1251056\\t2026-01-06 18:02:32\\t\\r\\n1251060\\t2026-01-06 19:03:14\\t\\r\\n1251060\\t2026-01-06 19:03:17\\t\\r\\n1251093\\t2026-01-06 18:04:20\\t\\r\\n1251094\\t2026-01-06 18:04:14\\t\\r\\n1251103\\t2026-01-06 18:04:54\\t\\r\\n12511	2026-01-07 11:05:00.163+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-06 12:25:00</FromDateTime>\n      <ToDateTime>2026-01-07 05:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
122	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 11:10:00.115+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 05:35:00</FromDateTime>\n      <ToDateTime>2026-01-07 05:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
123	BRM9203460596	BlockUnblockUser	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><BlockUnblockUserResponse xmlns=\\"http://tempuri.org/\\"><BlockUnblockUserResult>success</BlockUnblockUserResult><CommandId>1296177</CommandId></BlockUnblockUserResponse></soap:Body></soap:Envelope>"	2026-01-07 11:13:36.44+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <BlockUnblockUser xmlns="http://tempuri.org/">\n      <APIKey></APIKey>\n      <EmployeeCode>1251243</EmployeeCode>\n      <EmployeeName>undefined</EmployeeName>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <IsBlock>false</IsBlock>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <CommandId>1767764616</CommandId>\n    </BlockUnblockUser>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
124	BRM9203460596	BlockUnblockUser	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><BlockUnblockUserResponse xmlns=\\"http://tempuri.org/\\"><BlockUnblockUserResult>success</BlockUnblockUserResult><CommandId>1296178</CommandId></BlockUnblockUserResponse></soap:Body></soap:Envelope>"	2026-01-07 11:14:16.605+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <BlockUnblockUser xmlns="http://tempuri.org/">\n      <APIKey></APIKey>\n      <EmployeeCode>1251243</EmployeeCode>\n      <EmployeeName>undefined</EmployeeName>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <IsBlock>false</IsBlock>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <CommandId>1767764656</CommandId>\n    </BlockUnblockUser>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
125	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 11:15:00.117+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 05:40:00</FromDateTime>\n      <ToDateTime>2026-01-07 05:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
126	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 11:20:00.066+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 05:45:00</FromDateTime>\n      <ToDateTime>2026-01-07 05:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
129	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>44999\\t2026-01-07 06:01:42\\t\\r\\n44999\\t2026-01-07 06:01:44\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 11:35:00.092+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 06:00:00</FromDateTime>\n      <ToDateTime>2026-01-07 06:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
130	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>1251219\\t2026-01-07 06:05:25\\t\\r\\n1251219\\t2026-01-07 06:05:29\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 11:40:00.073+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 06:05:00</FromDateTime>\n      <ToDateTime>2026-01-07 06:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
131	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 11:45:00.071+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 06:10:00</FromDateTime>\n      <ToDateTime>2026-01-07 06:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
132	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 11:50:00.076+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 06:15:00</FromDateTime>\n      <ToDateTime>2026-01-07 06:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
133	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 11:55:00.066+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 06:20:00</FromDateTime>\n      <ToDateTime>2026-01-07 06:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
134	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 12:00:00.093+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 06:25:00</FromDateTime>\n      <ToDateTime>2026-01-07 06:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
135	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 12:05:00.078+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 06:30:00</FromDateTime>\n      <ToDateTime>2026-01-07 06:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
136	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 12:10:00.104+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 06:35:00</FromDateTime>\n      <ToDateTime>2026-01-07 06:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
137	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 12:14:46.22+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 06:40:00</FromDateTime>\n      <ToDateTime>2026-01-07 06:44:46</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
138	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 12:15:00.074+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 06:44:46</FromDateTime>\n      <ToDateTime>2026-01-07 06:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
139	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 12:20:00.084+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 06:45:00</FromDateTime>\n      <ToDateTime>2026-01-07 06:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
140	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>44574\\t2026-01-07 06:52:00\\t\\r\\n44574\\t2026-01-07 06:52:03\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 12:25:00.104+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 06:50:00</FromDateTime>\n      <ToDateTime>2026-01-07 06:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
141	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>43716\\t2026-01-07 06:59:17\\t\\r\\n43716\\t2026-01-07 06:59:19\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 12:30:00.133+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 06:55:00</FromDateTime>\n      <ToDateTime>2026-01-07 07:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
142	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:11</GetTransactionsLogResult><strDataList>44634\\t2026-01-07 07:01:20\\t\\r\\n44634\\t2026-01-07 07:01:23\\t\\r\\n44634\\t2026-01-07 07:01:26\\t\\r\\n44677\\t2026-01-07 07:00:27\\t\\r\\n44677\\t2026-01-07 07:00:29\\t\\r\\n44965\\t2026-01-07 07:01:52\\t\\r\\n44965\\t2026-01-07 07:03:49\\t\\r\\n44965\\t2026-01-07 07:03:53\\t\\r\\n1251350\\t2026-01-07 07:01:31\\t\\r\\n1251350\\t2026-01-07 07:01:34\\t\\r\\n1251350\\t2026-01-07 07:01:36\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 12:35:00.082+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 07:00:00</FromDateTime>\n      <ToDateTime>2026-01-07 07:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
143	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 12:40:00.061+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 07:05:00</FromDateTime>\n      <ToDateTime>2026-01-07 07:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
144	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 12:45:00.07+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 07:10:00</FromDateTime>\n      <ToDateTime>2026-01-07 07:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
145	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 12:50:00.085+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 07:15:00</FromDateTime>\n      <ToDateTime>2026-01-07 07:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
146	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 12:55:00.105+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 07:20:00</FromDateTime>\n      <ToDateTime>2026-01-07 07:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
147	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 13:00:00.091+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 07:25:00</FromDateTime>\n      <ToDateTime>2026-01-07 07:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
148	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>42055\\t2026-01-07 07:33:51\\t\\r\\n42055\\t2026-01-07 07:33:54\\t\\r\\n42055\\t2026-01-07 07:33:56\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 13:05:00.076+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 07:30:00</FromDateTime>\n      <ToDateTime>2026-01-07 07:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
149	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 13:10:00.069+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 07:35:00</FromDateTime>\n      <ToDateTime>2026-01-07 07:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
150	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 13:15:00.083+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 07:40:00</FromDateTime>\n      <ToDateTime>2026-01-07 07:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
151	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 13:20:00.078+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 07:45:00</FromDateTime>\n      <ToDateTime>2026-01-07 07:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
152	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 13:25:00.067+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 07:50:00</FromDateTime>\n      <ToDateTime>2026-01-07 07:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
153	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>44354\\t2026-01-07 07:59:16\\t\\r\\n44354\\t2026-01-07 07:59:18\\t\\r\\n570\\t2026-01-07 07:58:32\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 13:30:00.071+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 07:55:00</FromDateTime>\n      <ToDateTime>2026-01-07 08:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
154	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 13:35:00.101+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 08:00:00</FromDateTime>\n      <ToDateTime>2026-01-07 08:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
155	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>44269\\t2026-01-07 08:07:33\\t\\r\\n44269\\t2026-01-07 08:07:35\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 13:40:00.092+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 08:05:00</FromDateTime>\n      <ToDateTime>2026-01-07 08:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
156	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:7</GetTransactionsLogResult><strDataList>283\\t2026-01-07 08:13:42\\t\\r\\n283\\t2026-01-07 08:13:44\\t\\r\\n283\\t2026-01-07 08:13:47\\t\\r\\n283\\t2026-01-07 08:13:50\\t\\r\\n283\\t2026-01-07 08:13:52\\t\\r\\n283\\t2026-01-07 08:13:54\\t\\r\\n283\\t2026-01-07 08:13:57\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 13:45:00.107+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 08:10:00</FromDateTime>\n      <ToDateTime>2026-01-07 08:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
157	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>44888\\t2026-01-07 08:16:53\\t\\r\\n44888\\t2026-01-07 08:16:55\\t\\r\\n44888\\t2026-01-07 08:16:59\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 13:50:00.076+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 08:15:00</FromDateTime>\n      <ToDateTime>2026-01-07 08:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
158	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:11</GetTransactionsLogResult><strDataList>43489\\t2026-01-07 08:23:15\\t\\r\\n43489\\t2026-01-07 08:23:17\\t\\r\\n44350\\t2026-01-07 08:24:57\\t\\r\\n44350\\t2026-01-07 08:25:00\\t\\r\\n1241016\\t2026-01-07 08:23:40\\t\\r\\n1241016\\t2026-01-07 08:23:42\\t\\r\\n1251395\\t2026-01-07 08:21:18\\t\\r\\n1251395\\t2026-01-07 08:21:21\\t\\r\\n1251463\\t2026-01-07 08:21:26\\t\\r\\n1251463\\t2026-01-07 08:21:29\\t\\r\\n1251463\\t2026-01-07 08:21:31\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 13:55:00.068+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 08:20:00</FromDateTime>\n      <ToDateTime>2026-01-07 08:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
159	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:7</GetTransactionsLogResult><strDataList>1241015\\t2026-01-07 08:26:37\\t\\r\\n1241015\\t2026-01-07 08:26:40\\t\\r\\n44348\\t2026-01-07 08:29:27\\t\\r\\n44348\\t2026-01-07 08:29:30\\t\\r\\n44350\\t2026-01-07 08:25:00\\t\\r\\n44966\\t2026-01-07 08:28:28\\t\\r\\n44966\\t2026-01-07 08:28:32\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 14:00:00.077+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 08:25:00</FromDateTime>\n      <ToDateTime>2026-01-07 08:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
160	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:4</GetTransactionsLogResult><strDataList>43747\\t2026-01-07 08:34:41\\t\\r\\n43747\\t2026-01-07 08:34:43\\t\\r\\n44849\\t2026-01-07 08:31:25\\t\\r\\n44849\\t2026-01-07 08:31:32\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 14:05:00.073+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 08:30:00</FromDateTime>\n      <ToDateTime>2026-01-07 08:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
161	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>43790\\t2026-01-07 08:36:42\\t\\r\\n43790\\t2026-01-07 08:36:45\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 14:10:00.066+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 08:35:00</FromDateTime>\n      <ToDateTime>2026-01-07 08:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
162	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:15</GetTransactionsLogResult><strDataList>1251218\\t2026-01-07 08:43:55\\t\\r\\n1251437\\t2026-01-07 08:44:41\\t\\r\\n1251437\\t2026-01-07 08:44:43\\t\\r\\n33039\\t2026-01-07 08:42:46\\t\\r\\n33039\\t2026-01-07 08:42:48\\t\\r\\n3482\\t2026-01-07 08:44:24\\t\\r\\n3482\\t2026-01-07 08:44:27\\t\\r\\n41653\\t2026-01-07 08:44:31\\t\\r\\n43721\\t2026-01-07 08:42:15\\t\\r\\n43721\\t2026-01-07 08:42:19\\t\\r\\n44961\\t2026-01-07 08:41:47\\t\\r\\n44961\\t2026-01-07 08:41:50\\t\\r\\n961\\t2026-01-07 08:43:16\\t\\r\\n961\\t2026-01-07 08:43:18\\t\\r\\n961\\t2026-01-07 08:43:20\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 14:15:00.074+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 08:40:00</FromDateTime>\n      <ToDateTime>2026-01-07 08:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
163	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:20</GetTransactionsLogResult><strDataList>110\\t2026-01-07 08:49:39\\t\\r\\n110\\t2026-01-07 08:49:42\\t\\r\\n1252013\\t2026-01-07 08:46:10\\t\\r\\n1252013\\t2026-01-07 08:46:14\\t\\r\\n1252017\\t2026-01-07 08:47:12\\t\\r\\n1252017\\t2026-01-07 08:47:14\\t\\r\\n33041\\t2026-01-07 08:49:13\\t\\r\\n33041\\t2026-01-07 08:49:16\\t\\r\\n3430\\t2026-01-07 08:49:35\\t\\r\\n42132\\t2026-01-07 08:47:06\\t\\r\\n43874\\t2026-01-07 08:48:46\\t\\r\\n43874\\t2026-01-07 08:49:03\\t\\r\\n44355\\t2026-01-07 08:48:22\\t\\r\\n44355\\t2026-01-07 08:48:29\\t\\r\\n44446\\t2026-01-07 08:46:59\\t\\r\\n44446\\t2026-01-07 08:47:02\\t\\r\\n44548\\t2026-01-07 08:46:30\\t\\r\\n44548\\t2026-01-07 08:46:38\\t\\r\\n44584\\t2026-01-07 08:46:21\\t\\r\\n44584\\t2026-01-07 08:46	2026-01-07 14:20:00.073+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 08:45:00</FromDateTime>\n      <ToDateTime>2026-01-07 08:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
164	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:21</GetTransactionsLogResult><strDataList>1251027\\t2026-01-07 08:51:56\\t\\r\\n1251027\\t2026-01-07 08:51:58\\t\\r\\n33040\\t2026-01-07 08:54:59\\t\\r\\n33042\\t2026-01-07 08:54:44\\t\\r\\n33042\\t2026-01-07 08:54:46\\t\\r\\n42054\\t2026-01-07 08:54:51\\t\\r\\n43277\\t2026-01-07 08:51:25\\t\\r\\n43352\\t2026-01-07 08:54:04\\t\\r\\n43352\\t2026-01-07 08:54:06\\t\\r\\n44261\\t2026-01-07 08:53:50\\t\\r\\n44261\\t2026-01-07 08:53:53\\t\\r\\n44323\\t2026-01-07 08:51:18\\t\\r\\n44323\\t2026-01-07 08:51:20\\t\\r\\n44938\\t2026-01-07 08:51:47\\t\\r\\n44938\\t2026-01-07 08:51:49\\t\\r\\n44967\\t2026-01-07 08:54:19\\t\\r\\n44967\\t2026-01-07 08:54:21\\t\\r\\n550\\t2026-01-07 08:52:53\\t\\r\\n550\\t2026-01-07 08:52:56\\t\\r\\n597\\t2026-01-07 08:54:30\\t	2026-01-07 14:25:00.068+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 08:50:00</FromDateTime>\n      <ToDateTime>2026-01-07 08:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
165	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:38</GetTransactionsLogResult><strDataList>1251116\\t2026-01-07 08:58:27\\t\\r\\n1251116\\t2026-01-07 08:58:30\\t\\r\\n1251227\\t2026-01-07 09:00:00\\t\\r\\n1251385\\t2026-01-07 08:55:30\\t\\r\\n1251385\\t2026-01-07 08:55:32\\t\\r\\n1251438\\t2026-01-07 08:55:36\\t\\r\\n1252003\\t2026-01-07 08:58:46\\t\\r\\n1252003\\t2026-01-07 08:58:49\\t\\r\\n1252019\\t2026-01-07 08:59:53\\t\\r\\n1252030\\t2026-01-07 08:55:50\\t\\r\\n1252031\\t2026-01-07 08:58:55\\t\\r\\n1252031\\t2026-01-07 08:58:58\\t\\r\\n234\\t2026-01-07 08:59:31\\t\\r\\n234\\t2026-01-07 08:59:34\\t\\r\\n32978\\t2026-01-07 08:58:01\\t\\r\\n33035\\t2026-01-07 08:56:18\\t\\r\\n33035\\t2026-01-07 08:56:21\\t\\r\\n33038\\t2026-01-07 08:57:50\\t\\r\\n33038\\t2026-01-07 08:57:53\\t\\r\\n33040\\	2026-01-07 14:30:00.079+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 08:55:00</FromDateTime>\n      <ToDateTime>2026-01-07 09:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
166	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:35</GetTransactionsLogResult><strDataList>1251033\\t2026-01-07 09:02:55\\t\\r\\n1251033\\t2026-01-07 09:03:02\\t\\r\\n1251056\\t2026-01-07 09:00:32\\t\\r\\n1251056\\t2026-01-07 09:00:41\\t\\r\\n1251200\\t2026-01-07 09:01:52\\t\\r\\n1251200\\t2026-01-07 09:01:55\\t\\r\\n1251223\\t2026-01-07 09:00:46\\t\\r\\n1251227\\t2026-01-07 09:00:00\\t\\r\\n1251317\\t2026-01-07 09:01:42\\t\\r\\n1251379\\t2026-01-07 09:01:29\\t\\r\\n1251420\\t2026-01-07 09:00:21\\t\\r\\n1251420\\t2026-01-07 09:00:23\\t\\r\\n1251465\\t2026-01-07 09:03:47\\t\\r\\n1251465\\t2026-01-07 09:03:50\\t\\r\\n32988\\t2026-01-07 09:03:14\\t\\r\\n32990\\t2026-01-07 09:00:06\\t\\r\\n32990\\t2026-01-07 09:00:09\\t\\r\\n3590\\t2026-01-07 09:01:35\\t\\r\\n41999\\t2026-01-07 09:01:04\\t\\r\\	2026-01-07 14:35:00.066+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 09:00:00</FromDateTime>\n      <ToDateTime>2026-01-07 09:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
167	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:16</GetTransactionsLogResult><strDataList>1251105\\t2026-01-07 09:07:17\\t\\r\\n1251105\\t2026-01-07 09:07:20\\t\\r\\n1251356\\t2026-01-07 09:06:06\\t\\r\\n1251356\\t2026-01-07 09:06:18\\t\\r\\n1251408\\t2026-01-07 09:05:23\\t\\r\\n1252006\\t2026-01-07 09:07:51\\t\\r\\n1252006\\t2026-01-07 09:07:54\\t\\r\\n1261008\\t2026-01-07 09:07:35\\t\\r\\n1261008\\t2026-01-07 09:07:37\\t\\r\\n33012\\t2026-01-07 09:05:04\\t\\r\\n43188\\t2026-01-07 09:06:51\\t\\r\\n43238\\t2026-01-07 09:06:59\\t\\r\\n44014\\t2026-01-07 09:08:50\\t\\r\\n44014\\t2026-01-07 09:08:54\\t\\r\\n969\\t2026-01-07 09:08:07\\t\\r\\n969\\t2026-01-07 09:08:10\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 14:40:00.067+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 09:05:00</FromDateTime>\n      <ToDateTime>2026-01-07 09:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
168	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:8</GetTransactionsLogResult><strDataList>1251060\\t2026-01-07 09:13:30\\t\\r\\n1251060\\t2026-01-07 09:13:33\\t\\r\\n43830\\t2026-01-07 09:10:18\\t\\r\\n43830\\t2026-01-07 09:10:26\\t\\r\\n44612\\t2026-01-07 09:13:05\\t\\r\\n44612\\t2026-01-07 09:13:07\\t\\r\\nTKCE0001\\t2026-01-07 09:12:07\\t\\r\\nTKCE0001\\t2026-01-07 09:12:10\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 14:45:00.065+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 09:10:00</FromDateTime>\n      <ToDateTime>2026-01-07 09:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
178	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:4</GetTransactionsLogResult><strDataList>42924\\t2026-01-07 10:02:14\\t\\r\\n42924\\t2026-01-07 10:02:16\\t\\r\\n44828\\t2026-01-07 10:00:17\\t\\r\\n44828\\t2026-01-07 10:00:20\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 15:35:00.069+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 10:00:00</FromDateTime>\n      <ToDateTime>2026-01-07 10:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
169	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:11</GetTransactionsLogResult><strDataList>1251165\\t2026-01-07 09:19:03\\t\\r\\n42995\\t2026-01-07 09:18:55\\t\\r\\n42995\\t2026-01-07 09:18:59\\t\\r\\n43521\\t2026-01-07 09:16:07\\t\\r\\n43521\\t2026-01-07 09:16:09\\t\\r\\n44202\\t2026-01-07 09:18:08\\t\\r\\n44414\\t2026-01-07 09:16:18\\t\\r\\n44414\\t2026-01-07 09:16:21\\t\\r\\n44462\\t2026-01-07 09:19:11\\t\\r\\n524\\t2026-01-07 09:16:00\\t\\r\\n524\\t2026-01-07 09:16:02\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 14:50:00.111+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 09:15:00</FromDateTime>\n      <ToDateTime>2026-01-07 09:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
170	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:21</GetTransactionsLogResult><strDataList>1241012\\t2026-01-07 09:22:00\\t\\r\\n1251210\\t2026-01-07 09:22:54\\t\\r\\n1251210\\t2026-01-07 09:22:57\\t\\r\\n1261004\\t2026-01-07 09:20:31\\t\\r\\n312\\t2026-01-07 09:20:10\\t\\r\\n41818\\t2026-01-07 09:23:18\\t\\r\\n41818\\t2026-01-07 09:23:21\\t\\r\\n42753\\t2026-01-07 09:20:24\\t\\r\\n43105\\t2026-01-07 09:22:23\\t\\r\\n43105\\t2026-01-07 09:22:26\\t\\r\\n43515\\t2026-01-07 09:22:47\\t\\r\\n43515\\t2026-01-07 09:22:49\\t\\r\\n43862\\t2026-01-07 09:24:01\\t\\r\\n43862\\t2026-01-07 09:24:05\\t\\r\\n44448\\t2026-01-07 09:24:24\\t\\r\\n44500\\t2026-01-07 09:23:37\\t\\r\\n44500\\t2026-01-07 09:23:45\\t\\r\\n44760\\t2026-01-07 09:23:13\\t\\r\\n44781\\t2026-01-07 09:23:03\\t\\r\\n44829\\t2026-01-07 09	2026-01-07 14:55:00.082+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 09:20:00</FromDateTime>\n      <ToDateTime>2026-01-07 09:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
171	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:14</GetTransactionsLogResult><strDataList>10\\t2026-01-07 09:28:26\\t\\r\\n10\\t2026-01-07 09:28:28\\t\\r\\n1251093\\t2026-01-07 09:29:54\\t\\r\\n1251093\\t2026-01-07 09:29:56\\t\\r\\n1251252\\t2026-01-07 09:25:57\\t\\r\\n42539\\t2026-01-07 09:29:30\\t\\r\\n43659\\t2026-01-07 09:29:37\\t\\r\\n43659\\t2026-01-07 09:29:39\\t\\r\\n43732\\t2026-01-07 09:27:27\\t\\r\\n43732\\t2026-01-07 09:27:29\\t\\r\\n43923\\t2026-01-07 09:29:59\\t\\r\\n44192\\t2026-01-07 09:27:16\\t\\r\\n44192\\t2026-01-07 09:27:18\\t\\r\\n44483\\t2026-01-07 09:29:42\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 15:00:00.076+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 09:25:00</FromDateTime>\n      <ToDateTime>2026-01-07 09:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
172	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:31</GetTransactionsLogResult><strDataList>1251094\\t2026-01-07 09:30:20\\t\\r\\n1251103\\t2026-01-07 09:30:57\\t\\r\\n1251243\\t2026-01-07 09:33:41\\t\\r\\n1251243\\t2026-01-07 09:33:43\\t\\r\\n1251254\\t2026-01-07 09:32:20\\t\\r\\n1251366\\t2026-01-07 09:32:26\\t\\r\\n1251391\\t2026-01-07 09:30:49\\t\\r\\n1251417\\t2026-01-07 09:31:57\\t\\r\\n1251417\\t2026-01-07 09:32:00\\t\\r\\n1251424\\t2026-01-07 09:31:32\\t\\r\\n1251436\\t2026-01-07 09:31:37\\t\\r\\n1251451\\t2026-01-07 09:31:17\\t\\r\\n2358\\t2026-01-07 09:32:07\\t\\r\\n3491\\t2026-01-07 09:34:46\\t\\r\\n41891\\t2026-01-07 09:34:16\\t\\r\\n43825\\t2026-01-07 09:34:09\\t\\r\\n43825\\t2026-01-07 09:34:11\\t\\r\\n43858\\t2026-01-07 09:33:11\\t\\r\\n43858\\t2026-01-07 09:33:14\\t\\r\\n4447	2026-01-07 15:05:00.074+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 09:30:00</FromDateTime>\n      <ToDateTime>2026-01-07 09:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
179	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:7</GetTransactionsLogResult><strDataList>1251471\\t2026-01-07 10:09:22\\t\\r\\n3801\\t2026-01-07 10:08:30\\t\\r\\n43068\\t2026-01-07 10:07:38\\t\\r\\n43692\\t2026-01-07 10:07:15\\t\\r\\n44167\\t2026-01-07 10:06:40\\t\\r\\n44846\\t2026-01-07 10:06:33\\t\\r\\n44846\\t2026-01-07 10:06:35\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 15:40:00.065+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 10:05:00</FromDateTime>\n      <ToDateTime>2026-01-07 10:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
173	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:14</GetTransactionsLogResult><strDataList>1251297\\t2026-01-07 09:39:19\\t\\r\\n1251297\\t2026-01-07 09:39:21\\t\\r\\n1251320\\t2026-01-07 09:38:40\\t\\r\\n1251320\\t2026-01-07 09:38:43\\t\\r\\n1251399\\t2026-01-07 09:35:02\\t\\r\\n3725\\t2026-01-07 09:35:19\\t\\r\\n3752\\t2026-01-07 09:39:32\\t\\r\\n3752\\t2026-01-07 09:39:35\\t\\r\\n41433\\t2026-01-07 09:36:01\\t\\r\\n41433\\t2026-01-07 09:36:03\\t\\r\\n44057\\t2026-01-07 09:36:31\\t\\r\\n44424\\t2026-01-07 09:39:06\\t\\r\\n44424\\t2026-01-07 09:39:09\\t\\r\\n44736\\t2026-01-07 09:39:26\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 15:10:00.076+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 09:35:00</FromDateTime>\n      <ToDateTime>2026-01-07 09:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
174	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:6</GetTransactionsLogResult><strDataList>1251274\\t2026-01-07 09:42:00\\t\\r\\n1251274\\t2026-01-07 09:42:05\\t\\r\\n18\\t2026-01-07 09:43:29\\t\\r\\n18\\t2026-01-07 09:43:31\\t\\r\\n44710\\t2026-01-07 09:43:18\\t\\r\\n44727\\t2026-01-07 09:43:08\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 15:15:00.061+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 09:40:00</FromDateTime>\n      <ToDateTime>2026-01-07 09:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
175	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:6</GetTransactionsLogResult><strDataList>1251177\\t2026-01-07 09:48:13\\t\\r\\n42904\\t2026-01-07 09:47:21\\t\\r\\n42904\\t2026-01-07 09:47:23\\t\\r\\n43059\\t2026-01-07 09:47:28\\t\\r\\n43059\\t2026-01-07 09:47:33\\t\\r\\n44423\\t2026-01-07 09:49:22\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 15:20:00.076+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 09:45:00</FromDateTime>\n      <ToDateTime>2026-01-07 09:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
176	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:6</GetTransactionsLogResult><strDataList>1241011\\t2026-01-07 09:51:45\\t\\r\\n1241011\\t2026-01-07 09:51:48\\t\\r\\n1241013\\t2026-01-07 09:51:54\\t\\r\\n1241013\\t2026-01-07 09:51:56\\t\\r\\n42661\\t2026-01-07 09:50:02\\t\\r\\n42661\\t2026-01-07 09:50:05\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 15:25:00.082+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 09:50:00</FromDateTime>\n      <ToDateTime>2026-01-07 09:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
177	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>43340\\t2026-01-07 09:58:30\\t\\r\\n44472\\t2026-01-07 09:59:21\\t\\r\\n44472\\t2026-01-07 09:59:26\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 15:30:00.075+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 09:55:00</FromDateTime>\n      <ToDateTime>2026-01-07 10:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
180	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:4</GetTransactionsLogResult><strDataList>1251270\\t2026-01-07 10:11:37\\t\\r\\n1251270\\t2026-01-07 10:11:45\\t\\r\\n43126\\t2026-01-07 10:12:18\\t\\r\\n43126\\t2026-01-07 10:12:21\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 15:45:00.053+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 10:10:00</FromDateTime>\n      <ToDateTime>2026-01-07 10:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
181	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:4</GetTransactionsLogResult><strDataList>1251035\\t2026-01-07 10:19:42\\t\\r\\n1251365\\t2026-01-07 10:16:06\\t\\r\\n1251367\\t2026-01-07 10:17:15\\t\\r\\n43126\\t2026-01-07 10:15:38\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 15:50:00.06+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 10:15:00</FromDateTime>\n      <ToDateTime>2026-01-07 10:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
182	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>1251411\\t2026-01-07 10:21:23\\t\\r\\n702\\t2026-01-07 10:23:12\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 15:55:00.072+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 10:20:00</FromDateTime>\n      <ToDateTime>2026-01-07 10:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
183	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:1</GetTransactionsLogResult><strDataList>44731\\t2026-01-07 10:29:05\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 16:00:00.076+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 10:25:00</FromDateTime>\n      <ToDateTime>2026-01-07 10:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
184	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 16:05:00.071+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 10:30:00</FromDateTime>\n      <ToDateTime>2026-01-07 10:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
185	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>44491\\t2026-01-07 10:35:08\\t\\r\\n44491\\t2026-01-07 10:35:10\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 16:10:00.079+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 10:35:00</FromDateTime>\n      <ToDateTime>2026-01-07 10:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
186	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>44514\\t2026-01-07 10:43:21\\t\\r\\n44514\\t2026-01-07 10:43:24\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 16:15:00.079+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 10:40:00</FromDateTime>\n      <ToDateTime>2026-01-07 10:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
187	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>44931\\t2026-01-07 10:46:57\\t\\r\\n44931\\t2026-01-07 10:47:01\\t\\r\\n44931\\t2026-01-07 10:47:10\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 16:20:00.098+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 10:45:00</FromDateTime>\n      <ToDateTime>2026-01-07 10:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
188	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:4</GetTransactionsLogResult><strDataList>3459\\t2026-01-07 10:50:31\\t\\r\\n3459\\t2026-01-07 10:50:40\\t\\r\\n44861\\t2026-01-07 10:53:07\\t\\r\\n44861\\t2026-01-07 10:53:10\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 16:25:00.077+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 10:50:00</FromDateTime>\n      <ToDateTime>2026-01-07 10:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
189	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>1251243\\t2026-01-07 10:57:21\\t\\r\\n1251243\\t2026-01-07 10:57:23\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 16:30:00.077+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 10:55:00</FromDateTime>\n      <ToDateTime>2026-01-07 11:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
190	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:5</GetTransactionsLogResult><strDataList>1251243\\t2026-01-07 11:00:22\\t\\r\\n1251243\\t2026-01-07 11:02:55\\t\\r\\n1251243\\t2026-01-07 11:02:58\\t\\r\\n1251243\\t2026-01-07 11:03:35\\t\\r\\n1251243\\t2026-01-07 11:03:38\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 16:35:00.071+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 11:00:00</FromDateTime>\n      <ToDateTime>2026-01-07 11:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
191	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 16:40:00.099+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 11:05:00</FromDateTime>\n      <ToDateTime>2026-01-07 11:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
192	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:1</GetTransactionsLogResult><strDataList>1251243\\t2026-01-07 11:14:58\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 16:45:00.074+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 11:10:00</FromDateTime>\n      <ToDateTime>2026-01-07 11:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
193	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:1</GetTransactionsLogResult><strDataList>1251243\\t2026-01-07 11:15:01\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 16:50:00.103+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 11:15:00</FromDateTime>\n      <ToDateTime>2026-01-07 11:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
194	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:1</GetTransactionsLogResult><strDataList>1251427\\t2026-01-07 11:21:11\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 16:55:00.059+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 11:20:00</FromDateTime>\n      <ToDateTime>2026-01-07 11:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
195	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 17:00:00.073+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 11:25:00</FromDateTime>\n      <ToDateTime>2026-01-07 11:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
196	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 17:05:00.065+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 11:30:00</FromDateTime>\n      <ToDateTime>2026-01-07 11:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
197	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 17:10:00.065+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 11:35:00</FromDateTime>\n      <ToDateTime>2026-01-07 11:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
198	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 17:15:00.07+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 11:40:00</FromDateTime>\n      <ToDateTime>2026-01-07 11:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
199	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 17:20:00.078+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 11:45:00</FromDateTime>\n      <ToDateTime>2026-01-07 11:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
200	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 17:25:00.085+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 11:50:00</FromDateTime>\n      <ToDateTime>2026-01-07 11:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
201	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 17:30:00.078+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 11:55:00</FromDateTime>\n      <ToDateTime>2026-01-07 12:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
202	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 17:35:00.073+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 12:00:00</FromDateTime>\n      <ToDateTime>2026-01-07 12:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
203	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 17:40:00.077+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 12:05:00</FromDateTime>\n      <ToDateTime>2026-01-07 12:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
204	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 17:45:00.074+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 12:10:00</FromDateTime>\n      <ToDateTime>2026-01-07 12:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
205	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 17:50:00.073+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 12:15:00</FromDateTime>\n      <ToDateTime>2026-01-07 12:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
206	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 17:55:00.076+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 12:20:00</FromDateTime>\n      <ToDateTime>2026-01-07 12:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
207	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-07 18:00:00.074+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 12:25:00</FromDateTime>\n      <ToDateTime>2026-01-07 12:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
208	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:373</GetTransactionsLogResult><strDataList>10\\t2026-01-07 18:07:55\\t\\r\\n10\\t2026-01-07 18:07:57\\t\\r\\n110\\t2026-01-07 17:04:19\\t\\r\\n110\\t2026-01-07 17:04:21\\t\\r\\n1241011\\t2026-01-07 18:51:15\\t\\r\\n1241011\\t2026-01-07 18:51:17\\t\\r\\n1241012\\t2026-01-07 19:34:29\\t\\r\\n1241013\\t2026-01-07 18:08:18\\t\\r\\n1241013\\t2026-01-07 18:08:21\\t\\r\\n1241015\\t2026-01-07 17:31:52\\t\\r\\n1241015\\t2026-01-07 17:31:54\\t\\r\\n1241016\\t2026-01-07 17:25:29\\t\\r\\n1241016\\t2026-01-07 17:25:31\\t\\r\\n1251027\\t2026-01-07 18:00:07\\t\\r\\n1251033\\t2026-01-07 18:00:30\\t\\r\\n1251033\\t2026-01-07 18:00:33\\t\\r\\n1251035\\t2026-01-07 17:32:57\\t\\r\\n1251035\\t2026-01-07 17:33:25\\t\\r\\n1251056\\t2026-01-07 18:05:35\\t\\r\\n12510	2026-01-08 10:39:52.95+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-07 12:30:00</FromDateTime>\n      <ToDateTime>2026-01-08 05:09:52</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
209	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 10:40:00.07+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 05:09:52</FromDateTime>\n      <ToDateTime>2026-01-08 05:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
210	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 10:45:00.078+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 05:10:00</FromDateTime>\n      <ToDateTime>2026-01-08 05:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
211	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 10:50:00.069+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 05:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 05:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
212	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 10:55:00.072+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 05:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 05:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
213	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 11:00:00.068+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 05:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 05:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
214	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 11:05:00.07+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 05:30:00</FromDateTime>\n      <ToDateTime>2026-01-08 05:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
215	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 11:10:00.116+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 05:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 05:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
216	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 11:15:00.058+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 05:40:00</FromDateTime>\n      <ToDateTime>2026-01-08 05:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
217	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 11:20:00.115+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 05:45:00</FromDateTime>\n      <ToDateTime>2026-01-08 05:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
218	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 11:25:00.062+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 05:50:00</FromDateTime>\n      <ToDateTime>2026-01-08 05:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
219	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 11:30:00.094+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 05:55:00</FromDateTime>\n      <ToDateTime>2026-01-08 06:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
220	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:4</GetTransactionsLogResult><strDataList>44965\\t2026-01-08 06:02:58\\t\\r\\n44965\\t2026-01-08 06:03:03\\t\\r\\n44999\\t2026-01-08 06:01:00\\t\\r\\n44999\\t2026-01-08 06:01:03\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 11:35:00.073+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 06:00:00</FromDateTime>\n      <ToDateTime>2026-01-08 06:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
221	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>1251219\\t2026-01-08 06:06:20\\t\\r\\n1251219\\t2026-01-08 06:06:24\\t\\r\\n1251219\\t2026-01-08 06:06:26\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 11:40:00.091+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 06:05:00</FromDateTime>\n      <ToDateTime>2026-01-08 06:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
222	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 11:45:00.238+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 06:10:00</FromDateTime>\n      <ToDateTime>2026-01-08 06:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
223	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 11:50:00.059+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 06:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 06:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
224	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 11:55:00.078+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 06:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 06:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
225	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 12:00:00.062+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 06:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 06:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
226	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 12:05:00.153+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 06:30:00</FromDateTime>\n      <ToDateTime>2026-01-08 06:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
227	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 12:10:00.075+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 06:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 06:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
228	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 12:15:00.08+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 06:40:00</FromDateTime>\n      <ToDateTime>2026-01-08 06:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
229	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 12:20:00.061+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 06:45:00</FromDateTime>\n      <ToDateTime>2026-01-08 06:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
236	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 12:55:00.077+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 07:20:00</FromDateTime>\n      <ToDateTime>2026-01-08 07:25:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
230	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:6</GetTransactionsLogResult><strDataList>43829\\t2026-01-08 06:51:13\\t\\r\\n43829\\t2026-01-08 06:51:15\\t\\r\\n43829\\t2026-01-08 06:51:17\\t\\r\\n44634\\t2026-01-08 06:50:40\\t\\r\\n44634\\t2026-01-08 06:51:02\\t\\r\\n44634\\t2026-01-08 06:51:04\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 12:25:00.077+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 06:50:00</FromDateTime>\n      <ToDateTime>2026-01-08 06:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
231	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>44574\\t2026-01-08 06:59:52\\t\\r\\n44574\\t2026-01-08 06:59:54\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 12:30:00.073+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 06:55:00</FromDateTime>\n      <ToDateTime>2026-01-08 07:00:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
232	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:3</GetTransactionsLogResult><strDataList>43716\\t2026-01-08 07:03:01\\t\\r\\n43716\\t2026-01-08 07:03:03\\t\\r\\n43716\\t2026-01-08 07:03:05\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 12:35:00.073+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 07:00:00</FromDateTime>\n      <ToDateTime>2026-01-08 07:05:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
233	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 12:40:00.081+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 07:05:00</FromDateTime>\n      <ToDateTime>2026-01-08 07:10:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
234	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 12:45:00.071+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 07:10:00</FromDateTime>\n      <ToDateTime>2026-01-08 07:15:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
235	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 12:50:00.079+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 07:15:00</FromDateTime>\n      <ToDateTime>2026-01-08 07:20:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
237	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 13:00:00.216+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 07:25:00</FromDateTime>\n      <ToDateTime>2026-01-08 07:30:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
238	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult>Logs Count:2</GetTransactionsLogResult><strDataList>42055\\t2026-01-08 07:34:29\\t\\r\\n42055\\t2026-01-08 07:34:32\\t\\r\\n</strDataList></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 13:05:00.078+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 07:30:00</FromDateTime>\n      <ToDateTime>2026-01-08 07:35:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
239	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 13:10:00.103+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 07:35:00</FromDateTime>\n      <ToDateTime>2026-01-08 07:40:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
240	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 13:15:00.066+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 07:40:00</FromDateTime>\n      <ToDateTime>2026-01-08 07:45:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
241	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 13:20:00.079+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 07:45:00</FromDateTime>\n      <ToDateTime>2026-01-08 07:50:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
242	BRM9203460596	GetTransactionsLog	success	"<?xml version=\\"1.0\\" encoding=\\"utf-8\\"?><soap:Envelope xmlns:soap=\\"http://schemas.xmlsoap.org/soap/envelope/\\" xmlns:xsi=\\"http://www.w3.org/2001/XMLSchema-instance\\" xmlns:xsd=\\"http://www.w3.org/2001/XMLSchema\\"><soap:Body><GetTransactionsLogResponse xmlns=\\"http://tempuri.org/\\"><GetTransactionsLogResult /><strDataList /></GetTransactionsLogResponse></soap:Body></soap:Envelope>"	2026-01-08 13:25:00.056+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <GetTransactionsLog xmlns="http://tempuri.org/">\n      <FromDateTime>2026-01-08 07:50:00</FromDateTime>\n      <ToDateTime>2026-01-08 07:55:00</ToDateTime>\n      <SerialNumber>BRM9203460596</SerialNumber>\n      <UserName>web</UserName>\n      <UserPassword>Web@1234</UserPassword>\n      <strDataList></strDataList>\n    </GetTransactionsLog>\n  </soap:Body>\n</soap:Envelope>	http://14.139.238.133:92/iclock/WebAPIService.asmx
\.


--
-- TOC entry 5397 (class 0 OID 22285)
-- Dependencies: 238
-- Data for Name: diet_plan_details; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.diet_plan_details (id, diet_plan_id, food_id, custom_food_name, day_name, meal_time, quantity_amount, quantity_unit, instructions, sort_order) FROM stdin;
\.


--
-- TOC entry 5395 (class 0 OID 22264)
-- Dependencies: 236
-- Data for Name: diet_plans; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.diet_plans (id, name, creator_id, target_calories, description, status, priority, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 5401 (class 0 OID 22336)
-- Dependencies: 242
-- Data for Name: exercise_library; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.exercise_library (id, name, muscle_group, video_url, instructions, status, priority, created_at) FROM stdin;
1	Bench Press	Chest	\N	Lie on bench, lower bar to chest, press up	t	0	2025-12-27 13:26:10.47994+05:30
2	Squats	Legs	\N	Stand with feet shoulder-width, lower hips, stand up	t	0	2025-12-27 13:26:10.47994+05:30
3	Deadlift	Back	\N	Lift barbell from ground to hip level	t	0	2025-12-27 13:26:10.47994+05:30
4	Pull-ups	Back	\N	Hang from bar, pull body up until chin over bar	t	0	2025-12-27 13:26:10.47994+05:30
5	Shoulder Press	Shoulders	\N	Press dumbbells overhead from shoulder level	t	0	2025-12-27 13:26:10.47994+05:30
6	Bicep Curls	Biceps	\N	Curl dumbbells from thigh to shoulder	t	0	2025-12-27 13:26:10.47994+05:30
7	Tricep Dips	Triceps	\N	Lower and raise body using parallel bars	t	0	2025-12-27 13:26:10.47994+05:30
8	Plank	Core	\N	Hold body straight in push-up position	t	0	2025-12-27 13:26:10.47994+05:30
\.


--
-- TOC entry 5393 (class 0 OID 22249)
-- Dependencies: 234
-- Data for Name: food_library; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.food_library (id, name, base_quantity, base_unit, calories, protein_g, carbs_g, fats_g, is_vegetarian, status, priority, created_at) FROM stdin;
1	Paneer	100.00	g	265.00	18.30	1.20	20.80	t	t	0	2025-12-27 13:26:10.478452+05:30
2	Chicken Breast	100.00	g	165.00	31.00	0.00	3.60	f	t	0	2025-12-27 13:26:10.478452+05:30
3	Brown Rice	100.00	g	111.00	2.60	23.00	0.90	t	t	0	2025-12-27 13:26:10.478452+05:30
4	Egg (Whole)	100.00	g	155.00	13.00	1.10	11.00	t	t	0	2025-12-27 13:26:10.478452+05:30
5	Banana	100.00	g	89.00	1.10	22.80	0.30	t	t	0	2025-12-27 13:26:10.478452+05:30
6	Almonds	100.00	g	579.00	21.20	21.60	49.90	t	t	0	2025-12-27 13:26:10.478452+05:30
7	Sweet Potato	100.00	g	86.00	1.60	20.10	0.10	t	t	0	2025-12-27 13:26:10.478452+05:30
8	Oats	100.00	g	389.00	16.90	66.30	6.90	t	t	0	2025-12-27 13:26:10.478452+05:30
\.


--
-- TOC entry 5379 (class 0 OID 22061)
-- Dependencies: 220
-- Data for Name: gym_branches; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.gym_branches (id, name, code, address, phone, email, manager_name, status, priority, created_at, updated_at) FROM stdin;
1	Main Campus Gym	MAIN-GYM	University Main Campus, Building A	+91-1234567890	main@gym.edu	Rajesh Kumar	t	0	2025-12-27 13:26:10.215912+05:30	2025-12-27 13:26:10.215912+05:30
2	Hostel Gym	HOSTEL-GYM	Student Hostel Complex, Block B	+91-1234567891	hostel@gym.edu	Priya Sharma	t	0	2025-12-27 13:26:10.215912+05:30	2025-12-27 13:26:10.215912+05:30
3	Faculty Gym	FACULTY-GYM	Faculty Residential Area	+91-1234567892	faculty@gym.edu	Amit Patel	t	0	2025-12-27 13:26:10.215912+05:30	2025-12-27 13:26:10.215912+05:30
\.


--
-- TOC entry 5387 (class 0 OID 22167)
-- Dependencies: 228
-- Data for Name: invoices; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.invoices (id, invoice_number, user_id, subscription_id, subtotal, tax_amount, discount_amount, total_amount, paid_amount, status, generated_at, taxes) FROM stdin;
1	INV-20251229-0001	6	4	5000.00	0.00	1000.00	4000.00	4000.00	Paid	2025-12-29 18:23:45.072202+05:30	[]
2	INV-20251229-0002	7	5	1350.00	0.00	499.98	850.02	850.02	Paid	2025-12-29 18:26:47.190914+05:30	[]
3	INV-20251230-0001	9	6	5000.00	0.00	1000.00	4000.00	4000.00	Paid	2025-12-30 10:39:19.967757+05:30	[]
4	INV-20260102-0001	13	7	5000.00	0.00	1500.00	3500.00	3500.00	Paid	2026-01-02 14:56:12.131942+05:30	[]
\.


--
-- TOC entry 5399 (class 0 OID 22308)
-- Dependencies: 240
-- Data for Name: member_diet_assignments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.member_diet_assignments (id, user_id, diet_plan_id, assigned_by, start_date, end_date, is_active, created_at) FROM stdin;
\.


--
-- TOC entry 5407 (class 0 OID 22395)
-- Dependencies: 248
-- Data for Name: member_workout_assignments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.member_workout_assignments (id, user_id, workout_plan_id, assigned_by, start_date, end_date, is_active, created_at) FROM stdin;
\.


--
-- TOC entry 5383 (class 0 OID 22118)
-- Dependencies: 224
-- Data for Name: packages; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.packages (id, branch_id, name, duration_days, base_price, description, status, priority, created_at) FROM stdin;
2	1	Quarterly Premium	90	1350.00	Premium access with trainer support for 90 days	t	0	2025-12-27 13:26:10.476547+05:30
3	1	Annual Gold	365	5000.00	Complete access with diet and workout plans	t	0	2025-12-27 13:26:10.476547+05:30
5	2	Hostel Semester	180	1500.00	Full semester access for students	t	0	2025-12-27 13:26:10.476547+05:30
1	1	Monthly Basic	30	650.00	Basic gym access for 30 days	t	0	2025-12-27 13:26:10.476547+05:30
4	2	Hostel Monthly	30	300.00	Special student rate for hostel gym	t	0	2025-12-27 13:26:10.476547+05:30
6	3	Monthly Basic	30	5000.00	For Faculty gym	t	0	2026-01-02 14:54:57.58849+05:30
\.


--
-- TOC entry 5389 (class 0 OID 22197)
-- Dependencies: 230
-- Data for Name: payments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.payments (id, invoice_id, amount, method, transaction_ref, paid_at) FROM stdin;
1	1	4000.00	cash	\N	2025-12-29 18:23:45.072202+05:30
2	2	850.02	cash	\N	2025-12-29 18:26:47.190914+05:30
3	3	4000.00	cash	\N	2025-12-30 10:39:19.967757+05:30
4	4	3500.00	cash	\N	2026-01-02 14:56:12.131942+05:30
\.


--
-- TOC entry 5413 (class 0 OID 22536)
-- Dependencies: 254
-- Data for Name: permissions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.permissions (id, slug, resource, action, description, status, created_at, updated_at) FROM stdin;
3	biometric.read	biometric	read	View biometric devices and logs	t	2025-12-30 17:39:32.669385+05:30	2025-12-30 17:39:32.669385+05:30
4	biometric.create	biometric	create	Register biometric devices	t	2025-12-30 17:39:32.669385+05:30	2025-12-30 17:39:32.669385+05:30
6	report.read	report	read	View reports	t	2025-12-30 17:39:32.669385+05:30	2025-12-30 17:39:32.669385+05:30
7	branch.view	branch	view	View branch details	t	2025-12-30 17:39:32.669385+05:30	2025-12-30 17:39:32.669385+05:30
8	member.view	member	view	View members	t	2025-12-30 17:39:32.669385+05:30	2025-12-30 17:39:32.669385+05:30
17	package.create	package	create	Permission to create package	t	2025-12-30 17:47:56.793543+05:30	2025-12-30 17:47:56.793543+05:30
18	package.read	package	read	Permission to read package	t	2025-12-30 17:47:56.794066+05:30	2025-12-30 17:47:56.794066+05:30
19	package.update	package	update	Permission to update package	t	2025-12-30 17:47:56.794578+05:30	2025-12-30 17:47:56.794578+05:30
21	subscription.create	subscription	create	Permission to create subscription	t	2025-12-30 17:47:56.79567+05:30	2025-12-30 17:47:56.79567+05:30
5	biometric.block	biometric	block	Block/Unblock users	t	2025-12-30 17:39:32.669385+05:30	2025-12-30 17:39:32.669385+05:30
23	subscription.update	subscription	update	Permission to update subscription	t	2025-12-30 17:47:56.797124+05:30	2025-12-30 17:47:56.797124+05:30
30	biometric.manage	biometric	manage	Permission to manage biometric	t	2025-12-30 17:47:56.801765+05:30	2025-12-30 17:47:56.801765+05:30
116	invoice.create	invoice	create	Permission to create invoice	t	2025-12-30 18:21:44.456108+05:30	2025-12-30 18:21:44.456108+05:30
24	diet.create	diet	create	Permission to create diet	t	2025-12-30 17:47:56.797666+05:30	2025-12-30 17:47:56.797666+05:30
9	branch.create	branch	create	Permission to create branch	t	2025-12-30 17:47:56.780044+05:30	2025-12-30 17:47:56.780044+05:30
11	branch.update	branch	update	Permission to update branch	t	2025-12-30 17:47:56.789058+05:30	2025-12-30 17:47:56.789058+05:30
12	branch.delete	branch	delete	Permission to delete branch	t	2025-12-30 17:47:56.790199+05:30	2025-12-30 17:47:56.790199+05:30
26	diet.assign	diet	assign	Permission to assign diet	t	2025-12-30 17:47:56.799164+05:30	2025-12-30 17:47:56.799164+05:30
27	workout.create	workout	create	Permission to create workout	t	2025-12-30 17:47:56.799789+05:30	2025-12-30 17:47:56.799789+05:30
29	workout.assign	workout	assign	Permission to assign workout	t	2025-12-30 17:47:56.800869+05:30	2025-12-30 17:47:56.800869+05:30
14	member.read	member	read	Permission to read member	t	2025-12-30 17:47:56.791711+05:30	2025-12-30 17:47:56.791711+05:30
57	profile.read	profile	read	Permission to read profile	t	2025-12-30 18:18:44.364506+05:30	2025-12-30 18:18:44.364506+05:30
16	member.delete	member	delete	Permission to delete member	t	2025-12-30 17:47:56.792966+05:30	2025-12-30 17:47:56.792966+05:30
58	profile.update	profile	update	Permission to update profile	t	2025-12-30 18:18:44.367471+05:30	2025-12-30 18:18:44.367471+05:30
20	package.delete	package	delete	Permission to delete package	t	2025-12-30 17:47:56.795127+05:30	2025-12-30 17:47:56.795127+05:30
22	subscription.read	subscription	read	Permission to read subscription	t	2025-12-30 17:47:56.796523+05:30	2025-12-30 17:47:56.796523+05:30
115	invoice.read	invoice	read	Permission to read invoice	t	2025-12-30 18:21:44.454193+05:30	2025-12-30 18:21:44.454193+05:30
10	branch.read	branch	read	Permission to read branch	t	2025-12-30 17:47:56.787855+05:30	2025-12-30 17:47:56.787855+05:30
13	member.create	member	create	Permission to create member	t	2025-12-30 17:47:56.791021+05:30	2025-12-30 17:47:56.791021+05:30
25	diet.read	diet	read	Permission to read diet	t	2025-12-30 17:47:56.798325+05:30	2025-12-30 17:47:56.798325+05:30
28	workout.read	workout	read	Permission to read workout	t	2025-12-30 17:47:56.800346+05:30	2025-12-30 17:47:56.800346+05:30
353	employee.create	employee	create	Permission to create employee	t	2026-01-03 13:05:39.637251+05:30	2026-01-03 13:05:39.637251+05:30
354	employee.read	employee	read	Permission to read employee	t	2026-01-03 13:05:39.637959+05:30	2026-01-03 13:05:39.637959+05:30
355	employee.update	employee	update	Permission to update employee	t	2026-01-03 13:05:39.638549+05:30	2026-01-03 13:05:39.638549+05:30
356	employee.delete	employee	delete	Permission to delete employee	t	2026-01-03 13:05:39.63924+05:30	2026-01-03 13:05:39.63924+05:30
31	attendance.read	attendance	read	Permission to read attendance	t	2025-12-30 17:47:56.802618+05:30	2026-01-01 16:15:34.919401+05:30
1	data.access_all	data	bypass_ownership	Access data across all branches	t	2025-12-30 17:39:32.669385+05:30	2025-12-30 17:39:32.669385+05:30
358	shift.manage	shift	manage	Permission to manage shift	t	2026-01-03 13:05:39.640505+05:30	2026-01-03 13:05:39.640505+05:30
2	biometric.sync	biometric	sync	Sync biometric devices	t	2025-12-30 17:39:32.669385+05:30	2025-12-30 17:39:32.669385+05:30
15	member.update	member	update	Permission to update member	t	2025-12-30 17:47:56.792314+05:30	2025-12-30 17:47:56.792314+05:30
\.


--
-- TOC entry 5414 (class 0 OID 22553)
-- Dependencies: 255
-- Data for Name: role_permissions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.role_permissions (role_id, permission_id, created_at) FROM stdin;
2	15	2025-12-30 18:41:18.719881+05:30
2	17	2025-12-30 18:41:18.719881+05:30
2	18	2025-12-30 18:41:18.719881+05:30
2	19	2025-12-30 18:41:18.719881+05:30
2	21	2025-12-30 18:41:18.719881+05:30
2	23	2025-12-30 18:41:18.719881+05:30
2	30	2025-12-30 18:41:18.719881+05:30
2	14	2025-12-30 18:41:18.719881+05:30
2	57	2025-12-30 18:41:18.719881+05:30
2	58	2025-12-30 18:41:18.719881+05:30
2	22	2025-12-30 18:41:18.719881+05:30
2	31	2025-12-30 18:41:18.719881+05:30
2	13	2025-12-30 18:41:18.719881+05:30
4	57	2026-01-02 12:09:13.668307+05:30
4	22	2026-01-02 12:09:13.668307+05:30
4	115	2026-01-02 12:09:13.668307+05:30
4	25	2026-01-02 12:09:13.668307+05:30
4	28	2026-01-02 12:09:13.668307+05:30
4	31	2026-01-02 12:09:13.668307+05:30
2	10	2026-01-03 13:05:39.619109+05:30
2	115	2026-01-03 13:05:39.623391+05:30
4	14	2026-01-03 13:05:39.633242+05:30
4	58	2026-01-03 13:05:39.634395+05:30
1	353	2026-01-03 13:05:39.637704+05:30
1	354	2026-01-03 13:05:39.638311+05:30
1	355	2026-01-03 13:05:39.63893+05:30
1	356	2026-01-03 13:05:39.639656+05:30
1	358	2026-01-03 13:05:39.640947+05:30
3	14	2025-12-30 17:47:56.809826+05:30
3	24	2025-12-30 17:47:56.81033+05:30
3	25	2025-12-30 17:47:56.810843+05:30
3	26	2025-12-30 17:47:56.811349+05:30
3	27	2025-12-30 17:47:56.811915+05:30
3	28	2025-12-30 17:47:56.812543+05:30
3	29	2025-12-30 17:47:56.813081+05:30
3	31	2025-12-30 17:47:56.8136+05:30
3	57	2025-12-30 18:18:44.401799+05:30
3	58	2025-12-30 18:18:44.403175+05:30
1	2	2025-12-30 18:26:14.254972+05:30
1	3	2025-12-30 18:26:14.254972+05:30
1	4	2025-12-30 18:26:14.254972+05:30
1	5	2025-12-30 18:26:14.254972+05:30
1	6	2025-12-30 18:26:14.254972+05:30
1	7	2025-12-30 18:26:14.254972+05:30
1	8	2025-12-30 18:26:14.254972+05:30
1	1	2025-12-30 18:26:14.254972+05:30
1	116	2025-12-30 18:26:14.254972+05:30
1	9	2025-12-30 18:26:14.254972+05:30
1	15	2025-12-30 18:26:14.254972+05:30
1	10	2025-12-30 18:26:14.254972+05:30
1	11	2025-12-30 18:26:14.254972+05:30
1	17	2025-12-30 18:26:14.254972+05:30
1	18	2025-12-30 18:26:14.254972+05:30
1	19	2025-12-30 18:26:14.254972+05:30
1	21	2025-12-30 18:26:14.254972+05:30
1	12	2025-12-30 18:26:14.254972+05:30
1	23	2025-12-30 18:26:14.254972+05:30
1	30	2025-12-30 18:26:14.254972+05:30
1	16	2025-12-30 18:26:14.254972+05:30
1	24	2025-12-30 18:26:14.254972+05:30
1	20	2025-12-30 18:26:14.254972+05:30
1	26	2025-12-30 18:26:14.254972+05:30
1	27	2025-12-30 18:26:14.254972+05:30
1	29	2025-12-30 18:26:14.254972+05:30
1	14	2025-12-30 18:26:14.254972+05:30
1	57	2025-12-30 18:26:14.254972+05:30
1	58	2025-12-30 18:26:14.254972+05:30
1	22	2025-12-30 18:26:14.254972+05:30
1	25	2025-12-30 18:26:14.254972+05:30
1	28	2025-12-30 18:26:14.254972+05:30
1	31	2025-12-30 18:26:14.254972+05:30
1	13	2025-12-30 18:26:14.254972+05:30
1	115	2025-12-30 18:26:14.254972+05:30
\.


--
-- TOC entry 5411 (class 0 OID 22497)
-- Dependencies: 252
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.roles (id, name, display_name, description, status, created_at, updated_at) FROM stdin;
1	super_admin	Super Administrator	Full access to all system features	t	2025-12-30 17:32:50.443793+05:30	2025-12-30 17:32:50.443793+05:30
2	branch_manager	Branch Manager	Manages specific branch operations	t	2025-12-30 17:32:50.443793+05:30	2025-12-30 17:32:50.443793+05:30
3	trainer	Trainer	Gym trainer with access to assigned members and workouts	t	2025-12-30 17:32:50.443793+05:30	2025-12-30 17:32:50.443793+05:30
4	member	Member	Standard gym member	t	2025-12-30 17:32:50.443793+05:30	2025-12-30 17:32:50.443793+05:30
\.


--
-- TOC entry 5417 (class 0 OID 22595)
-- Dependencies: 258
-- Data for Name: shifts; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.shifts (id, branch_id, name, start_time, end_time, description, status, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 5409 (class 0 OID 22433)
-- Dependencies: 250
-- Data for Name: subscription_freezes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.subscription_freezes (id, subscription_id, freeze_date, unfreeze_date, days_frozen, reason, created_at) FROM stdin;
1	1	2025-12-29 16:16:08.225172+05:30	2025-12-29 16:18:40.554149+05:30	1	injury	2025-12-29 16:16:08.225172+05:30
2	1	2025-12-29 16:18:50.545748+05:30	2025-12-29 16:19:06.63804+05:30	1	injury	2025-12-29 16:18:50.545748+05:30
3	1	2025-12-29 16:19:41.112443+05:30	2025-12-29 16:19:45.711559+05:30	1	injury	2025-12-29 16:19:41.112443+05:30
4	1	2025-12-29 16:28:12.626539+05:30	2025-12-29 16:30:06.691562+05:30	1	injury	2025-12-29 16:28:12.626539+05:30
5	1	2025-12-29 16:39:17.972579+05:30	2025-12-29 16:39:25.792942+05:30	0	injury	2025-12-29 16:39:17.972579+05:30
6	1	2025-12-29 16:41:08.887896+05:30	2025-12-29 16:42:01.805527+05:30	0	travel	2025-12-29 16:41:08.887896+05:30
7	1	2025-12-29 16:42:11.657732+05:30	\N	\N	injury	2025-12-29 16:42:11.657732+05:30
8	2	2025-12-29 16:50:00.639317+05:30	2025-12-29 16:50:16.787486+05:30	0	injury	2025-12-29 16:50:00.639317+05:30
9	2	2025-12-29 16:53:12.770554+05:30	2025-12-29 16:53:31.255013+05:30	0	injury	2025-12-29 16:53:12.770554+05:30
10	2	2025-12-29 16:53:37.401282+05:30	2025-12-29 16:56:18.878785+05:30	0	travel	2025-12-29 16:53:37.401282+05:30
11	2	2025-12-29 16:56:24.128781+05:30	2025-12-29 16:58:20.000936+05:30	0	travel	2025-12-29 16:56:24.128781+05:30
12	2	2025-12-29 16:58:24.728553+05:30	2025-12-29 16:58:32.239314+05:30	0	injury	2025-12-29 16:58:24.728553+05:30
13	2	2025-12-29 16:58:36.175173+05:30	2025-12-29 16:58:53.769901+05:30	0	medical	2025-12-29 16:58:36.175173+05:30
14	2	2025-12-29 16:58:56.898649+05:30	2025-12-29 17:03:55.339496+05:30	0	travel	2025-12-29 16:58:56.898649+05:30
15	2	2025-12-29 17:04:01.482145+05:30	2025-12-29 17:04:10.510775+05:30	0	injury	2025-12-29 17:04:01.482145+05:30
16	2	2025-12-29 17:04:13.706561+05:30	2025-12-29 17:05:16.60104+05:30	0	travel	2025-12-29 17:04:13.706561+05:30
17	2	2025-12-29 17:05:19.973051+05:30	2025-12-29 17:06:34.947468+05:30	0	injury	2025-12-29 17:05:19.973051+05:30
18	2	2025-12-29 17:06:39.439177+05:30	2025-12-29 17:07:03.083299+05:30	0	travel	2025-12-29 17:06:39.439177+05:30
19	2	2025-12-29 17:07:06.461688+05:30	\N	\N	medical	2025-12-29 17:07:06.461688+05:30
20	3	2025-12-29 17:10:25.978326+05:30	2025-12-29 17:13:24.210792+05:30	0	injury	2025-12-29 17:10:25.978326+05:30
21	3	2025-12-29 17:13:28.719169+05:30	\N	\N	travel	2025-12-29 17:13:28.719169+05:30
22	4	2025-12-29 18:24:04.206242+05:30	2025-12-29 18:24:09.489632+05:30	0	injury	2025-12-29 18:24:04.206242+05:30
23	6	2025-12-30 10:39:27.547097+05:30	2026-01-01 18:11:02.814992+05:30	2	injury	2025-12-30 10:39:27.547097+05:30
24	6	2026-01-01 18:11:14.030306+05:30	\N	\N	other	2026-01-01 18:11:14.030306+05:30
\.


--
-- TOC entry 5385 (class 0 OID 22139)
-- Dependencies: 226
-- Data for Name: subscriptions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.subscriptions (id, user_id, package_id, start_date, end_date, status, frozen_start_date, frozen_end_date, freeze_reason, created_at, updated_at) FROM stdin;
1	10	2	2025-12-29	2026-03-29	frozen	2025-12-29	2025-12-29	injury	2025-12-29 16:09:56.89392+05:30	2025-12-29 16:42:11.655951+05:30
2	10	2	2025-12-29	2026-03-29	frozen	2025-12-29	2025-12-29	medical	2025-12-29 16:49:28.119575+05:30	2025-12-29 17:07:06.459825+05:30
3	10	2	2025-12-29	2026-03-29	frozen	2025-12-29	2025-12-29	travel	2025-12-29 17:10:16.168505+05:30	2025-12-29 17:13:28.717278+05:30
4	6	3	2025-12-29	2026-12-29	active	2025-12-29	2025-12-29	injury	2025-12-29 18:23:45.072202+05:30	2025-12-29 18:24:09.49168+05:30
5	7	2	2025-12-29	2026-03-29	active	\N	\N	\N	2025-12-29 18:26:47.190914+05:30	2025-12-29 18:26:47.190914+05:30
6	9	3	2025-12-30	2027-01-01	frozen	2026-01-01	2026-01-01	other	2025-12-30 10:39:19.967757+05:30	2026-01-01 18:11:14.028374+05:30
7	13	6	2026-01-02	2026-02-01	active	\N	\N	\N	2026-01-02 14:56:12.131942+05:30	2026-01-02 14:56:12.131942+05:30
\.


--
-- TOC entry 5415 (class 0 OID 22576)
-- Dependencies: 256
-- Data for Name: user_branch_access; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_branch_access (user_id, branch_id, created_at) FROM stdin;
1	1	2026-01-01 12:52:37.367345+05:30
2	1	2026-01-01 12:52:37.367345+05:30
3	2	2026-01-01 12:52:37.367345+05:30
4	1	2026-01-01 12:52:37.367345+05:30
5	1	2026-01-01 12:52:37.367345+05:30
7	1	2026-01-01 12:52:37.367345+05:30
8	1	2026-01-01 12:52:37.367345+05:30
9	1	2026-01-01 12:52:37.367345+05:30
6	1	2026-01-01 12:52:37.367345+05:30
10	2	2026-01-01 12:52:37.367345+05:30
12	3	2026-01-01 17:17:18.71028+05:30
13	3	2026-01-02 14:55:36.822886+05:30
11	3	2026-01-07 11:02:06.803+05:30
\.


--
-- TOC entry 5422 (class 0 OID 22670)
-- Dependencies: 263
-- Data for Name: user_branches; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_branches (user_id, branch_id, assigned_at, assigned_by) FROM stdin;
1	1	2026-01-03 13:13:59.032385+05:30	\N
2	1	2026-01-03 13:13:59.032385+05:30	\N
3	2	2026-01-03 13:13:59.032385+05:30	\N
4	1	2026-01-03 13:13:59.032385+05:30	\N
5	1	2026-01-03 13:13:59.032385+05:30	\N
7	1	2026-01-03 13:13:59.032385+05:30	\N
8	1	2026-01-03 13:13:59.032385+05:30	\N
9	1	2026-01-03 13:13:59.032385+05:30	\N
6	1	2026-01-03 13:13:59.032385+05:30	\N
10	2	2026-01-03 13:13:59.032385+05:30	\N
11	1	2026-01-03 13:13:59.032385+05:30	\N
12	3	2026-01-03 13:13:59.032385+05:30	\N
13	3	2026-01-03 13:13:59.032385+05:30	\N
\.


--
-- TOC entry 5381 (class 0 OID 22080)
-- Dependencies: 222
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, email, password_hash, first_name, last_name, phone, role, home_branch_id, member_type, university_code, sponsor_employee_code, relationship_type, dob, gender, address, emergency_contact_name, emergency_contact_phone, height_cm, weight_kg, blood_group, medical_history, profile_photo_url, is_active, created_at, updated_at, role_id, shift_id) FROM stdin;
1	admin@gym.edu	$2b$10$kApGdJq8JoCTgwJ3qB06.e/3hxf2t3o4MuCntrCb6JJ/sXYgq8Zxa	Super	Admin	+91-9999999999	super_admin	1	\N	\N	\N	\N	1985-01-01	Male	University Administration Block, Main Campus	Admin Emergency	+91-9999999999	175.00	75.00	O+	\N	/uploads/profile-pictures/user-1-1767178550588.png	t	2025-12-27 13:26:10.288645+05:30	2026-01-01 10:41:02.084723+05:30	1	\N
2	manager.main@gym.edu	$2b$10$Tv2NJBOp1gUEKyJekI/ngePVCGPkIdcYguadXkkxCBv13M/R58OJu	Main	Manager	+91-9999999990	branch_manager	1	\N	\N	\N	\N	1988-06-15	Male	Gym Branch Office	\N	\N	172.00	70.00	B+	\N	\N	t	2025-12-27 13:26:10.352758+05:30	2026-01-01 10:41:02.092919+05:30	2	\N
3	manager.hostel@gym.edu	$2b$10$Tv2NJBOp1gUEKyJekI/ngePVCGPkIdcYguadXkkxCBv13M/R58OJu	Hostel	Manager	+91-9999999991	branch_manager	2	\N	\N	\N	\N	1988-06-15	Male	Gym Branch Office	\N	\N	172.00	70.00	B+	\N	\N	t	2025-12-27 13:26:10.352758+05:30	2026-01-01 10:41:02.092919+05:30	2	\N
4	trainer1@gym.edu	$2b$10$jP/EnNHEFs6Op7n07QnOvubEjzERAICDsqv4J.72Bfu861cosS9c2	Vikram	Singh	+91-9999999980	trainer	1	\N	\N	\N	\N	1992-03-20	Female	Staff Quarters	\N	\N	165.00	60.00	A+	\N	\N	t	2025-12-27 13:26:10.409932+05:30	2026-01-01 10:41:02.094819+05:30	3	\N
5	trainer2@gym.edu	$2b$10$jP/EnNHEFs6Op7n07QnOvubEjzERAICDsqv4J.72Bfu861cosS9c2	Neha	Agarwal	+91-9999999981	trainer	1	\N	\N	\N	\N	1992-03-20	Female	Staff Quarters	\N	\N	165.00	60.00	A+	\N	\N	t	2025-12-27 13:26:10.409932+05:30	2026-01-01 10:41:02.094819+05:30	3	\N
7	student2@university.edu	$2b$10$QbsnWnGJzzGCe8GHBsYBWObQ.YbbHLMdPu/vxj7BVBtIkkSdljF0i	Priya	Gupta	+91-9876543211	member	1	Student	CS2021002	\N	\N	2003-08-20	Female	Hostel Block B, Room 305	\N	\N	162.00	55.00	A+	\N	\N	t	2025-12-27 13:26:10.468659+05:30	2025-12-30 17:32:50.446237+05:30	4	\N
8	employee1@university.edu	$2b$10$QbsnWnGJzzGCe8GHBsYBWObQ.YbbHLMdPu/vxj7BVBtIkkSdljF0i	Suresh	Reddy	+91-9876543212	member	1	Employee	\N	\N	\N	1985-03-10	Male	Faculty Quarters A-15	\N	\N	178.00	82.50	B+	\N	\N	t	2025-12-27 13:26:10.468659+05:30	2025-12-30 17:32:50.446237+05:30	4	\N
9	relative1@university.edu	$2b$10$QbsnWnGJzzGCe8GHBsYBWObQ.YbbHLMdPu/vxj7BVBtIkkSdljF0i	Sunita	Reddy	+91-9876543213	member	1	Relative	\N	EMP2021001	Wife	1987-06-22	Female	Faculty Quarters A-15	\N	\N	165.00	60.00	B+	\N	\N	t	2025-12-27 13:26:10.468659+05:30	2025-12-30 17:32:50.446237+05:30	4	\N
6	student1@university.edu	$2b$10$QbsnWnGJzzGCe8GHBsYBWObQ.YbbHLMdPu/vxj7BVBtIkkSdljF0i	Rahul	Verma	+91-9876543210	member	1	Student	CS2021001	\N	\N	2003-05-15	Male	Hostel Block A, Room 201	\N	\N	175.50	70.20	O+	\N	/uploads/profile-pictures/user-1-1766835962936.jpg	t	2025-12-27 13:26:10.468659+05:30	2025-12-30 17:32:50.446237+05:30	4	\N
10	akashgirotra1992@gmail.com	$2b$10$MN5jh3FtKwQB.fvgO40aC.U4al8lPVIw0RgRlP3N2QFJUNVKbBR2m	Akash	Girotra	8218658334	member	2	Employee	\N	\N	\N	1995-12-28	Female	TMU	Samkit Modi	9927523456	11.00	10.97	A+	\N	/uploads/profile-pictures/user-1-1766987681880.jpg	t	2025-12-29 11:24:16.599231+05:30	2025-12-31 17:32:55.341641+05:30	4	\N
12	samkit.webdev@tmu.ac.in	$2b$10$YMbmrVwojgwld.oPSPEf/OQgr3JysmurY0c8mwB/dBC17hrVK7MpO	Samkit	Modi	7999827452	member	3	Employee	44824	\N	\N	2000-10-26	Male	TMU	Sudesh Modi	8889995211	169.98	90.00	O-	\N	/uploads/profile-pictures/user-1-1767245865859.jpg	t	2026-01-01 10:51:54.228154+05:30	2026-01-05 15:45:40.527106+05:30	4	\N
13	shagun.webdev@tmu.ac.in	$2b$10$TVepRYtoG6xhYdTnD2sMT.3H3D5jnsX/NPn9izDR/kk/qxvNQzFcu	Shagun 	Kumar	8009208704	member	3	Student	TCA210023	\N	\N	2000-09-14	Male	TMU	Samkit Modi	7999827452	181.00	72.00	A+	\N	/uploads/profile-pictures/user-2-1767335584045.jpg	t	2026-01-02 12:03:04.028481+05:30	2026-01-05 16:42:00.657249+05:30	4	\N
11	akashk.webdev@tmu.ac.in	$2b$10$nqej/4Ft0Plq1vTfthQlH.Tfwv6IvX31LfeEpA0Bb9VcW3ENbAIa6	Akash	Saini	7065544336	member	3	Employee	1251243	\N	\N	2025-12-31	Male	TMU	9720294770	9720294770	123.00	99.99	A+	\N	/uploads/profile-pictures/user-1-1767179051819.png	t	2025-12-31 16:31:43.076138+05:30	2026-01-07 11:02:06.798353+05:30	4	\N
\.


--
-- TOC entry 5405 (class 0 OID 22369)
-- Dependencies: 246
-- Data for Name: workout_plan_details; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.workout_plan_details (id, workout_plan_id, exercise_id, day_name, sets, reps, rest_seconds, notes, sort_order) FROM stdin;
\.


--
-- TOC entry 5403 (class 0 OID 22350)
-- Dependencies: 244
-- Data for Name: workout_plans; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.workout_plans (id, name, creator_id, difficulty_level, status, priority, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 5456 (class 0 OID 0)
-- Dependencies: 267
-- Name: attendance_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.attendance_logs_id_seq', 65, true);


--
-- TOC entry 5457 (class 0 OID 0)
-- Dependencies: 259
-- Name: biometric_devices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.biometric_devices_id_seq', 1, true);


--
-- TOC entry 5458 (class 0 OID 0)
-- Dependencies: 261
-- Name: device_membership_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.device_membership_id_seq', 18, true);


--
-- TOC entry 5459 (class 0 OID 0)
-- Dependencies: 265
-- Name: device_shift_groups_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.device_shift_groups_id_seq', 1, false);


--
-- TOC entry 5460 (class 0 OID 0)
-- Dependencies: 231
-- Name: device_sync_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.device_sync_logs_id_seq', 242, true);


--
-- TOC entry 5461 (class 0 OID 0)
-- Dependencies: 237
-- Name: diet_plan_details_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.diet_plan_details_id_seq', 1, false);


--
-- TOC entry 5462 (class 0 OID 0)
-- Dependencies: 235
-- Name: diet_plans_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.diet_plans_id_seq', 1, false);


--
-- TOC entry 5463 (class 0 OID 0)
-- Dependencies: 241
-- Name: exercise_library_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.exercise_library_id_seq', 8, true);


--
-- TOC entry 5464 (class 0 OID 0)
-- Dependencies: 233
-- Name: food_library_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.food_library_id_seq', 8, true);


--
-- TOC entry 5465 (class 0 OID 0)
-- Dependencies: 219
-- Name: gym_branches_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.gym_branches_id_seq', 3, true);


--
-- TOC entry 5466 (class 0 OID 0)
-- Dependencies: 227
-- Name: invoices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.invoices_id_seq', 4, true);


--
-- TOC entry 5467 (class 0 OID 0)
-- Dependencies: 239
-- Name: member_diet_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.member_diet_assignments_id_seq', 1, false);


--
-- TOC entry 5468 (class 0 OID 0)
-- Dependencies: 247
-- Name: member_workout_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.member_workout_assignments_id_seq', 1, false);


--
-- TOC entry 5469 (class 0 OID 0)
-- Dependencies: 223
-- Name: packages_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.packages_id_seq', 6, true);


--
-- TOC entry 5470 (class 0 OID 0)
-- Dependencies: 229
-- Name: payments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.payments_id_seq', 4, true);


--
-- TOC entry 5471 (class 0 OID 0)
-- Dependencies: 253
-- Name: permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.permissions_id_seq', 360, true);


--
-- TOC entry 5472 (class 0 OID 0)
-- Dependencies: 251
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.roles_id_seq', 4, true);


--
-- TOC entry 5473 (class 0 OID 0)
-- Dependencies: 257
-- Name: shifts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.shifts_id_seq', 1, false);


--
-- TOC entry 5474 (class 0 OID 0)
-- Dependencies: 249
-- Name: subscription_freezes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.subscription_freezes_id_seq', 24, true);


--
-- TOC entry 5475 (class 0 OID 0)
-- Dependencies: 225
-- Name: subscriptions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.subscriptions_id_seq', 7, true);


--
-- TOC entry 5476 (class 0 OID 0)
-- Dependencies: 221
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 13, true);


--
-- TOC entry 5477 (class 0 OID 0)
-- Dependencies: 245
-- Name: workout_plan_details_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.workout_plan_details_id_seq', 1, false);


--
-- TOC entry 5478 (class 0 OID 0)
-- Dependencies: 243
-- Name: workout_plans_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.workout_plans_id_seq', 1, false);


--
-- TOC entry 5181 (class 2606 OID 22756)
-- Name: attendance_logs attendance_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT attendance_logs_pkey PRIMARY KEY (id);


--
-- TOC entry 5183 (class 2606 OID 22758)
-- Name: attendance_logs attendance_logs_user_id_punch_time_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT attendance_logs_user_id_punch_time_key UNIQUE (user_id, punch_time);


--
-- TOC entry 5165 (class 2606 OID 22630)
-- Name: biometric_devices biometric_devices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.biometric_devices
    ADD CONSTRAINT biometric_devices_pkey PRIMARY KEY (id);


--
-- TOC entry 5173 (class 2606 OID 22701)
-- Name: branch_devices branch_devices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch_devices
    ADD CONSTRAINT branch_devices_pkey PRIMARY KEY (branch_id, device_id);


--
-- TOC entry 5167 (class 2606 OID 22651)
-- Name: device_membership device_membership_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_membership
    ADD CONSTRAINT device_membership_pkey PRIMARY KEY (id);


--
-- TOC entry 5169 (class 2606 OID 22653)
-- Name: device_membership device_membership_user_id_device_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_membership
    ADD CONSTRAINT device_membership_user_id_device_id_key UNIQUE (user_id, device_id);


--
-- TOC entry 5175 (class 2606 OID 22728)
-- Name: device_shift_groups device_shift_groups_device_id_group_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_shift_groups
    ADD CONSTRAINT device_shift_groups_device_id_group_id_key UNIQUE (device_id, group_id);


--
-- TOC entry 5177 (class 2606 OID 22726)
-- Name: device_shift_groups device_shift_groups_device_id_shift_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_shift_groups
    ADD CONSTRAINT device_shift_groups_device_id_shift_id_key UNIQUE (device_id, shift_id);


--
-- TOC entry 5179 (class 2606 OID 22724)
-- Name: device_shift_groups device_shift_groups_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_shift_groups
    ADD CONSTRAINT device_shift_groups_pkey PRIMARY KEY (id);


--
-- TOC entry 5130 (class 2606 OID 22247)
-- Name: device_sync_logs device_sync_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_sync_logs
    ADD CONSTRAINT device_sync_logs_pkey PRIMARY KEY (id);


--
-- TOC entry 5136 (class 2606 OID 22296)
-- Name: diet_plan_details diet_plan_details_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plan_details
    ADD CONSTRAINT diet_plan_details_pkey PRIMARY KEY (id);


--
-- TOC entry 5134 (class 2606 OID 22277)
-- Name: diet_plans diet_plans_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plans
    ADD CONSTRAINT diet_plans_pkey PRIMARY KEY (id);


--
-- TOC entry 5140 (class 2606 OID 22348)
-- Name: exercise_library exercise_library_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exercise_library
    ADD CONSTRAINT exercise_library_pkey PRIMARY KEY (id);


--
-- TOC entry 5132 (class 2606 OID 22262)
-- Name: food_library food_library_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.food_library
    ADD CONSTRAINT food_library_pkey PRIMARY KEY (id);


--
-- TOC entry 5102 (class 2606 OID 22077)
-- Name: gym_branches gym_branches_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gym_branches
    ADD CONSTRAINT gym_branches_code_key UNIQUE (code);


--
-- TOC entry 5104 (class 2606 OID 22075)
-- Name: gym_branches gym_branches_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gym_branches
    ADD CONSTRAINT gym_branches_pkey PRIMARY KEY (id);


--
-- TOC entry 5123 (class 2606 OID 22185)
-- Name: invoices invoices_invoice_number_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_invoice_number_key UNIQUE (invoice_number);


--
-- TOC entry 5125 (class 2606 OID 22183)
-- Name: invoices invoices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_pkey PRIMARY KEY (id);


--
-- TOC entry 5138 (class 2606 OID 22319)
-- Name: member_diet_assignments member_diet_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_diet_assignments
    ADD CONSTRAINT member_diet_assignments_pkey PRIMARY KEY (id);


--
-- TOC entry 5146 (class 2606 OID 22406)
-- Name: member_workout_assignments member_workout_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_workout_assignments
    ADD CONSTRAINT member_workout_assignments_pkey PRIMARY KEY (id);


--
-- TOC entry 5114 (class 2606 OID 22132)
-- Name: packages packages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages
    ADD CONSTRAINT packages_pkey PRIMARY KEY (id);


--
-- TOC entry 5128 (class 2606 OID 22207)
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (id);


--
-- TOC entry 5155 (class 2606 OID 22550)
-- Name: permissions permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_pkey PRIMARY KEY (id);


--
-- TOC entry 5157 (class 2606 OID 22552)
-- Name: permissions permissions_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_slug_key UNIQUE (slug);


--
-- TOC entry 5159 (class 2606 OID 22560)
-- Name: role_permissions role_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_pkey PRIMARY KEY (role_id, permission_id);


--
-- TOC entry 5151 (class 2606 OID 22511)
-- Name: roles roles_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_name_key UNIQUE (name);


--
-- TOC entry 5153 (class 2606 OID 22509)
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- TOC entry 5163 (class 2606 OID 22609)
-- Name: shifts shifts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shifts
    ADD CONSTRAINT shifts_pkey PRIMARY KEY (id);


--
-- TOC entry 5149 (class 2606 OID 22444)
-- Name: subscription_freezes subscription_freezes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_freezes
    ADD CONSTRAINT subscription_freezes_pkey PRIMARY KEY (id);


--
-- TOC entry 5118 (class 2606 OID 22154)
-- Name: subscriptions subscriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscriptions
    ADD CONSTRAINT subscriptions_pkey PRIMARY KEY (id);


--
-- TOC entry 5161 (class 2606 OID 22583)
-- Name: user_branch_access user_branch_access_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branch_access
    ADD CONSTRAINT user_branch_access_pkey PRIMARY KEY (user_id, branch_id);


--
-- TOC entry 5171 (class 2606 OID 22677)
-- Name: user_branches user_branches_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branches
    ADD CONSTRAINT user_branches_pkey PRIMARY KEY (user_id, branch_id);


--
-- TOC entry 5110 (class 2606 OID 22096)
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- TOC entry 5112 (class 2606 OID 22094)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 5144 (class 2606 OID 22383)
-- Name: workout_plan_details workout_plan_details_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plan_details
    ADD CONSTRAINT workout_plan_details_pkey PRIMARY KEY (id);


--
-- TOC entry 5142 (class 2606 OID 22361)
-- Name: workout_plans workout_plans_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plans
    ADD CONSTRAINT workout_plans_pkey PRIMARY KEY (id);


--
-- TOC entry 5119 (class 1259 OID 22455)
-- Name: idx_invoices_invoice_number; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_invoices_invoice_number ON public.invoices USING btree (invoice_number);


--
-- TOC entry 5120 (class 1259 OID 22454)
-- Name: idx_invoices_subscription_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_invoices_subscription_id ON public.invoices USING btree (subscription_id);


--
-- TOC entry 5121 (class 1259 OID 22453)
-- Name: idx_invoices_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_invoices_user_id ON public.invoices USING btree (user_id);


--
-- TOC entry 5126 (class 1259 OID 22456)
-- Name: idx_payments_invoice_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payments_invoice_id ON public.payments USING btree (invoice_id);


--
-- TOC entry 5147 (class 1259 OID 22450)
-- Name: idx_subscription_freezes_subscription_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_subscription_freezes_subscription_id ON public.subscription_freezes USING btree (subscription_id);


--
-- TOC entry 5115 (class 1259 OID 22427)
-- Name: idx_subscriptions_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_subscriptions_status ON public.subscriptions USING btree (status);


--
-- TOC entry 5116 (class 1259 OID 22426)
-- Name: idx_subscriptions_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_subscriptions_user ON public.subscriptions USING btree (user_id);


--
-- TOC entry 5105 (class 1259 OID 22425)
-- Name: idx_users_branch; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_branch ON public.users USING btree (home_branch_id);


--
-- TOC entry 5106 (class 1259 OID 22422)
-- Name: idx_users_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_email ON public.users USING btree (email);


--
-- TOC entry 5107 (class 1259 OID 22424)
-- Name: idx_users_member_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_member_type ON public.users USING btree (member_type);


--
-- TOC entry 5108 (class 1259 OID 22423)
-- Name: idx_users_role; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_role ON public.users USING btree (role);


--
-- TOC entry 5230 (class 2620 OID 22664)
-- Name: device_membership update_device_membership_modtime; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_device_membership_modtime BEFORE UPDATE ON public.device_membership FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5227 (class 2620 OID 22283)
-- Name: diet_plans update_diet_plans_modtime; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_diet_plans_modtime BEFORE UPDATE ON public.diet_plans FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5224 (class 2620 OID 22078)
-- Name: gym_branches update_gym_branches_modtime; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_gym_branches_modtime BEFORE UPDATE ON public.gym_branches FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5229 (class 2620 OID 22615)
-- Name: shifts update_shifts_modtime; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_shifts_modtime BEFORE UPDATE ON public.shifts FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5226 (class 2620 OID 22165)
-- Name: subscriptions update_subscriptions_modtime; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_subscriptions_modtime BEFORE UPDATE ON public.subscriptions FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5225 (class 2620 OID 22102)
-- Name: users update_users_modtime; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_users_modtime BEFORE UPDATE ON public.users FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5228 (class 2620 OID 22367)
-- Name: workout_plans update_workout_plans_modtime; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_workout_plans_modtime BEFORE UPDATE ON public.workout_plans FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5222 (class 2606 OID 22764)
-- Name: attendance_logs attendance_logs_device_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT attendance_logs_device_id_fkey FOREIGN KEY (device_id) REFERENCES public.biometric_devices(id);


--
-- TOC entry 5223 (class 2606 OID 22759)
-- Name: attendance_logs attendance_logs_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT attendance_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5211 (class 2606 OID 22631)
-- Name: biometric_devices biometric_devices_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.biometric_devices
    ADD CONSTRAINT biometric_devices_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id);


--
-- TOC entry 5218 (class 2606 OID 22702)
-- Name: branch_devices branch_devices_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch_devices
    ADD CONSTRAINT branch_devices_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id) ON DELETE CASCADE;


--
-- TOC entry 5219 (class 2606 OID 22707)
-- Name: branch_devices branch_devices_device_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch_devices
    ADD CONSTRAINT branch_devices_device_id_fkey FOREIGN KEY (device_id) REFERENCES public.biometric_devices(id) ON DELETE CASCADE;


--
-- TOC entry 5212 (class 2606 OID 22659)
-- Name: device_membership device_membership_device_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_membership
    ADD CONSTRAINT device_membership_device_id_fkey FOREIGN KEY (device_id) REFERENCES public.biometric_devices(id);


--
-- TOC entry 5213 (class 2606 OID 22739)
-- Name: device_membership device_membership_shift_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_membership
    ADD CONSTRAINT device_membership_shift_id_fkey FOREIGN KEY (shift_id) REFERENCES public.shifts(id);


--
-- TOC entry 5214 (class 2606 OID 22654)
-- Name: device_membership device_membership_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_membership
    ADD CONSTRAINT device_membership_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5220 (class 2606 OID 22729)
-- Name: device_shift_groups device_shift_groups_device_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_shift_groups
    ADD CONSTRAINT device_shift_groups_device_id_fkey FOREIGN KEY (device_id) REFERENCES public.biometric_devices(id) ON DELETE CASCADE;


--
-- TOC entry 5221 (class 2606 OID 22734)
-- Name: device_shift_groups device_shift_groups_shift_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_shift_groups
    ADD CONSTRAINT device_shift_groups_shift_id_fkey FOREIGN KEY (shift_id) REFERENCES public.shifts(id) ON DELETE CASCADE;


--
-- TOC entry 5194 (class 2606 OID 22297)
-- Name: diet_plan_details diet_plan_details_diet_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plan_details
    ADD CONSTRAINT diet_plan_details_diet_plan_id_fkey FOREIGN KEY (diet_plan_id) REFERENCES public.diet_plans(id) ON DELETE CASCADE;


--
-- TOC entry 5195 (class 2606 OID 22302)
-- Name: diet_plan_details diet_plan_details_food_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plan_details
    ADD CONSTRAINT diet_plan_details_food_id_fkey FOREIGN KEY (food_id) REFERENCES public.food_library(id);


--
-- TOC entry 5193 (class 2606 OID 22278)
-- Name: diet_plans diet_plans_creator_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plans
    ADD CONSTRAINT diet_plans_creator_id_fkey FOREIGN KEY (creator_id) REFERENCES public.users(id);


--
-- TOC entry 5190 (class 2606 OID 22191)
-- Name: invoices invoices_subscription_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_subscription_id_fkey FOREIGN KEY (subscription_id) REFERENCES public.subscriptions(id);


--
-- TOC entry 5191 (class 2606 OID 22186)
-- Name: invoices invoices_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5196 (class 2606 OID 22330)
-- Name: member_diet_assignments member_diet_assignments_assigned_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_diet_assignments
    ADD CONSTRAINT member_diet_assignments_assigned_by_fkey FOREIGN KEY (assigned_by) REFERENCES public.users(id);


--
-- TOC entry 5197 (class 2606 OID 22325)
-- Name: member_diet_assignments member_diet_assignments_diet_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_diet_assignments
    ADD CONSTRAINT member_diet_assignments_diet_plan_id_fkey FOREIGN KEY (diet_plan_id) REFERENCES public.diet_plans(id);


--
-- TOC entry 5198 (class 2606 OID 22320)
-- Name: member_diet_assignments member_diet_assignments_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_diet_assignments
    ADD CONSTRAINT member_diet_assignments_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5202 (class 2606 OID 22417)
-- Name: member_workout_assignments member_workout_assignments_assigned_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_workout_assignments
    ADD CONSTRAINT member_workout_assignments_assigned_by_fkey FOREIGN KEY (assigned_by) REFERENCES public.users(id);


--
-- TOC entry 5203 (class 2606 OID 22407)
-- Name: member_workout_assignments member_workout_assignments_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_workout_assignments
    ADD CONSTRAINT member_workout_assignments_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5204 (class 2606 OID 22412)
-- Name: member_workout_assignments member_workout_assignments_workout_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_workout_assignments
    ADD CONSTRAINT member_workout_assignments_workout_plan_id_fkey FOREIGN KEY (workout_plan_id) REFERENCES public.workout_plans(id);


--
-- TOC entry 5187 (class 2606 OID 22133)
-- Name: packages packages_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages
    ADD CONSTRAINT packages_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id);


--
-- TOC entry 5192 (class 2606 OID 22208)
-- Name: payments payments_invoice_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_invoice_id_fkey FOREIGN KEY (invoice_id) REFERENCES public.invoices(id);


--
-- TOC entry 5206 (class 2606 OID 22566)
-- Name: role_permissions role_permissions_permission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_permission_id_fkey FOREIGN KEY (permission_id) REFERENCES public.permissions(id) ON DELETE CASCADE;


--
-- TOC entry 5207 (class 2606 OID 22561)
-- Name: role_permissions role_permissions_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- TOC entry 5210 (class 2606 OID 22610)
-- Name: shifts shifts_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shifts
    ADD CONSTRAINT shifts_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id);


--
-- TOC entry 5205 (class 2606 OID 22445)
-- Name: subscription_freezes subscription_freezes_subscription_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_freezes
    ADD CONSTRAINT subscription_freezes_subscription_id_fkey FOREIGN KEY (subscription_id) REFERENCES public.subscriptions(id);


--
-- TOC entry 5188 (class 2606 OID 22160)
-- Name: subscriptions subscriptions_package_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscriptions
    ADD CONSTRAINT subscriptions_package_id_fkey FOREIGN KEY (package_id) REFERENCES public.packages(id);


--
-- TOC entry 5189 (class 2606 OID 22155)
-- Name: subscriptions subscriptions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscriptions
    ADD CONSTRAINT subscriptions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5208 (class 2606 OID 22589)
-- Name: user_branch_access user_branch_access_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branch_access
    ADD CONSTRAINT user_branch_access_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id) ON DELETE CASCADE;


--
-- TOC entry 5209 (class 2606 OID 22584)
-- Name: user_branch_access user_branch_access_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branch_access
    ADD CONSTRAINT user_branch_access_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 5215 (class 2606 OID 22688)
-- Name: user_branches user_branches_assigned_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branches
    ADD CONSTRAINT user_branches_assigned_by_fkey FOREIGN KEY (assigned_by) REFERENCES public.users(id);


--
-- TOC entry 5216 (class 2606 OID 22683)
-- Name: user_branches user_branches_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branches
    ADD CONSTRAINT user_branches_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id) ON DELETE CASCADE;


--
-- TOC entry 5217 (class 2606 OID 22678)
-- Name: user_branches user_branches_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branches
    ADD CONSTRAINT user_branches_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 5184 (class 2606 OID 22097)
-- Name: users users_home_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_home_branch_id_fkey FOREIGN KEY (home_branch_id) REFERENCES public.gym_branches(id);


--
-- TOC entry 5185 (class 2606 OID 22530)
-- Name: users users_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- TOC entry 5186 (class 2606 OID 22665)
-- Name: users users_shift_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_shift_id_fkey FOREIGN KEY (shift_id) REFERENCES public.shifts(id);


--
-- TOC entry 5200 (class 2606 OID 22389)
-- Name: workout_plan_details workout_plan_details_exercise_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plan_details
    ADD CONSTRAINT workout_plan_details_exercise_id_fkey FOREIGN KEY (exercise_id) REFERENCES public.exercise_library(id);


--
-- TOC entry 5201 (class 2606 OID 22384)
-- Name: workout_plan_details workout_plan_details_workout_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plan_details
    ADD CONSTRAINT workout_plan_details_workout_plan_id_fkey FOREIGN KEY (workout_plan_id) REFERENCES public.workout_plans(id) ON DELETE CASCADE;


--
-- TOC entry 5199 (class 2606 OID 22362)
-- Name: workout_plans workout_plans_creator_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plans
    ADD CONSTRAINT workout_plans_creator_id_fkey FOREIGN KEY (creator_id) REFERENCES public.users(id);


-- Completed on 2026-01-08 13:51:43

--
-- PostgreSQL database dump complete
--

\unrestrict OeBzPvMn01f9nH5UQA28j9BBQ6ZoPkC74aXvCxUyTDtGfIyqaEJl9veh0e6aZSY

