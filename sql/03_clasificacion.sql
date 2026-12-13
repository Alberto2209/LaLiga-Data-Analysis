-- LaLiga-Data-Analysis | 03_clasificacion.sql
-- Crea la tabla clasificacion (20 equipos x 9 temporadas = 180 filas) a partir de la vista
-- partidos_por_equipo, y consulta los campeones de cada temporada.
-- Es la tabla que usa Power BI. Ejecutar después de 01_preparacion_datos.sql.
-- En empates a puntos se desempata por diferencia de goles (no por enfrentamientos directos).

USE laliga;

DROP TABLE IF EXISTS clasificacion;

CREATE TABLE clasificacion AS
SELECT temporada,
       equipo,
       COUNT(*)                  AS partidos,
       SUM(puntos = 3)           AS ganados,
       SUM(puntos = 1)           AS empatados,
       SUM(puntos = 0)           AS perdidos,
       SUM(goles_favor)          AS goles_favor,
       SUM(goles_contra)         AS goles_contra,
       SUM(goles_favor) - SUM(goles_contra) AS diferencia,
       SUM(puntos)               AS puntos
FROM partidos_por_equipo
GROUP BY temporada, equipo;


-- Comprobaciones

SELECT COUNT(*) FROM clasificacion;                     -- 180

SELECT temporada, COUNT(*) AS equipos
FROM clasificacion
GROUP BY temporada;                                     -- 20 equipos en cada temporada


-- Campeón de cada temporada (más puntos; desempate por diferencia de goles)
SELECT temporada, equipo, puntos
FROM (
    SELECT temporada, equipo, puntos,
           RANK() OVER (PARTITION BY temporada ORDER BY puntos DESC, diferencia DESC) AS posicion
    FROM clasificacion
) AS t
WHERE posicion = 1
ORDER BY temporada;
