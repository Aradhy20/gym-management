--
-- PostgreSQL database dump
--

\restrict ljaYtqlekCoGxb0UOc3OPdf8csLkLxnwHvFqdIf7mE1TCClOCbYHARkvFlaVxUe

-- Dumped from database version 18.1
-- Dumped by pg_dump version 18.0

-- Started on 2026-01-02 14:48:39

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
4	57	2026-01-02 12:09:13.668307+05:30
4	22	2026-01-02 12:09:13.668307+05:30
4	115	2026-01-02 12:09:13.668307+05:30
4	25	2026-01-02 12:09:13.668307+05:30
4	28	2026-01-02 12:09:13.668307+05:30
4	31	2026-01-02 12:09:13.668307+05:30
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
13	1	2026-01-02 12:03:04.033377+05:30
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
13	shagun.webdev@tmu.ac.in	$2b$10$TVepRYtoG6xhYdTnD2sMT.3H3D5jnsX/NPn9izDR/kk/qxvNQzFcu	Shagun 	Kumar	8009208704	member	1	Student	TMUapp001	\N	\N	2000-09-15	Male	TMU	Samkit Modi	7999827452	181.00	72.00	A+	None	/uploads/profile-pictures/user-2-1767335584045.jpg	t	2026-01-02 12:03:04.028481+05:30	2026-01-02 12:03:04.049754+05:30	4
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
-- TOC entry 5364 (class 0 OID 0)
-- Dependencies: 231
-- Name: attendance_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.attendance_logs_id_seq', 1, false);


--
-- TOC entry 5365 (class 0 OID 0)
-- Dependencies: 233
-- Name: device_sync_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.device_sync_logs_id_seq', 1, false);


--
-- TOC entry 5366 (class 0 OID 0)
-- Dependencies: 239
-- Name: diet_plan_details_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.diet_plan_details_id_seq', 1, false);


--
-- TOC entry 5367 (class 0 OID 0)
-- Dependencies: 237
-- Name: diet_plans_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.diet_plans_id_seq', 1, false);


--
-- TOC entry 5368 (class 0 OID 0)
-- Dependencies: 243
-- Name: exercise_library_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.exercise_library_id_seq', 8, true);


--
-- TOC entry 5369 (class 0 OID 0)
-- Dependencies: 235
-- Name: food_library_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.food_library_id_seq', 8, true);


--
-- TOC entry 5370 (class 0 OID 0)
-- Dependencies: 219
-- Name: gym_branches_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.gym_branches_id_seq', 3, true);


--
-- TOC entry 5371 (class 0 OID 0)
-- Dependencies: 227
-- Name: invoices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.invoices_id_seq', 3, true);


--
-- TOC entry 5372 (class 0 OID 0)
-- Dependencies: 241
-- Name: member_diet_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.member_diet_assignments_id_seq', 1, false);


--
-- TOC entry 5373 (class 0 OID 0)
-- Dependencies: 249
-- Name: member_workout_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.member_workout_assignments_id_seq', 1, false);


--
-- TOC entry 5374 (class 0 OID 0)
-- Dependencies: 223
-- Name: packages_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.packages_id_seq', 5, true);


--
-- TOC entry 5375 (class 0 OID 0)
-- Dependencies: 229
-- Name: payments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.payments_id_seq', 3, true);


--
-- TOC entry 5376 (class 0 OID 0)
-- Dependencies: 255
-- Name: permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.permissions_id_seq', 292, true);


--
-- TOC entry 5377 (class 0 OID 0)
-- Dependencies: 253
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.roles_id_seq', 4, true);


--
-- TOC entry 5378 (class 0 OID 0)
-- Dependencies: 251
-- Name: subscription_freezes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.subscription_freezes_id_seq', 24, true);


--
-- TOC entry 5379 (class 0 OID 0)
-- Dependencies: 225
-- Name: subscriptions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.subscriptions_id_seq', 6, true);


--
-- TOC entry 5380 (class 0 OID 0)
-- Dependencies: 221
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_id_seq', 13, true);


--
-- TOC entry 5381 (class 0 OID 0)
-- Dependencies: 247
-- Name: workout_plan_details_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.workout_plan_details_id_seq', 1, false);


--
-- TOC entry 5382 (class 0 OID 0)
-- Dependencies: 245
-- Name: workout_plans_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.workout_plans_id_seq', 1, false);


-- Completed on 2026-01-02 14:48:39

--
-- PostgreSQL database dump complete
--

\unrestrict ljaYtqlekCoGxb0UOc3OPdf8csLkLxnwHvFqdIf7mE1TCClOCbYHARkvFlaVxUe

