--
-- PostgreSQL database dump
--

\restrict vIh8gs1U0cQc4CZEMnEZfe7lop1ZGUA3J4bxgdaijgQHIfPyukIyhmQl5GDbvyV

-- Dumped from database version 18.1
-- Dumped by pg_dump version 18.0

-- Started on 2026-01-01 18:30:09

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
-- TOC entry 5345 (class 1262 OID 21987)
-- Name: gym_erp; Type: DATABASE; Schema: -; Owner: postgres
--

CREATE DATABASE gym_erp WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'English_India.1252';


ALTER DATABASE gym_erp OWNER TO postgres;

\unrestrict vIh8gs1U0cQc4CZEMnEZfe7lop1ZGUA3J4bxgdaijgQHIfPyukIyhmQl5GDbvyV
\connect gym_erp
\restrict vIh8gs1U0cQc4CZEMnEZfe7lop1ZGUA3J4bxgdaijgQHIfPyukIyhmQl5GDbvyV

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
-- TOC entry 910 (class 1247 OID 22044)
-- Name: day_of_week; Type: TYPE; Schema: public; Owner: postgres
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


ALTER TYPE public.day_of_week OWNER TO postgres;

--
-- TOC entry 898 (class 1247 OID 22006)
-- Name: gender_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.gender_type AS ENUM (
    'Male',
    'Female',
    'Other'
);


ALTER TYPE public.gender_type OWNER TO postgres;

--
-- TOC entry 895 (class 1247 OID 21998)
-- Name: member_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.member_type AS ENUM (
    'Student',
    'Employee',
    'Relative'
);


ALTER TYPE public.member_type OWNER TO postgres;

--
-- TOC entry 904 (class 1247 OID 22024)
-- Name: payment_method; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.payment_method AS ENUM (
    'cash',
    'card',
    'upi',
    'bank_transfer'
);


ALTER TYPE public.payment_method OWNER TO postgres;

--
-- TOC entry 901 (class 1247 OID 22014)
-- Name: sub_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.sub_status AS ENUM (
    'active',
    'frozen',
    'expired',
    'cancelled'
);


ALTER TYPE public.sub_status OWNER TO postgres;

--
-- TOC entry 907 (class 1247 OID 22034)
-- Name: unit_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.unit_type AS ENUM (
    'g',
    'ml',
    'piece',
    'cup'
);


ALTER TYPE public.unit_type OWNER TO postgres;

--
-- TOC entry 892 (class 1247 OID 21989)
-- Name: user_role; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.user_role AS ENUM (
    'super_admin',
    'branch_manager',
    'trainer',
    'member'
);


ALTER TYPE public.user_role OWNER TO postgres;

--
-- TOC entry 259 (class 1255 OID 22059)
-- Name: update_updated_at_column(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.update_updated_at_column() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  NEW.updated_at = CURRENT_TIMESTAMP;
  RETURN NEW;
END;
$$;


ALTER FUNCTION public.update_updated_at_column() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 232 (class 1259 OID 22214)
-- Name: attendance_logs; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.attendance_logs OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 22213)
-- Name: attendance_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.attendance_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.attendance_logs_id_seq OWNER TO postgres;

--
-- TOC entry 5346 (class 0 OID 0)
-- Dependencies: 231
-- Name: attendance_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.attendance_logs_id_seq OWNED BY public.attendance_logs.id;


--
-- TOC entry 234 (class 1259 OID 22238)
-- Name: device_sync_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.device_sync_logs (
    id integer NOT NULL,
    biometric_id character varying(50),
    command_type character varying(50),
    status character varying(20),
    response_message text,
    synced_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.device_sync_logs OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 22237)
-- Name: device_sync_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.device_sync_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.device_sync_logs_id_seq OWNER TO postgres;

--
-- TOC entry 5347 (class 0 OID 0)
-- Dependencies: 233
-- Name: device_sync_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.device_sync_logs_id_seq OWNED BY public.device_sync_logs.id;


--
-- TOC entry 240 (class 1259 OID 22285)
-- Name: diet_plan_details; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.diet_plan_details OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 22284)
-- Name: diet_plan_details_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.diet_plan_details_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.diet_plan_details_id_seq OWNER TO postgres;

--
-- TOC entry 5348 (class 0 OID 0)
-- Dependencies: 239
-- Name: diet_plan_details_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.diet_plan_details_id_seq OWNED BY public.diet_plan_details.id;


--
-- TOC entry 238 (class 1259 OID 22264)
-- Name: diet_plans; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.diet_plans OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 22263)
-- Name: diet_plans_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.diet_plans_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.diet_plans_id_seq OWNER TO postgres;

--
-- TOC entry 5349 (class 0 OID 0)
-- Dependencies: 237
-- Name: diet_plans_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.diet_plans_id_seq OWNED BY public.diet_plans.id;


--
-- TOC entry 244 (class 1259 OID 22336)
-- Name: exercise_library; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.exercise_library OWNER TO postgres;

--
-- TOC entry 243 (class 1259 OID 22335)
-- Name: exercise_library_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.exercise_library_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.exercise_library_id_seq OWNER TO postgres;

--
-- TOC entry 5350 (class 0 OID 0)
-- Dependencies: 243
-- Name: exercise_library_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.exercise_library_id_seq OWNED BY public.exercise_library.id;


--
-- TOC entry 236 (class 1259 OID 22249)
-- Name: food_library; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.food_library OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 22248)
-- Name: food_library_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.food_library_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.food_library_id_seq OWNER TO postgres;

--
-- TOC entry 5351 (class 0 OID 0)
-- Dependencies: 235
-- Name: food_library_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.food_library_id_seq OWNED BY public.food_library.id;


--
-- TOC entry 220 (class 1259 OID 22061)
-- Name: gym_branches; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.gym_branches OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 22060)
-- Name: gym_branches_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.gym_branches_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.gym_branches_id_seq OWNER TO postgres;

--
-- TOC entry 5352 (class 0 OID 0)
-- Dependencies: 219
-- Name: gym_branches_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.gym_branches_id_seq OWNED BY public.gym_branches.id;


--
-- TOC entry 228 (class 1259 OID 22167)
-- Name: invoices; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.invoices OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 22166)
-- Name: invoices_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.invoices_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.invoices_id_seq OWNER TO postgres;

--
-- TOC entry 5353 (class 0 OID 0)
-- Dependencies: 227
-- Name: invoices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.invoices_id_seq OWNED BY public.invoices.id;


--
-- TOC entry 242 (class 1259 OID 22308)
-- Name: member_diet_assignments; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.member_diet_assignments OWNER TO postgres;

--
-- TOC entry 241 (class 1259 OID 22307)
-- Name: member_diet_assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.member_diet_assignments_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.member_diet_assignments_id_seq OWNER TO postgres;

--
-- TOC entry 5354 (class 0 OID 0)
-- Dependencies: 241
-- Name: member_diet_assignments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.member_diet_assignments_id_seq OWNED BY public.member_diet_assignments.id;


--
-- TOC entry 250 (class 1259 OID 22395)
-- Name: member_workout_assignments; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.member_workout_assignments OWNER TO postgres;

--
-- TOC entry 249 (class 1259 OID 22394)
-- Name: member_workout_assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.member_workout_assignments_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.member_workout_assignments_id_seq OWNER TO postgres;

--
-- TOC entry 5355 (class 0 OID 0)
-- Dependencies: 249
-- Name: member_workout_assignments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.member_workout_assignments_id_seq OWNED BY public.member_workout_assignments.id;


--
-- TOC entry 224 (class 1259 OID 22118)
-- Name: packages; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.packages OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 22117)
-- Name: packages_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.packages_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.packages_id_seq OWNER TO postgres;

--
-- TOC entry 5356 (class 0 OID 0)
-- Dependencies: 223
-- Name: packages_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.packages_id_seq OWNED BY public.packages.id;


--
-- TOC entry 230 (class 1259 OID 22197)
-- Name: payments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.payments (
    id integer NOT NULL,
    invoice_id integer NOT NULL,
    amount numeric(10,2) NOT NULL,
    method public.payment_method NOT NULL,
    transaction_ref character varying(100),
    paid_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.payments OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 22196)
-- Name: payments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.payments_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.payments_id_seq OWNER TO postgres;

--
-- TOC entry 5357 (class 0 OID 0)
-- Dependencies: 229
-- Name: payments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.payments_id_seq OWNED BY public.payments.id;


--
-- TOC entry 256 (class 1259 OID 22536)
-- Name: permissions; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.permissions OWNER TO postgres;

--
-- TOC entry 255 (class 1259 OID 22535)
-- Name: permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.permissions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.permissions_id_seq OWNER TO postgres;

--
-- TOC entry 5358 (class 0 OID 0)
-- Dependencies: 255
-- Name: permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.permissions_id_seq OWNED BY public.permissions.id;


--
-- TOC entry 257 (class 1259 OID 22553)
-- Name: role_permissions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.role_permissions (
    role_id integer NOT NULL,
    permission_id integer NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.role_permissions OWNER TO postgres;

--
-- TOC entry 254 (class 1259 OID 22497)
-- Name: roles; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.roles OWNER TO postgres;

--
-- TOC entry 253 (class 1259 OID 22496)
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.roles_id_seq OWNER TO postgres;

--
-- TOC entry 5359 (class 0 OID 0)
-- Dependencies: 253
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- TOC entry 252 (class 1259 OID 22433)
-- Name: subscription_freezes; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.subscription_freezes OWNER TO postgres;

--
-- TOC entry 251 (class 1259 OID 22432)
-- Name: subscription_freezes_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.subscription_freezes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.subscription_freezes_id_seq OWNER TO postgres;

--
-- TOC entry 5360 (class 0 OID 0)
-- Dependencies: 251
-- Name: subscription_freezes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.subscription_freezes_id_seq OWNED BY public.subscription_freezes.id;


--
-- TOC entry 226 (class 1259 OID 22139)
-- Name: subscriptions; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.subscriptions OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 22138)
-- Name: subscriptions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.subscriptions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.subscriptions_id_seq OWNER TO postgres;

--
-- TOC entry 5361 (class 0 OID 0)
-- Dependencies: 225
-- Name: subscriptions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.subscriptions_id_seq OWNED BY public.subscriptions.id;


--
-- TOC entry 258 (class 1259 OID 22576)
-- Name: user_branch_access; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_branch_access (
    user_id integer NOT NULL,
    branch_id integer NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.user_branch_access OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 22080)
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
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
    role_id integer
);


ALTER TABLE public.users OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 22079)
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_id_seq OWNER TO postgres;

--
-- TOC entry 5362 (class 0 OID 0)
-- Dependencies: 221
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- TOC entry 248 (class 1259 OID 22369)
-- Name: workout_plan_details; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.workout_plan_details OWNER TO postgres;

--
-- TOC entry 247 (class 1259 OID 22368)
-- Name: workout_plan_details_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.workout_plan_details_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.workout_plan_details_id_seq OWNER TO postgres;

--
-- TOC entry 5363 (class 0 OID 0)
-- Dependencies: 247
-- Name: workout_plan_details_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.workout_plan_details_id_seq OWNED BY public.workout_plan_details.id;


--
-- TOC entry 246 (class 1259 OID 22350)
-- Name: workout_plans; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.workout_plans OWNER TO postgres;

--
-- TOC entry 245 (class 1259 OID 22349)
-- Name: workout_plans_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.workout_plans_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.workout_plans_id_seq OWNER TO postgres;

--
-- TOC entry 5364 (class 0 OID 0)
-- Dependencies: 245
-- Name: workout_plans_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.workout_plans_id_seq OWNED BY public.workout_plans.id;


--
-- TOC entry 5004 (class 2604 OID 22217)
-- Name: attendance_logs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_logs ALTER COLUMN id SET DEFAULT nextval('public.attendance_logs_id_seq'::regclass);


--
-- TOC entry 5009 (class 2604 OID 22241)
-- Name: device_sync_logs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.device_sync_logs ALTER COLUMN id SET DEFAULT nextval('public.device_sync_logs_id_seq'::regclass);


--
-- TOC entry 5023 (class 2604 OID 22288)
-- Name: diet_plan_details id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.diet_plan_details ALTER COLUMN id SET DEFAULT nextval('public.diet_plan_details_id_seq'::regclass);


--
-- TOC entry 5018 (class 2604 OID 22267)
-- Name: diet_plans id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.diet_plans ALTER COLUMN id SET DEFAULT nextval('public.diet_plans_id_seq'::regclass);


--
-- TOC entry 5027 (class 2604 OID 22339)
-- Name: exercise_library id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.exercise_library ALTER COLUMN id SET DEFAULT nextval('public.exercise_library_id_seq'::regclass);


--
-- TOC entry 5011 (class 2604 OID 22252)
-- Name: food_library id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.food_library ALTER COLUMN id SET DEFAULT nextval('public.food_library_id_seq'::regclass);


--
-- TOC entry 4976 (class 2604 OID 22064)
-- Name: gym_branches id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.gym_branches ALTER COLUMN id SET DEFAULT nextval('public.gym_branches_id_seq'::regclass);


--
-- TOC entry 4994 (class 2604 OID 22170)
-- Name: invoices id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.invoices ALTER COLUMN id SET DEFAULT nextval('public.invoices_id_seq'::regclass);


--
-- TOC entry 5024 (class 2604 OID 22311)
-- Name: member_diet_assignments id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.member_diet_assignments ALTER COLUMN id SET DEFAULT nextval('public.member_diet_assignments_id_seq'::regclass);


--
-- TOC entry 5040 (class 2604 OID 22398)
-- Name: member_workout_assignments id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.member_workout_assignments ALTER COLUMN id SET DEFAULT nextval('public.member_workout_assignments_id_seq'::regclass);


--
-- TOC entry 4986 (class 2604 OID 22121)
-- Name: packages id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.packages ALTER COLUMN id SET DEFAULT nextval('public.packages_id_seq'::regclass);


--
-- TOC entry 5002 (class 2604 OID 22200)
-- Name: payments id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payments ALTER COLUMN id SET DEFAULT nextval('public.payments_id_seq'::regclass);


--
-- TOC entry 5049 (class 2604 OID 22539)
-- Name: permissions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permissions ALTER COLUMN id SET DEFAULT nextval('public.permissions_id_seq'::regclass);


--
-- TOC entry 5045 (class 2604 OID 22500)
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- TOC entry 5043 (class 2604 OID 22436)
-- Name: subscription_freezes id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.subscription_freezes ALTER COLUMN id SET DEFAULT nextval('public.subscription_freezes_id_seq'::regclass);


--
-- TOC entry 4990 (class 2604 OID 22142)
-- Name: subscriptions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.subscriptions ALTER COLUMN id SET DEFAULT nextval('public.subscriptions_id_seq'::regclass);


--
-- TOC entry 4981 (class 2604 OID 22083)
-- Name: users id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- TOC entry 5036 (class 2604 OID 22372)
-- Name: workout_plan_details id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workout_plan_details ALTER COLUMN id SET DEFAULT nextval('public.workout_plan_details_id_seq'::regclass);


--
-- TOC entry 5031 (class 2604 OID 22353)
-- Name: workout_plans id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workout_plans ALTER COLUMN id SET DEFAULT nextval('public.workout_plans_id_seq'::regclass);


--
-- TOC entry 5313 (class 0 OID 22214)
-- Dependencies: 232
-- Data for Name: attendance_logs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.attendance_logs (id, user_id, branch_id, biometric_id, punch_time, direction, is_synced, created_at) FROM stdin;
\.


--
-- TOC entry 5315 (class 0 OID 22238)
-- Dependencies: 234
-- Data for Name: device_sync_logs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.device_sync_logs (id, biometric_id, command_type, status, response_message, synced_at) FROM stdin;
\.


--
-- TOC entry 5321 (class 0 OID 22285)
-- Dependencies: 240
-- Data for Name: diet_plan_details; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.diet_plan_details (id, diet_plan_id, food_id, custom_food_name, day_name, meal_time, quantity_amount, quantity_unit, instructions, sort_order) FROM stdin;
\.


--
-- TOC entry 5319 (class 0 OID 22264)
-- Dependencies: 238
-- Data for Name: diet_plans; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.diet_plans (id, name, creator_id, target_calories, description, status, priority, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 5325 (class 0 OID 22336)
-- Dependencies: 244
-- Data for Name: exercise_library; Type: TABLE DATA; Schema: public; Owner: postgres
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
-- TOC entry 5317 (class 0 OID 22249)
-- Dependencies: 236
-- Data for Name: food_library; Type: TABLE DATA; Schema: public; Owner: postgres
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
-- TOC entry 5301 (class 0 OID 22061)
-- Dependencies: 220
-- Data for Name: gym_branches; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.gym_branches (id, name, code, address, phone, email, manager_name, status, priority, created_at, updated_at) FROM stdin;
1	Main Campus Gym	MAIN-GYM	University Main Campus, Building A	+91-1234567890	main@gym.edu	Rajesh Kumar	t	0	2025-12-27 13:26:10.215912+05:30	2025-12-27 13:26:10.215912+05:30
2	Hostel Gym	HOSTEL-GYM	Student Hostel Complex, Block B	+91-1234567891	hostel@gym.edu	Priya Sharma	t	0	2025-12-27 13:26:10.215912+05:30	2025-12-27 13:26:10.215912+05:30
3	Faculty Gym	FACULTY-GYM	Faculty Residential Area	+91-1234567892	faculty@gym.edu	Amit Patel	t	0	2025-12-27 13:26:10.215912+05:30	2025-12-27 13:26:10.215912+05:30
\.


--
-- TOC entry 5309 (class 0 OID 22167)
-- Dependencies: 228
-- Data for Name: invoices; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.invoices (id, invoice_number, user_id, subscription_id, subtotal, tax_amount, discount_amount, total_amount, paid_amount, status, generated_at, taxes) FROM stdin;
1	INV-20251229-0001	6	4	5000.00	0.00	1000.00	4000.00	4000.00	Paid	2025-12-29 18:23:45.072202+05:30	[]
2	INV-20251229-0002	7	5	1350.00	0.00	499.98	850.02	850.02	Paid	2025-12-29 18:26:47.190914+05:30	[]
3	INV-20251230-0001	9	6	5000.00	0.00	1000.00	4000.00	4000.00	Paid	2025-12-30 10:39:19.967757+05:30	[]
\.


--
-- TOC entry 5323 (class 0 OID 22308)
-- Dependencies: 242
-- Data for Name: member_diet_assignments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.member_diet_assignments (id, user_id, diet_plan_id, assigned_by, start_date, end_date, is_active, created_at) FROM stdin;
\.


--
-- TOC entry 5331 (class 0 OID 22395)
-- Dependencies: 250
-- Data for Name: member_workout_assignments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.member_workout_assignments (id, user_id, workout_plan_id, assigned_by, start_date, end_date, is_active, created_at) FROM stdin;
\.


--
-- TOC entry 5305 (class 0 OID 22118)
-- Dependencies: 224
-- Data for Name: packages; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.packages (id, branch_id, name, duration_days, base_price, description, status, priority, created_at) FROM stdin;
2	1	Quarterly Premium	90	1350.00	Premium access with trainer support for 90 days	t	0	2025-12-27 13:26:10.476547+05:30
3	1	Annual Gold	365	5000.00	Complete access with diet and workout plans	t	0	2025-12-27 13:26:10.476547+05:30
5	2	Hostel Semester	180	1500.00	Full semester access for students	t	0	2025-12-27 13:26:10.476547+05:30
1	1	Monthly Basic	30	650.00	Basic gym access for 30 days	t	0	2025-12-27 13:26:10.476547+05:30
4	2	Hostel Monthly	30	300.00	Special student rate for hostel gym	t	0	2025-12-27 13:26:10.476547+05:30
\.


--
-- TOC entry 5311 (class 0 OID 22197)
-- Dependencies: 230
-- Data for Name: payments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.payments (id, invoice_id, amount, method, transaction_ref, paid_at) FROM stdin;
1	1	4000.00	cash	\N	2025-12-29 18:23:45.072202+05:30
2	2	850.02	cash	\N	2025-12-29 18:26:47.190914+05:30
3	3	4000.00	cash	\N	2025-12-30 10:39:19.967757+05:30
\.


--
-- TOC entry 5337 (class 0 OID 22536)
-- Dependencies: 256
-- Data for Name: permissions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.permissions (id, slug, resource, action, description, status, created_at, updated_at) FROM stdin;
2	biometric.sync	biometric	sync	Sync biometric devices	t	2025-12-30 17:39:32.669385+05:30	2025-12-30 17:39:32.669385+05:30
3	biometric.read	biometric	read	View biometric devices and logs	t	2025-12-30 17:39:32.669385+05:30	2025-12-30 17:39:32.669385+05:30
4	biometric.create	biometric	create	Register biometric devices	t	2025-12-30 17:39:32.669385+05:30	2025-12-30 17:39:32.669385+05:30
5	biometric.block	biometric	block	Block/Unblock users	t	2025-12-30 17:39:32.669385+05:30	2025-12-30 17:39:32.669385+05:30
6	report.read	report	read	View reports	t	2025-12-30 17:39:32.669385+05:30	2025-12-30 17:39:32.669385+05:30
7	branch.view	branch	view	View branch details	t	2025-12-30 17:39:32.669385+05:30	2025-12-30 17:39:32.669385+05:30
8	member.view	member	view	View members	t	2025-12-30 17:39:32.669385+05:30	2025-12-30 17:39:32.669385+05:30
15	member.update	member	update	Permission to update member	t	2025-12-30 17:47:56.792314+05:30	2025-12-30 17:47:56.792314+05:30
17	package.create	package	create	Permission to create package	t	2025-12-30 17:47:56.793543+05:30	2025-12-30 17:47:56.793543+05:30
116	invoice.create	invoice	create	Permission to create invoice	t	2025-12-30 18:21:44.456108+05:30	2025-12-30 18:21:44.456108+05:30
9	branch.create	branch	create	Permission to create branch	t	2025-12-30 17:47:56.780044+05:30	2025-12-30 17:47:56.780044+05:30
18	package.read	package	read	Permission to read package	t	2025-12-30 17:47:56.794066+05:30	2025-12-30 17:47:56.794066+05:30
11	branch.update	branch	update	Permission to update branch	t	2025-12-30 17:47:56.789058+05:30	2025-12-30 17:47:56.789058+05:30
12	branch.delete	branch	delete	Permission to delete branch	t	2025-12-30 17:47:56.790199+05:30	2025-12-30 17:47:56.790199+05:30
19	package.update	package	update	Permission to update package	t	2025-12-30 17:47:56.794578+05:30	2025-12-30 17:47:56.794578+05:30
21	subscription.create	subscription	create	Permission to create subscription	t	2025-12-30 17:47:56.79567+05:30	2025-12-30 17:47:56.79567+05:30
23	subscription.update	subscription	update	Permission to update subscription	t	2025-12-30 17:47:56.797124+05:30	2025-12-30 17:47:56.797124+05:30
30	biometric.manage	biometric	manage	Permission to manage biometric	t	2025-12-30 17:47:56.801765+05:30	2025-12-30 17:47:56.801765+05:30
24	diet.create	diet	create	Permission to create diet	t	2025-12-30 17:47:56.797666+05:30	2025-12-30 17:47:56.797666+05:30
26	diet.assign	diet	assign	Permission to assign diet	t	2025-12-30 17:47:56.799164+05:30	2025-12-30 17:47:56.799164+05:30
27	workout.create	workout	create	Permission to create workout	t	2025-12-30 17:47:56.799789+05:30	2025-12-30 17:47:56.799789+05:30
16	member.delete	member	delete	Permission to delete member	t	2025-12-30 17:47:56.792966+05:30	2025-12-30 17:47:56.792966+05:30
20	package.delete	package	delete	Permission to delete package	t	2025-12-30 17:47:56.795127+05:30	2025-12-30 17:47:56.795127+05:30
29	workout.assign	workout	assign	Permission to assign workout	t	2025-12-30 17:47:56.800869+05:30	2025-12-30 17:47:56.800869+05:30
14	member.read	member	read	Permission to read member	t	2025-12-30 17:47:56.791711+05:30	2025-12-30 17:47:56.791711+05:30
57	profile.read	profile	read	Permission to read profile	t	2025-12-30 18:18:44.364506+05:30	2025-12-30 18:18:44.364506+05:30
58	profile.update	profile	update	Permission to update profile	t	2025-12-30 18:18:44.367471+05:30	2025-12-30 18:18:44.367471+05:30
10	branch.read	branch	read	Permission to read branch	t	2025-12-30 17:47:56.787855+05:30	2025-12-30 17:47:56.787855+05:30
13	member.create	member	create	Permission to create member	t	2025-12-30 17:47:56.791021+05:30	2025-12-30 17:47:56.791021+05:30
22	subscription.read	subscription	read	Permission to read subscription	t	2025-12-30 17:47:56.796523+05:30	2025-12-30 17:47:56.796523+05:30
115	invoice.read	invoice	read	Permission to read invoice	t	2025-12-30 18:21:44.454193+05:30	2025-12-30 18:21:44.454193+05:30
25	diet.read	diet	read	Permission to read diet	t	2025-12-30 17:47:56.798325+05:30	2025-12-30 17:47:56.798325+05:30
28	workout.read	workout	read	Permission to read workout	t	2025-12-30 17:47:56.800346+05:30	2025-12-30 17:47:56.800346+05:30
31	attendance.read	attendance	read	Permission to read attendance	t	2025-12-30 17:47:56.802618+05:30	2026-01-01 16:15:34.919401+05:30
1	data.access_all	data	bypass_ownership	Access data across all branches	t	2025-12-30 17:39:32.669385+05:30	2025-12-30 17:39:32.669385+05:30
\.


--
-- TOC entry 5338 (class 0 OID 22553)
-- Dependencies: 257
-- Data for Name: role_permissions; Type: TABLE DATA; Schema: public; Owner: postgres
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
3	14	2025-12-30 17:47:56.809826+05:30
3	24	2025-12-30 17:47:56.81033+05:30
3	25	2025-12-30 17:47:56.810843+05:30
3	26	2025-12-30 17:47:56.811349+05:30
3	27	2025-12-30 17:47:56.811915+05:30
3	28	2025-12-30 17:47:56.812543+05:30
3	29	2025-12-30 17:47:56.813081+05:30
3	31	2025-12-30 17:47:56.8136+05:30
4	14	2025-12-30 17:47:56.814129+05:30
4	22	2025-12-30 17:47:56.814655+05:30
4	25	2025-12-30 17:47:56.815166+05:30
4	28	2025-12-30 17:47:56.815713+05:30
4	31	2025-12-30 17:47:56.816247+05:30
3	57	2025-12-30 18:18:44.401799+05:30
3	58	2025-12-30 18:18:44.403175+05:30
4	57	2025-12-30 18:18:44.410992+05:30
4	58	2025-12-30 18:18:44.411659+05:30
4	115	2025-12-30 18:21:44.483318+05:30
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
-- TOC entry 5335 (class 0 OID 22497)
-- Dependencies: 254
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.roles (id, name, display_name, description, status, created_at, updated_at) FROM stdin;
1	super_admin	Super Administrator	Full access to all system features	t	2025-12-30 17:32:50.443793+05:30	2025-12-30 17:32:50.443793+05:30
2	branch_manager	Branch Manager	Manages specific branch operations	t	2025-12-30 17:32:50.443793+05:30	2025-12-30 17:32:50.443793+05:30
3	trainer	Trainer	Gym trainer with access to assigned members and workouts	t	2025-12-30 17:32:50.443793+05:30	2025-12-30 17:32:50.443793+05:30
4	member	Member	Standard gym member	t	2025-12-30 17:32:50.443793+05:30	2025-12-30 17:32:50.443793+05:30
\.


--
-- TOC entry 5333 (class 0 OID 22433)
-- Dependencies: 252
-- Data for Name: subscription_freezes; Type: TABLE DATA; Schema: public; Owner: postgres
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
-- TOC entry 5307 (class 0 OID 22139)
-- Dependencies: 226
-- Data for Name: subscriptions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.subscriptions (id, user_id, package_id, start_date, end_date, status, frozen_start_date, frozen_end_date, freeze_reason, created_at, updated_at) FROM stdin;
1	10	2	2025-12-29	2026-03-29	frozen	2025-12-29	2025-12-29	injury	2025-12-29 16:09:56.89392+05:30	2025-12-29 16:42:11.655951+05:30
2	10	2	2025-12-29	2026-03-29	frozen	2025-12-29	2025-12-29	medical	2025-12-29 16:49:28.119575+05:30	2025-12-29 17:07:06.459825+05:30
3	10	2	2025-12-29	2026-03-29	frozen	2025-12-29	2025-12-29	travel	2025-12-29 17:10:16.168505+05:30	2025-12-29 17:13:28.717278+05:30
4	6	3	2025-12-29	2026-12-29	active	2025-12-29	2025-12-29	injury	2025-12-29 18:23:45.072202+05:30	2025-12-29 18:24:09.49168+05:30
5	7	2	2025-12-29	2026-03-29	active	\N	\N	\N	2025-12-29 18:26:47.190914+05:30	2025-12-29 18:26:47.190914+05:30
6	9	3	2025-12-30	2027-01-01	frozen	2026-01-01	2026-01-01	other	2025-12-30 10:39:19.967757+05:30	2026-01-01 18:11:14.028374+05:30
\.


--
-- TOC entry 5339 (class 0 OID 22576)
-- Dependencies: 258
-- Data for Name: user_branch_access; Type: TABLE DATA; Schema: public; Owner: postgres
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
11	1	2026-01-01 12:52:37.367345+05:30
10	2	2026-01-01 12:52:37.367345+05:30
12	3	2026-01-01 17:17:18.71028+05:30
\.


--
-- TOC entry 5303 (class 0 OID 22080)
-- Dependencies: 222
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, email, password_hash, first_name, last_name, phone, role, home_branch_id, member_type, university_code, sponsor_employee_code, relationship_type, dob, gender, address, emergency_contact_name, emergency_contact_phone, height_cm, weight_kg, blood_group, medical_history, profile_photo_url, is_active, created_at, updated_at, role_id) FROM stdin;
1	admin@gym.edu	$2b$10$kApGdJq8JoCTgwJ3qB06.e/3hxf2t3o4MuCntrCb6JJ/sXYgq8Zxa	Super	Admin	+91-9999999999	super_admin	1	\N	\N	\N	\N	1985-01-01	Male	University Administration Block, Main Campus	Admin Emergency	+91-9999999999	175.00	75.00	O+	\N	/uploads/profile-pictures/user-1-1767178550588.png	t	2025-12-27 13:26:10.288645+05:30	2026-01-01 10:41:02.084723+05:30	1
2	manager.main@gym.edu	$2b$10$Tv2NJBOp1gUEKyJekI/ngePVCGPkIdcYguadXkkxCBv13M/R58OJu	Main	Manager	+91-9999999990	branch_manager	1	\N	\N	\N	\N	1988-06-15	Male	Gym Branch Office	\N	\N	172.00	70.00	B+	\N	\N	t	2025-12-27 13:26:10.352758+05:30	2026-01-01 10:41:02.092919+05:30	2
3	manager.hostel@gym.edu	$2b$10$Tv2NJBOp1gUEKyJekI/ngePVCGPkIdcYguadXkkxCBv13M/R58OJu	Hostel	Manager	+91-9999999991	branch_manager	2	\N	\N	\N	\N	1988-06-15	Male	Gym Branch Office	\N	\N	172.00	70.00	B+	\N	\N	t	2025-12-27 13:26:10.352758+05:30	2026-01-01 10:41:02.092919+05:30	2
4	trainer1@gym.edu	$2b$10$jP/EnNHEFs6Op7n07QnOvubEjzERAICDsqv4J.72Bfu861cosS9c2	Vikram	Singh	+91-9999999980	trainer	1	\N	\N	\N	\N	1992-03-20	Female	Staff Quarters	\N	\N	165.00	60.00	A+	\N	\N	t	2025-12-27 13:26:10.409932+05:30	2026-01-01 10:41:02.094819+05:30	3
5	trainer2@gym.edu	$2b$10$jP/EnNHEFs6Op7n07QnOvubEjzERAICDsqv4J.72Bfu861cosS9c2	Neha	Agarwal	+91-9999999981	trainer	1	\N	\N	\N	\N	1992-03-20	Female	Staff Quarters	\N	\N	165.00	60.00	A+	\N	\N	t	2025-12-27 13:26:10.409932+05:30	2026-01-01 10:41:02.094819+05:30	3
7	student2@university.edu	$2b$10$QbsnWnGJzzGCe8GHBsYBWObQ.YbbHLMdPu/vxj7BVBtIkkSdljF0i	Priya	Gupta	+91-9876543211	member	1	Student	CS2021002	\N	\N	2003-08-20	Female	Hostel Block B, Room 305	\N	\N	162.00	55.00	A+	\N	\N	t	2025-12-27 13:26:10.468659+05:30	2025-12-30 17:32:50.446237+05:30	4
8	employee1@university.edu	$2b$10$QbsnWnGJzzGCe8GHBsYBWObQ.YbbHLMdPu/vxj7BVBtIkkSdljF0i	Suresh	Reddy	+91-9876543212	member	1	Employee	\N	\N	\N	1985-03-10	Male	Faculty Quarters A-15	\N	\N	178.00	82.50	B+	\N	\N	t	2025-12-27 13:26:10.468659+05:30	2025-12-30 17:32:50.446237+05:30	4
9	relative1@university.edu	$2b$10$QbsnWnGJzzGCe8GHBsYBWObQ.YbbHLMdPu/vxj7BVBtIkkSdljF0i	Sunita	Reddy	+91-9876543213	member	1	Relative	\N	EMP2021001	Wife	1987-06-22	Female	Faculty Quarters A-15	\N	\N	165.00	60.00	B+	\N	\N	t	2025-12-27 13:26:10.468659+05:30	2025-12-30 17:32:50.446237+05:30	4
6	student1@university.edu	$2b$10$QbsnWnGJzzGCe8GHBsYBWObQ.YbbHLMdPu/vxj7BVBtIkkSdljF0i	Rahul	Verma	+91-9876543210	member	1	Student	CS2021001	\N	\N	2003-05-15	Male	Hostel Block A, Room 201	\N	\N	175.50	70.20	O+	\N	/uploads/profile-pictures/user-1-1766835962936.jpg	t	2025-12-27 13:26:10.468659+05:30	2025-12-30 17:32:50.446237+05:30	4
10	akashgirotra1992@gmail.com	$2b$10$MN5jh3FtKwQB.fvgO40aC.U4al8lPVIw0RgRlP3N2QFJUNVKbBR2m	Akash	Girotra	8218658334	member	2	Employee	\N	\N	\N	1995-12-28	Female	TMU	Samkit Modi	9927523456	11.00	10.97	A+	\N	/uploads/profile-pictures/user-1-1766987681880.jpg	t	2025-12-29 11:24:16.599231+05:30	2025-12-31 17:32:55.341641+05:30	4
11	akashk.webdev@tmu.ac.in	$2b$10$nqej/4Ft0Plq1vTfthQlH.Tfwv6IvX31LfeEpA0Bb9VcW3ENbAIa6	Akash	Saini	7065544336	member	1	Employee	\N	\N	\N	2025-12-31	Male	TMU	9720294770	9720294770	123.00	99.99	A+	\N	/uploads/profile-pictures/user-1-1767179051819.png	t	2025-12-31 16:31:43.076138+05:30	2026-01-01 12:57:40.892252+05:30	4
12	samkit.webdev@tmu.ac.in	$2b$10$YMbmrVwojgwld.oPSPEf/OQgr3JysmurY0c8mwB/dBC17hrVK7MpO	Samkit	Modi	7999827452	member	3	Employee	\N	\N	\N	2000-10-26	Male	TMU	Sudesh Modi	8889995211	169.98	90.00	O-	\N	/uploads/profile-pictures/user-1-1767245865859.jpg	t	2026-01-01 10:51:54.228154+05:30	2026-01-01 17:17:18.711783+05:30	4
\.


--
-- TOC entry 5329 (class 0 OID 22369)
-- Dependencies: 248
-- Data for Name: workout_plan_details; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.workout_plan_details (id, workout_plan_id, exercise_id, day_name, sets, reps, rest_seconds, notes, sort_order) FROM stdin;
\.


--
-- TOC entry 5327 (class 0 OID 22350)
-- Dependencies: 246
-- Data for Name: workout_plans; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.workout_plans (id, name, creator_id, difficulty_level, status, priority, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 5365 (class 0 OID 0)
-- Dependencies: 231
-- Name: attendance_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.attendance_logs_id_seq', 1, false);


--
-- TOC entry 5366 (class 0 OID 0)
-- Dependencies: 233
-- Name: device_sync_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.device_sync_logs_id_seq', 1, false);


--
-- TOC entry 5367 (class 0 OID 0)
-- Dependencies: 239
-- Name: diet_plan_details_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.diet_plan_details_id_seq', 1, false);


--
-- TOC entry 5368 (class 0 OID 0)
-- Dependencies: 237
-- Name: diet_plans_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.diet_plans_id_seq', 1, false);


--
-- TOC entry 5369 (class 0 OID 0)
-- Dependencies: 243
-- Name: exercise_library_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.exercise_library_id_seq', 8, true);


--
-- TOC entry 5370 (class 0 OID 0)
-- Dependencies: 235
-- Name: food_library_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.food_library_id_seq', 8, true);


--
-- TOC entry 5371 (class 0 OID 0)
-- Dependencies: 219
-- Name: gym_branches_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.gym_branches_id_seq', 3, true);


--
-- TOC entry 5372 (class 0 OID 0)
-- Dependencies: 227
-- Name: invoices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.invoices_id_seq', 3, true);


--
-- TOC entry 5373 (class 0 OID 0)
-- Dependencies: 241
-- Name: member_diet_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.member_diet_assignments_id_seq', 1, false);


--
-- TOC entry 5374 (class 0 OID 0)
-- Dependencies: 249
-- Name: member_workout_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.member_workout_assignments_id_seq', 1, false);


--
-- TOC entry 5375 (class 0 OID 0)
-- Dependencies: 223
-- Name: packages_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.packages_id_seq', 5, true);


--
-- TOC entry 5376 (class 0 OID 0)
-- Dependencies: 229
-- Name: payments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.payments_id_seq', 3, true);


--
-- TOC entry 5377 (class 0 OID 0)
-- Dependencies: 255
-- Name: permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.permissions_id_seq', 292, true);


--
-- TOC entry 5378 (class 0 OID 0)
-- Dependencies: 253
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.roles_id_seq', 4, true);


--
-- TOC entry 5379 (class 0 OID 0)
-- Dependencies: 251
-- Name: subscription_freezes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.subscription_freezes_id_seq', 24, true);


--
-- TOC entry 5380 (class 0 OID 0)
-- Dependencies: 225
-- Name: subscriptions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.subscriptions_id_seq', 6, true);


--
-- TOC entry 5381 (class 0 OID 0)
-- Dependencies: 221
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_id_seq', 12, true);


--
-- TOC entry 5382 (class 0 OID 0)
-- Dependencies: 247
-- Name: workout_plan_details_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.workout_plan_details_id_seq', 1, false);


--
-- TOC entry 5383 (class 0 OID 0)
-- Dependencies: 245
-- Name: workout_plans_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.workout_plans_id_seq', 1, false);


--
-- TOC entry 5084 (class 2606 OID 22226)
-- Name: attendance_logs attendance_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT attendance_logs_pkey PRIMARY KEY (id);


--
-- TOC entry 5089 (class 2606 OID 22247)
-- Name: device_sync_logs device_sync_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.device_sync_logs
    ADD CONSTRAINT device_sync_logs_pkey PRIMARY KEY (id);


--
-- TOC entry 5095 (class 2606 OID 22296)
-- Name: diet_plan_details diet_plan_details_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.diet_plan_details
    ADD CONSTRAINT diet_plan_details_pkey PRIMARY KEY (id);


--
-- TOC entry 5093 (class 2606 OID 22277)
-- Name: diet_plans diet_plans_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.diet_plans
    ADD CONSTRAINT diet_plans_pkey PRIMARY KEY (id);


--
-- TOC entry 5099 (class 2606 OID 22348)
-- Name: exercise_library exercise_library_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.exercise_library
    ADD CONSTRAINT exercise_library_pkey PRIMARY KEY (id);


--
-- TOC entry 5091 (class 2606 OID 22262)
-- Name: food_library food_library_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.food_library
    ADD CONSTRAINT food_library_pkey PRIMARY KEY (id);


--
-- TOC entry 5056 (class 2606 OID 22077)
-- Name: gym_branches gym_branches_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.gym_branches
    ADD CONSTRAINT gym_branches_code_key UNIQUE (code);


--
-- TOC entry 5058 (class 2606 OID 22075)
-- Name: gym_branches gym_branches_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.gym_branches
    ADD CONSTRAINT gym_branches_pkey PRIMARY KEY (id);


--
-- TOC entry 5077 (class 2606 OID 22185)
-- Name: invoices invoices_invoice_number_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_invoice_number_key UNIQUE (invoice_number);


--
-- TOC entry 5079 (class 2606 OID 22183)
-- Name: invoices invoices_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_pkey PRIMARY KEY (id);


--
-- TOC entry 5097 (class 2606 OID 22319)
-- Name: member_diet_assignments member_diet_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.member_diet_assignments
    ADD CONSTRAINT member_diet_assignments_pkey PRIMARY KEY (id);


--
-- TOC entry 5105 (class 2606 OID 22406)
-- Name: member_workout_assignments member_workout_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.member_workout_assignments
    ADD CONSTRAINT member_workout_assignments_pkey PRIMARY KEY (id);


--
-- TOC entry 5068 (class 2606 OID 22132)
-- Name: packages packages_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.packages
    ADD CONSTRAINT packages_pkey PRIMARY KEY (id);


--
-- TOC entry 5082 (class 2606 OID 22207)
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (id);


--
-- TOC entry 5114 (class 2606 OID 22550)
-- Name: permissions permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_pkey PRIMARY KEY (id);


--
-- TOC entry 5116 (class 2606 OID 22552)
-- Name: permissions permissions_slug_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_slug_key UNIQUE (slug);


--
-- TOC entry 5118 (class 2606 OID 22560)
-- Name: role_permissions role_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_pkey PRIMARY KEY (role_id, permission_id);


--
-- TOC entry 5110 (class 2606 OID 22511)
-- Name: roles roles_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_name_key UNIQUE (name);


--
-- TOC entry 5112 (class 2606 OID 22509)
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- TOC entry 5108 (class 2606 OID 22444)
-- Name: subscription_freezes subscription_freezes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.subscription_freezes
    ADD CONSTRAINT subscription_freezes_pkey PRIMARY KEY (id);


--
-- TOC entry 5072 (class 2606 OID 22154)
-- Name: subscriptions subscriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.subscriptions
    ADD CONSTRAINT subscriptions_pkey PRIMARY KEY (id);


--
-- TOC entry 5120 (class 2606 OID 22583)
-- Name: user_branch_access user_branch_access_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_branch_access
    ADD CONSTRAINT user_branch_access_pkey PRIMARY KEY (user_id, branch_id);


--
-- TOC entry 5064 (class 2606 OID 22096)
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- TOC entry 5066 (class 2606 OID 22094)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 5103 (class 2606 OID 22383)
-- Name: workout_plan_details workout_plan_details_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workout_plan_details
    ADD CONSTRAINT workout_plan_details_pkey PRIMARY KEY (id);


--
-- TOC entry 5101 (class 2606 OID 22361)
-- Name: workout_plans workout_plans_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workout_plans
    ADD CONSTRAINT workout_plans_pkey PRIMARY KEY (id);


--
-- TOC entry 5085 (class 1259 OID 22429)
-- Name: idx_attendance_branch; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_attendance_branch ON public.attendance_logs USING btree (branch_id);


--
-- TOC entry 5086 (class 1259 OID 22430)
-- Name: idx_attendance_time; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_attendance_time ON public.attendance_logs USING btree (punch_time);


--
-- TOC entry 5087 (class 1259 OID 22428)
-- Name: idx_attendance_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_attendance_user ON public.attendance_logs USING btree (user_id);


--
-- TOC entry 5073 (class 1259 OID 22455)
-- Name: idx_invoices_invoice_number; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_invoices_invoice_number ON public.invoices USING btree (invoice_number);


--
-- TOC entry 5074 (class 1259 OID 22454)
-- Name: idx_invoices_subscription_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_invoices_subscription_id ON public.invoices USING btree (subscription_id);


--
-- TOC entry 5075 (class 1259 OID 22453)
-- Name: idx_invoices_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_invoices_user_id ON public.invoices USING btree (user_id);


--
-- TOC entry 5080 (class 1259 OID 22456)
-- Name: idx_payments_invoice_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_payments_invoice_id ON public.payments USING btree (invoice_id);


--
-- TOC entry 5106 (class 1259 OID 22450)
-- Name: idx_subscription_freezes_subscription_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_subscription_freezes_subscription_id ON public.subscription_freezes USING btree (subscription_id);


--
-- TOC entry 5069 (class 1259 OID 22427)
-- Name: idx_subscriptions_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_subscriptions_status ON public.subscriptions USING btree (status);


--
-- TOC entry 5070 (class 1259 OID 22426)
-- Name: idx_subscriptions_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_subscriptions_user ON public.subscriptions USING btree (user_id);


--
-- TOC entry 5059 (class 1259 OID 22425)
-- Name: idx_users_branch; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_branch ON public.users USING btree (home_branch_id);


--
-- TOC entry 5060 (class 1259 OID 22422)
-- Name: idx_users_email; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_email ON public.users USING btree (email);


--
-- TOC entry 5061 (class 1259 OID 22424)
-- Name: idx_users_member_type; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_member_type ON public.users USING btree (member_type);


--
-- TOC entry 5062 (class 1259 OID 22423)
-- Name: idx_users_role; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_role ON public.users USING btree (role);


--
-- TOC entry 5151 (class 2620 OID 22283)
-- Name: diet_plans update_diet_plans_modtime; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER update_diet_plans_modtime BEFORE UPDATE ON public.diet_plans FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5148 (class 2620 OID 22078)
-- Name: gym_branches update_gym_branches_modtime; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER update_gym_branches_modtime BEFORE UPDATE ON public.gym_branches FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5150 (class 2620 OID 22165)
-- Name: subscriptions update_subscriptions_modtime; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER update_subscriptions_modtime BEFORE UPDATE ON public.subscriptions FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5149 (class 2620 OID 22102)
-- Name: users update_users_modtime; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER update_users_modtime BEFORE UPDATE ON public.users FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5152 (class 2620 OID 22367)
-- Name: workout_plans update_workout_plans_modtime; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER update_workout_plans_modtime BEFORE UPDATE ON public.workout_plans FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5129 (class 2606 OID 22232)
-- Name: attendance_logs attendance_logs_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT attendance_logs_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id);


--
-- TOC entry 5130 (class 2606 OID 22227)
-- Name: attendance_logs attendance_logs_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT attendance_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5132 (class 2606 OID 22297)
-- Name: diet_plan_details diet_plan_details_diet_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.diet_plan_details
    ADD CONSTRAINT diet_plan_details_diet_plan_id_fkey FOREIGN KEY (diet_plan_id) REFERENCES public.diet_plans(id) ON DELETE CASCADE;


--
-- TOC entry 5133 (class 2606 OID 22302)
-- Name: diet_plan_details diet_plan_details_food_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.diet_plan_details
    ADD CONSTRAINT diet_plan_details_food_id_fkey FOREIGN KEY (food_id) REFERENCES public.food_library(id);


--
-- TOC entry 5131 (class 2606 OID 22278)
-- Name: diet_plans diet_plans_creator_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.diet_plans
    ADD CONSTRAINT diet_plans_creator_id_fkey FOREIGN KEY (creator_id) REFERENCES public.users(id);


--
-- TOC entry 5126 (class 2606 OID 22191)
-- Name: invoices invoices_subscription_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_subscription_id_fkey FOREIGN KEY (subscription_id) REFERENCES public.subscriptions(id);


--
-- TOC entry 5127 (class 2606 OID 22186)
-- Name: invoices invoices_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5134 (class 2606 OID 22330)
-- Name: member_diet_assignments member_diet_assignments_assigned_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.member_diet_assignments
    ADD CONSTRAINT member_diet_assignments_assigned_by_fkey FOREIGN KEY (assigned_by) REFERENCES public.users(id);


--
-- TOC entry 5135 (class 2606 OID 22325)
-- Name: member_diet_assignments member_diet_assignments_diet_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.member_diet_assignments
    ADD CONSTRAINT member_diet_assignments_diet_plan_id_fkey FOREIGN KEY (diet_plan_id) REFERENCES public.diet_plans(id);


--
-- TOC entry 5136 (class 2606 OID 22320)
-- Name: member_diet_assignments member_diet_assignments_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.member_diet_assignments
    ADD CONSTRAINT member_diet_assignments_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5140 (class 2606 OID 22417)
-- Name: member_workout_assignments member_workout_assignments_assigned_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.member_workout_assignments
    ADD CONSTRAINT member_workout_assignments_assigned_by_fkey FOREIGN KEY (assigned_by) REFERENCES public.users(id);


--
-- TOC entry 5141 (class 2606 OID 22407)
-- Name: member_workout_assignments member_workout_assignments_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.member_workout_assignments
    ADD CONSTRAINT member_workout_assignments_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5142 (class 2606 OID 22412)
-- Name: member_workout_assignments member_workout_assignments_workout_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.member_workout_assignments
    ADD CONSTRAINT member_workout_assignments_workout_plan_id_fkey FOREIGN KEY (workout_plan_id) REFERENCES public.workout_plans(id);


--
-- TOC entry 5123 (class 2606 OID 22133)
-- Name: packages packages_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.packages
    ADD CONSTRAINT packages_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id);


--
-- TOC entry 5128 (class 2606 OID 22208)
-- Name: payments payments_invoice_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_invoice_id_fkey FOREIGN KEY (invoice_id) REFERENCES public.invoices(id);


--
-- TOC entry 5144 (class 2606 OID 22566)
-- Name: role_permissions role_permissions_permission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_permission_id_fkey FOREIGN KEY (permission_id) REFERENCES public.permissions(id) ON DELETE CASCADE;


--
-- TOC entry 5145 (class 2606 OID 22561)
-- Name: role_permissions role_permissions_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- TOC entry 5143 (class 2606 OID 22445)
-- Name: subscription_freezes subscription_freezes_subscription_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.subscription_freezes
    ADD CONSTRAINT subscription_freezes_subscription_id_fkey FOREIGN KEY (subscription_id) REFERENCES public.subscriptions(id);


--
-- TOC entry 5124 (class 2606 OID 22160)
-- Name: subscriptions subscriptions_package_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.subscriptions
    ADD CONSTRAINT subscriptions_package_id_fkey FOREIGN KEY (package_id) REFERENCES public.packages(id);


--
-- TOC entry 5125 (class 2606 OID 22155)
-- Name: subscriptions subscriptions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.subscriptions
    ADD CONSTRAINT subscriptions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 5146 (class 2606 OID 22589)
-- Name: user_branch_access user_branch_access_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_branch_access
    ADD CONSTRAINT user_branch_access_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.gym_branches(id) ON DELETE CASCADE;


--
-- TOC entry 5147 (class 2606 OID 22584)
-- Name: user_branch_access user_branch_access_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_branch_access
    ADD CONSTRAINT user_branch_access_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 5121 (class 2606 OID 22097)
-- Name: users users_home_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_home_branch_id_fkey FOREIGN KEY (home_branch_id) REFERENCES public.gym_branches(id);


--
-- TOC entry 5122 (class 2606 OID 22530)
-- Name: users users_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- TOC entry 5138 (class 2606 OID 22389)
-- Name: workout_plan_details workout_plan_details_exercise_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workout_plan_details
    ADD CONSTRAINT workout_plan_details_exercise_id_fkey FOREIGN KEY (exercise_id) REFERENCES public.exercise_library(id);


--
-- TOC entry 5139 (class 2606 OID 22384)
-- Name: workout_plan_details workout_plan_details_workout_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workout_plan_details
    ADD CONSTRAINT workout_plan_details_workout_plan_id_fkey FOREIGN KEY (workout_plan_id) REFERENCES public.workout_plans(id) ON DELETE CASCADE;


--
-- TOC entry 5137 (class 2606 OID 22362)
-- Name: workout_plans workout_plans_creator_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workout_plans
    ADD CONSTRAINT workout_plans_creator_id_fkey FOREIGN KEY (creator_id) REFERENCES public.users(id);


-- Completed on 2026-01-01 18:30:09

--
-- PostgreSQL database dump complete
--

\unrestrict vIh8gs1U0cQc4CZEMnEZfe7lop1ZGUA3J4bxgdaijgQHIfPyukIyhmQl5GDbvyV

