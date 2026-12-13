-- LaLiga-Data-Analysis | 01_preparacion_datos.sql
-- Crea la base de datos, carga el CSV y deja los datos listos para analizar.
--
-- Antes de ejecutar:
--   1. Cambia la ruta del LOAD DATA (parte 2) por la ruta de tu CSV, con barras /
--   2. En la conexión de Workbench: Advanced > Others > OPT_LOCAL_INFILE=1


-- PARTE 1: base de datos y tabla en bruto
-- La tabla en bruto es una copia del CSV, todo en texto, sin tocar nada.

CREATE DATABASE IF NOT EXISTS laliga CHARACTER SET utf8mb4;
USE laliga;

DROP TABLE IF EXISTS partidos_bruto;

CREATE TABLE partidos_bruto (
    temporada          VARCHAR(10),
    jornada            VARCHAR(10),
    fecha_texto        VARCHAR(20),
    hora_texto         VARCHAR(10),
    equipo_local       VARCHAR(60),
    equipo_visitante   VARCHAR(60),
    resultado_texto    VARCHAR(10),
    arbitro_texto      VARCHAR(80)
);


-- PARTE 2: cargar el CSV

SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE 'RUTA/COMPLETA/AL/data/partidos_LaLiga.csv'
INTO TABLE partidos_bruto
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

SELECT COUNT(*) FROM partidos_bruto;    -- debe salir 3800


-- PARTE 3: limpieza
-- Se crea la tabla "partidos" a partir de la tabla en bruto:
--   - Solo temporadas 2013-14 a 2021-22 (la 2022-23 está incompleta)
--   - La fecha pasa a tipo fecha y la hora a tipo hora
--   - Donde no hay fecha u hora (guiones) se deja NULL
--   - El marcador "2-1" se separa en goles_local y goles_visitante
--   - Se quita la columna del árbitro, no se usa en el proyecto

DROP VIEW IF EXISTS partidos_por_equipo;
DROP TABLE IF EXISTS partidos;

CREATE TABLE partidos (
    id_partido        INT AUTO_INCREMENT PRIMARY KEY,
    temporada         VARCHAR(7),
    jornada           INT,
    fecha             DATE,
    hora              TIME,
    equipo_local      VARCHAR(50),
    equipo_visitante  VARCHAR(50),
    goles_local       INT,
    goles_visitante   INT
);

INSERT INTO partidos
    (temporada, jornada, fecha, hora, equipo_local, equipo_visitante, goles_local, goles_visitante)
SELECT
    temporada,
    jornada,
    IF(fecha_texto = '--/--/--', NULL, STR_TO_DATE(SUBSTRING(fecha_texto, 5), '%d.%m.%Y')),
    IF(hora_texto = '-- : --', NULL, hora_texto),
    equipo_local,
    equipo_visitante,
    SUBSTRING_INDEX(resultado_texto, '-', 1),
    SUBSTRING_INDEX(resultado_texto, '-', -1)
FROM partidos_bruto
WHERE temporada <> '2022-23';

-- Vista con una fila por equipo y partido (sirve para clasificaciones y rachas).
-- Cada partido aparece dos veces: una por el local y otra por el visitante.
CREATE VIEW partidos_por_equipo AS
SELECT id_partido, temporada, jornada, fecha,
       equipo_local AS equipo, equipo_visitante AS rival, 'Local' AS condicion,
       goles_local AS goles_favor, goles_visitante AS goles_contra,
       CASE WHEN goles_local > goles_visitante THEN 3
            WHEN goles_local = goles_visitante THEN 1
            ELSE 0 END AS puntos
FROM partidos
UNION ALL
SELECT id_partido, temporada, jornada, fecha,
       equipo_visitante, equipo_local, 'Visitante',
       goles_visitante, goles_local,
       CASE WHEN goles_visitante > goles_local THEN 3
            WHEN goles_visitante = goles_local THEN 1
            ELSE 0 END
FROM partidos;


-- PARTE 4: comprobaciones

SELECT COUNT(*) FROM partidos;                          -- 3420

SELECT temporada, COUNT(*) AS partidos, COUNT(DISTINCT equipo_local) AS equipos
FROM partidos
GROUP BY temporada;                                     -- 380 partidos y 20 equipos en cada una

SELECT * FROM partidos WHERE fecha IS NULL;             -- 1 partido sin fecha (Villarreal - Alavés)

SELECT MIN(fecha), MAX(fecha) FROM partidos;            -- 2013-08-17 a 2022-05-22

SELECT temporada, equipo, COUNT(*) AS jugados
FROM partidos_por_equipo
GROUP BY temporada, equipo
HAVING COUNT(*) <> 38;                                  -- no debe salir ninguna fila
