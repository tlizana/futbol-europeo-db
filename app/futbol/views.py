from django.shortcuts import render
from django.db import connection


def ejecutar(sql, params):
    # Los valores van aparte con %s: sentencia precompilada, segura contra inyección
    with connection.cursor() as cursor:
        cursor.execute(sql, params)
        columnas = [c[0] for c in cursor.description]
        filas = cursor.fetchall()
    return columnas, filas


def inicio(request):
    return render(request, 'futbol/inicio.html')


def posiciones(request):
    liga = request.GET.get('liga', '').strip()
    temporada = request.GET.get('temporada', '').strip()
    columnas, filas = [], []
    buscado = bool(liga) and temporada.isdigit()
    if buscado:
        sql = """
            SELECT DENSE_RANK() OVER (ORDER BY SUM(v.puntos) DESC,
                                             SUM(v.goles_favor - v.goles_contra) DESC) AS posicion,
                   t.team_long_name AS equipo,
                   COUNT(*) AS partidos,
                   SUM(v.puntos) AS puntos,
                   SUM(v.goles_favor - v.goles_contra) AS diferencia_goles
            FROM public.vista_puntos_equipo v
            JOIN public.team t ON t.team_api_id = v.team_id
            JOIN public.league l ON l.id = v.league_id
            WHERE l.name = %s AND v.temporada = %s
            GROUP BY t.team_api_id, t.team_long_name
            ORDER BY posicion
        """
        columnas, filas = ejecutar(sql, [liga, int(temporada)])
    return render(request, 'futbol/consulta.html', {
        'titulo': 'Tabla de posiciones',
        'campos': [('liga', 'Liga (ej: Spain LIGA BBVA)', liga),
                   ('temporada', 'Temporada (ej: 2015 = 2015/16)', temporada)],
        'columnas': columnas, 'filas': filas, 'buscado': buscado,
    })


def jugador(request):
    nombre = request.GET.get('nombre', '').strip()
    columnas, filas = [], []
    if nombre:
        sql = """
            SELECT p.player_name AS jugador,
                   p.birthday AS nacimiento,
                   pa.date AS fecha,
                   pa.overall_rating AS rating,
                   LAG(pa.overall_rating) OVER (PARTITION BY p.player_api_id ORDER BY pa.date) AS rating_anterior,
                   pa.overall_rating
                     - LAG(pa.overall_rating) OVER (PARTITION BY p.player_api_id ORDER BY pa.date) AS variacion
            FROM public.player p
            JOIN public.player_attributes pa ON pa.player_api_id = p.player_api_id
            WHERE p.player_name = %s
            ORDER BY p.player_api_id, pa.date
        """
        columnas, filas = ejecutar(sql, [nombre])
    return render(request, 'futbol/consulta.html', {
        'titulo': 'Evolución del rating de un jugador',
        'campos': [('nombre', 'Jugador (ej: Lionel Messi)', nombre)],
        'columnas': columnas, 'filas': filas, 'buscado': bool(nombre),
    })


def partidos(request):
    liga = request.GET.get('liga', '').strip()
    columnas, filas = [], []
    if liga:
        sql = """
            SELECT p.player_name AS jugador,
                   COUNT(a.match_id) AS partidos_jugados
            FROM public.player p
            JOIN public.alineacion a ON a.player_id = p.player_api_id
            WHERE a.match_id IN (
                SELECT m.id
                FROM public.match m
                JOIN public.league l ON l.id = m.league_id
                WHERE l.name = %s
            )
            GROUP BY p.player_api_id, p.player_name
            ORDER BY partidos_jugados DESC
            LIMIT 10
        """
        columnas, filas = ejecutar(sql, [liga])
    return render(request, 'futbol/consulta.html', {
        'titulo': 'Jugadores con más partidos en una liga',
        'campos': [('liga', 'Liga (ej: Spain LIGA BBVA)', liga)],
        'columnas': columnas, 'filas': filas, 'buscado': bool(liga),
    })
