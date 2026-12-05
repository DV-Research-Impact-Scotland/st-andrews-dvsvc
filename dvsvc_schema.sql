--
-- PostgreSQL database dump
--

\restrict 9WvIh5g3jAa919msiBIAS28zeOaADnuDhfdgvpYGVKgaC1Afo8ZA1qG9UZrYCm0

-- Dumped from database version 15.20 (Debian 15.20-0+deb12u1)
-- Dumped by pg_dump version 15.20 (Debian 15.20-0+deb12u1)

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
-- Name: topology; Type: SCHEMA; Schema: -; Owner: dvsvc
--

CREATE SCHEMA topology;


ALTER SCHEMA topology OWNER TO dvsvc;

--
-- Name: SCHEMA topology; Type: COMMENT; Schema: -; Owner: dvsvc
--

COMMENT ON SCHEMA topology IS 'PostGIS Topology schema';


--
-- Name: postgis; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS postgis WITH SCHEMA public;


--
-- Name: EXTENSION postgis; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION postgis IS 'PostGIS geometry and geography spatial types and functions';


--
-- Name: postgis_topology; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS postgis_topology WITH SCHEMA topology;


--
-- Name: EXTENSION postgis_topology; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION postgis_topology IS 'PostGIS topology spatial types and functions';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: charity; Type: TABLE; Schema: public; Owner: dvsvc
--

CREATE TABLE public.charity (
    charity_id integer NOT NULL,
    url character varying(2048),
    name character varying(2048) NOT NULL,
    summary character varying(2048),
    CONSTRAINT charity_url_check CHECK (((url)::text ~ '(https://www.|http://www.|https://|http://)?[a-zA-Z]{2,}(.[a-zA-Z]{2,})(.[a-zA-Z]{2,})?/[a-zA-Z0-9]{2,}|((https://www.|http://www.|https://|http://)?[a-zA-Z]{2,}(.[a-zA-Z]{2,})(.[a-zA-Z]{2,})?)|(https://www.|http://www.|https://|http://)?[a-zA-Z0-9]{2,}.[a-zA-Z0-9]{2,}.[a-zA-Z0-9]{2,}(.[a-zA-Z0-9]{2,})?'::text))
);


ALTER TABLE public.charity OWNER TO dvsvc;

--
-- Name: charity_charity_id_seq; Type: SEQUENCE; Schema: public; Owner: dvsvc
--

CREATE SEQUENCE public.charity_charity_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.charity_charity_id_seq OWNER TO dvsvc;

--
-- Name: charity_charity_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: dvsvc
--

ALTER SEQUENCE public.charity_charity_id_seq OWNED BY public.charity.charity_id;


--
-- Name: charity_num; Type: TABLE; Schema: public; Owner: dvsvc
--

CREATE TABLE public.charity_num (
    charity_num_id integer NOT NULL,
    charity_id integer,
    charity_number character varying(8) NOT NULL,
    government character varying(2048) NOT NULL,
    CONSTRAINT charity_num_charity_number_check CHECK (((charity_number)::text ~ '[a-zA-z0-9]{1,8}'::text)),
    CONSTRAINT charity_num_government_check CHECK ((((government)::text = 'england_wales'::text) OR ((government)::text = 'scotland'::text) OR ((government)::text = 'northern_ireland'::text)))
);


ALTER TABLE public.charity_num OWNER TO dvsvc;

--
-- Name: charity_num_charity_num_id_seq; Type: SEQUENCE; Schema: public; Owner: dvsvc
--

CREATE SEQUENCE public.charity_num_charity_num_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.charity_num_charity_num_id_seq OWNER TO dvsvc;

--
-- Name: charity_num_charity_num_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: dvsvc
--

ALTER SEQUENCE public.charity_num_charity_num_id_seq OWNED BY public.charity_num.charity_num_id;


--
-- Name: email; Type: TABLE; Schema: public; Owner: dvsvc
--

CREATE TABLE public.email (
    email_id integer NOT NULL,
    service_id integer,
    email character varying(2048),
    CONSTRAINT email_email_check CHECK (((email)::text ~ '^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'::text))
);


ALTER TABLE public.email OWNER TO dvsvc;

--
-- Name: email_email_id_seq; Type: SEQUENCE; Schema: public; Owner: dvsvc
--

CREATE SEQUENCE public.email_email_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.email_email_id_seq OWNER TO dvsvc;

--
-- Name: email_email_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: dvsvc
--

ALTER SEQUENCE public.email_email_id_seq OWNED BY public.email.email_id;


--
-- Name: location; Type: TABLE; Schema: public; Owner: dvsvc
--

CREATE TABLE public.location (
    location_id integer NOT NULL,
    name character varying(2048),
    latitude character varying(2048),
    longitude character varying(2048),
    lat_min character varying(2048),
    lat_max character varying(2048),
    long_min character varying(2048),
    long_max character varying(2048)
);


ALTER TABLE public.location OWNER TO dvsvc;

--
-- Name: phone_num; Type: TABLE; Schema: public; Owner: dvsvc
--

CREATE TABLE public.phone_num (
    phone_id integer NOT NULL,
    service_id integer,
    phone_number character varying(30),
    CONSTRAINT phone_num_phone_number_check CHECK (((phone_number)::text ~ '\+[0-9]{0,15}'::text))
);


ALTER TABLE public.phone_num OWNER TO dvsvc;

--
-- Name: phone_num_phone_id_seq; Type: SEQUENCE; Schema: public; Owner: dvsvc
--

CREATE SEQUENCE public.phone_num_phone_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.phone_num_phone_id_seq OWNER TO dvsvc;

--
-- Name: phone_num_phone_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: dvsvc
--

ALTER SEQUENCE public.phone_num_phone_id_seq OWNED BY public.phone_num.phone_id;


--
-- Name: service; Type: TABLE; Schema: public; Owner: dvsvc
--

CREATE TABLE public.service (
    service_id integer NOT NULL,
    charity_id integer,
    description character varying(2048)
);


ALTER TABLE public.service OWNER TO dvsvc;

--
-- Name: service_location; Type: TABLE; Schema: public; Owner: dvsvc
--

CREATE TABLE public.service_location (
    service_id integer NOT NULL,
    location_id integer NOT NULL
);


ALTER TABLE public.service_location OWNER TO dvsvc;

--
-- Name: service_service_id_seq; Type: SEQUENCE; Schema: public; Owner: dvsvc
--

CREATE SEQUENCE public.service_service_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.service_service_id_seq OWNER TO dvsvc;

--
-- Name: service_service_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: dvsvc
--

ALTER SEQUENCE public.service_service_id_seq OWNED BY public.service.service_id;


--
-- Name: charity charity_id; Type: DEFAULT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.charity ALTER COLUMN charity_id SET DEFAULT nextval('public.charity_charity_id_seq'::regclass);


--
-- Name: charity_num charity_num_id; Type: DEFAULT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.charity_num ALTER COLUMN charity_num_id SET DEFAULT nextval('public.charity_num_charity_num_id_seq'::regclass);


--
-- Name: email email_id; Type: DEFAULT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.email ALTER COLUMN email_id SET DEFAULT nextval('public.email_email_id_seq'::regclass);


--
-- Name: phone_num phone_id; Type: DEFAULT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.phone_num ALTER COLUMN phone_id SET DEFAULT nextval('public.phone_num_phone_id_seq'::regclass);


--
-- Name: service service_id; Type: DEFAULT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.service ALTER COLUMN service_id SET DEFAULT nextval('public.service_service_id_seq'::regclass);


--
-- Name: charity_num charity_num_charity_id_charity_number_key; Type: CONSTRAINT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.charity_num
    ADD CONSTRAINT charity_num_charity_id_charity_number_key UNIQUE (charity_id, charity_number);


--
-- Name: charity_num charity_num_charity_id_government_key; Type: CONSTRAINT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.charity_num
    ADD CONSTRAINT charity_num_charity_id_government_key UNIQUE (charity_id, government);


--
-- Name: charity_num charity_num_pkey; Type: CONSTRAINT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.charity_num
    ADD CONSTRAINT charity_num_pkey PRIMARY KEY (charity_num_id);


--
-- Name: charity charity_pkey; Type: CONSTRAINT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.charity
    ADD CONSTRAINT charity_pkey PRIMARY KEY (charity_id);


--
-- Name: email email_pkey; Type: CONSTRAINT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.email
    ADD CONSTRAINT email_pkey PRIMARY KEY (email_id);


--
-- Name: email email_service_id_email_key; Type: CONSTRAINT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.email
    ADD CONSTRAINT email_service_id_email_key UNIQUE (service_id, email);


--
-- Name: location location_pkey; Type: CONSTRAINT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.location
    ADD CONSTRAINT location_pkey PRIMARY KEY (location_id);


--
-- Name: phone_num phone_num_pkey; Type: CONSTRAINT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.phone_num
    ADD CONSTRAINT phone_num_pkey PRIMARY KEY (phone_id);


--
-- Name: phone_num phone_num_service_id_phone_number_key; Type: CONSTRAINT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.phone_num
    ADD CONSTRAINT phone_num_service_id_phone_number_key UNIQUE (service_id, phone_number);


--
-- Name: service_location service_location_pkey; Type: CONSTRAINT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.service_location
    ADD CONSTRAINT service_location_pkey PRIMARY KEY (service_id, location_id);


--
-- Name: service service_pkey; Type: CONSTRAINT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.service
    ADD CONSTRAINT service_pkey PRIMARY KEY (service_id);


--
-- Name: charity_num charity_num_charity_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.charity_num
    ADD CONSTRAINT charity_num_charity_id_fkey FOREIGN KEY (charity_id) REFERENCES public.charity(charity_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: email email_service_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.email
    ADD CONSTRAINT email_service_id_fkey FOREIGN KEY (service_id) REFERENCES public.service(service_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: phone_num phone_num_service_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.phone_num
    ADD CONSTRAINT phone_num_service_id_fkey FOREIGN KEY (service_id) REFERENCES public.service(service_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: service service_charity_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.service
    ADD CONSTRAINT service_charity_id_fkey FOREIGN KEY (charity_id) REFERENCES public.charity(charity_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: service_location service_location_location_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.service_location
    ADD CONSTRAINT service_location_location_id_fkey FOREIGN KEY (location_id) REFERENCES public.location(location_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: service_location service_location_service_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dvsvc
--

ALTER TABLE ONLY public.service_location
    ADD CONSTRAINT service_location_service_id_fkey FOREIGN KEY (service_id) REFERENCES public.service(service_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict 9WvIh5g3jAa919msiBIAS28zeOaADnuDhfdgvpYGVKgaC1Afo8ZA1qG9UZrYCm0

