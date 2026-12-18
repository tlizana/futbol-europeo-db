-- Consultas de la aplicación web (app/futbol/views.py)
-- En la app, los valores entre comillas llegan como parámetros (%s),
-- en sentencias precompiladas que evitan la inyección SQL.
-- Aquí se muestran con valores de ejemplo para correrlas directo en psql.


-- 1. Tabla de posiciones de una liga en una temporada
--    Usa la vista vista_puntos_equipo (definida en 01_schema.sql).
--    Ejemplo: La Liga 2015/16 (temporada = 2015).
SELECT DENSE_RANK() OVER (ORDER BY SUM(v.puntos) DESC,
                                   SUM(v.goles_favor - v.goles_contra) DESC) AS posicion,
       t.team_long_name AS equipo,
       COUNT(*) AS partidos,
       SUM(v.puntos) AS puntos,
       SUM(v.goles_favor - v.goles_contra) AS diferencia_goles
FROM public.vista_puntos_equipo v
JOIN public.team t ON t.team_api_id = v.team_id
JOIN public.league l ON l.id = v.league_id
WHERE l.name = 'Spain LIGA BBVA' AND v.temporada = 2015
GROUP BY t.team_api_id, t.team_long_name
ORDER BY posicion;


-- 2. Evolución del rating de un jugador
--    LAG compara cada medición con la anterior del mismo jugador.
SELECT p.player_name AS jugador,
       p.birthday AS nacimiento,
       pa.date AS fecha,
       pa.overall_rating AS rating,
       LAG(pa.overall_rating) OVER (PARTITION BY p.player_api_id ORDER BY pa.date) AS rating_anterior,
       pa.overall_rating
         - LAG(pa.overall_rating) OVER (PARTITION BY p.player_api_id ORDER BY pa.date) AS variacion
FROM public.player p
JOIN public.player_attributes pa ON pa.player_api_id = p.player_api_id
WHERE p.player_name = 'Lionel Messi'
ORDER BY p.player_api_id, pa.date;


-- 3. Los 10 jugadores con más partidos en una liga
SELECT p.player_name AS jugador,
       COUNT(a.match_id) AS partidos_jugados
FROM public.player p
JOIN public.alineacion a ON a.player_id = p.player_api_id
WHERE a.match_id IN (
    SELECT m.id
    FROM public.match m
    JOIN public.league l ON l.id = m.league_id
    WHERE l.name = 'Spain LIGA BBVA'
)
GROUP BY p.player_api_id, p.player_name
ORDER BY partidos_jugados DESC
LIMIT 10;
