--
-- PostgreSQL database dump
--

\restrict S54BI78Ks058sjzm15cwZnh87CfUbORY63t0huxdCbO47wedGCoBGmj0AW2qkxc

-- Dumped from database version 17.11 (Debian 17.11-0+deb13u1)
-- Dumped by pg_dump version 17.11 (Debian 17.11-0+deb13u1)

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: alineacion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.alineacion (
    match_id integer NOT NULL,
    player_id integer NOT NULL,
    local character varying(10) NOT NULL,
    pos_x integer,
    pos_y integer
);


--
-- Name: country; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.country (
    id integer NOT NULL,
    name character varying(60) NOT NULL
);


--
-- Name: league; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.league (
    id integer NOT NULL,
    country_id integer NOT NULL,
    name character varying(100) NOT NULL
);


--
-- Name: match; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.match (
    id integer NOT NULL,
    match_api_id integer NOT NULL,
    league_id integer NOT NULL,
    home_team_api_id integer NOT NULL,
    away_team_api_id integer NOT NULL,
    stage integer NOT NULL,
    date date NOT NULL,
    home_team_goal integer NOT NULL,
    away_team_goal integer NOT NULL
);


--
-- Name: player; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.player (
    id integer NOT NULL,
    player_api_id integer NOT NULL,
    player_fifa_api_id integer,
    player_name character varying(100) NOT NULL,
    birthday date,
    height double precision,
    weight integer
);


--
-- Name: player_attributes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.player_attributes (
    player_api_id integer NOT NULL,
    date date NOT NULL,
    overall_rating integer,
    potential integer,
    preferred_foot character varying(10),
    attacking_work_rate character varying(10),
    defensive_work_rate character varying(10),
    crossing integer
);


--
-- Name: team; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.team (
    id integer NOT NULL,
    team_api_id integer NOT NULL,
    team_fifa_api_id integer,
    team_long_name character varying(100) NOT NULL,
    team_short_name character varying(10) NOT NULL
);


--
-- Name: team_attributes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.team_attributes (
    team_api_id integer NOT NULL,
    date date NOT NULL,
    buildupplayspeed integer,
    buildupplaydribbling integer,
    buildupplaypassing integer,
    chancecreationpassing integer,
    defencepressure integer
);


--
-- Name: vista_puntos_equipo; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_puntos_equipo AS
 SELECT match.league_id,
        CASE
            WHEN (EXTRACT(month FROM match.date) >= (7)::numeric) THEN EXTRACT(year FROM match.date)
            ELSE (EXTRACT(year FROM match.date) - (1)::numeric)
        END AS temporada,
    match.home_team_api_id AS team_id,
    match.home_team_goal AS goles_favor,
    match.away_team_goal AS goles_contra,
        CASE
            WHEN (match.home_team_goal > match.away_team_goal) THEN 3
            WHEN (match.home_team_goal = match.away_team_goal) THEN 1
            ELSE 0
        END AS puntos
   FROM public.match
UNION ALL
 SELECT match.league_id,
        CASE
            WHEN (EXTRACT(month FROM match.date) >= (7)::numeric) THEN EXTRACT(year FROM match.date)
            ELSE (EXTRACT(year FROM match.date) - (1)::numeric)
        END AS temporada,
    match.away_team_api_id AS team_id,
    match.away_team_goal AS goles_favor,
    match.home_team_goal AS goles_contra,
        CASE
            WHEN (match.away_team_goal > match.home_team_goal) THEN 3
            WHEN (match.away_team_goal = match.home_team_goal) THEN 1
            ELSE 0
        END AS puntos
   FROM public.match;


--
-- Name: alineacion alineacion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alineacion
    ADD CONSTRAINT alineacion_pkey PRIMARY KEY (match_id, player_id);


--
-- Name: country country_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.country
    ADD CONSTRAINT country_name_key UNIQUE (name);


--
-- Name: country country_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.country
    ADD CONSTRAINT country_pkey PRIMARY KEY (id);


--
-- Name: league league_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.league
    ADD CONSTRAINT league_pkey PRIMARY KEY (id);


--
-- Name: match match_match_api_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.match
    ADD CONSTRAINT match_match_api_id_key UNIQUE (match_api_id);


--
-- Name: match match_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.match
    ADD CONSTRAINT match_pkey PRIMARY KEY (id);


--
-- Name: player_attributes player_attributes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.player_attributes
    ADD CONSTRAINT player_attributes_pkey PRIMARY KEY (player_api_id, date);


--
-- Name: player player_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.player
    ADD CONSTRAINT player_pkey PRIMARY KEY (id);


--
-- Name: player player_player_api_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.player
    ADD CONSTRAINT player_player_api_id_key UNIQUE (player_api_id);


--
-- Name: player player_player_fifa_api_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.player
    ADD CONSTRAINT player_player_fifa_api_id_key UNIQUE (player_fifa_api_id);


--
-- Name: team_attributes team_attributes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team_attributes
    ADD CONSTRAINT team_attributes_pkey PRIMARY KEY (team_api_id, date);


--
-- Name: team team_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team
    ADD CONSTRAINT team_pkey PRIMARY KEY (id);


--
-- Name: team team_team_api_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team
    ADD CONSTRAINT team_team_api_id_key UNIQUE (team_api_id);


--
-- Name: idx_alineacion_player_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_alineacion_player_id ON public.alineacion USING btree (player_id);


--
-- Name: idx_match_away_team_api_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_match_away_team_api_id ON public.match USING btree (away_team_api_id);


--
-- Name: idx_match_home_team_api_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_match_home_team_api_id ON public.match USING btree (home_team_api_id);


--
-- Name: idx_match_league_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_match_league_id ON public.match USING btree (league_id);


--
-- Name: idx_player_player_name; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_player_player_name ON public.player USING btree (player_name);


--
-- Name: alineacion alineacion_match_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alineacion
    ADD CONSTRAINT alineacion_match_id_fkey FOREIGN KEY (match_id) REFERENCES public.match(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: alineacion alineacion_player_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alineacion
    ADD CONSTRAINT alineacion_player_id_fkey FOREIGN KEY (player_id) REFERENCES public.player(player_api_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: league league_country_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.league
    ADD CONSTRAINT league_country_id_fkey FOREIGN KEY (country_id) REFERENCES public.country(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: match match_away_team_api_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.match
    ADD CONSTRAINT match_away_team_api_id_fkey FOREIGN KEY (away_team_api_id) REFERENCES public.team(team_api_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: match match_home_team_api_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.match
    ADD CONSTRAINT match_home_team_api_id_fkey FOREIGN KEY (home_team_api_id) REFERENCES public.team(team_api_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: match match_league_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.match
    ADD CONSTRAINT match_league_id_fkey FOREIGN KEY (league_id) REFERENCES public.league(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: player_attributes player_attributes_player_api_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.player_attributes
    ADD CONSTRAINT player_attributes_player_api_id_fkey FOREIGN KEY (player_api_id) REFERENCES public.player(player_api_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: team_attributes team_attributes_team_api_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team_attributes
    ADD CONSTRAINT team_attributes_team_api_id_fkey FOREIGN KEY (team_api_id) REFERENCES public.team(team_api_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict S54BI78Ks058sjzm15cwZnh87CfUbORY63t0huxdCbO47wedGCoBGmj0AW2qkxc

