--
-- PostgreSQL database dump
--


-- Dumped from database version 17.10
-- Dumped by pg_dump version 17.10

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

ALTER TABLE IF EXISTS ONLY public.product_specifications DROP CONSTRAINT IF EXISTS product_specifications_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.product_options DROP CONSTRAINT IF EXISTS product_options_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.product_option_values DROP CONSTRAINT IF EXISTS product_option_values_option_id_fkey;
ALTER TABLE IF EXISTS ONLY public.showroom_appointments DROP CONSTRAINT IF EXISTS fksky6qlr5ag072c22qj511no0i;
ALTER TABLE IF EXISTS ONLY public.categories DROP CONSTRAINT IF EXISTS fksaok720gsu4u2wrgbk10b5n8d;
ALTER TABLE IF EXISTS ONLY public.cart_items DROP CONSTRAINT IF EXISTS fkpcttvuq4mxppo8sxggjtn5i2c;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS fkp56c1712k691lhsyewcssf40f;
ALTER TABLE IF EXISTS ONLY public.product_variants DROP CONSTRAINT IF EXISTS fkosqitn4s405cynmhb87lkvuau;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS fkog2rp4qthbtt2lfyhfo32lsw9;
ALTER TABLE IF EXISTS ONLY public.order_items DROP CONSTRAINT IF EXISTS fkocimc7dtr037rh4ls4l95nlfi;
ALTER TABLE IF EXISTS ONLY public.payment_transactions DROP CONSTRAINT IF EXISTS fknsous9qyrjv5ss8que6o6617;
ALTER TABLE IF EXISTS ONLY public.user_addresses DROP CONSTRAINT IF EXISTS fkn2fisxyyu3l9wlch3ve2nocgp;
ALTER TABLE IF EXISTS ONLY public.wishlists DROP CONSTRAINT IF EXISTS fkl7ao98u2bm8nijc1rv4jobcrx;
ALTER TABLE IF EXISTS ONLY public.voucher_usages DROP CONSTRAINT IF EXISTS fkguvf95urdn2namu0hgiasgttx;
ALTER TABLE IF EXISTS ONLY public.user_preferences DROP CONSTRAINT IF EXISTS fkepakpib0qnm82vmaiismkqf88;
ALTER TABLE IF EXISTS ONLY public.return_requests DROP CONSTRAINT IF EXISTS fkbski88d6kewx0cbj5pk7nes01;
ALTER TABLE IF EXISTS ONLY public.order_items DROP CONSTRAINT IF EXISTS fkbioxgbv59vetrxe0ejfubep1w;
ALTER TABLE IF EXISTS ONLY public.carts DROP CONSTRAINT IF EXISTS fkb5o626f86h46m4s7ms6ginnop;
ALTER TABLE IF EXISTS ONLY public.voucher_usages DROP CONSTRAINT IF EXISTS fkayocv8v53p94c3jr2ookjd4jq;
ALTER TABLE IF EXISTS ONLY public.chat_sessions DROP CONSTRAINT IF EXISTS fk82ky97glaomlmhjqae1d0esmy;
ALTER TABLE IF EXISTS ONLY public.return_requests DROP CONSTRAINT IF EXISTS fk6pd9hi2rbbct43io2pgcma1sh;
ALTER TABLE IF EXISTS ONLY public.cart_items DROP CONSTRAINT IF EXISTS fk5yyw1o0dor9gmxfra1dqvn4qa;
ALTER TABLE IF EXISTS ONLY public.product_reviews DROP CONSTRAINT IF EXISTS fk58i39bhws2hss3tbcvdmrm60f;
ALTER TABLE IF EXISTS ONLY public.chat_messages DROP CONSTRAINT IF EXISTS fk3cpkdtwdxndrjhrx3gt9q5ux9;
ALTER TABLE IF EXISTS ONLY public.product_reviews DROP CONSTRAINT IF EXISTS fk35kxxqe2g9r4mww80w9e3tnw9;
ALTER TABLE IF EXISTS ONLY public.wishlists DROP CONSTRAINT IF EXISTS fk330pyw2el06fn5g28ypyljt16;
ALTER TABLE IF EXISTS ONLY public.orders DROP CONSTRAINT IF EXISTS fk32ql8ubntj5uh44ph9659tiih;
ALTER TABLE IF EXISTS ONLY public.cart_items DROP CONSTRAINT IF EXISTS fk1re40cjegsfvw58xrkdp6bac6;
DROP INDEX IF EXISTS public.idx_voucher_usages_user;
DROP INDEX IF EXISTS public.idx_products_slug;
DROP INDEX IF EXISTS public.idx_products_category;
DROP INDEX IF EXISTS public.idx_product_variants_product;
DROP INDEX IF EXISTS public.idx_product_specs_product;
DROP INDEX IF EXISTS public.idx_product_options_product;
DROP INDEX IF EXISTS public.idx_product_option_values_option;
DROP INDEX IF EXISTS public.idx_payment_order_code;
DROP INDEX IF EXISTS public.idx_orders_user;
DROP INDEX IF EXISTS public.idx_chat_messages_session;
DROP INDEX IF EXISTS public.idx_appointments_phone;
ALTER TABLE IF EXISTS ONLY public.wishlists DROP CONSTRAINT IF EXISTS wishlists_pkey;
ALTER TABLE IF EXISTS ONLY public.vouchers DROP CONSTRAINT IF EXISTS vouchers_pkey;
ALTER TABLE IF EXISTS ONLY public.voucher_usages DROP CONSTRAINT IF EXISTS voucher_usages_pkey;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_pkey;
ALTER TABLE IF EXISTS ONLY public.user_preferences DROP CONSTRAINT IF EXISTS user_preferences_pkey;
ALTER TABLE IF EXISTS ONLY public.user_addresses DROP CONSTRAINT IF EXISTS user_addresses_pkey;
ALTER TABLE IF EXISTS ONLY public.product_variants DROP CONSTRAINT IF EXISTS ukq935p2d1pbjm39n0063ghnfgn;
ALTER TABLE IF EXISTS ONLY public.categories DROP CONSTRAINT IF EXISTS ukoul14ho7bctbefv8jywp5v3i2;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS ukostq1ec3toafnjok09y9l7dox;
ALTER TABLE IF EXISTS ONLY public.roles DROP CONSTRAINT IF EXISTS ukofx66keruapi6vyqpv6f2or37;
ALTER TABLE IF EXISTS ONLY public.wishlists DROP CONSTRAINT IF EXISTS ukht6e6158srxsvjciahp1kjywf;
ALTER TABLE IF EXISTS ONLY public.orders DROP CONSTRAINT IF EXISTS ukdhk2umg8ijjkg4njg6891trit;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS uk6dotkott2kjsp8vw4d0m25fb7;
ALTER TABLE IF EXISTS ONLY public.carts DROP CONSTRAINT IF EXISTS uk64t7ox312pqal3p7fg9o503c2;
ALTER TABLE IF EXISTS ONLY public.vouchers DROP CONSTRAINT IF EXISTS uk30ftp2biebbvpik8e49wlmady;
ALTER TABLE IF EXISTS ONLY public.site_banners DROP CONSTRAINT IF EXISTS site_banners_pkey;
ALTER TABLE IF EXISTS ONLY public.showroom_appointments DROP CONSTRAINT IF EXISTS showroom_appointments_pkey;
ALTER TABLE IF EXISTS ONLY public.roles DROP CONSTRAINT IF EXISTS roles_pkey;
ALTER TABLE IF EXISTS ONLY public.return_requests DROP CONSTRAINT IF EXISTS return_requests_pkey;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_pkey;
ALTER TABLE IF EXISTS ONLY public.product_variants DROP CONSTRAINT IF EXISTS product_variants_pkey;
ALTER TABLE IF EXISTS ONLY public.product_specifications DROP CONSTRAINT IF EXISTS product_specifications_pkey;
ALTER TABLE IF EXISTS ONLY public.product_reviews DROP CONSTRAINT IF EXISTS product_reviews_pkey;
ALTER TABLE IF EXISTS ONLY public.product_options DROP CONSTRAINT IF EXISTS product_options_pkey;
ALTER TABLE IF EXISTS ONLY public.product_option_values DROP CONSTRAINT IF EXISTS product_option_values_pkey;
ALTER TABLE IF EXISTS ONLY public.payment_transactions DROP CONSTRAINT IF EXISTS payment_transactions_pkey;
ALTER TABLE IF EXISTS ONLY public.password_reset_tokens DROP CONSTRAINT IF EXISTS password_reset_tokens_pkey;
ALTER TABLE IF EXISTS ONLY public.orders DROP CONSTRAINT IF EXISTS orders_pkey;
ALTER TABLE IF EXISTS ONLY public.order_items DROP CONSTRAINT IF EXISTS order_items_pkey;
ALTER TABLE IF EXISTS ONLY public.knowledge_documents DROP CONSTRAINT IF EXISTS knowledge_documents_pkey;
ALTER TABLE IF EXISTS ONLY public.chat_sessions DROP CONSTRAINT IF EXISTS chat_sessions_pkey;
ALTER TABLE IF EXISTS ONLY public.chat_messages DROP CONSTRAINT IF EXISTS chat_messages_pkey;
ALTER TABLE IF EXISTS ONLY public.categories DROP CONSTRAINT IF EXISTS categories_pkey;
ALTER TABLE IF EXISTS ONLY public.carts DROP CONSTRAINT IF EXISTS carts_pkey;
ALTER TABLE IF EXISTS ONLY public.cart_items DROP CONSTRAINT IF EXISTS cart_items_pkey;
ALTER TABLE IF EXISTS ONLY public.audit_logs DROP CONSTRAINT IF EXISTS audit_logs_pkey;
ALTER TABLE IF EXISTS public.product_specifications ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.product_options ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.product_option_values ALTER COLUMN id DROP DEFAULT;
DROP TABLE IF EXISTS public.wishlists;
DROP TABLE IF EXISTS public.vouchers;
DROP TABLE IF EXISTS public.voucher_usages;
DROP TABLE IF EXISTS public.users;
DROP TABLE IF EXISTS public.user_preferences;
DROP TABLE IF EXISTS public.user_addresses;
DROP TABLE IF EXISTS public.site_banners;
DROP TABLE IF EXISTS public.showroom_appointments;
DROP TABLE IF EXISTS public.roles;
DROP TABLE IF EXISTS public.return_requests;
DROP TABLE IF EXISTS public.products;
DROP TABLE IF EXISTS public.product_variants;
DROP SEQUENCE IF EXISTS public.product_specifications_id_seq;
DROP TABLE IF EXISTS public.product_specifications;
DROP TABLE IF EXISTS public.product_reviews;
DROP SEQUENCE IF EXISTS public.product_options_id_seq;
DROP TABLE IF EXISTS public.product_options;
DROP SEQUENCE IF EXISTS public.product_option_values_id_seq;
DROP TABLE IF EXISTS public.product_option_values;
DROP TABLE IF EXISTS public.payment_transactions;
DROP TABLE IF EXISTS public.password_reset_tokens;
DROP TABLE IF EXISTS public.orders;
DROP TABLE IF EXISTS public.order_items;
DROP TABLE IF EXISTS public.knowledge_documents;
DROP TABLE IF EXISTS public.chat_sessions;
DROP TABLE IF EXISTS public.chat_messages;
DROP TABLE IF EXISTS public.categories;
DROP TABLE IF EXISTS public.carts;
DROP TABLE IF EXISTS public.cart_items;
DROP TABLE IF EXISTS public.audit_logs;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_logs (
    id bigint NOT NULL,
    action character varying(80) NOT NULL,
    actor_email character varying(120) NOT NULL,
    created_at timestamp(6) without time zone,
    details text,
    entity_id character varying(64),
    entity_type character varying(60) NOT NULL
);


--
-- Name: audit_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.audit_logs ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.audit_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: cart_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cart_items (
    id bigint NOT NULL,
    price numeric(12,2) NOT NULL,
    quantity integer NOT NULL,
    cart_id bigint NOT NULL,
    product_id bigint NOT NULL,
    variant_id bigint,
    selected_options text
);


--
-- Name: cart_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.cart_items ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.cart_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: carts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.carts (
    id bigint NOT NULL,
    created_at timestamp(6) without time zone,
    updated_at timestamp(6) without time zone,
    user_id bigint NOT NULL
);


--
-- Name: carts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.carts ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.carts_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categories (
    id bigint NOT NULL,
    created_at timestamp(6) without time zone,
    description text,
    display_order integer,
    image_url character varying(500),
    name character varying(100) NOT NULL,
    slug character varying(100) NOT NULL,
    updated_at timestamp(6) without time zone,
    parent_id bigint
);


--
-- Name: categories_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.categories ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.categories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: chat_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.chat_messages (
    id bigint NOT NULL,
    content text NOT NULL,
    created_at timestamp(6) without time zone,
    product_metadata text,
    sender character varying(20) NOT NULL,
    session_id character varying(64) NOT NULL,
    CONSTRAINT chat_messages_sender_check CHECK (((sender)::text = ANY ((ARRAY['USER'::character varying, 'ASSISTANT'::character varying])::text[])))
);


--
-- Name: chat_messages_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.chat_messages ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.chat_messages_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: chat_sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.chat_sessions (
    id character varying(64) NOT NULL,
    created_at timestamp(6) without time zone,
    session_token character varying(100),
    title character varying(255),
    updated_at timestamp(6) without time zone,
    user_id bigint
);


--
-- Name: knowledge_documents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.knowledge_documents (
    id bigint NOT NULL,
    category character varying(80),
    content text NOT NULL,
    created_at timestamp(6) without time zone,
    embedding text,
    is_active boolean NOT NULL,
    title character varying(255) NOT NULL,
    updated_at timestamp(6) without time zone
);


--
-- Name: knowledge_documents_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.knowledge_documents ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.knowledge_documents_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: order_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_items (
    id bigint NOT NULL,
    product_name character varying(255) NOT NULL,
    product_thumbnail character varying(500),
    quantity integer NOT NULL,
    total_price numeric(12,2) NOT NULL,
    unit_price numeric(12,2) NOT NULL,
    order_id bigint NOT NULL,
    product_id bigint,
    variant_id bigint,
    variant_label character varying(150),
    selected_options text
);


--
-- Name: order_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.order_items ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.order_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.orders (
    id bigint NOT NULL,
    created_at timestamp(6) without time zone,
    note text,
    order_code character varying(64) NOT NULL,
    payment_method character varying(30) NOT NULL,
    payment_status character varying(30) NOT NULL,
    recipient_name character varying(100) NOT NULL,
    recipient_phone character varying(20) NOT NULL,
    shipping_address character varying(255) NOT NULL,
    shipping_fee numeric(12,2),
    status character varying(30) NOT NULL,
    total_amount numeric(12,2) NOT NULL,
    updated_at timestamp(6) without time zone,
    user_id bigint,
    discount_amount numeric(12,2),
    voucher_code character varying(32),
    company_name character varying(200),
    completed_at timestamp(6) without time zone,
    confirmed_at timestamp(6) without time zone,
    installment_months integer,
    invoice_email character varying(120),
    shipped_at timestamp(6) without time zone,
    shipping_carrier character varying(80),
    tax_code character varying(32),
    tracking_code character varying(64),
    deposit_percent integer DEFAULT 100,
    deposit_amount numeric(12,2) DEFAULT 0,
    paid_amount numeric(12,2) DEFAULT 0,
    remaining_amount numeric(12,2) DEFAULT 0,
    CONSTRAINT orders_payment_method_check CHECK (((payment_method)::text = ANY ((ARRAY['COD'::character varying, 'BANKING'::character varying, 'MOMO'::character varying, 'VNPAY'::character varying, 'INSTALLMENT'::character varying])::text[]))),
    CONSTRAINT orders_payment_status_check CHECK (((payment_status)::text = ANY ((ARRAY['UNPAID'::character varying, 'DEPOSIT_PAID'::character varying, 'PAID'::character varying, 'PARTIALLY_REFUNDED'::character varying, 'REFUNDED'::character varying])::text[]))),
    CONSTRAINT orders_status_check CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'CONFIRMED'::character varying, 'SHIPPING'::character varying, 'COMPLETED'::character varying, 'RETURNED'::character varying, 'CANCELLED'::character varying])::text[])))
);


--
-- Name: orders_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.orders ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.orders_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: password_reset_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.password_reset_tokens (
    id bigint NOT NULL,
    email character varying(100) NOT NULL,
    expires_at timestamp(6) without time zone NOT NULL,
    otp_code character varying(10) NOT NULL,
    used boolean NOT NULL
);


--
-- Name: password_reset_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.password_reset_tokens ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.password_reset_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: payment_transactions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payment_transactions (
    id bigint NOT NULL,
    amount numeric(12,2) NOT NULL,
    bank_code character varying(30),
    card_type character varying(30),
    created_at timestamp(6) without time zone,
    order_code character varying(64) NOT NULL,
    order_info text,
    pay_date character varying(30),
    payment_method character varying(30),
    response_code character varying(20),
    status character varying(30) NOT NULL,
    transaction_no character varying(64),
    order_id bigint
);


--
-- Name: payment_transactions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.payment_transactions ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.payment_transactions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: product_option_values; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_option_values (
    id bigint NOT NULL,
    option_id bigint NOT NULL,
    name character varying(120) NOT NULL,
    swatch_hex character varying(20),
    image_url character varying(500),
    price_delta numeric(12,2),
    display_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL
);


--
-- Name: product_option_values_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.product_option_values_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: product_option_values_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.product_option_values_id_seq OWNED BY public.product_option_values.id;


--
-- Name: product_options; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_options (
    id bigint NOT NULL,
    product_id bigint NOT NULL,
    option_type character varying(20) NOT NULL,
    name character varying(80) NOT NULL,
    description character varying(300),
    display_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL
);


--
-- Name: product_options_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.product_options_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: product_options_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.product_options_id_seq OWNED BY public.product_options.id;


--
-- Name: product_reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_reviews (
    id bigint NOT NULL,
    comment text NOT NULL,
    created_at timestamp(6) without time zone,
    moderation_reason text,
    rating integer NOT NULL,
    status character varying(30) NOT NULL,
    product_id bigint NOT NULL,
    user_id bigint NOT NULL,
    is_verified_purchase boolean NOT NULL,
    replied_at timestamp(6) without time zone,
    shop_reply text,
    CONSTRAINT product_reviews_status_check CHECK (((status)::text = ANY ((ARRAY['APPROVED'::character varying, 'PENDING_REVIEW'::character varying, 'REJECTED'::character varying])::text[])))
);


--
-- Name: product_reviews_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.product_reviews ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.product_reviews_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: product_specifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_specifications (
    id bigint NOT NULL,
    product_id bigint NOT NULL,
    spec_key character varying(100) NOT NULL,
    spec_value character varying(300) NOT NULL,
    spec_group character varying(60),
    display_order integer DEFAULT 0 NOT NULL
);


--
-- Name: product_specifications_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.product_specifications_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: product_specifications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.product_specifications_id_seq OWNED BY public.product_specifications.id;


--
-- Name: product_variants; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_variants (
    id bigint NOT NULL,
    color_name character varying(80) NOT NULL,
    dimensions character varying(100),
    discount_price numeric(12,2),
    image_url character varying(500),
    is_active boolean NOT NULL,
    material_name character varying(120),
    price numeric(12,2) NOT NULL,
    sku character varying(64) NOT NULL,
    stock_quantity integer NOT NULL,
    product_id bigint NOT NULL
);


--
-- Name: product_variants_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.product_variants ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.product_variants_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.products (
    id bigint NOT NULL,
    color character varying(50),
    created_at timestamp(6) without time zone,
    description text,
    dimensions character varying(100),
    discount_price numeric(12,2),
    embedding text,
    images text,
    is_active boolean,
    is_featured boolean,
    material character varying(150),
    name character varying(255) NOT NULL,
    price numeric(12,2) NOT NULL,
    slug character varying(255) NOT NULL,
    stock_quantity integer NOT NULL,
    thumbnail character varying(500),
    updated_at timestamp(6) without time zone,
    weight double precision,
    category_id bigint NOT NULL,
    depth_cm double precision,
    height_cm double precision,
    model_3d_url character varying(500),
    room_placement_role character varying(30),
    width_cm double precision
);


--
-- Name: products_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.products ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.products_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: return_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.return_requests (
    id bigint NOT NULL,
    admin_note text,
    created_at timestamp(6) without time zone,
    evidence_image_url character varying(500),
    reason text NOT NULL,
    request_type character varying(20) NOT NULL,
    status character varying(20) NOT NULL,
    updated_at timestamp(6) without time zone,
    order_id bigint NOT NULL,
    user_id bigint NOT NULL,
    approved_at timestamp(6) without time zone,
    completed_at timestamp(6) without time zone,
    refund_transaction_no character varying(64),
    refunded_amount numeric(12,2),
    refunded_at timestamp(6) without time zone,
    CONSTRAINT return_requests_request_type_check CHECK (((request_type)::text = ANY ((ARRAY['EXCHANGE'::character varying, 'RETURN'::character varying, 'WARRANTY'::character varying])::text[]))),
    CONSTRAINT return_requests_status_check CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'APPROVED'::character varying, 'REFUNDING'::character varying, 'REJECTED'::character varying, 'COMPLETED'::character varying])::text[])))
);


--
-- Name: return_requests_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.return_requests ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.return_requests_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roles (
    id bigint NOT NULL,
    name character varying(50) NOT NULL
);


--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.roles ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.roles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: showroom_appointments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.showroom_appointments (
    id bigint NOT NULL,
    appointment_date date NOT NULL,
    appointment_time character varying(50),
    created_at timestamp(6) without time zone,
    customer_name character varying(100) NOT NULL,
    note text,
    phone character varying(20) NOT NULL,
    status character varying(30) NOT NULL,
    updated_at timestamp(6) without time zone,
    product_id bigint,
    CONSTRAINT showroom_appointments_status_check CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'CONFIRMED'::character varying, 'COMPLETED'::character varying, 'CANCELLED'::character varying])::text[])))
);


--
-- Name: showroom_appointments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.showroom_appointments ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.showroom_appointments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: site_banners; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.site_banners (
    id bigint NOT NULL,
    cta_link character varying(255),
    cta_text character varying(100),
    image_url character varying(500),
    is_active boolean NOT NULL,
    slot_key character varying(50) NOT NULL,
    subtitle text,
    title character varying(255) NOT NULL,
    updated_at timestamp(6) without time zone
);


--
-- Name: site_banners_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.site_banners ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.site_banners_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: user_addresses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_addresses (
    id bigint NOT NULL,
    address_line character varying(255) NOT NULL,
    city character varying(100),
    created_at timestamp(6) without time zone,
    district character varying(100),
    is_default boolean NOT NULL,
    label character varying(60) NOT NULL,
    recipient_name character varying(100) NOT NULL,
    recipient_phone character varying(20) NOT NULL,
    updated_at timestamp(6) without time zone,
    ward character varying(100),
    user_id bigint NOT NULL
);


--
-- Name: user_addresses_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.user_addresses ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.user_addresses_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: user_preferences; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_preferences (
    id bigint NOT NULL,
    budget_range character varying(100),
    created_at timestamp(6) without time zone,
    favorite_materials character varying(255),
    preferred_style character varying(100),
    room_type character varying(100),
    session_id character varying(100),
    summary text,
    updated_at timestamp(6) without time zone,
    user_id bigint
);


--
-- Name: user_preferences_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.user_preferences ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.user_preferences_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    address character varying(255),
    avatar_url character varying(500),
    created_at timestamp(6) without time zone,
    email character varying(100) NOT NULL,
    full_name character varying(100) NOT NULL,
    password character varying(255) NOT NULL,
    phone character varying(20),
    status character varying(20) NOT NULL,
    updated_at timestamp(6) without time zone,
    role_id bigint NOT NULL,
    CONSTRAINT users_status_check CHECK (((status)::text = ANY ((ARRAY['ACTIVE'::character varying, 'BLOCKED'::character varying])::text[])))
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.users ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: voucher_usages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.voucher_usages (
    id bigint NOT NULL,
    order_code character varying(64),
    used_at timestamp(6) without time zone NOT NULL,
    user_id bigint NOT NULL,
    voucher_id bigint NOT NULL
);


--
-- Name: voucher_usages_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.voucher_usages ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.voucher_usages_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: vouchers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.vouchers (
    id bigint NOT NULL,
    code character varying(32) NOT NULL,
    created_at timestamp(6) without time zone,
    description text,
    discount_type character varying(20) NOT NULL,
    discount_value numeric(12,2) NOT NULL,
    end_date timestamp(6) without time zone,
    is_active boolean NOT NULL,
    max_discount_amount numeric(12,2),
    min_order_value numeric(12,2),
    start_date timestamp(6) without time zone,
    title character varying(255) NOT NULL,
    updated_at timestamp(6) without time zone,
    usage_limit integer NOT NULL,
    used_count integer NOT NULL,
    CONSTRAINT vouchers_discount_type_check CHECK (((discount_type)::text = ANY ((ARRAY['PERCENTAGE'::character varying, 'FIXED_AMOUNT'::character varying])::text[])))
);


--
-- Name: vouchers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.vouchers ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.vouchers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: wishlists; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.wishlists (
    id bigint NOT NULL,
    created_at timestamp(6) without time zone,
    product_id bigint NOT NULL,
    user_id bigint NOT NULL
);


--
-- Name: wishlists_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.wishlists ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.wishlists_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: product_option_values id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_option_values ALTER COLUMN id SET DEFAULT nextval('public.product_option_values_id_seq'::regclass);


--
-- Name: product_options id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_options ALTER COLUMN id SET DEFAULT nextval('public.product_options_id_seq'::regclass);


--
-- Name: product_specifications id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_specifications ALTER COLUMN id SET DEFAULT nextval('public.product_specifications_id_seq'::regclass);


--
-- Data for Name: audit_logs; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.audit_logs VALUES (1, 'UPDATE_ORDER_STATUS', 'admin@phuquy.com', '2026-12-01 22:39:47.562316', 'Cập nhật trạng thái từ PENDING -> CONFIRMED', 'PQ-2612012239-1689', 'ORDER');
INSERT INTO public.audit_logs VALUES (2, 'AUTO_CANCEL_EXPIRED', 'system', '2026-12-02 00:36:09.337146', 'Tự động giải phóng tồn kho do đơn thanh toán online quá hạn 30 phút', 'PQ-2612012247-4829', 'ORDER');
INSERT INTO public.audit_logs VALUES (3, 'GENERATE_VARIANTS', 'admin@phuquy.com', '2026-12-02 01:05:45.514725', 'Sinh AI 4 biến thể SKU', '20', 'PRODUCT');
INSERT INTO public.audit_logs VALUES (4, 'REGENERATE_DESCRIPTION', 'admin@phuquy.com', '2026-12-02 01:09:17.9975', 'Tái sinh mô tả sản phẩm bằng AI (giọng LUXURY)', '17', 'PRODUCT');
INSERT INTO public.audit_logs VALUES (5, 'GENERATE_SPECS', 'admin@phuquy.com', '2026-12-02 01:09:27.683225', 'Sinh AI 14 thông số kỹ thuật', '19', 'PRODUCT');
INSERT INTO public.audit_logs VALUES (6, 'GENERATE_OPTIONS', 'admin@phuquy.com', '2026-12-02 01:09:28.699975', 'Sinh AI 3 nhóm option cấu hình', '21', 'PRODUCT');
INSERT INTO public.audit_logs VALUES (7, 'GENERATE_VARIANTS', 'admin@phuquy.com', '2026-12-02 01:36:04.94267', 'Sinh AI 3 biến thể SKU', '21', 'PRODUCT');
INSERT INTO public.audit_logs VALUES (8, 'GENERATE_OPTIONS', 'admin@phuquy.com', '2026-12-02 01:36:18.37885', 'Sinh AI 3 nhóm option cấu hình', '21', 'PRODUCT');
INSERT INTO public.audit_logs VALUES (9, 'GENERATE_SPECS', 'admin@phuquy.com', '2026-12-02 01:36:30.261276', 'Sinh AI 10 thông số kỹ thuật', '21', 'PRODUCT');
INSERT INTO public.audit_logs VALUES (10, 'REGENERATE_DESCRIPTION', 'admin@phuquy.com', '2026-12-02 01:36:42.6715', 'Tái sinh mô tả sản phẩm bằng AI (giọng LUXURY)', '21', 'PRODUCT');
INSERT INTO public.audit_logs VALUES (11, 'AUTO_CANCEL_EXPIRED', 'system', '2026-12-29 15:21:38.431547', 'Tự động giải phóng tồn kho do đơn thanh toán online quá hạn 30 phút', 'PQ-2612291449-8180', 'ORDER');
INSERT INTO public.audit_logs VALUES (12, 'AUTO_CANCEL_EXPIRED', 'system', '2026-12-29 15:36:38.506591', 'Tự động giải phóng tồn kho do đơn thanh toán online quá hạn 30 phút', 'PQ-2612291502-3801', 'ORDER');


--
-- Data for Name: cart_items; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.cart_items VALUES (1, 25900000.00, 1, 1, 1, NULL, NULL);
INSERT INTO public.cart_items VALUES (2, 4650000.00, 1, 1, 5, NULL, NULL);
INSERT INTO public.cart_items VALUES (3, 2950000.00, 1, 1, 13, NULL, NULL);
INSERT INTO public.cart_items VALUES (4, 11200000.00, 1, 1, 12, NULL, NULL);
INSERT INTO public.cart_items VALUES (5, 5900000.00, 1, 1, 14, NULL, NULL);


--
-- Data for Name: carts; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.carts VALUES (1, '2026-09-04 20:12:27.401235', '2026-09-04 20:12:27.401235', 1);
INSERT INTO public.carts VALUES (2, '2026-12-01 22:39:18.575529', '2026-12-01 22:39:18.575529', 2);


--
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.categories VALUES (1, '2026-09-04 19:16:06.760403', 'Bộ sưu tập sofa góc, sofa băng nỉ, ghế bành đơn cao cấp sang trọng cho phòng khách', 1, 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80', 'Sofa & Ghế Thư Giãn', 'sofa-ghe-thu-gian', '2026-09-04 19:16:06.760403', NULL);
INSERT INTO public.categories VALUES (2, '2026-09-04 19:16:06.769389', 'Bàn ăn gỗ óc chó nguyên tấm, bàn mặt đá ceramic chống xước và bàn trà hiện đại', 2, 'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80', 'Bàn Ăn & Bàn Trà', 'ban-an-ban-tra', '2026-09-04 19:16:06.769389', NULL);
INSERT INTO public.categories VALUES (3, '2026-09-04 19:16:06.771732', 'Giường ngủ gỗ sồi tự nhiên, giường bọc da Nappa và vải nỉ kháng khuẩn phong cách Bắc Âu', 3, 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80', 'Giường Ngủ Cao Cấp', 'giuong-ngu-cao-cap', '2026-09-04 19:16:06.771732', NULL);
INSERT INTO public.categories VALUES (4, '2026-09-04 19:16:06.775181', 'Tủ áo cánh kính viền nhôm đèn LED, kệ trang trí phong cách tối giản tiện nghi', 4, 'https://images.unsplash.com/photo-1595428774223-ef52624120d2?auto=format&fit=crop&w=800&q=80', 'Tủ Quần Áo & Kệ Sách', 'tu-quan-ao-ke-sach', '2026-09-04 19:16:06.775181', NULL);
INSERT INTO public.categories VALUES (5, '2026-09-04 19:16:06.778222', 'Bàn làm việc thông minh nâng hạ điện tử, ghế công thái học bảo vệ cột sống', 5, 'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=800&q=80', 'Bàn Ghế Làm Việc', 'ban-ghe-lam-viec', '2026-09-04 19:16:06.778222', NULL);
INSERT INTO public.categories VALUES (6, NULL, 'Ghế ăn gỗ tự nhiên bọc da nệm, ghế bar cao cho quầy bếp và ghế thư giãn đọc sách chuyên dụng', 6, 'https://images.unsplash.com/photo-1592078615290-033ee584e267?auto=format&fit=crop&w=800&q=80', 'Ghế Ăn & Ghế Bar', 'ghe-an-ghe-bar', NULL, NULL);
INSERT INTO public.categories VALUES (7, NULL, 'Đèn ngủ, đèn chùm, gương trang trí, tranh và đồ trang trí tạo điểm nhấn cho không gian sống', 7, 'https://images.unsplash.com/photo-1513506003901-1e6a229e2d15?auto=format&fit=crop&w=800&q=80', 'Nội Thất Trang Trí', 'noi-that-trang-tri', NULL, NULL);
INSERT INTO public.categories VALUES (8, NULL, 'Bộ bàn ghế sân vườn chịu thời tiết, ghế đu đỉa và đồ trang trí ngoại thất cho sân thượng, vườn nhà', 8, 'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80', 'Nội Thất Ngoài Trời', 'noi-that-ngoai-troi', NULL, NULL);
INSERT INTO public.categories VALUES (9, NULL, 'Giường, bàn học, tủ đồ chơi và bộ sưu tập nội thất phòng ngủ cho bé an toàn, thân thiện', 9, 'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=800&q=80', 'Phòng Ngủ Trẻ Em', 'phong-ngu-tre-em', NULL, NULL);
INSERT INTO public.categories VALUES (10, NULL, 'Tủ bếp chống ẩm, bếp thông gió, máy rửa bát âm tủ và bộ thiết bị bếp âm tủ hiện đại', 10, 'https://images.unsplash.com/photo-1556912172-45b7abe8b7e1?auto=format&fit=crop&w=800&q=80', 'Tủ Bếp & Thiết Bị Bếp', 'tu-bep-thiet-bi-bep', NULL, NULL);


--
-- Data for Name: chat_messages; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.chat_messages VALUES (1, 'Tư vấn sofa da Ý cho phòng khách hiện đại', '2026-09-04 19:18:07.962948', NULL, 'USER', 'c4baba67-da74-47e4-a70b-c60bd229481a');
INSERT INTO public.chat_messages VALUES (2, 'Dạ chào bạn! Showroom Nội thất Phú Quý xin giới thiệu đến bạn các mẫu nội thất cao cấp rất phù hợp với nhu cầu của bạn:

✨ **Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence**
- **Giá ưu đãi:** `25,900,000 VNĐ`
- **Chất liệu:** Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40
- **Kích thước:** 280cm x 170cm x 85cm (Dài x Rộng x Cao)
- **Màu sắc:** Nâu Cognac sang trọng
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Sofa góc Florence được gia công tỉ mỉ từ 100% da bò tự nhiên nhập khẩu trực tiếp từ Ý. Khung sườn gỗ sồi tự nhiên sấy khô chống mối mọt cong vênh vĩnh viễn, đệm mút cao su non êm ái chống xẹp lún. Thiết kế hiện đại mang lại đẳng cấp hoàng gia cho phòng khách rộng.

✨ **Bàn Trà Đôi Mặt Đá Ceramic Chống Xước Vân Mây Venus**
- **Giá ưu đãi:** `4,650,000 VNĐ`
- **Chất liệu:** Mặt đá phiến ceramic Italy, kính cường lực, chân thép sơn tĩnh điện
- **Kích thước:** Bàn lớn: D70cm x H45cm; Bàn nhỏ: D50cm x H40cm
- **Màu sắc:** Trắng vân mây + Kính trà
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Bộ bàn trà đôi lồng ghép gồm 1 bàn lớn mặt đá ceramic chống ố chống va đập và 1 bàn nhỏ mặt kính cường lực trà. Chân thép sơn tĩnh điện đen mờ phong cách tối giản.

✨ **Giường Ngủ Gỗ Sồi Tự Nhiên Tối Giản Kiểu Nhật Tatami**
- **Giá ưu đãi:** `13,200,000 VNĐ`
- **Chất liệu:** 100% Gỗ sồi trắng (White Oak) tự nhiên nhập khẩu
- **Kích thước:** 160cm x 200cm (Lọt lòng đệm)
- **Màu sắc:** Màu gỗ sồi sáng tự nhiên
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Thiết kế gầm thấp phong cách Zen Nhật Bản. Từng đường nét mộng gỗ tinh xảo, tôn vinh sắc vàng ấm áp của gỗ sồi tự nhiên. Đầu giường có hộc để sách và tích hợp cổng sạc USB tiện dụng.

✨ **Sofa Băng 3 Chỗ Vải Nỉ Bắc Âu Scandinavian Oslo**
- **Giá ưu đãi:** `11,200,000 VNĐ`
- **Chất liệu:** Vải nỉ nhung Bỉ chống thấm, khung gỗ tần bì, đệm lông vũ kết hợp bông ép
- **Kích thước:** 210cm x 85cm x 80cm
- **Màu sắc:** Xám tro nhạt (Light Grey)
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Phong cách thiết kế Scandinavian tinh giản từ Đan Mạch. Vải nỉ nhung dệt thoi kháng nước, dễ lau chùi khi đổ cà phê hoặc chất lỏng. Chân gỗ sồi tiện tròn thanh thoát, phù hợp hoàn hảo với các căn hộ chung cư hoặc phòng khách diện tích vừa và nhỏ.

💡 *Lời khuyên từ chuyên viên Phú Quý:* Các mẫu trên đều được bảo hành chính hãng 3 năm và miễn phí vận chuyển, lắp đặt tại nhà. Bạn có muốn xem thêm chi tiết hoặc cần tư vấn về cách bố trí trong phòng không ạ?', '2026-09-04 19:18:24.377125', '[{"id":1,"name":"Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence","slug":"sofa-goc-chu-l-da-bo-y-florence","price":28500000.00,"discountPrice":25900000.00,"material":"Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40","dimensions":"280cm x 170cm x 85cm (Dài x Rộng x Cao)","thumbnail":"https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80","stockQuantity":12},{"id":5,"name":"Bàn Trà Đôi Mặt Đá Ceramic Chống Xước Vân Mây Venus","slug":"ban-tra-doi-mat-da-ceramic-venus","price":5200000.00,"discountPrice":4650000.00,"material":"Mặt đá phiến ceramic Italy, kính cường lực, chân thép sơn tĩnh điện","dimensions":"Bàn lớn: D70cm x H45cm; Bàn nhỏ: D50cm x H40cm","thumbnail":"https://images.unsplash.com/photo-1533090161767-e6ffed986c88?auto=format&fit=crop&w=800&q=80","stockQuantity":25},{"id":7,"name":"Giường Ngủ Gỗ Sồi Tự Nhiên Tối Giản Kiểu Nhật Tatami","slug":"giuong-ngu-go-soi-tatami-nhat-ban","price":14500000.00,"discountPrice":13200000.00,"material":"100% Gỗ sồi trắng (White Oak) tự nhiên nhập khẩu","dimensions":"160cm x 200cm (Lọt lòng đệm)","thumbnail":"https://images.unsplash.com/photo-1540518614846-7ede433c4ef2?auto=format&fit=crop&w=800&q=80","stockQuantity":14},{"id":2,"name":"Sofa Băng 3 Chỗ Vải Nỉ Bắc Âu Scandinavian Oslo","slug":"sofa-bang-vai-ni-bac-au-oslo","price":12800000.00,"discountPrice":11200000.00,"material":"Vải nỉ nhung Bỉ chống thấm, khung gỗ tần bì, đệm lông vũ kết hợp bông ép","dimensions":"210cm x 85cm x 80cm","thumbnail":"https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?auto=format&fit=crop&w=800&q=80","stockQuantity":20}]', 'ASSISTANT', 'c4baba67-da74-47e4-a70b-c60bd229481a');
INSERT INTO public.chat_messages VALUES (3, 'Tư vấn sofa da Ý cho phòng khách hiện đại', '2026-09-05 15:30:16.297357', NULL, 'USER', 'befdfbd4-2e12-41cc-9d01-67de4fc31e46');
INSERT INTO public.chat_messages VALUES (4, 'Dạ chào bạn! Showroom Nội thất Phú Quý xin giới thiệu đến bạn các mẫu nội thất cao cấp rất phù hợp với nhu cầu của bạn:

✨ **Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence**
- **Giá ưu đãi:** `25,900,000 VNĐ`
- **Chất liệu:** Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40
- **Kích thước:** 280cm x 170cm x 85cm (Dài x Rộng x Cao)
- **Màu sắc:** Nâu Cognac sang trọng
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Sofa góc Florence được gia công tỉ mỉ từ 100% da bò tự nhiên nhập khẩu trực tiếp từ Ý. Khung sườn gỗ sồi tự nhiên sấy khô chống mối mọt cong vênh vĩnh viễn, đệm mút cao su non êm ái chống xẹp lún. Thiết kế hiện đại mang lại đẳng cấp hoàng gia cho phòng khách rộng.

✨ **Đèn Cây Đứng Vòm Cung Cần Inox Arco Luxury**
- **Giá ưu đãi:** `5,900,000 VNĐ`
- **Chất liệu:** Inox 304 xước mờ, chân đế đá tự nhiên Carrara
- **Kích thước:** 45cm x 45cm x 185cm
- **Màu sắc:** Bạc kim loại & Đá trắng
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Đèn cây uốn vòm chân đế đá cẩm thạch trắng Carrara nguyên khối nặng 35kg vững chãi. Cần đèn inox 304 sáng bóng điều chỉnh vươn xa 2m.

✨ **Giường Ngủ Gỗ Sồi Tự Nhiên Tối Giản Kiểu Nhật Tatami**
- **Giá ưu đãi:** `13,200,000 VNĐ`
- **Chất liệu:** 100% Gỗ sồi trắng (White Oak) tự nhiên nhập khẩu
- **Kích thước:** 160cm x 200cm (Lọt lòng đệm)
- **Màu sắc:** Màu gỗ sồi sáng tự nhiên
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Thiết kế gầm thấp phong cách Zen Nhật Bản. Từng đường nét mộng gỗ tinh xảo, tôn vinh sắc vàng ấm áp của gỗ sồi tự nhiên. Đầu giường có hộc để sách và tích hợp cổng sạc USB tiện dụng.

✨ **Bàn Trà Đôi Mặt Đá Ceramic Chống Xước Vân Mây Venus**
- **Giá ưu đãi:** `4,650,000 VNĐ`
- **Chất liệu:** Mặt đá phiến ceramic Italy, kính cường lực, chân thép sơn tĩnh điện
- **Kích thước:** Bàn lớn: D70cm x H45cm; Bàn nhỏ: D50cm x H40cm
- **Màu sắc:** Trắng vân mây + Kính trà
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Bộ bàn trà đôi lồng ghép gồm 1 bàn lớn mặt đá ceramic chống ố chống va đập và 1 bàn nhỏ mặt kính cường lực trà. Chân thép sơn tĩnh điện đen mờ phong cách tối giản.

💡 *Lời khuyên từ chuyên viên Phú Quý:* Các mẫu trên đều được bảo hành chính hãng 3 năm và miễn phí vận chuyển, lắp đặt tại nhà. Bạn có muốn xem thêm chi tiết hoặc cần tư vấn về cách bố trí trong phòng không ạ?', '2026-09-05 15:30:31.809302', '[{"id":1,"name":"Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence","slug":"sofa-goc-chu-l-da-bo-y-florence","price":28500000.00,"discountPrice":25900000.00,"material":"Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40","dimensions":"280cm x 170cm x 85cm (Dài x Rộng x Cao)","thumbnail":"https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80","stockQuantity":12},{"id":14,"name":"Đèn Cây Đứng Vòm Cung Cần Inox Arco Luxury","slug":"den-cay-dung-arco-lamp","price":6800000.00,"discountPrice":5900000.00,"material":"Inox 304 xước mờ, chân đế đá tự nhiên Carrara","dimensions":"45cm x 45cm x 185cm","thumbnail":"https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=800&q=80","stockQuantity":10},{"id":7,"name":"Giường Ngủ Gỗ Sồi Tự Nhiên Tối Giản Kiểu Nhật Tatami","slug":"giuong-ngu-go-soi-tatami-nhat-ban","price":14500000.00,"discountPrice":13200000.00,"material":"100% Gỗ sồi trắng (White Oak) tự nhiên nhập khẩu","dimensions":"160cm x 200cm (Lọt lòng đệm)","thumbnail":"https://images.unsplash.com/photo-1540518614846-7ede433c4ef2?auto=format&fit=crop&w=800&q=80","stockQuantity":14},{"id":5,"name":"Bàn Trà Đôi Mặt Đá Ceramic Chống Xước Vân Mây Venus","slug":"ban-tra-doi-mat-da-ceramic-venus","price":5200000.00,"discountPrice":4650000.00,"material":"Mặt đá phiến ceramic Italy, kính cường lực, chân thép sơn tĩnh điện","dimensions":"Bàn lớn: D70cm x H45cm; Bàn nhỏ: D50cm x H40cm","thumbnail":"https://images.unsplash.com/photo-1533090161767-e6ffed986c88?auto=format&fit=crop&w=800&q=80","stockQuantity":25}]', 'ASSISTANT', 'befdfbd4-2e12-41cc-9d01-67de4fc31e46');
INSERT INTO public.chat_messages VALUES (5, 'Tôi muốn tìm sofa góc da cho phòng khách tầm 25 triệu', '2026-12-01 22:37:16.305442', NULL, 'USER', 'ddc5c8ad-aa35-4512-9759-cf6c8062db04');
INSERT INTO public.chat_messages VALUES (6, 'Dạ chào bạn! Showroom Nội thất Phú Quý xin giới thiệu đến bạn các mẫu nội thất cao cấp rất phù hợp với nhu cầu của bạn:

✨ **Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence**
- **Giá ưu đãi:** `25,900,000 VNĐ`
- **Chất liệu:** Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40
- **Kích thước:** 280cm x 170cm x 85cm (Dài x Rộng x Cao)
- **Màu sắc:** Nâu Cognac sang trọng
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Sofa góc Florence được gia công tỉ mỉ từ 100% da bò tự nhiên nhập khẩu trực tiếp từ Ý. Khung sườn gỗ sồi tự nhiên sấy khô chống mối mọt cong vênh vĩnh viễn, đệm mút cao su non êm ái chống xẹp lún. Thiết kế hiện đại mang lại đẳng cấp hoàng gia cho phòng khách rộng.

✨ **Tủ Quần Áo Cánh Kính Cường Lực Đèn LED Cảm Ứng Lumina**
- **Giá ưu đãi:** `20,500,000 VNĐ`
- **Chất liệu:** Gỗ MDF lõi xanh chống ẩm An Cường, cánh kính cường lực 5mm, khung nhôm Xingfa
- **Kích thước:** 240cm x 60cm x 240cm (Dài x Sâu x Cao)
- **Màu sắc:** Kính trà viền nhôm đen
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Đỉnh cao nội thất phòng ngủ hiện đại. Thùng tủ gỗ MDF chống ẩm An Cường phủ Melamine chống trầy xước. Cánh kính cường lực viền nhôm xước màu đen mờ kết hợp dải LED cảm biến đóng mở cửa thông minh.

✨ **Giường Ngủ Gỗ Sồi Tự Nhiên Tối Giản Kiểu Nhật Tatami**
- **Giá ưu đãi:** `13,200,000 VNĐ`
- **Chất liệu:** 100% Gỗ sồi trắng (White Oak) tự nhiên nhập khẩu
- **Kích thước:** 160cm x 200cm (Lọt lòng đệm)
- **Màu sắc:** Màu gỗ sồi sáng tự nhiên
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Thiết kế gầm thấp phong cách Zen Nhật Bản. Từng đường nét mộng gỗ tinh xảo, tôn vinh sắc vàng ấm áp của gỗ sồi tự nhiên. Đầu giường có hộc để sách và tích hợp cổng sạc USB tiện dụng.

✨ **Giường Ngủ Bọc Nệm Nỉ Phong Cách Ý Luxury Grand**
- **Giá ưu đãi:** `17,900,000 VNĐ`
- **Chất liệu:** Vải nỉ Bỉ cao cấp, khung gỗ thông tự nhiên kết hợp thép cường lực
- **Kích thước:** 180cm x 200cm (Kích thước lọt đệm)
- **Màu sắc:** Xám khói thanh lịch
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Chiếc giường mang lại giấc ngủ thư thái tựa khách sạn 5 sao. Đầu giường bọc đệm êm ái dày 15cm tạo điểm tựa thoải mái khi đọc sách hoặc xem tivi. Giát giường khung thép chịu tải trọng trên 500kg.

💡 *Lời khuyên từ chuyên viên Phú Quý:* Các mẫu trên đều được bảo hành chính hãng 3 năm và miễn phí vận chuyển, lắp đặt tại nhà. Bạn có muốn xem thêm chi tiết hoặc cần tư vấn về cách bố trí trong phòng không ạ?', '2026-12-01 22:37:16.363693', '[{"id":1,"name":"Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence","slug":"sofa-goc-chu-l-da-bo-y-florence","price":28500000.00,"discountPrice":25900000.00,"material":"Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40","dimensions":"280cm x 170cm x 85cm (Dài x Rộng x Cao)","thumbnail":"https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80","stockQuantity":12},{"id":8,"name":"Tủ Quần Áo Cánh Kính Cường Lực Đèn LED Cảm Ứng Lumina","slug":"tu-quan-ao-canh-kinh-cuong-luc-lumina","price":22500000.00,"discountPrice":20500000.00,"material":"Gỗ MDF lõi xanh chống ẩm An Cường, cánh kính cường lực 5mm, khung nhôm Xingfa","dimensions":"240cm x 60cm x 240cm (Dài x Sâu x Cao)","thumbnail":"https://images.unsplash.com/photo-1595428774223-ef52624120d2?auto=format&fit=crop&w=800&q=80","stockQuantity":7},{"id":7,"name":"Giường Ngủ Gỗ Sồi Tự Nhiên Tối Giản Kiểu Nhật Tatami","slug":"giuong-ngu-go-soi-tatami-nhat-ban","price":14500000.00,"discountPrice":13200000.00,"material":"100% Gỗ sồi trắng (White Oak) tự nhiên nhập khẩu","dimensions":"160cm x 200cm (Lọt lòng đệm)","thumbnail":"https://images.unsplash.com/photo-1540518614846-7ede433c4ef2?auto=format&fit=crop&w=800&q=80","stockQuantity":14},{"id":6,"name":"Giường Ngủ Bọc Nệm Nỉ Phong Cách Ý Luxury Grand","slug":"giuong-ngu-boc-nem-ni-luxury-grand","price":19800000.00,"discountPrice":17900000.00,"material":"Vải nỉ Bỉ cao cấp, khung gỗ thông tự nhiên kết hợp thép cường lực","dimensions":"180cm x 200cm (Kích thước lọt đệm)","thumbnail":"https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80","stockQuantity":10}]', 'ASSISTANT', 'ddc5c8ad-aa35-4512-9759-cf6c8062db04');
INSERT INTO public.chat_messages VALUES (7, 'Tìm bàn ăn gỗ óc chó cho gia đình 6 người', '2026-12-01 22:43:58.771845', NULL, 'USER', '89a109bb-3184-44a2-8837-1249e45c939c');
INSERT INTO public.chat_messages VALUES (8, 'Dạ chào bạn! Showroom Nội thất Phú Quý xin giới thiệu đến bạn các mẫu nội thất cao cấp rất phù hợp với nhu cầu của bạn:

✨ **Bộ Bàn Ăn Gỗ Óc Chó Tự Nhiên Bắc Mỹ Kèm 6 Ghế Royal**
- **Giá ưu đãi:** `31,900,000 VNĐ`
- **Chất liệu:** 100% Gỗ óc chó Walnut nhập khẩu Bắc Mỹ, da Microfiber
- **Kích thước:** Bàn: 180cm x 90cm x 75cm; Ghế: 48cm x 52cm x 85cm
- **Màu sắc:** Nâu hạt dẻ trầm ấm
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Bộ bàn ăn gia đình 6 người đẳng cấp với vân gỗ óc chó cuộn sóng 3D quyến rũ. Sơn phủ Inchem Mỹ 5 lớp giữ màu tự nhiên mộc mạc và chống xước tối ưu. Ghế ăn tựa lưng công thái học bọc da cao cấp.

✨ **Kệ Tivi Gỗ Óc Chó Tự Nhiên Bắc Mỹ Grand**
- **Giá ưu đãi:** `11,200,000 VNĐ`
- **Chất liệu:** Gỗ óc chó Bắc Mỹ nhập khẩu FAS
- **Kích thước:** 180cm x 42cm x 45cm
- **Màu sắc:** Nâu trầm tự nhiên
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Kệ tivi thiết kế thấp hiện đại tối giản với 3 ngăn kéo hít giảm chấn Hafele. Mặt gỗ óc chó vân núi phủ dầu sáp Osmo an toàn sức khỏe.

✨ **Giường Ngủ Bọc Nệm Nỉ Phong Cách Ý Luxury Grand**
- **Giá ưu đãi:** `17,900,000 VNĐ`
- **Chất liệu:** Vải nỉ Bỉ cao cấp, khung gỗ thông tự nhiên kết hợp thép cường lực
- **Kích thước:** 180cm x 200cm (Kích thước lọt đệm)
- **Màu sắc:** Xám khói thanh lịch
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Chiếc giường mang lại giấc ngủ thư thái tựa khách sạn 5 sao. Đầu giường bọc đệm êm ái dày 15cm tạo điểm tựa thoải mái khi đọc sách hoặc xem tivi. Giát giường khung thép chịu tải trọng trên 500kg.

✨ **Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence**
- **Giá ưu đãi:** `25,900,000 VNĐ`
- **Chất liệu:** Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40
- **Kích thước:** 280cm x 170cm x 85cm (Dài x Rộng x Cao)
- **Màu sắc:** Nâu Cognac sang trọng
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Sofa góc Florence được gia công tỉ mỉ từ 100% da bò tự nhiên nhập khẩu trực tiếp từ Ý. Khung sườn gỗ sồi tự nhiên sấy khô chống mối mọt cong vênh vĩnh viễn, đệm mút cao su non êm ái chống xẹp lún. Thiết kế hiện đại mang lại đẳng cấp hoàng gia cho phòng khách rộng.

💡 *Lời khuyên từ chuyên viên Phú Quý:* Các mẫu trên đều được bảo hành chính hãng 3 năm và miễn phí vận chuyển, lắp đặt tại nhà. Bạn có muốn xem thêm chi tiết hoặc cần tư vấn về cách bố trí trong phòng không ạ?', '2026-12-01 22:44:14.673726', '[{"id":4,"name":"Bộ Bàn Ăn Gỗ Óc Chó Tự Nhiên Bắc Mỹ Kèm 6 Ghế Royal","slug":"bo-ban-an-go-oc-cho-kem-6-ghe-royal","price":34500000.00,"discountPrice":31900000.00,"material":"100% Gỗ óc chó Walnut nhập khẩu Bắc Mỹ, da Microfiber","dimensions":"Bàn: 180cm x 90cm x 75cm; Ghế: 48cm x 52cm x 85cm","thumbnail":"https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80","stockQuantity":8},{"id":12,"name":"Kệ Tivi Gỗ Óc Chó Tự Nhiên Bắc Mỹ Grand","slug":"ke-tivi-go-oc-cho-sony","price":12500000.00,"discountPrice":11200000.00,"material":"Gỗ óc chó Bắc Mỹ nhập khẩu FAS","dimensions":"180cm x 42cm x 45cm","thumbnail":"https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=800&q=80","stockQuantity":15},{"id":6,"name":"Giường Ngủ Bọc Nệm Nỉ Phong Cách Ý Luxury Grand","slug":"giuong-ngu-boc-nem-ni-luxury-grand","price":19800000.00,"discountPrice":17900000.00,"material":"Vải nỉ Bỉ cao cấp, khung gỗ thông tự nhiên kết hợp thép cường lực","dimensions":"180cm x 200cm (Kích thước lọt đệm)","thumbnail":"https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80","stockQuantity":10},{"id":1,"name":"Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence","slug":"sofa-goc-chu-l-da-bo-y-florence","price":28500000.00,"discountPrice":25900000.00,"material":"Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40","dimensions":"280cm x 170cm x 85cm (Dài x Rộng x Cao)","thumbnail":"https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80","stockQuantity":10}]', 'ASSISTANT', '89a109bb-3184-44a2-8837-1249e45c939c');
INSERT INTO public.chat_messages VALUES (9, 'sofa da bo goc cho phong khach 25 trieu', '2026-12-01 22:56:05.415668', NULL, 'USER', 'bcb08019-1dfd-44c2-a7df-e1d7ad2dea63');
INSERT INTO public.chat_messages VALUES (10, 'Tôi cần mua bộ bàn ghế sân vườn cho sân thượng 20m2, có bộ nào phù hợp không?', '2026-12-02 01:09:56.445703', NULL, 'USER', '25165edc-41a7-4952-9f58-4d87f39bed69');
INSERT INTO public.chat_messages VALUES (11, '## Bộ Bàn Ghế Sân Vườn Gỗ Teak Chịu Thời Tiết 6 Chỗ Terrace  

- **Tên sản phẩm**: **Bộ Bàn Ghế Sân Vườn Gỗ Teak Chịu Thời Tiết 6 Chỗ Terrace**  
- **Chất liệu**: Gỗ teak tự nhiên nhập khẩu, đệm vải outdoor chống UV và nước  
- **Kích thước**  
  - Bàn: **180 cm x 90 cm x 75 cm**  
  - Ghế (6 chiếc): **55 cm x 55 cm x 82 cm** mỗi chiếc  
- **Màu sắc**: Nâu teak tự nhiên  
- **Mức giá ưu đãi**: **25 900 000 VNĐ** (giá gốc 28 900 000 VNĐ)  
- **Tình trạng tồn kho**: Còn hàng (6 chiếc)

> Với diện tích sân thượng 20 m², bộ bàn ghế này chiếm khoảng **3.4 m²** (bàn + 6 ghế), còn lại khoảng **16.6 m²** cho không gian di chuyển, cây cảnh và các phụ kiện khác. Vì vậy, đây là lựa chọn hoàn hảo cho không gian của bạn.

### Lời khuyên phối màu, phong thủy & bố trí

| Khía cạnh | Gợi ý |
|-----------|-------|
| **Bố trí** | Đặt bàn ở trung tâm sân thượng, ghế xếp vòng quanh. Để khoảng cách tối thiểu 0.5 m giữa bàn và tường để dễ di chuyển. |
| **Màu sắc** | Gỗ teak tự nhiên hòa quyện với màu xanh lá cây của cây cảnh, tạo cảm giác thư thái, gắn kết với thiên nhiên. |
| **Phong thủy** | - Bàn đặt hướng **đông** hoặc **tây**, giúp nhận đủ ánh sáng ban ngày. <br>- Ghế ngồi hướng **bắc** hoặc **phải**, tránh ngồi đối diện trực tiếp cửa ra vào. |
| **Đèn chiếu sáng** | Đặt đèn lồng hoặc đèn treo nhẹ phía trên bàn để tạo không gian ấm cúng vào buổi tối. |
| **Bảo dưỡng** | Định kỳ lau chùi gỗ teak, thoa dầu bảo vệ 1 lần/3-6 tháng. Đ', '2026-12-02 01:09:58.271857', '[{"id":21,"name":"Bộ Bàn Ghế Sân Vườn Gỗ Teak Chịu Thời Tiết 6 Chỗ Terrace","slug":"bo-ban-ghe-san-vuon-go-teak-terrace","price":28900000.00,"discountPrice":25900000.00,"material":"Gỗ teak tự nhiên nhập khẩu, đệm vải outdoor chống UV và nước","dimensions":"Bàn: 180cm x 90cm x 75cm; Ghế: 55cm x 55cm x 82cm","thumbnail":"https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80","stockQuantity":6},{"id":15,"name":"Ghế Ăn Gỗ Sồi Tự Nhiên Bọc Da Nệm Đệm Nordic Chair","slug":"ghe-an-go-soi-boc-da-nem-nordic","price":3200000.00,"discountPrice":2750000.00,"material":"Gỗ sồi trắng tự nhiên, da Nappa Ý, đệm mút D35","dimensions":"46cm x 52cm x 82cm","thumbnail":"https://images.unsplash.com/photo-1592078615290-033ee584e267?auto=format&fit=crop&w=800&q=80","stockQuantity":45},{"id":17,"name":"Ghế Thư Giãn Đọc Sách Bọc Da Và Linh Chiêu Nordic Lounge","slug":"ghe-thu-gian-doc-sach-boc-da-linh-chieu","price":6800000.00,"discountPrice":5900000.00,"material":"Khung gỗ sồi, đệm da microfiber bọc nhung Hàn Quốc","dimensions":"68cm x 75cm x 105cm","thumbnail":"https://images.unsplash.com/photo-1598300042247-d088f8ab3a91?auto=format&fit=crop&w=800&q=80","stockQuantity":18},{"id":22,"name":"Ghế Đu Đỉa Lưới Tre Nhẫn Kèm Đế thép Bắc Đầu Trang Trí","slug":"ghe-du-dia-luoi-tre-nhan-de-thep","price":8600000.00,"discountPrice":7900000.00,"material":"Khung thép sơn tĩnh điện, lưới tay dệt PE, đế đá granit","dimensions":"78cm x 80cm x 160cm","thumbnail":"https://images.unsplash.com/photo-1567016432779-094069958ea5?auto=format&fit=crop&w=800&q=80","stockQuantity":14}]', 'ASSISTANT', '25165edc-41a7-4952-9f58-4d87f39bed69');
INSERT INTO public.chat_messages VALUES (12, 'Sofa góc Florence có những màu nào? Giá từng màu ra sao?', '2026-12-02 01:10:06.9592', NULL, 'USER', '3e8dfe3a-b467-4dd6-93ec-65e4d24bb5f3');
INSERT INTO public.chat_messages VALUES (13, '**Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence**  
- **Màu sắc:** Nâu Cognac sang trọng  
- **Giá bán:** **25 900 000 VNĐ** (giá gốc 28 500 000 VNĐ)  
- **Chất liệu:** Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40  
- **Kích thước:** 280 cm x 170 cm x 85 cm (Dài x Rộng x Cao)  

> **Chú ý:** Hiện tại, Sofa Florence chỉ được cung cấp trong màu Nâu Cognac sang trọng. Không có phiên bản màu khác trong danh mục hiện tại.

---

## Lời khuyên phối màu & phong thủy

- **Phối màu tường:** Màu nâu, kem, hoặc gỗ óc chó sẽ tạo sự hài hòa với sofa. Tránh màu sắc quá sáng hoặc đậm rộ để không làm mất đi sự sang trọng của da bò.
- **Đèn chiếu sáng:** Sử dụng đèn ngủ đặt bàn màu vàng mờ (đèn 19) hoặc đèn trần 2700K để tạo không gian ấm áp, phù hợp với phong thủy “mệnh Thổ” – “mệnh Mộc”.
- **Bố trí phòng khách:** Đặt sofa sao cho lưng ghế hướng vào tường vững chắc (tạo “thế Tọa Sơn”), tránh đặt ngay dưới xà ngang hoặc đối diện trực tiếp cửa chính.  
- **Thêm cây xanh:** Đặt một vài cây xanh nhỏ (lưỡi hổ, cây bồ công anh) bên cạnh sofa để tăng năng lượng tích cực và cân bằng khí “Mộc”.
- **Chất liệu gỗ:** Kết hợp sofa với bàn trà gỗ sồi hoặc gỗ óc chó để tạo sự thống nhất về chất liệu và màu sắc.

---

Bạn có muốn tìm hiểu thêm về các sản phẩm sofa khác trong danh mục hay muốn tư vấn cách bố trí phòng khách cụ thể?', '2026-12-02 01:10:08.27354', '[{"id":1,"name":"Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence","slug":"sofa-goc-chu-l-da-bo-y-florence","price":28500000.00,"discountPrice":25900000.00,"material":"Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40","dimensions":"280cm x 170cm x 85cm (Dài x Rộng x Cao)","thumbnail":"https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80","stockQuantity":10},{"id":27,"name":"Sofa Góc L Dây Nhung Nỉ Capybara SofaCloud","slug":"sofa-goc-day-nhung-ni-capybara-sofacloud","price":18900000.00,"discountPrice":16900000.00,"material":"Vải nhung Capybara, khung gỗ tần bì, lông vũ + mút cao su non","dimensions":"260cm x 165cm x 78cm","thumbnail":"https://images.unsplash.com/photo-1550226891-ef816aed4a98?auto=format&fit=crop&w=800&q=80","stockQuantity":10},{"id":22,"name":"Ghế Đu Đỉa Lưới Tre Nhẫn Kèm Đế thép Bắc Đầu Trang Trí","slug":"ghe-du-dia-luoi-tre-nhan-de-thep","price":8600000.00,"discountPrice":7900000.00,"material":"Khung thép sơn tĩnh điện, lưới tay dệt PE, đế đá granit","dimensions":"78cm x 80cm x 160cm","thumbnail":"https://images.unsplash.com/photo-1567016432779-094069958ea5?auto=format&fit=crop&w=800&q=80","stockQuantity":14},{"id":19,"name":"Đèn Ngủ Đặt Bàn Kim Loại Vàng Mờ Sọc Trang Trí Aurum","slug":"den-ngu-dat-ban-kim-loai-vang-mo-aurum","price":1450000.00,"discountPrice":1250000.00,"material":"Kim loại sơn vàng mờ, nhựa PMMA, đèn LED 2700K","dimensions":"Đường kính 18cm x Cao 32cm","thumbnail":"https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=800&q=80","stockQuantity":60}]', 'ASSISTANT', '3e8dfe3a-b467-4dd6-93ec-65e4d24bb5f3');
INSERT INTO public.chat_messages VALUES (14, 'Sofa góc Florence có những màu nào? Giá từng màu ra sao?', '2026-12-02 01:13:05.146496', NULL, 'USER', '277ddeeb-c858-4d3a-b12d-96424403e299');
INSERT INTO public.chat_messages VALUES (15, '**Xin lỗi, hiện tại showroom Phú Quý chưa có sản phẩm “Sofa góc Florence” trong danh mục đã được truy xuất.**  

Bạn có thể quan tâm đến **Sofa góc L Dây Nhung Nỉ Capybara SofaCloud** (mã ID: 27) – đây là một mẫu sofa góc cao cấp với nhiều ưu điểm:

| Tên sản phẩm | Chất liệu | Kích thước | Màu sắc | Giá bán | Tình trạng |
|--------------|-----------|------------|---------|---------|------------|
| **Sofa Góc L Dây Nhung Nỉ Capybara SofaCloud** | Vải nhung Capybara, khung gỗ tần bì, lông vũ + mút cao su non | 260 cm × 165 cm × 78 cm | Nâu caramel | **16 900 000 VNĐ** (giá gốc 18 900 000 VNĐ) | Còn hàng (10 chiếc) |

Nếu bạn đang tìm kiếm một mẫu sofa góc với màu sắc khác, vui lòng cho biết màu sắc mong muốn hoặc loại sofa góc khác (ví dụ: sofa góc lưới, sofa góc gỗ) để chúng tôi có thể tư vấn thêm.  

Bạn có muốn biết thêm chi tiết về cách phối màu hoặc bố trí không gian với mẫu sofa này không?', '2026-12-02 01:13:06.453614', '[{"id":27,"name":"Sofa Góc L Dây Nhung Nỉ Capybara SofaCloud","slug":"sofa-goc-day-nhung-ni-capybara-sofacloud","price":18900000.00,"discountPrice":16900000.00,"material":"Vải nhung Capybara, khung gỗ tần bì, lông vũ + mút cao su non","dimensions":"260cm x 165cm x 78cm","thumbnail":"https://images.unsplash.com/photo-1550226891-ef816aed4a98?auto=format&fit=crop&w=800&q=80","stockQuantity":10},{"id":22,"name":"Ghế Đu Đỉa Lưới Tre Nhẫn Kèm Đế thép Bắc Đầu Trang Trí","slug":"ghe-du-dia-luoi-tre-nhan-de-thep","price":8600000.00,"discountPrice":7900000.00,"material":"Khung thép sơn tĩnh điện, lưới tay dệt PE, đế đá granit","dimensions":"78cm x 80cm x 160cm","thumbnail":"https://images.unsplash.com/photo-1567016432779-094069958ea5?auto=format&fit=crop&w=800&q=80","stockQuantity":14},{"id":19,"name":"Đèn Ngủ Đặt Bàn Kim Loại Vàng Mờ Sọc Trang Trí Aurum","slug":"den-ngu-dat-ban-kim-loai-vang-mo-aurum","price":1450000.00,"discountPrice":1250000.00,"material":"Kim loại sơn vàng mờ, nhựa PMMA, đèn LED 2700K","dimensions":"Đường kính 18cm x Cao 32cm","thumbnail":"https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=800&q=80","stockQuantity":60},{"id":13,"name":"Thảm Trải Sàn Nỉ Lông Ngắn Họa Tiết Bắc Âu Nordic","slug":"tham-sofa-scandinavian-nordic","price":3500000.00,"discountPrice":2950000.00,"material":"Sợi nỉ tổng hợp kháng khuẩn, đế cao su TPR chống trượt","dimensions":"240cm x 160cm x 1.5cm","thumbnail":"https://images.unsplash.com/photo-1600121848594-d8644e57abab?auto=format&fit=crop&w=800&q=80","stockQuantity":25}]', 'ASSISTANT', '277ddeeb-c858-4d3a-b12d-96424403e299');
INSERT INTO public.chat_messages VALUES (16, 'Sofa góc Florence có những màu nào? Giá từng màu ra sao?', '2026-12-02 01:18:26.124319', NULL, 'USER', '88ce221b-0bde-4b88-8ef6-6e55bdf0571a');
INSERT INTO public.chat_messages VALUES (17, '## Thông tin về **Sofa góc Florence**

Xin lỗi, hiện tại danh sách sản phẩm truy xuất được của showroom **Nội thất Phú Quý** không bao gồm **Sofa góc Florence**. Vì vậy, tôi không thể cung cấp màu sắc hay mức giá cụ thể cho mẫu này.

Nếu bạn quan tâm đến các loại sofa góc khác trong kho, hoặc muốn tìm hiểu về các mẫu sofa hiện đại, tôi rất sẵn lòng giúp bạn. Bạn có muốn xem danh sách các sản phẩm sofa góc hiện có trong showroom không?', '2026-12-02 01:18:27.413911', '[{"id":18,"name":"Đèn Chùm Pha Crystal Hiện Đại 8 Cánh Luxxe","slug":"den-chum-pha-crystal-8-canh-luxxe","price":5800000.00,"discountPrice":4950000.00,"material":"Pha crystal, thép sơn tĩnh điện, LED 3000K","dimensions":"Đường kính 60cm x Cao 30cm","thumbnail":"https://images.unsplash.com/photo-1524484485831-a92ffc0de03f?auto=format&fit=crop&w=800&q=80","stockQuantity":22},{"id":13,"name":"Thảm Trải Sàn Nỉ Lông Ngắn Họa Tiết Bắc Âu Nordic","slug":"tham-sofa-scandinavian-nordic","price":3500000.00,"discountPrice":2950000.00,"material":"Sợi nỉ tổng hợp kháng khuẩn, đế cao su TPR chống trượt","dimensions":"240cm x 160cm x 1.5cm","thumbnail":"https://images.unsplash.com/photo-1600121848594-d8644e57abab?auto=format&fit=crop&w=800&q=80","stockQuantity":25},{"id":10,"name":"Bàn Làm Việc Nâng Hạ Điện Tử Thông Minh SmartDesk Pro","slug":"ban-lam-viec-nang-ha-dien-tu-smartdesk-pro","price":9800000.00,"discountPrice":8650000.00,"material":"Mặt bàn gỗ sồi ghép thanh tự nhiên dày 25mm, khung thép cán nguội SPCC","dimensions":"140cm x 70cm (Độ cao nâng hạ 65cm - 125cm)","thumbnail":"https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=800&q=80","stockQuantity":16},{"id":3,"name":"Ghế Thư Giãn Đơn Armchair Chân Inox Mạ Vàng Barcelona","slug":"ghe-thu-gian-armchair-barcelona","price":6900000.00,"discountPrice":5990000.00,"material":"Khung inox 304 mạ PVD vàng, da Nappa cao cấp","dimensions":"78cm x 80cm x 75cm","thumbnail":"https://images.unsplash.com/photo-1580481077195-c3a821a58875?auto=format&fit=crop&w=800&q=80","stockQuantity":15}]', 'ASSISTANT', '88ce221b-0bde-4b88-8ef6-6e55bdf0571a');
INSERT INTO public.chat_messages VALUES (18, 'Sofa góc Florence có những màu nào? Giá từng màu ra sao?', '2026-12-02 01:20:08.12759', NULL, 'USER', '3acfc4a4-3bf9-4d77-801a-bcc8881f963d');
INSERT INTO public.chat_messages VALUES (19, 'Dạ chào bạn! Showroom Nội thất Phú Quý xin giới thiệu đến bạn các mẫu nội thất cao cấp rất phù hợp với nhu cầu của bạn:

✨ **Sofa Góc L Dây Nhung Nỉ Capybara SofaCloud**
- **Giá ưu đãi:** `16,900,000 VNĐ`
- **Chất liệu:** Vải nhung Capybara, khung gỗ tần bì, lông vũ + mút cao su non
- **Kích thước:** 260cm x 165cm x 78cm
- **Màu sắc:** Nâu caramel
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Sofa góc dây với vải nhung Capybara mềm mại đặc trưng, tạo cảm giác êm ái như thuộc da. Đệm 25cm gồm lớp lông vũ kết hợp foam cao su non, lưng ôm vai chắc chắn. Chân gỗ sồi tiện thon cho phòng khách 20-25m2.

✨ **Đèn Ngủ Đặt Bàn Kim Loại Vàng Mờ Sọc Trang Trí Aurum**
- **Giá ưu đãi:** `1,250,000 VNĐ`
- **Chất liệu:** Kim loại sơn vàng mờ, nhựa PMMA, đèn LED 2700K
- **Kích thước:** Đường kính 18cm x Cao 32cm
- **Màu sắc:** Vàng mờ
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Đèn ngủ đặt bàn dáng bình trụ thấp, thân kim loại sơn vàng mờ chống xước, chụp nhựa mờ ánh sáng dịu nhẹ không chói mắt. Công tắc cảm ứng 3 mức độ sáng thông minh, sạc USB tích hợp ở đế.

✨ **Bộ Bàn Ghế Sân Vườn Gỗ Teak Chịu Thời Tiết 6 Chỗ Terrace**
- **Giá ưu đãi:** `25,900,000 VNĐ`
- **Chất liệu:** Gỗ teak tự nhiên nhập khẩu, đệm vải outdoor chống UV và nước
- **Kích thước:** Bàn: 180cm x 90cm x 75cm; Ghế: 55cm x 55cm x 82cm
- **Màu sắc:** Nâu teak tự nhiên
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Bộ bàn ăn ngoài trời 6 chỗ dùng gỗ teak tự nhiên chịu thời tiết tốt nhất thế giới. Bề mặt gỗ được xử lý dầu teak chống nứt và chống mốc, chịu mưa nắng mà không mất màu. Đệm ngồi dày 8cm bọc vải outdoors chống nước, giúp thoải mái khi tiếp khách ngoài vườn.

✨ **Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence**
- **Giá ưu đãi:** `25,900,000 VNĐ`
- **Chất liệu:** Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40
- **Kích thước:** 280cm x 170cm x 85cm (Dài x Rộng x Cao)
- **Màu sắc:** Nâu Cognac sang trọng
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Sofa góc Florence được gia công tỉ mỉ từ 100% da bò tự nhiên nhập khẩu trực tiếp từ Ý. Khung sườn gỗ sồi tự nhiên sấy khô chống mối mọt cong vênh vĩnh viễn, đệm mút cao su non êm ái chống xẹp lún. Thiết kế hiện đại mang lại đẳng cấp hoàng gia cho phòng khách rộng.

💡 *Lời khuyên từ chuyên viên Phú Quý:* Các mẫu trên đều được bảo hành chính hãng 3 năm và miễn phí vận chuyển, lắp đặt tại nhà. Bạn có muốn xem thêm chi tiết hoặc cần tư vấn về cách bố trí trong phòng không ạ?', '2026-12-02 01:20:11.180294', '[{"id":27,"name":"Sofa Góc L Dây Nhung Nỉ Capybara SofaCloud","slug":"sofa-goc-day-nhung-ni-capybara-sofacloud","price":18900000.00,"discountPrice":16900000.00,"material":"Vải nhung Capybara, khung gỗ tần bì, lông vũ + mút cao su non","dimensions":"260cm x 165cm x 78cm","thumbnail":"https://images.unsplash.com/photo-1550226891-ef816aed4a98?auto=format&fit=crop&w=800&q=80","stockQuantity":10},{"id":19,"name":"Đèn Ngủ Đặt Bàn Kim Loại Vàng Mờ Sọc Trang Trí Aurum","slug":"den-ngu-dat-ban-kim-loai-vang-mo-aurum","price":1450000.00,"discountPrice":1250000.00,"material":"Kim loại sơn vàng mờ, nhựa PMMA, đèn LED 2700K","dimensions":"Đường kính 18cm x Cao 32cm","thumbnail":"https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=800&q=80","stockQuantity":60},{"id":21,"name":"Bộ Bàn Ghế Sân Vườn Gỗ Teak Chịu Thời Tiết 6 Chỗ Terrace","slug":"bo-ban-ghe-san-vuon-go-teak-terrace","price":28900000.00,"discountPrice":25900000.00,"material":"Gỗ teak tự nhiên nhập khẩu, đệm vải outdoor chống UV và nước","dimensions":"Bàn: 180cm x 90cm x 75cm; Ghế: 55cm x 55cm x 82cm","thumbnail":"https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80","stockQuantity":6},{"id":1,"name":"Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence","slug":"sofa-goc-chu-l-da-bo-y-florence","price":28500000.00,"discountPrice":25900000.00,"material":"Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40","dimensions":"280cm x 170cm x 85cm (Dài x Rộng x Cao)","thumbnail":"https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80","stockQuantity":10}]', 'ASSISTANT', '3acfc4a4-3bf9-4d77-801a-bcc8881f963d');
INSERT INTO public.chat_messages VALUES (20, 'Sofa góc Florence có những màu nào? Giá từng màu ra sao?', '2026-12-02 01:25:01.097359', NULL, 'USER', '52200736-350b-4e55-a8b5-2228522a7126');
INSERT INTO public.chat_messages VALUES (21, '## Sofa Góc Chữ L Da Bò Ý Cao Cấp **Florence**

| **Màu sắc** | **Chất liệu da** | **Kích thước** | **Giá gốc** | **Giá ưu đãi** | **Tồn kho** |
|-------------|------------------|----------------|-------------|----------------|-------------|
| **Nâu Cognac** | Da bò Ý Mastrotto | 280 cm × 170 cm × 85 cm | 28 500 000 đ | **25 900 000 đ** | 6 chiếc |
| **Nâu Espresso** | Da bò Ý Mastrotto | 280 cm × 170 cm × 85 cm | 28 500 000 đ | **25 900 đ** | 4 chiếc |
| **Be Kem** | Da bò Ý Mastrotto | 280 cm × 170 cm × 85 cm | 29 900 000 đ | **26 900 đ** | 2 chiếc |
| **Đen Onyx** | Da bò Ý Mastrotto | 280 cm × 170 cm × 85 cm | 30 500 000 đ | **27 500 đ** | 0 chiếc (đã hết) |

> **Lưu ý**  
> - Mỗi màu sắc đều có cùng chất liệu da Mastrotto và kích thước 280 cm (4 chỗ).  
> - Giá ưu đãi áp dụng cho toàn bộ kho hiện tại, còn lại theo mức giá gốc.

### Các lựa chọn cấu hình khác (màu + kích thước + chất liệu)

| **Màu sắc** | **Chất liệu da** | **Kích thước** | **Chênh lệch giá** | **Tồn kho** |
|-------------|------------------|----------------|--------------------|-------------|
| Nâu Cognac | Da bò Nappa mềm | 240 cm | -1 500 000 đ | 0 chiếc |
| Nâu Cognac | Da Eco cao cấp | 280 cm | -2 000 000 đ | 0 chiếc |
| Nâu Cognac | Da bò Ý Mastrotto | 320 cm | +2 500 000 đ | 0 chiếc |
| Nâu Espresso | Da bò Nappa mềm | 280 cm | +500 000 đ | 0 chiếc |
| Nâu Espresso | Da Eco cao cấp | 280 cm | -2 000 000 đ | 0 chiếc |
| Be Kem | Da bò Nappa mềm | 280 cm | +500 000 đ | 0 chiếc |
| Đen Onyx | Da bò Nappa mềm | 280 cm | +500 000 đ | 0 chiếc |

> **Chú ý**: Các SKU khác không còn trong kho hiện tại, vì vậy bạn nên đặt trước nếu muốn chọn kích thước 5 chỗ (320 cm) hoặc chất liệu Da Eco.

### Thông số kỹ thuật chính

- **Khung**: Gỗ sồi Nga sấy kiln, gia cường thép  
- **Đệm ngồi**: Mút D40 nguyên khối + lông vũ  
- **Chân**: Gỗ sồi tiện, chiều cao 6 cm  
- **Chịu tải**: Tối đa 350 kg  
- **Bảo hành**: 10 năm khung – 3 năm da

### Lời khuyên phối màu & phong thủy

- **Phòng khách**: Đặt sofa Florence với lưng tường vững chắc (tạo “thế Tọa Sơn”) để tăng vượng khí.  
- **Màu sắc**: Nâu Cognac, Nâu Espresso và Be Kem tạo sự ấm áp, phù hợp với mệnh Thổ và Mộc.  
- **Bố trí**: Đặt sofa ở góc phòng, tránh đặt ngay dưới xà ngang hoặc đối diện cửa chính.  
- **Kết hợp**: Thêm thảm nỉ Bắc Âu (Sản phẩm 3) hoặc bộ ghế sofa băng 2 chỗ (Sản phẩm 4) để tạo không gian đa năng.

Bạn muốn biết thêm chi tiết về cách bố trí phòng khách hoặc muốn đặt trước một SKU cụ thể không?', '2026-12-02 01:25:03.252651', '[{"id":1,"name":"Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence","slug":"sofa-goc-chu-l-da-bo-y-florence","price":28500000.00,"discountPrice":25900000.00,"material":"Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40","dimensions":"280cm x 170cm x 85cm (Dài x Rộng x Cao)","thumbnail":"https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80","stockQuantity":10},{"id":27,"name":"Sofa Góc L Dây Nhung Nỉ Capybara SofaCloud","slug":"sofa-goc-day-nhung-ni-capybara-sofacloud","price":18900000.00,"discountPrice":16900000.00,"material":"Vải nhung Capybara, khung gỗ tần bì, lông vũ + mút cao su non","dimensions":"260cm x 165cm x 78cm","thumbnail":"https://images.unsplash.com/photo-1550226891-ef816aed4a98?auto=format&fit=crop&w=800&q=80","stockQuantity":10},{"id":13,"name":"Thảm Trải Sàn Nỉ Lông Ngắn Họa Tiết Bắc Âu Nordic","slug":"tham-sofa-scandinavian-nordic","price":3500000.00,"discountPrice":2950000.00,"material":"Sợi nỉ tổng hợp kháng khuẩn, đế cao su TPR chống trượt","dimensions":"240cm x 160cm x 1.5cm","thumbnail":"https://images.unsplash.com/photo-1600121848594-d8644e57abab?auto=format&fit=crop&w=800&q=80","stockQuantity":25},{"id":28,"name":"Sofa Băng 2 Chỗ Vải Linen Dệt Nắng Hàn Quốc Minh Long","slug":"sofa-bang-2-cho-vai-linen-han-quoc","price":8900000.00,"discountPrice":7800000.00,"material":"Vải linen Hàn Quốc, khung gỗ tự nhiên, đệm foam 22cm","dimensions":"170cm x 85cm x 78cm","thumbnail":"https://images.unsplash.com/photo-1567016432779-094069958ea5?auto=format&fit=crop&w=800&q=80","stockQuantity":18}]', 'ASSISTANT', '52200736-350b-4e55-a8b5-2228522a7126');
INSERT INTO public.chat_messages VALUES (22, 'Ghế bar cao cho quầy bếp có những loại nào?', '2026-12-02 01:25:12.619965', NULL, 'USER', '6136e6da-c830-4ab4-b47c-0be672feabb2');
INSERT INTO public.chat_messages VALUES (23, '## Ghế Bar Cao – 2 mẫu phù hợp cho quầy bếp

| **Tên sản phẩm** | **Chất liệu** | **Kích thước (dài x rộng x cao)** | **Màu sắc** | **Giá ưu đãi** | **Tồn kho** |
|-------------------|---------------|-----------------------------------|-------------|----------------|-------------|
| **Ghế Bar Cao Trụ Gỗ + Đệm Da Xoay 360° Luxbar** – *Mẫu Gỗ tự nhiên + Đen* | Chân thép sơn đen tĩnh điện, trụ gỗ sồi, đệm da PU | 42 cm × 42 cm × 105 cm | Đen + Gỗ tự nhiên | **4 250 000 VNĐ** | 18 chiếc |
| | | | | 4 900 000 VNĐ (giá gốc) | |
| **Ghế Bar Cao Trụ Gỗ + Đệm Da Xoay 360° Luxbar** – *Mẫu Gỗ óc chó + Đen* | Chân thép sơn đen tĩnh điện, trụ gỗ óc chó, đệm da PU | 42 cm × 42 cm × 105 cm | Đen + Gỗ óc chó | **4 900 000 VNĐ** | 6 chiếc |
| | | | | 5 600 000 VNĐ (giá gốc) | |

> **Lưu ý:** Cả hai mẫu đều có chân xoay 360° và đệm da PU tháo gỡ, giúp bạn dễ dàng di chuyển và vệ sinh. Chúng được thiết kế với chiều cao 105 cm – lý tưởng cho quầy bếp cao (khoảng 90–110 cm).

---

### Gợi ý phối màu & phong thủy

| Phòng | Màu sắc gợi ý | Lý do |
|-------|---------------|-------|
| **Quầy bếp** | Đen + Gỗ tự nhiên (mẫu 1) | Tạo điểm nhấn đậm chất hiện đại, gỗ tự nhiên mang lại cảm giác ấm áp, phù hợp với mệnh Thổ. |
| | Đen + Gỗ óc chó (mẫu 2) | Gỗ óc chó là màu “sắc” trong phong thủy, tăng cường năng lượng tích cực, rất thích hợp cho gia đình có người mệnh Mộc. |

- **Bố trí:** Đặt ghế bar sao cho mặt lưng ghế hướng vào cửa chính (định hướng “Tọa Sơn”) và tránh đặt ngay dưới xà ngang. Nếu quầy bếp có cửa sổ, hãy đặt ghế sao cho ánh sáng tự nhiên chiếu vào khu vực ngồi.
- **Chất liệu:** Gỗ sồi hoặc gỗ óc chó đều có độ bền cao, phù hợp với môi trường ẩm ướt quanh bếp. Chân thép sơn đen tĩnh điện giúp chống trượt và dễ dàng bảo trì.

---

### Thông số kỹ thuật chi tiết (mẫu 1)

- **Chân:** Thép sơn đen tĩnh điện, chống trượt.
- **Trụ:** Gỗ sồi dày 4 cm, chịu tải 40 kg.
- **Đệm:** Da PU mềm, có thể tháo rời, dễ vệ sinh.
- **Cơ chế xoay:** 360° bằng cơ chế biến xoong khí tiêu chuẩn Nhật.
- **Bảo hành:** 3 năm (đối với gỗ sồi, da PU', '2026-12-02 01:25:14.610521', '[{"id":19,"name":"Đèn Ngủ Đặt Bàn Kim Loại Vàng Mờ Sọc Trang Trí Aurum","slug":"den-ngu-dat-ban-kim-loai-vang-mo-aurum","price":1450000.00,"discountPrice":1250000.00,"material":"Kim loại sơn vàng mờ, nhựa PMMA, đèn LED 2700K","dimensions":"Đường kính 18cm x Cao 32cm","thumbnail":"https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=800&q=80","stockQuantity":60},{"id":34,"name":"Kệ Sách Gỗ Sồi Kết Hợp Kim Loại Đen 5 Tầng Library Mix","slug":"ke-sach-go-soi-kim-loai-den-library-mix","price":6500000.00,"discountPrice":5400000.00,"material":"Gỗ sồi tự nhiên, thép sơn tĩnh điện, chống lật","dimensions":"120cm x 38cm x 190cm","thumbnail":"https://images.unsplash.com/photo-1594633312681-425c7b97ccd1?auto=format&fit=crop&w=800&q=80","stockQuantity":16},{"id":16,"name":"Ghế Bar Cao Trụ Gỗ + Đệm Da Xoay 360 Độ Luxbar","slug":"ghe-bar-cao-tru-go-dem-da-xoay-luxbar","price":4900000.00,"discountPrice":4250000.00,"material":"Chân thép sơn đen tĩnh điện, trụ gỗ sồi, đệm da PU mềm","dimensions":"42cm x 42cm x 105cm","thumbnail":"https://images.unsplash.com/photo-1532372320572-cda25653a694?auto=format&fit=crop&w=800&q=80","stockQuantity":30},{"id":3,"name":"Ghế Thư Giãn Đơn Armchair Chân Inox Mạ Vàng Barcelona","slug":"ghe-thu-gian-armchair-barcelona","price":6900000.00,"discountPrice":5990000.00,"material":"Khung inox 304 mạ PVD vàng, da Nappa cao cấp","dimensions":"78cm x 80cm x 75cm","thumbnail":"https://images.unsplash.com/photo-1580481077195-c3a821a58875?auto=format&fit=crop&w=800&q=80","stockQuantity":15}]', 'ASSISTANT', '6136e6da-c830-4ab4-b47c-0be672feabb2');
INSERT INTO public.chat_messages VALUES (24, 'Tủ bếp chống ẩm có giá bao nhiêu?', '2026-12-02 01:25:14.681855', NULL, 'USER', '0f1bb4cc-482b-48e8-89bb-978f41a7340c');
INSERT INTO public.chat_messages VALUES (25, '## Tủ Bếp Chống Ẩm – **MDF Lõi Xanh An Cường Kitchen Pro 2.4m**

| **Thông tin** | **Chi tiết** |
|---------------|--------------|
| **Tên sản phẩm** | Tủ Bếp Chống Ẩm MDF Lõi Xanh An Cường Kitchen Pro 2.4m |
| **Chất liệu** | MDF lõi xanh chống ẩm An Cường, Melamine bề mặt, bản lề Blum, chân inox 304 |
| **Kích thước** | 240 cm × 60 cm × 90 cm (kèm mặt bếp) |
| **Màu sắc** | Trắng ngà (có lò nướng), Trắng ngà (tiêu chuẩn) |
| **Giá bán** | **11 900 000 VNĐ** (giá gốc 13 500 000 VNĐ) |
| **Tình trạng tồn kho** | Còn hàng (10 chiếc) |

### Các lựa chọn cấu hình
| **Màu sắc** | **SKU** | **Giá ưu đãi** | **Tồn kho** |
|-------------|---------|----------------|-------------|
| Trắng ngà (có lò nướng) | 240 cm × 60 cm × 90 cm | 11 900 000 VNĐ | 6 chiếc |
| Trắng ngà (tiêu chuẩn) | 240 cm × 60 cm × 90 cm | 10 400 000 VNĐ | 4 chiếc |

> **Lưu ý:** Giá ưu đãi hiện đang áp dụng, còn lại 10 % giảm giá so với giá gốc 13 500 000 VNĐ.

### Thông số kỹ thuật chính
- **Vỏ tủ:** MDF lõi xanh chống ẩm An Cường
- **Mặt bếp:** Nhựa phenolic chống nước
- **Phụ kiện:** Bản lề Blum, ngăn kéo hít Hafele
- **Chân bếp:** Inox 304 cao 15 cm
- **Bảo hành:** 10 năm thân tủ

### Lời khuyên thiết kế
- **Phối màu:** Màu trắng ngà dễ dàng hòa trộn với hầu hết các tông màu nội thất, tạo cảm giác sạch sẽ và rộng rãi. Nếu bạn muốn điểm nhấn, có thể chọn màu xám than (chênh lệch 300 000 đ) hoặc xanh navy (chênh lệch 500 000 đ).
- **Phong thủy:** Đặt tủ bếp hướng Đông hoặc Đông‑Nam để thu hút năng lượng tích cực, đồng thời tránh đặt tủ ngay dưới cửa ra vào để tránh “đánh lửa” năng lượng.
- **Bố trí không gian:** Với chiều dài 2.4 m, tủ này phù hợp cho nhà bếp có chiều rộng lớn, giúp tối ưu diện tích làm việc và lưu trữ.

Bạn muốn tìm hiểu thêm về cách phối màu hoặc muốn tư vấn thiết kế tổng thể cho căn bếp của mình không?', '2026-12-02 01:25:16.393886', '[{"id":25,"name":"Tủ Bếp Chống Ẩm MDF Lõi Xanh An Cường Kitchen Pro 2.4m","slug":"tu-bep-chong-am-loi-xanh-kitchen-pro","price":13500000.00,"discountPrice":11900000.00,"material":"MDF lõi xanh chống ẩm An Cường, Melamine, bản lề Blum, chân inox 304","dimensions":"240cm x 60cm x 90cm (kèm mặt bếp)","thumbnail":"https://images.unsplash.com/photo-1556912172-45b7abe8b7e1?auto=format&fit=crop&w=800&q=80","stockQuantity":10},{"id":5,"name":"Bàn Trà Đôi Mặt Đá Ceramic Chống Xước Vân Mây Venus","slug":"ban-tra-doi-mat-da-ceramic-venus","price":5200000.00,"discountPrice":4650000.00,"material":"Mặt đá phiến ceramic Italy, kính cường lực, chân thép sơn tĩnh điện","dimensions":"Bàn lớn: D70cm x H45cm; Bàn nhỏ: D50cm x H40cm","thumbnail":"https://images.unsplash.com/photo-1533090161767-e6ffed986c88?auto=format&fit=crop&w=800&q=80","stockQuantity":25},{"id":26,"name":"Bộ Bếp Thông Gió Hút Mùi 3 Mặt Bếp Âm Tủ Induction","slug":"bo-bep-thong-gio-hut-mui-am-tu-induction","price":24900000.00,"discountPrice":21500000.00,"material":"Kính Vitroceramic, thép không gỉ, động cơ hút mùi êm","dimensions":"Bếp: 80cm x 52cm; Hút mùi: 90cm x 50cm","thumbnail":"https://images.unsplash.com/photo-1556911220-e15b29be8c8f?auto=format&fit=crop&w=800&q=80","stockQuantity":6},{"id":7,"name":"Giường Ngủ Gỗ Sồi Tự Nhiên Tối Giản Kiểu Nhật Tatami","slug":"giuong-ngu-go-soi-tatami-nhat-ban","price":14500000.00,"discountPrice":13200000.00,"material":"100% Gỗ sồi trắng (White Oak) tự nhiên nhập khẩu","dimensions":"160cm x 200cm (Lọt lòng đệm)","thumbnail":"https://images.unsplash.com/photo-1540518614846-7ede433c4ef2?auto=format&fit=crop&w=800&q=80","stockQuantity":14}]', 'ASSISTANT', '0f1bb4cc-482b-48e8-89bb-978f41a7340c');
INSERT INTO public.chat_messages VALUES (26, 'Ghế công thái học ErgoPlus hỗ trợ cột sống ra sao?', '2026-12-02 01:25:16.434128', NULL, 'USER', '2d5603ac-8180-4bd7-a19e-7ed704b3cadf');
INSERT INTO public.chat_messages VALUES (27, 'Dạ chào bạn! Showroom Nội thất Phú Quý xin giới thiệu đến bạn các mẫu nội thất cao cấp rất phù hợp với nhu cầu của bạn:

✨ **Ghế Làm Việc Ghế Nâng Lưng Công Thái Học Lưới ErgoPlus Pro**
- **Giá ưu đãi:** `7,600,000 VNĐ`
- **Chất liệu:** Lưới Elastomer, chân nhôm đúc nguyên khối, piston Class 4 BIFMA
- **Kích thước:** 68cm x 68cm x 120-135cm
- **Màu sắc:** Đen than
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Ghế công thái học với cơ chế nâng lưng độc lập điều chỉnh độ cong 4 mức, hỗ trợ cột sống thật sự. Lưới Elastomer Hàn Quốc đàn hồi tốt, gối tựa đầu 2D tác dụng giảm áp lực cổ. Chân nhôm đúc nguyên khối chịu tải 150kg, piston Class 4 bảo hành 10 năm.

✨ **Ghế Công Thái Học Lưới Thoáng Khí Ergonomic Master Chair**
- **Giá ưu đãi:** `5,500,000 VNĐ`
- **Chất liệu:** Lưới Wintex Hàn Quốc, chân hợp kim nhôm đúc nguyên khối, Piston Class 4 chứng nhận BIFMA
- **Kích thước:** 68cm x 68cm x 115-125cm
- **Màu sắc:** Xám Không Gian (Space Grey)
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Giải pháp bảo vệ cột sống và cổ vai gáy cho người làm việc văn phòng 8-12 tiếng mỗi ngày. Tựa lưng 3D điều chỉnh theo độ cong sinh lý của lưng, đệm ngồi trượt ngả lưng 135 độ, lưới Wintex nhập khẩu Hàn Quốc không giãn xệ.

✨ **Bộ Bàn Ghế Sân Vườn Gỗ Teak Chịu Thời Tiết 6 Chỗ Terrace**
- **Giá ưu đãi:** `25,900,000 VNĐ`
- **Chất liệu:** Gỗ teak tự nhiên nhập khẩu, đệm vải outdoor chống UV và nước
- **Kích thước:** Bàn: 180cm x 90cm x 75cm; Ghế: 55cm x 55cm x 82cm
- **Màu sắc:** Nâu teak tự nhiên
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Bộ bàn ăn ngoài trời 6 chỗ dùng gỗ teak tự nhiên chịu thời tiết tốt nhất thế giới. Bề mặt gỗ được xử lý dầu teak chống nứt và chống mốc, chịu mưa nắng mà không mất màu. Đệm ngồi dày 8cm bọc vải outdoors chống nước, giúp thoải mái khi tiếp khách ngoài vườn.

✨ **Bàn Học Trẻ Em Điều Chỉnh Chiều Cao Gỗ Thông Bé Yêu**
- **Giá ưu đãi:** `3,590,000 VNĐ`
- **Chất liệu:** Gỗ thông sơn thân thiện, bản lề Blum chịu lực
- **Kích thước:** 100cm x 55cm x Cao 52-72cm
- **Màu sắc:** Vàng pastel + Trắng
- **Tình trạng:** Còn hàng sẵn tại showroom
- **Điểm nổi bật:** Bàn học cho bé điều chỉnh chiều cao 5 mức từ 52cm đến 72cm, giúp trẻ luôn ngồi đúng tư thế theo lứa tuổi. Mặt bàn bo tròn an toàn, ngăn kéo chứa đồ dùng học tập. Chân bàn chắc chắn không xê dịch khi trẻ vẽ hay học.

💡 *Lời khuyên từ chuyên viên Phú Quý:* Các mẫu trên đều được bảo hành chính hãng 3 năm và miễn phí vận chuyển, lắp đặt tại nhà. Bạn có muốn xem thêm chi tiết hoặc cần tư vấn về cách bố trí trong phòng không ạ?', '2026-12-02 01:25:16.693634', '[{"id":35,"name":"Ghế Làm Việc Ghế Nâng Lưng Công Thái Học Lưới ErgoPlus Pro","slug":"ghe-lam-viec-nang-lung-cong-thai-hoc-ergoplus","price":8900000.00,"discountPrice":7600000.00,"material":"Lưới Elastomer, chân nhôm đúc nguyên khối, piston Class 4 BIFMA","dimensions":"68cm x 68cm x 120-135cm","thumbnail":"https://images.unsplash.com/photo-1589384267710-7a25a5895780?auto=format&fit=crop&w=800&q=80","stockQuantity":20},{"id":11,"name":"Ghế Công Thái Học Lưới Thoáng Khí Ergonomic Master Chair","slug":"ghe-cong-thai-hoc-luoi-ergonomic-master","price":6500000.00,"discountPrice":5500000.00,"material":"Lưới Wintex Hàn Quốc, chân hợp kim nhôm đúc nguyên khối, Piston Class 4 chứng nhận BIFMA","dimensions":"68cm x 68cm x 115-125cm","thumbnail":"https://images.unsplash.com/photo-1589384267710-7a25a5895780?auto=format&fit=crop&w=800&q=80","stockQuantity":22},{"id":21,"name":"Bộ Bàn Ghế Sân Vườn Gỗ Teak Chịu Thời Tiết 6 Chỗ Terrace","slug":"bo-ban-ghe-san-vuon-go-teak-terrace","price":28900000.00,"discountPrice":25900000.00,"material":"Gỗ teak tự nhiên nhập khẩu, đệm vải outdoor chống UV và nước","dimensions":"Bàn: 180cm x 90cm x 75cm; Ghế: 55cm x 55cm x 82cm","thumbnail":"https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80","stockQuantity":6},{"id":24,"name":"Bàn Học Trẻ Em Điều Chỉnh Chiều Cao Gỗ Thông Bé Yêu","slug":"ban-hoc-tre-em-dieu-chinh-chieu-cao-be-yeu","price":4200000.00,"discountPrice":3590000.00,"material":"Gỗ thông sơn thân thiện, bản lề Blum chịu lực","dimensions":"100cm x 55cm x Cao 52-72cm","thumbnail":"https://images.unsplash.com/photo-1503454537195-1dcabb73ffb9?auto=format&fit=crop&w=800&q=80","stockQuantity":28}]', 'ASSISTANT', '2d5603ac-8180-4bd7-a19e-7ed704b3cadf');
INSERT INTO public.chat_messages VALUES (28, 'Bộ bàn ghế sân vườn Terrace ngoài trời có những màu nào? Chất liệu và giá các tuỳ chọn thế nào?', '2026-12-02 01:34:34.747462', NULL, 'USER', '89a109bb-3184-44a2-8837-1249e45c939c');
INSERT INTO public.chat_messages VALUES (29, '## Bộ Bàn Ghế Sân Vườn Gỗ Teak Chịu Thời Tiết 6 Chỗ Terrace

- **Giá bán hiện hành:** **25 900 000 VNĐ**  
  (Giá gốc niêm yết: 28 900 000 VNĐ)

### 1️⃣ Màu sắc
| Màu sắc | Mô tả ngắn gọn |
|---------|----------------|
| **Nâu Cognac** | Tông màu nâu ấm, phù hợp với phong cách cổ điển, tự nhiên. |
| **Đỏ Cổ** | Tạo điểm nhấn mạnh mẽ, sang trọng cho không gian ngoài trời. |
| **Xanh Dương Thủy** | Màu nhẹ nhàng, dễ hòa quyện với xanh lá cây của vườn. |
| **Xám Nâu** | Tông trung tính, dễ phối hợp với nhiều màu sắc nội thất. |
| **Trắng Nhạt** | Tạo cảm giác rộng rãi, tươi mới cho sân vườn. |

> **Lưu ý:** Mỗi màu sắc đều giữ nguyên chất liệu gỗ teak tự nhiên và kích thước chuẩn (Bàn: 180 cm × 90 cm × 75 cm; Ghế: 55 cm × 55 cm × 82 cm).

### 2️⃣ Chất liệu
| Chất liệu | Đặc điểm |
|-----------|----------|
| **Gỗ Teak tự nhiên nhập khẩu** | Chịu thời tiết tốt nhất thế giới, xử lý dầu teak chống nứt, mốc. |
| **Đệm vải outdoor chống UV và nước** | Bảo vệ ghế khỏi nắng, mưa, dễ lau chùi. |
| **Khung thép sơn tĩnh điện** | (Tùy chọn cấu hình) – Khung thép không gỉ, bền bỉ. |
| **Nhựa Polypropylene** | (Tùy chọn cấu hình) – Nhẹ, chống thấm, dễ bảo trì. |
| **Thép Không gỉ / Sắt Hợp kim** | (Tùy chọn cấu hình) – Khung thép cao cấp, độ bền cao. |

> **Chú ý:** Chất liệu gỗ teak luôn được áp dụng cho bộ bàn ghế chính; các tùy chọn khác chỉ áp dụng cho khung và đệm khi khách hàng yêu cầu.

### 3️⃣ Kích thước (tùy chọn cấu hình)
| Kích thước | Kích thước thực tế |
|------------|--------------------|
| **S** | 60 cm × 60 cm |
| **M** | 80 cm × 80 cm |
| **L** | 100', '2026-12-02 01:34:36.549922', '[{"id":21,"name":"Bộ Bàn Ghế Sân Vườn Gỗ Teak Chịu Thời Tiết 6 Chỗ Terrace","slug":"bo-ban-ghe-san-vuon-go-teak-terrace","price":28900000.00,"discountPrice":25900000.00,"material":"Gỗ teak tự nhiên nhập khẩu, đệm vải outdoor chống UV và nước","dimensions":"Bàn: 180cm x 90cm x 75cm; Ghế: 55cm x 55cm x 82cm","thumbnail":"https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80","stockQuantity":6},{"id":5,"name":"Bàn Trà Đôi Mặt Đá Ceramic Chống Xước Vân Mây Venus","slug":"ban-tra-doi-mat-da-ceramic-venus","price":5200000.00,"discountPrice":4650000.00,"material":"Mặt đá phiến ceramic Italy, kính cường lực, chân thép sơn tĩnh điện","dimensions":"Bàn lớn: D70cm x H45cm; Bàn nhỏ: D50cm x H40cm","thumbnail":"https://images.unsplash.com/photo-1533090161767-e6ffed986c88?auto=format&fit=crop&w=800&q=80","stockQuantity":25},{"id":25,"name":"Tủ Bếp Chống Ẩm MDF Lõi Xanh An Cường Kitchen Pro 2.4m","slug":"tu-bep-chong-am-loi-xanh-kitchen-pro","price":13500000.00,"discountPrice":11900000.00,"material":"MDF lõi xanh chống ẩm An Cường, Melamine, bản lề Blum, chân inox 304","dimensions":"240cm x 60cm x 90cm (kèm mặt bếp)","thumbnail":"https://images.unsplash.com/photo-1556912172-45b7abe8b7e1?auto=format&fit=crop&w=800&q=80","stockQuantity":10},{"id":22,"name":"Ghế Đu Đỉa Lưới Tre Nhẫn Kèm Đế thép Bắc Đầu Trang Trí","slug":"ghe-du-dia-luoi-tre-nhan-de-thep","price":8600000.00,"discountPrice":7900000.00,"material":"Khung thép sơn tĩnh điện, lưới tay dệt PE, đế đá granit","dimensions":"78cm x 80cm x 160cm","thumbnail":"https://images.unsplash.com/photo-1567016432779-094069958ea5?auto=format&fit=crop&w=800&q=80","stockQuantity":14}]', 'ASSISTANT', '89a109bb-3184-44a2-8837-1249e45c939c');
INSERT INTO public.chat_messages VALUES (30, 'So-fa góc da Ý có bao nhiêu màu?', '2026-12-02 09:37:51.886173', NULL, 'USER', '58dde472-f1db-41fe-8282-285327655667');
INSERT INTO public.chat_messages VALUES (31, '**Sofa góc da Ý (Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence)**  
- **Số màu có sẵn:** **4 màu**  
  - Nâu Cognac  
  - Nâu Espresso  
  - Be Kem  
  - Đen Onyx  

Bạn có thể chọn màu phù hợp với phong cách và không gian của phòng khách.', '2026-12-02 09:37:53.994192', '[{"id":27,"name":"Sofa Góc L Dây Nhung Nỉ Capybara SofaCloud","slug":"sofa-goc-day-nhung-ni-capybara-sofacloud","price":18900000.00,"discountPrice":16900000.00,"material":"Vải nhung Capybara, khung gỗ tần bì, lông vũ + mút cao su non","dimensions":"260cm x 165cm x 78cm","thumbnail":"https://images.unsplash.com/photo-1550226891-ef816aed4a98?auto=format&fit=crop&w=800&q=80","stockQuantity":10},{"id":1,"name":"Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence","slug":"sofa-goc-chu-l-da-bo-y-florence","price":28500000.00,"discountPrice":25900000.00,"material":"Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40","dimensions":"280cm x 170cm x 85cm (Dài x Rộng x Cao)","thumbnail":"https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80","stockQuantity":10},{"id":13,"name":"Thảm Trải Sàn Nỉ Lông Ngắn Họa Tiết Bắc Âu Nordic","slug":"tham-sofa-scandinavian-nordic","price":3500000.00,"discountPrice":2950000.00,"material":"Sợi nỉ tổng hợp kháng khuẩn, đế cao su TPR chống trượt","dimensions":"240cm x 160cm x 1.5cm","thumbnail":"https://images.unsplash.com/photo-1600121848594-d8644e57abab?auto=format&fit=crop&w=800&q=80","stockQuantity":25},{"id":22,"name":"Ghế Đu Đỉa Lưới Tre Nhẫn Kèm Đế thép Bắc Đầu Trang Trí","slug":"ghe-du-dia-luoi-tre-nhan-de-thep","price":8600000.00,"discountPrice":7900000.00,"material":"Khung thép sơn tĩnh điện, lưới tay dệt PE, đế đá granit","dimensions":"78cm x 80cm x 160cm","thumbnail":"https://images.unsplash.com/photo-1567016432779-094069958ea5?auto=format&fit=crop&w=800&q=80","stockQuantity":14}]', 'ASSISTANT', '58dde472-f1db-41fe-8282-285327655667');
INSERT INTO public.chat_messages VALUES (32, 'sofa da bo y co bao nhieu mau?', '2026-12-02 09:38:52.353508', NULL, 'USER', '412d0c68-8ee6-4668-8da6-af78a81bea04');
INSERT INTO public.chat_messages VALUES (33, '**Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence**  
- **Chất liệu**: Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40  
- **Kích thước**: 280 cm × 170 cm × 85 cm  
- **Giá bán**: 25 900 000 VNĐ (giá gốc 28 500 000 VNĐ)  
- **Màu sắc có sẵn**:  
  - Nâu Cognac  
  - Nâu Espresso  
  - Be Kem  
  - Đen Onyx  

> **Số lượng màu**: **4 màu** khác nhau.', '2026-12-02 09:38:53.598803', '[{"id":1,"name":"Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence","slug":"sofa-goc-chu-l-da-bo-y-florence","price":28500000.00,"discountPrice":25900000.00,"material":"Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40","dimensions":"280cm x 170cm x 85cm (Dài x Rộng x Cao)","thumbnail":"https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80","stockQuantity":10},{"id":27,"name":"Sofa Góc L Dây Nhung Nỉ Capybara SofaCloud","slug":"sofa-goc-day-nhung-ni-capybara-sofacloud","price":18900000.00,"discountPrice":16900000.00,"material":"Vải nhung Capybara, khung gỗ tần bì, lông vũ + mút cao su non","dimensions":"260cm x 165cm x 78cm","thumbnail":"https://images.unsplash.com/photo-1550226891-ef816aed4a98?auto=format&fit=crop&w=800&q=80","stockQuantity":10},{"id":28,"name":"Sofa Băng 2 Chỗ Vải Linen Dệt Nắng Hàn Quốc Minh Long","slug":"sofa-bang-2-cho-vai-linen-han-quoc","price":8900000.00,"discountPrice":7800000.00,"material":"Vải linen Hàn Quốc, khung gỗ tự nhiên, đệm foam 22cm","dimensions":"170cm x 85cm x 78cm","thumbnail":"https://images.unsplash.com/photo-1567016432779-094069958ea5?auto=format&fit=crop&w=800&q=80","stockQuantity":18},{"id":13,"name":"Thảm Trải Sàn Nỉ Lông Ngắn Họa Tiết Bắc Âu Nordic","slug":"tham-sofa-scandinavian-nordic","price":3500000.00,"discountPrice":2950000.00,"material":"Sợi nỉ tổng hợp kháng khuẩn, đế cao su TPR chống trượt","dimensions":"240cm x 160cm x 1.5cm","thumbnail":"https://images.unsplash.com/photo-1600121848594-d8644e57abab?auto=format&fit=crop&w=800&q=80","stockQuantity":25}]', 'ASSISTANT', '412d0c68-8ee6-4668-8da6-af78a81bea04');
INSERT INTO public.chat_messages VALUES (34, 'sofa da bo y co bao nhieu mau?', '2026-12-02 09:44:08.106837', NULL, 'USER', '05950af4-0195-4f59-ab13-f3c96be66a43');
INSERT INTO public.chat_messages VALUES (35, '**Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence**  
- **Số màu**: 4 màu khác nhau  
  1. Nâu Cognac  
  2. Nâu Espresso  
  3. Be Kem  
  4. Đen Onyx  

> *Bạn có thể chọn màu phù hợp với phong cách và màu sắc nội thất của phòng khách.*', '2026-12-02 09:44:09.401483', '[{"id":1,"name":"Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence","slug":"sofa-goc-chu-l-da-bo-y-florence","price":28500000.00,"discountPrice":25900000.00,"material":"Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40","dimensions":"280cm x 170cm x 85cm (Dài x Rộng x Cao)","thumbnail":"https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80","stockQuantity":10},{"id":27,"name":"Sofa Góc L Dây Nhung Nỉ Capybara SofaCloud","slug":"sofa-goc-day-nhung-ni-capybara-sofacloud","price":18900000.00,"discountPrice":16900000.00,"material":"Vải nhung Capybara, khung gỗ tần bì, lông vũ + mút cao su non","dimensions":"260cm x 165cm x 78cm","thumbnail":"https://images.unsplash.com/photo-1550226891-ef816aed4a98?auto=format&fit=crop&w=800&q=80","stockQuantity":10},{"id":28,"name":"Sofa Băng 2 Chỗ Vải Linen Dệt Nắng Hàn Quốc Minh Long","slug":"sofa-bang-2-cho-vai-linen-han-quoc","price":8900000.00,"discountPrice":7800000.00,"material":"Vải linen Hàn Quốc, khung gỗ tự nhiên, đệm foam 22cm","dimensions":"170cm x 85cm x 78cm","thumbnail":"https://images.unsplash.com/photo-1567016432779-094069958ea5?auto=format&fit=crop&w=800&q=80","stockQuantity":18},{"id":13,"name":"Thảm Trải Sàn Nỉ Lông Ngắn Họa Tiết Bắc Âu Nordic","slug":"tham-sofa-scandinavian-nordic","price":3500000.00,"discountPrice":2950000.00,"material":"Sợi nỉ tổng hợp kháng khuẩn, đế cao su TPR chống trượt","dimensions":"240cm x 160cm x 1.5cm","thumbnail":"https://images.unsplash.com/photo-1600121848594-d8644e57abab?auto=format&fit=crop&w=800&q=80","stockQuantity":25}]', 'ASSISTANT', '05950af4-0195-4f59-ab13-f3c96be66a43');
INSERT INTO public.chat_messages VALUES (36, 'Sofa da bo y Florence co bao nhieu mau va gia bao nhieu?', '2026-12-02 09:44:55.797415', NULL, 'USER', '58dde472-f1db-41fe-8282-285327655667');
INSERT INTO public.chat_messages VALUES (37, '**Sofa góc da Ý “Florence”**  
- **Số màu có sẵn:** **4 màu**  
  1. Nâu Cognac  
  2. Nâu Espresso  
  3. Be Kem  
  4. Đen Onyx  

- **Giá bán (ưu đãi):** **25 900 000 VNĐ** (giá gốc 28 500 000 VNĐ)  
- **Chất liệu:** Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40  
- **Kích thước:** 280 cm × 170 cm × 85 cm (Dài × Rộng × Cao)  
- **Màu sắc tùy chọn** (được liệt kê trên): Nâu Cognac, Nâu Espresso, Be Kem, Đen Onyx  

> **Lưu ý:** Giá ưu đãi hiện tại là 25 900 000 VNĐ. Nếu bạn muốn chọn màu khác (Be Kem hoặc Đen Onyx) giá sẽ tăng thêm 1 400 000 VNĐ và 2 000 000 VNĐ tương ứng.', '2026-12-02 09:44:57.062206', '[{"id":1,"name":"Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence","slug":"sofa-goc-chu-l-da-bo-y-florence","price":28500000.00,"discountPrice":25900000.00,"material":"Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40","dimensions":"280cm x 170cm x 85cm (Dài x Rộng x Cao)","thumbnail":"https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80","stockQuantity":10},{"id":27,"name":"Sofa Góc L Dây Nhung Nỉ Capybara SofaCloud","slug":"sofa-goc-day-nhung-ni-capybara-sofacloud","price":18900000.00,"discountPrice":16900000.00,"material":"Vải nhung Capybara, khung gỗ tần bì, lông vũ + mút cao su non","dimensions":"260cm x 165cm x 78cm","thumbnail":"https://images.unsplash.com/photo-1550226891-ef816aed4a98?auto=format&fit=crop&w=800&q=80","stockQuantity":10},{"id":28,"name":"Sofa Băng 2 Chỗ Vải Linen Dệt Nắng Hàn Quốc Minh Long","slug":"sofa-bang-2-cho-vai-linen-han-quoc","price":8900000.00,"discountPrice":7800000.00,"material":"Vải linen Hàn Quốc, khung gỗ tự nhiên, đệm foam 22cm","dimensions":"170cm x 85cm x 78cm","thumbnail":"https://images.unsplash.com/photo-1567016432779-094069958ea5?auto=format&fit=crop&w=800&q=80","stockQuantity":18},{"id":13,"name":"Thảm Trải Sàn Nỉ Lông Ngắn Họa Tiết Bắc Âu Nordic","slug":"tham-sofa-scandinavian-nordic","price":3500000.00,"discountPrice":2950000.00,"material":"Sợi nỉ tổng hợp kháng khuẩn, đế cao su TPR chống trượt","dimensions":"240cm x 160cm x 1.5cm","thumbnail":"https://images.unsplash.com/photo-1600121848594-d8644e57abab?auto=format&fit=crop&w=800&q=80","stockQuantity":25}]', 'ASSISTANT', '58dde472-f1db-41fe-8282-285327655667');
INSERT INTO public.chat_messages VALUES (38, 'Tôi là trí hãy xưng tên tôi trong quá trình tư vấn', '2026-12-02 09:55:51.412974', NULL, 'USER', '58dde472-f1db-41fe-8282-285327655667');
INSERT INTO public.chat_messages VALUES (39, 'Chào **Trí**!  
Nếu bạn cần thêm thông tin chi tiết, tư vấn về phối màu, phong thủy hoặc muốn đặt hàng, cứ thoải mái cho mình biết nhé.', '2026-12-02 09:55:53.039835', '[{"id":9,"name":"Kệ Sách Và Đồ Trang Trí Khung Thép Sơn Tĩnh Điện Loft Industrial","slug":"ke-sach-trang-tri-khung-thep-loft","price":4800000.00,"discountPrice":4200000.00,"material":"Khung thép sơn tĩnh điện chống rỉ, đợt gỗ cao su tự nhiên chuẩn AA","dimensions":"120cm x 35cm x 180cm","thumbnail":"https://images.unsplash.com/photo-1594633312681-425c7b97ccd1?auto=format&fit=crop&w=800&q=80","stockQuantity":18},{"id":8,"name":"Tủ Quần Áo Cánh Kính Cường Lực Đèn LED Cảm Ứng Lumina","slug":"tu-quan-ao-canh-kinh-cuong-luc-lumina","price":22500000.00,"discountPrice":20500000.00,"material":"Gỗ MDF lõi xanh chống ẩm An Cường, cánh kính cường lực 5mm, khung nhôm Xingfa","dimensions":"240cm x 60cm x 240cm (Dài x Sâu x Cao)","thumbnail":"https://images.unsplash.com/photo-1595428774223-ef52624120d2?auto=format&fit=crop&w=800&q=80","stockQuantity":7},{"id":16,"name":"Ghế Bar Cao Trụ Gỗ + Đệm Da Xoay 360 Độ Luxbar","slug":"ghe-bar-cao-tru-go-dem-da-xoay-luxbar","price":4900000.00,"discountPrice":4250000.00,"material":"Chân thép sơn đen tĩnh điện, trụ gỗ sồi, đệm da PU mềm","dimensions":"42cm x 42cm x 105cm","thumbnail":"https://images.unsplash.com/photo-1532372320572-cda25653a694?auto=format&fit=crop&w=800&q=80","stockQuantity":30},{"id":17,"name":"Ghế Thư Giãn Đọc Sách Bọc Da Và Linh Chiêu Nordic Lounge","slug":"ghe-thu-gian-doc-sach-boc-da-linh-chieu","price":6800000.00,"discountPrice":5900000.00,"material":"Khung gỗ sồi, đệm da microfiber bọc nhung Hàn Quốc","dimensions":"68cm x 75cm x 105cm","thumbnail":"https://images.unsplash.com/photo-1598300042247-d088f8ab3a91?auto=format&fit=crop&w=800&q=80","stockQuantity":18}]', 'ASSISTANT', '58dde472-f1db-41fe-8282-285327655667');
INSERT INTO public.chat_messages VALUES (40, 'Tôi là quý hãy xưng tên tôi trong quá trình tư vấn', '2026-12-02 09:56:07.939217', NULL, 'USER', '58dde472-f1db-41fe-8282-285327655667');
INSERT INTO public.chat_messages VALUES (41, 'Chào **Quý**!  
Nếu bạn cần thêm thông tin chi tiết, tư vấn về phối màu, phong thủy hoặc muốn đặt hàng, cứ thoải mái cho mình biết nhé.', '2026-12-02 09:56:09.059579', '[{"id":33,"name":"Tủ Quần Áo Gỗ Óc Chó Cổ Điển 4 Cánh Sherwood","slug":"tu-quan-ao-go-oc-cho-co-dien-sherwood","price":32000000.00,"discountPrice":29500000.00,"material":"Gỗ óc chó nguyên khối, kính cường lực, phụ kiện Blum","dimensions":"220cm x 60cm x 230cm","thumbnail":"https://images.unsplash.com/photo-1595428774223-ef52624120d2?auto=format&fit=crop&w=800&q=80","stockQuantity":5},{"id":17,"name":"Ghế Thư Giãn Đọc Sách Bọc Da Và Linh Chiêu Nordic Lounge","slug":"ghe-thu-gian-doc-sach-boc-da-linh-chieu","price":6800000.00,"discountPrice":5900000.00,"material":"Khung gỗ sồi, đệm da microfiber bọc nhung Hàn Quốc","dimensions":"68cm x 75cm x 105cm","thumbnail":"https://images.unsplash.com/photo-1598300042247-d088f8ab3a91?auto=format&fit=crop&w=800&q=80","stockQuantity":18},{"id":8,"name":"Tủ Quần Áo Cánh Kính Cường Lực Đèn LED Cảm Ứng Lumina","slug":"tu-quan-ao-canh-kinh-cuong-luc-lumina","price":22500000.00,"discountPrice":20500000.00,"material":"Gỗ MDF lõi xanh chống ẩm An Cường, cánh kính cường lực 5mm, khung nhôm Xingfa","dimensions":"240cm x 60cm x 240cm (Dài x Sâu x Cao)","thumbnail":"https://images.unsplash.com/photo-1595428774223-ef52624120d2?auto=format&fit=crop&w=800&q=80","stockQuantity":7},{"id":9,"name":"Kệ Sách Và Đồ Trang Trí Khung Thép Sơn Tĩnh Điện Loft Industrial","slug":"ke-sach-trang-tri-khung-thep-loft","price":4800000.00,"discountPrice":4200000.00,"material":"Khung thép sơn tĩnh điện chống rỉ, đợt gỗ cao su tự nhiên chuẩn AA","dimensions":"120cm x 35cm x 180cm","thumbnail":"https://images.unsplash.com/photo-1594633312681-425c7b97ccd1?auto=format&fit=crop&w=800&q=80","stockQuantity":18}]', 'ASSISTANT', '58dde472-f1db-41fe-8282-285327655667');


--
-- Data for Name: chat_sessions; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.chat_sessions VALUES ('c4baba67-da74-47e4-a70b-c60bd229481a', '2026-09-04 19:18:07.912777', NULL, 'Cuộc trò chuyện tư vấn', '2026-09-04 19:18:07.912777', NULL);
INSERT INTO public.chat_sessions VALUES ('befdfbd4-2e12-41cc-9d01-67de4fc31e46', '2026-09-05 15:30:16.250891', NULL, 'Cuộc trò chuyện tư vấn', '2026-09-05 15:30:16.250891', NULL);
INSERT INTO public.chat_sessions VALUES ('ddc5c8ad-aa35-4512-9759-cf6c8062db04', '2026-12-01 22:37:16.296437', NULL, 'Tôi muốn tìm sofa góc da cho phòng khách...', '2026-12-01 22:37:16.369195', NULL);
INSERT INTO public.chat_sessions VALUES ('89a109bb-3184-44a2-8837-1249e45c939c', '2026-12-01 22:43:58.760577', NULL, 'Cuộc trò chuyện tư vấn', '2026-12-01 22:43:58.760577', NULL);
INSERT INTO public.chat_sessions VALUES ('bcb08019-1dfd-44c2-a7df-e1d7ad2dea63', '2026-12-01 22:56:05.410151', NULL, 'Cuộc trò chuyện tư vấn', '2026-12-01 22:56:05.410151', NULL);
INSERT INTO public.chat_sessions VALUES ('25165edc-41a7-4952-9f58-4d87f39bed69', '2026-12-02 01:09:56.445703', NULL, 'Tôi cần mua bộ bàn ghế sân vườn cho sân ...', '2026-12-02 01:09:58.287571', 1);
INSERT INTO public.chat_sessions VALUES ('3e8dfe3a-b467-4dd6-93ec-65e4d24bb5f3', '2026-12-02 01:10:06.958202', NULL, 'Sofa góc Florence có những màu nào? Giá ...', '2026-12-02 01:10:08.276541', 1);
INSERT INTO public.chat_sessions VALUES ('277ddeeb-c858-4d3a-b12d-96424403e299', '2026-12-02 01:13:05.138666', NULL, 'Sofa góc Florence có những màu nào? Giá ...', '2026-12-02 01:13:06.457141', 1);
INSERT INTO public.chat_sessions VALUES ('88ce221b-0bde-4b88-8ef6-6e55bdf0571a', '2026-12-02 01:18:26.112768', NULL, 'Sofa góc Florence có những màu nào? Giá ...', '2026-12-02 01:18:27.415913', 1);
INSERT INTO public.chat_sessions VALUES ('3acfc4a4-3bf9-4d77-801a-bcc8881f963d', '2026-12-02 01:20:08.11604', NULL, 'Sofa góc Florence có những màu nào? Giá ...', '2026-12-02 01:20:11.188948', 1);
INSERT INTO public.chat_sessions VALUES ('52200736-350b-4e55-a8b5-2228522a7126', '2026-12-02 01:25:01.085264', NULL, 'Sofa góc Florence có những màu nào? Giá ...', '2026-12-02 01:25:03.255751', 1);
INSERT INTO public.chat_sessions VALUES ('6136e6da-c830-4ab4-b47c-0be672feabb2', '2026-12-02 01:25:12.619965', NULL, 'Ghế bar cao cho quầy bếp có những loại n...', '2026-12-02 01:25:14.611579', 1);
INSERT INTO public.chat_sessions VALUES ('0f1bb4cc-482b-48e8-89bb-978f41a7340c', '2026-12-02 01:25:14.680854', NULL, 'Tủ bếp chống ẩm có giá bao nhiêu?', '2026-12-02 01:25:16.394886', 1);
INSERT INTO public.chat_sessions VALUES ('2d5603ac-8180-4bd7-a19e-7ed704b3cadf', '2026-12-02 01:25:16.434128', NULL, 'Ghế công thái học ErgoPlus hỗ trợ cột số...', '2026-12-02 01:25:16.694676', 1);
INSERT INTO public.chat_sessions VALUES ('58dde472-f1db-41fe-8282-285327655667', '2026-12-02 09:37:51.833194', NULL, 'Cuộc trò chuyện tư vấn', '2026-12-02 09:37:51.833194', NULL);
INSERT INTO public.chat_sessions VALUES ('412d0c68-8ee6-4668-8da6-af78a81bea04', '2026-12-02 09:38:52.353508', NULL, 'Cuộc trò chuyện tư vấn', '2026-12-02 09:38:52.353508', 1);
INSERT INTO public.chat_sessions VALUES ('05950af4-0195-4f59-ab13-f3c96be66a43', '2026-12-02 09:44:08.071991', NULL, 'Cuộc trò chuyện tư vấn', '2026-12-02 09:44:08.071991', 1);


--
-- Data for Name: knowledge_documents; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.knowledge_documents VALUES (1, 'BẢO DƯỠNG', 'Da bò Ý thuộc thảo mộc tự nhiên cần tránh ánh nắng gắt trực tiếp và nguồn nhiệt cao. Định kỳ 3-6 tháng nên dùng khăn mềm ẩm lau sạch bụi và thoa kem dưỡng da chuyên dụng. Showroom Phú Quý hỗ trợ bảo dưỡng da định kỳ miễn phí tại nhà trong 3 năm đầu.', '2026-12-01 22:35:45.548607', '0.02688,0.12096,0.05376,0.00000,0.08064,0.00000,0.02688,0.06720,0.00000,0.08064,0.12096,0.00000,0.09408,0.02688,0.00000,0.00000,0.30912,0.09408,0.00000,0.00000,0.16128,0.14784,0.09408,0.16128,0.02688,0.00000,0.09408,0.02688,0.09408,0.06720,0.00000,0.02688,0.09408,0.00000,0.06720,0.02688,0.02688,0.00000,0.00000,0.00000,0.06720,0.00000,0.00000,0.00000,0.13440,0.00000,0.00000,0.00000,0.02688,0.09408,0.00000,0.13440,0.00000,0.00000,0.00000,0.29568,0.00000,0.00000,0.05376,0.13440,0.00000,0.00000,0.00000,0.00000,0.02688,0.05376,0.00000,0.00000,0.00000,0.06720,0.06720,0.00000,0.00000,0.02688,0.06720,0.00000,0.00000,0.13440,0.06720,0.00000,0.02688,0.02688,0.10752,0.09408,0.02688,0.21504,0.00000,0.00000,0.16128,0.00000,0.14784,0.02688,0.02688,0.00000,0.06720,0.00000,0.06720,0.00000,0.02688,0.05376,0.06720,0.00000,0.06720,0.09408,0.13440,0.00000,0.02688,0.00000,0.00000,0.05376,0.18816,0.08064,0.00000,0.09408,0.00000,0.00000,0.02688,0.00000,0.09408,0.00000,0.00000,0.13440,0.02688,0.02688,0.00000,0.48384,0.10752,0.13440', true, 'Hướng dẫn bảo dưỡng Sofa Da Bò Ý tự nhiên', '2026-12-01 22:35:45.548607');
INSERT INTO public.knowledge_documents VALUES (2, 'CHÍNH SÁCH', 'Toàn bộ nội thất gỗ óc chó, gỗ sồi và khung sofa tại Phú Quý được bảo hành kết cấu 3-5 năm. Khách hàng được quyền đổi mẫu/màu hoặc trả hàng hoàn tiền 100% trong vòng 30 ngày nếu phát sinh lỗi kỹ thuật sản xuất.', '2026-12-01 22:35:45.577861', '0.00000,0.05756,0.02878,0.02878,0.02878,0.02878,0.08633,0.00000,0.00000,0.07194,0.05756,0.00000,0.00000,0.15828,0.00000,0.00000,0.30217,0.00000,0.00000,0.00000,0.00000,0.11511,0.00000,0.07194,0.00000,0.00000,0.12950,0.15828,0.00000,0.00000,0.10072,0.00000,0.00000,0.00000,0.00000,0.20144,0.08633,0.02878,0.07194,0.07194,0.00000,0.00000,0.02878,0.07194,0.00000,0.00000,0.00000,0.00000,0.00000,0.14389,0.07194,0.28778,0.00000,0.00000,0.00000,0.00000,0.02878,0.00000,0.05756,0.00000,0.00000,0.00000,0.34533,0.00000,0.00000,0.02878,0.07194,0.00000,0.00000,0.00000,0.12950,0.00000,0.15828,0.00000,0.00000,0.00000,0.00000,0.07194,0.00000,0.00000,0.00000,0.02878,0.02878,0.02878,0.21583,0.21583,0.00000,0.10072,0.02878,0.00000,0.15828,0.08633,0.05756,0.14389,0.21583,0.05756,0.10072,0.05756,0.02878,0.08633,0.00000,0.00000,0.00000,0.00000,0.30217,0.10072,0.02878,0.00000,0.00000,0.02878,0.10072,0.00000,0.00000,0.10072,0.14389,0.14389,0.17267,0.00000,0.00000,0.00000,0.00000,0.00000,0.00000,0.02878,0.00000,0.10072,0.00000,0.00000', true, 'Chính sách Bảo hành 3 Năm & Đổi trả 30 Ngày', '2026-12-01 22:35:45.577861');
INSERT INTO public.knowledge_documents VALUES (3, 'PHONG THỦY', 'Sofa phòng khách nên đặt tựa lưng vào tường vững chắc (tạo thế Tọa Sơn), tránh đặt ngay dưới xà ngang hoặc đối diện trực tiếp cửa chính. Gam màu Nâu Cognac, Kem Ivory và Gỗ Óc Chó mang lại vượng khí ấm áp cho gia chủ mệnh Thổ và Mộc.', '2026-12-01 22:35:45.582017', '0.14954,0.14954,0.06797,0.00000,0.00000,0.02719,0.05438,0.00000,0.00000,0.13594,0.10876,0.00000,0.12235,0.02719,0.02719,0.05438,0.08157,0.02719,0.02719,0.00000,0.14954,0.02719,0.02719,0.42143,0.13594,0.00000,0.00000,0.00000,0.02719,0.06797,0.00000,0.02719,0.00000,0.00000,0.12235,0.02719,0.17673,0.00000,0.06797,0.00000,0.00000,0.06797,0.02719,0.16313,0.16313,0.00000,0.00000,0.06797,0.09516,0.06797,0.00000,0.00000,0.02719,0.06797,0.00000,0.02719,0.06797,0.00000,0.02719,0.00000,0.00000,0.00000,0.09516,0.09516,0.00000,0.00000,0.00000,0.00000,0.00000,0.00000,0.09516,0.24470,0.05438,0.06797,0.02719,0.00000,0.00000,0.20392,0.00000,0.00000,0.00000,0.12235,0.19032,0.19032,0.12235,0.00000,0.02719,0.00000,0.00000,0.02719,0.13594,0.02719,0.00000,0.00000,0.00000,0.05438,0.06797,0.09516,0.02719,0.02719,0.00000,0.00000,0.00000,0.00000,0.23111,0.13594,0.02719,0.00000,0.00000,0.00000,0.12235,0.00000,0.33986,0.09516,0.00000,0.00000,0.00000,0.00000,0.02719,0.10876,0.00000,0.00000,0.06797,0.12235,0.00000,0.00000,0.02719,0.00000', true, 'Tư vấn Phong thủy & Bố trí Phòng khách cao cấp', '2026-12-01 22:35:45.582017');


--
-- Data for Name: order_items; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.order_items VALUES (1, 'Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence', 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80', 2, 51800000.00, 25900000.00, 1, 1, NULL, NULL, NULL);
INSERT INTO public.order_items VALUES (2, 'Đèn Cây Đứng Vòm Cung Cần Inox Arco Luxury', 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=800&q=80', 1, 5900000.00, 5900000.00, 3, 14, NULL, NULL, NULL);
INSERT INTO public.order_items VALUES (3, 'Ghế Đu Đỉa Lưới Tre Nhẫn Kèm Đế thép Bắc Đầu Trang Trí', 'https://images.unsplash.com/photo-1567016432779-094069958ea5?auto=format&fit=crop&w=800&q=80', 2, 15800000.00, 7900000.00, 12, 22, NULL, NULL, NULL);
INSERT INTO public.order_items VALUES (4, 'Đèn Cây Đứng Vòm Cung Cần Inox Arco Luxury', 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=800&q=80', 1, 5900000.00, 5900000.00, 12, 14, NULL, NULL, NULL);
INSERT INTO public.order_items VALUES (5, 'Ghế Đu Đỉa Lưới Tre Nhẫn Kèm Đế thép Bắc Đầu Trang Trí', 'https://images.unsplash.com/photo-1567016432779-094069958ea5?auto=format&fit=crop&w=800&q=80', 1, 7900000.00, 7900000.00, 13, 22, NULL, NULL, NULL);


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.orders VALUES (1, '2026-12-01 22:39:37.846902', NULL, 'PQ-2612012239-1689', 'COD', 'UNPAID', 'Nguyen Van A', '0909123456', '123 Nguyen Hue, Quan 1, TP.HCM', 0.00, 'CONFIRMED', 51800000.00, '2026-12-01 22:39:47.577334', 2, 0.00, NULL, NULL, NULL, '2026-12-01 22:39:47.555764', 0, NULL, NULL, NULL, NULL, NULL, 0, 0.00, 0.00, 51800000.00);
INSERT INTO public.orders VALUES (3, '2026-12-01 22:47:39.33745', ' | Tự động hủy do quá hạn thanh toán 30 phút', 'PQ-2612012247-4829', 'BANKING', 'UNPAID', 'Nguyễn Văn An', '0987654321', 'Số 123 Đường Nguyễn Trãi, Quận 1, TP. Hồ Chí Minh', 0.00, 'CANCELLED', 5900000.00, '2026-12-02 00:36:09.359182', 2, 0.00, NULL, '', NULL, NULL, 0, 'khachhang@gmail.com', NULL, NULL, '', NULL, 100, 5900000.00, 0.00, 5900000.00);
INSERT INTO public.orders VALUES (12, '2026-12-29 14:49:55.127256', ' | Tự động hủy do quá hạn thanh toán 30 phút', 'PQ-2612291449-8180', 'VNPAY', 'UNPAID', 'Nguyễn Văn An', '0987654321', 'Số 123 Đường Nguyễn Trãi, Quận 1, TP. Hồ Chí Minh', 0.00, 'CANCELLED', 21700000.00, '2026-12-29 15:21:38.399805', 2, 0.00, NULL, '', NULL, NULL, 0, 'khachhang@gmail.com', NULL, NULL, '', NULL, 100, 21700000.00, 0.00, 21700000.00);
INSERT INTO public.orders VALUES (13, '2026-12-29 15:02:27.829457', ' | Tự động hủy do quá hạn thanh toán 30 phút', 'PQ-2612291502-3801', 'VNPAY', 'UNPAID', 'Nguyễn Văn An', '0987654321', 'Số 123 Đường Nguyễn Trãi, Quận 1, TP. Hồ Chí Minh', 0.00, 'CANCELLED', 7900000.00, '2026-12-29 15:36:38.512619', 2, 0.00, NULL, '', NULL, NULL, 0, 'khachhang@gmail.com', NULL, NULL, '', NULL, 100, 7900000.00, 0.00, 7900000.00);


--
-- Data for Name: password_reset_tokens; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: payment_transactions; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.payment_transactions VALUES (1, 7900000.00, 'VNPAY', 'QRCODE', '2026-12-29 15:29:02.214667', 'PQ-2612291502-3801', 'Thanh toan don hang Phu Quy: PQ-2612291502-3801', '20261229152820', 'VNPAY', '24', 'FAILED', '0', 13);
INSERT INTO public.payment_transactions VALUES (2, 7900000.00, 'VNPAY', 'QRCODE', '2026-12-29 15:29:02.267628', 'PQ-2612291502-3801', 'Thanh toan don hang Phu Quy: PQ-2612291502-3801', '20261229152820', 'VNPAY', '24', 'FAILED', '0', 13);


--
-- Data for Name: product_option_values; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.product_option_values VALUES (3, 2, 'Đen Onyx', '#1C1C1C', 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80', 2000000.00, 3, true);
INSERT INTO public.product_option_values VALUES (4, 2, 'Be Kem', '#E8DCC8', 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80', 1400000.00, 2, true);
INSERT INTO public.product_option_values VALUES (5, 2, 'Nâu Espresso', '#4A2C1A', 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80', 0.00, 1, true);
INSERT INTO public.product_option_values VALUES (6, 2, 'Nâu Cognac', '#8B5E3C', 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (9, 5, 'Xanh navy', '#2B3A55', 'https://images.unsplash.com/photo-1556912172-45b7abe8b7e1?auto=format&fit=crop&w=800&q=80', 500000.00, 2, true);
INSERT INTO public.product_option_values VALUES (10, 5, 'Xám than', '#4A4A4A', 'https://images.unsplash.com/photo-1556912172-45b7abe8b7e1?auto=format&fit=crop&w=800&q=80', 300000.00, 1, true);
INSERT INTO public.product_option_values VALUES (11, 5, 'Trắng ngà', '#F5F2ED', 'https://images.unsplash.com/photo-1556912172-45b7abe8b7e1?auto=format&fit=crop&w=800&q=80', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (14, 8, 'Nâu espresso sơn mỏ', '#5C4033', 'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80', 1000000.00, 1, true);
INSERT INTO public.product_option_values VALUES (15, 8, 'Nâu tự nhiên', '#8B6F47', 'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (16, 9, 'Trắng', '#F0EDE4', 'https://images.unsplash.com/photo-1592078615290-033ee584e267?auto=format&fit=crop&w=800&q=80', 150000.00, 2, true);
INSERT INTO public.product_option_values VALUES (17, 9, 'Đen', '#1C1C1C', 'https://images.unsplash.com/photo-1592078615290-033ee584e267?auto=format&fit=crop&w=800&q=80', 0.00, 1, true);
INSERT INTO public.product_option_values VALUES (18, 9, 'Nâu tự nhiên', '#A0785A', 'https://images.unsplash.com/photo-1592078615290-033ee584e267?auto=format&fit=crop&w=800&q=80', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (19, 13, 'Mặt trắng', '#F5F5F5', 'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=800&q=80', -1000000.00, 2, true);
INSERT INTO public.product_option_values VALUES (20, 13, 'Mặt gỗ óc chó', '#6B4226', 'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=800&q=80', 1700000.00, 1, true);
INSERT INTO public.product_option_values VALUES (21, 13, 'Mặt gỗ vàng nhạt', '#D2B48C', 'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=800&q=80', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (22, 14, 'Xanh rừng', '#3D5A45', 'https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?auto=format&fit=crop&w=800&q=80', 700000.00, 2, true);
INSERT INTO public.product_option_values VALUES (23, 14, 'Be cát', '#D9C7B0', 'https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?auto=format&fit=crop&w=800&q=80', 0.00, 1, true);
INSERT INTO public.product_option_values VALUES (24, 14, 'Xám tro nhạt', '#C4C4C4', 'https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?auto=format&fit=crop&w=800&q=80', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (28, 16, 'Xám than', '#4A4A4A', 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80', 500000.00, 2, true);
INSERT INTO public.product_option_values VALUES (29, 16, 'Be kem', '#EDE0CE', 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80', 0.00, 1, true);
INSERT INTO public.product_option_values VALUES (30, 16, 'Xám khói', '#8C8C8C', 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (34, 18, '320cm - 5 chỗ', NULL, 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80', 2500000.00, 2, true);
INSERT INTO public.product_option_values VALUES (35, 18, '280cm - 4 chỗ', NULL, 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80', 0.00, 1, true);
INSERT INTO public.product_option_values VALUES (36, 18, '240cm - 3 chỗ', NULL, 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80', -1500000.00, 0, true);
INSERT INTO public.product_option_values VALUES (37, 20, 'Da Eco cao cấp', NULL, 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80', -2000000.00, 2, true);
INSERT INTO public.product_option_values VALUES (38, 20, 'Da bò Nappa mềm', NULL, 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80', 500000.00, 1, true);
INSERT INTO public.product_option_values VALUES (39, 20, 'Da bò Ý Mastrotto (cao cấp)', NULL, 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (53, 24, 'Nâu Cognac', '#8B5E3C', NULL, 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (54, 24, 'Xám Đen', '#4A4A4A', NULL, 0.00, 1, true);
INSERT INTO public.product_option_values VALUES (55, 24, 'Trắng Mịn', '#F5F5F5', NULL, 0.00, 2, true);
INSERT INTO public.product_option_values VALUES (56, 24, 'Xanh Dương Sông', '#1E90FF', NULL, 0.00, 3, true);
INSERT INTO public.product_option_values VALUES (57, 24, 'Đỏ Cổ', '#8B0000', NULL, 0.00, 4, true);
INSERT INTO public.product_option_values VALUES (12, 6, 'Kính gương + LED', '#D8D8D8', 'https://images.pexels.com/photos/8135001/pexels-photo-8135001.jpeg?auto=compress&cs=tinysrgb&w=800', 2000000.00, 1, true);
INSERT INTO public.product_option_values VALUES (13, 6, 'Kính trà viền nhôm đen', '#2C2C2C', 'https://images.pexels.com/photos/8135001/pexels-photo-8135001.jpeg?auto=compress&cs=tinysrgb&w=800', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (7, 3, 'Lưới Elastomer 3D', NULL, 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800', 800000.00, 1, true);
INSERT INTO public.product_option_values VALUES (8, 3, 'Lưới Wintex (Hàn Quốc)', NULL, 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (31, 17, 'Nâu chocolate', '#4E342E', 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800', 300000.00, 2, true);
INSERT INTO public.product_option_values VALUES (58, 25, 'Gỗ Đá', NULL, NULL, 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (59, 25, 'Bạc Đá', NULL, NULL, 500.00, 1, true);
INSERT INTO public.product_option_values VALUES (60, 25, 'Nhựa Polypropylene', NULL, NULL, 0.00, 2, true);
INSERT INTO public.product_option_values VALUES (61, 25, 'Gỗ Tre', NULL, NULL, 300.00, 3, true);
INSERT INTO public.product_option_values VALUES (62, 25, 'Kính Sợi Nhựa', NULL, NULL, 700.00, 4, true);
INSERT INTO public.product_option_values VALUES (63, 26, 'S (60x60 cm)', NULL, NULL, 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (64, 26, 'M (80x80 cm)', NULL, NULL, 200.00, 1, true);
INSERT INTO public.product_option_values VALUES (65, 26, 'L (120x80 cm)', NULL, NULL, 400.00, 2, true);
INSERT INTO public.product_option_values VALUES (66, 26, 'XL (120x120 cm)', NULL, NULL, 600.00, 3, true);
INSERT INTO public.product_option_values VALUES (67, 26, 'XXL (150x120 cm)', NULL, NULL, 800.00, 4, true);
INSERT INTO public.product_option_values VALUES (69, 35, '140 x 70 cm', NULL, 'https://www.course-api.com/images/store/product-20.jpeg', -800000.00, 0, true);
INSERT INTO public.product_option_values VALUES (70, 31, 'Băng 3 chỗ (228cm)', NULL, 'https://images.unsplash.com/photo-1550254478-ead40cc54513?auto=format&fit=crop&w=800&q=80', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (71, 27, 'Da bò thật Đen Glose', '#1A1A1A', 'https://www.course-api.com/images/store/product-14.jpeg', 1710000.00, 1, true);
INSERT INTO public.product_option_values VALUES (76, 33, 'Vải Xám đậm Skiftebo', '#4A4E54', 'https://www.course-api.com/images/store/product-2.jpeg', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (77, 36, 'Xám Anthracite', '#3E4246', 'https://images.unsplash.com/photo-1550254478-ead40cc54513?auto=format&fit=crop&w=800&q=80', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (78, 35, '160 x 80 cm', NULL, 'https://www.course-api.com/images/store/product-20.jpeg', 0.00, 1, true);
INSERT INTO public.product_option_values VALUES (82, 27, 'Vải Cotton Be Knisa', '#DFD8CC', 'https://www.course-api.com/images/store/product-14.jpeg', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (84, 33, 'Da tổng hợp Đen Bomstad', '#1C1C1E', 'https://www.course-api.com/images/store/product-2.jpeg', 1600000.00, 1, true);
INSERT INTO public.product_option_values VALUES (85, 36, 'Be Tresund', '#DCD3C5', 'https://images.unsplash.com/photo-1550254478-ead40cc54513?auto=format&fit=crop&w=800&q=80', 0.00, 1, true);
INSERT INTO public.product_option_values VALUES (86, 31, 'Góc 4 chỗ có Chaise (280cm)', NULL, 'https://images.unsplash.com/photo-1550254478-ead40cc54513?auto=format&fit=crop&w=800&q=80', 6000000.00, 1, true);
INSERT INTO public.product_option_values VALUES (32, 17, 'Đen than', '#1F1F1F', 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800', 0.00, 1, true);
INSERT INTO public.product_option_values VALUES (33, 17, 'Xám Không Gian', '#5A5A5A', 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (1, 1, 'Bạc mờ', '#B8B8B8', 'https://images.pexels.com/photos/7166645/pexels-photo-7166645.jpeg?auto=compress&cs=tinysrgb&w=800', 1000000.00, 1, true);
INSERT INTO public.product_option_values VALUES (2, 1, 'Đen mờ', '#181818', 'https://images.pexels.com/photos/7166645/pexels-photo-7166645.jpeg?auto=compress&cs=tinysrgb&w=800', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (25, 15, 'Xám đá', '#9E9E9E', 'https://images.pexels.com/photos/19991831/pexels-photo-19991831.jpeg?auto=compress&cs=tinysrgb&w=800', 100000.00, 2, true);
INSERT INTO public.product_option_values VALUES (26, 15, 'Đen vân marble', '#1A1A1A', 'https://images.pexels.com/photos/19991831/pexels-photo-19991831.jpeg?auto=compress&cs=tinysrgb&w=800', 200000.00, 1, true);
INSERT INTO public.product_option_values VALUES (27, 15, 'Trắng vân marble', '#EDE9E3', 'https://images.pexels.com/photos/19991831/pexels-photo-19991831.jpeg?auto=compress&cs=tinysrgb&w=800', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (72, 29, '120-180cm (4-6 người)', NULL, 'https://www.course-api.com/images/store/product-5.jpeg', -1600000.00, 0, true);
INSERT INTO public.product_option_values VALUES (79, 29, '180-240cm (6-8 người)', NULL, 'https://www.course-api.com/images/store/product-5.jpeg', 0.00, 1, true);
INSERT INTO public.product_option_values VALUES (80, 32, '160 x 200 cm (Queen)', NULL, 'https://images.pexels.com/photos/7587809/pexels-photo-7587809.jpeg?auto=compress&cs=tinysrgb&w=800', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (87, 32, '180 x 200 cm (King)', NULL, 'https://images.pexels.com/photos/7587809/pexels-photo-7587809.jpeg?auto=compress&cs=tinysrgb&w=800', 900000.00, 1, true);
INSERT INTO public.product_option_values VALUES (74, 34, 'Xám Bạc (Kèm kê chân)', '#8E9299', 'https://images.pexels.com/photos/5483245/pexels-photo-5483245.jpeg?auto=compress&cs=tinysrgb&w=800', 500000.00, 1, true);
INSERT INTO public.product_option_values VALUES (81, 34, 'Đen Tiêu chuẩn', '#1F2022', 'https://images.pexels.com/photos/5483245/pexels-photo-5483245.jpeg?auto=compress&cs=tinysrgb&w=800', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (68, 30, 'Size C (Dáng lớn > 1m80)', '#C8C9CB', 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800', 2600000.00, 1, true);
INSERT INTO public.product_option_values VALUES (73, 30, 'Size B (Phổ thông 1m60-1m85)', '#383A3E', 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (75, 28, 'Trắng bóng gương', '#F6F6F4', 'https://images.pexels.com/photos/4030055/pexels-photo-4030055.jpeg?auto=compress&cs=tinysrgb&w=800', 0.00, 0, true);
INSERT INTO public.product_option_values VALUES (83, 28, 'Xám ấm Greige', '#A8A29E', 'https://images.pexels.com/photos/4030055/pexels-photo-4030055.jpeg?auto=compress&cs=tinysrgb&w=800', 1200000.00, 1, true);


--
-- Data for Name: product_options; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.product_options VALUES (1, 26, 'COLOR', 'Màu sắc', 'Màu mặt kính', 0, true);
INSERT INTO public.product_options VALUES (2, 1, 'COLOR', 'Màu sắc', 'Bảng màu da bò Ý tự nhiên', 0, true);
INSERT INTO public.product_options VALUES (3, 11, 'FINISH', 'Phủ bề mặt', 'Loại lưới', 1, true);
INSERT INTO public.product_options VALUES (4, 4, 'SIZE', 'Sức chứa', 'Số chỗ ngồi', 1, true);
INSERT INTO public.product_options VALUES (5, 25, 'COLOR', 'Màu sắc', 'Màu tủ bếp', 0, true);
INSERT INTO public.product_options VALUES (6, 8, 'COLOR', 'Màu sắc', 'Màu kính và viền nhôm', 0, true);
INSERT INTO public.product_options VALUES (7, 10, 'SIZE', 'Kích thước', 'Size mặt bàn', 1, true);
INSERT INTO public.product_options VALUES (8, 4, 'COLOR', 'Màu sắc', 'Sắc màu gỗ óc chó', 0, true);
INSERT INTO public.product_options VALUES (9, 15, 'COLOR', 'Màu sắc', 'Màu khung gỗ và đệm da', 0, true);
INSERT INTO public.product_options VALUES (10, 29, 'SIZE', 'Kích thước', 'Đường kính bàn', 1, true);
INSERT INTO public.product_options VALUES (11, 2, 'SIZE', 'Kích thước', 'Các size sofa băng', 1, true);
INSERT INTO public.product_options VALUES (12, 6, 'SIZE', 'Kích thước', 'Size giường tiêu chuẩn', 1, true);
INSERT INTO public.product_options VALUES (13, 10, 'COLOR', 'Màu sắc', 'Màu mặt bàn', 0, true);
INSERT INTO public.product_options VALUES (14, 2, 'COLOR', 'Màu sắc', 'Màu vải nỉ Bỉ', 0, true);
INSERT INTO public.product_options VALUES (15, 29, 'COLOR', 'Màu sắc', 'Màu mặt đá', 0, true);
INSERT INTO public.product_options VALUES (16, 6, 'COLOR', 'Màu sắc', 'Màu vải nỉ phòng ngủ', 0, true);
INSERT INTO public.product_options VALUES (17, 11, 'COLOR', 'Màu sắc', 'Màu khung và lưới', 0, true);
INSERT INTO public.product_options VALUES (18, 1, 'SIZE', 'Kích thước', 'Các size sofa góc', 2, true);
INSERT INTO public.product_options VALUES (19, 25, 'SIZE', 'Kích thước', 'Chiều dài tủ', 1, true);
INSERT INTO public.product_options VALUES (20, 1, 'MATERIAL', 'Chất liệu da', 'Các loại da bò nhập khẩu', 1, true);
INSERT INTO public.product_options VALUES (24, 21, 'COLOR', 'Màu sắc', 'Chọn màu sắc phù hợp với phong cách sân vườn của bạn', 0, true);
INSERT INTO public.product_options VALUES (25, 21, 'MATERIAL', 'Chất liệu', 'Chọn chất liệu phù hợp với điều kiện thời tiết và độ bền', 1, true);
INSERT INTO public.product_options VALUES (26, 21, 'SIZE', 'Kích thước', 'Chọn kích thước phù hợp với không gian sân vườn', 2, true);
INSERT INTO public.product_options VALUES (27, 56, 'MATERIAL', 'Chất liệu đệm', 'Vải Knisa hoặc Da bò thật', 0, true);
INSERT INTO public.product_options VALUES (28, 72, 'COLOR', 'Màu cánh Acrylic', 'Bảng màu An Cường không đường line', 0, true);
INSERT INTO public.product_options VALUES (29, 39, 'SIZE', 'Kích thước kéo dài', 'Phiên bản 4-6 chỗ hoặc 6-8 chỗ', 0, true);
INSERT INTO public.product_options VALUES (30, 51, 'SIZE', 'Kích cỡ ghế (A/B/C)', 'Chọn theo chiều cao & cân nặng', 0, true);
INSERT INTO public.product_options VALUES (31, 37, 'SIZE', 'Cấu hình chỗ ngồi', 'Băng 3 chỗ hoặc kèm góc chữ L', 1, true);
INSERT INTO public.product_options VALUES (32, 43, 'SIZE', 'Kích thước nệm', '160x200cm hoặc 180x200cm', 0, true);
INSERT INTO public.product_options VALUES (33, 38, 'COLOR', 'Màu chất liệu', 'Vải Skiftebo hoặc da Bomstad', 0, true);
INSERT INTO public.product_options VALUES (34, 50, 'COLOR', 'Màu sắc & Phụ kiện', 'Bản tiêu chuẩn hoặc có kê chân', 0, true);
INSERT INTO public.product_options VALUES (35, 52, 'SIZE', 'Kích thước mặt bàn', '140x70cm hoặc 160x80cm', 0, true);
INSERT INTO public.product_options VALUES (36, 37, 'COLOR', 'Màu vỏ bọc', 'Áo bọc KIVIK tháo giặt được', 0, true);


--
-- Data for Name: product_reviews; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: product_specifications; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.product_specifications VALUES (1, 1, 'Khung', 'Gỗ sồi Nga sấy kiln, gia cường thép', 'Cấu trúc', 0);
INSERT INTO public.product_specifications VALUES (2, 15, 'Bảo hành', '3 năm', 'Bảo hành', 3);
INSERT INTO public.product_specifications VALUES (3, 25, 'Phụ kiện', 'Bản lề Blum, ngăn kéo hít Hafele', 'Cấu trúc', 2);
INSERT INTO public.product_specifications VALUES (4, 4, 'Sức chứa', '6 người ngồi thoải mái', 'Thông số', 2);
INSERT INTO public.product_specifications VALUES (5, 8, 'Khoang treo', '8 khoang treo + 4 ngăn kéo', 'Tính năng', 4);
INSERT INTO public.product_specifications VALUES (6, 6, 'Đầu giường', 'Đệm nổi 15cm bọc nỉ', 'Vật liệu', 0);
INSERT INTO public.product_specifications VALUES (7, 10, 'Độ cao nâng hạ', '65cm - 125cm (4 vị trí ghi nhớ)', 'Thông số', 0);
INSERT INTO public.product_specifications VALUES (8, 4, 'Ghế', 'Bọc da microfiber, khung thép', 'Vật liệu', 1);
INSERT INTO public.product_specifications VALUES (9, 1, 'Chân sản phẩm', 'Gỗ sồi tiện, chân thấp 6cm', 'Cấu trúc', 2);
INSERT INTO public.product_specifications VALUES (10, 10, 'Động cơ', 'Dual motor êm dưới 45dB', 'Thông số', 1);
INSERT INTO public.product_specifications VALUES (11, 6, 'Khung giường', 'Gỗ thông + thép cường lực', 'Cấu trúc', 1);
INSERT INTO public.product_specifications VALUES (12, 8, 'Thùng tủ', 'MDF lõi xanh chống ẩm An Cường', 'Vật liệu', 0);
INSERT INTO public.product_specifications VALUES (13, 25, 'Bảo hành', '10 năm thân tủ', 'Bảo hành', 4);
INSERT INTO public.product_specifications VALUES (14, 11, 'Tựa lưng', 'Lưới 3D điều chỉnh 4 mức độ cong', 'Tính năng', 0);
INSERT INTO public.product_specifications VALUES (15, 26, 'Bếp từ', '3 vùng nấu, công suất 7400W', 'Tính năng', 0);
INSERT INTO public.product_specifications VALUES (16, 4, 'Hoàn thiện', 'Sơn phủ Inchem Mỹ 5 lớp chống xước', 'Hoàn thiện', 3);
INSERT INTO public.product_specifications VALUES (17, 8, 'Phụ kiện', 'Bản lề Blum, ray hít Hafele', 'Cấu trúc', 3);
INSERT INTO public.product_specifications VALUES (18, 1, 'Bảo hành', '10 năm khung - 3 năm da', 'Bảo hành', 4);
INSERT INTO public.product_specifications VALUES (19, 26, 'Bảo hành', '3 năm bếp - 2 năm hút mùi', 'Bảo hành', 4);
INSERT INTO public.product_specifications VALUES (20, 26, 'Mặt kính', 'Vitroceramic chịu nhiệt 750°C', 'Vật liệu', 1);
INSERT INTO public.product_specifications VALUES (21, 11, 'Chứng nhận', 'BIFMA Class 4, piston bảo hành 10 năm', 'Bảo hành', 3);
INSERT INTO public.product_specifications VALUES (22, 1, 'Hoàn thiện', 'Sơn Inchem Mỹ 5 lớp', 'Hoàn thiện', 5);
INSERT INTO public.product_specifications VALUES (23, 25, 'Chân bếp', 'Inox 304 cao 15cm', 'Cấu trúc', 3);
INSERT INTO public.product_specifications VALUES (24, 10, 'An toàn', 'Cảm biến chống va chạm, dừng khẩn cấp', 'Tính năng', 3);
INSERT INTO public.product_specifications VALUES (25, 25, 'Mặt bếp', 'Nhựa phenolic chống nước', 'Vật liệu', 1);
INSERT INTO public.product_specifications VALUES (26, 11, 'Chân ghế', 'Nhôm đúc nguyên khối 5 cánh', 'Cấu trúc', 2);
INSERT INTO public.product_specifications VALUES (27, 4, 'Bảo hành', '5 năm', 'Bảo hành', 4);
INSERT INTO public.product_specifications VALUES (28, 15, 'Đệm ngồi', 'Mút D35 bọc da Nappa 6cm', 'Vật liệu', 1);
INSERT INTO public.product_specifications VALUES (29, 15, 'Khung ghế', 'Gỗ sồi CNC gia cường nối ngang', 'Cấu trúc', 0);
INSERT INTO public.product_specifications VALUES (30, 6, 'Nệm kèm theo', 'Lông vũ + cao su non 25cm', 'Vật liệu', 2);
INSERT INTO public.product_specifications VALUES (31, 26, 'Hút mùi', '1500m³/h, động cơ êm 58dB', 'Thông số', 2);
INSERT INTO public.product_specifications VALUES (32, 6, 'Bảo hành', '7 năm', 'Bảo hành', 4);
INSERT INTO public.product_specifications VALUES (33, 1, 'Đệm ngồi', 'Mút D40 nguyên khối + lông vũ', 'Vật liệu', 1);
INSERT INTO public.product_specifications VALUES (34, 10, 'Tải trọng', 'Tối đa 80kg', 'Thông số', 2);
INSERT INTO public.product_specifications VALUES (35, 26, 'Lọc', 'Than hoạt tính khử mùi', 'Tính năng', 3);
INSERT INTO public.product_specifications VALUES (36, 10, 'Bộ nhớ', '4 vị trí độ cao', 'Tính năng', 4);
INSERT INTO public.product_specifications VALUES (37, 8, 'Chiếu sáng', 'Dải LED cảm biến đóng mở cửa', 'Tính năng', 2);
INSERT INTO public.product_specifications VALUES (38, 25, 'Vỏ tủ', 'MDF lõi xanh chống ẩm An Cường', 'Vật liệu', 0);
INSERT INTO public.product_specifications VALUES (39, 11, 'Góc ngả', 'Đến 135 độ có khóa', 'Tính năng', 4);
INSERT INTO public.product_specifications VALUES (40, 1, 'Chịu tải', 'Tối đa 350kg', 'Thông số', 3);
INSERT INTO public.product_specifications VALUES (41, 4, 'Mặt bàn', 'Gỗ óc chó nguyên tấm 4cm, vân cuộn sóng', 'Vật liệu', 0);
INSERT INTO public.product_specifications VALUES (42, 8, 'Cánh cửa', 'Kính cường lực 5mm viền nhôm xước', 'Vật liệu', 1);
INSERT INTO public.product_specifications VALUES (43, 11, 'Đệm ngồi', 'Mút cao su non + gel làm mát', 'Vật liệu', 1);
INSERT INTO public.product_specifications VALUES (44, 15, 'Chịu tải', 'Tối đa 120kg', 'Thông số', 2);
INSERT INTO public.product_specifications VALUES (45, 6, 'Chịu tải', 'Tối đa 500kg', 'Thông số', 3);
INSERT INTO public.product_specifications VALUES (46, 19, 'Đường kính', '18cm', 'Kích thước', 0);
INSERT INTO public.product_specifications VALUES (47, 19, 'Chiều cao', '32cm', 'Kích thước', 1);
INSERT INTO public.product_specifications VALUES (48, 19, 'Khối lượng', '1.8kg', 'Kích thước', 2);
INSERT INTO public.product_specifications VALUES (49, 19, 'Chân sản phẩm', 'Chân gỗ sồi', 'Cấu trúc', 3);
INSERT INTO public.product_specifications VALUES (50, 19, 'Đèn LED', 'LED 2700K, 10W', 'Cấu trúc', 4);
INSERT INTO public.product_specifications VALUES (51, 19, 'Số bóng', '1', 'Cấu trúc', 5);
INSERT INTO public.product_specifications VALUES (52, 19, 'Nguồn điện', '120V/60Hz', 'Cấu trúc', 6);
INSERT INTO public.product_specifications VALUES (53, 19, 'Tần số hoạt động', '50Hz', 'Cấu trúc', 7);
INSERT INTO public.product_specifications VALUES (54, 19, 'Độ sáng', '800lm', 'Cấu trúc', 8);
INSERT INTO public.product_specifications VALUES (55, 19, 'Thời gian sử dụng', '30,000 giờ', 'Cấu trúc', 9);
INSERT INTO public.product_specifications VALUES (56, 19, 'Chất liệu khung', 'Kim loại sơn vàng mờ', 'Vật liệu', 10);
INSERT INTO public.product_specifications VALUES (57, 19, 'Chất liệu bóng đèn', 'PMMA', 'Vật liệu', 11);
INSERT INTO public.product_specifications VALUES (58, 19, 'Màu sắc', 'Vàng mờ', 'Vật liệu', 12);
INSERT INTO public.product_specifications VALUES (59, 19, 'Bảo hành', '2 năm', 'Bảo hành', 13);
INSERT INTO public.product_specifications VALUES (60, 21, 'Kích thước bàn', '180cm x 90cm x 75cm', 'Kích thước', 0);
INSERT INTO public.product_specifications VALUES (61, 21, 'Kích thước ghế', '55cm x 55cm x 82cm', 'Kích thước', 1);
INSERT INTO public.product_specifications VALUES (62, 21, 'Khối lượng tổng', '120.0 kg', 'Kích thước', 2);
INSERT INTO public.product_specifications VALUES (63, 21, 'Chất liệu bàn', 'Gỗ teak tự nhiên nhập khẩu', 'Vật liệu', 3);
INSERT INTO public.product_specifications VALUES (64, 21, 'Chất liệu ghế', 'Gỗ teak tự nhiên nhập khẩu', 'Vật liệu', 4);
INSERT INTO public.product_specifications VALUES (65, 21, 'Đệm ngồi', 'Vải outdoor chống UV và nước', 'Cấu trúc', 5);
INSERT INTO public.product_specifications VALUES (66, 21, 'Chân sản phẩm', 'Khung chân bằng thép không gỉ', 'Cấu trúc', 6);
INSERT INTO public.product_specifications VALUES (67, 21, 'Khung bàn', 'Khung gỗ teak chắc chắn, lớp phủ chống mốc', 'Cấu trúc', 7);
INSERT INTO public.product_specifications VALUES (68, 21, 'Bảo hành', '2 năm bảo hành toàn bộ bộ phận', 'Bảo hành', 8);
INSERT INTO public.product_specifications VALUES (69, 21, 'Màu sắc', 'Nâu teak tự nhiên', 'Vật liệu', 9);
INSERT INTO public.product_specifications VALUES (70, 70, 'Mặt kính', 'Schott Ceran Đức bo viền kim loại', 'Vật liệu', 1);
INSERT INTO public.product_specifications VALUES (71, 51, 'Hỗ trợ cột sống', 'PostureFit SL điều chỉnh xương cùng', 'Tính năng', 1);
INSERT INTO public.product_specifications VALUES (72, 51, 'Bảo hành', '12 năm chính hãng toàn cầu', 'Bảo hành', 2);
INSERT INTO public.product_specifications VALUES (73, 38, 'Khoang chứa đồ', 'Tích hợp hộc ẩn dưới ghế đôn', 'Tính năng', 1);
INSERT INTO public.product_specifications VALUES (74, 50, 'Kê tay & Tựa đầu', 'Kê tay 3D PU mềm, tựa đầu 2D', 'Tính năng', 1);
INSERT INTO public.product_specifications VALUES (75, 72, 'Thùng tủ dưới', 'Nhựa PVC đặc Picomat chống nước 100%', 'Vật liệu', 0);
INSERT INTO public.product_specifications VALUES (76, 37, 'Cấu trúc đệm', 'Mút lạnh HR + Lò xo túi + Memory Foam', 'Vật liệu', 0);
INSERT INTO public.product_specifications VALUES (77, 52, 'Tiện ích', '4 vị trí nhớ, khóa trẻ em, chống va chạm', 'Tính năng', 2);
INSERT INTO public.product_specifications VALUES (78, 37, 'Áo bọc', '100% Polyester tháo rời giặt máy', 'Tính năng', 1);
INSERT INTO public.product_specifications VALUES (79, 72, 'Mặt đá', 'Đá thạch anh nhân tạo Vicostone 20mm', 'Vật liệu', 1);
INSERT INTO public.product_specifications VALUES (80, 70, 'Xuất xứ', 'Tây Ban Nha (Bosch Series 8)', 'Thông số', 0);
INSERT INTO public.product_specifications VALUES (81, 38, 'Kích thước giường mở', '140cm x 204cm', 'Thông số', 0);
INSERT INTO public.product_specifications VALUES (82, 39, 'Cơ chế mở rộng', '1 lá mở rộng giấu dưới gầm bàn', 'Tính năng', 0);
INSERT INTO public.product_specifications VALUES (83, 52, 'Tải trọng tĩnh', '160kg (355 lbs), độ ồn < 50dB', 'Thông số', 1);
INSERT INTO public.product_specifications VALUES (84, 52, 'Dải độ cao', '58cm - 123cm (3 đốt chân)', 'Thông số', 0);
INSERT INTO public.product_specifications VALUES (85, 72, 'Phụ kiện', 'Ray âm & bản lề giảm chấn Blum Áo', 'Cấu trúc', 2);
INSERT INTO public.product_specifications VALUES (86, 50, 'Tải trọng', 'Tối đa 150kg (Piston Class 3)', 'Thông số', 2);
INSERT INTO public.product_specifications VALUES (87, 50, 'Chất liệu lưới', 'Dragon Mesh đàn hồi cao thoáng khí', 'Vật liệu', 0);
INSERT INTO public.product_specifications VALUES (88, 51, 'Công nghệ lưới', 'Pellicle 8Z 8 vùng căng độc quyền', 'Vật liệu', 0);
INSERT INTO public.product_specifications VALUES (89, 37, 'Bảo hành', '10 năm khung & lò xo', 'Bảo hành', 2);
INSERT INTO public.product_specifications VALUES (90, 38, 'Góc lắp đặt', 'Đảo chiều trái/phải linh hoạt', 'Cấu trúc', 2);
INSERT INTO public.product_specifications VALUES (91, 70, 'Kích thước khoét đá', '560 x 490-500 mm, Tổng công suất 7400W', 'Thông số', 2);
INSERT INTO public.product_specifications VALUES (92, 39, 'Sức chứa', '6 đến 8 người ngồi thoải mái', 'Thông số', 1);


--
-- Data for Name: product_variants; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.product_variants VALUES (1, 'Nâu Cognac', '280cm x 170cm x 85cm', 25900000.00, 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80', true, 'Da bò Ý Mastrotto', 28500000.00, 'FLORENCE-COGNAC', 6, 1);
INSERT INTO public.product_variants VALUES (2, 'Nâu Espresso', '280cm x 170cm x 85cm', 25900000.00, 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80', true, 'Da bò Ý Mastrotto', 28500000.00, 'FLORENCE-ESPRESSO', 4, 1);
INSERT INTO public.product_variants VALUES (3, 'Be Kem', '280cm x 170cm x 85cm', 26900000.00, 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80', true, 'Da bò Ý Mastrotto', 29900000.00, 'FLORENCE-CREAM', 2, 1);
INSERT INTO public.product_variants VALUES (4, 'Đen Onyx', '280cm x 170cm x 85cm', 27500000.00, 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80', true, 'Da bò Ý Mastrotto', 30500000.00, 'FLORENCE-ONYX', 0, 1);
INSERT INTO public.product_variants VALUES (5, 'Xám tro nhạt', '210cm x 85cm x 80cm', 11200000.00, 'https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?auto=format&fit=crop&w=800&q=80', true, 'Vải nỉ nhung Bỉ', 12800000.00, 'OSLO-LTGREY', 12, 2);
INSERT INTO public.product_variants VALUES (6, 'Be cát', '210cm x 85cm x 80cm', 11200000.00, 'https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?auto=format&fit=crop&w=800&q=80', true, 'Vải nỉ nhung Bỉ', 12800000.00, 'OSLO-SAND', 8, 2);
INSERT INTO public.product_variants VALUES (7, 'Xanh rừng', '210cm x 85cm x 80cm', 11800000.00, 'https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?auto=format&fit=crop&w=800&q=80', true, 'Vải nỉ nhung Bỉ', 13500000.00, 'OSLO-FOREST', 0, 2);
INSERT INTO public.product_variants VALUES (8, 'Nâu tự nhiên', 'Bàn: 180cm x 90cm x 75cm', 31900000.00, 'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80', true, 'Gỗ óc chó Walnut', 34500000.00, 'ROYAL-6-NATURAL', 4, 4);
INSERT INTO public.product_variants VALUES (9, 'Nâu espresso sơn mỏ', 'Bàn: 180cm x 90cm x 75cm', 32900000.00, 'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80', true, 'Gỗ óc chó Walnut', 35500000.00, 'ROYAL-6-ESPRESSO', 3, 4);
INSERT INTO public.product_variants VALUES (10, 'Nâu tự nhiên (mở rộng 8 chỗ)', 'Bàn: 220cm x 90cm x 75cm', 36500000.00, 'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80', true, 'Gỗ óc chó Walnut', 39500000.00, 'ROYAL-8-EXTEND', 1, 4);
INSERT INTO public.product_variants VALUES (11, 'Xám khói', '180cm x 200cm', 17900000.00, 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80', true, 'Vải nỉ Bỉ cao cấp', 19800000.00, 'GRAND-SMOKE', 5, 6);
INSERT INTO public.product_variants VALUES (12, 'Be kem', '180cm x 200cm', 17900000.00, 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80', true, 'Vải nỉ Bỉ cao cấp', 19800000.00, 'GRAND-BEIGE', 5, 6);
INSERT INTO public.product_variants VALUES (13, 'Xám khói (kích thước 160cm)', '160cm x 200cm', 16800000.00, 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80', true, 'Vải nỉ Bỉ cao cấp', 18500000.00, 'GRAND-160', 0, 6);
INSERT INTO public.product_variants VALUES (14, 'Màu gỗ sồi sáng', '160cm x 200cm', 13200000.00, 'https://images.unsplash.com/photo-1540518614846-7ede433c4ef2?auto=format&fit=crop&w=800&q=80', true, 'Gỗ sồi trắng tự nhiên', 14500000.00, 'TATAMI-160-OAK', 8, 7);
INSERT INTO public.product_variants VALUES (15, 'Màu gỗ sồi sáng', '180cm x 200cm', 14300000.00, 'https://images.unsplash.com/photo-1540518614846-7ede433c4ef2?auto=format&fit=crop&w=800&q=80', true, 'Gỗ sồi trắng tự nhiên', 15800000.00, 'TATAMI-180-OAK', 6, 7);
INSERT INTO public.product_variants VALUES (18, 'Mặt gỗ vàng nhạt', '140cm x 70cm', 8650000.00, 'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=800&q=80', true, 'Gỗ sồi ghép thanh 25mm', 9800000.00, 'SMARTDESK-140-OAK', 9, 10);
INSERT INTO public.product_variants VALUES (19, 'Mặt gỗ óc chó', '160cm x 80cm', 10200000.00, 'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=800&q=80', true, 'Gỗ óc chó ghép thanh 25mm', 11500000.00, 'SMARTDESK-160-WALNUT', 7, 10);
INSERT INTO public.product_variants VALUES (20, 'Mặt trắng', '140cm x 70cm', 7800000.00, 'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=800&q=80', true, 'MDF sơn chống xước', 8800000.00, 'SMARTDESK-140-WHITE', 0, 10);
INSERT INTO public.product_variants VALUES (24, 'Nâu tự nhiên', '46cm x 52cm x 82cm', 2750000.00, 'https://images.unsplash.com/photo-1592078615290-033ee584e267?auto=format&fit=crop&w=800&q=80', true, 'Gỗ sồi + da Nappa', 3200000.00, 'NORDIC-CHAIR-NATURAL', 25, 15);
INSERT INTO public.product_variants VALUES (25, 'Đen', '46cm x 52cm x 82cm', 2750000.00, 'https://images.unsplash.com/photo-1592078615290-033ee584e267?auto=format&fit=crop&w=800&q=80', true, 'Gỗ sồi + da Nappa', 3200000.00, 'NORDIC-CHAIR-BLACK', 12, 15);
INSERT INTO public.product_variants VALUES (26, 'Trắng', '46cm x 52cm x 82cm', 2900000.00, 'https://images.unsplash.com/photo-1592078615290-033ee584e267?auto=format&fit=crop&w=800&q=80', true, 'Gỗ sồi sơn trắng + da Nappa', 3350000.00, 'NORDIC-CHAIR-WHITE', 8, 15);
INSERT INTO public.product_variants VALUES (30, 'Gỗ tự nhiên + đen', '42cm x 42cm x 105cm', 4250000.00, 'https://images.unsplash.com/photo-1532372320572-cda25653a694?auto=format&fit=crop&w=800&q=80', true, 'Thép + gỗ sồi + da PU', 4900000.00, 'LUXBAR-NATURAL', 18, 16);
INSERT INTO public.product_variants VALUES (31, 'Gỗ óc chó + đen', '42cm x 42cm x 105cm', 4900000.00, 'https://images.unsplash.com/photo-1532372320572-cda25653a694?auto=format&fit=crop&w=800&q=80', true, 'Thép + gỗ óc chó + da PU', 5600000.00, 'LUXBAR-WALNUT', 6, 16);
INSERT INTO public.product_variants VALUES (32, 'Trắng ngà (có lò nướng)', '240cm x 60cm x 90cm', 11900000.00, 'https://images.unsplash.com/photo-1556912172-45b7abe8b7e1?auto=format&fit=crop&w=800&q=80', true, 'MDF lõi xanh An Cường', 13500000.00, 'KITCHEN-240-OVEN', 6, 25);
INSERT INTO public.product_variants VALUES (33, 'Trắng ngà (tiêu chuẩn)', '240cm x 60cm x 90cm', 10400000.00, 'https://images.unsplash.com/photo-1556912172-45b7abe8b7e1?auto=format&fit=crop&w=800&q=80', true, 'MDF lõi xanh An Cường', 11900000.00, 'KITCHEN-240-STD', 4, 25);
INSERT INTO public.product_variants VALUES (36, 'Vàng đồng cổ', '80cm x 3cm', 2650000.00, 'https://images.unsplash.com/photo-1618220179428-22790b461013?auto=format&fit=crop&w=800&q=80', true, 'Đồng thật đúc thủ công', 2937500.00, 'GUONGTRANGTRIKHUNGTRONVANGDONGBOHO-01', 12, 20);
INSERT INTO public.product_variants VALUES (37, 'Vàng ánh kim', '80cm x 3cm', 2250000.00, 'https://images.unsplash.com/photo-1618220179428-22790b461013?auto=format&fit=crop&w=800&q=80', true, 'Đồng mạ vàng', 2500000.00, 'GUONGTRANGTRIKHUNGTRONVANGDONGBOHO-02', 8, 20);
INSERT INTO public.product_variants VALUES (38, 'Trắng ngọc', '80cm x 3cm', 2000000.00, 'https://images.unsplash.com/photo-1618220179428-22790b461013?auto=format&fit=crop&w=800&q=80', true, 'Thép không gỉ lớp sơn tĩnh điện', 2200000.00, 'GUONGTRANGTRIKHUNGTRONVANGDONGBOHO-03', 15, 20);
INSERT INTO public.product_variants VALUES (39, 'Đen mạ', '80cm x 3cm', 2100000.00, 'https://images.unsplash.com/photo-1618220179428-22790b461013?auto=format&fit=crop&w=800&q=80', true, 'Gỗ óc chó khung sơn mạ đen', 2300000.00, 'GUONGTRANGTRIKHUNGTRONVANGDONGBOHO-04', 5, 20);
INSERT INTO public.product_variants VALUES (40, 'Nâu Cognac', '180cm x 90cm x 75cm', 27280000.00, 'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80', true, 'Gỗ teak nhập khẩu với lớp phủ chống thấm UV', 31000000.00, 'BOBANGHESANVUONGOTEAKTERRACE-01', 12, 21);
INSERT INTO public.product_variants VALUES (41, 'Nâu Trầm', '180cm x 90cm x 75cm', 29040000.00, 'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80', true, 'Gỗ teak nhập khẩu, phủ lớp dầu bảo vệ mài bóng', 33000000.00, 'BOBANGHESANVUONGOTEAKTERRACE-02', 7, 21);
INSERT INTO public.product_variants VALUES (42, 'Nâu Đen', '180cm x 90cm x 75cm', 31770000.00, 'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80', true, 'Gỗ teak nhập khẩu, phủ lớp sơn chống thấm cao cấp', 36125000.00, 'BOBANGHESANVUONGOTEAKTERRACE-03', 15, 21);
INSERT INTO public.product_variants VALUES (43, 'Xám đậm Skiftebo', '225cm x 151cm x 83cm', 14900000.00, 'https://www.course-api.com/images/store/product-2.jpeg', true, 'Vải Skiftebo Polyester', 16900000.00, 'FRIHETEN-SKIFTEBO-GREY', 6, 38);
INSERT INTO public.product_variants VALUES (44, 'Gỗ keo tự nhiên (160cm)', '160cm x 81cm x 74cm', 13400000.00, 'https://www.course-api.com/images/store/product-3.jpeg', true, 'Gỗ keo Acacia đặc', 14900000.00, 'SKOGSTA-160-ACACIA', 5, 40);
INSERT INTO public.product_variants VALUES (47, 'Khung đen + Mặt tre 160cm', '160cm x 80cm x 60-125cm', 9490000.00, 'https://www.course-api.com/images/store/product-20.jpeg', true, 'Thép Carbon + Gỗ tre', 10900000.00, 'FLEXISPOT-E7-160', 7, 52);
INSERT INTO public.product_variants VALUES (49, 'Xám Anthracite', '228cm x 95cm x 83cm', 16400000.00, 'https://images.unsplash.com/photo-1550254478-ead40cc54513?auto=format&fit=crop&w=800&q=80', true, 'Vải Tibbleby Polyester', 18500000.00, 'KIVIK-3S-ANTHRACITE', 6, 37);
INSERT INTO public.product_variants VALUES (51, 'Khung đen + Mặt tre 140cm', '140cm x 70cm x 60-125cm', 8690000.00, 'https://www.course-api.com/images/store/product-20.jpeg', true, 'Thép Carbon + Gỗ tre', 9900000.00, 'FLEXISPOT-E7-140', 8, 52);
INSERT INTO public.product_variants VALUES (52, 'Xám Anthracite (Góc thư giãn)', '280cm x 163cm x 83cm', 22400000.00, 'https://images.unsplash.com/photo-1550254478-ead40cc54513?auto=format&fit=crop&w=800&q=80', true, 'Vải Tibbleby Polyester', 24900000.00, 'KIVIK-4S-CHAISE', 2, 37);
INSERT INTO public.product_variants VALUES (53, 'Gỗ óc chó + Da đen', '68cm x 82cm x 100cm', 5200000.00, 'https://www.course-api.com/images/store/product-14.jpeg', true, 'Gỗ ép uốn + Da thật', 5850000.00, 'POANG-BROWN-LEATHER', 6, 56);
INSERT INTO public.product_variants VALUES (58, 'Gỗ keo tự nhiên (235cm)', '235cm x 100cm x 74cm', 17800000.00, 'https://www.course-api.com/images/store/product-3.jpeg', true, 'Gỗ keo Acacia đặc', 19500000.00, 'SKOGSTA-235-ACACIA', 5, 40);
INSERT INTO public.product_variants VALUES (61, 'Đen Bomstad', '225cm x 151cm x 83cm', 16500000.00, 'https://www.course-api.com/images/store/product-2.jpeg', true, 'Da tổng hợp Bomstad', 18500000.00, 'FRIHETEN-BOMSTAD-BLACK', 4, 38);
INSERT INTO public.product_variants VALUES (62, 'Khung trắng + Mặt sồi 160cm', '160cm x 80cm x 60-125cm', 9990000.00, 'https://www.course-api.com/images/store/product-20.jpeg', true, 'Thép Carbon + Gỗ sồi', 11500000.00, 'FLEXISPOT-E7-WHITE-OAK', 5, 52);
INSERT INTO public.product_variants VALUES (64, 'Be Tresund', '228cm x 95cm x 83cm', 16400000.00, 'https://images.unsplash.com/photo-1550254478-ead40cc54513?auto=format&fit=crop&w=800&q=80', true, 'Vải Polyester tái chế', 18500000.00, 'KIVIK-3S-BEIGE', 4, 37);
INSERT INTO public.product_variants VALUES (68, 'Gỗ bạch dương + Be', '68cm x 82cm x 100cm', 3490000.00, 'https://www.course-api.com/images/store/product-14.jpeg', true, 'Gỗ ép uốn + Vải Cotton', 3950000.00, 'POANG-BIRCH-BEIGE', 12, 56);
INSERT INTO public.product_variants VALUES (16, 'Kính trà viền nhôm đen', '240cm x 60cm x 240cm', 20500000.00, 'https://images.pexels.com/photos/8135001/pexels-photo-8135001.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'MDF lõi xanh + kính cường lực', 22500000.00, 'LUMINA-SMOKE-GLASS', 4, 8);
INSERT INTO public.product_variants VALUES (17, 'Kính gương + LED', '240cm x 60cm x 240cm', 22300000.00, 'https://images.pexels.com/photos/8135001/pexels-photo-8135001.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'MDF lõi xanh + kính gương', 24500000.00, 'LUMINA-MIRROR', 3, 8);
INSERT INTO public.product_variants VALUES (21, 'Xám Không Gian', '68cm x 68cm x 115-125cm', 5500000.00, 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'Lưới Wintex + chân nhôm', 6500000.00, 'ERGONOMIC-SPACE-GREY', 14, 11);
INSERT INTO public.product_variants VALUES (22, 'Đen than', '68cm x 68cm x 115-125cm', 5500000.00, 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'Lưới Wintex + chân nhôm', 6500000.00, 'ERGONOMIC-BLACK', 8, 11);
INSERT INTO public.product_variants VALUES (23, 'Nâu chocolate', '68cm x 68cm x 115-125cm', 5800000.00, 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'Lưới Wintex + chân nhôm', 6800000.00, 'ERGONOMIC-BROWN', 0, 11);
INSERT INTO public.product_variants VALUES (34, 'Đen mờ', 'Bếp 80cm x Hút mùi 90cm', 21500000.00, 'https://images.pexels.com/photos/7166645/pexels-photo-7166645.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'Kính Vitroceramic', 24900000.00, 'INDUCTION-3-BLACK', 3, 26);
INSERT INTO public.product_variants VALUES (35, 'Bạc mờ', 'Bếp 80cm x Hút mùi 90cm', 22400000.00, 'https://images.pexels.com/photos/7166645/pexels-photo-7166645.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'Kính Vitroceramic', 25900000.00, 'INDUCTION-3-SILVER', 3, 26);
INSERT INTO public.product_variants VALUES (27, 'Trắng vân marble', 'Đường kính 80cm', 3850000.00, 'https://images.pexels.com/photos/19991831/pexels-photo-19991831.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'Đá cẩm thạch + thép', 4400000.00, 'AURORA-MARBLE-80', 16, 29);
INSERT INTO public.product_variants VALUES (28, 'Đen vân marble', 'Đường kính 80cm', 4050000.00, 'https://images.pexels.com/photos/19991831/pexels-photo-19991831.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'Đá cẩm thạch + thép', 4600000.00, 'AURORA-BLACK-80', 9, 29);
INSERT INTO public.product_variants VALUES (29, 'Trắng vân marble (nhỏ)', 'Đường kính 60cm', 3400000.00, 'https://images.pexels.com/photos/19991831/pexels-photo-19991831.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'Đá cẩm thạch + thép', 3900000.00, 'AURORA-MARBLE-60', 7, 29);
INSERT INTO public.product_variants VALUES (46, 'Nâu sồi trầm (180-240cm)', '180-240cm x 90cm x 75cm', 10500000.00, 'https://www.course-api.com/images/store/product-5.jpeg', true, 'Gỗ sồi veneer', 11800000.00, 'EKEDALEN-240-OAK', 6, 39);
INSERT INTO public.product_variants VALUES (48, 'Nâu sồi trầm (120-180cm)', '120-180cm x 80cm x 75cm', 8900000.00, 'https://www.course-api.com/images/store/product-5.jpeg', true, 'Gỗ sồi veneer', 9900000.00, 'EKEDALEN-180-OAK', 8, 39);
INSERT INTO public.product_variants VALUES (54, 'Trắng mờ (180-240cm)', '180-240cm x 90cm x 75cm', 10500000.00, 'https://www.course-api.com/images/store/product-5.jpeg', true, 'Gỗ tần bì sơn trắng', 11800000.00, 'EKEDALEN-240-WHITE', 4, 39);
INSERT INTO public.product_variants VALUES (55, 'Trắng mờ (180x200)', '209cm x 196cm x 100cm', 11500000.00, 'https://images.pexels.com/photos/7587809/pexels-photo-7587809.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'Gỗ công nghiệp sơn Acrylic', 12900000.00, 'MALM-180-WHITE', 7, 43);
INSERT INTO public.product_variants VALUES (67, 'Nâu sồi trắng (160x200)', '209cm x 176cm x 100cm', 10600000.00, 'https://images.pexels.com/photos/7587809/pexels-photo-7587809.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'Veneer gỗ sồi', 11900000.00, 'MALM-160-OAK', 8, 43);
INSERT INTO public.product_variants VALUES (57, 'Xám Bạc (Có gác chân)', '68cm x 65cm x 127cm', 4290000.00, 'https://images.pexels.com/photos/5483245/pexels-photo-5483245.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'Lưới Dragon Mesh + Nhôm', 4790000.00, 'SIHOO-M57-GREY', 12, 50);
INSERT INTO public.product_variants VALUES (59, 'Đen Full Lưới', '68cm x 65cm x 127cm', 3790000.00, 'https://images.pexels.com/photos/5483245/pexels-photo-5483245.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'Lưới Dragon Mesh + Nhôm', 4290000.00, 'SIHOO-M57-BLACK', 16, 50);
INSERT INTO public.product_variants VALUES (60, 'Graphite Xám Than (Size B)', '68cm x 67cm x 104cm', 25900000.00, 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'Lưới Pellicle 8Z', 28900000.00, 'AERON-B-GRAPHITE', 4, 51);
INSERT INTO public.product_variants VALUES (65, 'Mineral Trắng Xám (Size C)', '72cm x 70cm x 109cm', 28500000.00, 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'Lưới Pellicle 8Z', 31500000.00, 'AERON-C-MINERAL', 2, 51);
INSERT INTO public.product_variants VALUES (45, 'Xám + Chân vân sồi', '44cm x 53cm x 87cm', 1590000.00, 'https://images.pexels.com/photos/32562036/pexels-photo-32562036/free-photo-of-minimalist-white-chair-against-neutral-backdrop.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'Vải Polyester + Thép', 1850000.00, 'JONSTRUP-GREY-OAK', 22, 54);
INSERT INTO public.product_variants VALUES (66, 'Da nâu Cognac + Chân đen', '44cm x 53cm x 87cm', 1690000.00, 'https://images.pexels.com/photos/32562036/pexels-photo-32562036/free-photo-of-minimalist-white-chair-against-neutral-backdrop.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'Da PU + Thép sơn đen', 1950000.00, 'JONSTRUP-COGNAC-BLACK', 18, 54);
INSERT INTO public.product_variants VALUES (56, 'Đen Schott Ceran (Châu Âu)', '60.6cm x 52.7cm', 14900000.00, 'https://images.pexels.com/photos/7166645/pexels-photo-7166645.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'Kính Schott Ceran', 16800000.00, 'BOSCH-PID675DC1E-EU', 12, 70);
INSERT INTO public.product_variants VALUES (50, 'Trắng bóng gương (3.6m)', '360cm x 60cm x 235cm', 32900000.00, 'https://images.pexels.com/photos/4030055/pexels-photo-4030055.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'Picomat + Acrylic', 36500000.00, 'PICOMAT-L360-WHITE', 3, 72);
INSERT INTO public.product_variants VALUES (63, 'Xám ấm Greige (4.2m)', '420cm x 60cm x 235cm', 38500000.00, 'https://images.pexels.com/photos/4030055/pexels-photo-4030055.jpeg?auto=compress&cs=tinysrgb&w=800', true, 'Picomat + Acrylic', 42500000.00, 'PICOMAT-L420-GREIGE', 2, 72);


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.products VALUES (5, 'Trắng vân mây + Kính trà', '2026-09-04 19:16:06.815344', 'Bộ bàn trà đôi lồng ghép gồm 1 bàn lớn mặt đá ceramic chống ố chống va đập và 1 bàn nhỏ mặt kính cường lực trà. Chân thép sơn tĩnh điện đen mờ phong cách tối giản.', 'Bàn lớn: D70cm x H45cm; Bàn nhỏ: D50cm x H40cm', 4650000.00, '0.08987,0.01997,0.03994,0.00000,0.03994,0.11983,0.01997,0.00000,0.01997,0.03994,0.01997,0.00000,0.01997,0.06990,0.03994,0.00000,0.00000,0.08987,0.15978,0.16976,0.05992,0.03994,0.21969,0.04993,0.14979,0.08987,0.05992,0.01997,0.10985,0.06990,0.05992,0.15978,0.00000,0.01997,0.11983,0.21969,0.01997,0.06990,0.04993,0.00000,0.01997,0.04993,0.07989,0.04993,0.00000,0.04993,0.05992,0.04993,0.03994,0.09986,0.01997,0.00000,0.00000,0.00000,0.09986,0.00000,0.00000,0.00000,0.00000,0.08987,0.00000,0.11983,0.13980,0.05992,0.00000,0.00000,0.00000,0.09986,0.00000,0.03994,0.00000,0.13980,0.04993,0.00000,0.04993,0.17975,0.04993,0.04993,0.00000,0.04993,0.13980,0.01997,0.15978,0.06990,0.05992,0.01997,0.01997,0.00000,0.06990,0.01997,0.06990,0.06990,0.00000,0.00000,0.01997,0.12982,0.39944,0.06990,0.00000,0.24965,0.01997,0.18973,0.01997,0.06990,0.13980,0.03994,0.00000,0.14979,0.03994,0.11983,0.04993,0.09986,0.04993,0.05992,0.06990,0.01997,0.00000,0.10985,0.00000,0.06990,0.14979,0.00000,0.08987,0.00000,0.04993,0.14979,0.00000,0.13980', 'https://images.pexels.com/photos/19991831/pexels-photo-19991831.jpeg?auto=compress&cs=tinysrgb&w=800,https://images.pexels.com/photos/7607460/pexels-photo-7607460.jpeg?auto=compress&cs=tinysrgb&w=800', true, false, 'Mặt đá phiến ceramic Italy, kính cường lực, chân thép sơn tĩnh điện', 'Bàn Trà Đôi Mặt Đá Ceramic Chống Xước Vân Mây Venus', 5200000.00, 'ban-tra-doi-mat-da-ceramic-venus', 25, 'https://images.pexels.com/photos/19991831/pexels-photo-19991831.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 11:58:56.249192', 28, 2, 60, 45, '/models/coffee-table.glb', 'COFFEE_TABLE', 110);
INSERT INTO public.products VALUES (11, 'Xám Không Gian (Space Grey)', '2026-09-04 19:16:06.833394', 'Giải pháp bảo vệ cột sống và cổ vai gáy cho người làm việc văn phòng 8-12 tiếng mỗi ngày. Tựa lưng 3D điều chỉnh theo độ cong sinh lý của lưng, đệm ngồi trượt ngả lưng 135 độ, lưới Wintex nhập khẩu Hàn Quốc không giãn xệ.', '68cm x 68cm x 115-125cm', 5500000.00, '0.11494,0.10057,0.07902,0.00718,0.02514,0.07184,0.08979,0.06106,0.05028,0.05747,0.06824,0.05388,0.13290,0.12930,0.07543,0.12571,0.11134,0.09339,0.05747,0.03592,0.01437,0.19395,0.03592,0.01437,0.19755,0.02873,0.11494,0.02155,0.07543,0.05028,0.11853,0.06465,0.02873,0.03951,0.26220,0.17959,0.20114,0.06106,0.00718,0.06106,0.00000,0.00000,0.02155,0.08979,0.16881,0.18677,0.12930,0.01796,0.24424,0.00000,0.08620,0.01796,0.08261,0.12571,0.01796,0.00718,0.03951,0.00000,0.03233,0.05028,0.09339,0.01796,0.00000,0.06465,0.02514,0.02155,0.01437,0.07184,0.00000,0.11494,0.04310,0.06824,0.18677,0.04310,0.02514,0.04310,0.03233,0.02514,0.02514,0.04310,0.01437,0.06465,0.11134,0.20114,0.00000,0.02155,0.06106,0.02514,0.04669,0.02155,0.05388,0.09339,0.11494,0.02514,0.06824,0.16163,0.08261,0.13290,0.08620,0.02873,0.05388,0.01796,0.03233,0.05388,0.05028,0.07543,0.01796,0.00000,0.00718,0.08979,0.08620,0.06106,0.03951,0.03233,0.11853,0.02514,0.02514,0.11494,0.00718,0.06106,0.27657,0.00000,0.05028,0.03951,0.10775,0.04310,0.00718,0.04669', 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800', true, true, 'Lưới Wintex Hàn Quốc, chân hợp kim nhôm đúc nguyên khối, Piston Class 4 chứng nhận BIFMA', 'Ghế Công Thái Học Lưới Thoáng Khí Ergonomic Master Chair', 6500000.00, 'ghe-cong-thai-hoc-luoi-ergonomic-master', 22, 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 11:58:56.253192', 21, 5, 65, 115, '/models/office-chair.glb', 'OFFICE_CHAIR', 65);
INSERT INTO public.products VALUES (12, 'Nâu trầm tự nhiên', '2026-09-04 20:04:45.635125', 'Kệ tivi thiết kế thấp hiện đại tối giản với 3 ngăn kéo hít giảm chấn Hafele. Mặt gỗ óc chó vân núi phủ dầu sáp Osmo an toàn sức khỏe.', '180cm x 42cm x 45cm', 11200000.00, '0.00000,0.02411,0.13258,0.00000,0.28926,0.06026,0.08437,0.00000,0.02411,0.04821,0.10847,0.00000,0.08437,0.04821,0.10847,0.06026,0.00000,0.02411,0.02411,0.16874,0.02411,0.02411,0.12053,0.04821,0.13258,0.00000,0.02411,0.08437,0.09642,0.08437,0.04821,0.02411,0.00000,0.04821,0.16874,0.08437,0.02411,0.04821,0.12053,0.00000,0.00000,0.00000,0.12053,0.00000,0.12053,0.14463,0.10847,0.02411,0.07232,0.00000,0.07232,0.06026,0.00000,0.00000,0.00000,0.00000,0.02411,0.00000,0.00000,0.08437,0.02411,0.02411,0.02411,0.07232,0.00000,0.08437,0.00000,0.06026,0.00000,0.02411,0.02411,0.00000,0.08437,0.00000,0.06026,0.00000,0.00000,0.00000,0.00000,0.00000,0.00000,0.12053,0.13258,0.08437,0.20489,0.20489,0.04821,0.02411,0.16874,0.02411,0.24105,0.14463,0.07232,0.06026,0.06026,0.08437,0.19284,0.08437,0.10847,0.06026,0.06026,0.00000,0.02411,0.02411,0.42184,0.13258,0.06026,0.02411,0.02411,0.16874,0.00000,0.04821,0.06026,0.00000,0.02411,0.00000,0.00000,0.02411,0.00000,0.06026,0.12053,0.00000,0.00000,0.00000,0.00000,0.08437,0.00000,0.08437', 'https://images.pexels.com/photos/1714433/pexels-photo-1714433.jpeg?auto=compress&cs=tinysrgb&w=800', true, true, 'Gỗ óc chó Bắc Mỹ nhập khẩu FAS', 'Kệ Tivi Gỗ Óc Chó Tự Nhiên Bắc Mỹ Grand', 12500000.00, 'ke-tivi-go-oc-cho-sony', 15, 'https://images.pexels.com/photos/1714433/pexels-photo-1714433.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-01 22:35:45.503653', NULL, 4, 42, 45, '/models/furniture/cabinet/scene.gltf', 'TV_STAND', 180);
INSERT INTO public.products VALUES (53, 'Trắng + Gỗ sồi sáng', NULL, 'Combo bàn làm việc văn phòng tại gia gồm mặt bàn BEKANT bo góc an toàn 160x80cm kèm lưới đi dây ẩn bên dưới và hộc tủ 5 ngăn ALEX (36x58x70cm) lưu trữ tài liệu, phụ kiện công nghệ gọn gàng.', '160cm x 80cm x 75cm', 7490000.00, '0.02152,0.04305,0.04305,0.02152,0.02152,0.20448,0.11838,0.10762,0.08610,0.02152,0.02152,0.09686,0.07533,0.07533,0.09686,0.09686,0.02152,0.12914,0.21524,0.04305,0.02152,0.06457,0.05381,0.00000,0.24753,0.02152,0.17219,0.04305,0.17219,0.07533,0.05381,0.11838,0.05381,0.10762,0.07533,0.09686,0.09686,0.05381,0.10762,0.00000,0.00000,0.00000,0.04305,0.15067,0.00000,0.10762,0.09686,0.12914,0.04305,0.00000,0.02152,0.00000,0.00000,0.12914,0.02152,0.07533,0.00000,0.00000,0.00000,0.07533,0.15067,0.07533,0.07533,0.09686,0.00000,0.00000,0.05381,0.05381,0.02152,0.04305,0.02152,0.15067,0.09686,0.00000,0.05381,0.02152,0.00000,0.05381,0.05381,0.02152,0.15067,0.02152,0.11838,0.22600,0.10762,0.07533,0.00000,0.00000,0.11838,0.04305,0.06457,0.09686,0.02152,0.00000,0.00000,0.12914,0.26905,0.07533,0.05381,0.07533,0.00000,0.00000,0.07533,0.11838,0.17219,0.04305,0.02152,0.04305,0.02152,0.12914,0.00000,0.05381,0.09686,0.02152,0.02152,0.02152,0.00000,0.02152,0.05381,0.09686,0.10762,0.02152,0.02152,0.17219,0.04305,0.15067,0.09686,0.09686', 'https://www.course-api.com/images/store/product-21.jpeg', true, false, 'Mặt bàn phủ Melamine chống lóa, chân thép sơn tĩnh điện, tủ MDF sơn acrylic', 'Bàn Làm Việc IKEA BEKANT Kèm Hộc Tủ 5 Ngăn ALEX', 8600000.00, 'ban-lam-viec-ikea-bekant-kem-hoc-tu-alex', 18, 'https://www.course-api.com/images/store/product-21.jpeg', '2026-12-29 11:58:56.249192', 41, 5, 70, 75, '/models/desk.glb', 'DESK', 140);
INSERT INTO public.products VALUES (36, 'Nâu sồi', NULL, 'Bàn làm việc gỗ sồi 120cm kết hợp hộp kéo 3 ngăn có khóa bảo mật, phù hợp văn phòng tại nhà. Mặt bàn dày 25mm chịu tải 80kg, chân thép chữ T ổn định. Bề mặt sơn chống xước, dễ lau chùi, giữ màu gỗ tự nhiên lâu dài.', '120cm x 60cm x 75cm', 6900000.00, '0.00000,0.10469,0.01903,0.00000,0.05710,0.04758,0.01903,0.00000,0.01903,0.05710,0.05710,0.00000,0.10469,0.21889,0.03807,0.06662,0.13324,0.13324,0.19986,0.12372,0.05710,0.07614,0.06662,0.00000,0.21889,0.00000,0.05710,0.01903,0.10469,0.06662,0.01903,0.09517,0.13324,0.04758,0.18082,0.09517,0.15227,0.00000,0.09517,0.04758,0.00000,0.00000,0.01903,0.06662,0.00000,0.01903,0.03807,0.03807,0.14275,0.00000,0.05710,0.04758,0.01903,0.00000,0.00000,0.00000,0.01903,0.00000,0.03807,0.11420,0.00000,0.04758,0.00000,0.01903,0.00000,0.11420,0.00000,0.09517,0.00000,0.03807,0.00000,0.09517,0.08565,0.26647,0.09517,0.00000,0.09517,0.01903,0.00000,0.00000,0.03807,0.04758,0.08565,0.13324,0.03807,0.23792,0.00000,0.00000,0.18082,0.13324,0.06662,0.08565,0.01903,0.00000,0.00000,0.11420,0.35213,0.13324,0.00000,0.06662,0.00000,0.03807,0.06662,0.06662,0.22841,0.08565,0.00000,0.08565,0.01903,0.13324,0.01903,0.11420,0.04758,0.08565,0.01903,0.01903,0.04758,0.00000,0.00000,0.06662,0.09517,0.01903,0.00000,0.00000,0.01903,0.06662,0.00000,0.06662', 'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=800&q=80', true, false, 'Mặt gỗ sồi ghép thanh 25mm, khung thép cán nguội, khóa Blum', 'Bàn Làm Việc Gỗ Sồi Hộp Kéo Có Ngăn Kéo Bảo Mật Compact Pro', 7900000.00, 'ban-lam-viec-go-soi-hop-keo-compact-pro', 14, 'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=800&q=80', '2026-12-29 11:58:56.249192', 38, 5, 70, 75, '/models/desk.glb', 'DESK', 140);
INSERT INTO public.products VALUES (23, 'Trắng kem', NULL, 'Giường ngủ cho bé từ 3-10 tuổi làm từ gỗ thông tự nhiên sơn 2 lớp không chứa chất độc, bo tròn cạnh an toàn. Đệm mút 8cm đạt chuẩn an toàn trẻ em với lớp vải cotton thoáng khí, kèm chăn mỏng theo mùa.', '90cm x 190cm (lọt đệm)', 4950000.00, '0.04542,0.08176,0.01817,0.00000,0.08176,0.04542,0.08176,0.00000,0.07268,0.01817,0.03634,0.00000,0.18170,0.06359,0.05451,0.01817,0.00000,0.01817,0.20895,0.01817,0.07268,0.06359,0.04542,0.08176,0.10902,0.00000,0.03634,0.09993,0.16353,0.06359,0.17261,0.03634,0.00000,0.03634,0.14536,0.03634,0.00000,0.00000,0.04542,0.19078,0.00000,0.04542,0.00000,0.01817,0.05451,0.13627,0.03634,0.05451,0.15444,0.15444,0.06359,0.00000,0.00000,0.04542,0.00000,0.00000,0.03634,0.01817,0.01817,0.10902,0.00000,0.00000,0.00000,0.03634,0.00000,0.04542,0.00000,0.17261,0.00000,0.01817,0.16353,0.07268,0.04542,0.00000,0.04542,0.12719,0.12719,0.21804,0.00000,0.06359,0.03634,0.03634,0.09993,0.28163,0.00000,0.01817,0.00000,0.00000,0.28163,0.01817,0.05451,0.12719,0.19987,0.09085,0.04542,0.04542,0.06359,0.06359,0.01817,0.00000,0.00000,0.00000,0.01817,0.00000,0.30889,0.01817,0.00000,0.00000,0.01817,0.10902,0.00000,0.07268,0.04542,0.01817,0.06359,0.00000,0.28163,0.01817,0.00000,0.06359,0.04542,0.04542,0.00000,0.07268,0.00000,0.00000,0.00000,0.06359', 'https://images.pexels.com/photos/5137981/pexels-photo-5137981.jpeg?auto=compress&cs=tinysrgb&w=800', true, true, 'Gỗ thông tự nhiên sơn không chứa chất độc, mút D35, vải cotton', 'Giường Trẻ Em Gỗ Thông Sơn Trắng Kèm Bộ Đệm Cảm Giác An Toàn', 5900000.00, 'giuong-tre-em-go-thong-son-trang-nem-an-toan', 20, 'https://images.pexels.com/photos/5137981/pexels-photo-5137981.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 11:58:56.249192', 32, 9, 200, 110, '/models/bed.glb', 'BED', 180);
INSERT INTO public.products VALUES (28, 'Xám tro + Be', NULL, 'Sofa băng 2 chỗ vải linen dệt thoi thấm hút tốt, thoáng mát vào mùa hè và giữ ấm vừa phải vào mùa đông. Khung gỗ tự nhiên đã qua xử lý chống mối, đệm cao cấp 22cm. Phù hợp phòng khách vừa hoặc làm sofa phòng đọc sách.', '170cm x 85cm x 78cm', 7800000.00, '0.00000,0.17350,0.15422,0.04820,0.09639,0.09639,0.05783,0.08675,0.01928,0.10603,0.11567,0.00000,0.13495,0.04820,0.03856,0.03856,0.01928,0.07711,0.01928,0.15422,0.03856,0.17350,0.04820,0.25061,0.06747,0.00000,0.01928,0.03856,0.05783,0.06747,0.20242,0.00000,0.09639,0.06747,0.10603,0.05783,0.28917,0.00000,0.04820,0.04820,0.06747,0.00000,0.08675,0.04820,0.14459,0.00000,0.03856,0.00000,0.05783,0.06747,0.16386,0.00000,0.09639,0.04820,0.00000,0.00000,0.24098,0.13495,0.03856,0.06747,0.00000,0.06747,0.00000,0.03856,0.00000,0.00000,0.01928,0.06747,0.09639,0.01928,0.00000,0.05783,0.04820,0.06747,0.06747,0.12531,0.00000,0.00000,0.04820,0.00000,0.00000,0.08675,0.10603,0.13495,0.00000,0.03856,0.01928,0.00000,0.13495,0.03856,0.07711,0.13495,0.01928,0.00000,0.00000,0.06747,0.19278,0.06747,0.00000,0.04820,0.00000,0.00000,0.01928,0.08675,0.19278,0.10603,0.07711,0.00000,0.01928,0.13495,0.03856,0.05783,0.09639,0.09639,0.01928,0.04820,0.00000,0.00000,0.00000,0.08675,0.14459,0.00000,0.14459,0.03856,0.00000,0.21206,0.00000,0.11567', 'https://images.pexels.com/photos/6758245/pexels-photo-6758245.jpeg?auto=compress&cs=tinysrgb&w=800', true, false, 'Vải linen Hàn Quốc, khung gỗ tự nhiên, đệm foam 22cm', 'Sofa Băng 2 Chỗ Vải Linen Dệt Nắng Hàn Quốc Minh Long', 8900000.00, 'sofa-bang-2-cho-vai-linen-han-quoc', 18, 'https://images.pexels.com/photos/6758245/pexels-photo-6758245.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 11:58:56.251194', 42, 1, 85, 80, '/models/sofa.glb', 'SOFA', 210);
INSERT INTO public.products VALUES (29, 'Trắng vân marble', NULL, 'Bàn trà tròn mặt đá cẩm thạch nhân tạo vân marble tự nhiên, chân thép sơn đen mờ. Đường kính 80cm vừa phòng khách vừa phòng ngủ. Mặt đá chống xước chống ố, dễ lau chùi, chịu nhiệt đặt nóng trực tiếp.', 'Đường kính 80cm x Cao 42cm', 3850000.00, '0.08602,0.03345,0.08602,0.00000,0.06213,0.04779,0.06691,0.03345,0.00956,0.04301,0.12426,0.00000,0.15771,0.12904,0.01912,0.02390,0.00956,0.07647,0.21984,0.10992,0.07647,0.04779,0.02390,0.03345,0.12904,0.00956,0.05735,0.00956,0.13382,0.06691,0.04779,0.20550,0.07647,0.02390,0.30586,0.12426,0.10036,0.04301,0.02390,0.00000,0.03345,0.00000,0.02867,0.07169,0.02390,0.11948,0.13382,0.00000,0.27241,0.01912,0.09558,0.00000,0.01912,0.00000,0.00956,0.15293,0.00000,0.03345,0.02390,0.03345,0.06691,0.00000,0.03345,0.03823,0.00956,0.00000,0.04779,0.14337,0.00000,0.10514,0.02390,0.08124,0.19594,0.00000,0.02390,0.03345,0.03345,0.00956,0.02390,0.20072,0.04779,0.14337,0.10992,0.16249,0.00956,0.06213,0.00000,0.03345,0.05257,0.00956,0.03823,0.17205,0.00956,0.04779,0.10036,0.05257,0.20072,0.06691,0.10514,0.12426,0.09558,0.00000,0.04301,0.10036,0.09558,0.02867,0.00000,0.07169,0.01912,0.11470,0.00956,0.05257,0.06691,0.09080,0.07647,0.00000,0.00000,0.03823,0.00000,0.04301,0.05735,0.00956,0.00000,0.00000,0.17683,0.19116,0.08124,0.04301', 'https://images.pexels.com/photos/19991831/pexels-photo-19991831.jpeg?auto=compress&cs=tinysrgb&w=800', true, false, 'Mặt đá cẩm thạch nhân tạo 12mm, chân thép sơn tĩnh điện', 'Bàn Trà Tròn Mặt Đá Cẩm Thạch Nhân Tạo Aurora 80cm', 4400000.00, 'ban-tra-tron-mat-da-cam-thach-aurora', 28, 'https://images.pexels.com/photos/19991831/pexels-photo-19991831.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 11:58:56.250193', 26, 2, 60, 45, '/models/coffee-table.glb', 'COFFEE_TABLE', 110);
INSERT INTO public.products VALUES (52, 'Đen mờ + Mặt gỗ tre', NULL, 'Khung bàn nâng hạ 3 tầng cột thép carbon cán nguội siêu vững, tải trọng lên tới 160kg không rung lắc ở độ cao tối đa 125cm. Bảng điều khiển LED cảm ứng ghi nhớ 4 độ cao, khóa trẻ em và cảm biến chống va chạm tự động dừng.', '160cm x 80cm x Cao 60-125cm', 9490000.00, '0.06399,0.07199,0.01600,0.02000,0.11198,0.02799,0.02799,0.02799,0.03599,0.03599,0.06799,0.17597,0.13597,0.16397,0.09998,0.03999,0.06399,0.01600,0.02400,0.19596,0.03199,0.07998,0.02799,0.05999,0.02799,0.01600,0.08798,0.04399,0.07998,0.03599,0.03999,0.15597,0.03599,0.00800,0.20796,0.00800,0.04799,0.00000,0.00800,0.18396,0.02799,0.03599,0.04799,0.27995,0.04799,0.16797,0.11998,0.00000,0.19996,0.02799,0.08398,0.09198,0.07998,0.02000,0.03999,0.02000,0.09598,0.00000,0.03599,0.02799,0.03999,0.02799,0.00800,0.07199,0.01600,0.04799,0.00800,0.07599,0.00000,0.07599,0.00000,0.08798,0.16397,0.03599,0.02000,0.08398,0.02400,0.02799,0.00000,0.08398,0.03599,0.15197,0.06799,0.13197,0.07199,0.13597,0.03599,0.06399,0.02799,0.06399,0.03999,0.11598,0.03599,0.00800,0.02000,0.09598,0.23995,0.02799,0.06799,0.05599,0.07998,0.00800,0.05599,0.04399,0.14797,0.05599,0.03999,0.06399,0.02799,0.11198,0.15997,0.03999,0.01600,0.21196,0.07599,0.00000,0.04799,0.07199,0.00000,0.02000,0.27595,0.08798,0.00800,0.03599,0.13997,0.02799,0.03199,0.03599', 'https://www.course-api.com/images/store/product-20.jpeg', true, true, 'Khung thép carbon SPCC, động cơ kép Dual Motor, mặt bàn gỗ tre/sồi 25mm', 'Bàn Nâng Hạ Điện Tử FlexiSpot E7 Khung Thép 3 Cấp Dual-Motor', 10900000.00, 'ban-nang-ha-dien-tu-flexispot-e7-dual-motor', 15, 'https://www.course-api.com/images/store/product-20.jpeg', '2026-12-29 10:59:42.502768', 46, 5, 80, 125, '/models/furniture/office_desk/scene.gltf', 'DESK', 160);
INSERT INTO public.products VALUES (34, 'Gỗ + Đen', NULL, 'Kệ sách 5 tầng kết hợp gỗ sồi tự nhiên và khung sắt đen sơn tĩnh điện, phong cách công nghiệp hiện đại. Đợt gỗ dày 4cm chịu tải 40kg mỗi tầng, có chống lật phía sau. Kết hợp kho sách và không gian trưng bày đồ trang trí.', '120cm x 38cm x 190cm', 5400000.00, '0.05397,0.03598,0.03598,0.00000,0.08995,0.06297,0.15292,0.06297,0.03598,0.01799,0.01799,0.06297,0.03598,0.33282,0.03598,0.08995,0.04498,0.03598,0.12593,0.05397,0.03598,0.00000,0.04498,0.00000,0.00000,0.03598,0.09895,0.01799,0.12593,0.10794,0.08096,0.14392,0.00000,0.05397,0.12593,0.08995,0.01799,0.06297,0.04498,0.04498,0.01799,0.06297,0.03598,0.06297,0.06297,0.00000,0.08096,0.01799,0.09895,0.00000,0.08096,0.13493,0.01799,0.08995,0.00000,0.01799,0.01799,0.00000,0.00000,0.10794,0.00000,0.01799,0.01799,0.03598,0.00000,0.04498,0.00000,0.08995,0.00000,0.03598,0.00000,0.05397,0.04498,0.25186,0.04498,0.00000,0.00000,0.00000,0.00000,0.08096,0.00000,0.08995,0.13493,0.06297,0.01799,0.08995,0.01799,0.03598,0.15292,0.06297,0.39579,0.17091,0.01799,0.00000,0.00000,0.06297,0.06297,0.06297,0.01799,0.17091,0.00000,0.01799,0.17091,0.01799,0.31483,0.03598,0.04498,0.04498,0.01799,0.17091,0.03598,0.18890,0.04498,0.09895,0.01799,0.00000,0.00000,0.00000,0.00000,0.06297,0.08995,0.01799,0.01799,0.00000,0.04498,0.00000,0.08995,0.06297', 'https://images.unsplash.com/photo-1543248939-4296e1fea89b?auto=format&fit=crop&w=800&q=80', true, false, 'Gỗ sồi tự nhiên, thép sơn tĩnh điện, chống lật', 'Kệ Sách Gỗ Sồi Kết Hợp Kim Loại Đen 5 Tầng Library Mix', 6500000.00, 'ke-sach-go-soi-kim-loai-den-library-mix', 16, 'https://images.unsplash.com/photo-1543248939-4296e1fea89b?auto=format&fit=crop&w=800&q=80', '2026-12-29 11:58:56.252191', 42, 4, 35, 185, '/models/shelf.glb', 'BOOKSHELF', 110);
INSERT INTO public.products VALUES (39, 'Nâu sồi trầm', NULL, 'Bàn ăn thông minh có lá mở rộng giấu gọn dưới mặt bàn, dễ dàng kéo dài từ 120cm thành 180cm hoặc 240cm chỉ bởi một người. Chân bàn luôn dịch chuyển ra góc khi kéo dài để không vướng chân người ngồi. Mặt bàn phủ veneer gỗ tần bì/sồi sơn bóng mờ.', '180-240cm x 90cm x 75cm', 10500000.00, '0.00784,0.07843,0.02353,0.02745,0.04314,0.02745,0.05882,0.03529,0.03529,0.01569,0.02353,0.03921,0.23921,0.25097,0.06274,0.08627,0.05098,0.02353,0.09804,0.05098,0.07843,0.06666,0.09804,0.00000,0.03529,0.00000,0.13333,0.00784,0.07059,0.03529,0.06274,0.07451,0.03529,0.07059,0.35685,0.04706,0.01961,0.00000,0.03921,0.01961,0.01961,0.01961,0.07451,0.04706,0.05098,0.25489,0.19999,0.12156,0.22352,0.01961,0.05098,0.00000,0.09804,0.06666,0.13333,0.01961,0.05490,0.01961,0.03529,0.06666,0.03529,0.00000,0.01961,0.04706,0.00784,0.14117,0.00000,0.03921,0.05882,0.10588,0.01961,0.05098,0.24705,0.02745,0.03529,0.03137,0.02745,0.04706,0.01961,0.02353,0.00000,0.03137,0.10588,0.15686,0.02353,0.19215,0.01569,0.03529,0.04706,0.02745,0.02353,0.09411,0.09019,0.02353,0.00000,0.12941,0.13725,0.03529,0.02745,0.06666,0.05882,0.00784,0.07451,0.08235,0.20784,0.12941,0.00784,0.08627,0.00784,0.05490,0.01961,0.00784,0.00000,0.02745,0.05490,0.00000,0.05490,0.02353,0.04314,0.01961,0.18431,0.01569,0.00000,0.05098,0.13725,0.07451,0.03921,0.08627', 'https://www.course-api.com/images/store/product-5.jpeg,https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80', true, true, 'Chân gỗ sồi/bạch dương đặc, mặt bàn veneer gỗ sồi phủ sơn acrylic bảo vệ', 'Bàn Ăn Kéo Dài Gỗ Sồi Tự Nhiên IKEA EKEDALEN 4-8 Chỗ', 11800000.00, 'ban-an-keo-dai-go-soi-ikea-ekedalen', 14, 'https://www.course-api.com/images/store/product-5.jpeg', '2026-12-29 11:58:56.250193', 58, 2, 90, 76, '/models/table.glb', 'DINING_TABLE', 180);
INSERT INTO public.products VALUES (13, 'Xám trắng họa tiết hình học', '2026-09-04 20:04:45.657204', 'Thảm dệt sợi Polyester mật độ cao êm ái chống bám bụi và chống trượt tuyệt đối. Họa tiết hình học Scandi tối giản.', '240cm x 160cm x 1.5cm', 2950000.00, '0.00000,0.16167,0.02310,0.00000,0.10393,0.05774,0.02310,0.00000,0.02310,0.02310,0.04619,0.05774,0.04619,0.20786,0.12703,0.00000,0.06929,0.04619,0.00000,0.10393,0.11548,0.02310,0.05774,0.05774,0.08083,0.05774,0.11548,0.02310,0.08083,0.08083,0.00000,0.04619,0.17322,0.06929,0.08083,0.04619,0.20786,0.00000,0.17322,0.00000,0.05774,0.00000,0.06929,0.02310,0.00000,0.00000,0.12703,0.00000,0.10393,0.00000,0.02310,0.00000,0.05774,0.00000,0.00000,0.04619,0.04619,0.00000,0.24250,0.19631,0.12703,0.00000,0.08083,0.06929,0.00000,0.08083,0.00000,0.05774,0.00000,0.02310,0.00000,0.12703,0.08083,0.08083,0.05774,0.10393,0.13857,0.02310,0.02310,0.00000,0.02310,0.18476,0.00000,0.10393,0.04619,0.08083,0.04619,0.02310,0.15012,0.02310,0.06929,0.08083,0.05774,0.05774,0.00000,0.08083,0.24250,0.10393,0.08083,0.21941,0.17322,0.00000,0.02310,0.10393,0.13857,0.06929,0.02310,0.00000,0.02310,0.18476,0.00000,0.00000,0.00000,0.00000,0.08083,0.02310,0.08083,0.02310,0.16167,0.08083,0.13857,0.00000,0.00000,0.11548,0.08083,0.00000,0.02310,0.19631', NULL, true, true, 'Sợi nỉ tổng hợp kháng khuẩn, đế cao su TPR chống trượt', 'Thảm Trải Sàn Nỉ Lông Ngắn Họa Tiết Bắc Âu Nordic', 3500000.00, 'tham-sofa-scandinavian-nordic', 25, 'https://images.unsplash.com/photo-1600121848594-d8644e57abab?auto=format&fit=crop&w=800&q=80', '2026-12-01 22:35:45.537585', NULL, 1, 160, 2, '/models/rug.glb', 'RUG', 240);
INSERT INTO public.products VALUES (43, 'Nâu sồi trắng', NULL, 'Giường ngủ biểu tượng phong cách tối giản với 4 ngăn kéo gầm giường cỡ lớn gắn bánh xe trượt êm. Thanh đỡ giữa bằng thép mạ kẽm SKORVA chịu tải cao, thành giường điều chỉnh độ cao phù hợp nhiều độ dày nệm từ 15cm đến 30cm.', '209cm x 176cm x 100cm (Nệm 160x200cm)', 10600000.00, '0.03119,0.02079,0.03119,0.06237,0.05718,0.04678,0.07797,0.02599,0.02079,0.02079,0.06757,0.10396,0.12995,0.18712,0.11955,0.10916,0.03119,0.03119,0.05718,0.06237,0.14554,0.11435,0.08317,0.04678,0.00000,0.01040,0.06237,0.08836,0.12475,0.06757,0.02599,0.14034,0.05198,0.00000,0.27029,0.04158,0.04678,0.05198,0.03639,0.00000,0.01040,0.02079,0.01040,0.09356,0.00000,0.12995,0.11435,0.00000,0.21311,0.00000,0.17153,0.00000,0.02599,0.01040,0.08317,0.09876,0.08836,0.02599,0.05198,0.06757,0.03639,0.00000,0.03639,0.06237,0.01040,0.01040,0.00000,0.12995,0.00000,0.10916,0.00000,0.05718,0.16114,0.04678,0.07797,0.17673,0.01040,0.02079,0.01040,0.02079,0.03119,0.10916,0.05198,0.28069,0.05718,0.09356,0.02079,0.03639,0.04678,0.04158,0.07797,0.15594,0.15594,0.00000,0.02599,0.09356,0.07277,0.03639,0.01040,0.10396,0.09876,0.07797,0.05718,0.07797,0.18712,0.11955,0.13515,0.00000,0.01040,0.14554,0.07797,0.01040,0.07797,0.08836,0.07797,0.02079,0.05198,0.08836,0.00000,0.05718,0.27029,0.03119,0.03119,0.02599,0.10396,0.07277,0.05198,0.05718', 'https://images.pexels.com/photos/7587809/pexels-photo-7587809.jpeg?auto=compress&cs=tinysrgb&w=800', true, true, 'Gỗ ép phủ veneer gỗ sồi/sơn acrylic trắng, thanh đỡ thép mạ kẽm SKORVA', 'Giường Ngủ Tối Giản Có Hộc Kéo Lưu Trữ IKEA MALM 160x200', 11900000.00, 'giuong-ngu-toi-gian-co-hoc-keo-ikea-malm', 15, 'https://images.pexels.com/photos/7587809/pexels-photo-7587809.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 11:58:56.249192', 68, 3, 200, 110, '/models/bed.glb', 'BED', 180);
INSERT INTO public.products VALUES (46, 'Nâu đỏ anh đào', NULL, 'Tab đầu giường làm từ gỗ anh đào châu Phi sắc nâu đỏ ấm áp, hoàn thiện sơn bóng nhẹ bảo vệ vân gỗ. Hai ngăn kéo ray bi giảm chấn đóng mở nhẹ nhàng không gây tiếng động ban đêm, kích thước gọn vừa vặn cạnh giường.', '52cm x 42cm x 56cm', 3990000.00, '0.00000,0.03669,0.10091,0.00000,0.16512,0.04587,0.06421,0.01835,0.01835,0.03669,0.01835,0.09174,0.05504,0.00000,0.16512,0.00000,0.16512,0.01835,0.27521,0.05504,0.09174,0.20182,0.04587,0.00000,0.23851,0.04587,0.06421,0.01835,0.17430,0.08256,0.00000,0.01835,0.08256,0.00000,0.23851,0.00000,0.00000,0.01835,0.09174,0.00000,0.00000,0.00000,0.12843,0.00000,0.04587,0.04587,0.03669,0.04587,0.03669,0.00000,0.06421,0.00000,0.00000,0.00000,0.00000,0.01835,0.00000,0.01835,0.01835,0.11008,0.00000,0.00000,0.00000,0.05504,0.01835,0.01835,0.00000,0.24769,0.01835,0.03669,0.11008,0.09174,0.08256,0.11008,0.04587,0.13760,0.04587,0.00000,0.00000,0.00000,0.03669,0.12843,0.20182,0.13760,0.03669,0.20182,0.00000,0.00000,0.11008,0.06421,0.08256,0.08256,0.19264,0.08256,0.06421,0.12843,0.11008,0.06421,0.01835,0.01835,0.00000,0.01835,0.03669,0.06421,0.31190,0.01835,0.00000,0.12843,0.08256,0.12843,0.06421,0.06421,0.00000,0.08256,0.01835,0.00000,0.04587,0.01835,0.00000,0.04587,0.09174,0.06421,0.00000,0.00000,0.00000,0.00000,0.00000,0.06421', 'https://images.pexels.com/photos/6580401/pexels-photo-6580401.jpeg?auto=compress&cs=tinysrgb&w=800', true, false, 'Gỗ anh đào tự nhiên kết hợp veneer cao cấp, ray trượt giảm chấn thép', 'Tủ Đầu Giường Gỗ Anh Đào African Cherry 2 Ngăn Kéo', 4650000.00, 'tu-dau-giuong-go-anh-dao-african-cherry', 22, 'https://images.pexels.com/photos/6580401/pexels-photo-6580401.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 11:58:56.253192', 18, 3, 200, 110, '/models/bed.glb', 'BED', 180);
INSERT INTO public.products VALUES (64, 'Nâu sáng Acacia', NULL, 'Bộ bàn ăn ngoài trời kích thước rộng 200x75cm dành cho sân vườn, hiên nhà hoặc khu tiệc BBQ gia đình. Thiết kế khe thoát nước giữa các thanh gỗ mặt bàn giúp bề mặt nhanh khô sau mưa và dễ vệ sinh.', '200cm x 75cm x 74cm', 13200000.00, '0.00000,0.08767,0.03897,0.01948,0.14612,0.04871,0.00000,0.11690,0.03897,0.07793,0.01948,0.00000,0.00000,0.04871,0.10716,0.04871,0.05845,0.03897,0.04871,0.01948,0.09741,0.13638,0.06819,0.00000,0.00000,0.00000,0.05845,0.03897,0.06819,0.06819,0.06819,0.00000,0.11690,0.00000,0.13638,0.00000,0.00000,0.00000,0.01948,0.04871,0.06819,0.00000,0.01948,0.00000,0.00000,0.11690,0.08767,0.04871,0.14612,0.14612,0.28250,0.00000,0.03897,0.01948,0.09741,0.00000,0.06819,0.06819,0.03897,0.08767,0.00000,0.00000,0.04871,0.08767,0.00000,0.05845,0.01948,0.14612,0.01948,0.09741,0.00000,0.05845,0.16560,0.00000,0.04871,0.01948,0.05845,0.09741,0.00000,0.00000,0.01948,0.03897,0.01948,0.15586,0.00000,0.15586,0.12664,0.05845,0.20457,0.01948,0.06819,0.17535,0.01948,0.04871,0.08767,0.08767,0.36043,0.11690,0.05845,0.12664,0.04871,0.00000,0.01948,0.20457,0.18509,0.06819,0.04871,0.11690,0.01948,0.17535,0.09741,0.01948,0.00000,0.00000,0.01948,0.00000,0.01948,0.01948,0.00000,0.14612,0.11690,0.05845,0.11690,0.01948,0.00000,0.09741,0.14612,0.08767', 'https://images.pexels.com/photos/12715508/pexels-photo-12715508.jpeg?auto=compress&cs=tinysrgb&w=800', true, true, 'Gỗ keo nguyên khối tẩm sấy xử lý chống thấm ngoài trời chuẩn Bắc Âu', 'Bộ Bàn Ăn Sân Vườn Gỗ Keo 6 Chỗ IKEA NÄMMARÖ 200cm', 14900000.00, 'bo-ban-an-san-vuon-go-keo-ikea-nammaro', 9, 'https://images.pexels.com/photos/12715508/pexels-photo-12715508.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 11:58:56.252191', 48, 8, 90, 76, '/models/table.glb', 'DINING_TABLE', 180);
INSERT INTO public.products VALUES (6, 'Xám khói thanh lịch', '2026-09-04 19:16:06.817865', 'Chiếc giường mang lại giấc ngủ thư thái tựa khách sạn 5 sao. Đầu giường bọc đệm êm ái dày 15cm tạo điểm tựa thoải mái khi đọc sách hoặc xem tivi. Giát giường khung thép chịu tải trọng trên 500kg.', '180cm x 200cm (Kích thước lọt đệm)', 17900000.00, '0.08214,0.09447,0.02464,0.00000,0.06572,0.04107,0.04929,0.00000,0.00821,0.04518,0.03286,0.00000,0.16840,0.01643,0.14786,0.00821,0.05339,0.03697,0.02464,0.11911,0.13554,0.11500,0.07804,0.00000,0.05750,0.00000,0.12322,0.03697,0.16840,0.03697,0.15607,0.09036,0.00821,0.04518,0.20536,0.00000,0.19715,0.04107,0.00000,0.04929,0.02054,0.00000,0.00821,0.05750,0.02875,0.18483,0.12322,0.06161,0.23822,0.04107,0.12732,0.02875,0.00000,0.06161,0.12732,0.02054,0.10679,0.02054,0.03697,0.15197,0.00000,0.03697,0.00000,0.08625,0.02464,0.00000,0.05339,0.13965,0.00000,0.11500,0.02054,0.13143,0.19715,0.02875,0.02054,0.11911,0.02054,0.04929,0.00000,0.00000,0.00821,0.25876,0.13554,0.27108,0.00000,0.07393,0.00821,0.04518,0.05750,0.00821,0.04518,0.11500,0.14375,0.00821,0.02054,0.06161,0.09447,0.06572,0.02054,0.06161,0.06161,0.00000,0.03697,0.02875,0.16429,0.08625,0.00000,0.08214,0.02875,0.13554,0.05339,0.03697,0.02054,0.13965,0.05750,0.02054,0.11090,0.03286,0.00000,0.09036,0.11090,0.04518,0.03697,0.03286,0.15197,0.02054,0.00821,0.04518', 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80', true, true, 'Vải nỉ Bỉ cao cấp, khung gỗ thông tự nhiên kết hợp thép cường lực', 'Giường Ngủ Bọc Nệm Nỉ Phong Cách Ý Luxury Grand', 19800000.00, 'giuong-ngu-boc-nem-ni-luxury-grand', 10, 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80', '2026-12-29 11:58:56.249192', 75, 3, 200, 110, '/models/bed.glb', 'BED', 180);
INSERT INTO public.products VALUES (44, 'Trắng ngà hoàng gia', NULL, 'Thiết kế đầu giường chần nút quả trám sang trọng mang phong cách biệt thự Ý. Khung gỗ tự nhiên gia công tỉ mỉ, lớp nhung tuyết mềm mịn chống bám bụi, mang lại điểm nhấn quý phái cho phòng ngủ Master.', '215cm x 195cm x 125cm (Nệm 180x200cm)', 34900000.00, '0.09267,0.16681,0.05560,0.00000,0.03707,0.04634,0.01853,0.06487,0.01853,0.01853,0.01853,0.00000,0.04634,0.10194,0.10194,0.01853,0.08340,0.01853,0.06487,0.01853,0.18534,0.09267,0.08340,0.00000,0.10194,0.04634,0.08340,0.01853,0.18534,0.06487,0.12974,0.01853,0.04634,0.10194,0.06487,0.03707,0.01853,0.04634,0.00000,0.00000,0.00000,0.01853,0.11121,0.04634,0.00000,0.00000,0.10194,0.00000,0.05560,0.00000,0.12047,0.00000,0.01853,0.00000,0.12974,0.04634,0.03707,0.00000,0.01853,0.06487,0.00000,0.06487,0.00000,0.12047,0.04634,0.06487,0.00000,0.16681,0.01853,0.03707,0.00000,0.13901,0.11121,0.00000,0.06487,0.15754,0.00000,0.15754,0.00000,0.11121,0.00000,0.14828,0.25021,0.12047,0.00000,0.19461,0.01853,0.00000,0.14828,0.06487,0.17608,0.06487,0.21315,0.01853,0.00000,0.15754,0.12974,0.08340,0.00000,0.06487,0.04634,0.00000,0.01853,0.06487,0.32435,0.05560,0.01853,0.00000,0.01853,0.15754,0.12974,0.01853,0.09267,0.09267,0.01853,0.04634,0.00000,0.06487,0.11121,0.08340,0.17608,0.11121,0.01853,0.00000,0.01853,0.00000,0.01853,0.08340', 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80', true, true, 'Khung gỗ dẻ gai châu Âu, vải nhung Ý cao cấp, chân gỗ sơn mạ đồng', 'Giường Ngủ Tân Cổ Điển Bọc Nhung Ý Annibale Colombo Luxury', 38900000.00, 'giuong-ngu-tan-co-dien-annibale-colombo', 5, 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80', '2026-12-29 11:58:56.249192', 98, 3, 200, 110, '/models/bed.glb', 'BED', 180);
INSERT INTO public.products VALUES (70, 'Đen kính vát viền bạc', NULL, 'Bếp từ cao cấp nhập khẩu Tây Ban Nha thuộc dòng Bosch Series 8 với 3 vùng nấu gồm 1 vùng siêu lớn Maxx 32cm. Mặt kính Schott Ceran vát cạnh bo viền nhôm chống va đập, cảm biến chiên xào 5 cấp độ PerfectFry và gia nhiệt nhanh PowerBoost.', '60.6cm x 52.7cm x 5.1cm (Khoét đá 56x49cm)', 14900000.00, '0.04916,0.08194,0.04370,0.02731,0.11471,0.07648,0.02731,0.02731,0.02185,0.12564,0.01093,0.03824,0.13110,0.21304,0.06555,0.03278,0.06555,0.01093,0.06555,0.04370,0.07101,0.10379,0.03824,0.01093,0.31683,0.00000,0.00000,0.03278,0.16388,0.06009,0.00000,0.06555,0.02185,0.04916,0.23489,0.00000,0.06009,0.03824,0.09286,0.00000,0.00000,0.07648,0.10379,0.05463,0.07648,0.16934,0.07648,0.13110,0.18026,0.08740,0.04370,0.06555,0.03278,0.05463,0.00000,0.00000,0.15841,0.02731,0.04916,0.03824,0.00000,0.00000,0.03278,0.08194,0.02185,0.02731,0.01093,0.06555,0.02731,0.07648,0.06555,0.04916,0.10379,0.02185,0.02731,0.07101,0.01093,0.17480,0.00000,0.08740,0.14203,0.09286,0.16388,0.08740,0.06555,0.02185,0.00000,0.04370,0.09286,0.04370,0.00000,0.09833,0.06009,0.08740,0.07648,0.02731,0.22396,0.11471,0.00000,0.12564,0.08740,0.00000,0.04916,0.10925,0.08740,0.21304,0.00000,0.03824,0.06555,0.07648,0.07101,0.02185,0.02731,0.07648,0.13110,0.03824,0.07648,0.14203,0.05463,0.06009,0.13110,0.04916,0.02731,0.04370,0.05463,0.18573,0.03278,0.09286', 'https://images.pexels.com/photos/7166645/pexels-photo-7166645.jpeg?auto=compress&cs=tinysrgb&w=800', true, true, 'Mặt kính Schott Ceran Đức chịu nhiệt 750°C, bo viền nhôm ComfortProfil', 'Bếp Từ 3 Vùng Nấu Bosch PID675DC1E Series 8 Kính Schott Ceran', 16800000.00, 'bep-tu-3-vung-nau-bosch-pid675dc1e-series-8', 12, 'https://images.pexels.com/photos/7166645/pexels-photo-7166645.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 10:59:42.502768', 14.2, 10, 52.7, 5.1, NULL, NULL, 60.6);
INSERT INTO public.products VALUES (71, 'Đen kính + Inox', NULL, 'Máy hút mùi áp tường kính nghiêng sang trọng chuẩn Đức thương hiệu Häfele, công suất hút 900m3/h với động cơ tuabin đôi độ ồn thấp dưới 60dB. Lưới lọc mỡ 5 lớp bằng nhôm tháo rời rửa máy rửa bát được.', '90cm x 42cm x 50cm', 9850000.00, '0.01921,0.03843,0.05764,0.00000,0.14410,0.04803,0.01921,0.26899,0.06725,0.10568,0.01921,0.04803,0.01921,0.29782,0.05764,0.10568,0.00000,0.01921,0.00000,0.05764,0.14410,0.15371,0.08646,0.01921,0.24017,0.01921,0.05764,0.01921,0.03843,0.06725,0.03843,0.09607,0.04803,0.09607,0.16332,0.09607,0.09607,0.06725,0.09607,0.01921,0.05764,0.04803,0.00000,0.16332,0.03843,0.01921,0.05764,0.04803,0.05764,0.00000,0.01921,0.00000,0.01921,0.04803,0.04803,0.00000,0.04803,0.04803,0.01921,0.06725,0.01921,0.01921,0.06725,0.05764,0.15371,0.29782,0.00000,0.06725,0.00000,0.01921,0.01921,0.09607,0.04803,0.00000,0.04803,0.00000,0.06725,0.11528,0.00000,0.10568,0.07686,0.00000,0.05764,0.10568,0.00000,0.01921,0.01921,0.01921,0.08646,0.03843,0.05764,0.11528,0.00000,0.04803,0.08646,0.09607,0.12489,0.06725,0.03843,0.11528,0.04803,0.22096,0.01921,0.00000,0.20175,0.01921,0.03843,0.00000,0.01921,0.21135,0.06725,0.06725,0.01921,0.06725,0.08646,0.00000,0.01921,0.05764,0.06725,0.04803,0.14410,0.06725,0.11528,0.00000,0.00000,0.00000,0.17293,0.06725', 'https://images.pexels.com/photos/8146322/pexels-photo-8146322.jpeg?auto=compress&cs=tinysrgb&w=800', true, false, 'Thân thép không gỉ + kính cường lực đen bóng, bộ lọc than hoạt tính', 'Máy Hút Mùi Kính Nghiêng Cảm Ứng Häfele 90cm HH-WI90B', 11400000.00, 'may-hut-mui-kinh-nghieng-hafele-90cm', 10, 'https://images.pexels.com/photos/8146322/pexels-photo-8146322.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 10:59:42.502768', 18.5, 10, 42, 50, NULL, NULL, 90);
INSERT INTO public.products VALUES (21, 'Nâu teak tự nhiên', NULL, 'Bộ bàn ghế sân vườn gỗ teak 6 chỗ Terrace là biểu tượng của sự tinh tế và bền vững. Được chế tác từ gỗ teak tự nhiên nhập khẩu, mỗi mảng gỗ đều được xử lý dầu bảo vệ chống nứt, mốc, giữ màu sắc tự nhiên qua từng mùa. Đệm ngồi dày 8cm, bọc vải outdoor chống UV và nước, mang lại sự thoải mái khi tiếp khách dưới trời nắng hay mưa. Kích thước 180cm x 90cm cho bàn và 55cm x 55cm cho ghế tạo nên không gian ăn uống rộng rãi, phù hợp với các buổi tiệc gia đình hay gặp gỡ bạn bè. Màu nâu teak tinh khôi, kết hợp với thiết kế đơn giản nhưng sang trọng, làm nổi bật vẻ đẹp tự nhiên của sân vườn. Với chất liệu gỗ teak, bộ bàn ghế không chỉ là món đồ nội thất mà còn là món đầu tư lâu dài, giá trị thời gian tăng lên theo tuổi thọ. Bạn sẽ cảm nhận được sự ấm áp, sang trọng trong từng khoảnh khắc thư giãn ngoài trời.', 'Bàn: 180cm x 90cm x 75cm; Ghế: 55cm x 55cm x 82cm', 25900000.00, '0.00892,0.08469,0.04235,0.02897,0.12481,0.03343,0.00892,0.12036,0.03566,0.05126,0.15156,0.08247,0.14264,0.11144,0.05126,0.10030,0.18276,0.04012,0.04680,0.10921,0.11813,0.13819,0.08024,0.06909,0.07355,0.02229,0.09584,0.04680,0.10698,0.02006,0.14041,0.03120,0.13596,0.08247,0.23402,0.01337,0.15824,0.03343,0.00000,0.05349,0.00000,0.00892,0.06241,0.02675,0.06909,0.21174,0.07801,0.07132,0.09584,0.05126,0.15602,0.01114,0.02452,0.00000,0.06464,0.04458,0.06018,0.00892,0.02006,0.03120,0.00446,0.03566,0.01114,0.11144,0.00892,0.07132,0.03343,0.09807,0.01337,0.10030,0.04903,0.07801,0.18276,0.04458,0.03789,0.03789,0.01783,0.14933,0.03566,0.10921,0.04012,0.07355,0.10475,0.12036,0.01560,0.06464,0.07801,0.03343,0.17608,0.02675,0.08469,0.22288,0.03566,0.02897,0.02229,0.09138,0.11367,0.07801,0.03789,0.12258,0.06686,0.02006,0.03566,0.05126,0.25854,0.13150,0.00000,0.02675,0.03120,0.11590,0.04235,0.05795,0.02897,0.07355,0.03566,0.05349,0.03566,0.02452,0.01114,0.05349,0.21174,0.01337,0.03120,0.08469,0.07132,0.10475,0.04458,0.11144', 'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80', true, true, 'Gỗ teak tự nhiên nhập khẩu, đệm vải outdoor chống UV và nước', 'Bộ Bàn Ghế Sân Vườn Gỗ Teak Chịu Thời Tiết 6 Chỗ Terrace', 28900000.00, 'bo-ban-ghe-san-vuon-go-teak-terrace', 6, 'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80', '2026-12-02 01:36:42.682094', 120, 8, 90, 75, '/models/furniture/outdoor_set/scene.gltf', 'DINING_TABLE', 180);
INSERT INTO public.products VALUES (45, 'Trắng sơn mờ', NULL, 'Làm từ 100% gỗ thông tự nhiên nguyên khối từ rừng trồng bền vững FSC, sơn phủ lacquer mờ giữ trọn cảm giác mộc mạc. Vạt giường nan gỗ bạch dương đàn hồi giúp lưu thông không khí dưới nệm và hỗ trợ cột sống khi ngủ.', '211cm x 194cm x 120cm (Nệm 180x200cm)', 12200000.00, '0.05401,0.09901,0.03601,0.01800,0.16202,0.04501,0.03601,0.04501,0.08101,0.01800,0.01800,0.08101,0.08101,0.00000,0.05401,0.05401,0.01800,0.08101,0.14402,0.01800,0.18903,0.12602,0.12602,0.00000,0.06301,0.00000,0.03601,0.14402,0.12602,0.06301,0.01800,0.01800,0.00000,0.04501,0.10802,0.01800,0.00000,0.01800,0.00000,0.00000,0.01800,0.10802,0.00000,0.04501,0.12602,0.06301,0.05401,0.01800,0.07201,0.09901,0.15302,0.00000,0.04501,0.00000,0.16202,0.09001,0.04501,0.00000,0.00000,0.06301,0.09001,0.00000,0.04501,0.08101,0.00000,0.05401,0.03601,0.13502,0.01800,0.01800,0.01800,0.10802,0.04501,0.00000,0.04501,0.23403,0.08101,0.06301,0.00000,0.08101,0.00000,0.12602,0.11702,0.21603,0.04501,0.01800,0.00000,0.00000,0.10802,0.06301,0.01800,0.08101,0.21603,0.04501,0.00000,0.08101,0.06301,0.06301,0.05401,0.01800,0.10802,0.01800,0.01800,0.06301,0.44107,0.09901,0.03601,0.00000,0.01800,0.10802,0.09901,0.01800,0.01800,0.01800,0.01800,0.00000,0.22503,0.00000,0.04501,0.13502,0.09001,0.00000,0.09001,0.07201,0.00000,0.10802,0.05401,0.08101', 'https://www.course-api.com/images/store/product-19.jpeg', true, false, 'Gỗ thông nguyên khối chứng nhận FSC, nan giường gỗ bạch dương uốn cong', 'Giường Ngủ Gỗ Thông Bắc Âu IKEA HEMNES 180x200', 13800000.00, 'giuong-ngu-go-thong-bac-au-ikea-hemnes', 12, 'https://www.course-api.com/images/store/product-19.jpeg', '2026-12-29 11:58:56.249192', 62, 3, 200, 110, '/models/bed.glb', 'BED', 180);
INSERT INTO public.products VALUES (42, 'Trắng sữa + Gỗ sồi', NULL, 'Bàn trà tròn nhỏ gọn đường kính 75cm với mặt bàn bo viền chống tràn, sơn mờ chống bám vân tay. Chân gỗ cao su tự nhiên vát chéo 15 độ tạo sự thanh thoát cho phòng khách chung cư 15-20m2 hoặc góc ban công có mái che.', '75cm x 75cm x 44cm', 3190000.00, '0.02013,0.04025,0.09056,0.00000,0.11069,0.05031,0.14088,0.00000,0.04025,0.09056,0.06038,0.05031,0.00000,0.09056,0.16100,0.00000,0.02013,0.02013,0.13081,0.02013,0.08050,0.10063,0.07044,0.00000,0.07044,0.02013,0.04025,0.04025,0.18113,0.07044,0.04025,0.06038,0.14088,0.00000,0.19119,0.20125,0.07044,0.07044,0.05031,0.00000,0.00000,0.07044,0.04025,0.07044,0.14088,0.05031,0.04025,0.07044,0.06038,0.04025,0.02013,0.05031,0.00000,0.00000,0.00000,0.10063,0.02013,0.00000,0.04025,0.07044,0.00000,0.04025,0.00000,0.09056,0.00000,0.05031,0.00000,0.05031,0.00000,0.08050,0.07044,0.06038,0.22138,0.00000,0.05031,0.00000,0.00000,0.05031,0.00000,0.05031,0.02013,0.17106,0.27169,0.07044,0.02013,0.09056,0.05031,0.00000,0.23144,0.02013,0.02013,0.11069,0.00000,0.10063,0.05031,0.13081,0.23144,0.14088,0.12075,0.19119,0.02013,0.00000,0.02013,0.07044,0.30188,0.12075,0.00000,0.07044,0.02013,0.14088,0.07044,0.06038,0.12075,0.00000,0.07044,0.05031,0.00000,0.07044,0.02013,0.09056,0.10063,0.02013,0.00000,0.09056,0.00000,0.07044,0.04025,0.07044', 'https://images.pexels.com/photos/7607460/pexels-photo-7607460.jpeg?auto=compress&cs=tinysrgb&w=800', true, false, 'Mặt MDF lõi xanh phủ Melamine nhám, chân gỗ sồi tiện CNC', 'Bàn Trà Tròn Minimalist Chân Gỗ Tự Nhiên Nordic Round', 3650000.00, 'ban-tra-tron-minimalist-nordic-round', 24, 'https://images.pexels.com/photos/7607460/pexels-photo-7607460.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 11:58:56.249192', 14.5, 2, 60, 45, '/models/coffee-table.glb', 'COFFEE_TABLE', 110);
INSERT INTO public.products VALUES (65, 'Nâu mây + Đệm trắng kem', NULL, 'Ghế xích đu giọt nước khung thép sơn tĩnh điện chịu lực 150kg kết hợp sợi mây nhựa PE kháng tia UV không giòn gãy ngoài nắng. Kèm bộ đệm vải trượt nước Sunbrella êm ái cho ban công và sân vườn.', '105cm x 105cm x 195cm', 4790000.00, '0.03657,0.05485,0.10057,0.00000,0.01828,0.06400,0.05485,0.00000,0.10971,0.07314,0.01828,0.00000,0.34741,0.08228,0.10971,0.00000,0.10971,0.19199,0.16456,0.05485,0.07314,0.12799,0.17371,0.00000,0.00000,0.05485,0.05485,0.05485,0.12799,0.06400,0.06400,0.10971,0.00000,0.09142,0.12799,0.03657,0.21942,0.08228,0.00000,0.04571,0.09142,0.00000,0.00000,0.10971,0.00000,0.00000,0.03657,0.01828,0.05485,0.01828,0.01828,0.04571,0.00000,0.00000,0.00000,0.03657,0.03657,0.00000,0.00000,0.10971,0.00000,0.00000,0.01828,0.01828,0.00000,0.04571,0.00000,0.04571,0.00000,0.01828,0.13714,0.06400,0.10971,0.10971,0.04571,0.00000,0.03657,0.08228,0.00000,0.06400,0.04571,0.04571,0.03657,0.14628,0.00000,0.01828,0.08228,0.08228,0.06400,0.06400,0.17371,0.15542,0.10971,0.13714,0.01828,0.16456,0.21942,0.08228,0.01828,0.03657,0.00000,0.25599,0.01828,0.00000,0.12799,0.03657,0.00000,0.06400,0.01828,0.12799,0.08228,0.09142,0.00000,0.12799,0.01828,0.00000,0.05485,0.13714,0.03657,0.04571,0.13714,0.07314,0.06400,0.10057,0.00000,0.00000,0.17371,0.06400', 'https://images.pexels.com/photos/29052539/pexels-photo-29052539.jpeg?auto=compress&cs=tinysrgb&w=800', true, false, 'Khung thép ống dày 2.5mm sơn tĩnh điện, mây nhựa PE kháng UV, đệm trượt nước', 'Ghế Xích Đu Tổ Chim Đan Mây Nhựa PE Kháng UV Decoration Swing', 5450000.00, 'ghe-xich-du-to-chim-dan-may-nhua-swing', 14, 'https://images.pexels.com/photos/29052539/pexels-photo-29052539.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 10:59:42.502768', 28, 8, 105, 195, '/models/furniture/armchair_barcelona.glb', 'FLOOR_LAMP', 105);
INSERT INTO public.products VALUES (30, 'Nâu sồi tự nhiên', NULL, 'Bàn ăn gỗ sồi trắng 6 người phong cách farmhouse, chân bốn chân bản thứ truyền thống kết hợp mặt bàn dày chắc chắn. Đã qua xử lý chống cong vênh, sơn mở vân gỗ tự nhiên. Phù hợp phòng ăn gia đình và không gian ăn uống kết hợp.', '200cm x 95cm x 76cm', 14900000.00, '0.00000,0.07700,0.03422,0.00000,0.06844,0.08555,0.05989,0.03422,0.01711,0.03422,0.03422,0.00000,0.04278,0.31654,0.03422,0.07700,0.00000,0.01711,0.11977,0.01711,0.03422,0.10266,0.05989,0.03422,0.00000,0.00000,0.03422,0.01711,0.47053,0.05989,0.04278,0.06844,0.01711,0.05133,0.20532,0.14544,0.00000,0.07700,0.04278,0.00000,0.00000,0.00000,0.10266,0.00000,0.04278,0.21388,0.03422,0.00000,0.05133,0.01711,0.05133,0.00000,0.03422,0.04278,0.17110,0.01711,0.00000,0.00000,0.00000,0.05989,0.00000,0.05989,0.00000,0.09411,0.00000,0.23099,0.04278,0.08555,0.10266,0.07700,0.00000,0.12833,0.04278,0.13688,0.04278,0.01711,0.00000,0.03422,0.03422,0.00000,0.00000,0.00000,0.22243,0.10266,0.00000,0.01711,0.01711,0.00000,0.05989,0.01711,0.17110,0.05989,0.06844,0.00000,0.00000,0.09411,0.11977,0.05989,0.01711,0.07700,0.01711,0.00000,0.01711,0.00000,0.27376,0.01711,0.00000,0.04278,0.01711,0.11977,0.00000,0.05133,0.08555,0.05989,0.01711,0.00000,0.04278,0.00000,0.05989,0.07700,0.08555,0.01711,0.00000,0.01711,0.00000,0.14544,0.00000,0.10266', 'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80', true, true, 'Gỗ sồi trắng tự nhiên, sơn mở vân gỗ, chân bốn chân', 'Bàn Ăn Gỗ Sồi Trắng Bốn Chân Retro 6 Người Farmhouse', 16500000.00, 'ban-an-go-soi-trang-bon-chan-farmhouse', 8, 'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80', '2026-12-29 11:58:56.250193', 78, 2, 90, 76, '/models/table.glb', 'DINING_TABLE', 180);
INSERT INTO public.products VALUES (22, 'Be + Đá xám', NULL, 'Ghế đu đỉa lưới tay dệt kết hợp khung thép sơn tĩnh điện chống rỉ, đế đá granit tự nhiên nặng chống lật. Màu be tự nhiên phù hợp phong cách Địa Trung Hải, tạo cảm giác thư giãn cho góc đọc sách ngoài vườn hoặc sân thượng.', '78cm x 80cm x 160cm', 7900000.00, '0.03641,0.27309,0.05462,0.00000,0.18206,0.04551,0.09103,0.00000,0.01821,0.01821,0.06372,0.10924,0.00000,0.00000,0.05462,0.10013,0.03641,0.10924,0.12744,0.20026,0.07282,0.03641,0.04551,0.00000,0.06372,0.07282,0.03641,0.05462,0.10924,0.06372,0.00000,0.20937,0.00000,0.00000,0.16385,0.17296,0.14565,0.00000,0.00000,0.10924,0.00000,0.00000,0.03641,0.08193,0.17296,0.00000,0.03641,0.00000,0.10013,0.01821,0.01821,0.04551,0.00000,0.00000,0.00000,0.01821,0.10013,0.04551,0.01821,0.06372,0.00000,0.00000,0.00000,0.05462,0.00000,0.00000,0.00000,0.18206,0.00000,0.03641,0.00000,0.05462,0.10924,0.12744,0.04551,0.01821,0.01821,0.00000,0.00000,0.06372,0.00000,0.01821,0.07282,0.12744,0.00000,0.10013,0.13654,0.11834,0.15475,0.01821,0.10013,0.08193,0.03641,0.00000,0.04551,0.04551,0.17296,0.12744,0.04551,0.19116,0.00000,0.00000,0.01821,0.06372,0.07282,0.08193,0.00000,0.08193,0.01821,0.12744,0.16385,0.17296,0.04551,0.14565,0.01821,0.00000,0.00000,0.00000,0.00000,0.06372,0.09103,0.10013,0.00000,0.06372,0.19116,0.24578,0.13654,0.06372', 'https://images.pexels.com/photos/29052539/pexels-photo-29052539.jpeg?auto=compress&cs=tinysrgb&w=800', true, true, 'Khung thép sơn tĩnh điện, lưới tay dệt PE, đế đá granit', 'Ghế Đu Đỉa Lưới Tre Nhẫn Kèm Đế thép Bắc Đầu Trang Trí', 8600000.00, 'ghe-du-dia-luoi-tre-nhan-de-thep', 14, 'https://images.pexels.com/photos/29052539/pexels-photo-29052539.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 15:36:38.512619', 32, 8, 80, 160, '/models/furniture/armchair_barcelona.glb', 'FLOOR_LAMP', 78);
INSERT INTO public.products VALUES (24, 'Vàng pastel + Trắng', NULL, 'Bàn học cho bé điều chỉnh chiều cao 5 mức từ 52cm đến 72cm, giúp trẻ luôn ngồi đúng tư thế theo lứa tuổi. Mặt bàn bo tròn an toàn, ngăn kéo chứa đồ dùng học tập. Chân bàn chắc chắn không xê dịch khi trẻ vẽ hay học.', '100cm x 55cm x Cao 52-72cm', 3590000.00, '0.04029,0.04029,0.06043,0.00000,0.10072,0.05036,0.09065,0.00000,0.02014,0.02014,0.19136,0.05036,0.02014,0.11079,0.08057,0.02014,0.00000,0.02014,0.09065,0.02014,0.08057,0.08057,0.05036,0.02014,0.00000,0.05036,0.02014,0.09065,0.14100,0.07050,0.05036,0.04029,0.07050,0.05036,0.09065,0.08057,0.17122,0.00000,0.05036,0.28201,0.12086,0.00000,0.05036,0.05036,0.14100,0.05036,0.04029,0.05036,0.08057,0.07050,0.02014,0.00000,0.00000,0.05036,0.00000,0.00000,0.00000,0.00000,0.00000,0.14100,0.23165,0.00000,0.00000,0.02014,0.00000,0.00000,0.00000,0.17122,0.07050,0.02014,0.02014,0.26187,0.09065,0.05036,0.05036,0.00000,0.00000,0.05036,0.00000,0.00000,0.00000,0.28201,0.12086,0.14100,0.12086,0.09065,0.02014,0.00000,0.07050,0.10072,0.06043,0.07050,0.11079,0.05036,0.10072,0.09065,0.16115,0.07050,0.05036,0.06043,0.00000,0.05036,0.04029,0.00000,0.20144,0.04029,0.00000,0.07050,0.02014,0.19136,0.09065,0.00000,0.05036,0.11079,0.12086,0.05036,0.17122,0.12086,0.00000,0.07050,0.17122,0.07050,0.02014,0.04029,0.00000,0.09065,0.04029,0.07050', 'https://images.pexels.com/photos/17495866/pexels-photo-17495866/free-photo-of-orange-kids-bedroom.jpeg?auto=compress&cs=tinysrgb&w=800', true, false, 'Gỗ thông sơn thân thiện, bản lề Blum chịu lực', 'Bàn Học Trẻ Em Điều Chỉnh Chiều Cao Gỗ Thông Bé Yêu', 4200000.00, 'ban-hoc-tre-em-dieu-chinh-chieu-cao-be-yeu', 28, 'https://images.pexels.com/photos/17495866/pexels-photo-17495866/free-photo-of-orange-kids-bedroom.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-02 01:04:45.364403', 18, 9, 55, 72, '/models/furniture/office_desk/scene.gltf', 'DESK', 100);
INSERT INTO public.products VALUES (32, 'Be kem', NULL, 'Giường ngủ gỗ óc chó bọc vải nỉ bo tròn mềm mại, gỗ óc chó vân tự nhiên sang trọng hiếm gặp. Chân giường gỗ óc chó chạy dọc tạo điểm nhấn thị giác. Đầu giường cao 95cm chống đỡ lưng khi ngồi đọc.', '180cm x 200cm (lọt nệm)', 17500000.00, '0.01860,0.05579,0.06508,0.00000,0.07438,0.06508,0.06508,0.04649,0.01860,0.03719,0.01860,0.04649,0.00000,0.01860,0.03719,0.00000,0.00000,0.01860,0.01860,0.06508,0.11157,0.12087,0.06508,0.00000,0.11157,0.00000,0.03719,0.01860,0.16736,0.06508,0.21384,0.00000,0.01860,0.06508,0.13017,0.01860,0.00000,0.01860,0.00000,0.00000,0.00000,0.04649,0.11157,0.01860,0.06508,0.00000,0.03719,0.06508,0.05579,0.01860,0.03719,0.01860,0.04649,0.00000,0.13017,0.00000,0.08368,0.00000,0.00000,0.29752,0.00000,0.00000,0.00000,0.03719,0.00000,0.00000,0.00000,0.18595,0.00000,0.01860,0.00000,0.03719,0.04649,0.00000,0.04649,0.26963,0.06508,0.13946,0.00000,0.01860,0.00000,0.20455,0.16736,0.22314,0.23244,0.16736,0.03719,0.04649,0.13017,0.01860,0.03719,0.06508,0.19525,0.09298,0.00000,0.10227,0.10227,0.06508,0.01860,0.08368,0.00000,0.00000,0.01860,0.08368,0.39050,0.08368,0.00000,0.01860,0.01860,0.17665,0.01860,0.03719,0.00000,0.00000,0.01860,0.00000,0.00000,0.08368,0.04649,0.11157,0.04649,0.00000,0.00000,0.00000,0.00000,0.00000,0.00000,0.06508', 'https://images.pexels.com/photos/7587809/pexels-photo-7587809.jpeg?auto=compress&cs=tinysrgb&w=800', true, false, 'Gỗ óc chó Walnut, vải nỉ Hàn Quốc, chân gỗ tự nhiên', 'Giường Ngủ Gỗ Óc Chó Bọc Vải Nỉ Bo Mềm Artisan', 19500000.00, 'giuong-ngu-go-oc-cho-boc-vai-ni-artisan', 7, 'https://images.pexels.com/photos/7587809/pexels-photo-7587809.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 11:58:56.250193', 68, 3, 200, 110, '/models/bed.glb', 'BED', 180);
INSERT INTO public.products VALUES (35, 'Đen than', NULL, 'Ghế công thái học với cơ chế nâng lưng độc lập điều chỉnh độ cong 4 mức, hỗ trợ cột sống thật sự. Lưới Elastomer Hàn Quốc đàn hồi tốt, gối tựa đầu 2D tác dụng giảm áp lực cổ. Chân nhôm đúc nguyên khối chịu tải 150kg, piston Class 4 bảo hành 10 năm.', '68cm x 68cm x 120-135cm', 7600000.00, '0.07914,0.11431,0.21104,0.00000,0.01759,0.07914,0.09673,0.13190,0.09673,0.03517,0.11431,0.04397,0.15828,0.07914,0.07914,0.07035,0.09673,0.14069,0.07035,0.01759,0.03517,0.21983,0.10552,0.00000,0.30776,0.00000,0.14949,0.13190,0.14069,0.06155,0.07035,0.06155,0.06155,0.06155,0.09673,0.13190,0.28138,0.13190,0.00000,0.04397,0.00000,0.00000,0.00000,0.01759,0.17587,0.06155,0.10552,0.07914,0.13190,0.07914,0.05276,0.00000,0.13190,0.00000,0.01759,0.00000,0.06155,0.00000,0.00000,0.07914,0.12311,0.04397,0.00000,0.03517,0.00000,0.05276,0.09673,0.04397,0.04397,0.06155,0.03517,0.07035,0.04397,0.00000,0.04397,0.05276,0.00000,0.00000,0.00000,0.00000,0.03517,0.13190,0.12311,0.11431,0.06155,0.03517,0.00000,0.00000,0.06155,0.05276,0.10552,0.07914,0.03517,0.04397,0.06155,0.06155,0.06155,0.09673,0.03517,0.01759,0.00000,0.00000,0.01759,0.01759,0.07035,0.01759,0.00000,0.00000,0.01759,0.17587,0.05276,0.04397,0.01759,0.00000,0.18466,0.08793,0.00000,0.07914,0.00000,0.08793,0.21983,0.01759,0.16707,0.00000,0.00000,0.01759,0.00000,0.07914', 'https://images.pexels.com/photos/5483245/pexels-photo-5483245.jpeg?auto=compress&cs=tinysrgb&w=800', true, true, 'Lưới Elastomer, chân nhôm đúc nguyên khối, piston Class 4 BIFMA', 'Ghế Làm Việc Ghế Nâng Lưng Công Thái Học Lưới ErgoPlus Pro', 8900000.00, 'ghe-lam-viec-nang-lung-cong-thai-hoc-ergoplus', 20, 'https://images.pexels.com/photos/5483245/pexels-photo-5483245.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-02 01:04:45.392605', 23, 5, 68, 135, '/models/furniture/office_chair/scene.gltf', 'OFFICE_CHAIR', 68);
INSERT INTO public.products VALUES (33, 'Nâu óc chó', NULL, 'Tủ quần áo gỗ óc chó 4 cánh thiết kế cổ điển với hoa văn đục nổi thủ công, khung cửa kính cường lực phản quang. Bên trong 8 khoang treo, 4 ngăn kéo có thanh treo thanh nhôm. Tủ cao 2.3m, rộng 2.2m cho phòng master rộng rãi.', '220cm x 60cm x 230cm', 29500000.00, '0.04010,0.11028,0.06015,0.00000,0.13033,0.05013,0.04010,0.07018,0.02005,0.02005,0.02005,0.07018,0.05013,0.00000,0.04010,0.02005,0.02005,0.02005,0.02005,0.04010,0.08020,0.20051,0.17044,0.02005,0.25064,0.05013,0.08020,0.02005,0.06015,0.07018,0.05013,0.05013,0.00000,0.02005,0.14036,0.00000,0.07018,0.05013,0.12031,0.09023,0.05013,0.02005,0.02005,0.00000,0.00000,0.00000,0.19049,0.00000,0.08020,0.00000,0.06015,0.00000,0.20051,0.00000,0.20051,0.05013,0.07018,0.00000,0.09023,0.07018,0.00000,0.12031,0.00000,0.02005,0.00000,0.02005,0.04010,0.05013,0.05013,0.02005,0.02005,0.04010,0.21054,0.00000,0.07018,0.02005,0.00000,0.00000,0.09023,0.00000,0.08020,0.26067,0.08020,0.07018,0.27069,0.11028,0.00000,0.00000,0.09023,0.02005,0.19049,0.20051,0.04010,0.00000,0.02005,0.07018,0.07018,0.07018,0.10026,0.04010,0.05013,0.02005,0.02005,0.10026,0.27069,0.08020,0.02005,0.02005,0.02005,0.16041,0.12031,0.00000,0.07018,0.05013,0.14036,0.00000,0.00000,0.06015,0.02005,0.09023,0.10026,0.02005,0.14036,0.00000,0.00000,0.07018,0.00000,0.07018', 'https://images.unsplash.com/photo-1593069431672-f903a33c286f?auto=format&fit=crop&w=800&q=80', true, true, 'Gỗ óc chó nguyên khối, kính cường lực, phụ kiện Blum', 'Tủ Quần Áo Gỗ Óc Chó Cổ Điển 4 Cánh Sherwood', 32000000.00, 'tu-quan-ao-go-oc-cho-co-dien-sherwood', 5, 'https://images.unsplash.com/photo-1593069431672-f903a33c286f?auto=format&fit=crop&w=800&q=80', '2026-12-29 11:58:56.250193', 165, 4, 60, 210, '/models/wardrobe.glb', 'WARDROBE', 180);
INSERT INTO public.products VALUES (8, 'Kính trà viền nhôm đen', '2026-09-04 19:16:06.824616', 'Đỉnh cao nội thất phòng ngủ hiện đại. Thùng tủ gỗ MDF chống ẩm An Cường phủ Melamine chống trầy xước. Cánh kính cường lực viền nhôm xước màu đen mờ kết hợp dải LED cảm biến đóng mở cửa thông minh.', '240cm x 60cm x 240cm (Dài x Sâu x Cao)', 20500000.00, '0.00722,0.05056,0.00722,0.00000,0.08307,0.03612,0.01445,0.00000,0.00722,0.03612,0.03973,0.12641,0.12280,0.11919,0.01445,0.02528,0.00000,0.05056,0.07585,0.09029,0.10113,0.03251,0.01806,0.00000,0.54898,0.00000,0.07223,0.01445,0.11196,0.03973,0.02528,0.01806,0.02528,0.00722,0.18420,0.09029,0.07946,0.04334,0.03612,0.03251,0.01806,0.00000,0.06862,0.09029,0.05418,0.19864,0.15891,0.13363,0.19142,0.02528,0.06140,0.02528,0.04334,0.03612,0.16253,0.03251,0.02528,0.00000,0.08668,0.03251,0.00000,0.09752,0.00000,0.03973,0.00722,0.03973,0.00000,0.03251,0.00000,0.06140,0.14447,0.06501,0.13724,0.02528,0.03612,0.01445,0.00000,0.01445,0.01806,0.08307,0.11557,0.07585,0.09390,0.08307,0.03973,0.04695,0.01806,0.06140,0.03251,0.03973,0.07223,0.14447,0.06501,0.00000,0.00000,0.02528,0.07223,0.07585,0.02889,0.24559,0.05418,0.00000,0.03251,0.07585,0.18781,0.04334,0.01806,0.02528,0.00722,0.05056,0.06501,0.00000,0.01806,0.06140,0.03612,0.03251,0.04334,0.07946,0.01806,0.02528,0.16975,0.01806,0.16253,0.01445,0.07223,0.05056,0.02167,0.05056', 'https://images.pexels.com/photos/8135001/pexels-photo-8135001.jpeg?auto=compress&cs=tinysrgb&w=800', true, true, 'Gỗ MDF lõi xanh chống ẩm An Cường, cánh kính cường lực 5mm, khung nhôm Xingfa', 'Tủ Quần Áo Cánh Kính Cường Lực Đèn LED Cảm Ứng Lumina', 22500000.00, 'tu-quan-ao-canh-kinh-cuong-luc-lumina', 7, 'https://images.pexels.com/photos/8135001/pexels-photo-8135001.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 11:58:56.250193', 130, 4, 60, 210, '/models/wardrobe.glb', 'WARDROBE', 180);
INSERT INTO public.products VALUES (1, 'Nâu Cognac sang trọng', '2026-09-04 19:16:06.786045', 'Sofa góc Florence được gia công tỉ mỉ từ 100% da bò tự nhiên nhập khẩu trực tiếp từ Ý. Khung sườn gỗ sồi tự nhiên sấy khô chống mối mọt cong vênh vĩnh viễn, đệm mút cao su non êm ái chống xẹp lún. Thiết kế hiện đại mang lại đẳng cấp hoàng gia cho phòng khách rộng.', '280cm x 170cm x 85cm (Dài x Rộng x Cao)', 25900000.00, '0.01155,0.06641,0.06930,0.00000,0.04331,0.05197,0.04042,0.09528,0.01155,0.02599,0.11261,0.00000,0.19634,0.17324,0.05775,0.01155,0.08085,0.07796,0.03754,0.04042,0.14148,0.02887,0.04620,0.08373,0.01444,0.00000,0.11549,0.05775,0.04908,0.04620,0.10106,0.04908,0.07796,0.03176,0.25986,0.05775,0.05197,0.04042,0.01444,0.08662,0.01444,0.02887,0.08662,0.02599,0.01444,0.25986,0.10972,0.04620,0.32627,0.08662,0.19345,0.04331,0.10683,0.04620,0.05775,0.00577,0.03754,0.00000,0.02599,0.04042,0.01444,0.07796,0.02887,0.10972,0.01155,0.04042,0.02599,0.05775,0.00000,0.11261,0.02887,0.04331,0.19345,0.01444,0.04908,0.05197,0.07507,0.20211,0.04908,0.01155,0.03176,0.11838,0.14148,0.18768,0.06930,0.04620,0.02887,0.05486,0.07507,0.01155,0.07796,0.09817,0.03754,0.02021,0.00577,0.11838,0.10683,0.04620,0.03754,0.04042,0.10106,0.00577,0.03176,0.01732,0.12704,0.04331,0.05197,0.08085,0.02021,0.07507,0.03754,0.06641,0.01444,0.08951,0.06641,0.02887,0.05486,0.08662,0.01444,0.04908,0.19923,0.12993,0.04042,0.06352,0.12993,0.17324,0.00577,0.04042', 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80,https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?auto=format&fit=crop&w=800&q=80', true, true, 'Da bò Ý Mastrotto, khung gỗ sồi Nga sấy, mút nguyên khối D40', 'Sofa Góc Chữ L Da Bò Ý Cao Cấp Florence', 28500000.00, 'sofa-goc-chu-l-da-bo-y-florence', 10, 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80', '2026-12-29 11:58:56.250193', 85, 1, 170, 85, '/models/sofa.glb', 'SOFA', 280);
INSERT INTO public.products VALUES (26, 'Đen mờ', NULL, 'Bộ bếp âm tủ 3 vùng nấu với bếp từ induction tiết kiệm 30% điện năng, mặt kính Vitroceramic chịu nhiệt và dễ lau chùi. Máy hút mùi công suất 1500m3/h kèm độ lọc than hoạt tính khử mùi hiệu quả. Bộ bếp âm tủ giúp tối ưu mặt bếp và tăng diện tích bàn chuẩn bị.', 'Bếp: 80cm x 52cm; Hút mùi: 90cm x 50cm', 21500000.00, '0.04495,0.03677,0.02452,0.00000,0.15935,0.04086,0.04903,0.22882,0.02452,0.04495,0.05312,0.02043,0.11441,0.45355,0.05312,0.01634,0.03677,0.08581,0.00817,0.04086,0.03269,0.08581,0.03677,0.00000,0.09806,0.05720,0.15935,0.01634,0.01634,0.03677,0.06129,0.04086,0.05720,0.09806,0.25333,0.02043,0.03677,0.04086,0.05312,0.06129,0.00817,0.00000,0.00817,0.00000,0.08581,0.18387,0.08989,0.00817,0.19204,0.04086,0.06538,0.13075,0.01634,0.02043,0.00817,0.00817,0.11849,0.00000,0.03677,0.02860,0.00000,0.04903,0.00000,0.06129,0.06129,0.32688,0.00000,0.03677,0.00817,0.08989,0.04086,0.12258,0.20021,0.00000,0.06946,0.00817,0.02860,0.11032,0.00000,0.00000,0.08172,0.04903,0.03269,0.12258,0.12258,0.01634,0.02452,0.02860,0.06946,0.04495,0.01634,0.07763,0.02043,0.02043,0.04086,0.04495,0.17161,0.07763,0.08581,0.08172,0.08172,0.02860,0.07355,0.00817,0.10215,0.03677,0.02860,0.02452,0.00817,0.08172,0.07763,0.06538,0.00000,0.08581,0.05720,0.00817,0.08581,0.04903,0.00000,0.02860,0.11849,0.01634,0.08172,0.01634,0.08989,0.02043,0.00817,0.05312', 'https://images.pexels.com/photos/7166645/pexels-photo-7166645.jpeg?auto=compress&cs=tinysrgb&w=800', true, true, 'Kính Vitroceramic, thép không gỉ, động cơ hút mùi êm', 'Bộ Bếp Thông Gió Hút Mùi 3 Mặt Bếp Âm Tủ Induction', 24900000.00, 'bo-bep-thong-gio-hut-mui-am-tu-induction', 6, 'https://images.pexels.com/photos/7166645/pexels-photo-7166645.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-02 01:12:56.264719', 32, 10, 52, 90, NULL, NULL, 90);
INSERT INTO public.products VALUES (19, 'Vàng mờ', NULL, 'Đèn ngủ đặt bàn dáng bình trụ thấp, thân kim loại sơn vàng mờ chống xước, chụp nhựa mờ ánh sáng dịu nhẹ không chói mắt. Công tắc cảm ứng 3 mức độ sáng thông minh, sạc USB tích hợp ở đế.', 'Đường kính 18cm x Cao 32cm', 1250000.00, '0.01141,0.03422,0.02281,0.01141,0.06273,0.05703,0.05132,0.10835,0.03422,0.07984,0.02281,0.17108,0.02851,0.21100,0.05703,0.05703,0.10265,0.02281,0.13116,0.03992,0.07984,0.04562,0.13687,0.11976,0.03992,0.00000,0.06843,0.04562,0.15968,0.03992,0.00000,0.02281,0.00000,0.13687,0.23381,0.09124,0.18249,0.05703,0.00000,0.05703,0.00000,0.02281,0.02281,0.05132,0.01141,0.41060,0.02281,0.01141,0.04562,0.06273,0.06273,0.02851,0.11976,0.00000,0.02851,0.09695,0.06273,0.02851,0.03992,0.14827,0.00000,0.00000,0.05703,0.02281,0.05132,0.08554,0.05703,0.03992,0.00000,0.03992,0.08554,0.03422,0.06843,0.03992,0.06843,0.00000,0.05132,0.11976,0.05703,0.19960,0.02281,0.14827,0.07984,0.05132,0.02851,0.06273,0.01141,0.08554,0.11976,0.04562,0.13687,0.06273,0.17679,0.02281,0.00000,0.02851,0.12546,0.11976,0.03992,0.10265,0.02281,0.00000,0.03992,0.01141,0.21100,0.05132,0.00000,0.17679,0.02281,0.18819,0.10265,0.01141,0.02851,0.00000,0.01141,0.00000,0.09124,0.01141,0.02851,0.07984,0.05132,0.00000,0.05703,0.09695,0.00000,0.01141,0.02281,0.06843', 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=800&q=80', true, false, 'Kim loại sơn vàng mờ, nhựa PMMA, đèn LED 2700K', 'Đèn Ngủ Đặt Bàn Kim Loại Vàng Mờ Sọc Trang Trí Aurum', 1450000.00, 'den-ngu-dat-ban-kim-loai-vang-mo-aurum', 60, 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=800&q=80', '2026-12-02 01:12:56.264719', 1.8, 7, 18, 32, '/models/furniture/lamp/scene.gltf', 'FLOOR_LAMP', 18);
INSERT INTO public.products VALUES (40, 'Nâu gỗ keo tự nhiên', NULL, 'Bàn ăn cỡ đại 8-10 người làm từ gỗ keo nguyên khối (Solid Acacia) với đường vân gỗ sống động và các khớp mộng truyền thống chắc chắn. Thiết kế vát cạnh tinh tế kết hợp thanh giằng chân vững chãi, phù hợp phòng ăn biệt thự và gia đình đông thành viên.', '235cm x 100cm x 74cm', 17800000.00, '0.01143,0.05145,0.01143,0.05145,0.16007,0.02858,0.08003,0.13148,0.02287,0.02287,0.03430,0.02858,0.21151,0.01143,0.02287,0.02287,0.09147,0.03430,0.05145,0.03430,0.09147,0.07432,0.04002,0.01143,0.10862,0.01143,0.04573,0.08003,0.08575,0.05145,0.03430,0.00000,0.01143,0.01143,0.21723,0.04002,0.08575,0.03430,0.06288,0.00000,0.00000,0.04002,0.02858,0.02287,0.01143,0.17150,0.11433,0.02858,0.20008,0.00000,0.12005,0.02858,0.01143,0.08575,0.05717,0.04002,0.08003,0.00000,0.00000,0.07432,0.00000,0.00000,0.02858,0.08575,0.00000,0.10290,0.03430,0.08003,0.00000,0.10290,0.00000,0.06288,0.16578,0.09147,0.02858,0.04573,0.00000,0.01143,0.02858,0.00000,0.09718,0.00000,0.13148,0.12005,0.05717,0.36015,0.01143,0.02858,0.14863,0.01143,0.09147,0.18293,0.05717,0.00000,0.00000,0.08575,0.09147,0.04002,0.08575,0.04573,0.11433,0.00000,0.05145,0.05717,0.33728,0.05717,0.00000,0.02858,0.01143,0.12005,0.01143,0.10862,0.05717,0.10290,0.05717,0.00000,0.02858,0.02287,0.04002,0.12577,0.17150,0.01143,0.08575,0.01143,0.11433,0.08003,0.12005,0.16578', 'https://www.course-api.com/images/store/product-3.jpeg', true, false, '100% Gỗ keo tự nhiên nguyên khối phủ sáp dầu bảo vệ bề mặt', 'Bàn Ăn Gỗ Keo Nguyên Khối Dáng Dài IKEA SKOGSTA 235cm', 19500000.00, 'ban-an-go-keo-nguyen-khoi-ikea-skogsta', 7, 'https://www.course-api.com/images/store/product-3.jpeg', '2026-12-29 11:58:56.251194', 84, 2, 90, 76, '/models/table.glb', 'DINING_TABLE', 180);
INSERT INTO public.products VALUES (25, 'Trắng ngà', NULL, 'Tủ bếp dưới 2.4m dùng MDF lõi xanh chống ẩm của An Cường, bề mặt Melamine chống xước dễ vệ sinh. Ngăn kéo hít giảm chấn Hafele êm ái, chân bếp inox 304 chịu lực và tháo lắp dễ dàng. Bề mặt chịu nhiệt và chống ẩm phù hợp khu vực bếp nước.', '240cm x 60cm x 90cm (kèm mặt bếp)', 11900000.00, '0.00819,0.05733,0.01638,0.02047,0.11056,0.04095,0.00819,0.02866,0.05733,0.03276,0.10237,0.00000,0.05733,0.25387,0.06551,0.04914,0.04504,0.06961,0.01638,0.11874,0.16379,0.08189,0.02866,0.02047,0.08599,0.02457,0.11874,0.05733,0.13103,0.04504,0.07780,0.07370,0.04504,0.04095,0.14741,0.04095,0.12693,0.05733,0.06142,0.02047,0.02047,0.00000,0.07370,0.04095,0.14331,0.31529,0.10646,0.21292,0.20064,0.00819,0.06551,0.02047,0.03685,0.00000,0.12284,0.00000,0.02866,0.02047,0.02047,0.02866,0.00000,0.06551,0.00000,0.04095,0.01638,0.08189,0.00000,0.06142,0.00000,0.06961,0.19245,0.10237,0.20883,0.02866,0.06142,0.03685,0.02047,0.04095,0.06142,0.00000,0.00000,0.06961,0.11465,0.10237,0.03276,0.09008,0.00819,0.05323,0.06142,0.07370,0.04914,0.15560,0.04095,0.02047,0.02866,0.04504,0.20473,0.05733,0.00819,0.31119,0.09008,0.00000,0.06551,0.04914,0.13103,0.10237,0.02457,0.01638,0.00819,0.08189,0.02866,0.05323,0.00000,0.02866,0.06142,0.02866,0.04504,0.05323,0.00000,0.08599,0.20883,0.06551,0.02866,0.01638,0.08189,0.06551,0.01638,0.03685', 'https://images.unsplash.com/photo-1556912172-45b7abe8b7e1?auto=format&fit=crop&w=800&q=80', true, true, 'MDF lõi xanh chống ẩm An Cường, Melamine, bản lề Blum, chân inox 304', 'Tủ Bếp Chống Ẩm MDF Lõi Xanh An Cường Kitchen Pro 2.4m', 13500000.00, 'tu-bep-chong-am-loi-xanh-kitchen-pro', 10, 'https://images.unsplash.com/photo-1556912172-45b7abe8b7e1?auto=format&fit=crop&w=800&q=80', '2026-12-02 01:12:56.264719', 85, 10, 60, 90, NULL, NULL, 240);
INSERT INTO public.products VALUES (47, 'Trắng nhám + Gỗ sồi', NULL, 'Hệ tủ quần áo kịch trần thông minh theo chuẩn IKEA PAX rộng 200cm, sâu 58cm, cao 236cm. Trang bị hệ cửa lùa tiết kiệm không gian mở cánh, tích hợp thanh treo đồ KOMPLEMENT, khay chia phụ kiện trang sức và 4 ngăn kéo lưới thông thoáng.', '200cm x 58cm x 236cm', 21900000.00, '0.01795,0.01795,0.07180,0.03590,0.05385,0.04488,0.08078,0.08975,0.03590,0.05385,0.01795,0.10770,0.00000,0.01795,0.08975,0.06283,0.12565,0.01795,0.01795,0.01795,0.17950,0.08975,0.04488,0.00000,0.10770,0.00000,0.14360,0.01795,0.21540,0.06283,0.04488,0.07180,0.15258,0.00000,0.14360,0.11668,0.03590,0.00000,0.10770,0.14360,0.10770,0.03590,0.08078,0.08975,0.04488,0.00000,0.18848,0.00000,0.11668,0.00000,0.13463,0.00000,0.04488,0.00000,0.04488,0.00000,0.00000,0.01795,0.01795,0.06283,0.00000,0.15258,0.08975,0.03590,0.01795,0.10770,0.00000,0.08975,0.00000,0.03590,0.01795,0.18848,0.06283,0.06283,0.04488,0.00000,0.00000,0.04488,0.00000,0.08975,0.03590,0.29618,0.10770,0.06283,0.03590,0.18848,0.05385,0.00000,0.08078,0.01795,0.13463,0.16155,0.01795,0.06283,0.00000,0.04488,0.13463,0.06283,0.07180,0.08078,0.04488,0.00000,0.06283,0.12565,0.11668,0.07180,0.01795,0.03590,0.01795,0.12565,0.00000,0.00000,0.00000,0.06283,0.01795,0.00000,0.10770,0.01795,0.04488,0.04488,0.23336,0.01795,0.00000,0.07180,0.00000,0.32311,0.00000,0.10770', 'https://images.pexels.com/photos/19878531/pexels-photo-19878531.jpeg?auto=compress&cs=tinysrgb&w=800', true, true, 'Ván dăm chống ẩm phủ Melamine cao cấp, phụ kiện ray nhôm KOMPLEMENT', 'Hệ Tủ Quần Áo Module Cánh Lùa IKEA PAX 200x236cm', 24500000.00, 'he-tu-quan-ao-module-canh-lua-ikea-pax', 8, 'https://images.pexels.com/photos/19878531/pexels-photo-19878531.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 11:58:56.251194', 148, 4, 60, 210, '/models/wardrobe.glb', 'WARDROBE', 180);
INSERT INTO public.products VALUES (50, 'Đen / Xám bạc', NULL, 'Mẫu ghế công thái học quốc dân sử dụng lưới Dragon Mesh thoáng khí cả phần lưng và mâm ngồi, đặc biệt phù hợp khí hậu nhiệt đới Việt Nam. Hỗ trợ kê tay 3D, tựa đầu điều chỉnh đa hướng, đệm thắt lưng 2 chiều và ngả lưng 126 độ.', '68cm x 65cm x 110-127cm', 3790000.00, '0.13163,0.10969,0.11847,0.03071,0.15357,0.07020,0.15357,0.04388,0.01755,0.07020,0.06581,0.00000,0.10969,0.11847,0.05265,0.10530,0.03510,0.12285,0.02633,0.10969,0.05704,0.03510,0.03071,0.04388,0.23693,0.00000,0.03510,0.04826,0.13602,0.03949,0.03949,0.03071,0.06143,0.06143,0.20622,0.13163,0.22377,0.08775,0.04388,0.02194,0.05265,0.00000,0.03071,0.06581,0.25887,0.17551,0.10530,0.04388,0.18428,0.04826,0.09214,0.02194,0.00000,0.04826,0.04826,0.00000,0.00000,0.02194,0.04826,0.06143,0.06143,0.02194,0.05704,0.02633,0.00878,0.00000,0.00000,0.02194,0.00000,0.09653,0.02633,0.07898,0.16673,0.10969,0.02194,0.01755,0.00878,0.00000,0.00000,0.06143,0.00878,0.03949,0.04826,0.11847,0.05265,0.06581,0.03071,0.03071,0.07898,0.07459,0.11408,0.12724,0.04826,0.00000,0.07459,0.05704,0.06143,0.16673,0.03071,0.01755,0.04388,0.02194,0.03949,0.00878,0.07459,0.09214,0.00000,0.02194,0.00878,0.34224,0.06581,0.00878,0.00878,0.03071,0.07459,0.03071,0.03949,0.05704,0.00000,0.06581,0.22816,0.05265,0.08337,0.05265,0.08775,0.13163,0.01755,0.04826', 'https://images.pexels.com/photos/5483245/pexels-photo-5483245.jpeg?auto=compress&cs=tinysrgb&w=800', true, true, 'Lưới Dragon Mesh thoáng khí, chân hợp kim nhôm đúc, Piston Class 3 BIFMA', 'Ghế Công Thái Học Sihoo M57 Full Lưới Dragon Mesh', 4290000.00, 'ghe-cong-thai-hoc-sihoo-m57-full-luoi', 28, 'https://images.pexels.com/photos/5483245/pexels-photo-5483245.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 10:59:42.502248', 19.5, 5, 65, 127, '/models/furniture/office_chair/scene.gltf', 'OFFICE_CHAIR', 68);
INSERT INTO public.products VALUES (51, 'Graphite Xám Than', NULL, 'Biểu tượng đỉnh cao về công thái học với màng lưới Pellicle 8Z chia 8 vùng căng độc quyền giúp phân tán áp lực cột sống đồng đều. Hệ thống PostureFit SL nâng đỡ vùng xương cùng, cơ chế ngả Harmonic 2 mượt mà, bảo hành chuẩn 12 năm.', '68cm x 67cm x 104cm (Size B chuẩn 1m60-1m85)', 25900000.00, '0.02690,0.10312,0.04483,0.02242,0.04483,0.04483,0.10760,0.04483,0.08070,0.01793,0.02690,0.02242,0.18831,0.05829,0.03587,0.07174,0.09864,0.06277,0.12105,0.07174,0.08519,0.09415,0.03138,0.09864,0.09415,0.03587,0.10760,0.03587,0.13002,0.04932,0.06277,0.07622,0.06725,0.13450,0.15692,0.10760,0.24659,0.15244,0.02242,0.02242,0.00000,0.07622,0.03587,0.04483,0.09864,0.22417,0.08967,0.07622,0.20176,0.06277,0.09415,0.02690,0.04932,0.00000,0.00897,0.08967,0.23763,0.00000,0.02242,0.03138,0.08070,0.04483,0.06725,0.02690,0.01793,0.02690,0.13002,0.05380,0.00897,0.10760,0.01793,0.07622,0.27349,0.01793,0.02242,0.07622,0.01793,0.04483,0.00897,0.04932,0.03587,0.07174,0.07174,0.13450,0.17486,0.06725,0.03587,0.06277,0.03138,0.07174,0.13899,0.11657,0.06725,0.04483,0.04483,0.04932,0.08070,0.08967,0.09864,0.06725,0.12105,0.00897,0.04035,0.02690,0.18382,0.07174,0.03138,0.06725,0.01793,0.08967,0.09864,0.00000,0.00000,0.07174,0.09864,0.02242,0.10312,0.06725,0.03138,0.05380,0.16589,0.04932,0.04932,0.02690,0.09864,0.04483,0.05380,0.06277', 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800', true, true, 'Màng lưới Pellicle 8Z độc quyền, khung nhôm đúc tái chế, kê tay vinyl mềm', 'Ghế Công Thái Học Cao Cấp Herman Miller Aeron Size B', 28900000.00, 'ghe-cong-thai-hoc-herman-miller-aeron-size-b', 6, 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 10:59:42.502248', 20, 5, 67, 104, '/models/furniture/office_chair/scene.gltf', 'OFFICE_CHAIR', 68);
INSERT INTO public.products VALUES (58, 'Gỗ tự nhiên', NULL, 'Đèn thả trần tiện từ gỗ tần bì tự nhiên xử lý chống mối mọt, chụp đèn lan tỏa ánh sáng vàng 3000K ấm áp xuống bàn ăn hoặc đảo bếp. Dây treo lõi dù chịu lực điều chỉnh linh hoạt độ cao từ 40cm đến 150cm.', 'Đường kính 35cm x Cao 28cm', 1550000.00, '0.01858,0.01858,0.01858,0.03715,0.21361,0.04644,0.00000,0.11145,0.01858,0.01858,0.01858,0.11145,0.08359,0.40865,0.03715,0.00000,0.10216,0.12074,0.10216,0.01858,0.07430,0.00000,0.04644,0.01858,0.11145,0.08359,0.03715,0.03715,0.14860,0.06501,0.00000,0.05573,0.00000,0.19504,0.08359,0.09288,0.08359,0.01858,0.00000,0.06501,0.06501,0.00000,0.08359,0.11145,0.09288,0.09288,0.03715,0.04644,0.09288,0.00000,0.01858,0.00000,0.04644,0.00000,0.00000,0.04644,0.00000,0.00000,0.05573,0.06501,0.00000,0.00000,0.00000,0.01858,0.09288,0.08359,0.00000,0.04644,0.01858,0.01858,0.19504,0.11145,0.11145,0.00000,0.04644,0.04644,0.04644,0.00000,0.00000,0.00000,0.01858,0.19504,0.09288,0.13003,0.00000,0.01858,0.04644,0.01858,0.17646,0.03715,0.10216,0.08359,0.00000,0.03715,0.09288,0.06501,0.08359,0.06501,0.01858,0.16718,0.04644,0.00000,0.06501,0.05573,0.26005,0.06501,0.06501,0.12074,0.01858,0.26005,0.04644,0.09288,0.00000,0.00000,0.06501,0.01858,0.00000,0.08359,0.00000,0.13931,0.15789,0.00000,0.11145,0.00000,0.00000,0.09288,0.06501,0.06501', 'https://images.unsplash.com/photo-1530603907829-659ab5ec057b?auto=format&fit=crop&w=800&q=80', true, false, 'Gỗ tần bì tự nhiên, chóa nhôm tản nhiệt, đui đèn E27 kèm bóng LED 9W', 'Đèn Thả Trần Chụp Gỗ Tự Nhiên Bắc Âu Wood Pendant Lamp', 1850000.00, 'den-tha-tran-chup-go-bac-au-pendant-lamp', 35, 'https://images.unsplash.com/photo-1530603907829-659ab5ec057b?auto=format&fit=crop&w=800&q=80', '2026-12-29 10:59:42.502768', 2.4, 7, 35, 28, '/models/furniture/lamp/scene.gltf', 'FLOOR_LAMP', 35);
INSERT INTO public.products VALUES (59, 'Đen mờ', NULL, 'Đèn bàn học và làm việc kiểu cần xoay lò xo kép chuẩn kiến trúc sư, dễ dàng điều chỉnh góc chiếu 360 độ mà không chói màn hình máy tính. Đế kim loại nặng vững chãi hoặc kẹp cạnh bàn tiện dụng.', '18cm x 45cm x Cao 55cm', 790000.00, '0.08429,0.12643,0.04214,0.10536,0.04214,0.05268,0.00000,0.10536,0.02107,0.02107,0.16858,0.10536,0.23180,0.41091,0.11590,0.02107,0.04214,0.09483,0.11590,0.08429,0.07375,0.02107,0.07375,0.00000,0.14751,0.04214,0.02107,0.06322,0.11590,0.07375,0.00000,0.17912,0.00000,0.00000,0.09483,0.02107,0.06322,0.00000,0.00000,0.05268,0.00000,0.00000,0.02107,0.07375,0.05268,0.07375,0.04214,0.00000,0.06322,0.00000,0.04214,0.00000,0.02107,0.00000,0.00000,0.04214,0.05268,0.00000,0.02107,0.07375,0.07375,0.00000,0.04214,0.02107,0.00000,0.00000,0.02107,0.07375,0.02107,0.02107,0.00000,0.08429,0.12643,0.09483,0.16858,0.00000,0.07375,0.05268,0.00000,0.22126,0.02107,0.14751,0.10536,0.07375,0.05268,0.02107,0.20019,0.08429,0.07375,0.08429,0.13697,0.09483,0.00000,0.05268,0.10536,0.09483,0.07375,0.07375,0.07375,0.13697,0.10536,0.07375,0.02107,0.04214,0.00000,0.07375,0.00000,0.12643,0.02107,0.14751,0.09483,0.15804,0.00000,0.04214,0.02107,0.07375,0.02107,0.05268,0.05268,0.15804,0.10536,0.02107,0.00000,0.12643,0.00000,0.02107,0.05268,0.12643', 'https://images.unsplash.com/photo-1534105615256-13940a56ff44?auto=format&fit=crop&w=800&q=80', true, false, 'Hợp kim thép sơn tĩnh điện đen mờ, khớp lò xo thép không gỉ', 'Đèn Bàn Kiến Trúc Sư Cần Xoay Kim Loại Đen Architect Lamp', 980000.00, 'den-ban-kien-truc-su-kim-loai-architect-lamp', 50, 'https://images.unsplash.com/photo-1534105615256-13940a56ff44?auto=format&fit=crop&w=800&q=80', '2026-12-29 10:59:42.502768', 2.1, 7, 45, 55, '/models/furniture/lamp/scene.gltf', 'FLOOR_LAMP', 18);
INSERT INTO public.products VALUES (60, 'Đen + Gỗ thông', NULL, 'Bộ kệ treo tường trang trí thiết kế hình học hiện đại kết hợp thanh gỗ thông tự nhiên và khung sắt sơn tĩnh điện. Phù hợp trưng bày nến thơm, bình gốm, cây mini và sách trang trí tại phòng khách.', '90cm x 22cm x 45cm', 990000.00, '0.08604,0.05736,0.03824,0.00000,0.12428,0.06692,0.03824,0.01912,0.01912,0.01912,0.05736,0.01912,0.06692,0.10516,0.16253,0.01912,0.01912,0.01912,0.15296,0.01912,0.05736,0.03824,0.15296,0.06692,0.01912,0.05736,0.13384,0.03824,0.21989,0.06692,0.01912,0.07648,0.13384,0.01912,0.06692,0.09560,0.01912,0.01912,0.00000,0.08604,0.09560,0.00000,0.04780,0.20077,0.01912,0.00000,0.03824,0.00000,0.10516,0.00000,0.01912,0.04780,0.06692,0.00000,0.00000,0.06692,0.03824,0.00000,0.00000,0.11472,0.18165,0.01912,0.00000,0.03824,0.00000,0.09560,0.00000,0.04780,0.00000,0.01912,0.06692,0.21989,0.11472,0.26769,0.09560,0.01912,0.00000,0.04780,0.00000,0.00000,0.01912,0.00000,0.11472,0.06692,0.00000,0.03824,0.00000,0.08604,0.15296,0.01912,0.26769,0.15296,0.00000,0.00000,0.00000,0.06692,0.06692,0.06692,0.01912,0.19121,0.08604,0.00000,0.15296,0.04780,0.25813,0.03824,0.04780,0.00000,0.01912,0.15296,0.05736,0.11472,0.11472,0.09560,0.01912,0.00000,0.11472,0.01912,0.00000,0.06692,0.09560,0.01912,0.01912,0.17209,0.00000,0.13384,0.04780,0.11472', 'https://images.unsplash.com/photo-1593085260707-5377ba37f868?auto=format&fit=crop&w=800&q=80', true, false, 'Khung sắt hộp sơn tĩnh điện, đợt gỗ thông New Zealand phủ dầu', 'Kệ Treo Tường Tam Giác Hình Học Minimalist Wall Shelf', 1250000.00, 'ke-treo-tuong-hinh-hoc-minimalist-wall-shelf', 42, 'https://images.unsplash.com/photo-1593085260707-5377ba37f868?auto=format&fit=crop&w=800&q=80', '2026-12-29 10:59:42.502768', 5.5, 7, 22, 45, '/models/furniture/bookshelf/scene.gltf', 'BOOKSHELF', 90);
INSERT INTO public.products VALUES (66, 'Trắng tinh khôi', NULL, 'Giường ngủ 2 tầng trượt kéo dành cho bé từ 6 tuổi, dễ dàng kéo giường phụ bên dưới cho bạn bè hoặc người thân ngủ lại, kèm 2 ngăn kéo lớn đựng quần áo và đồ chơi. Góc cạnh bo tròn an toàn tuyệt đối.', '206cm x 96cm x 78cm (Nệm 90x200cm)', 7850000.00, '0.00000,0.06310,0.01803,0.01803,0.01803,0.04507,0.06310,0.00000,0.03606,0.03606,0.12620,0.15324,0.01803,0.00000,0.05408,0.09916,0.00000,0.09916,0.08113,0.01803,0.16225,0.01803,0.08113,0.10817,0.10817,0.01803,0.03606,0.01803,0.06310,0.08113,0.00000,0.01803,0.08113,0.10817,0.14423,0.01803,0.01803,0.00000,0.13521,0.14423,0.01803,0.00000,0.01803,0.04507,0.00000,0.09014,0.08113,0.06310,0.09916,0.01803,0.14423,0.00000,0.00000,0.00000,0.10817,0.01803,0.01803,0.00000,0.01803,0.06310,0.00000,0.01803,0.06310,0.01803,0.00000,0.05408,0.03606,0.20733,0.01803,0.01803,0.14423,0.14423,0.08113,0.00000,0.04507,0.24338,0.00000,0.06310,0.00000,0.01803,0.01803,0.08113,0.01803,0.27944,0.03606,0.22535,0.00000,0.00000,0.06310,0.03606,0.05408,0.14423,0.28845,0.09014,0.00000,0.06310,0.06310,0.06310,0.03606,0.03606,0.00000,0.04507,0.08113,0.00000,0.32451,0.06310,0.01803,0.08113,0.06310,0.12620,0.12620,0.04507,0.04507,0.04507,0.01803,0.00000,0.08113,0.01803,0.04507,0.10817,0.09014,0.04507,0.00000,0.18930,0.00000,0.14423,0.01803,0.08113', 'https://images.pexels.com/photos/5137981/pexels-photo-5137981.jpeg?auto=compress&cs=tinysrgb&w=800', true, true, 'Gỗ MDF đạt chuẩn E1 an toàn cho trẻ, lõi tổ ong nhẹ, sơn gốc nước không chì', 'Giường Trẻ Em Thông Minh IKEA SLÄKT Kèm Giường Phụ & Ngăn Kéo', 8900000.00, 'giuong-tre-em-thong-minh-ikea-slakt', 14, 'https://images.pexels.com/photos/5137981/pexels-photo-5137981.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 11:58:56.251194', 54, 9, 200, 110, '/models/bed.glb', 'BED', 180);
INSERT INTO public.products VALUES (67, 'Trắng / Hồng pastel', NULL, 'Giường có thể kéo dài chiều dài từ 138cm đến 209cm để lớn lên cùng bé từ 3 đến 14 tuổi mà không cần đổi giường mới. Nan giường gỗ thông chắc chắn chịu tải cao, sơn bo tròn mềm mại.', '138-209cm x 90cm x 100cm', 5690000.00, '0.06741,0.06741,0.03852,0.01926,0.05778,0.04815,0.10594,0.06741,0.03852,0.03852,0.03852,0.04815,0.20224,0.26965,0.07704,0.03852,0.01926,0.01926,0.15409,0.01926,0.20224,0.08667,0.04815,0.08667,0.00000,0.00000,0.03852,0.20224,0.10594,0.06741,0.06741,0.01926,0.00000,0.00000,0.10594,0.06741,0.05778,0.00000,0.04815,0.20224,0.00000,0.06741,0.00000,0.08667,0.01926,0.04815,0.05778,0.04815,0.05778,0.01926,0.01926,0.04815,0.00000,0.00000,0.00000,0.04815,0.01926,0.00000,0.00000,0.12520,0.01926,0.00000,0.13483,0.01926,0.09631,0.04815,0.00000,0.17335,0.00000,0.01926,0.01926,0.14446,0.06741,0.00000,0.06741,0.30818,0.03852,0.06741,0.00000,0.00000,0.00000,0.08667,0.09631,0.14446,0.04815,0.24076,0.05778,0.00000,0.06741,0.05778,0.01926,0.11557,0.08667,0.13483,0.00000,0.04815,0.06741,0.06741,0.01926,0.07704,0.00000,0.09631,0.06741,0.01926,0.33707,0.01926,0.00000,0.04815,0.01926,0.11557,0.03852,0.00000,0.04815,0.10594,0.01926,0.04815,0.11557,0.00000,0.04815,0.06741,0.09631,0.06741,0.05778,0.15409,0.00000,0.00000,0.00000,0.06741', 'https://images.pexels.com/photos/4221413/pexels-photo-4221413.jpeg?auto=compress&cs=tinysrgb&w=800', true, false, 'Ván sợi & gỗ thông đặc, sơn gốc nước đạt tiêu chuẩn an toàn trẻ em EN71', 'Giường Trẻ Em Kéo Dài Theo Độ Tuổi IKEA BUSUNGE 138-209cm', 6450000.00, 'giuong-tre-em-keo-dai-ikea-busunge', 16, 'https://images.pexels.com/photos/4221413/pexels-photo-4221413.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 11:58:56.251194', 42, 9, 200, 110, '/models/bed.glb', 'BED', 180);
INSERT INTO public.products VALUES (68, 'Trắng kem', NULL, 'Cũi đa năng cho bé sơ sinh đến 4 tuổi làm từ gỗ sồi/dẻ gai tự nhiên bền bỉ. Đáy cũi chỉnh được 2 độ cao an toàn, có thể tháo 1 bên thanh chắn khi bé biết tự trèo lên xuống thành giường nhỏ.', '138cm x 76cm x 88cm', 4590000.00, '0.07130,0.09167,0.02037,0.07130,0.15278,0.07130,0.13241,0.04074,0.02037,0.07130,0.02037,0.19353,0.02037,0.18334,0.06111,0.02037,0.09167,0.02037,0.09167,0.02037,0.08148,0.17315,0.07130,0.02037,0.09167,0.00000,0.02037,0.09167,0.20371,0.07130,0.07130,0.04074,0.02037,0.00000,0.16297,0.02037,0.02037,0.00000,0.05093,0.09167,0.05093,0.00000,0.05093,0.00000,0.19353,0.05093,0.04074,0.00000,0.13241,0.05093,0.07130,0.05093,0.10186,0.00000,0.14260,0.21390,0.07130,0.00000,0.00000,0.12223,0.00000,0.05093,0.07130,0.04074,0.05093,0.02037,0.00000,0.24445,0.05093,0.02037,0.07130,0.13241,0.05093,0.00000,0.05093,0.15278,0.02037,0.00000,0.02037,0.09167,0.02037,0.07130,0.11204,0.13241,0.00000,0.02037,0.02037,0.00000,0.28520,0.07130,0.04074,0.11204,0.16297,0.00000,0.05093,0.05093,0.07130,0.07130,0.00000,0.08148,0.04074,0.00000,0.02037,0.17315,0.27501,0.09167,0.02037,0.02037,0.02037,0.18334,0.02037,0.06111,0.07130,0.07130,0.02037,0.00000,0.00000,0.02037,0.00000,0.07130,0.10186,0.02037,0.00000,0.02037,0.00000,0.05093,0.02037,0.07130', 'https://images.pexels.com/photos/3875085/pexels-photo-3875085.jpeg?auto=compress&cs=tinysrgb&w=800', true, false, 'Gỗ dẻ gai/thông tự nhiên chứng nhận FSC, sơn bóng acrylic không độc hại', 'Cũi & Giường Em Bé Gỗ Sồi Tự Nhiên IKEA SUNDVIK 70x132cm', 5200000.00, 'cui-giuong-em-be-go-soi-ikea-sundvik', 20, 'https://images.pexels.com/photos/3875085/pexels-photo-3875085.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 11:58:56.251194', 26, 9, 200, 110, '/models/bed.glb', 'BED', 180);
INSERT INTO public.products VALUES (41, 'Nâu sồi cổ điển', NULL, 'Sản phẩm lấy cảm hứng từ bàn thợ mộc cổ điển Bắc Âu. Lớp gỗ sồi thật dày 3mm ghép ván dài trên cốt gỗ cứng tạo vẻ ngoài như một tấm ván nguyên khối nhưng chống cong vênh co ngót tuyệt vời trong khí hậu nóng ẩm.', '220cm x 100cm x 75cm', 20500000.00, '0.09345,0.11421,0.11421,0.02077,0.13498,0.05191,0.05191,0.00000,0.09345,0.02077,0.02077,0.00000,0.09345,0.36340,0.04153,0.00000,0.02077,0.02077,0.02077,0.13498,0.09345,0.11421,0.05191,0.00000,0.09345,0.02077,0.06230,0.11421,0.25957,0.07268,0.00000,0.02077,0.07268,0.00000,0.21804,0.02077,0.16613,0.07268,0.05191,0.12460,0.00000,0.05191,0.02077,0.05191,0.12460,0.10383,0.06230,0.05191,0.06230,0.00000,0.06230,0.00000,0.00000,0.05191,0.00000,0.02077,0.05191,0.00000,0.05191,0.07268,0.04153,0.00000,0.05191,0.02077,0.00000,0.06230,0.04153,0.05191,0.00000,0.04153,0.00000,0.09345,0.07268,0.02077,0.05191,0.06230,0.10383,0.09345,0.00000,0.07268,0.00000,0.07268,0.11421,0.07268,0.05191,0.02077,0.04153,0.02077,0.12460,0.02077,0.07268,0.09345,0.04153,0.00000,0.05191,0.13498,0.29072,0.07268,0.04153,0.12460,0.00000,0.04153,0.07268,0.05191,0.29072,0.04153,0.00000,0.05191,0.02077,0.16613,0.11421,0.02077,0.04153,0.02077,0.02077,0.00000,0.00000,0.04153,0.00000,0.10383,0.10383,0.02077,0.17651,0.14536,0.00000,0.07268,0.05191,0.07268', 'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80', true, true, 'Chân gỗ sồi tự nhiên nguyên khối, mặt bàn ván sồi dày phủ dầu cứng', 'Bàn Ăn Gỗ Sồi Mỹ Mặt Ghép Thanh IKEA MÖRBYLÅNGA 220cm', 22900000.00, 'ban-an-go-soi-my-ikea-morbylanga-220', 6, 'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80', '2026-12-29 11:58:56.251194', 79, 2, 90, 76, '/models/table.glb', 'DINING_TABLE', 180);
INSERT INTO public.products VALUES (72, 'Trắng bóng gương + Vân sồi', NULL, 'Giải pháp tủ bếp chữ L hiện đại chống nước 100% với thùng tủ dưới nhựa đặc Picomat chống mối mọt, cánh Acrylic bóng gương không đường line An Cường, kết hợp mặt đá thạch anh Vicostone vân mây chống ố và phụ kiện nâng Blum.', '360cm x 60cm x 235cm (Bếp dưới cao 85cm)', 32900000.00, '0.00916,0.12819,0.00916,0.12362,0.06868,0.07783,0.20145,0.10072,0.02747,0.02747,0.12362,0.00000,0.16482,0.14193,0.05952,0.05036,0.10988,0.02747,0.08699,0.12362,0.11904,0.10072,0.05952,0.01831,0.09157,0.02289,0.05494,0.01831,0.08699,0.10530,0.02289,0.05952,0.01831,0.00000,0.18313,0.05952,0.15566,0.03663,0.04578,0.02289,0.00000,0.00916,0.10988,0.13735,0.11446,0.20145,0.14193,0.05494,0.25181,0.00916,0.09157,0.05494,0.00000,0.00000,0.05494,0.02289,0.04578,0.00000,0.10988,0.05036,0.00000,0.01831,0.00000,0.04578,0.00916,0.14651,0.00000,0.11904,0.00000,0.08699,0.18313,0.09615,0.13277,0.05036,0.06868,0.00000,0.00000,0.00916,0.02289,0.00000,0.06868,0.05036,0.06868,0.13277,0.04578,0.02747,0.00000,0.07783,0.04121,0.01831,0.10988,0.16024,0.06868,0.03205,0.02289,0.06868,0.20145,0.06410,0.02289,0.10988,0.06868,0.17856,0.11446,0.05036,0.15566,0.07325,0.07783,0.03663,0.05494,0.07325,0.05036,0.03205,0.00916,0.05036,0.05494,0.00000,0.09157,0.05952,0.00000,0.03205,0.17856,0.04121,0.06868,0.04578,0.09157,0.15566,0.11446,0.05036', 'https://images.pexels.com/photos/4030055/pexels-photo-4030055.jpeg?auto=compress&cs=tinysrgb&w=800', true, true, 'Thùng nhựa PVC Picomat, cánh Acrylic An Cường, đá Vicostone, ray Blum', 'Hệ Tủ Bếp Chữ L Nhựa Đặc Picomat Cánh Acrylic Kịch Trần 3.6m', 36500000.00, 'he-tu-bep-chu-l-picomat-acrylic-360', 5, 'https://images.pexels.com/photos/4030055/pexels-photo-4030055.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 10:59:42.502768', 195, 10, 60, 235, NULL, NULL, 360);
INSERT INTO public.products VALUES (63, 'Nâu ấm Acacia', NULL, 'Ghế bành thư giãn ngoài trời có cơ chế điều chỉnh tựa lưng 5 góc độ tiện lợi khi đọc sách hoặc tắm nắng sân thượng. Gỗ keo cứng cáp phủ nhiều lớp dầu bảo vệ chống tia UV và ẩm mốc.', '62cm x 65cm x 82cm', 2990000.00, '0.09009,0.13014,0.14015,0.02002,0.06006,0.09009,0.09009,0.04004,0.02002,0.02002,0.07007,0.05005,0.14015,0.02002,0.04004,0.09009,0.27028,0.11012,0.09009,0.04004,0.08008,0.02002,0.07007,0.00000,0.07007,0.00000,0.00000,0.06006,0.11012,0.09009,0.00000,0.05005,0.14015,0.07007,0.14015,0.00000,0.21022,0.00000,0.05005,0.07007,0.00000,0.02002,0.04004,0.05005,0.22023,0.00000,0.09009,0.10011,0.04004,0.06006,0.02002,0.05005,0.00000,0.10011,0.00000,0.00000,0.07007,0.15016,0.02002,0.11012,0.02002,0.00000,0.05005,0.04004,0.00000,0.00000,0.00000,0.05005,0.00000,0.06006,0.07007,0.04004,0.19020,0.00000,0.10011,0.00000,0.06006,0.21022,0.00000,0.00000,0.00000,0.02002,0.11012,0.07007,0.05005,0.25026,0.13014,0.06006,0.12013,0.06006,0.04004,0.11012,0.00000,0.00000,0.17018,0.12013,0.21022,0.07007,0.00000,0.07007,0.00000,0.02002,0.02002,0.07007,0.19020,0.12013,0.00000,0.00000,0.04004,0.14015,0.06006,0.02002,0.00000,0.02002,0.02002,0.00000,0.00000,0.05005,0.00000,0.05005,0.10011,0.08008,0.00000,0.12013,0.00000,0.19020,0.15016,0.11012', 'https://images.pexels.com/photos/12715508/pexels-photo-12715508.jpeg?auto=compress&cs=tinysrgb&w=800', true, false, 'Gỗ keo Acacia đặc sơn phủ bảo vệ đa lớp ngoài trời, chốt thép không gỉ', 'Ghế Bành Sân Vườn Gỗ Keo Ngả Lưng 5 Nấc IKEA ÄPPLARÖ', 3490000.00, 'ghe-banh-san-vuon-go-keo-ikea-applaro', 18, 'https://images.pexels.com/photos/12715508/pexels-photo-12715508.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 10:59:42.502768', 11.2, 8, 65, 82, '/models/furniture/lounge_chair/scene.gltf', 'SOFA', 62);
INSERT INTO public.products VALUES (57, 'Nâu da bò nhám', NULL, 'Ghế đơn tiếp khách bọc da lộn cao cấp kết hợp khung chân gỗ tần bì sẫm màu, tạo cảm giác ấm cúng và sang trọng cho góc phòng khách, phòng ngủ master hoặc phòng làm việc giám đốc.', '74cm x 78cm x 82cm', 6500000.00, '0.00000,0.05875,0.05875,0.00000,0.11750,0.04896,0.03917,0.09792,0.06854,0.08813,0.05875,0.04896,0.06854,0.00000,0.08813,0.03917,0.03917,0.06854,0.03917,0.03917,0.03917,0.03917,0.04896,0.00000,0.08813,0.00000,0.00000,0.01958,0.09792,0.08813,0.06854,0.00000,0.00000,0.15667,0.24479,0.00000,0.33292,0.01958,0.08813,0.00000,0.04896,0.01958,0.01958,0.04896,0.04896,0.04896,0.03917,0.00000,0.07833,0.00000,0.01958,0.00000,0.00000,0.00000,0.13708,0.00000,0.05875,0.04896,0.01958,0.11750,0.01958,0.04896,0.00000,0.05875,0.00000,0.00000,0.00000,0.18604,0.00000,0.01958,0.04896,0.23500,0.06854,0.08813,0.11750,0.22521,0.20563,0.04896,0.00000,0.06854,0.00000,0.17625,0.25458,0.06854,0.03917,0.03917,0.00000,0.00000,0.08813,0.01958,0.10771,0.08813,0.06854,0.00000,0.00000,0.13708,0.17625,0.08813,0.00000,0.04896,0.00000,0.00000,0.01958,0.03917,0.17625,0.06854,0.00000,0.11750,0.03917,0.11750,0.07833,0.00000,0.14688,0.09792,0.03917,0.00000,0.00000,0.01958,0.04896,0.15667,0.11750,0.00000,0.00000,0.11750,0.00000,0.19583,0.00000,0.08813', 'https://www.course-api.com/images/store/product-16.jpeg', true, false, 'Da lộn Microfiber chống xước, đệm mút D40, khung chân gỗ tần bì', 'Ghế Bành Bọc Da Lộn Cao Cấp Suede Lounge Chair', 7400000.00, 'ghe-banh-boc-da-lon-suede-lounge-chair', 14, 'https://www.course-api.com/images/store/product-16.jpeg', '2026-12-29 10:59:42.502768', 16, 6, 78, 82, '/models/furniture/lounge_chair/scene.gltf', 'SOFA', 74);
INSERT INTO public.products VALUES (16, 'Đen + Gỗ tự nhiên', NULL, 'Ghế bar cao 76cm với chân xoay 360 độ bằng cơ chế biến xoong khí tiêu chuẩn Nhật, vận hành êm ru. Đệm da PU tháo gỡ dễ vệ sinh, tay ghế ôm lưng ôm tròn. Phù hợp quầy bar tại gia đình, quán cà phê và bếp mở.', '42cm x 42cm x 105cm', 4250000.00, '0.02272,0.03975,0.03975,0.05679,0.03407,0.15333,0.01136,0.00000,0.01136,0.05111,0.03975,0.05679,0.19876,0.27827,0.03407,0.02272,0.01136,0.03975,0.05111,0.21012,0.02272,0.03407,0.03975,0.00000,0.00000,0.01136,0.00000,0.02272,0.13061,0.07383,0.00000,0.09654,0.05111,0.00000,0.20444,0.01136,0.22716,0.07950,0.02839,0.02839,0.00000,0.03975,0.02839,0.22716,0.07950,0.16469,0.11358,0.05111,0.21580,0.01136,0.05679,0.00000,0.00000,0.00000,0.03975,0.09086,0.02839,0.00000,0.00000,0.03975,0.00000,0.02272,0.00000,0.10222,0.00000,0.00000,0.00000,0.02839,0.00000,0.06815,0.00000,0.00000,0.16469,0.03975,0.05111,0.06247,0.03975,0.02272,0.02839,0.00000,0.00000,0.11926,0.11358,0.11926,0.05679,0.02272,0.00000,0.05679,0.09086,0.03407,0.01136,0.10790,0.02839,0.02839,0.08518,0.09086,0.13629,0.06815,0.02272,0.03407,0.06815,0.02839,0.05111,0.03407,0.40888,0.02272,0.00000,0.00000,0.01136,0.13061,0.01136,0.10790,0.00000,0.14197,0.05679,0.02839,0.01136,0.02272,0.03407,0.05111,0.17037,0.05111,0.00000,0.02839,0.11358,0.18172,0.08518,0.05111', 'https://images.unsplash.com/photo-1551298370-9d3d53740c72?auto=format&fit=crop&w=800&q=80', true, false, 'Chân thép sơn đen tĩnh điện, trụ gỗ sồi, đệm da PU mềm', 'Ghế Bar Cao Trụ Gỗ + Đệm Da Xoay 360 Độ Luxbar', 4900000.00, 'ghe-bar-cao-tru-go-dem-da-xoay-luxbar', 30, 'https://images.unsplash.com/photo-1551298370-9d3d53740c72?auto=format&fit=crop&w=800&q=80', '2026-12-02 01:12:56.264719', 9, 6, 42, 105, '/models/furniture/bar_stool/scene.gltf', 'DINING_TABLE', 42);
INSERT INTO public.products VALUES (55, 'Nâu Cognac + Đen', NULL, 'Phiên bản ghế bar cao 76cm đồng bộ với bộ sưu tập JONSTRUP, có thanh gác chân thép chắc chắn sơn đen mờ. Phù hợp với đảo bếp cao 90-105cm, quầy bar gia đình hoặc không gian cafe tối giản.', '44cm x 50cm x 99cm (Cao ngồi 76cm)', 2290000.00, '0.03762,0.05643,0.03762,0.00000,0.08465,0.09405,0.03762,0.00000,0.01881,0.08465,0.10346,0.00000,0.15048,0.31977,0.10346,0.04703,0.05643,0.03762,0.19751,0.27275,0.03762,0.12227,0.10346,0.00000,0.00000,0.01881,0.01881,0.01881,0.09405,0.17870,0.01881,0.09405,0.03762,0.01881,0.17870,0.06584,0.26334,0.01881,0.04703,0.00000,0.01881,0.04703,0.01881,0.04703,0.00000,0.04703,0.05643,0.06584,0.03762,0.03762,0.01881,0.00000,0.00000,0.00000,0.06584,0.03762,0.01881,0.00000,0.01881,0.06584,0.00000,0.03762,0.00000,0.12227,0.00000,0.04703,0.04703,0.08465,0.00000,0.06584,0.00000,0.06584,0.06584,0.18810,0.04703,0.14108,0.13167,0.09405,0.00000,0.03762,0.00000,0.16929,0.19751,0.17870,0.03762,0.01881,0.05643,0.04703,0.06584,0.01881,0.10346,0.08465,0.09405,0.00000,0.00000,0.06584,0.08465,0.06584,0.00000,0.12227,0.03762,0.00000,0.01881,0.09405,0.03762,0.06584,0.04703,0.00000,0.01881,0.18810,0.11286,0.04703,0.00000,0.14108,0.01881,0.00000,0.03762,0.00000,0.03762,0.04703,0.09405,0.03762,0.00000,0.10346,0.00000,0.20691,0.01881,0.17870', 'https://images.unsplash.com/photo-1551298370-9d3d53740c72?auto=format&fit=crop&w=800&q=80', true, false, 'Đệm da PU Cognac chống thấm, khung chân thép sơn tĩnh điện đen mờ', 'Ghế Bar Quầy Bếp Bọc Da Cognac JYSK JONSTRUP High Stool', 2650000.00, 'ghe-bar-quay-bep-jysk-jonstrup-high-stool', 32, 'https://images.unsplash.com/photo-1551298370-9d3d53740c72?auto=format&fit=crop&w=800&q=80', '2026-12-29 10:59:42.502768', 7.2, 6, 50, 99, '/models/furniture/bar_stool/scene.gltf', 'DINING_TABLE', 44);
INSERT INTO public.products VALUES (15, 'Nâu tự nhiên + Đen', NULL, 'Ghế ăn gỗ sồi trắng tự nhiên với khung gia công CNC thay thế thông thường. Đệm ngồi bọc da Nappa dày 6cm có độ đàn hồi cao, giữ dáng ngồi lâu dài mà không xẹp lún. Chân ghế được gia cường bằng nối thang ngang giúp chịu tải tối đa 120kg, phù hợp cho bàn ăn 6-8 người.', '46cm x 52cm x 82cm', 2750000.00, '0.00795,0.10331,0.02384,0.00000,0.07549,0.04768,0.00000,0.00000,0.00795,0.00795,0.05165,0.01987,0.25429,0.25429,0.02384,0.01589,0.05960,0.05165,0.05960,0.03973,0.08344,0.03179,0.06755,0.00000,0.00000,0.00000,0.02781,0.00795,0.22251,0.09139,0.09933,0.05960,0.13907,0.09933,0.25429,0.09139,0.20264,0.03576,0.01987,0.01987,0.01987,0.03179,0.00795,0.07947,0.05960,0.23840,0.11125,0.01589,0.17085,0.01589,0.06755,0.01987,0.00000,0.00795,0.12317,0.00000,0.05563,0.01987,0.01987,0.02781,0.00000,0.01589,0.00795,0.13509,0.01589,0.04768,0.00000,0.03973,0.00795,0.10728,0.03576,0.14304,0.25429,0.05563,0.04768,0.01987,0.05563,0.02781,0.11920,0.00000,0.00795,0.05563,0.07549,0.20661,0.01589,0.02384,0.02384,0.02781,0.17085,0.00795,0.07947,0.09536,0.02781,0.04768,0.00000,0.02781,0.05563,0.13907,0.00000,0.00795,0.11920,0.00000,0.08741,0.00795,0.19469,0.01589,0.00000,0.00000,0.08741,0.07947,0.03576,0.04768,0.00000,0.09536,0.05563,0.01987,0.04768,0.03973,0.01987,0.04768,0.18675,0.00795,0.00000,0.05563,0.11920,0.22648,0.01589,0.03576', 'https://images.unsplash.com/photo-1592078615290-033ee584e267?auto=format&fit=crop&w=800&q=80,https://images.unsplash.com/photo-1503602642458-232111445657?auto=format&fit=crop&w=800&q=80', true, true, 'Gỗ sồi trắng tự nhiên, da Nappa Ý, đệm mút D35', 'Ghế Ăn Gỗ Sồi Tự Nhiên Bọc Da Nệm Đệm Nordic Chair', 3200000.00, 'ghe-an-go-soi-boc-da-nem-nordic', 45, 'https://images.unsplash.com/photo-1592078615290-033ee584e267?auto=format&fit=crop&w=800&q=80', '2026-12-02 01:12:56.264719', 7.5, 6, 52, 82, '/models/furniture/dining_chair/scene.gltf', 'DINING_TABLE', 46);
INSERT INTO public.products VALUES (62, 'Nâu gỗ keo + Đen', NULL, 'Bộ bàn trà ban công nhỏ gọn gồm 1 bàn 55x54cm và 2 ghế gấp gọn giúp tiết kiệm tối đa diện tích chung cư. Nan gỗ keo xử lý sơn ngoài trời kết hợp khung thép sơn tĩnh điện chống gỉ sét dưới mưa nắng.', 'Bàn: 55x54x70cm; Ghế: 39x40x79cm', 2090000.00, '0.03636,0.07271,0.09998,0.01818,0.01818,0.10907,0.31812,0.01818,0.01818,0.01818,0.01818,0.04545,0.00000,0.06362,0.07271,0.05453,0.01818,0.03636,0.27267,0.05453,0.03636,0.01818,0.09089,0.03636,0.00000,0.01818,0.06362,0.18178,0.01818,0.06362,0.01818,0.09089,0.00000,0.08180,0.12725,0.06362,0.24540,0.12725,0.04545,0.04545,0.06362,0.04545,0.03636,0.13634,0.00000,0.01818,0.03636,0.00000,0.05453,0.09998,0.14542,0.01818,0.00000,0.01818,0.00000,0.00000,0.08180,0.08180,0.00000,0.09998,0.01818,0.00000,0.04545,0.01818,0.00000,0.06362,0.00000,0.04545,0.01818,0.03636,0.00000,0.13634,0.10907,0.10907,0.06362,0.00000,0.07271,0.10907,0.00000,0.00000,0.00000,0.03636,0.05453,0.08180,0.04545,0.27267,0.22723,0.05453,0.16360,0.06362,0.09998,0.06362,0.00000,0.03636,0.00000,0.04545,0.06362,0.06362,0.06362,0.08180,0.04545,0.00000,0.01818,0.08180,0.23631,0.06362,0.00000,0.00000,0.01818,0.17269,0.14542,0.06362,0.00000,0.12725,0.08180,0.01818,0.01818,0.06362,0.00000,0.04545,0.01818,0.07271,0.00000,0.00000,0.08180,0.19996,0.15451,0.08180', 'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80', true, true, 'Nan gỗ keo Acacia đặc phủ sơn ngoài trời, khung thép sơn bột polyester', 'Bộ Bàn Ghế Ban Công Gấp Gọn Gỗ Keo IKEA TÄRNÖ (Bàn + 2 Ghế)', 2450000.00, 'bo-ban-ghe-ban-cong-gap-gon-ikea-tarno', 28, 'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80', '2026-12-29 10:59:42.502768', 13.5, 8, 54, 70, '/models/furniture/outdoor_set/scene.gltf', 'DINING_TABLE', 55);
INSERT INTO public.products VALUES (54, 'Xám + Chân sồi', NULL, 'Dòng ghế ăn Bắc Âu được ưa chuộng nhờ dáng vỏ sò ôm lưng nhẹ nhàng, mặt ngồi bọc vải polyester êm ái dễ lau chùi. Chân thép sơn tĩnh điện giả vân gỗ sồi giúp vừa mang nét ấm áp của gỗ vừa chống mối mọt tuyệt đối.', '44cm x 53cm x 87cm', 1590000.00, '0.06635,0.05429,0.13873,0.00000,0.09651,0.10857,0.03619,0.11460,0.10254,0.01206,0.01206,0.00000,0.18095,0.21714,0.02413,0.00000,0.01206,0.03619,0.12667,0.12064,0.08444,0.13873,0.04222,0.00000,0.01206,0.02413,0.01206,0.01206,0.08444,0.10857,0.16286,0.15079,0.04222,0.03619,0.24127,0.00000,0.31968,0.03016,0.03016,0.03016,0.03016,0.06032,0.01206,0.15079,0.03016,0.15079,0.12064,0.03016,0.20508,0.01206,0.07841,0.00000,0.07238,0.00000,0.12667,0.01206,0.00000,0.06032,0.00000,0.07238,0.03619,0.00000,0.01206,0.07841,0.03016,0.07238,0.00000,0.04222,0.04825,0.07238,0.00000,0.08444,0.20508,0.01206,0.03016,0.03016,0.04222,0.07841,0.00000,0.01206,0.00000,0.00000,0.21714,0.18095,0.00000,0.04222,0.01206,0.00000,0.04222,0.01206,0.06032,0.13270,0.03016,0.03619,0.03016,0.03016,0.12667,0.07841,0.00000,0.09048,0.06032,0.00000,0.05429,0.13873,0.13873,0.02413,0.09048,0.04222,0.02413,0.07238,0.08444,0.10254,0.00000,0.10254,0.06032,0.01206,0.01206,0.06635,0.03016,0.03016,0.21714,0.03619,0.03016,0.04222,0.13270,0.09048,0.01206,0.08444', 'https://images.pexels.com/photos/32562036/pexels-photo-32562036/free-photo-of-minimalist-white-chair-against-neutral-backdrop.jpeg?auto=compress&cs=tinysrgb&w=800', true, false, 'Vỏ đệm mút bọc vải Polyester/da PU, chân thép sơn tĩnh điện vân sồi', 'Ghế Ăn Bọc Nỉ Chân Thép Vân Gỗ JYSK JONSTRUP', 1850000.00, 'ghe-an-boc-ni-chan-thep-jysk-jonstrup', 40, 'https://images.pexels.com/photos/32562036/pexels-photo-32562036/free-photo-of-minimalist-white-chair-against-neutral-backdrop.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 10:59:42.502768', 5.8, 6, 53, 87, '/models/furniture/dining_chair/scene.gltf', 'DINING_TABLE', 44);
INSERT INTO public.products VALUES (69, 'Gỗ thông + Trắng', NULL, 'Hệ khung gỗ thông thiết kế rãnh trượt kèm 6 hộp nhựa PP an toàn tháo lắp nhẹ nhàng giúp trẻ tự hình thành thói quen phân loại và dọn dẹp đồ chơi. Chiều cao 56cm vừa tầm với của bé mầm non và tiểu học.', '99cm x 44cm x 56cm', 2590000.00, '0.04883,0.05860,0.10744,0.05860,0.07814,0.04883,0.06837,0.00000,0.01953,0.01953,0.06837,0.09767,0.10744,0.01953,0.05860,0.11720,0.01953,0.01953,0.01953,0.01953,0.03907,0.09767,0.06837,0.00000,0.01953,0.01953,0.01953,0.08790,0.01953,0.06837,0.01953,0.03907,0.19534,0.00000,0.11720,0.03907,0.03907,0.04883,0.00000,0.20511,0.00000,0.04883,0.03907,0.04883,0.04883,0.11720,0.03907,0.00000,0.03907,0.01953,0.03907,0.00000,0.00000,0.00000,0.09767,0.08790,0.10744,0.01953,0.00000,0.08790,0.03907,0.00000,0.06837,0.01953,0.00000,0.06837,0.05860,0.23441,0.01953,0.01953,0.18557,0.09767,0.04883,0.15627,0.04883,0.11720,0.00000,0.13674,0.04883,0.00000,0.00000,0.06837,0.01953,0.19534,0.04883,0.06837,0.01953,0.01953,0.08790,0.12697,0.15627,0.10744,0.19534,0.00000,0.01953,0.04883,0.11720,0.06837,0.03907,0.05860,0.04883,0.04883,0.06837,0.06837,0.37114,0.03907,0.06837,0.11720,0.01953,0.24417,0.08790,0.01953,0.04883,0.09767,0.06837,0.00000,0.20511,0.01953,0.00000,0.06837,0.09767,0.01953,0.01953,0.18557,0.00000,0.09767,0.00000,0.11720', 'https://images.pexels.com/photos/17495866/pexels-photo-17495866/free-photo-of-orange-kids-bedroom.jpeg?auto=compress&cs=tinysrgb&w=800', true, true, 'Khung gỗ thông tự nhiên, hộp nhựa Polypropylene tái chế an toàn BPA-free', 'Kệ Lưu Trữ Đồ Chơi Trẻ Em 6 Khay Nhựa IKEA TROFAST', 2950000.00, 'ke-luu-tru-do-choi-tre-em-ikea-trofast', 34, 'https://images.pexels.com/photos/17495866/pexels-photo-17495866/free-photo-of-orange-kids-bedroom.jpeg?auto=compress&cs=tinysrgb&w=800', '2026-12-29 10:59:42.502768', 17, 9, 44, 56, '/models/furniture/wood_shelf/scene.gltf', 'BOOKSHELF', 99);
INSERT INTO public.products VALUES (49, 'Trắng tinh tế', NULL, 'Kệ vuông 8 ô đối xứng có thể đặt đứng làm kệ sách hoặc đặt nằm ngang làm kệ tivi kiêm vách ngăn phòng khách. Khung dày 3.5cm chắc chắn, chịu tải 13kg mỗi ô, tương thích các giỏ mây và hộp vải đựng đồ chuẩn 33x33cm.', '77cm x 39cm x 147cm', 3690000.00, '0.00000,0.10663,0.03877,0.10663,0.03877,0.06786,0.19387,0.06786,0.01939,0.03877,0.15510,0.11632,0.04847,0.00000,0.07755,0.00000,0.10663,0.03877,0.06786,0.01939,0.09694,0.01939,0.04847,0.13571,0.17449,0.01939,0.16479,0.03877,0.17449,0.11632,0.06786,0.03877,0.00000,0.03877,0.11632,0.05816,0.08724,0.00000,0.14541,0.00000,0.00000,0.00000,0.03877,0.00000,0.04847,0.00000,0.10663,0.00000,0.05816,0.00000,0.01939,0.04847,0.00000,0.00000,0.03877,0.00000,0.18418,0.00000,0.03877,0.11632,0.00000,0.03877,0.11632,0.06786,0.01939,0.00000,0.00000,0.04847,0.00000,0.01939,0.06786,0.19387,0.10663,0.23265,0.09694,0.06786,0.00000,0.08724,0.00000,0.03877,0.09694,0.13571,0.00000,0.06786,0.05816,0.05816,0.01939,0.01939,0.08724,0.03877,0.30050,0.11632,0.01939,0.13571,0.01939,0.06786,0.06786,0.12602,0.03877,0.08724,0.00000,0.06786,0.01939,0.00000,0.28112,0.10663,0.01939,0.06786,0.01939,0.11632,0.16479,0.04847,0.09694,0.16479,0.06786,0.00000,0.03877,0.01939,0.06786,0.08724,0.09694,0.01939,0.01939,0.04847,0.01939,0.15510,0.04847,0.06786', 'https://www.course-api.com/images/store/product-7.jpeg', true, false, 'Khung gỗ lõi tổ ong siêu nhẹ bền lực, phủ sơn acrylic mờ chống trầy', 'Kệ Vuông Đa Năng 4x2 Ô Ngăn Phòng IKEA KALLAX', 4200000.00, 'ke-vuong-da-nang-4x2-o-ikea-kallax', 25, 'https://www.course-api.com/images/store/product-7.jpeg', '2026-12-29 10:59:42.502248', 29, 4, 39, 147, '/models/furniture/wood_shelf/scene.gltf', 'BOOKSHELF', 77);
INSERT INTO public.products VALUES (20, 'Vàng đồng cổ', NULL, 'Gương tròn khung đồng đúc thủ công hoạ tiết lá cây, mặt gương phủ lớp chống xước phản xạ cao cấp. Treo tường phòng khách, phòng ngủ hoặc dùng đặt bàn trang điểm. Chất liệu đồng thật sẽ tạo lớp patina tự nhiên theo thời gian.', 'Đường kính 80cm x Dày 3cm', 1950000.00, '0.02781,0.13440,0.04635,0.00000,0.21319,0.02317,0.02781,0.00000,0.01854,0.01854,0.04171,0.00000,0.15294,0.07415,0.02781,0.00927,0.00927,0.04171,0.09269,0.06488,0.18538,0.01854,0.03244,0.03244,0.04635,0.04171,0.05561,0.05561,0.17611,0.04171,0.02317,0.06025,0.00000,0.03244,0.28734,0.09269,0.17148,0.06952,0.00000,0.14831,0.02317,0.00000,0.00927,0.04171,0.00000,0.09269,0.16684,0.00000,0.25953,0.05098,0.06488,0.00000,0.00000,0.02317,0.03244,0.02317,0.05098,0.00000,0.13440,0.04171,0.04635,0.03244,0.02317,0.05561,0.00000,0.08342,0.04171,0.12050,0.02317,0.10196,0.00000,0.05098,0.27807,0.00000,0.02317,0.00000,0.00927,0.13904,0.02317,0.03244,0.01854,0.10659,0.06025,0.16221,0.02317,0.00927,0.01854,0.00927,0.08806,0.01854,0.08342,0.13440,0.04171,0.19465,0.00000,0.03244,0.09733,0.05561,0.11586,0.09733,0.11586,0.02317,0.04171,0.00927,0.22709,0.07415,0.03244,0.05561,0.00927,0.11586,0.06025,0.03244,0.05561,0.16221,0.18075,0.00927,0.00927,0.05561,0.00000,0.04171,0.11586,0.00000,0.03244,0.01854,0.18538,0.04171,0.01854,0.08806', 'https://images.unsplash.com/photo-1618220179428-22790b461013?auto=format&fit=crop&w=800&q=80', true, false, 'Đồng thật đúc thủ công, kính gương cường lực trong', 'Gương Trang Trí Khung Tròn Vàng Đồng Boho Decor 80cm', 2350000.00, 'guong-trang-tri-khung-tron-vang-dong-boho', 26, 'https://images.unsplash.com/photo-1618220179428-22790b461013?auto=format&fit=crop&w=800&q=80', '2026-12-02 01:12:56.264719', 6.2, 7, 3, 80, '/models/furniture/mirror_decor/scene.gltf', NULL, 80);
INSERT INTO public.products VALUES (61, 'Trắng gốm + Xanh lá', NULL, 'Cây xanh nội thất Monstera kết hợp bộ bình gốm sứ thủ công phong cách Japandi, mang sắc xanh tươi mát và sự cân bằng thiên nhiên vào góc sofa hoặc bàn trà.', '35cm x 35cm x 95cm', 950000.00, '0.00000,0.08270,0.03675,0.00000,0.05513,0.30322,0.01838,0.05513,0.01838,0.01838,0.03675,0.00000,0.03675,0.08270,0.05513,0.03675,0.00000,0.01838,0.01838,0.01838,0.03675,0.03675,0.04594,0.04594,0.00000,0.01838,0.00000,0.11945,0.32160,0.08270,0.00000,0.11026,0.00000,0.08270,0.11026,0.12864,0.10107,0.10107,0.04594,0.09189,0.00000,0.00000,0.00000,0.19296,0.00000,0.00000,0.03675,0.01838,0.05513,0.00000,0.03675,0.00000,0.00000,0.00000,0.00000,0.00000,0.04594,0.09189,0.01838,0.06432,0.00000,0.00000,0.00000,0.01838,0.04594,0.12864,0.00000,0.09189,0.00000,0.03675,0.00000,0.05513,0.17458,0.06432,0.04594,0.00000,0.09189,0.13783,0.00000,0.03675,0.00000,0.08270,0.10107,0.19296,0.05513,0.08270,0.06432,0.03675,0.15621,0.19296,0.22972,0.31241,0.00000,0.00000,0.04594,0.11945,0.12864,0.06432,0.20215,0.23890,0.00000,0.00000,0.01838,0.00000,0.08270,0.12864,0.01838,0.04594,0.01838,0.14702,0.11026,0.01838,0.04594,0.00000,0.01838,0.01838,0.03675,0.03675,0.00000,0.06432,0.09189,0.00000,0.00000,0.06432,0.00000,0.00000,0.00000,0.11026', 'https://images.unsplash.com/photo-1578500351865-d6c3706f46bc?auto=format&fit=crop&w=800&q=80', true, false, 'Chậu gốm sứ tráng men mờ nung 1200°C, cây trang trí cao cấp kèm sỏi trắng', 'Bộ Chậu Cây Monstera & Bình Gốm Sứ Trang Trí Hanano', 1150000.00, 'bo-chau-cay-monstera-binh-gom-hanano', 38, 'https://images.unsplash.com/photo-1578500351865-d6c3706f46bc?auto=format&fit=crop&w=800&q=80', '2026-12-29 10:59:42.502768', 6.8, 7, 35, 95, '/models/furniture/plant/scene.gltf', 'FLOOR_LAMP', 35);
INSERT INTO public.products VALUES (18, 'Vàng champagne', NULL, 'Đèn chùm pha crystal 8 cánh với 4000 bóng LED tiết kiệm điện, ánh sáng vàng ấm 3000K tạo không gian lung linh. Đế thép sơn tĩnh điện chống rỉ, dây điện có thể điều chỉnh độ dài từ 30cm đến 150cm. Lắp đặt âm trần hoặc treo trần đều phù hợp.', 'Đường kính 60cm x Cao 30cm', 4950000.00, '0.18200,0.06705,0.06705,0.00000,0.05747,0.11494,0.04789,0.14368,0.03831,0.01916,0.01916,0.18200,0.21073,0.22031,0.08621,0.06705,0.01916,0.03831,0.18200,0.05747,0.14368,0.00000,0.06705,0.11494,0.14368,0.03831,0.13410,0.10537,0.17242,0.06705,0.01916,0.21073,0.05747,0.00000,0.13410,0.13410,0.16284,0.00000,0.03831,0.06705,0.06705,0.00000,0.01916,0.11494,0.09579,0.00000,0.03831,0.00000,0.13410,0.00000,0.01916,0.00000,0.03831,0.01916,0.09579,0.04789,0.09579,0.00000,0.01916,0.06705,0.00000,0.09579,0.00000,0.03831,0.00000,0.01916,0.00000,0.04789,0.01916,0.01916,0.04789,0.03831,0.11494,0.01916,0.09579,0.00000,0.00000,0.00000,0.00000,0.00000,0.07663,0.10537,0.09579,0.08621,0.00000,0.08621,0.01916,0.03831,0.08621,0.03831,0.07663,0.10537,0.00000,0.00000,0.11494,0.04789,0.08621,0.10537,0.00000,0.19157,0.04789,0.01916,0.01916,0.06705,0.05747,0.28736,0.10537,0.03831,0.01916,0.15326,0.22989,0.09579,0.00000,0.10537,0.01916,0.03831,0.00000,0.06705,0.00000,0.04789,0.09579,0.00000,0.00000,0.00000,0.04789,0.06705,0.11494,0.06705', 'https://images.unsplash.com/photo-1524484485831-a92ffc0de03f?auto=format&fit=crop&w=800&q=80', true, true, 'Pha crystal, thép sơn tĩnh điện, LED 3000K', 'Đèn Chùm Pha Crystal Hiện Đại 8 Cánh Luxxe', 5800000.00, 'den-chum-pha-crystal-8-canh-luxxe', 22, 'https://images.unsplash.com/photo-1524484485831-a92ffc0de03f?auto=format&fit=crop&w=800&q=80', '2026-12-02 01:04:45.343647', 4.5, 7, 60, 30, '/models/furniture/lamp/scene.gltf', 'FLOOR_LAMP', 60);
INSERT INTO public.products VALUES (14, 'Bạc kim loại & Đá trắng', '2026-09-04 20:04:45.662579', 'Đèn cây uốn vòm chân đế đá cẩm thạch trắng Carrara nguyên khối nặng 35kg vững chãi. Cần đèn inox 304 sáng bóng điều chỉnh vươn xa 2m.', '45cm x 45cm x 185cm', 5900000.00, '0.02271,0.27253,0.06813,0.00000,0.12491,0.05678,0.06813,0.05678,0.02271,0.04542,0.12491,0.00000,0.02271,0.26118,0.04542,0.04542,0.04542,0.07949,0.07949,0.10220,0.12491,0.09084,0.05678,0.05678,0.00000,0.00000,0.00000,0.04542,0.14762,0.07949,0.00000,0.04542,0.00000,0.06813,0.13627,0.09084,0.10220,0.00000,0.11356,0.00000,0.00000,0.00000,0.00000,0.17033,0.05678,0.00000,0.04542,0.00000,0.06813,0.00000,0.06813,0.00000,0.00000,0.00000,0.00000,0.00000,0.05678,0.00000,0.00000,0.07949,0.02271,0.00000,0.07949,0.04542,0.00000,0.10220,0.02271,0.05678,0.00000,0.02271,0.05678,0.02271,0.05678,0.02271,0.13627,0.02271,0.00000,0.00000,0.17033,0.15898,0.04542,0.02271,0.15898,0.07949,0.20440,0.02271,0.07949,0.09084,0.13627,0.04542,0.09084,0.23847,0.02271,0.05678,0.13627,0.14762,0.10220,0.12491,0.02271,0.02271,0.00000,0.00000,0.02271,0.00000,0.02271,0.07949,0.09084,0.13627,0.02271,0.15898,0.14762,0.10220,0.00000,0.00000,0.07949,0.00000,0.00000,0.05678,0.00000,0.27253,0.11356,0.02271,0.05678,0.00000,0.07949,0.19304,0.00000,0.13627', NULL, true, true, 'Inox 304 xước mờ, chân đế đá tự nhiên Carrara', 'Đèn Cây Đứng Vòm Cung Cần Inox Arco Luxury', 6800000.00, 'den-cay-dung-arco-lamp', 10, 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=800&q=80', '2026-12-29 15:21:38.453377', NULL, 1, 45, 185, '/models/furniture/lamp/scene.gltf', 'FLOOR_LAMP', 45);
INSERT INTO public.products VALUES (10, 'Mặt gỗ vàng nhạt - Khung trắng', '2026-09-04 19:16:06.830166', 'Bàn làm việc công thái học chuyển đổi linh hoạt tư thế đứng và ngồi. Động cơ kép Dual Motor êm ái dưới 45dB, bảng điều khiển cảm ứng ghi nhớ 4 vị trí độ cao, tích hợp cảm biến chống va chạm an toàn.', '140cm x 70cm (Độ cao nâng hạ 65cm - 125cm)', 8650000.00, '0.04866,0.04055,0.04461,0.07705,0.09327,0.04055,0.00000,0.02839,0.00811,0.01622,0.10543,0.06083,0.14598,0.08110,0.03244,0.05272,0.00811,0.10138,0.08516,0.07299,0.04055,0.07299,0.02028,0.06083,0.08516,0.00000,0.08516,0.05677,0.11354,0.03650,0.08110,0.06488,0.01622,0.05677,0.17437,0.08921,0.14193,0.02028,0.00811,0.00000,0.07705,0.02839,0.07299,0.13382,0.06894,0.30008,0.11354,0.02839,0.32847,0.00811,0.08110,0.08921,0.05677,0.00000,0.04055,0.02028,0.06083,0.02028,0.02839,0.04866,0.02839,0.02028,0.03650,0.05272,0.00811,0.01622,0.00000,0.05677,0.00000,0.08921,0.03650,0.08110,0.16626,0.02839,0.04866,0.00000,0.06083,0.04055,0.05677,0.08516,0.01622,0.15815,0.10543,0.11354,0.10138,0.05677,0.03650,0.08516,0.05677,0.02433,0.08110,0.11354,0.06488,0.00000,0.00811,0.08921,0.30008,0.08516,0.04461,0.10543,0.06083,0.02028,0.03650,0.11760,0.24331,0.08516,0.00000,0.00811,0.00811,0.16626,0.13787,0.04461,0.01622,0.12165,0.05677,0.03244,0.04866,0.13787,0.00000,0.06488,0.10949,0.04055,0.02028,0.05677,0.16221,0.04461,0.04055,0.04461', 'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=800&q=80', true, true, 'Mặt bàn gỗ sồi ghép thanh tự nhiên dày 25mm, khung thép cán nguội SPCC', 'Bàn Làm Việc Nâng Hạ Điện Tử Thông Minh SmartDesk Pro', 9800000.00, 'ban-lam-viec-nang-ha-dien-tu-smartdesk-pro', 16, 'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=800&q=80', '2026-12-29 11:58:56.248164', 42, 5, 70, 75, '/models/desk.glb', 'DESK', 140);
INSERT INTO public.products VALUES (7, 'Màu gỗ sồi sáng tự nhiên', '2026-09-04 19:16:06.822603', 'Thiết kế gầm thấp phong cách Zen Nhật Bản. Từng đường nét mộng gỗ tinh xảo, tôn vinh sắc vàng ấm áp của gỗ sồi tự nhiên. Đầu giường có hộc để sách và tích hợp cổng sạc USB tiện dụng.', '160cm x 200cm (Lọt lòng đệm)', 13200000.00, '0.01194,0.08361,0.02389,0.00000,0.12541,0.02986,0.02389,0.08958,0.01194,0.01194,0.01194,0.00000,0.10750,0.34638,0.08958,0.04180,0.04180,0.02389,0.04180,0.07764,0.08361,0.01194,0.02986,0.02389,0.04180,0.01194,0.11347,0.04778,0.23291,0.09555,0.00000,0.03583,0.01194,0.01194,0.18513,0.11944,0.07167,0.06569,0.01194,0.01194,0.00000,0.02986,0.05972,0.03583,0.02986,0.08958,0.11944,0.02986,0.20902,0.05375,0.15527,0.02986,0.00000,0.00000,0.02986,0.02986,0.05375,0.00000,0.00000,0.04180,0.04180,0.01194,0.01194,0.05972,0.00000,0.00000,0.00000,0.09555,0.00000,0.08361,0.02986,0.02389,0.20305,0.04180,0.02986,0.10153,0.00000,0.00000,0.00000,0.01194,0.02389,0.05375,0.11944,0.24486,0.02986,0.16722,0.01194,0.02986,0.17319,0.03583,0.11347,0.13139,0.08361,0.00000,0.02986,0.04180,0.11944,0.16722,0.00000,0.05972,0.11944,0.00000,0.05375,0.03583,0.36430,0.08958,0.00000,0.05375,0.01194,0.15527,0.05375,0.10153,0.07167,0.05375,0.07167,0.01194,0.00000,0.02389,0.00000,0.04180,0.08958,0.01194,0.04180,0.00000,0.14930,0.04180,0.02389,0.08361', 'https://www.course-api.com/images/store/product-19.jpeg', true, false, '100% Gỗ sồi trắng (White Oak) tự nhiên nhập khẩu', 'Giường Ngủ Gỗ Sồi Tự Nhiên Tối Giản Kiểu Nhật Tatami', 14500000.00, 'giuong-ngu-go-soi-tatami-nhat-ban', 14, 'https://www.course-api.com/images/store/product-19.jpeg', '2026-12-29 11:58:56.249192', 60, 3, 200, 110, '/models/bed.glb', 'BED', 180);
INSERT INTO public.products VALUES (31, 'Nâu chocolate', NULL, 'Giường ngủ bọc da Nappa thật với đầu giường đệm nổi 12cm, trụ gỗ thông chịu lực cao. Nệm đệm lót 25cm gồm lớp lông vũ và cao su non, tạo cảm giác êm như nệm khách sạn 5 sao. Giường đi kèm khung giường gỗ tự nhiên chịu tải 500kg.', '180cm x 200cm (lọt nệm)', 21900000.00, '0.04787,0.10373,0.03192,0.00000,0.05585,0.13564,0.01596,0.00000,0.03192,0.05585,0.03192,0.00000,0.18352,0.00000,0.07181,0.00000,0.05585,0.01596,0.01596,0.07181,0.14362,0.03990,0.27927,0.00000,0.05585,0.01596,0.03192,0.04787,0.11171,0.10373,0.01596,0.01596,0.00000,0.06383,0.16756,0.00000,0.06383,0.00000,0.00000,0.03990,0.03990,0.03990,0.01596,0.09575,0.00000,0.01596,0.03192,0.05585,0.04787,0.00000,0.04787,0.00000,0.00000,0.03990,0.12767,0.05585,0.03192,0.00000,0.00000,0.09575,0.01596,0.03990,0.00000,0.11171,0.03192,0.03990,0.00000,0.13564,0.00000,0.01596,0.00000,0.03192,0.09575,0.00000,0.03990,0.28725,0.00000,0.12767,0.11969,0.05585,0.01596,0.39098,0.11969,0.24735,0.00000,0.01596,0.00000,0.00000,0.09575,0.01596,0.01596,0.05585,0.16756,0.05585,0.00000,0.07181,0.11171,0.13564,0.09575,0.01596,0.00000,0.00000,0.01596,0.00000,0.27927,0.04787,0.01596,0.03192,0.01596,0.23139,0.03192,0.01596,0.00000,0.09575,0.01596,0.00000,0.07979,0.01596,0.00000,0.03990,0.03990,0.01596,0.05585,0.08777,0.07979,0.15958,0.00000,0.09575', 'https://images.unsplash.com/photo-1616594039964-ae9021a400a0?auto=format&fit=crop&w=800&q=80', true, true, 'Da Nappa bò Ý, khung gỗ thông + thép, nệm lông vũ + cao su non', 'Giường Ngủ Bọc Da Nappa Nệm Đệm Cao Cấp 180x200 Milan', 24500000.00, 'giuong-ngu-boc-da-nappa-nem-milan', 9, 'https://images.unsplash.com/photo-1616594039964-ae9021a400a0?auto=format&fit=crop&w=800&q=80', '2026-12-29 11:58:56.249192', 90, 3, 200, 110, '/models/bed.glb', 'BED', 180);
INSERT INTO public.products VALUES (4, 'Nâu hạt dẻ trầm ấm', '2026-09-04 19:16:06.812256', 'Bộ bàn ăn gia đình 6 người đẳng cấp với vân gỗ óc chó cuộn sóng 3D quyến rũ. Sơn phủ Inchem Mỹ 5 lớp giữ màu tự nhiên mộc mạc và chống xước tối ưu. Ghế ăn tựa lưng công thái học bọc da cao cấp.', 'Bàn: 180cm x 90cm x 75cm; Ghế: 48cm x 52cm x 85cm', 31900000.00, '0.06335,0.07919,0.09502,0.00000,0.13066,0.06335,0.00792,0.00000,0.02376,0.03167,0.02376,0.09898,0.08315,0.06731,0.10294,0.09502,0.05939,0.09106,0.14254,0.10690,0.03959,0.12670,0.05939,0.00792,0.01584,0.03959,0.09106,0.05147,0.06335,0.03563,0.03563,0.04751,0.06731,0.00792,0.38405,0.07127,0.09898,0.02772,0.01980,0.01980,0.00000,0.01980,0.05147,0.00000,0.11086,0.29695,0.11878,0.00000,0.22568,0.02772,0.05939,0.05147,0.01980,0.07523,0.17421,0.00792,0.04751,0.00000,0.04355,0.02772,0.02772,0.01584,0.01980,0.07919,0.01584,0.13858,0.00000,0.01980,0.00000,0.11878,0.03959,0.06731,0.22172,0.02376,0.04751,0.03563,0.00000,0.09502,0.01980,0.03563,0.01980,0.10294,0.09106,0.20193,0.15837,0.05147,0.00792,0.03563,0.11482,0.00792,0.02772,0.09502,0.05939,0.01584,0.01584,0.09106,0.09898,0.08315,0.04751,0.08315,0.08710,0.00792,0.04355,0.03563,0.20193,0.05939,0.00000,0.04355,0.02376,0.05543,0.05543,0.05939,0.00792,0.09106,0.07127,0.01980,0.06335,0.03959,0.03959,0.01980,0.22568,0.04355,0.05939,0.01584,0.13858,0.11482,0.00792,0.07127', 'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80', true, true, '100% Gỗ óc chó Walnut nhập khẩu Bắc Mỹ, da Microfiber', 'Bộ Bàn Ăn Gỗ Óc Chó Tự Nhiên Bắc Mỹ Kèm 6 Ghế Royal', 34500000.00, 'bo-ban-an-go-oc-cho-kem-6-ghe-royal', 8, 'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80', '2026-12-29 11:58:56.251194', 95, 2, 90, 76, '/models/table.glb', 'DINING_TABLE', 180);
INSERT INTO public.products VALUES (37, 'Xám Anthracite', NULL, 'Thiết kế rộng rãi đặc trưng của dòng IKEA KIVIK với tay vịn bản rộng êm ái có thể tựa đầu thoải mái. Đệm ngồi kết hợp mút lạnh đàn hồi cao, lò xo túi độc lập (pocket spring) và lớp memory foam ôm sát cơ thể. Áo bọc polyester 100% tháo rời giặt máy tiện lợi.', '228cm x 95cm x 83cm', 16400000.00, '0.05154,0.10309,0.00793,0.11498,0.08326,0.05947,0.15066,0.04758,0.09912,0.02379,0.05947,0.00793,0.16652,0.03965,0.03568,0.01586,0.08326,0.04361,0.00793,0.03172,0.07533,0.04758,0.03568,0.10705,0.06344,0.04361,0.11102,0.08326,0.02379,0.03568,0.13084,0.03965,0.05947,0.08326,0.24185,0.01982,0.20617,0.07533,0.05947,0.05154,0.03965,0.01982,0.02379,0.09912,0.04361,0.18635,0.18635,0.02379,0.23789,0.00000,0.09516,0.03965,0.09119,0.06740,0.13084,0.02379,0.10705,0.03965,0.02775,0.02775,0.04758,0.00000,0.06740,0.06344,0.01586,0.03965,0.00000,0.08723,0.06740,0.08723,0.01586,0.09912,0.19428,0.05551,0.05551,0.01586,0.15463,0.07533,0.03172,0.00000,0.00793,0.03172,0.01586,0.23392,0.03965,0.03965,0.03172,0.09119,0.05154,0.06740,0.07137,0.16652,0.05154,0.09912,0.03965,0.05154,0.05551,0.05551,0.09912,0.03568,0.07930,0.05551,0.09912,0.18635,0.09516,0.03172,0.01586,0.03172,0.04758,0.06344,0.06740,0.05947,0.00000,0.11894,0.05551,0.00000,0.05551,0.02379,0.02379,0.11894,0.26564,0.02775,0.05947,0.09912,0.13480,0.00793,0.03965,0.13084', 'https://images.unsplash.com/photo-1550254478-ead40cc54513?auto=format&fit=crop&w=800&q=80,https://www.course-api.com/images/store/product-17.jpeg', true, true, 'Khung gỗ tổng hợp + gỗ đặc, mút lạnh + lò xo túi + memory foam, vỏ vải Polyester', 'Sofa Băng 3 Chỗ Bắc Âu IKEA KIVIK Đệm Lò xo Túi', 18500000.00, 'sofa-bang-3-cho-ikea-kivik-dem-lo-xo', 12, 'https://images.unsplash.com/photo-1550254478-ead40cc54513?auto=format&fit=crop&w=800&q=80', '2026-12-29 11:58:56.251194', 68, 1, 85, 80, '/models/sofa.glb', 'SOFA', 210);
INSERT INTO public.products VALUES (38, 'Xám đậm Skiftebo', NULL, 'Sofa góc chữ L đa năng chuyển đổi nhanh thành giường ngủ rộng 140x204cm chỉ bằng thao tác kéo khung dưới. Tích hợp khoang chứa đồ ẩn dưới ghế đôn dài giúp lưu trữ chăn ga gọn gàng, tối ưu diện tích cho căn hộ chung cư hiện đại.', '225cm x 151cm x 83cm', 14900000.00, '0.05623,0.09839,0.01874,0.03280,0.12182,0.02343,0.07028,0.03280,0.01874,0.01874,0.06560,0.04685,0.20616,0.11245,0.11245,0.07028,0.10777,0.13119,0.06560,0.04685,0.05623,0.05154,0.07497,0.14056,0.04685,0.03280,0.09839,0.09371,0.02811,0.06091,0.14056,0.11714,0.08434,0.03748,0.19210,0.01874,0.24833,0.05623,0.03280,0.00000,0.00000,0.02343,0.00937,0.07965,0.04685,0.18742,0.11714,0.00000,0.28113,0.07028,0.07028,0.00000,0.03280,0.00000,0.08434,0.11245,0.04217,0.00000,0.05154,0.03280,0.08434,0.00000,0.05623,0.03748,0.03748,0.00937,0.00000,0.14056,0.00937,0.08902,0.00000,0.06560,0.21085,0.13119,0.04217,0.08902,0.00000,0.02811,0.04685,0.00000,0.00000,0.01874,0.06091,0.16399,0.03280,0.09371,0.00937,0.11245,0.08902,0.05154,0.07965,0.12651,0.09839,0.02811,0.00000,0.07965,0.06560,0.12182,0.01874,0.05154,0.04685,0.00000,0.06560,0.11245,0.10777,0.10777,0.06091,0.00000,0.05623,0.11714,0.08434,0.05623,0.00000,0.08902,0.11714,0.07028,0.13119,0.07028,0.01874,0.09371,0.21553,0.05154,0.02343,0.11714,0.10308,0.11714,0.06091,0.07497', 'https://www.course-api.com/images/store/product-2.jpeg,https://images.unsplash.com/photo-1586023492125-27b2c045efd7?auto=format&fit=crop&w=800&q=80', true, true, 'Khung ván ép, gỗ thông đặc, cơ cấu trượt thép sơn tĩnh điện, vải Skiftebo Polyester', 'Sofa Giường Góc Đa Năng Có Hộc Chứa Đồ IKEA FRIHETEN', 16900000.00, 'sofa-giuong-goc-da-nang-ikea-friheten', 10, 'https://www.course-api.com/images/store/product-2.jpeg', '2026-12-29 11:58:56.251194', 92, 1, 85, 80, '/models/sofa.glb', 'SOFA', 210);
INSERT INTO public.products VALUES (2, 'Xám tro nhạt (Light Grey)', '2026-09-04 19:16:06.798353', 'Phong cách thiết kế Scandinavian tinh giản từ Đan Mạch. Vải nỉ nhung dệt thoi kháng nước, dễ lau chùi khi đổ cà phê hoặc chất lỏng. Chân gỗ sồi tiện tròn thanh thoát, phù hợp hoàn hảo với các căn hộ chung cư hoặc phòng khách diện tích vừa và nhỏ.', '210cm x 85cm x 80cm', 11200000.00, '0.02945,0.08834,0.06871,0.00000,0.07852,0.04908,0.06871,0.03435,0.02945,0.06380,0.07852,0.05398,0.18649,0.05398,0.06871,0.03435,0.00982,0.07361,0.02945,0.07361,0.02945,0.08834,0.10797,0.04908,0.00982,0.00982,0.10306,0.04908,0.02945,0.04417,0.23065,0.02454,0.04417,0.06871,0.21102,0.01963,0.22084,0.02945,0.03435,0.12269,0.00000,0.00000,0.03926,0.00000,0.03435,0.09815,0.13741,0.05398,0.33862,0.13741,0.11778,0.03435,0.02454,0.04908,0.00982,0.01963,0.08834,0.02454,0.03926,0.18158,0.09815,0.00000,0.00000,0.08343,0.00982,0.00982,0.00982,0.09815,0.00000,0.15213,0.02454,0.13741,0.20121,0.06871,0.02454,0.01963,0.00000,0.00000,0.02454,0.00982,0.01963,0.06871,0.05398,0.14723,0.01963,0.04417,0.08343,0.05398,0.08834,0.08834,0.08834,0.13741,0.02945,0.04908,0.05889,0.09815,0.06871,0.06871,0.08343,0.12760,0.09815,0.00000,0.04417,0.05398,0.10797,0.11287,0.01963,0.03926,0.00982,0.16195,0.08834,0.02454,0.12269,0.05889,0.09324,0.01963,0.02454,0.03926,0.00000,0.05398,0.23065,0.00000,0.00000,0.11778,0.18158,0.03435,0.00982,0.06871', 'https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?auto=format&fit=crop&w=800&q=80', true, true, 'Vải nỉ nhung Bỉ chống thấm, khung gỗ tần bì, đệm lông vũ kết hợp bông ép', 'Sofa Băng 3 Chỗ Vải Nỉ Bắc Âu Scandinavian Oslo', 12800000.00, 'sofa-bang-vai-ni-bac-au-oslo', 20, 'https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?auto=format&fit=crop&w=800&q=80', '2026-12-29 11:58:56.251194', 48, 1, 85, 80, '/models/sofa.glb', 'SOFA', 210);
INSERT INTO public.products VALUES (56, 'Gỗ sáng + Be Knisa', NULL, 'Ghế đọc sách kinh điển với khung gỗ bạch dương ép nhiều lớp có độ đàn hồi tự nhiên như nhún nhẹ theo chuyển động cơ thể. Tựa lưng cao nâng đỡ vùng cổ và gáy, đệm ngồi bọc vải cotton/da thật có thể thay đổi vỏ.', '68cm x 82cm x 100cm', 3490000.00, '0.05789,0.09999,0.03684,0.02105,0.16314,0.03684,0.11577,0.02631,0.08946,0.01052,0.03157,0.05262,0.16840,0.09472,0.02105,0.04736,0.00000,0.09472,0.05789,0.04210,0.22102,0.04736,0.03684,0.00000,0.05789,0.00000,0.03157,0.14209,0.05262,0.05789,0.21050,0.02631,0.04210,0.02631,0.19471,0.00000,0.17366,0.00000,0.02631,0.07894,0.00000,0.03157,0.02105,0.21050,0.13156,0.16840,0.13156,0.04210,0.18419,0.00000,0.06841,0.03684,0.00000,0.10525,0.11577,0.10525,0.08420,0.00000,0.00000,0.03684,0.00000,0.00000,0.06315,0.06841,0.01052,0.04736,0.01052,0.11577,0.00000,0.08946,0.02631,0.02105,0.15261,0.00000,0.06315,0.03157,0.00000,0.06315,0.02631,0.01052,0.02105,0.04736,0.03157,0.21576,0.02631,0.02105,0.02105,0.03684,0.09999,0.03157,0.03157,0.08946,0.01052,0.02631,0.02631,0.07367,0.08420,0.06841,0.01052,0.05262,0.23681,0.00000,0.07894,0.00000,0.27365,0.02105,0.00000,0.03684,0.02105,0.15787,0.10525,0.07367,0.00000,0.18945,0.06315,0.02631,0.01052,0.02105,0.00000,0.05789,0.21576,0.04736,0.00000,0.07367,0.13156,0.11577,0.05262,0.04736', 'https://www.course-api.com/images/store/product-14.jpeg', true, true, 'Khung gỗ bạch dương uốn nhiệt phủ sơn bóng mờ, đệm vải cotton Knisa', 'Ghế Thư Giãn Uốn Gỗ Bạch Dương Đan Mạch IKEA POÄNG', 3950000.00, 'ghe-thu-gian-uon-go-bach-duong-ikea-poang', 22, 'https://www.course-api.com/images/store/product-14.jpeg', '2026-12-29 11:58:56.251194', 10.5, 6, 85, 82, '/models/chair.glb', 'SOFA', 85);
INSERT INTO public.products VALUES (17, 'Xám tro', NULL, 'Ghế Thư Giãn Đọc Sách Bọc Da và Linh Chiêu Nordic Lounge là biểu tượng của sự tinh tế và sang trọng trong không gian nội thất hiện đại. Khung gỗ sồi được lựa chọn kỹ lưỡng, mang lại độ bền vượt trội và cảm giác ấm áp tự nhiên, trong khi đệm da microfiber bọc nhung Hàn Quốc tạo nên lớp êm ái, nhẹ nhàng, khơi gợi cảm giác thư thái ngay khi lăn vào. Thiết kế lưng cao ôm lưng, kết hợp chân gỗ thon gọn, tạo nên vẻ ngoài thanh thoát, phù hợp đặt góc phòng đọc sách hay góc thư giãn trong phòng khách. Với khả năng chịu tải lên tới 100kg và màu xám tro tinh tế, ghế không chỉ là một món đồ nội thất mà còn là một tác phẩm nghệ thuật, mang lại giá trị sử dụng bền lâu và phong cách không bị lỗi thời. Mỗi chi tiết từ khung gỗ sồi, đệm da nhung, đến lớp sơn mịn màng đều được chế tác tỉ mỉ, phản ánh tinh hoa thủ công và công nghệ hiện đại. Khi ngồi vào, bạn sẽ cảm nhận được sự êm ái, thoải mái, đồng thời được bao quanh bởi không gian yên bình, khiến mỗi phút đọc sách trở thành trải nghiệm thư giãn đích thực.', '68cm x 75cm x 105cm', 5900000.00, '0.00000,0.27878,0.09865,0.00000,0.23160,0.03860,0.08578,0.09865,0.03002,0.02573,0.06004,0.12438,0.15440,0.09865,0.03431,0.14582,0.09436,0.03431,0.04718,0.05147,0.16298,0.14153,0.08149,0.11151,0.01716,0.05576,0.01716,0.03431,0.03860,0.06004,0.00000,0.00000,0.11151,0.00000,0.16298,0.01716,0.33025,0.06433,0.04289,0.04289,0.05147,0.00000,0.03002,0.03002,0.18442,0.03002,0.01716,0.04289,0.02573,0.09865,0.02573,0.10722,0.04289,0.00000,0.14153,0.04289,0.14582,0.00000,0.04718,0.05147,0.03002,0.00858,0.00858,0.15011,0.00858,0.00000,0.02573,0.05147,0.00000,0.02573,0.05147,0.10293,0.20158,0.07720,0.02144,0.03431,0.02573,0.12438,0.04289,0.11580,0.00000,0.07720,0.12438,0.07291,0.04289,0.07291,0.06862,0.01716,0.06862,0.05147,0.13725,0.08578,0.00000,0.00000,0.04289,0.04718,0.06433,0.08578,0.11151,0.07291,0.06433,0.00000,0.03002,0.11151,0.16298,0.03431,0.06433,0.03860,0.04718,0.09436,0.09865,0.07291,0.06433,0.09436,0.02573,0.04289,0.00858,0.03002,0.06004,0.15011,0.09436,0.01716,0.00000,0.13296,0.00000,0.15440,0.06433,0.04718', 'https://images.unsplash.com/photo-1598300042247-d088f8ab3a91?auto=format&fit=crop&w=800&q=80', true, true, 'Khung gỗ sồi, đệm da microfiber bọc nhung Hàn Quốc', 'Ghế Thư Giãn Đọc Sách Bọc Da Và Linh Chiêu Nordic Lounge', 6800000.00, 'ghe-thu-gian-doc-sach-boc-da-linh-chieu', 18, 'https://images.unsplash.com/photo-1598300042247-d088f8ab3a91?auto=format&fit=crop&w=800&q=80', '2026-12-29 11:58:56.251194', 14, 6, 85, 82, '/models/chair.glb', 'SOFA', 85);
INSERT INTO public.products VALUES (3, 'Đen Huyền Bí', '2026-09-04 19:16:06.802875', 'Biểu tượng trường tồn của nội thất hiện đại. Phần đệm ngồi bọc da microfiber dập quả trám sang chảnh, khung thép không gỉ nguyên khối uốn lượn mạ PVD vàng gương bóng loáng.', '78cm x 80cm x 75cm', 5990000.00, '0.00000,0.23534,0.02139,0.00000,0.04279,0.05349,0.04279,0.10697,0.09627,0.02139,0.11767,0.05349,0.13906,0.07488,0.06418,0.07488,0.04279,0.02139,0.02139,0.16046,0.34231,0.10697,0.05349,0.10697,0.02139,0.00000,0.02139,0.04279,0.13906,0.09627,0.17115,0.05349,0.00000,0.04279,0.17115,0.08558,0.25673,0.05349,0.05349,0.05349,0.12837,0.00000,0.05349,0.00000,0.00000,0.00000,0.04279,0.05349,0.04279,0.00000,0.06418,0.00000,0.00000,0.05349,0.07488,0.07488,0.04279,0.00000,0.05349,0.07488,0.00000,0.07488,0.02139,0.06418,0.00000,0.08558,0.02139,0.12837,0.00000,0.04279,0.05349,0.14976,0.12837,0.02139,0.09627,0.04279,0.00000,0.00000,0.16046,0.00000,0.00000,0.07488,0.11767,0.20325,0.02139,0.02139,0.06418,0.04279,0.07488,0.04279,0.10697,0.17115,0.06418,0.00000,0.00000,0.09627,0.11767,0.09627,0.11767,0.05349,0.00000,0.00000,0.07488,0.00000,0.08558,0.09627,0.17115,0.02139,0.04279,0.14976,0.04279,0.00000,0.00000,0.12837,0.04279,0.00000,0.00000,0.00000,0.00000,0.18185,0.10697,0.02139,0.05349,0.00000,0.00000,0.10697,0.02139,0.14976', 'https://www.course-api.com/images/store/product-4.jpeg', true, false, 'Khung inox 304 mạ PVD vàng, da Nappa cao cấp', 'Ghế Thư Giãn Đơn Armchair Chân Inox Mạ Vàng Barcelona', 6900000.00, 'ghe-thu-gian-armchair-barcelona', 15, 'https://www.course-api.com/images/store/product-4.jpeg', '2026-12-29 11:58:56.251194', 22, 1, 85, 82, '/models/chair.glb', 'SOFA', 85);
INSERT INTO public.products VALUES (27, 'Nâu caramel', NULL, 'Sofa góc dây với vải nhung Capybara mềm mại đặc trưng, tạo cảm giác êm ái như thuộc da. Đệm 25cm gồm lớp lông vũ kết hợp foam cao su non, lưng ôm vai chắc chắn. Chân gỗ sồi tiện thon cho phòng khách 20-25m2.', '260cm x 165cm x 78cm', 16900000.00, '0.01983,0.17849,0.08924,0.04958,0.13882,0.13882,0.08924,0.00000,0.03966,0.20824,0.17849,0.01983,0.06941,0.06941,0.03966,0.00000,0.01983,0.01983,0.00000,0.09916,0.01983,0.08924,0.04958,0.14874,0.00000,0.04958,0.06941,0.01983,0.26773,0.06941,0.22807,0.00000,0.00000,0.10908,0.24790,0.00000,0.08924,0.00000,0.06941,0.00000,0.04958,0.00000,0.05950,0.04958,0.00000,0.01983,0.03966,0.03966,0.09916,0.00000,0.01983,0.00000,0.01983,0.04958,0.00000,0.01983,0.03966,0.01983,0.00000,0.11899,0.00000,0.00000,0.01983,0.15866,0.00000,0.00000,0.00000,0.04958,0.00000,0.08924,0.00000,0.08924,0.04958,0.11899,0.04958,0.05950,0.06941,0.12891,0.04958,0.06941,0.07933,0.20824,0.14874,0.11899,0.03966,0.17849,0.06941,0.00000,0.06941,0.01983,0.08924,0.08924,0.00000,0.01983,0.09916,0.08924,0.06941,0.06941,0.09916,0.00000,0.00000,0.00000,0.01983,0.01983,0.15866,0.05950,0.07933,0.09916,0.08924,0.16857,0.05950,0.06941,0.09916,0.04958,0.01983,0.00000,0.00000,0.00000,0.00000,0.06941,0.15866,0.07933,0.00000,0.22807,0.09916,0.00000,0.00000,0.18841', 'https://images.unsplash.com/photo-1550226891-ef816aed4a98?auto=format&fit=crop&w=800&q=80', true, true, 'Vải nhung Capybara, khung gỗ tần bì, lông vũ + mút cao su non', 'Sofa Góc L Dây Nhung Nỉ Capybara SofaCloud', 18900000.00, 'sofa-goc-day-nhung-ni-capybara-sofacloud', 10, 'https://images.unsplash.com/photo-1550226891-ef816aed4a98?auto=format&fit=crop&w=800&q=80', '2026-12-29 11:58:56.252191', 72, 1, 85, 80, '/models/sofa.glb', 'SOFA', 210);
INSERT INTO public.products VALUES (48, 'Vân gỗ sồi sáng', NULL, 'Mẫu kệ sách bán chạy nhất thế giới nhờ tính linh hoạt vượt trội. Các đợt kệ có thể điều chỉnh độ cao theo từng khổ sách, thiết kế chiều sâu 28cm giúp không chiếm nhiều diện tích hành lang hoặc phòng làm việc tại nhà.', '80cm x 28cm x 202cm', 2990000.00, '0.08087,0.02022,0.02022,0.04043,0.19207,0.07076,0.10109,0.05054,0.02022,0.02022,0.07076,0.10109,0.00000,0.18196,0.12130,0.00000,0.11120,0.09098,0.04043,0.02022,0.04043,0.04043,0.05054,0.00000,0.12130,0.04043,0.09098,0.04043,0.20217,0.07076,0.05054,0.04043,0.02022,0.06065,0.11120,0.07076,0.06065,0.00000,0.05054,0.05054,0.00000,0.02022,0.09098,0.00000,0.05054,0.10109,0.09098,0.07076,0.14152,0.02022,0.09098,0.10109,0.04043,0.05054,0.02022,0.00000,0.00000,0.00000,0.04043,0.07076,0.05054,0.02022,0.07076,0.02022,0.00000,0.00000,0.00000,0.07076,0.02022,0.02022,0.00000,0.06065,0.05054,0.07076,0.05054,0.00000,0.07076,0.04043,0.00000,0.07076,0.12130,0.16174,0.17185,0.09098,0.05054,0.12130,0.05054,0.02022,0.09098,0.20217,0.31337,0.14152,0.04043,0.09098,0.05054,0.10109,0.09098,0.16174,0.09098,0.08087,0.10109,0.00000,0.07076,0.13141,0.14152,0.09098,0.02022,0.07076,0.02022,0.17185,0.17185,0.09098,0.05054,0.23250,0.02022,0.05054,0.00000,0.14152,0.00000,0.12130,0.12130,0.04043,0.10109,0.00000,0.00000,0.12130,0.00000,0.07076', 'https://www.course-api.com/images/store/product-13.jpeg', true, false, 'Ván dăm phủ veneer gỗ sồi tự nhiên, hậu MDF đồng màu, chốt đỡ kim loại', 'Kệ Sách 5 Tầng Kinh Điển IKEA BILLY Oak Veneer 80x202cm', 3450000.00, 'ke-sach-5-tang-kinh-dien-ikea-billy', 30, 'https://www.course-api.com/images/store/product-13.jpeg', '2026-12-29 11:58:56.252191', 34, 4, 35, 185, '/models/shelf.glb', 'BOOKSHELF', 110);
INSERT INTO public.products VALUES (9, 'Khung đen - Gỗ nâu cánh gián', '2026-09-04 19:16:06.828152', 'Kệ trang trí phong cách công nghiệp cá tính với 5 tầng bày sách, lọ hoa, mô hình hoặc tranh ảnh. Khung thép hộp dày chịu lực cực tốt, các đợt gỗ tự nhiên phủ dầu lau bóng mịn.', '120cm x 35cm x 180cm', 4200000.00, '0.03891,0.09727,0.05836,0.04863,0.07781,0.04863,0.07781,0.00000,0.01945,0.01945,0.03891,0.04863,0.00000,0.08754,0.10699,0.00000,0.00000,0.06809,0.13617,0.07781,0.03891,0.04863,0.06809,0.00000,0.11672,0.05836,0.12645,0.01945,0.23344,0.11672,0.00000,0.20426,0.06809,0.03891,0.18481,0.05836,0.01945,0.04863,0.04863,0.00000,0.01945,0.01945,0.01945,0.20426,0.00000,0.04863,0.08754,0.01945,0.07781,0.08754,0.08754,0.09727,0.01945,0.04863,0.00000,0.00000,0.07781,0.00000,0.03891,0.06809,0.00000,0.01945,0.00000,0.03891,0.00000,0.03891,0.00000,0.11672,0.00000,0.03891,0.04863,0.03891,0.04863,0.20426,0.04863,0.00000,0.04863,0.00000,0.00000,0.01945,0.01945,0.18481,0.09727,0.06809,0.03891,0.14590,0.01945,0.00000,0.16535,0.13617,0.20426,0.22371,0.00000,0.04863,0.04863,0.08754,0.06809,0.06809,0.08754,0.14590,0.00000,0.01945,0.06809,0.10699,0.22371,0.10699,0.00000,0.01945,0.01945,0.11672,0.17508,0.18481,0.04863,0.25289,0.03891,0.04863,0.01945,0.00000,0.00000,0.06809,0.09727,0.00000,0.06809,0.09727,0.04863,0.08754,0.00000,0.13617', 'https://images.unsplash.com/photo-1543248939-4296e1fea89b?auto=format&fit=crop&w=800&q=80', true, false, 'Khung thép sơn tĩnh điện chống rỉ, đợt gỗ cao su tự nhiên chuẩn AA', 'Kệ Sách Và Đồ Trang Trí Khung Thép Sơn Tĩnh Điện Loft Industrial', 4800000.00, 'ke-sach-trang-tri-khung-thep-loft', 18, 'https://images.unsplash.com/photo-1543248939-4296e1fea89b?auto=format&fit=crop&w=800&q=80', '2026-12-29 11:58:56.253192', 35, 4, 35, 185, '/models/shelf.glb', 'BOOKSHELF', 110);


--
-- Data for Name: return_requests; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.roles VALUES (1, 'ROLE_CUSTOMER');
INSERT INTO public.roles VALUES (2, 'ROLE_ADMIN');


--
-- Data for Name: showroom_appointments; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: site_banners; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.site_banners VALUES (1, '/products', 'Khám phá bộ sưu tập', 'https://images.unsplash.com/photo-1618221195710-dd6b41faaea6?auto=format&fit=crop&w=1920&q=80', true, 'HERO_MAIN', 'Khám phá bộ sưu tập sofa da Ý, bàn ăn gỗ óc chó nguyên khối và giường ngủ phong cách Bắc Âu. Trải nghiệm trợ lý ảo Phú Quý AI tư vấn theo kích thước và phong cách phòng khách của bạn trong vài giây.', 'Nội Thất Tinh Tế, Tư Vấn Thông Minh', '2026-12-01 22:35:45.864281');


--
-- Data for Name: user_addresses; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: user_preferences; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.user_preferences VALUES (1, NULL, '2026-12-01 22:37:16.351631', NULL, NULL, 'Phòng Khách', 'ddc5c8ad-aa35-4512-9759-cf6c8062db04', 'Sở thích: Phong cách Chưa rõ | Không gian: Phòng Khách | Chất liệu: Chưa rõ | Ngân sách: Chưa rõ', '2026-12-01 22:37:16.351631', NULL);


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.users VALUES (1, 'Showroom Phú Quý, 88 Xa Lộ Hà Nội, TP. Thủ Đức, TP. HCM', 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=300&q=80', '2026-09-04 19:16:06.596333', 'admin@phuquy.com', 'Quản Trị Viên Phú Quý', '$2a$10$kgiwIA/jizjpn5rz0UeQkunMD95QT3u9cstaSj/pvIA7blRFeSBE2', '0909123456', 'ACTIVE', '2026-09-04 19:16:06.596333', 2);
INSERT INTO public.users VALUES (2, 'Số 123 Đường Nguyễn Trãi, Quận 1, TP. Hồ Chí Minh', 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=300&q=80', '2026-09-04 19:16:06.70785', 'khachhang@gmail.com', 'Nguyễn Văn An', '$2a$10$2j.IgADsfswCBLd4vYmnZeMZLYx1dIwn5MfbmVN369TodD1qV2rz2', '0987654321', 'ACTIVE', '2026-09-04 19:16:06.70785', 1);


--
-- Data for Name: voucher_usages; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: vouchers; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.vouchers VALUES (1, 'PHUQUY10', '2026-09-04 19:38:54.50404', 'Áp dụng cho mọi đơn hàng nội thất phòng khách, phòng ngủ từ 5 triệu đồng trở lên.', 'PERCENTAGE', 10.00, '2026-12-04 19:38:54.481179', true, 2000000.00, 5000000.00, '2026-08-25 19:38:54.481179', 'Giảm 10% Toàn Bộ Đơn Hàng (Tối đa 2.000.000đ)', '2026-09-04 19:38:54.50404', 200, 8);
INSERT INTO public.vouchers VALUES (2, 'PHUQUY500', '2026-09-04 19:38:54.546299', 'Ưu đãi đặc quyền chào đón khách hàng mới khi mua sắm tại showroom online Phú Quý.', 'FIXED_AMOUNT', 500000.00, '2026-11-04 19:38:54.481723', true, NULL, 3000000.00, '2026-08-30 19:38:54.481723', 'Giảm Trực Tiếp 500.000đ Đơn Hàng Đầu Tiên', '2026-09-04 19:38:54.546299', 150, 12);
INSERT INTO public.vouchers VALUES (3, 'FREESHIP', '2026-09-04 19:38:54.549317', 'Hỗ trợ cước vận chuyển giao hàng tận nơi cho đơn từ 1 triệu đồng.', 'FIXED_AMOUNT', 150000.00, '2027-03-04 19:38:54.481723', true, NULL, 1000000.00, '2026-08-20 19:38:54.481723', 'Miễn Phí Vận Chuyển & Lắp Đặt Tận Nhà (150.000đ)', '2026-09-04 19:38:54.549317', 500, 35);


--
-- Data for Name: wishlists; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Name: audit_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.audit_logs_id_seq', 12, true);


--
-- Name: cart_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cart_items_id_seq', 10, true);


--
-- Name: carts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.carts_id_seq', 2, true);


--
-- Name: categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.categories_id_seq', 35, true);


--
-- Name: chat_messages_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.chat_messages_id_seq', 41, true);


--
-- Name: knowledge_documents_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.knowledge_documents_id_seq', 3, true);


--
-- Name: order_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.order_items_id_seq', 5, true);


--
-- Name: orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.orders_id_seq', 13, true);


--
-- Name: password_reset_tokens_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.password_reset_tokens_id_seq', 1, false);


--
-- Name: payment_transactions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.payment_transactions_id_seq', 2, true);


--
-- Name: product_option_values_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_option_values_id_seq', 87, true);


--
-- Name: product_options_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_options_id_seq', 36, true);


--
-- Name: product_reviews_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_reviews_id_seq', 1, false);


--
-- Name: product_specifications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_specifications_id_seq', 92, true);


--
-- Name: product_variants_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_variants_id_seq', 68, true);


--
-- Name: products_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.products_id_seq', 72, true);


--
-- Name: return_requests_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.return_requests_id_seq', 1, false);


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.roles_id_seq', 2, true);


--
-- Name: showroom_appointments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.showroom_appointments_id_seq', 1, false);


--
-- Name: site_banners_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.site_banners_id_seq', 1, true);


--
-- Name: user_addresses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.user_addresses_id_seq', 1, false);


--
-- Name: user_preferences_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.user_preferences_id_seq', 1, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 2, true);


--
-- Name: voucher_usages_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.voucher_usages_id_seq', 1, false);


--
-- Name: vouchers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.vouchers_id_seq', 3, true);


--
-- Name: wishlists_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.wishlists_id_seq', 1, false);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (id);


--
-- Name: cart_items cart_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_pkey PRIMARY KEY (id);


--
-- Name: carts carts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carts
    ADD CONSTRAINT carts_pkey PRIMARY KEY (id);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- Name: chat_messages chat_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_pkey PRIMARY KEY (id);


--
-- Name: chat_sessions chat_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_sessions
    ADD CONSTRAINT chat_sessions_pkey PRIMARY KEY (id);


--
-- Name: knowledge_documents knowledge_documents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.knowledge_documents
    ADD CONSTRAINT knowledge_documents_pkey PRIMARY KEY (id);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (id);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: password_reset_tokens password_reset_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_pkey PRIMARY KEY (id);


--
-- Name: payment_transactions payment_transactions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_transactions
    ADD CONSTRAINT payment_transactions_pkey PRIMARY KEY (id);


--
-- Name: product_option_values product_option_values_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_option_values
    ADD CONSTRAINT product_option_values_pkey PRIMARY KEY (id);


--
-- Name: product_options product_options_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_options
    ADD CONSTRAINT product_options_pkey PRIMARY KEY (id);


--
-- Name: product_reviews product_reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_reviews
    ADD CONSTRAINT product_reviews_pkey PRIMARY KEY (id);


--
-- Name: product_specifications product_specifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_specifications
    ADD CONSTRAINT product_specifications_pkey PRIMARY KEY (id);


--
-- Name: product_variants product_variants_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_variants
    ADD CONSTRAINT product_variants_pkey PRIMARY KEY (id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: return_requests return_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.return_requests
    ADD CONSTRAINT return_requests_pkey PRIMARY KEY (id);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: showroom_appointments showroom_appointments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.showroom_appointments
    ADD CONSTRAINT showroom_appointments_pkey PRIMARY KEY (id);


--
-- Name: site_banners site_banners_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.site_banners
    ADD CONSTRAINT site_banners_pkey PRIMARY KEY (id);


--
-- Name: vouchers uk30ftp2biebbvpik8e49wlmady; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vouchers
    ADD CONSTRAINT uk30ftp2biebbvpik8e49wlmady UNIQUE (code);


--
-- Name: carts uk64t7ox312pqal3p7fg9o503c2; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carts
    ADD CONSTRAINT uk64t7ox312pqal3p7fg9o503c2 UNIQUE (user_id);


--
-- Name: users uk6dotkott2kjsp8vw4d0m25fb7; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT uk6dotkott2kjsp8vw4d0m25fb7 UNIQUE (email);


--
-- Name: orders ukdhk2umg8ijjkg4njg6891trit; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT ukdhk2umg8ijjkg4njg6891trit UNIQUE (order_code);


--
-- Name: wishlists ukht6e6158srxsvjciahp1kjywf; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wishlists
    ADD CONSTRAINT ukht6e6158srxsvjciahp1kjywf UNIQUE (user_id, product_id);


--
-- Name: roles ukofx66keruapi6vyqpv6f2or37; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT ukofx66keruapi6vyqpv6f2or37 UNIQUE (name);


--
-- Name: products ukostq1ec3toafnjok09y9l7dox; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT ukostq1ec3toafnjok09y9l7dox UNIQUE (slug);


--
-- Name: categories ukoul14ho7bctbefv8jywp5v3i2; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT ukoul14ho7bctbefv8jywp5v3i2 UNIQUE (slug);


--
-- Name: product_variants ukq935p2d1pbjm39n0063ghnfgn; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_variants
    ADD CONSTRAINT ukq935p2d1pbjm39n0063ghnfgn UNIQUE (sku);


--
-- Name: user_addresses user_addresses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_addresses
    ADD CONSTRAINT user_addresses_pkey PRIMARY KEY (id);


--
-- Name: user_preferences user_preferences_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_preferences
    ADD CONSTRAINT user_preferences_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: voucher_usages voucher_usages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.voucher_usages
    ADD CONSTRAINT voucher_usages_pkey PRIMARY KEY (id);


--
-- Name: vouchers vouchers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vouchers
    ADD CONSTRAINT vouchers_pkey PRIMARY KEY (id);


--
-- Name: wishlists wishlists_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wishlists
    ADD CONSTRAINT wishlists_pkey PRIMARY KEY (id);


--
-- Name: idx_appointments_phone; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_appointments_phone ON public.showroom_appointments USING btree (phone);


--
-- Name: idx_chat_messages_session; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_chat_messages_session ON public.chat_messages USING btree (session_id);


--
-- Name: idx_orders_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_orders_user ON public.orders USING btree (user_id);


--
-- Name: idx_payment_order_code; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payment_order_code ON public.payment_transactions USING btree (order_code);


--
-- Name: idx_product_option_values_option; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_product_option_values_option ON public.product_option_values USING btree (option_id);


--
-- Name: idx_product_options_product; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_product_options_product ON public.product_options USING btree (product_id);


--
-- Name: idx_product_specs_product; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_product_specs_product ON public.product_specifications USING btree (product_id);


--
-- Name: idx_product_variants_product; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_product_variants_product ON public.product_variants USING btree (product_id);


--
-- Name: idx_products_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_products_category ON public.products USING btree (category_id);


--
-- Name: idx_products_slug; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_products_slug ON public.products USING btree (slug);


--
-- Name: idx_voucher_usages_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_voucher_usages_user ON public.voucher_usages USING btree (voucher_id, user_id);


--
-- Name: cart_items fk1re40cjegsfvw58xrkdp6bac6; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT fk1re40cjegsfvw58xrkdp6bac6 FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: orders fk32ql8ubntj5uh44ph9659tiih; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT fk32ql8ubntj5uh44ph9659tiih FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: wishlists fk330pyw2el06fn5g28ypyljt16; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wishlists
    ADD CONSTRAINT fk330pyw2el06fn5g28ypyljt16 FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: product_reviews fk35kxxqe2g9r4mww80w9e3tnw9; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_reviews
    ADD CONSTRAINT fk35kxxqe2g9r4mww80w9e3tnw9 FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: chat_messages fk3cpkdtwdxndrjhrx3gt9q5ux9; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT fk3cpkdtwdxndrjhrx3gt9q5ux9 FOREIGN KEY (session_id) REFERENCES public.chat_sessions(id);


--
-- Name: product_reviews fk58i39bhws2hss3tbcvdmrm60f; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_reviews
    ADD CONSTRAINT fk58i39bhws2hss3tbcvdmrm60f FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: cart_items fk5yyw1o0dor9gmxfra1dqvn4qa; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT fk5yyw1o0dor9gmxfra1dqvn4qa FOREIGN KEY (variant_id) REFERENCES public.product_variants(id);


--
-- Name: return_requests fk6pd9hi2rbbct43io2pgcma1sh; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.return_requests
    ADD CONSTRAINT fk6pd9hi2rbbct43io2pgcma1sh FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: chat_sessions fk82ky97glaomlmhjqae1d0esmy; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_sessions
    ADD CONSTRAINT fk82ky97glaomlmhjqae1d0esmy FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: voucher_usages fkayocv8v53p94c3jr2ookjd4jq; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.voucher_usages
    ADD CONSTRAINT fkayocv8v53p94c3jr2ookjd4jq FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: carts fkb5o626f86h46m4s7ms6ginnop; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carts
    ADD CONSTRAINT fkb5o626f86h46m4s7ms6ginnop FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: order_items fkbioxgbv59vetrxe0ejfubep1w; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT fkbioxgbv59vetrxe0ejfubep1w FOREIGN KEY (order_id) REFERENCES public.orders(id);


--
-- Name: return_requests fkbski88d6kewx0cbj5pk7nes01; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.return_requests
    ADD CONSTRAINT fkbski88d6kewx0cbj5pk7nes01 FOREIGN KEY (order_id) REFERENCES public.orders(id);


--
-- Name: user_preferences fkepakpib0qnm82vmaiismkqf88; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_preferences
    ADD CONSTRAINT fkepakpib0qnm82vmaiismkqf88 FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: voucher_usages fkguvf95urdn2namu0hgiasgttx; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.voucher_usages
    ADD CONSTRAINT fkguvf95urdn2namu0hgiasgttx FOREIGN KEY (voucher_id) REFERENCES public.vouchers(id);


--
-- Name: wishlists fkl7ao98u2bm8nijc1rv4jobcrx; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wishlists
    ADD CONSTRAINT fkl7ao98u2bm8nijc1rv4jobcrx FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: user_addresses fkn2fisxyyu3l9wlch3ve2nocgp; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_addresses
    ADD CONSTRAINT fkn2fisxyyu3l9wlch3ve2nocgp FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: payment_transactions fknsous9qyrjv5ss8que6o6617; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_transactions
    ADD CONSTRAINT fknsous9qyrjv5ss8que6o6617 FOREIGN KEY (order_id) REFERENCES public.orders(id);


--
-- Name: order_items fkocimc7dtr037rh4ls4l95nlfi; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT fkocimc7dtr037rh4ls4l95nlfi FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: products fkog2rp4qthbtt2lfyhfo32lsw9; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT fkog2rp4qthbtt2lfyhfo32lsw9 FOREIGN KEY (category_id) REFERENCES public.categories(id);


--
-- Name: product_variants fkosqitn4s405cynmhb87lkvuau; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_variants
    ADD CONSTRAINT fkosqitn4s405cynmhb87lkvuau FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: users fkp56c1712k691lhsyewcssf40f; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT fkp56c1712k691lhsyewcssf40f FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- Name: cart_items fkpcttvuq4mxppo8sxggjtn5i2c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT fkpcttvuq4mxppo8sxggjtn5i2c FOREIGN KEY (cart_id) REFERENCES public.carts(id);


--
-- Name: categories fksaok720gsu4u2wrgbk10b5n8d; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT fksaok720gsu4u2wrgbk10b5n8d FOREIGN KEY (parent_id) REFERENCES public.categories(id);


--
-- Name: showroom_appointments fksky6qlr5ag072c22qj511no0i; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.showroom_appointments
    ADD CONSTRAINT fksky6qlr5ag072c22qj511no0i FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: product_option_values product_option_values_option_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_option_values
    ADD CONSTRAINT product_option_values_option_id_fkey FOREIGN KEY (option_id) REFERENCES public.product_options(id) ON DELETE CASCADE;


--
-- Name: product_options product_options_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_options
    ADD CONSTRAINT product_options_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: product_specifications product_specifications_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_specifications
    ADD CONSTRAINT product_specifications_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--


