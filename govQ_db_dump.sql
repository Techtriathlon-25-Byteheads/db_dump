--
-- PostgreSQL database dump
--

-- Dumped from database version 16.9 (Ubuntu 16.9-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.9 (Ubuntu 16.9-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: AppointmentStatus; Type: TYPE; Schema: public; Owner: govapp_user
--

CREATE TYPE public."AppointmentStatus" AS ENUM (
    'scheduled',
    'confirmed',
    'in_progress',
    'completed',
    'cancelled',
    'no_show',
    'rescheduled'
);


ALTER TYPE public."AppointmentStatus" OWNER TO govapp_user;

--
-- Name: AppointmentType; Type: TYPE; Schema: public; Owner: govapp_user
--

CREATE TYPE public."AppointmentType" AS ENUM (
    'new_application',
    'document_collection',
    'consultation',
    'followup',
    'renewal'
);


ALTER TYPE public."AppointmentType" OWNER TO govapp_user;

--
-- Name: ChatMessageType; Type: TYPE; Schema: public; Owner: govapp_user
--

CREATE TYPE public."ChatMessageType" AS ENUM (
    'citizen',
    'agent',
    'system',
    'bot'
);


ALTER TYPE public."ChatMessageType" OWNER TO govapp_user;

--
-- Name: Gender; Type: TYPE; Schema: public; Owner: govapp_user
--

CREATE TYPE public."Gender" AS ENUM (
    'M',
    'F',
    'Other',
    'Prefer not to say'
);


ALTER TYPE public."Gender" OWNER TO govapp_user;

--
-- Name: LoginAccessMethod; Type: TYPE; Schema: public; Owner: govapp_user
--

CREATE TYPE public."LoginAccessMethod" AS ENUM (
    'web',
    'mobile_app',
    'api',
    'kiosk'
);


ALTER TYPE public."LoginAccessMethod" OWNER TO govapp_user;

--
-- Name: LoginMethod; Type: TYPE; Schema: public; Owner: govapp_user
--

CREATE TYPE public."LoginMethod" AS ENUM (
    'password',
    'otp',
    'oauth',
    'biometric',
    'digital_id'
);


ALTER TYPE public."LoginMethod" OWNER TO govapp_user;

--
-- Name: OtpDeliveryMethod; Type: TYPE; Schema: public; Owner: govapp_user
--

CREATE TYPE public."OtpDeliveryMethod" AS ENUM (
    'email',
    'sms',
    'app_notification',
    'voice_call'
);


ALTER TYPE public."OtpDeliveryMethod" OWNER TO govapp_user;

--
-- Name: OtpType; Type: TYPE; Schema: public; Owner: govapp_user
--

CREATE TYPE public."OtpType" AS ENUM (
    'login',
    'password_reset',
    'email_verification',
    'phone_verification',
    'transaction_auth'
);


ALTER TYPE public."OtpType" OWNER TO govapp_user;

--
-- Name: PriorityLevel; Type: TYPE; Schema: public; Owner: govapp_user
--

CREATE TYPE public."PriorityLevel" AS ENUM (
    'normal',
    'urgent',
    'emergency'
);


ALTER TYPE public."PriorityLevel" OWNER TO govapp_user;

--
-- Name: ReportType; Type: TYPE; Schema: public; Owner: govapp_user
--

CREATE TYPE public."ReportType" AS ENUM (
    'application',
    'certificate',
    'permit',
    'license',
    'receipt',
    'status_update',
    'other'
);


ALTER TYPE public."ReportType" OWNER TO govapp_user;

--
-- Name: Role; Type: TYPE; Schema: public; Owner: govapp_user
--

CREATE TYPE public."Role" AS ENUM (
    'CITIZEN',
    'ADMIN',
    'SUPER_ADMIN'
);


ALTER TYPE public."Role" OWNER TO govapp_user;

--
-- Name: ServiceCategory; Type: TYPE; Schema: public; Owner: govapp_user
--

CREATE TYPE public."ServiceCategory" AS ENUM (
    'licensing',
    'permits',
    'certificates',
    'registration',
    'tax',
    'social',
    'legal',
    'other'
);


ALTER TYPE public."ServiceCategory" OWNER TO govapp_user;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: DIM_departments; Type: TABLE; Schema: public; Owner: govapp_user
--

CREATE TABLE public."DIM_departments" (
    department_id character varying(25) NOT NULL,
    department_name character varying(100),
    description text,
    head_office_address jsonb,
    contact_info jsonb,
    operating_hours jsonb,
    is_active boolean DEFAULT true,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public."DIM_departments" OWNER TO govapp_user;

--
-- Name: DIM_departmentservice; Type: TABLE; Schema: public; Owner: govapp_user
--

CREATE TABLE public."DIM_departmentservice" (
    department_id character varying(25) NOT NULL,
    service_id character varying(25) NOT NULL
);


ALTER TABLE public."DIM_departmentservice" OWNER TO govapp_user;

--
-- Name: DIM_reports; Type: TABLE; Schema: public; Owner: govapp_user
--

CREATE TABLE public."DIM_reports" (
    report_id character varying(25) NOT NULL,
    report_title character varying(200),
    report_content text,
    report_type public."ReportType" DEFAULT 'other'::public."ReportType",
    document_number character varying(50),
    file_path character varying(500),
    file_type character varying(10),
    digital_signature text,
    created_by character varying(25),
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP,
    expires_at timestamp(3) without time zone
);


ALTER TABLE public."DIM_reports" OWNER TO govapp_user;

--
-- Name: DIM_services; Type: TABLE; Schema: public; Owner: govapp_user
--

CREATE TABLE public."DIM_services" (
    service_id character varying(25) NOT NULL,
    service_name character varying(100),
    description text,
    service_category public."ServiceCategory" DEFAULT 'other'::public."ServiceCategory",
    processing_time_days smallint,
    fee_amount numeric(10,2) DEFAULT 0.00,
    required_documents jsonb,
    eligibility_criteria text,
    online_available boolean DEFAULT true,
    appointment_required boolean DEFAULT false,
    is_active boolean DEFAULT true,
    max_capacity_per_slot integer DEFAULT 6,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP,
    operational_hours jsonb
);


ALTER TABLE public."DIM_services" OWNER TO govapp_user;

--
-- Name: DIM_users; Type: TABLE; Schema: public; Owner: govapp_user
--

CREATE TABLE public."DIM_users" (
    user_id character varying(25) NOT NULL,
    username character varying(50),
    password_hash character varying(255),
    email character varying(100),
    first_name character varying(50),
    last_name character varying(50),
    phone character varying(20),
    national_id character varying(20),
    date_of_birth date,
    gender public."Gender",
    address jsonb,
    preferred_language character varying(2) DEFAULT 'EN'::character varying,
    is_verified boolean DEFAULT false,
    is_active boolean DEFAULT true,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP,
    role public."Role" DEFAULT 'CITIZEN'::public."Role" NOT NULL
);


ALTER TABLE public."DIM_users" OWNER TO govapp_user;

--
-- Name: FACT_appointments; Type: TABLE; Schema: public; Owner: govapp_user
--

CREATE TABLE public."FACT_appointments" (
    appointment_id character varying(25) NOT NULL,
    user_id character varying(25) NOT NULL,
    department_id character varying(25) NOT NULL,
    service_id character varying(25) NOT NULL,
    report_id character varying(25),
    appointment_date date,
    appointment_time time(3) without time zone,
    status public."AppointmentStatus" DEFAULT 'scheduled'::public."AppointmentStatus",
    appointment_type public."AppointmentType" DEFAULT 'new_application'::public."AppointmentType",
    priority_level public."PriorityLevel" DEFAULT 'normal'::public."PriorityLevel",
    queue_number character varying(20),
    estimated_duration smallint DEFAULT 30,
    notes text,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public."FACT_appointments" OWNER TO govapp_user;

--
-- Name: FACT_chat_logs; Type: TABLE; Schema: public; Owner: govapp_user
--

CREATE TABLE public."FACT_chat_logs" (
    log_id bigint NOT NULL,
    user_id character varying(25) NOT NULL,
    session_id character varying(36),
    message_type public."ChatMessageType" DEFAULT 'citizen'::public."ChatMessageType",
    message text,
    is_resolved boolean DEFAULT false,
    satisfaction_rating smallint,
    "timestamp" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP,
    ip_address character varying(45)
);


ALTER TABLE public."FACT_chat_logs" OWNER TO govapp_user;

--
-- Name: FACT_chat_logs_log_id_seq; Type: SEQUENCE; Schema: public; Owner: govapp_user
--

CREATE SEQUENCE public."FACT_chat_logs_log_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."FACT_chat_logs_log_id_seq" OWNER TO govapp_user;

--
-- Name: FACT_chat_logs_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: govapp_user
--

ALTER SEQUENCE public."FACT_chat_logs_log_id_seq" OWNED BY public."FACT_chat_logs".log_id;


--
-- Name: FACT_logins; Type: TABLE; Schema: public; Owner: govapp_user
--

CREATE TABLE public."FACT_logins" (
    login_id bigint NOT NULL,
    user_id character varying(25) NOT NULL,
    login_timestamp timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    logout_timestamp timestamp(3) without time zone,
    ip_address character varying(45),
    user_agent character varying(500),
    location_city character varying(100),
    location_country character varying(2),
    access_method public."LoginAccessMethod" DEFAULT 'web'::public."LoginAccessMethod",
    login_method public."LoginMethod" DEFAULT 'password'::public."LoginMethod",
    success boolean DEFAULT true,
    failure_reason character varying(100),
    "sessionDuration" integer
);


ALTER TABLE public."FACT_logins" OWNER TO govapp_user;

--
-- Name: FACT_logins_login_id_seq; Type: SEQUENCE; Schema: public; Owner: govapp_user
--

CREATE SEQUENCE public."FACT_logins_login_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."FACT_logins_login_id_seq" OWNER TO govapp_user;

--
-- Name: FACT_logins_login_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: govapp_user
--

ALTER SEQUENCE public."FACT_logins_login_id_seq" OWNED BY public."FACT_logins".login_id;


--
-- Name: FACT_otp; Type: TABLE; Schema: public; Owner: govapp_user
--

CREATE TABLE public."FACT_otp" (
    otp_id bigint NOT NULL,
    user_id character varying(25) NOT NULL,
    otp_code character varying(6),
    otp_type public."OtpType" DEFAULT 'login'::public."OtpType",
    delivery_method public."OtpDeliveryMethod" DEFAULT 'email'::public."OtpDeliveryMethod",
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP,
    expires_at timestamp(3) without time zone,
    used_at timestamp(3) without time zone,
    attempts smallint DEFAULT 0,
    max_attempts smallint DEFAULT 3,
    is_active boolean DEFAULT true
);


ALTER TABLE public."FACT_otp" OWNER TO govapp_user;

--
-- Name: FACT_otp_otp_id_seq; Type: SEQUENCE; Schema: public; Owner: govapp_user
--

CREATE SEQUENCE public."FACT_otp_otp_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."FACT_otp_otp_id_seq" OWNER TO govapp_user;

--
-- Name: FACT_otp_otp_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: govapp_user
--

ALTER SEQUENCE public."FACT_otp_otp_id_seq" OWNED BY public."FACT_otp".otp_id;


--
-- Name: SUBMITTED_documents; Type: TABLE; Schema: public; Owner: govapp_user
--

CREATE TABLE public."SUBMITTED_documents" (
    "documentId" text NOT NULL,
    "appointmentId" character varying(25) NOT NULL,
    "externalDocumentId" text NOT NULL,
    "filePath" text NOT NULL,
    "mimeType" text NOT NULL,
    "originalFilename" text NOT NULL,
    "fileSizeBytes" integer NOT NULL,
    "isApproved" boolean DEFAULT false,
    remarks text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."SUBMITTED_documents" OWNER TO govapp_user;

--
-- Name: admin_service_assignments; Type: TABLE; Schema: public; Owner: govapp_user
--

CREATE TABLE public.admin_service_assignments (
    admin_id character varying(25) NOT NULL,
    service_id character varying(25) NOT NULL,
    "assignedAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.admin_service_assignments OWNER TO govapp_user;

--
-- Name: feedback; Type: TABLE; Schema: public; Owner: govapp_user
--

CREATE TABLE public.feedback (
    id text NOT NULL,
    rating integer NOT NULL,
    remarks text,
    "appointmentId" text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.feedback OWNER TO govapp_user;

--
-- Name: FACT_chat_logs log_id; Type: DEFAULT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."FACT_chat_logs" ALTER COLUMN log_id SET DEFAULT nextval('public."FACT_chat_logs_log_id_seq"'::regclass);


--
-- Name: FACT_logins login_id; Type: DEFAULT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."FACT_logins" ALTER COLUMN login_id SET DEFAULT nextval('public."FACT_logins_login_id_seq"'::regclass);


--
-- Name: FACT_otp otp_id; Type: DEFAULT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."FACT_otp" ALTER COLUMN otp_id SET DEFAULT nextval('public."FACT_otp_otp_id_seq"'::regclass);


--
-- Data for Name: DIM_departments; Type: TABLE DATA; Schema: public; Owner: govapp_user
--

COPY public."DIM_departments" (department_id, department_name, description, head_office_address, contact_info, operating_hours, is_active, created_at) FROM stdin;
\.


--
-- Data for Name: DIM_departmentservice; Type: TABLE DATA; Schema: public; Owner: govapp_user
--

COPY public."DIM_departmentservice" (department_id, service_id) FROM stdin;
\.


--
-- Data for Name: DIM_reports; Type: TABLE DATA; Schema: public; Owner: govapp_user
--

COPY public."DIM_reports" (report_id, report_title, report_content, report_type, document_number, file_path, file_type, digital_signature, created_by, created_at, expires_at) FROM stdin;
\.


--
-- Data for Name: DIM_services; Type: TABLE DATA; Schema: public; Owner: govapp_user
--

COPY public."DIM_services" (service_id, service_name, description, service_category, processing_time_days, fee_amount, required_documents, eligibility_criteria, online_available, appointment_required, is_active, max_capacity_per_slot, created_at, updated_at, operational_hours) FROM stdin;
\.


--
-- Data for Name: DIM_users; Type: TABLE DATA; Schema: public; Owner: govapp_user
--

COPY public."DIM_users" (user_id, username, password_hash, email, first_name, last_name, phone, national_id, date_of_birth, gender, address, preferred_language, is_verified, is_active, created_at, updated_at, role) FROM stdin;
SUPERADMIN01	\N	$2b$10$YkdvHDwtAFJ72rM07HG0nexxRSp6UoztNBq0EJ/T03Q/xM8HwbLx2	superadmin@gov.lk	Super	Admin	\N	\N	\N	\N	\N	EN	t	t	2025-08-16 17:08:59.656	2025-08-16 17:08:59.656	SUPER_ADMIN
\.


--
-- Data for Name: FACT_appointments; Type: TABLE DATA; Schema: public; Owner: govapp_user
--

COPY public."FACT_appointments" (appointment_id, user_id, department_id, service_id, report_id, appointment_date, appointment_time, status, appointment_type, priority_level, queue_number, estimated_duration, notes, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: FACT_chat_logs; Type: TABLE DATA; Schema: public; Owner: govapp_user
--

COPY public."FACT_chat_logs" (log_id, user_id, session_id, message_type, message, is_resolved, satisfaction_rating, "timestamp", ip_address) FROM stdin;
\.


--
-- Data for Name: FACT_logins; Type: TABLE DATA; Schema: public; Owner: govapp_user
--

COPY public."FACT_logins" (login_id, user_id, login_timestamp, logout_timestamp, ip_address, user_agent, location_city, location_country, access_method, login_method, success, failure_reason, "sessionDuration") FROM stdin;
\.


--
-- Data for Name: FACT_otp; Type: TABLE DATA; Schema: public; Owner: govapp_user
--

COPY public."FACT_otp" (otp_id, user_id, otp_code, otp_type, delivery_method, created_at, expires_at, used_at, attempts, max_attempts, is_active) FROM stdin;
\.


--
-- Data for Name: SUBMITTED_documents; Type: TABLE DATA; Schema: public; Owner: govapp_user
--

COPY public."SUBMITTED_documents" ("documentId", "appointmentId", "externalDocumentId", "filePath", "mimeType", "originalFilename", "fileSizeBytes", "isApproved", remarks, "createdAt", "updatedAt") FROM stdin;
\.


--
-- Data for Name: admin_service_assignments; Type: TABLE DATA; Schema: public; Owner: govapp_user
--

COPY public.admin_service_assignments (admin_id, service_id, "assignedAt") FROM stdin;
\.


--
-- Data for Name: feedback; Type: TABLE DATA; Schema: public; Owner: govapp_user
--

COPY public.feedback (id, rating, remarks, "appointmentId", "createdAt", "updatedAt") FROM stdin;
\.


--
-- Name: FACT_chat_logs_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: govapp_user
--

SELECT pg_catalog.setval('public."FACT_chat_logs_log_id_seq"', 1, false);


--
-- Name: FACT_logins_login_id_seq; Type: SEQUENCE SET; Schema: public; Owner: govapp_user
--

SELECT pg_catalog.setval('public."FACT_logins_login_id_seq"', 1, false);


--
-- Name: FACT_otp_otp_id_seq; Type: SEQUENCE SET; Schema: public; Owner: govapp_user
--

SELECT pg_catalog.setval('public."FACT_otp_otp_id_seq"', 1, false);


--
-- Name: DIM_departments DIM_departments_pkey; Type: CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."DIM_departments"
    ADD CONSTRAINT "DIM_departments_pkey" PRIMARY KEY (department_id);


--
-- Name: DIM_departmentservice DIM_departmentservice_pkey; Type: CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."DIM_departmentservice"
    ADD CONSTRAINT "DIM_departmentservice_pkey" PRIMARY KEY (department_id, service_id);


--
-- Name: DIM_reports DIM_reports_pkey; Type: CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."DIM_reports"
    ADD CONSTRAINT "DIM_reports_pkey" PRIMARY KEY (report_id);


--
-- Name: DIM_services DIM_services_pkey; Type: CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."DIM_services"
    ADD CONSTRAINT "DIM_services_pkey" PRIMARY KEY (service_id);


--
-- Name: DIM_users DIM_users_pkey; Type: CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."DIM_users"
    ADD CONSTRAINT "DIM_users_pkey" PRIMARY KEY (user_id);


--
-- Name: FACT_appointments FACT_appointments_pkey; Type: CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."FACT_appointments"
    ADD CONSTRAINT "FACT_appointments_pkey" PRIMARY KEY (appointment_id);


--
-- Name: FACT_chat_logs FACT_chat_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."FACT_chat_logs"
    ADD CONSTRAINT "FACT_chat_logs_pkey" PRIMARY KEY (log_id);


--
-- Name: FACT_logins FACT_logins_pkey; Type: CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."FACT_logins"
    ADD CONSTRAINT "FACT_logins_pkey" PRIMARY KEY (login_id);


--
-- Name: FACT_otp FACT_otp_pkey; Type: CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."FACT_otp"
    ADD CONSTRAINT "FACT_otp_pkey" PRIMARY KEY (otp_id);


--
-- Name: SUBMITTED_documents SUBMITTED_documents_pkey; Type: CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."SUBMITTED_documents"
    ADD CONSTRAINT "SUBMITTED_documents_pkey" PRIMARY KEY ("documentId");


--
-- Name: admin_service_assignments admin_service_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public.admin_service_assignments
    ADD CONSTRAINT admin_service_assignments_pkey PRIMARY KEY (admin_id, service_id);


--
-- Name: feedback feedback_pkey; Type: CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public.feedback
    ADD CONSTRAINT feedback_pkey PRIMARY KEY (id);


--
-- Name: SUBMITTED_documents_externalDocumentId_key; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE UNIQUE INDEX "SUBMITTED_documents_externalDocumentId_key" ON public."SUBMITTED_documents" USING btree ("externalDocumentId");


--
-- Name: document_number_UNIQUE; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE UNIQUE INDEX "document_number_UNIQUE" ON public."DIM_reports" USING btree (document_number);


--
-- Name: feedback_appointmentId_key; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE UNIQUE INDEX "feedback_appointmentId_key" ON public.feedback USING btree ("appointmentId");


--
-- Name: fk_appointments_report_idx; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX fk_appointments_report_idx ON public."FACT_appointments" USING btree (report_id);


--
-- Name: idx_access_method; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_access_method ON public."FACT_logins" USING btree (access_method, login_timestamp);


--
-- Name: idx_active; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_active ON public."DIM_departments" USING btree (is_active);


--
-- Name: idx_appointment_type; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_appointment_type ON public."FACT_appointments" USING btree (appointment_type, appointment_date);


--
-- Name: idx_category_active; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_category_active ON public."DIM_services" USING btree (service_category, is_active);


--
-- Name: idx_created_at; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_created_at ON public."DIM_users" USING btree (created_at);


--
-- Name: idx_created_by; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_created_by ON public."DIM_reports" USING btree (created_by);


--
-- Name: idx_dept_date_time; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_dept_date_time ON public."FACT_appointments" USING btree (department_id, appointment_date, appointment_time);


--
-- Name: idx_email_active; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_email_active ON public."DIM_users" USING btree (email, is_active);


--
-- Name: idx_expiration; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_expiration ON public."DIM_reports" USING btree (expires_at);


--
-- Name: idx_expires_cleanup; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_expires_cleanup ON public."FACT_otp" USING btree (expires_at, is_active);


--
-- Name: idx_fee_range; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_fee_range ON public."DIM_services" USING btree (fee_amount);


--
-- Name: idx_online_appointment; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_online_appointment ON public."DIM_services" USING btree (online_available, appointment_required);


--
-- Name: idx_primary_services; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_primary_services ON public."DIM_departmentservice" USING btree (department_id);


--
-- Name: idx_queue_management; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_queue_management ON public."FACT_appointments" USING btree (department_id, appointment_date, queue_number);


--
-- Name: idx_resolution_status; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_resolution_status ON public."FACT_chat_logs" USING btree (is_resolved, "timestamp");


--
-- Name: idx_service_date; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_service_date ON public."FACT_appointments" USING btree (service_id, appointment_date);


--
-- Name: idx_service_dept; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_service_dept ON public."DIM_departmentservice" USING btree (service_id, department_id);


--
-- Name: idx_session_timestamp; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_session_timestamp ON public."FACT_chat_logs" USING btree (session_id, "timestamp");


--
-- Name: idx_status_date; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_status_date ON public."FACT_appointments" USING btree (status, appointment_date);


--
-- Name: idx_success_timestamp; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_success_timestamp ON public."FACT_logins" USING btree (success, login_timestamp);


--
-- Name: idx_timestamp; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_timestamp ON public."FACT_logins" USING btree (login_timestamp);


--
-- Name: idx_type_created; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_type_created ON public."DIM_reports" USING btree (report_type, created_at);


--
-- Name: idx_user_date; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_user_date ON public."FACT_appointments" USING btree (user_id, appointment_date);


--
-- Name: idx_user_login_time; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_user_login_time ON public."FACT_logins" USING btree (user_id, login_timestamp);


--
-- Name: idx_user_timestamp; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_user_timestamp ON public."FACT_chat_logs" USING btree (user_id, "timestamp");


--
-- Name: idx_user_type_active; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_user_type_active ON public."FACT_otp" USING btree (user_id, otp_type, is_active);


--
-- Name: idx_verification_lookup; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_verification_lookup ON public."FACT_otp" USING btree (user_id, otp_code, otp_type, is_active);


--
-- Name: idx_verification_status; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE INDEX idx_verification_status ON public."DIM_users" USING btree (is_verified, is_active);


--
-- Name: uk_email; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE UNIQUE INDEX uk_email ON public."DIM_users" USING btree (email);


--
-- Name: uk_national_id; Type: INDEX; Schema: public; Owner: govapp_user
--

CREATE UNIQUE INDEX uk_national_id ON public."DIM_users" USING btree (national_id);


--
-- Name: SUBMITTED_documents SUBMITTED_documents_appointmentId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."SUBMITTED_documents"
    ADD CONSTRAINT "SUBMITTED_documents_appointmentId_fkey" FOREIGN KEY ("appointmentId") REFERENCES public."FACT_appointments"(appointment_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: admin_service_assignments admin_service_assignments_admin_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public.admin_service_assignments
    ADD CONSTRAINT admin_service_assignments_admin_id_fkey FOREIGN KEY (admin_id) REFERENCES public."DIM_users"(user_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: admin_service_assignments admin_service_assignments_service_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public.admin_service_assignments
    ADD CONSTRAINT admin_service_assignments_service_id_fkey FOREIGN KEY (service_id) REFERENCES public."DIM_services"(service_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: feedback feedback_appointmentId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public.feedback
    ADD CONSTRAINT "feedback_appointmentId_fkey" FOREIGN KEY ("appointmentId") REFERENCES public."FACT_appointments"(appointment_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: FACT_appointments fk_appointments_department; Type: FK CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."FACT_appointments"
    ADD CONSTRAINT fk_appointments_department FOREIGN KEY (department_id) REFERENCES public."DIM_departments"(department_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: FACT_appointments fk_appointments_report; Type: FK CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."FACT_appointments"
    ADD CONSTRAINT fk_appointments_report FOREIGN KEY (report_id) REFERENCES public."DIM_reports"(report_id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: FACT_appointments fk_appointments_service; Type: FK CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."FACT_appointments"
    ADD CONSTRAINT fk_appointments_service FOREIGN KEY (service_id) REFERENCES public."DIM_services"(service_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: FACT_appointments fk_appointments_user; Type: FK CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."FACT_appointments"
    ADD CONSTRAINT fk_appointments_user FOREIGN KEY (user_id) REFERENCES public."DIM_users"(user_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: FACT_chat_logs fk_chat_logs_user; Type: FK CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."FACT_chat_logs"
    ADD CONSTRAINT fk_chat_logs_user FOREIGN KEY (user_id) REFERENCES public."DIM_users"(user_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: DIM_departmentservice fk_deptservice_dept; Type: FK CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."DIM_departmentservice"
    ADD CONSTRAINT fk_deptservice_dept FOREIGN KEY (department_id) REFERENCES public."DIM_departments"(department_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: DIM_departmentservice fk_deptservice_service; Type: FK CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."DIM_departmentservice"
    ADD CONSTRAINT fk_deptservice_service FOREIGN KEY (service_id) REFERENCES public."DIM_services"(service_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: FACT_logins fk_logins_user; Type: FK CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."FACT_logins"
    ADD CONSTRAINT fk_logins_user FOREIGN KEY (user_id) REFERENCES public."DIM_users"(user_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: FACT_otp fk_otp_user; Type: FK CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."FACT_otp"
    ADD CONSTRAINT fk_otp_user FOREIGN KEY (user_id) REFERENCES public."DIM_users"(user_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: DIM_reports fk_reports_created_by; Type: FK CONSTRAINT; Schema: public; Owner: govapp_user
--

ALTER TABLE ONLY public."DIM_reports"
    ADD CONSTRAINT fk_reports_created_by FOREIGN KEY (created_by) REFERENCES public."DIM_users"(user_id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: pg_database_owner
--

GRANT ALL ON SCHEMA public TO govapp_user;


--
-- PostgreSQL database dump complete
--

