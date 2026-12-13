-- LaLiga-Data-Analysis | 02_consultas_analisis.sql
-- Consultas de análisis sobre la tabla partidos (temporadas 2013-14 a 2021-22).

USE laliga;


-- BLOQUE 1: consultas básicas

-- 1. Goles totales y goles por partido en cada temporada
SELECT temporada,
       COUNT(*) AS partidos,
       SUM(goles_local + goles_visitante) AS goles_totales,
       ROUND(AVG(goles_local + goles_visitante),2) AS goles_por_partido
FROM partidos
GROUP BY temporada
ORDER BY temporada;


-- 2. Ventaja de jugar en casa: victorias locales, empates y victorias visitantes por temporada
SELECT temporada,
       SUM(goles_local > goles_visitante) AS victorias_local,
       SUM(goles_local = goles_visitante) AS empates,
       SUM(goles_local < goles_visitante) AS victorias_visitante,
       ROUND(SUM(goles_local > goles_visitante) * 100 / COUNT(*), 1) AS pct_victorias_local
FROM partidos
GROUP BY temporada
ORDER BY temporada;


-- 3. Las 10 mayores goleadas (mayor diferencia de goles)
SELECT temporada, jornada, equipo_local, equipo_visitante,
       goles_local, goles_visitante,
       ABS(goles_local - goles_visitante) AS diferencia
FROM partidos
ORDER BY diferencia DESC, temporada
LIMIT 10;


-- 4. Los 10 partidos con más goles
SELECT temporada, jornada, equipo_local, equipo_visitante,
       goles_local, goles_visitante,
       goles_local + goles_visitante AS goles_totales
FROM partidos
ORDER BY goles_totales DESC, temporada
LIMIT 10;
