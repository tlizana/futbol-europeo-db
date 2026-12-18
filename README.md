# Base de datos de fútbol europeo (2008–2016)

Base de datos PostgreSQL de 8 tablas y más de 764.000 filas, construida a partir de datos crudos de Kaggle, con una aplicación web en Django para consultarla.

Proyecto semestral del curso **CC3201 Bases de Datos** (Departamento de Ciencias de la Computación, Universidad de Chile), desarrollado entre agosto y noviembre de 2026 por un equipo de 4 personas y publicado en diciembre de 2026. Mis partes fueron la **limpieza y transformación de los datos** y la **aplicación web**.

![Demo de la aplicación](docs/capturas/demo.gif)

## Datos

- **Fuente:** [European Soccer Database](https://www.kaggle.com/datasets/hugomathien/soccer) (Kaggle): un archivo SQLite de unos 300 MB con 7 tablas y sin llaves foráneas declaradas.
- **Resultado:** 8 tablas normalizadas con 25.979 partidos, 11.060 jugadores, 299 equipos, 11 países y 542.267 alineaciones.
- Los datos no se incluyen en el repositorio; se descargan desde Kaggle.

## Modelo

![Diagrama entidad-relación](docs/diagrama_er.png)

- Diseño entidad-relación traducido a un esquema relacional en **BCNF**, con la lista de dependencias funcionales de cada tabla.
- `player_attributes` y `team_attributes` son entidades débiles: la fecha es parte de su llave, porque los atributos cambian con el tiempo.
- `match` se relaciona dos veces con `team` (local y visita).
- `alineacion` es una relación muchos a muchos entre jugadores y partidos, con la posición de cada jugador en la cancha.

El esquema completo, con la vista y los índices, está en [`sql/01_schema.sql`](sql/01_schema.sql).

## Limpieza y transformación de datos

Antes de cargar, revisamos la calidad de los datos con SQL sobre el SQLite original:

- **Duplicados:** 835 pares (jugador, fecha) repetidos en `player_attributes`. Por cada par se conservó el registro más reciente.
- **Tabla de partidos:** se redujo de unas 115 columnas a 9.
- **Unpivot:** las 22 columnas de jugadores de cada partido (con sus coordenadas) se convirtieron en filas, uniendo 22 `SELECT` con `UNION ALL`. El resultado es la tabla `alineacion`, con 542.267 filas tras quitar 14 repetidas.
- **Carga:** 8 archivos CSV cargados en PostgreSQL con `\copy`, en orden de llaves foráneas: country, league, team, player, match, atributos y alineacion.

## Consultas

La aplicación tiene 3 consultas, todas en [`sql/04_consultas.sql`](sql/04_consultas.sql):

| Consulta | Qué responde | Técnicas SQL |
| --- | --- | --- |
| Tabla de posiciones | Posición, puntos y diferencia de goles de cada equipo en una liga y temporada | Vista, joins, `SUM`, `DENSE_RANK` |
| Evolución de un jugador | Cómo cambió el rating de un jugador en el tiempo | Función de ventana `LAG` con `PARTITION BY` |
| Más partidos en una liga | Los 10 jugadores con más partidos en una liga | Subconsulta con `IN`, `GROUP BY`, `LIMIT` |

![Tabla de posiciones](docs/capturas/posiciones.png)

## Validación contra la realidad

Antes de la entrega comparamos los resultados con datos reales y encontramos dos errores de lógica:

- La tabla de La Liga mostraba **23 equipos** (son 20), porque agrupaba por año calendario en vez de por temporada. Se corrigió calculando la temporada a partir del mes del partido.
- Un jugador sumaba **341 partidos**, más que el máximo posible (8 temporadas × 38 = 304), porque se agrupaba solo por nombre y se mezclaban jugadores homónimos. Se corrigió agrupando también por el identificador del jugador.

Tras las correcciones, La Liga 2015/16 muestra 20 equipos con 38 partidos cada uno, y el Barcelona sale campeón con 91 puntos, igual que en la realidad.

## Seguridad

Todas las consultas usan **sentencias precompiladas**: los valores del usuario se pasan aparte como parámetros (`%s`) y nunca se concatenan al SQL. Así, una entrada como `' OR 1=1 --` se trata como texto y no como código. Ver la función `ejecutar` en [`app/futbol/views.py`](app/futbol/views.py).

## Cómo correrlo

Requisitos: Python 3, PostgreSQL y los CSV generados a partir del dataset.

```bash
# 1. Crear la base y el esquema
createdb futbol
psql -d futbol -f sql/01_schema.sql

# 2. Cargar los CSV en orden de llaves foráneas (desde psql)
\copy country FROM 'country.csv' CSV HEADER
# ... league, team, player, match, player_attributes, team_attributes, alineacion

# 3. Correr la aplicación
python -m venv venv
venv\Scripts\activate          # en Linux o macOS: source venv/bin/activate
pip install -r requirements.txt
# Definir las variables de .env.example (DB_NAME, DB_USER, DB_PASSWORD, ...)
cd app
python manage.py runserver
```

La aplicación queda en http://localhost:8000.

## Tecnologías

PostgreSQL · SQL · Python · Django · psycopg2 · SQLite · DBeaver · Linux

## Autores

Equipo "Formidables" (Grupo 23), CC3201 Bases de Datos, Universidad de Chile, 2026:

- Tomás [Apellido]: limpieza y transformación de datos, aplicación web
- [Nombre Apellido]: [su parte]
- [Nombre Apellido]: [su parte]
- [Nombre Apellido]: [su parte]

## Uso de IA

Usé un asistente de IA (Claude) como apoyo para [completar: por ejemplo, revisar consultas, depurar la configuración de Django y redactar documentación]. Todas las consultas se verificaron contra datos reales, como se describe en la sección de validación.
