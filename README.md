# LaLiga Data Analysis (2013/14 – 2021/22)

Proyecto de portfolio de análisis de datos sobre los resultados de LaLiga, realizado con **MySQL**, **Python (pandas)** y **Power BI**.

## Dashboard de Power BI

### Resumen
![Página Resumen](images/ResumenLaliga.png)

### Clasificación
![Página Clasificación](images/ClasificacionLaliga.png)

### Equipo
![Página Equipo](images/EquiposLaliga.png)

Archivos: [`powerbi/LaligaAnalisis.pbix`](powerbi/LaligaAnalisis.pbix) y su exportación en PDF [`powerbi/LaligaAnalisis.pdf`](powerbi/LaligaAnalisis.pdf).

## Dataset

- **Archivo:** `partidos_LaLiga.csv`
- **Fuente:** [Zenodo – https://zenodo.org/records/7831873](https://zenodo.org/records/7831873)
- **Autores:** Pol Vallès i Closa y Guillem de la Calle Vicente
- **Licencia:** [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)

El CSV contiene 3.800 partidos de 10 temporadas. La temporada **2022-23 se excluye** porque está incompleta (solo 280 de sus 380 partidos tienen resultado). El análisis cubre **9 temporadas, de 2013-14 a 2021-22 (3.420 partidos)**.

Los datos de árbitros se descartaron porque faltan casi todos en 2013-14 y en 2022-23.

## Herramientas

| Herramienta | Uso |
|---|---|
| MySQL (Workbench) | Carga y limpieza de datos, tabla de clasificación y consultas de análisis |
| Python (pandas) | Notebook de introducción con los mismos cálculos que en SQL |
| Power BI Desktop | Dashboard interactivo (medidas DAX) |

## Estructura del repositorio

```
LaLiga-Data-Analysis/
├── data/        # partidos_LaLiga.csv
├── sql/         # 01_preparacion_datos.sql, 02_consultas_analisis.sql, 03_clasificacion.sql
├── python/      # analisis_laliga.ipynb
├── powerbi/     # LaligaAnalisis.pbix y exportación en PDF
├── images/      # Capturas del dashboard
├── README.md
└── .gitignore
```

## Flujo de trabajo

1. **SQL (`01`)**: el CSV se carga como texto en `partidos_bruto` y se limpia en `partidos` (3.420 filas) con los tipos correctos (fecha, hora, goles). Una vista, `partidos_por_equipo`, deja una fila por equipo y partido.
2. **SQL (`02`)**: consultas de análisis: goles por temporada, ventaja de jugar en casa, mayores goleadas y partidos con más goles.
3. **SQL (`03`)**: tabla `clasificacion` (20 equipos x 9 temporadas = 180 filas) y campeón de cada temporada. En los empates a puntos se desempata por diferencia de goles, no por enfrentamientos directos.
4. **Python**: notebook básico con pandas que repite algunos de esos cálculos para compararlos con SQL.
5. **Power BI**: el dashboard se conecta a MySQL y usa una tabla `Temporadas` relacionada con `partidos` y `clasificacion` para que un único selector filtre las páginas.

## Páginas del dashboard

- **Resumen:** partidos, goles por partido, % de victorias locales, goles totales, resultados por temporada (columnas apiladas al 100 %), goles por partido por temporada y campeón de cada temporada.
- **Clasificación:** tabla de la temporada elegida y goles a favor y en contra por equipo.
- **Equipo:** elige un equipo y una temporada para ver puntos, victorias, posición, puntos y posición por temporada, goles a favor y en contra, reparto de resultados y evolución de los puntos jornada a jornada.

## Cifras de referencia (las 9 temporadas)

- 3.420 partidos: 1.558 victorias locales, 880 empates y 982 victorias visitantes.
- Goles por partido: de 2,94 (2016-17) a 2,48 (2019-20).
- Campeones por puntos: 2013-14 Atlético de Madrid (90), 2014-15 FC Barcelona (94), 2015-16 FC Barcelona (91), 2016-17 Real Madrid (93), 2017-18 FC Barcelona (93), 2018-19 FC Barcelona (87), 2019-20 Real Madrid (87), 2020-21 Atlético de Madrid (86), 2021-22 Real Madrid (86).

## Cómo reproducirlo

1. En MySQL Workbench, ejecuta en orden `sql/01_preparacion_datos.sql` (cambiando antes la ruta del CSV), `sql/02_consultas_analisis.sql` y `sql/03_clasificacion.sql`. La base de datos se llama `laliga`.
2. Abre `powerbi/LaligaAnalisis.pbix` en Power BI Desktop.

Notas:
- El `.pbix` guarda una copia de los datos, pero su conexión apunta a `localhost`. Para actualizarlos necesitas tu propia base de datos MySQL local `laliga` y, en Windows, MySQL Connector/NET.
- La columna `Posición` de la tabla `clasificacion` se calcula en Power BI con DAX (puntos y, en empate, diferencia de goles).
- El notebook de Python pide la contraseña de MySQL al ejecutarse; no hay credenciales guardadas.

