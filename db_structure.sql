--
-- PostgreSQL database dump
--

\restrict 7BWajEtrrKnX1PYqwbkCFABYJ19Y4CmhiQ52eJaLa6lAnbMbleye6Qpftkm0aVx

-- Dumped from database version 18.1
-- Dumped by pg_dump version 18.0

-- Started on 2026-01-05 15:06:26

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
-- TOC entry 232 (class 1259 OID 22214)
-- Name: attendance_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.attendance_logs (
    id bigint NOT NULL,
    user_id integer,
    branch_id integer,
    biometric_id character varying(50) NOT NULL,
    punch_time timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    direction character varying(10) DEFAULT 'IN'::character varying,
    is_synced boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 231 (class 1259 OID 22213)
-- Name: attendance_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.attendance_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5386 (class 0 OID 0)
-- Dependencies: 231
-- Name: attendance_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.attendance_logs_id_seq OWNED BY public.attendance_logs.id;


--
-- TOC entry 262 (class 1259 OID 22617)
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
-- TOC entry 261 (class 1259 OID 22616)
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
-- TOC entry 5387 (class 0 OID 0)
-- Dependencies: 261
-- Name: biometric_devices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.biometric_devices_id_seq OWNED BY public.biometric_devices.id;


--
-- TOC entry 266 (class 1259 OID 22693)
-- Name: branch_devices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.branch_devices (
    branch_id integer NOT NULL,
    device_id integer NOT NULL,
    is_primary boolean DEFAULT false,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 264 (class 1259 OID 22637)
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
-- TOC entry 263 (class 1259 OID 22636)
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
-- TOC entry 5388 (class 0 OID 0)
-- Dependencies: 263
-- Name: device_membership_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.device_membership_id_seq OWNED BY public.device_membership.id;


--
-- TOC entry 268 (class 1259 OID 22713)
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
-- TOC entry 267 (class 1259 OID 22712)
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
-- TOC entry 5389 (class 0 OID 0)
-- Dependencies: 267
-- Name: device_shift_groups_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.device_shift_groups_id_seq OWNED BY public.device_shift_groups.id;


--
-- TOC entry 234 (class 1259 OID 22238)
-- Name: device_sync_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.device_sync_logs (
    id integer NOT NULL,
    biometric_id character varying(50),
    command_type character varying(50),
    status character varying(20),
    response_message text,
    synced_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 233 (class 1259 OID 22237)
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
-- TOC entry 5390 (class 0 OID 0)
-- Dependencies: 233
-- Name: device_sync_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.device_sync_logs_id_seq OWNED BY public.device_sync_logs.id;


--
-- TOC entry 240 (class 1259 OID 22285)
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
-- TOC entry 239 (class 1259 OID 22284)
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
-- TOC entry 5391 (class 0 OID 0)
-- Dependencies: 239
-- Name: diet_plan_details_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.diet_plan_details_id_seq OWNED BY public.diet_plan_details.id;


--
-- TOC entry 238 (class 1259 OID 22264)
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
-- TOC entry 237 (class 1259 OID 22263)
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
-- TOC entry 5392 (class 0 OID 0)
-- Dependencies: 237
-- Name: diet_plans_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.diet_plans_id_seq OWNED BY public.diet_plans.id;


--
-- TOC entry 244 (class 1259 OID 22336)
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
-- TOC entry 243 (class 1259 OID 22335)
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
-- TOC entry 5393 (class 0 OID 0)
-- Dependencies: 243
-- Name: exercise_library_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.exercise_library_id_seq OWNED BY public.exercise_library.id;


--
-- TOC entry 236 (class 1259 OID 22249)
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
-- TOC entry 235 (class 1259 OID 22248)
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
-- TOC entry 5394 (class 0 OID 0)
-- Dependencies: 235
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
-- TOC entry 5395 (class 0 OID 0)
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
-- TOC entry 5396 (class 0 OID 0)
-- Dependencies: 227
-- Name: invoices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.invoices_id_seq OWNED BY public.invoices.id;


--
-- TOC entry 242 (class 1259 OID 22308)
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
-- TOC entry 241 (class 1259 OID 22307)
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
-- TOC entry 5397 (class 0 OID 0)
-- Dependencies: 241
-- Name: member_diet_assignments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.member_diet_assignments_id_seq OWNED BY public.member_diet_assignments.id;


--
-- TOC entry 250 (class 1259 OID 22395)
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
-- TOC entry 249 (class 1259 OID 22394)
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
-- TOC entry 5398 (class 0 OID 0)
-- Dependencies: 249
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
-- TOC entry 5399 (class 0 OID 0)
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
-- TOC entry 5400 (class 0 OID 0)
-- Dependencies: 229
-- Name: payments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.payments_id_seq OWNED BY public.payments.id;


--
-- TOC entry 256 (class 1259 OID 22536)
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
-- TOC entry 255 (class 1259 OID 22535)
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
-- TOC entry 5401 (class 0 OID 0)
-- Dependencies: 255
-- Name: permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.permissions_id_seq OWNED BY public.permissions.id;


--
-- TOC entry 257 (class 1259 OID 22553)
-- Name: role_permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.role_permissions (
    role_id integer NOT NULL,
    permission_id integer NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 254 (class 1259 OID 22497)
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
-- TOC entry 253 (class 1259 OID 22496)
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
-- TOC entry 5402 (class 0 OID 0)
-- Dependencies: 253
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- TOC entry 260 (class 1259 OID 22595)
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
-- TOC entry 259 (class 1259 OID 22594)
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
-- TOC entry 5403 (class 0 OID 0)
-- Dependencies: 259
-- Name: shifts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.shifts_id_seq OWNED BY public.shifts.id;


--
-- TOC entry 252 (class 1259 OID 22433)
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
-- TOC entry 251 (class 1259 OID 22432)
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
-- TOC entry 5404 (class 0 OID 0)
-- Dependencies: 251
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
-- TOC entry 5405 (class 0 OID 0)
-- Dependencies: 225
-- Name: subscriptions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.subscriptions_id_seq OWNED BY public.subscriptions.id;


--
-- TOC entry 258 (class 1259 OID 22576)
-- Name: user_branch_access; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_branch_access (
    user_id integer NOT NULL,
    branch_id integer NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- TOC entry 265 (class 1259 OID 22670)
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
-- TOC entry 5406 (class 0 OID 0)
-- Dependencies: 221
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- TOC entry 248 (class 1259 OID 22369)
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
-- TOC entry 247 (class 1259 OID 22368)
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
-- TOC entry 5407 (class 0 OID 0)
-- Dependencies: 247
-- Name: workout_plan_details_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.workout_plan_details_id_seq OWNED BY public.workout_plan_details.id;


--
-- TOC entry 246 (class 1259 OID 22350)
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
-- TOC entry 245 (class 1259 OID 22349)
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
-- TOC entry 5408 (class 0 OID 0)
-- Dependencies: 245
-- Name: workout_plans_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.workout_plans_id_seq OWNED BY public.workout_plans.id;


--
-- TOC entry 5032 (class 2604 OID 22217)
-- Name: attendance_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs ALTER COLUMN id SET DEFAULT nextval('public.attendance_logs_id_seq'::regclass);


--
-- TOC entry 5087 (class 2604 OID 22620)
-- Name: biometric_devices id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.biometric_devices ALTER COLUMN id SET DEFAULT nextval('public.biometric_devices_id_seq'::regclass);


--
-- TOC entry 5092 (class 2604 OID 22640)
-- Name: device_membership id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_membership ALTER COLUMN id SET DEFAULT nextval('public.device_membership_id_seq'::regclass);


--
-- TOC entry 5100 (class 2604 OID 22716)
-- Name: device_shift_groups id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_shift_groups ALTER COLUMN id SET DEFAULT nextval('public.device_shift_groups_id_seq'::regclass);


--
-- TOC entry 5037 (class 2604 OID 22241)
-- Name: device_sync_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_sync_logs ALTER COLUMN id SET DEFAULT nextval('public.device_sync_logs_id_seq'::regclass);


--
-- TOC entry 5051 (class 2604 OID 22288)
-- Name: diet_plan_details id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plan_details ALTER COLUMN id SET DEFAULT nextval('public.diet_plan_details_id_seq'::regclass);


--
-- TOC entry 5046 (class 2604 OID 22267)
-- Name: diet_plans id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plans ALTER COLUMN id SET DEFAULT nextval('public.diet_plans_id_seq'::regclass);


--
-- TOC entry 5055 (class 2604 OID 22339)
-- Name: exercise_library id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exercise_library ALTER COLUMN id SET DEFAULT nextval('public.exercise_library_id_seq'::regclass);


--
-- TOC entry 5039 (class 2604 OID 22252)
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
-- TOC entry 5052 (class 2604 OID 22311)
-- Name: member_diet_assignments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_diet_assignments ALTER COLUMN id SET DEFAULT nextval('public.member_diet_assignments_id_seq'::regclass);


--
-- TOC entry 5068 (class 2604 OID 22398)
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
-- TOC entry 5077 (class 2604 OID 22539)
-- Name: permissions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permissions ALTER COLUMN id SET DEFAULT nextval('public.permissions_id_seq'::regclass);


--
-- TOC entry 5073 (class 2604 OID 22500)
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- TOC entry 5083 (class 2604 OID 22598)
-- Name: shifts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shifts ALTER COLUMN id SET DEFAULT nextval('public.shifts_id_seq'::regclass);


--
-- TOC entry 5071 (class 2604 OID 22436)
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
-- TOC entry 5064 (class 2604 OID 22372)
-- Name: workout_plan_details id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plan_details ALTER COLUMN id SET DEFAULT nextval('public.workout_plan_details_id_seq'::regclass);


--
-- TOC entry 5059 (class 2604 OID 22353)
-- Name: workout_plans id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plans ALTER COLUMN id SET DEFAULT nextval('public.workout_plans_id_seq'::regclass);


--
-- TOC entry 5132 (class 2606 OID 22226)
-- Name: attendance_logs attendance_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT attendance_logs_pkey PRIMARY KEY (id);


--
-- TOC entry 5172 (class 2606 OID 22630)
-- Name: biometric_devices biometric_devices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.biometric_devices
    ADD CONSTRAINT biometric_devices_pkey PRIMARY KEY (id);


--
-- TOC entry 5180 (class 2606 OID 22701)
-- Name: branch_devices branch_devices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch_devices
    ADD CONSTRAINT branch_devices_pkey PRIMARY KEY (branch_id, device_id);


--
-- TOC entry 5174 (class 2606 OID 22651)
-- Name: device_membership device_membership_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_membership
    ADD CONSTRAINT device_membership_pkey PRIMARY KEY (id);


--
-- TOC entry 5176 (class 2606 OID 22653)
-- Name: device_membership device_membership_user_id_device_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_membership
    ADD CONSTRAINT device_membership_user_id_device_id_key UNIQUE (user_id, device_id);


--
-- TOC entry 5182 (class 2606 OID 22728)
-- Name: device_shift_groups device_shift_groups_device_id_group_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_shift_groups
    ADD CONSTRAINT device_shift_groups_device_id_group_id_key UNIQUE (device_id, group_id);


--
-- TOC entry 5184 (class 2606 OID 22726)
-- Name: device_shift_groups device_shift_groups_device_id_shift_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_shift_groups
    ADD CONSTRAINT device_shift_groups_device_id_shift_id_key UNIQUE (device_id, shift_id);


--
-- TOC entry 5186 (class 2606 OID 22724)
-- Name: device_shift_groups device_shift_groups_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_shift_groups
    ADD CONSTRAINT device_shift_groups_pkey PRIMARY KEY (id);


--
-- TOC entry 5137 (class 2606 OID 22247)
-- Name: device_sync_logs device_sync_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_sync_logs
    ADD CONSTRAINT device_sync_logs_pkey PRIMARY KEY (id);


--
-- TOC entry 5143 (class 2606 OID 22296)
-- Name: diet_plan_details diet_plan_details_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plan_details
    ADD CONSTRAINT diet_plan_details_pkey PRIMARY KEY (id);


--
-- TOC entry 5141 (class 2606 OID 22277)
-- Name: diet_plans diet_plans_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plans
    ADD CONSTRAINT diet_plans_pkey PRIMARY KEY (id);


--
-- TOC entry 5147 (class 2606 OID 22348)
-- Name: exercise_library exercise_library_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exercise_library
    ADD CONSTRAINT exercise_library_pkey PRIMARY KEY (id);


--
-- TOC entry 5139 (class 2606 OID 22262)
-- Name: food_library food_library_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.food_library
    ADD CONSTRAINT food_library_pkey PRIMARY KEY (id);


--
-- TOC entry 5104 (class 2606 OID 22077)
-- Name: gym_branches gym_branches_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gym_branches
    ADD CONSTRAINT gym_branches_code_key UNIQUE (code);


--
-- TOC entry 5106 (class 2606 OID 22075)
-- Name: gym_branches gym_branches_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gym_branches
    ADD CONSTRAINT gym_branches_pkey PRIMARY KEY (id);


--
-- TOC entry 5125 (class 2606 OID 22185)
-- Name: invoices invoices_invoice_number_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_invoice_number_key UNIQUE (invoice_number);


--
-- TOC entry 5127 (class 2606 OID 22183)
-- Name: invoices invoices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_pkey PRIMARY KEY (id);


--
-- TOC entry 5145 (class 2606 OID 22319)
-- Name: member_diet_assignments member_diet_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_diet_assignments
    ADD CONSTRAINT member_diet_assignments_pkey PRIMARY KEY (id);


--
-- TOC entry 5153 (class 2606 OID 22406)
-- Name: member_workout_assignments member_workout_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_workout_assignments
    ADD CONSTRAINT member_workout_assignments_pkey PRIMARY KEY (id);


--
-- TOC entry 5116 (class 2606 OID 22132)
-- Name: packages packages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages
    ADD CONSTRAINT packages_pkey PRIMARY KEY (id);


--
-- TOC entry 5130 (class 2606 OID 22207)
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (id);


--
-- TOC entry 5162 (class 2606 OID 22550)
-- Name: permissions permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_pkey PRIMARY KEY (id);


--
-- TOC entry 5164 (class 2606 OID 22552)
-- Name: permissions permissions_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_slug_key UNIQUE (slug);


--
-- TOC entry 5166 (class 2606 OID 22560)
-- Name: role_permissions role_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_pkey PRIMARY KEY (role_id, permission_id);


--
-- TOC entry 5158 (class 2606 OID 22511)
-- Name: roles roles_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_name_key UNIQUE (name);


--
-- TOC entry 5160 (class 2606 OID 22509)
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- TOC entry 5170 (class 2606 OID 22609)
-- Name: shifts shifts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shifts
    ADD CONSTRAINT shifts_pkey PRIMARY KEY (id);


--
-- TOC entry 5156 (class 2606 OID 22444)
-- Name: subscription_freezes subscription_freezes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_freezes
    ADD CONSTRAINT subscription_freezes_pkey PRIMARY KEY (id);


--
-- TOC entry 5120 (class 2606 OID 22154)
-- Name: subscriptions subscriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscriptions
    ADD CONSTRAINT subscriptions_pkey PRIMARY KEY (id);


--
-- TOC entry 5168 (class 2606 OID 22583)
-- Name: user_branch_access user_branch_access_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branch_access
    ADD CONSTRAINT user_branch_access_pkey PRIMARY KEY (user_id, branch_id);


--
-- TOC entry 5178 (class 2606 OID 22677)
-- Name: user_branches user_branches_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branches
    ADD CONSTRAINT user_branches_pkey PRIMARY KEY (user_id, branch_id);


--
-- TOC entry 5112 (class 2606 OID 22096)
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- TOC entry 5114 (class 2606 OID 22094)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 5151 (class 2606 OID 22383)
-- Name: workout_plan_details workout_plan_details_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plan_details
    ADD CONSTRAINT workout_plan_details_pkey PRIMARY KEY (id);


--
-- TOC entry 5149 (class 2606 OID 22361)
-- Name: workout_plans workout_plans_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plans
    ADD CONSTRAINT workout_plans_pkey PRIMARY KEY (id);


--
-- TOC entry 5133 (class 1259 OID 22429)
-- Name: idx_attendance_branch; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_attendance_branch ON public.attendance_logs USING btree (branch_id);


--
-- TOC entry 5134 (class 1259 OID 22430)
-- Name: idx_attendance_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_attendance_time ON public.attendance_logs USING btree (punch_time);


--
-- TOC entry 5135 (class 1259 OID 22428)
-- Name: idx_attendance_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_attendance_user ON public.attendance_logs USING btree (user_id);


--
-- TOC entry 5121 (class 1259 OID 22455)
-- Name: idx_invoices_invoice_number; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_invoices_invoice_number ON public.invoices USING btree (invoice_number);


--
-- TOC entry 5122 (class 1259 OID 22454)
-- Name: idx_invoices_subscription_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_invoices_subscription_id ON public.invoices USING btree (subscription_id);


--
-- TOC entry 5123 (class 1259 OID 22453)
-- Name: idx_invoices_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_invoices_user_id ON public.invoices USING btree (user_id);


--
-- TOC entry 5128 (class 1259 OID 22456)
-- Name: idx_payments_invoice_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payments_invoice_id ON public.payments USING btree (invoice_id);


--
-- TOC entry 5154 (class 1259 OID 22450)
-- Name: idx_subscription_freezes_subscription_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_subscription_freezes_subscription_id ON public.subscription_freezes USING btree (subscription_id);


--
-- TOC entry 5117 (class 1259 OID 22427)
-- Name: idx_subscriptions_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_subscriptions_status ON public.subscriptions USING btree (status);


--
-- TOC entry 5118 (class 1259 OID 22426)
-- Name: idx_subscriptions_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_subscriptions_user ON public.subscriptions USING btree (user_id);


--
-- TOC entry 5107 (class 1259 OID 22425)
-- Name: idx_users_branch; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_branch ON public.users USING btree (home_branch_id);


--
-- TOC entry 5108 (class 1259 OID 22422)
-- Name: idx_users_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_email ON public.users USING btree (email);


--
-- TOC entry 5109 (class 1259 OID 22424)
-- Name: idx_users_member_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_member_type ON public.users USING btree (member_type);


--
-- TOC entry 5110 (class 1259 OID 22423)
-- Name: idx_users_role; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_role ON public.users USING btree (role);


--
-- TOC entry 5233 (class 2620 OID 22664)
-- Name: device_membership update_device_membership_modtime; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_device_membership_modtime BEFORE UPDATE ON public.device_membership FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5230 (class 2620 OID 22283)
-- Name: diet_plans update_diet_plans_modtime; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_diet_plans_modtime BEFORE UPDATE ON public.diet_plans FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5227 (class 2620 OID 22078)
-- Name: gym_branches update_gym_branches_modtime; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_gym_branches_modtime BEFORE UPDATE ON public.gym_branches FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5232 (class 2620 OID 22615)
-- Name: shifts update_shifts_modtime; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_shifts_modtime BEFORE UPDATE ON public.shifts FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5229 (class 2620 OID 22165)
-- Name: subscriptions update_subscriptions_modtime; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_subscriptions_modtime BEFORE UPDATE ON public.subscriptions FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5228 (class 2620 OID 22102)
-- Name: users update_users_modtime; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_users_modtime BEFORE UPDATE ON public.users FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5231 (class 2620 OID 22367)
-- Name: workout_plans update_workout_plans_modtime; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_workout_plans_modtime BEFORE UPDATE ON public.workout_plans FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5196 (class 2606 OID 22232)
-- Name: attendance_logs attendance_logs_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT attendance_logs_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id);


--
-- TOC entry 5197 (class 2606 OID 22227)
-- Name: attendance_logs attendance_logs_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT attendance_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5216 (class 2606 OID 22631)
-- Name: biometric_devices biometric_devices_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.biometric_devices
    ADD CONSTRAINT biometric_devices_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id);


--
-- TOC entry 5223 (class 2606 OID 22702)
-- Name: branch_devices branch_devices_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch_devices
    ADD CONSTRAINT branch_devices_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id) ON DELETE CASCADE;


--
-- TOC entry 5224 (class 2606 OID 22707)
-- Name: branch_devices branch_devices_device_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch_devices
    ADD CONSTRAINT branch_devices_device_id_fkey FOREIGN KEY (device_id) REFERENCES public.biometric_devices(id) ON DELETE CASCADE;


--
-- TOC entry 5217 (class 2606 OID 22659)
-- Name: device_membership device_membership_device_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_membership
    ADD CONSTRAINT device_membership_device_id_fkey FOREIGN KEY (device_id) REFERENCES public.biometric_devices(id);


--
-- TOC entry 5218 (class 2606 OID 22739)
-- Name: device_membership device_membership_shift_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_membership
    ADD CONSTRAINT device_membership_shift_id_fkey FOREIGN KEY (shift_id) REFERENCES public.shifts(id);


--
-- TOC entry 5219 (class 2606 OID 22654)
-- Name: device_membership device_membership_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_membership
    ADD CONSTRAINT device_membership_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5225 (class 2606 OID 22729)
-- Name: device_shift_groups device_shift_groups_device_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_shift_groups
    ADD CONSTRAINT device_shift_groups_device_id_fkey FOREIGN KEY (device_id) REFERENCES public.biometric_devices(id) ON DELETE CASCADE;


--
-- TOC entry 5226 (class 2606 OID 22734)
-- Name: device_shift_groups device_shift_groups_shift_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_shift_groups
    ADD CONSTRAINT device_shift_groups_shift_id_fkey FOREIGN KEY (shift_id) REFERENCES public.shifts(id) ON DELETE CASCADE;


--
-- TOC entry 5199 (class 2606 OID 22297)
-- Name: diet_plan_details diet_plan_details_diet_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plan_details
    ADD CONSTRAINT diet_plan_details_diet_plan_id_fkey FOREIGN KEY (diet_plan_id) REFERENCES public.diet_plans(id) ON DELETE CASCADE;


--
-- TOC entry 5200 (class 2606 OID 22302)
-- Name: diet_plan_details diet_plan_details_food_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plan_details
    ADD CONSTRAINT diet_plan_details_food_id_fkey FOREIGN KEY (food_id) REFERENCES public.food_library(id);


--
-- TOC entry 5198 (class 2606 OID 22278)
-- Name: diet_plans diet_plans_creator_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diet_plans
    ADD CONSTRAINT diet_plans_creator_id_fkey FOREIGN KEY (creator_id) REFERENCES public.users(id);


--
-- TOC entry 5193 (class 2606 OID 22191)
-- Name: invoices invoices_subscription_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_subscription_id_fkey FOREIGN KEY (subscription_id) REFERENCES public.subscriptions(id);


--
-- TOC entry 5194 (class 2606 OID 22186)
-- Name: invoices invoices_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5201 (class 2606 OID 22330)
-- Name: member_diet_assignments member_diet_assignments_assigned_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_diet_assignments
    ADD CONSTRAINT member_diet_assignments_assigned_by_fkey FOREIGN KEY (assigned_by) REFERENCES public.users(id);


--
-- TOC entry 5202 (class 2606 OID 22325)
-- Name: member_diet_assignments member_diet_assignments_diet_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_diet_assignments
    ADD CONSTRAINT member_diet_assignments_diet_plan_id_fkey FOREIGN KEY (diet_plan_id) REFERENCES public.diet_plans(id);


--
-- TOC entry 5203 (class 2606 OID 22320)
-- Name: member_diet_assignments member_diet_assignments_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_diet_assignments
    ADD CONSTRAINT member_diet_assignments_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5207 (class 2606 OID 22417)
-- Name: member_workout_assignments member_workout_assignments_assigned_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_workout_assignments
    ADD CONSTRAINT member_workout_assignments_assigned_by_fkey FOREIGN KEY (assigned_by) REFERENCES public.users(id);


--
-- TOC entry 5208 (class 2606 OID 22407)
-- Name: member_workout_assignments member_workout_assignments_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_workout_assignments
    ADD CONSTRAINT member_workout_assignments_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5209 (class 2606 OID 22412)
-- Name: member_workout_assignments member_workout_assignments_workout_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_workout_assignments
    ADD CONSTRAINT member_workout_assignments_workout_plan_id_fkey FOREIGN KEY (workout_plan_id) REFERENCES public.workout_plans(id);


--
-- TOC entry 5190 (class 2606 OID 22133)
-- Name: packages packages_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages
    ADD CONSTRAINT packages_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id);


--
-- TOC entry 5195 (class 2606 OID 22208)
-- Name: payments payments_invoice_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_invoice_id_fkey FOREIGN KEY (invoice_id) REFERENCES public.invoices(id);


--
-- TOC entry 5211 (class 2606 OID 22566)
-- Name: role_permissions role_permissions_permission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_permission_id_fkey FOREIGN KEY (permission_id) REFERENCES public.permissions(id) ON DELETE CASCADE;


--
-- TOC entry 5212 (class 2606 OID 22561)
-- Name: role_permissions role_permissions_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- TOC entry 5215 (class 2606 OID 22610)
-- Name: shifts shifts_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shifts
    ADD CONSTRAINT shifts_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id);


--
-- TOC entry 5210 (class 2606 OID 22445)
-- Name: subscription_freezes subscription_freezes_subscription_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_freezes
    ADD CONSTRAINT subscription_freezes_subscription_id_fkey FOREIGN KEY (subscription_id) REFERENCES public.subscriptions(id);


--
-- TOC entry 5191 (class 2606 OID 22160)
-- Name: subscriptions subscriptions_package_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscriptions
    ADD CONSTRAINT subscriptions_package_id_fkey FOREIGN KEY (package_id) REFERENCES public.packages(id);


--
-- TOC entry 5192 (class 2606 OID 22155)
-- Name: subscriptions subscriptions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscriptions
    ADD CONSTRAINT subscriptions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5213 (class 2606 OID 22589)
-- Name: user_branch_access user_branch_access_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branch_access
    ADD CONSTRAINT user_branch_access_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id) ON DELETE CASCADE;


--
-- TOC entry 5214 (class 2606 OID 22584)
-- Name: user_branch_access user_branch_access_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branch_access
    ADD CONSTRAINT user_branch_access_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 5220 (class 2606 OID 22688)
-- Name: user_branches user_branches_assigned_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branches
    ADD CONSTRAINT user_branches_assigned_by_fkey FOREIGN KEY (assigned_by) REFERENCES public.users(id);


--
-- TOC entry 5221 (class 2606 OID 22683)
-- Name: user_branches user_branches_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branches
    ADD CONSTRAINT user_branches_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id) ON DELETE CASCADE;


--
-- TOC entry 5222 (class 2606 OID 22678)
-- Name: user_branches user_branches_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_branches
    ADD CONSTRAINT user_branches_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 5187 (class 2606 OID 22097)
-- Name: users users_home_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_home_branch_id_fkey FOREIGN KEY (home_branch_id) REFERENCES public.gym_branches(id);


--
-- TOC entry 5188 (class 2606 OID 22530)
-- Name: users users_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- TOC entry 5189 (class 2606 OID 22665)
-- Name: users users_shift_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_shift_id_fkey FOREIGN KEY (shift_id) REFERENCES public.shifts(id);


--
-- TOC entry 5205 (class 2606 OID 22389)
-- Name: workout_plan_details workout_plan_details_exercise_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plan_details
    ADD CONSTRAINT workout_plan_details_exercise_id_fkey FOREIGN KEY (exercise_id) REFERENCES public.exercise_library(id);


--
-- TOC entry 5206 (class 2606 OID 22384)
-- Name: workout_plan_details workout_plan_details_workout_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plan_details
    ADD CONSTRAINT workout_plan_details_workout_plan_id_fkey FOREIGN KEY (workout_plan_id) REFERENCES public.workout_plans(id) ON DELETE CASCADE;


--
-- TOC entry 5204 (class 2606 OID 22362)
-- Name: workout_plans workout_plans_creator_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_plans
    ADD CONSTRAINT workout_plans_creator_id_fkey FOREIGN KEY (creator_id) REFERENCES public.users(id);


-- Completed on 2026-01-05 15:06:27

--
-- PostgreSQL database dump complete
--

\unrestrict 7BWajEtrrKnX1PYqwbkCFABYJ19Y4CmhiQ52eJaLa6lAnbMbleye6Qpftkm0aVx

