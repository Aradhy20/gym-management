--
-- PostgreSQL database dump
--

\restrict 6s9r7jiFyQi0XbeKbr7waEdGOapZ8yfVuzXbzxXaBnCyYkFKhW1bZu2Gk6pHtWn

-- Dumped from database version 18.1
-- Dumped by pg_dump version 18.0

-- Started on 2026-01-16 19:21:29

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
-- TOC entry 5371 (class 0 OID 95012)
-- Dependencies: 220
-- Data for Name: attendance_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.attendance_logs (id, user_id, device_id, punch_time, punch_type, raw_data, created_at) FROM stdin;
\.


--
-- TOC entry 5373 (class 0 OID 95025)
-- Dependencies: 222
-- Data for Name: biometric_devices; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.biometric_devices (id, device_name, device_type, direction, location, ip_address, backup_ip_address, port, username, password, is_active, created_at, updated_at, serial_number, last_sync_time) FROM stdin;
2	Gym Entry	Face	BOTH	WEB-01	172.0.1.113		85	essl	essl	t	2026-01-16 13:32:54.457+05:30	2026-01-16 18:11:31.576+05:30	MSD4253300302	2026-01-16 19:20:00.212+05:30
\.


--
-- TOC entry 5374 (class 0 OID 95040)
-- Dependencies: 223
-- Data for Name: branch_devices; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.branch_devices (branch_id, device_id, is_primary, created_at) FROM stdin;
1	2	t	2026-01-16 18:11:31.58+05:30
\.


--
-- TOC entry 5376 (class 0 OID 95050)
-- Dependencies: 225
-- Data for Name: device_membership; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.device_membership (id, user_id, device_id, group_id, is_blocked, last_synced_at, last_push_result, created_at, updated_at, shift_id) FROM stdin;
42	6	2	1	f	2026-01-16 18:41:56.114+05:30	Success	2026-01-16 18:41:56.115+05:30	2026-01-16 18:41:56.202+05:30	3
46	7	2	1	t	2026-01-16 19:03:41.663+05:30	Success	2026-01-16 19:03:41.665+05:30	2026-01-16 19:04:00.122+05:30	2
1	2	2	1	t	2026-01-16 18:11:46.229+05:30	Success	2026-01-16 17:42:22.425+05:30	2026-01-16 19:18:00.229+05:30	2
\.


--
-- TOC entry 5378 (class 0 OID 95066)
-- Dependencies: 227
-- Data for Name: device_shift_groups; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.device_shift_groups (id, device_id, shift_id, group_id, is_active, created_at) FROM stdin;
\.


--
-- TOC entry 5380 (class 0 OID 95079)
-- Dependencies: 229
-- Data for Name: device_sync_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.device_sync_logs (id, biometric_id, command_type, status, response_message, synced_at, request_xml, endpoint) FROM stdin;
1	\N	DeviceCommand_GetDeviceLogs	error	"<!DOCTYPE html>\\r\\n<html>\\r\\n    <head>\\r\\n        <title>Runtime Error</title>\\r\\n        <meta name=\\"viewport\\" content=\\"width=device-width\\" />\\r\\n        <style>\\r\\n         body {font-family:\\"Verdana\\";font-weight:normal;font-size: .7em;color:black;} \\r\\n         p {font-family:\\"Verdana\\";font-weight:normal;color:black;margin-top: -5px}\\r\\n         b {font-family:\\"Verdana\\";font-weight:bold;color:black;margin-top: -5px}\\r\\n         H1 { font-family:\\"Verdana\\";font-weight:normal;font-size:18pt;color:red }\\r\\n         H2 { font-family:\\"Verdana\\";font-weight:normal;font-size:14pt;color:maroon }\\r\\n         pre {font-family:\\"Consolas\\",\\"Lucida Console\\",Monospace;font-size:11pt;margin:0;padding:0.5em;line-height:14pt}\\r\\n         .marker {font-weight: bold; color: black;text-decoration: none;}\\r\\n         .version {color: gray;}\\r\\n         .error {margin-bottom: 10px;}\\r\\n         .expandable { text-decoration:underline; font-weight:bold; color:navy; cursor:pointer; }\\r\\n  	2026-01-16 13:35:00.261+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-14 18:30:00</varFromDate>\n      <varToDate>2026-01-16 08:05:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	http://172.0.1.113/
2	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 13:40:00.05+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-14 18:30:00</varFromDate>\n      <varToDate>2026-01-16 08:10:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
3	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 13:45:00.065+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 08:10:00</varFromDate>\n      <varToDate>2026-01-16 08:15:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
4	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 13:50:00.059+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 08:15:00</varFromDate>\n      <varToDate>2026-01-16 08:20:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
5	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 13:55:00.169+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 08:20:00</varFromDate>\n      <varToDate>2026-01-16 08:25:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
6	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 14:00:00.042+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 08:25:00</varFromDate>\n      <varToDate>2026-01-16 08:30:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
7	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 14:05:00.178+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 08:30:00</varFromDate>\n      <varToDate>2026-01-16 08:35:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
8	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 14:10:00.043+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 08:35:00</varFromDate>\n      <varToDate>2026-01-16 08:40:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
9	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 14:15:00.05+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 08:40:00</varFromDate>\n      <varToDate>2026-01-16 08:45:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
10	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 14:20:00.057+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 08:45:00</varFromDate>\n      <varToDate>2026-01-16 08:50:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
11	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 14:25:00.098+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 08:50:00</varFromDate>\n      <varToDate>2026-01-16 08:55:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
12	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 14:30:00.044+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 08:55:00</varFromDate>\n      <varToDate>2026-01-16 09:00:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
13	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 14:35:00.085+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 09:00:00</varFromDate>\n      <varToDate>2026-01-16 09:05:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
14	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 14:40:00.05+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 09:05:00</varFromDate>\n      <varToDate>2026-01-16 09:10:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
15	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 14:45:00.074+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 09:10:00</varFromDate>\n      <varToDate>2026-01-16 09:15:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
16	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 14:50:00.049+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 09:15:00</varFromDate>\n      <varToDate>2026-01-16 09:20:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
17	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 14:55:00.073+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 09:20:00</varFromDate>\n      <varToDate>2026-01-16 09:25:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
18	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 15:00:00.045+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 09:25:00</varFromDate>\n      <varToDate>2026-01-16 09:30:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
19	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 15:05:00.077+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 09:30:00</varFromDate>\n      <varToDate>2026-01-16 09:35:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
20	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 15:10:00.041+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 09:35:00</varFromDate>\n      <varToDate>2026-01-16 09:40:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
21	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 15:15:00.08+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 09:40:00</varFromDate>\n      <varToDate>2026-01-16 09:45:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
22	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 15:20:00.029+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 09:45:00</varFromDate>\n      <varToDate>2026-01-16 09:50:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
23	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 15:25:00.066+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 09:50:00</varFromDate>\n      <varToDate>2026-01-16 09:55:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
24	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 15:30:00.035+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 09:55:00</varFromDate>\n      <varToDate>2026-01-16 10:00:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
25	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 15:35:00.069+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 10:00:00</varFromDate>\n      <varToDate>2026-01-16 10:05:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
26	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 15:40:00.037+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 10:05:00</varFromDate>\n      <varToDate>2026-01-16 10:10:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
27	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 15:45:00.066+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 10:10:00</varFromDate>\n      <varToDate>2026-01-16 10:15:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
28	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 15:50:00.043+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 10:15:00</varFromDate>\n      <varToDate>2026-01-16 10:20:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
29	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 15:55:00.069+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 10:20:00</varFromDate>\n      <varToDate>2026-01-16 10:25:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
30	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 16:00:00.036+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 10:25:00</varFromDate>\n      <varToDate>2026-01-16 10:30:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
31	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 16:05:00.06+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 10:30:00</varFromDate>\n      <varToDate>2026-01-16 10:35:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
32	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 16:10:00.028+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 10:35:00</varFromDate>\n      <varToDate>2026-01-16 10:40:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
33	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 16:15:00.075+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 10:40:00</varFromDate>\n      <varToDate>2026-01-16 10:45:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
34	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 16:20:00.044+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 10:45:00</varFromDate>\n      <varToDate>2026-01-16 10:50:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
35	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 16:25:00.065+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 10:50:00</varFromDate>\n      <varToDate>2026-01-16 10:55:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
36	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 16:30:00.037+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 10:55:00</varFromDate>\n      <varToDate>2026-01-16 11:00:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
37	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 16:35:00.072+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 11:00:00</varFromDate>\n      <varToDate>2026-01-16 11:05:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
38	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 16:40:00.046+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 11:05:00</varFromDate>\n      <varToDate>2026-01-16 11:10:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
39	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 16:45:00.071+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 11:10:00</varFromDate>\n      <varToDate>2026-01-16 11:15:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
40	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 16:50:00.04+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 11:15:00</varFromDate>\n      <varToDate>2026-01-16 11:20:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
41	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 16:55:00.03+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 11:20:00</varFromDate>\n      <varToDate>2026-01-16 11:25:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
42	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 17:00:00.174+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 11:25:00</varFromDate>\n      <varToDate>2026-01-16 11:30:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
43	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 17:05:00.063+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 11:30:00</varFromDate>\n      <varToDate>2026-01-16 11:35:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
44	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 17:10:00.046+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 11:35:00</varFromDate>\n      <varToDate>2026-01-16 11:40:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
45	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 17:15:00.051+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 11:40:00</varFromDate>\n      <varToDate>2026-01-16 11:45:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
46	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 17:20:00.206+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 11:45:00</varFromDate>\n      <varToDate>2026-01-16 11:50:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
47	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 17:25:00.058+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 11:50:00</varFromDate>\n      <varToDate>2026-01-16 11:55:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
48	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 17:30:00.09+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 11:55:00</varFromDate>\n      <varToDate>2026-01-16 12:00:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
49	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 17:35:00.051+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 12:00:00</varFromDate>\n      <varToDate>2026-01-16 12:05:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
50	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 17:40:00.046+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 12:05:00</varFromDate>\n      <varToDate>2026-01-16 12:10:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
51	\N	UpdateEmployeeEx	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><UpdateEmployeeExResponse xmlns="http://tempuri.org/"><UpdateEmployeeExResult>error</UpdateEmployeeExResult></UpdateEmployeeExResponse></soap:Body></soap:Envelope>	2026-01-16 17:42:22.465+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <UpdateEmployeeEx xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <EmployeeCode>TMU08568</EmployeeCode>\n      <EmployeeName>Samkit Modi</EmployeeName>\n      <EmployeeLocation></EmployeeLocation>\n      <EmployeeRole>0</EmployeeRole>\n      <EmployeeVerificationType>0</EmployeeVerificationType>\n      <EmployeeExpiryFrom>2026-01-16</EmployeeExpiryFrom>\n      <EmployeeExpiryTo>2099-12-31</EmployeeExpiryTo>\n      <EmployeeCardNumber>0</EmployeeCardNumber>\n      <GroupId>1</GroupId></UpdateEmployeeEx>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
52	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult>error</DeviceCommand_BlockUnBlockUserResult></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 17:44:00.153+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>400002</EmployeeCode>\n      <BlockUser>true</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
53	\N	UpdateEmployeeEx	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><UpdateEmployeeExResponse xmlns="http://tempuri.org/"><UpdateEmployeeExResult>error</UpdateEmployeeExResult></UpdateEmployeeExResponse></soap:Body></soap:Envelope>	2026-01-16 17:44:41.259+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <UpdateEmployeeEx xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <EmployeeCode>400002</EmployeeCode>\n      <EmployeeName>Samkit Modi</EmployeeName>\n      <EmployeeLocation></EmployeeLocation>\n      <EmployeeRole>0</EmployeeRole>\n      <EmployeeVerificationType>0</EmployeeVerificationType>\n      <EmployeeExpiryFrom>2026-01-16</EmployeeExpiryFrom>\n      <EmployeeExpiryTo>2099-12-31</EmployeeExpiryTo>\n      <EmployeeCardNumber>0</EmployeeCardNumber>\n      <GroupId>1</GroupId></UpdateEmployeeEx>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
54	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 17:45:00.197+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 12:10:00</varFromDate>\n      <varToDate>2026-01-16 12:15:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
55	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult>error</DeviceCommand_BlockUnBlockUserResult></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 17:46:00.054+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>400002</EmployeeCode>\n      <BlockUser>true</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
69	\N	UpdateEmployeeEx	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><UpdateEmployeeExResponse xmlns="http://tempuri.org/"><UpdateEmployeeExResult>error</UpdateEmployeeExResult></UpdateEmployeeExResponse></soap:Body></soap:Envelope>	2026-01-16 17:58:33.617+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <UpdateEmployeeEx xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <EmployeeCode>400002</EmployeeCode>\n      <EmployeeName>Samkit Modi</EmployeeName>\n      <EmployeeRole>0</EmployeeRole>\n      <EmployeeExpiryFrom>2026-01-16</EmployeeExpiryFrom>\n      <EmployeeExpiryTo>2099-12-31</EmployeeExpiryTo>\n      <EmployeeCardNumber></EmployeeCardNumber>\n      <GroupId>1</GroupId></UpdateEmployeeEx>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
56	\N	UpdateEmployeeEx	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><UpdateEmployeeExResponse xmlns="http://tempuri.org/"><UpdateEmployeeExResult>error</UpdateEmployeeExResult></UpdateEmployeeExResponse></soap:Body></soap:Envelope>	2026-01-16 17:49:09.066+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <UpdateEmployeeEx xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <EmployeeCode>400002</EmployeeCode>\n      <EmployeeName>Samkit Modi</EmployeeName>\n      <EmployeeLocation></EmployeeLocation>\n      <EmployeeRole>0</EmployeeRole>\n      <EmployeeVerificationType>0</EmployeeVerificationType>\n      <EmployeeExpiryFrom>2026-01-16</EmployeeExpiryFrom>\n      <EmployeeExpiryTo>2099-12-31</EmployeeExpiryTo>\n      <EmployeeCardNumber></EmployeeCardNumber>\n      <GroupId>1</GroupId></UpdateEmployeeEx>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
57	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 17:50:00.122+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 12:15:00</varFromDate>\n      <varToDate>2026-01-16 12:20:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
58	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult>error</DeviceCommand_BlockUnBlockUserResult></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 17:50:00.265+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>400002</EmployeeCode>\n      <BlockUser>true</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
59	\N	UpdateEmployeeEx	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><UpdateEmployeeExResponse xmlns="http://tempuri.org/"><UpdateEmployeeExResult>error</UpdateEmployeeExResult></UpdateEmployeeExResponse></soap:Body></soap:Envelope>	2026-01-16 17:50:57.762+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <UpdateEmployeeEx xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <EmployeeCode>400002</EmployeeCode>\n      <EmployeeName>Samkit Modi</EmployeeName>\n      <EmployeeLocation></EmployeeLocation>\n      <EmployeeRole>0</EmployeeRole>\n      <EmployeeVerificationType>0</EmployeeVerificationType>\n      <EmployeeExpiryFrom>2026-01-16</EmployeeExpiryFrom>\n      <EmployeeExpiryTo>2099-12-31</EmployeeExpiryTo>\n      <EmployeeCardNumber>0</EmployeeCardNumber>\n      <GroupId>1</GroupId></UpdateEmployeeEx>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
60	\N	UpdateEmployeeEx	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><UpdateEmployeeExResponse xmlns="http://tempuri.org/"><UpdateEmployeeExResult>error</UpdateEmployeeExResult></UpdateEmployeeExResponse></soap:Body></soap:Envelope>	2026-01-16 17:51:42.807+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <UpdateEmployeeEx xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <EmployeeCode>400002</EmployeeCode>\n      <EmployeeName>Samkit Modi</EmployeeName>\n      <EmployeeRole>0</EmployeeRole>\n      <EmployeeExpiryFrom>2026-01-16</EmployeeExpiryFrom>\n      <EmployeeExpiryTo>2099-12-31</EmployeeExpiryTo>\n      <EmployeeCardNumber>0</EmployeeCardNumber>\n      <GroupId>1</GroupId></UpdateEmployeeEx>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
61	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult>error</DeviceCommand_BlockUnBlockUserResult></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 17:52:00.09+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>400002</EmployeeCode>\n      <BlockUser>true</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
70	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 18:00:00.206+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 12:25:00</varFromDate>\n      <varToDate>2026-01-16 12:30:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
62	\N	UpdateEmployeeEx	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><UpdateEmployeeExResponse xmlns="http://tempuri.org/"><UpdateEmployeeExResult>error</UpdateEmployeeExResult></UpdateEmployeeExResponse></soap:Body></soap:Envelope>	2026-01-16 17:53:31.566+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <UpdateEmployeeEx xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <EmployeeCode>400002</EmployeeCode>\n      <EmployeeName>Samkit Modi</EmployeeName>\n      <EmployeeLocation></EmployeeLocation>\n      <EmployeeRole>0</EmployeeRole>\n      <EmployeeVerificationType>0</EmployeeVerificationType>\n      <EmployeeExpiryFrom>2026-01-16</EmployeeExpiryFrom>\n      <EmployeeExpiryTo>2099-12-31</EmployeeExpiryTo>\n      <EmployeeCardNumber>0</EmployeeCardNumber>\n      <GroupId>1</GroupId>\n      <EmployeePhoto></EmployeePhoto></UpdateEmployeeEx>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
63	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult>error</DeviceCommand_BlockUnBlockUserResult></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 17:54:00.1+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>400002</EmployeeCode>\n      <BlockUser>true</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
64	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 17:55:00.087+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 12:20:00</varFromDate>\n      <varToDate>2026-01-16 12:25:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
65	\N	UpdateEmployeeEx	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><UpdateEmployeeExResponse xmlns="http://tempuri.org/"><UpdateEmployeeExResult>error</UpdateEmployeeExResult></UpdateEmployeeExResponse></soap:Body></soap:Envelope>	2026-01-16 17:55:35.327+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <UpdateEmployeeEx xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <EmployeeCode>400002</EmployeeCode>\n      <EmployeeName>Samkit Modi</EmployeeName>\n      <EmployeeLocation></EmployeeLocation>\n      <EmployeeRole>0</EmployeeRole>\n      <EmployeeVerificationType>0</EmployeeVerificationType>\n      <EmployeeExpiryFrom>2026-01-16</EmployeeExpiryFrom>\n      <EmployeeExpiryTo>2099-12-31</EmployeeExpiryTo>\n      <EmployeeCardNumber>0</EmployeeCardNumber>\n      <GroupId>1</GroupId></UpdateEmployeeEx>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
66	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult>error</DeviceCommand_BlockUnBlockUserResult></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 17:56:00.21+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>400002</EmployeeCode>\n      <BlockUser>true</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
67	\N	UpdateEmployeeEx	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><UpdateEmployeeExResponse xmlns="http://tempuri.org/"><UpdateEmployeeExResult>error</UpdateEmployeeExResult></UpdateEmployeeExResponse></soap:Body></soap:Envelope>	2026-01-16 17:57:16.449+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <UpdateEmployeeEx xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <EmployeeCode>400002</EmployeeCode>\n      <EmployeeName>Samkit Modi</EmployeeName>\n      <EmployeeRole>0</EmployeeRole>\n      <EmployeeExpiryFrom>2026-01-16</EmployeeExpiryFrom>\n      <EmployeeExpiryTo>2099-12-31</EmployeeExpiryTo>\n      <EmployeeCardNumber>0</EmployeeCardNumber>\n      <GroupId>1</GroupId></UpdateEmployeeEx>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
68	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult>error</DeviceCommand_BlockUnBlockUserResult></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 17:58:00.097+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>400002</EmployeeCode>\n      <BlockUser>true</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
71	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult>error</DeviceCommand_BlockUnBlockUserResult></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 18:00:00.232+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>400002</EmployeeCode>\n      <BlockUser>true</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
72	\N	UpdateEmployeeEx	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><UpdateEmployeeExResponse xmlns="http://tempuri.org/"><UpdateEmployeeExResult>error</UpdateEmployeeExResult></UpdateEmployeeExResponse></soap:Body></soap:Envelope>	2026-01-16 18:00:38.18+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <UpdateEmployeeEx xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <EmployeeCode>400002</EmployeeCode>\n      <EmployeeName>Samkit Modi</EmployeeName>\n      <EmployeeLocation></EmployeeLocation>\n      <EmployeeRole>0</EmployeeRole>\n      <EmployeeVerificationType>0</EmployeeVerificationType>\n      <EmployeeExpiryFrom>2026-01-16</EmployeeExpiryFrom>\n      <EmployeeExpiryTo>2099-12-31</EmployeeExpiryTo>\n      <EmployeeCardNumber></EmployeeCardNumber>\n      <GroupId>1</GroupId>\n      <EmployeePhoto></EmployeePhoto></UpdateEmployeeEx>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
73	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult>error</DeviceCommand_BlockUnBlockUserResult></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 18:02:00.097+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>400002</EmployeeCode>\n      <BlockUser>true</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
74	\N	UpdateEmployeeEx	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><UpdateEmployeeExResponse xmlns="http://tempuri.org/"><UpdateEmployeeExResult>error</UpdateEmployeeExResult></UpdateEmployeeExResponse></soap:Body></soap:Envelope>	2026-01-16 18:04:50.24+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <UpdateEmployeeEx xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <EmployeeCode>400002</EmployeeCode>\n      <EmployeeName>Samkit Modi</EmployeeName>\n      <EmployeeLocation></EmployeeLocation>\n      <EmployeeRole>0</EmployeeRole>\n      <EmployeeVerificationType>0</EmployeeVerificationType>\n      <EmployeeExpiryFrom>2026-01-16 00:00:00</EmployeeExpiryFrom>\n      <EmployeeExpiryTo>2099-12-31 23:59:59</EmployeeExpiryTo>\n      <EmployeeCardNumber></EmployeeCardNumber>\n      <GroupId>1</GroupId>\n      <EmployeePhoto></EmployeePhoto></UpdateEmployeeEx>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
75	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 18:05:00.084+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 12:30:00</varFromDate>\n      <varToDate>2026-01-16 12:35:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
76	\N	UpdateEmployeeEx	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><UpdateEmployeeExResponse xmlns="http://tempuri.org/"><UpdateEmployeeExResult>error</UpdateEmployeeExResult></UpdateEmployeeExResponse></soap:Body></soap:Envelope>	2026-01-16 18:06:49.104+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <UpdateEmployeeEx xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <EmployeeCode>400002</EmployeeCode>\n      <EmployeeName>Samkit Modi</EmployeeName>\n      <EmployeeRole>0</EmployeeRole>\n      <EmployeeExpiryFrom>2026-01-16 00:00:00</EmployeeExpiryFrom>\n      <EmployeeExpiryTo>2099-12-31 23:59:59</EmployeeExpiryTo>\n      <EmployeeCardNumber>0</EmployeeCardNumber>\n      <GroupId>1</GroupId></UpdateEmployeeEx>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
77	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult>error</DeviceCommand_BlockUnBlockUserResult></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 18:08:00.098+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>400002</EmployeeCode>\n      <BlockUser>true</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
78	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 18:10:00.094+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 12:35:00</varFromDate>\n      <varToDate>2026-01-16 12:40:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
79	\N	UpdateEmployeeEx	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><UpdateEmployeeExResponse xmlns="http://tempuri.org/"><UpdateEmployeeExResult>error</UpdateEmployeeExResult></UpdateEmployeeExResponse></soap:Body></soap:Envelope>	2026-01-16 18:11:46.246+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <UpdateEmployeeEx xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <EmployeeCode>400002</EmployeeCode>\n      <EmployeeName>Samkit Modi</EmployeeName>\n      <EmployeeLocation></EmployeeLocation>\n      <EmployeeRole>0</EmployeeRole>\n      <EmployeeVerificationType>0</EmployeeVerificationType>\n      <EmployeeExpiryFrom>2026-01-16 00:00:00</EmployeeExpiryFrom>\n      <EmployeeExpiryTo>2099-12-31 23:59:59</EmployeeExpiryTo>\n      <EmployeeCardNumber>0</EmployeeCardNumber>\n      <GroupId>1</GroupId>\n      <EmployeePhoto></EmployeePhoto></UpdateEmployeeEx>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
80	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult>error</DeviceCommand_BlockUnBlockUserResult></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 18:12:00.099+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>400002</EmployeeCode>\n      <BlockUser>true</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
81	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult /></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 18:13:55.288+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>2</EmployeeCode>\n      <BlockUser>false</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
82	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult /></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 18:14:00.121+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>2</EmployeeCode>\n      <BlockUser>true</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
83	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 18:15:00.106+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 12:40:00</varFromDate>\n      <varToDate>2026-01-16 12:45:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
84	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult /></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 18:15:05.432+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>2</EmployeeCode>\n      <BlockUser>false</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
85	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult /></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 18:16:00.101+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>2</EmployeeCode>\n      <BlockUser>true</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
86	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult /></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 18:18:01.341+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>2</EmployeeCode>\n      <BlockUser>false</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
87	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 18:20:00.092+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 12:45:00</varFromDate>\n      <varToDate>2026-01-16 12:50:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
88	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult /></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 18:20:00.139+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>2</EmployeeCode>\n      <BlockUser>true</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
89	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 18:25:00.107+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 12:50:00</varFromDate>\n      <varToDate>2026-01-16 12:55:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
90	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 18:30:00.115+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 12:55:00</varFromDate>\n      <varToDate>2026-01-16 13:00:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
91	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 18:35:00.055+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 13:00:00</varFromDate>\n      <varToDate>2026-01-16 13:05:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
92	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 18:40:00.085+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 13:05:00</varFromDate>\n      <varToDate>2026-01-16 13:10:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
93	\N	UpdateEmployeeEx	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><UpdateEmployeeExResponse xmlns="http://tempuri.org/"><UpdateEmployeeExResult>success</UpdateEmployeeExResult></UpdateEmployeeExResponse></soap:Body></soap:Envelope>	2026-01-16 18:41:56.203+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <UpdateEmployeeEx xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <EmployeeCode>400006</EmployeeCode>\n      <EmployeeName>ASHMIT JAIN</EmployeeName>\n      <EmployeeLocation>WEB-01</EmployeeLocation>\n      <EmployeeRole>Member</EmployeeRole>\n      <EmployeeVerificationType>1</EmployeeVerificationType>\n      <EmployeeExpiryFrom>2026-01-16T00:00:00</EmployeeExpiryFrom>\n      <EmployeeExpiryTo>2026-02-15T23:59:59</EmployeeExpiryTo>\n      <EmployeeCardNumber>400006</EmployeeCardNumber>\n      <GroupId>1</GroupId>\n      <EmployeePhoto></EmployeePhoto></UpdateEmployeeEx>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
94	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 18:45:00.056+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 13:10:00</varFromDate>\n      <varToDate>2026-01-16 13:15:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
95	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult /></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 18:49:21.659+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>400002</EmployeeCode>\n      <BlockUser>false</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
96	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 18:50:00.081+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 13:15:00</varFromDate>\n      <varToDate>2026-01-16 13:20:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
97	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult /></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 18:50:00.092+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>400002</EmployeeCode>\n      <BlockUser>true</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
98	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 18:55:00.104+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 13:20:00</varFromDate>\n      <varToDate>2026-01-16 13:25:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
99	\N	UpdateEmployeeEx	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><UpdateEmployeeExResponse xmlns="http://tempuri.org/"><UpdateEmployeeExResult>success</UpdateEmployeeExResult></UpdateEmployeeExResponse></soap:Body></soap:Envelope>	2026-01-16 19:03:41.767+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <UpdateEmployeeEx xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <EmployeeCode>400007</EmployeeCode>\n      <EmployeeName>Akash Saini</EmployeeName>\n      <EmployeeLocation>WEB-01</EmployeeLocation>\n      <EmployeeRole>Member</EmployeeRole>\n      <EmployeeVerificationType>1</EmployeeVerificationType>\n      <EmployeeExpiryFrom>2026-01-16T00:00:00</EmployeeExpiryFrom>\n      <EmployeeExpiryTo>2026-02-15T23:59:59</EmployeeExpiryTo>\n      <EmployeeCardNumber>400007</EmployeeCardNumber>\n      <GroupId>1</GroupId>\n      <EmployeePhoto></EmployeePhoto></UpdateEmployeeEx>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
100	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult /></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 19:04:00.123+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>400007</EmployeeCode>\n      <BlockUser>true</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
101	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 19:05:00.056+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 13:25:00</varFromDate>\n      <varToDate>2026-01-16 13:35:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
102	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 19:10:00.053+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 13:35:00</varFromDate>\n      <varToDate>2026-01-16 13:40:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
103	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult /></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 19:12:33.722+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>400002</EmployeeCode>\n      <BlockUser>false</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
104	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult /></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 19:12:49.963+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>400002</EmployeeCode>\n      <BlockUser>false</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
105	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult /></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 19:14:00.154+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>400002</EmployeeCode>\n      <BlockUser>true</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
106	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 19:15:00.086+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 13:40:00</varFromDate>\n      <varToDate>2026-01-16 13:45:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
107	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult /></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 19:16:00.072+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>400002</EmployeeCode>\n      <BlockUser>false</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
108	\N	DeviceCommand_BlockUnBlockUser	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_BlockUnBlockUserResponse xmlns="http://tempuri.org/"><DeviceCommand_BlockUnBlockUserResult /></DeviceCommand_BlockUnBlockUserResponse></soap:Body></soap:Envelope>	2026-01-16 19:18:00.231+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <EmployeeCode>400002</EmployeeCode>\n      <BlockUser>true</BlockUser>\n    </DeviceCommand_BlockUnBlockUser>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
109	\N	DeviceCommand_GetDeviceLogs	success	<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema"><soap:Body><DeviceCommand_GetDeviceLogsResponse xmlns="http://tempuri.org/"><DeviceCommand_GetDeviceLogsResult /></DeviceCommand_GetDeviceLogsResponse></soap:Body></soap:Envelope>	2026-01-16 19:20:00.214+05:30	<?xml version="1.0" encoding="utf-8"?>\n<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">\n  <soap:Body>\n    <DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">\n      <UserName>essl</UserName>\n      <Password>essl</Password>\n      <DeviceSerialNumber>MSD4253300302</DeviceSerialNumber>\n      <varFromDate>2026-01-16 13:45:00</varFromDate>\n      <varToDate>2026-01-16 13:50:00</varToDate>\n    </DeviceCommand_GetDeviceLogs>\n  </soap:Body>\n</soap:Envelope>	172.0.1.113
\.


--
-- TOC entry 5382 (class 0 OID 95090)
-- Dependencies: 231
-- Data for Name: diet_plan_details; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.diet_plan_details (id, diet_plan_id, food_id, custom_food_name, day_name, meal_time, quantity_amount, quantity_unit, instructions, sort_order) FROM stdin;
\.


--
-- TOC entry 5384 (class 0 OID 95103)
-- Dependencies: 233
-- Data for Name: diet_plans; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.diet_plans (id, name, creator_id, target_calories, description, status, priority, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 5386 (class 0 OID 95118)
-- Dependencies: 235
-- Data for Name: exercise_library; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.exercise_library (id, name, muscle_group, video_url, instructions, status, priority, created_at) FROM stdin;
\.


--
-- TOC entry 5388 (class 0 OID 95132)
-- Dependencies: 237
-- Data for Name: food_library; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.food_library (id, name, base_quantity, base_unit, calories, protein_g, carbs_g, fats_g, is_vegetarian, status, priority, created_at) FROM stdin;
\.


--
-- TOC entry 5390 (class 0 OID 95147)
-- Dependencies: 239
-- Data for Name: gym_branches; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.gym_branches (id, name, code, address, phone, email, manager_name, status, priority, created_at, updated_at) FROM stdin;
1	Campus Gym	CAMPUS	Main Campus	+91-9999999999	campus.gym@university.edu	\N	t	0	2026-01-15 15:42:27.139+05:30	2026-01-15 15:42:27.139+05:30
2	Vardhman Bhawan Gym	VAR7	TMU Vardhman Bhawan	9638527410	aayushm.webdev@tmu.ac.in	Test	t	0	2026-01-16 17:16:28.568+05:30	2026-01-16 17:16:28.568+05:30
\.


--
-- TOC entry 5392 (class 0 OID 95163)
-- Dependencies: 241
-- Data for Name: invoices; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.invoices (id, invoice_number, user_id, subscription_id, subtotal, tax_amount, discount_amount, total_amount, paid_amount, due_amount, status, generated_at, taxes) FROM stdin;
2	INV-20260116-0001	2	2	1000.00	0.00	0.00	1000.00	1000.00	0.00	Paid	2026-01-16 17:42:22.409+05:30	[]
3	INV-20260116-0002	2	3	1000.00	0.00	0.00	1000.00	1000.00	0.00	Paid	2026-01-16 17:44:41.223+05:30	[]
4	INV-20260116-0003	6	4	1000.00	0.00	0.00	1000.00	1000.00	0.00	Paid	2026-01-16 18:41:56.1+05:30	[]
5	INV-20260116-0004	7	5	1000.00	0.00	10.00	990.00	990.00	0.00	Paid	2026-01-16 19:03:41.65+05:30	[]
\.


--
-- TOC entry 5394 (class 0 OID 95184)
-- Dependencies: 243
-- Data for Name: member_diet_assignments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.member_diet_assignments (id, user_id, diet_plan_id, assigned_by, start_date, end_date, is_active, created_at) FROM stdin;
\.


--
-- TOC entry 5396 (class 0 OID 95197)
-- Dependencies: 245
-- Data for Name: member_workout_assignments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.member_workout_assignments (id, user_id, workout_plan_id, assigned_by, start_date, end_date, is_active, created_at) FROM stdin;
\.


--
-- TOC entry 5398 (class 0 OID 95210)
-- Dependencies: 247
-- Data for Name: packages; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.packages (id, branch_id, name, duration_days, base_price, description, status, priority, created_at) FROM stdin;
2	1	Monthly Basic	30	1000.00	Basic Monthly Package	t	0	2026-01-16 17:17:13.914+05:30
\.


--
-- TOC entry 5400 (class 0 OID 95226)
-- Dependencies: 249
-- Data for Name: payments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.payments (id, invoice_id, amount, method, transaction_ref, paid_at) FROM stdin;
2	2	1000.00	cash	\N	2026-01-16 17:42:22.412+05:30
3	3	1000.00	cash	\N	2026-01-16 17:44:41.224+05:30
4	4	1000.00	cash	\N	2026-01-16 18:41:56.102+05:30
5	5	990.00	cash	\N	2026-01-16 19:03:41.651+05:30
\.


--
-- TOC entry 5402 (class 0 OID 95238)
-- Dependencies: 251
-- Data for Name: permissions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.permissions (id, slug, resource, action, description, status, created_at, updated_at) FROM stdin;
2	data.access_all	data	access_all	Access all data across all branches	t	2026-01-15 16:32:29.891+05:30	2026-01-15 16:32:29.891+05:30
3	member.create	member	create	Create new members	t	2026-01-15 16:32:29.894+05:30	2026-01-15 16:32:29.894+05:30
4	member.read	member	read	View members	t	2026-01-15 16:32:29.896+05:30	2026-01-15 16:32:29.896+05:30
5	member.update	member	update	Update member information	t	2026-01-15 16:32:29.898+05:30	2026-01-15 16:32:29.898+05:30
6	member.delete	member	delete	Delete members	t	2026-01-15 16:32:29.9+05:30	2026-01-15 16:32:29.9+05:30
7	employee.create	employee	create	Create new employees	t	2026-01-15 16:32:29.901+05:30	2026-01-15 16:32:29.901+05:30
8	employee.read	employee	read	View employees	t	2026-01-15 16:32:29.902+05:30	2026-01-15 16:32:29.902+05:30
9	employee.update	employee	update	Update employee information	t	2026-01-15 16:32:29.903+05:30	2026-01-15 16:32:29.903+05:30
10	employee.delete	employee	delete	Delete employees	t	2026-01-15 16:32:29.904+05:30	2026-01-15 16:32:29.904+05:30
11	package.create	package	create	Create new packages	t	2026-01-15 16:32:29.905+05:30	2026-01-15 16:32:29.905+05:30
12	package.read	package	read	View packages	t	2026-01-15 16:32:29.905+05:30	2026-01-15 16:32:29.905+05:30
13	package.update	package	update	Update packages	t	2026-01-15 16:32:29.906+05:30	2026-01-15 16:32:29.906+05:30
14	package.delete	package	delete	Delete packages	t	2026-01-15 16:32:29.907+05:30	2026-01-15 16:32:29.907+05:30
15	subscription.create	subscription	create	Create subscriptions	t	2026-01-15 16:32:29.908+05:30	2026-01-15 16:32:29.908+05:30
16	subscription.read	subscription	read	View subscriptions	t	2026-01-15 16:32:29.909+05:30	2026-01-15 16:32:29.909+05:30
17	subscription.update	subscription	update	Update subscriptions	t	2026-01-15 16:32:29.911+05:30	2026-01-15 16:32:29.911+05:30
18	subscription.delete	subscription	delete	Delete subscriptions	t	2026-01-15 16:32:29.912+05:30	2026-01-15 16:32:29.912+05:30
19	invoice.create	invoice	create	Create invoices	t	2026-01-15 16:32:29.913+05:30	2026-01-15 16:32:29.913+05:30
20	invoice.read	invoice	read	View invoices	t	2026-01-15 16:32:29.914+05:30	2026-01-15 16:32:29.914+05:30
21	invoice.update	invoice	update	Update invoices	t	2026-01-15 16:32:29.915+05:30	2026-01-15 16:32:29.915+05:30
22	invoice.delete	invoice	delete	Delete invoices	t	2026-01-15 16:32:29.916+05:30	2026-01-15 16:32:29.916+05:30
23	report.view	report	view	View reports	t	2026-01-15 16:32:29.917+05:30	2026-01-15 16:32:29.917+05:30
24	shift.manage	shift	manage	Manage shifts	t	2026-01-15 16:32:29.918+05:30	2026-01-15 16:32:29.918+05:30
25	biometric.manage	biometric	manage	Manage biometric devices	t	2026-01-15 16:32:29.919+05:30	2026-01-15 16:32:29.919+05:30
26	branch.read	branch	read	View branches	t	2026-01-15 16:32:29.92+05:30	2026-01-15 16:32:29.92+05:30
27	branch.create	branch	create	Create branches	t	2026-01-15 16:32:29.921+05:30	2026-01-15 16:32:29.921+05:30
28	branch.update	branch	update	Update branches	t	2026-01-15 16:32:29.922+05:30	2026-01-15 16:32:29.922+05:30
29	branch.delete	branch	delete	Delete branches	t	2026-01-15 16:32:29.923+05:30	2026-01-15 16:32:29.923+05:30
\.


--
-- TOC entry 5403 (class 0 OID 95253)
-- Dependencies: 252
-- Data for Name: role_permissions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.role_permissions (role_id, permission_id, created_at) FROM stdin;
1	2	2026-01-15 16:32:29.927+05:30
1	3	2026-01-15 16:32:29.929+05:30
1	4	2026-01-15 16:32:29.93+05:30
1	5	2026-01-15 16:32:29.93+05:30
1	6	2026-01-15 16:32:29.931+05:30
1	7	2026-01-15 16:32:29.932+05:30
1	8	2026-01-15 16:32:29.933+05:30
1	9	2026-01-15 16:32:29.934+05:30
1	10	2026-01-15 16:32:29.935+05:30
1	11	2026-01-15 16:32:29.936+05:30
1	12	2026-01-15 16:32:29.937+05:30
1	13	2026-01-15 16:32:29.938+05:30
1	14	2026-01-15 16:32:29.939+05:30
1	15	2026-01-15 16:32:29.94+05:30
1	16	2026-01-15 16:32:29.94+05:30
1	17	2026-01-15 16:32:29.941+05:30
1	18	2026-01-15 16:32:29.942+05:30
1	19	2026-01-15 16:32:29.943+05:30
1	20	2026-01-15 16:32:29.944+05:30
1	21	2026-01-15 16:32:29.945+05:30
1	22	2026-01-15 16:32:29.946+05:30
1	23	2026-01-15 16:32:29.948+05:30
1	24	2026-01-15 16:32:29.949+05:30
1	25	2026-01-15 16:32:29.95+05:30
1	26	2026-01-15 16:32:29.951+05:30
1	27	2026-01-15 16:32:29.952+05:30
1	28	2026-01-15 16:32:29.953+05:30
1	29	2026-01-15 16:32:29.954+05:30
\.


--
-- TOC entry 5405 (class 0 OID 95262)
-- Dependencies: 254
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.roles (id, name, display_name, description, status, created_at, updated_at) FROM stdin;
3	branch_manager	Branch Manager	Branch Manager of a gym 	t	2026-01-15 17:49:20.431+05:30	2026-01-15 17:49:20.431+05:30
1	super_admin	Super Admin	Super Administrator with full access	t	2026-01-15 15:42:27.148+05:30	2026-01-15 15:42:27.148+05:30
2	member	Gym Member 	Gym Member	t	2026-01-15 15:42:27.15+05:30	2026-01-15 15:42:27.15+05:30
\.


--
-- TOC entry 5407 (class 0 OID 95276)
-- Dependencies: 256
-- Data for Name: shifts; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.shifts (id, branch_id, name, start_time, end_time, description, status, created_at, updated_at) FROM stdin;
2	1	M1	05:00:00	06:30:00	Morning Male Shift	t	2026-01-16 17:22:17.113+05:30	2026-01-16 17:22:17.113+05:30
3	1	E2	18:00:00	19:30:00	Males evening shift 	t	2026-01-16 18:41:09.493+05:30	2026-01-16 18:41:09.493+05:30
\.


--
-- TOC entry 5409 (class 0 OID 95292)
-- Dependencies: 258
-- Data for Name: subscription_freezes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.subscription_freezes (id, subscription_id, freeze_date, unfreeze_date, days_frozen, reason, created_at) FROM stdin;
\.


--
-- TOC entry 5411 (class 0 OID 95305)
-- Dependencies: 260
-- Data for Name: subscriptions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.subscriptions (id, user_id, package_id, start_date, end_date, status, frozen_start_date, frozen_end_date, freeze_reason, created_at, updated_at) FROM stdin;
2	2	2	2026-01-16	2026-02-15	cancelled	\N	\N	\N	2026-01-16 17:42:22.403+05:30	2026-01-16 17:44:31.164+05:30
3	2	2	2026-01-16	2026-02-15	active	\N	\N	\N	2026-01-16 17:44:41.221+05:30	2026-01-16 17:44:41.221+05:30
4	6	2	2026-01-16	2026-02-15	active	\N	\N	\N	2026-01-16 18:41:56.097+05:30	2026-01-16 18:41:56.097+05:30
5	7	2	2026-01-16	2026-02-15	active	\N	\N	\N	2026-01-16 19:03:41.647+05:30	2026-01-16 19:03:41.647+05:30
\.


--
-- TOC entry 5412 (class 0 OID 95321)
-- Dependencies: 261
-- Data for Name: user_branch_access; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_branch_access (user_id, branch_id, created_at) FROM stdin;
1	1	2026-01-15 15:42:27.225+05:30
2	1	2026-01-16 12:21:47.242+05:30
3	1	2026-01-16 16:50:22.956+05:30
6	1	2026-01-16 17:16:41.805+05:30
7	1	2026-01-16 19:03:01.197+05:30
\.


--
-- TOC entry 5413 (class 0 OID 95329)
-- Dependencies: 262
-- Data for Name: user_branches; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_branches (user_id, branch_id, assigned_at, assigned_by) FROM stdin;
1	1	2026-01-15 15:42:27.223+05:30	1
2	1	2026-01-16 12:21:47.245+05:30	\N
6	1	2026-01-16 17:16:41.807+05:30	\N
7	1	2026-01-16 19:03:01.198+05:30	\N
\.


--
-- TOC entry 5420 (class 0 OID 95381)
-- Dependencies: 269
-- Data for Name: user_roles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_roles (user_id, role_id, created_at) FROM stdin;
1	1	2026-01-15 15:42:27.221+05:30
2	2	2026-01-16 11:50:57.257+05:30
3	3	2026-01-16 16:50:22.949+05:30
6	2	2026-01-16 17:14:54.81+05:30
7	2	2026-01-16 19:03:01.195+05:30
\.


--
-- TOC entry 5415 (class 0 OID 95338)
-- Dependencies: 264
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, auth_user_id, email, password_hash, first_name, last_name, phone, member_type, university_code, sponsor_employee_code, biometric_id, relationship_type, dob, gender, address, emergency_contact_name, emergency_contact_phone, height_cm, weight_kg, blood_group, medical_history, profile_photo_url, is_active, created_at, updated_at, shift_id) FROM stdin;
1	5d65a8fd-7fd3-49b7-9394-628e0cedd084	akashgirotra1992@gmail.com	$2b$10$qyp8B/k8xZfGilZsSxtITua8KizLvMY.1n.hNWupJyTrxD6/9ZMW6	Akash	Girotra	918218658334	\N	\N	EMP001	\N	\N	1990-05-12	Male	University Administration Block, Main Campus	Admin Emergency	+91-9999999999	175.00	75.00	O+	\N	/api/uploads/profile-pictures/user-1-1767178550588.png	t	2026-01-15 15:42:27.213+05:30	2026-01-15 15:42:27.213+05:30	\N
3	\N	shagunk035@gmail.com	$2b$10$A.MdzUtqszAI3UmtjZlzv.7RMrFKX4K1.2nP4u83eu9qW8XwW.hRG	Shagun	Kumar	8009208704	Employee	\N	\N	\N	\N	2001-01-11	Male	Moradabad	\N	\N	\N	\N	\N	\N	\N	t	2026-01-16 16:50:22.949+05:30	2026-01-16 16:50:22.949+05:30	\N
6	08fa77cc-2cb2-4b7d-8b0f-343a5e23ddcb	jainashmit143@gmail.com	$2b$10$ZdFPQE5W3WbhHyEGipCuv.GAfbya1b3ugbBSsrR.FiTFZFwmMKb9O	ASHMIT	JAIN	7217442932	Student	ST/043632	\N	400006	\N	2005-06-04	Male	TMU	Samkit Modi	7999827452	169.99	95.00		\N	\N	t	2026-01-16 17:14:54.807+05:30	2026-01-16 17:16:41.804+05:30	3
7	\N	akashk.webdev@tmu.ac.in	$2b$10$VUXokp4T5mnv2PgGS2LaSOW2dUB1MXQ8E6TK5yxEQ567pCw18SqYC	Akash	Saini	7065544336	Employee	TMU06566	\N	400007	\N	2000-01-17	Male	TMU	Samkit Modi	7999827452	187.96	120.00	A+	sssssssssssssss	\N	t	2026-01-16 19:03:01.188+05:30	2026-01-16 19:03:01.188+05:30	2
2	20d8f1d4-509b-4d93-b021-2d3f63b4ef4c	samkit.webdev@tmu.ac.in	$2b$10$246bwPzOA.ImDZ7yubr0oOM.Dqx1Ey6yVorkujODkQMSd8sXPV23O	Samkit	Modi	8889995219	Student	TMU08568	\N	400002	\N	2000-10-28	Male	TMU	Samkit Modi	7999827452	170.00	89.97	O-	\N	\N	t	2026-01-16 11:50:57.247+05:30	2026-01-16 12:21:47.234+05:30	2
\.


--
-- TOC entry 5417 (class 0 OID 95353)
-- Dependencies: 266
-- Data for Name: workout_plan_details; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.workout_plan_details (id, workout_plan_id, exercise_id, day_name, sets, reps, rest_seconds, notes, sort_order) FROM stdin;
\.


--
-- TOC entry 5419 (class 0 OID 95369)
-- Dependencies: 268
-- Data for Name: workout_plans; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.workout_plans (id, name, creator_id, difficulty_level, status, priority, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 5450 (class 0 OID 0)
-- Dependencies: 219
-- Name: attendance_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.attendance_logs_id_seq', 1, false);


--
-- TOC entry 5451 (class 0 OID 0)
-- Dependencies: 221
-- Name: biometric_devices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.biometric_devices_id_seq', 2, true);


--
-- TOC entry 5452 (class 0 OID 0)
-- Dependencies: 224
-- Name: device_membership_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.device_membership_id_seq', 53, true);


--
-- TOC entry 5453 (class 0 OID 0)
-- Dependencies: 226
-- Name: device_shift_groups_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.device_shift_groups_id_seq', 1, false);


--
-- TOC entry 5454 (class 0 OID 0)
-- Dependencies: 228
-- Name: device_sync_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.device_sync_logs_id_seq', 109, true);


--
-- TOC entry 5455 (class 0 OID 0)
-- Dependencies: 230
-- Name: diet_plan_details_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.diet_plan_details_id_seq', 1, false);


--
-- TOC entry 5456 (class 0 OID 0)
-- Dependencies: 232
-- Name: diet_plans_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.diet_plans_id_seq', 1, true);


--
-- TOC entry 5457 (class 0 OID 0)
-- Dependencies: 234
-- Name: exercise_library_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.exercise_library_id_seq', 1, true);


--
-- TOC entry 5458 (class 0 OID 0)
-- Dependencies: 236
-- Name: food_library_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.food_library_id_seq', 1, true);


--
-- TOC entry 5459 (class 0 OID 0)
-- Dependencies: 238
-- Name: gym_branches_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.gym_branches_id_seq', 2, true);


--
-- TOC entry 5460 (class 0 OID 0)
-- Dependencies: 240
-- Name: invoices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.invoices_id_seq', 5, true);


--
-- TOC entry 5461 (class 0 OID 0)
-- Dependencies: 242
-- Name: member_diet_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.member_diet_assignments_id_seq', 1, false);


--
-- TOC entry 5462 (class 0 OID 0)
-- Dependencies: 244
-- Name: member_workout_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.member_workout_assignments_id_seq', 1, false);


--
-- TOC entry 5463 (class 0 OID 0)
-- Dependencies: 246
-- Name: packages_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.packages_id_seq', 2, true);


--
-- TOC entry 5464 (class 0 OID 0)
-- Dependencies: 248
-- Name: payments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.payments_id_seq', 5, true);


--
-- TOC entry 5465 (class 0 OID 0)
-- Dependencies: 250
-- Name: permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.permissions_id_seq', 29, true);


--
-- TOC entry 5466 (class 0 OID 0)
-- Dependencies: 253
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.roles_id_seq', 3, true);


--
-- TOC entry 5467 (class 0 OID 0)
-- Dependencies: 255
-- Name: shifts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.shifts_id_seq', 3, true);


--
-- TOC entry 5468 (class 0 OID 0)
-- Dependencies: 257
-- Name: subscription_freezes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.subscription_freezes_id_seq', 1, false);


--
-- TOC entry 5469 (class 0 OID 0)
-- Dependencies: 259
-- Name: subscriptions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.subscriptions_id_seq', 5, true);


--
-- TOC entry 5470 (class 0 OID 0)
-- Dependencies: 263
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 7, true);


--
-- TOC entry 5471 (class 0 OID 0)
-- Dependencies: 265
-- Name: workout_plan_details_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.workout_plan_details_id_seq', 1, false);


--
-- TOC entry 5472 (class 0 OID 0)
-- Dependencies: 267
-- Name: workout_plans_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.workout_plans_id_seq', 1, true);


-- Completed on 2026-01-16 19:21:29

--
-- PostgreSQL database dump complete
--

\unrestrict 6s9r7jiFyQi0XbeKbr7waEdGOapZ8yfVuzXbzxXaBnCyYkFKhW1bZu2Gk6pHtWn

