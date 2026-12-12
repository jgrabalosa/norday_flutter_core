"""Publica el arte de las prendas de Nori (N-13), de los objetos del cuarto (T-112b) y de las comidas (T-134).

A partir de las carpetas revisadas de cada prenda (las de `sacar_prenda.py` o
las de marketing: los PNG `<prenda>_<fase>[_<estado>].png` de 1024 x 1024 y su
`prenda.json`), deja una carpeta `arte/` lista para copiar al servidor:

  arte/manifiesto-v1.json
  arte/prendas/<prenda>_<fase>[_<estado>].<huella>.webp

Los objetos del cuarto (`--casa CARPETA`, una o más veces): la carpeta de una
tanda de marketing, con su `casa.json` y los PNG de cada pieza (en la carpeta
o en `piezas/`), cada uno del tamaño del lienzo de su casilla. Cada pieza entra
en el apartado `objetos` por su código de producto (`OBJETO_<CODIGO>`, salvo
las de `CODIGOS_PRODUCTO`) y deja:

  arte/objetos/<codigo>.<huella>.webp
  arte/objetos/<codigo>_cristal.<huella>.webp   (solo las ventanas)
  arte/objetos/<codigo>_tarjeta.<huella>.webp   (si casa.json la trae)
  arte/objetos/<codigo>_luz.<huella>.webp       (si casa.json la trae)

  - **El cristal de una ventana** es una máscara del tamaño de su lienzo: opaca
    donde la ventana es transparente y está encerrada por el marco (lo
    transparente que toca el borde del lienzo es de fuera, no cristal). La app
    recorta con ella el hueco de la pared: así vale cualquier forma (con arco
    o con barras), no solo un rectángulo.
  - **`patas`** (el sillón): las de `casa.json` (`patas_px`), tal cual: x, y y
    ancho en px del lienzo.
  - **`cristal_caja`** (solo las ventanas, T-112g): la caja de la máscara del
    cristal, `[x0, y0, x1, y1]` en px del lienzo con los extremos incluidos.
    Los exteriores (assets del core) la cubren centrados.
  - **Las tarjetas** se buscan primero en `tarjetas/` de la carpeta (como las
    entrega marketing) y si no, junto a las piezas.
  - **`silueta` y `base`** (T-112d2, todas menos pared, suelo y techo): la caja
    de lo dibujado y la base de la pieza, en px del lienzo, para las sombras
    de contacto y de patas (ver `silueta_y_base`).
  - `luz_casa.png` (`capa_luz`) no se publica: va en los assets del core.

Las comidas (`--comidas CARPETA`, una vez, T-134): la carpeta `para-la-app/`
de la entrega de marketing (nunca `taller/`), con los seis PNG de `COMIDAS`
(RGBA de 512 x 512; las huellas de `huellas.txt` se comprueban antes, a mano;
lo que no sea `.png` se ignora). Cada una entra en el apartado `comidas` por su
código de producto, sin tocar las demás, y deja:

  arte/comidas/<nombre>.<huella>.webp

  1. Cada PNG pasa a **WebP con el alfa sin pérdida** (`alpha_quality=100`;
     el color, a calidad 90): el borde no se ensucia. Se comprueba al
     descodificarlo: el alfa tiene que salir idéntico, o no se publica.
  2. La huella del nombre son los 8 primeros caracteres del SHA-256 **de los
     píxeles** del PNG (RGBA de 1024 x 1024, 8 bits, por filas), no del
     fichero: el mismo dibujo guardado otra vez da el mismo nombre, y un
     dibujo nuevo, otro (la app guarda las imágenes por su nombre, para
     siempre: `docs/funcionamiento/arte-prendas.md`).
  3. Cada prenda entra en el manifiesto por su código de producto
     (`PRENDA_<prenda en mayúsculas>`), sin tocar las demás; si se da
     `--manifiesto`, se parte de ese (el que ya está en el servidor).
  4. La nieve (`--nieve DESDE HASTA`, fechas `AAAA-MM-DD`) se pone o se quita
     (`--sin-nieve`); sin ninguna de las dos, se deja la que había.
  5. La Nori del login (T-036): `--login DESDE HASTA PRENDA [PRENDA...]`, una
     vez por periodo, pone en el apartado `login` qué lleva puesto Nori en la
     pantalla de entrada esos días, la misma para todos. La prenda se da por
     su código corto (`gorro_noel`) o de producto (`PRENDA_GORRO_NOEL`) y se
     guarda como de producto; tiene que estar en el manifiesto, una por sitio
     y sin periodos que se pisen. `--sin-login` lo quita; sin ninguna de las
     dos, se deja el que había.

Uso, desde la raíz del paquete (Python 3 con Pillow y NumPy):
  py tool/nori_canonica/publicar_arte.py [CARPETA...] [--casa CARPETA ...]
      [--comidas CARPETA] --salida SALIDA
      [--manifiesto MANIFIESTO] [--nieve 2026-11-20 2027-01-06 | --sin-nieve]
      [--login 2026-11-24 2027-01-07 gorro_noel [--login ...] | --sin-login]
(al menos una carpeta de prenda, un --casa o --comidas)

SALIDA tiene que estar vacía o no existir. Si algo no se puede publicar, no
queda nada en ella. Sin `--manifiesto` se parte de cero: el manifiesto que se
suba sustituye al del servidor, así que tiene que llevar todas las prendas.

Después: primero a staging (`scp -r SALIDA/arte/* …`), se mira en la app de
prueba, y luego a producción (`encargos/arte-servidor.md`, §3).
"""
import argparse
import datetime
import hashlib
import json
import os
import re
import shutil
import sys

import numpy as np
from PIL import Image

LADO = 1024
FASES = ("huevo", "cria", "adulto")
ESTADOS = ("sonriente", "triste", "dormido", "exultante")
CALIDAD_COLOR = 90
VERSION_MANIFIESTO = 1


SITIOS = ("cabeza", "cuerpo")
CAPAS_OCULTABLES = ("brote",)

# Las casillas del cuarto que pueden tener objetos: las de `casillasCasa` del
# core (lib/theme/casa_nori.dart) más la ventana (T-112c).
CASILLAS = ("alfombra", "planta", "lampara_leer", "cama", "mesilla", "despertador",
            "libreria", "sillon", "lampara_techo", "cortina", "pared", "suelo",
            "techo", "ventana")

# El código de producto de una pieza es OBJETO_<CODIGO EN MAYÚSCULAS>, salvo
# estas: la alfombra básica es la alfombra redonda de siempre (el regalo de
# bienvenida, T-112a).
CODIGOS_PRODUCTO = {"alfombra_basica": "OBJETO_ALFOMBRA_REDONDA"}

LADO_TARJETA = 256

# Por debajo de este alfa, un píxel de la ventana cuenta como transparente para
# el cristal: el borde suavizado del marco queda dentro del hueco, y el marco,
# que se pinta encima, lo tapa.
ALFA_CRISTAL = 128

# La silueta y la base (T-112d2), como `sombra_contacto` de escena.py de
# marketing: un píxel es de la pieza con alfa > ALFA_SILUETA, y la base son las
# filas de la silueta a menos de max(BASE_MIN_PX, BASE_FRACCION · alto) de la
# de más abajo. escena.py mide en px de pantalla (mínimo 6); el lienzo va a
# 655 px por H y la pantalla a 213,2, así que 6 px de pantalla son unos 18 de
# lienzo. Los fondos (opacos) no llevan ni silueta ni base.
ALFA_SILUETA = 40
BASE_FRACCION = 0.04
BASE_MIN_PX = 18
FONDOS = ("pared", "suelo", "techo")

# Si el cristal es más pequeño que esto (fracción del lienzo), algo va mal
# (una ventana sin marco cerrado, por ejemplo): no se publica.
CRISTAL_MINIMO = 0.05


# Las comidas (T-134): el fichero de la entrega de marketing y su código de
# producto. Los PNG, RGBA de LADO_COMIDA x LADO_COMIDA (el pedido del 9-dic).
COMIDAS = {
    "agua_fresca.png": "COMIDA_AGUA_FRESCA",
    "bayas.png": "COMIDA_BASICA",
    "chocolate.png": "COMIDA_CHOCOLATE",
    "turron.png": "COMIDA_TURRON",
    "agua_gas.png": "COMIDA_AGUA_GAS",
    "miel.png": "COMIDA_MIEL",
}
LADO_COMIDA = 512


class ErrorArte(Exception):
    """Algo no se puede publicar: no queda nada escrito en la salida."""


def leer_json(ruta):
    """Un JSON en UTF-8, con o sin BOM (el Bloc de notas y PowerShell 5.1 lo
    ponen). Si no se puede leer, `ErrorArte`."""
    try:
        with open(ruta, encoding="utf-8-sig") as f:
            return json.load(f)
    except (OSError, UnicodeDecodeError, json.JSONDecodeError) as e:
        raise ErrorArte(f"{ruta}: no se puede leer como JSON en UTF-8 ({e})") from e


def huella_pixeles(imagen):
    """SHA-256 de los píxeles RGBA de 8 bits, por filas (como `huellas.txt`)."""
    pixeles = np.array(imagen.convert("RGBA"), dtype=np.uint8)
    return hashlib.sha256(pixeles.tobytes()).hexdigest()


def clave_imagen(nombre, prenda):
    """`gorro_lana_cria_dormido.png` → `cria_dormido`; si no casa, `None`."""
    m = re.fullmatch(re.escape(prenda) + r"_([a-z]+)(?:_([a-z]+))?\.png", nombre)
    if not m:
        return None
    fase, estado = m.group(1), m.group(2)
    if fase not in FASES or (estado is not None and estado not in ESTADOS):
        return None
    return fase if estado is None else f"{fase}_{estado}"


def leer_prenda(carpeta):
    """La prenda de una carpeta: su `prenda.json` y sus PNG, ya comprobados."""
    ruta_json = os.path.join(carpeta, "prenda.json")
    if not os.path.isfile(ruta_json):
        raise ErrorArte(f"{carpeta}: falta prenda.json")
    datos = leer_json(ruta_json)
    if not isinstance(datos, dict):
        raise ErrorArte(f"{ruta_json}: no es un objeto JSON")
    codigo = datos.get("codigo")
    if not isinstance(codigo, str) or not re.fullmatch(r"[a-z][a-z0-9_]*", codigo):
        raise ErrorArte(f"{carpeta}: el código de prenda.json no es válido: {codigo!r}")
    sitio = datos.get("sitio")
    if sitio not in SITIOS:
        raise ErrorArte(f"{carpeta}: el sitio tiene que ser uno de {SITIOS}: {sitio!r}")
    fases = datos.get("fases") or []
    if not isinstance(fases, list) or not fases or any(f not in FASES for f in fases):
        raise ErrorArte(f"{carpeta}: fases no válidas: {fases!r}")
    oculta = datos.get("oculta") or []
    if not isinstance(oculta, list) or any(c not in CAPAS_OCULTABLES for c in oculta):
        raise ErrorArte(f"{carpeta}: «oculta» solo admite {CAPAS_OCULTABLES}: {oculta!r}")
    subida = datos.get("subidaBrote") or {}
    if not isinstance(subida, dict) or any(
        k not in fases or isinstance(v, bool) or not isinstance(v, int) or v < 0
        for k, v in subida.items()
    ):
        raise ErrorArte(f"{carpeta}: «subidaBrote» va por fase de «fases», en píxeles enteros: {subida!r}")

    imagenes = {}
    for nombre in sorted(os.listdir(carpeta)):
        if not nombre.lower().endswith(".png"):
            continue
        if nombre != nombre.lower():
            # En Windows es fácil que salga «.PNG»: no se salta sin avisar.
            raise ErrorArte(f"{carpeta}: {nombre} tiene que ir en minúsculas")
        clave = clave_imagen(nombre, codigo)
        if clave is None:
            raise ErrorArte(f"{carpeta}: {nombre} no se llama {codigo}_<fase>[_<estado>].png")
        if clave.split("_")[0] not in fases:
            raise ErrorArte(f"{carpeta}: {nombre} es de una fase que no está en «fases»")
        ruta = os.path.join(carpeta, nombre)
        comprobar_png(ruta)
        imagenes[clave] = ruta
    for fase in fases:
        if fase not in imagenes:
            raise ErrorArte(f"{carpeta}: falta {codigo}_{fase}.png")

    entrada = {"sitio": sitio, "fases": list(fases), "oculta": list(oculta)}
    if subida:
        entrada["subidaBrote"] = dict(subida)
    return codigo, entrada, imagenes


def comprobar_png(ruta):
    """Que se abre y mide 1024 x 1024, antes de convertir nada."""
    try:
        with Image.open(ruta) as img:
            img.verify()
        with Image.open(ruta) as img:
            tamano = img.size
    except (OSError, SyntaxError) as e:
        raise ErrorArte(f"{ruta}: no es un PNG que se pueda leer ({e})") from e
    if tamano != (LADO, LADO):
        raise ErrorArte(f"{ruta}: mide {tamano}, no {LADO} x {LADO}")


def a_webp(ruta_png, carpeta_destino):
    """Convierte un PNG (ya comprobado) y devuelve (nombre del WebP, informe).
    Comprueba que el alfa sale idéntico; si no, borra el WebP y lanza.

    Ojo: la huella es la de los píxeles del PNG, no la del WebP. Si un día
    cambia la calidad o la versión de libwebp, el mismo dibujo saldría con el
    mismo nombre y otros bytes, y los móviles se quedarían con los que ya
    tienen (los guardan por su nombre)."""
    with Image.open(ruta_png) as original:
        rgba = original.convert("RGBA")
    base = os.path.splitext(os.path.basename(ruta_png))[0]
    return imagen_a_webp(rgba, base, carpeta_destino, ruta_png)


def imagen_a_webp(rgba, base, carpeta_destino, origen):
    """Como `a_webp`, con la imagen ya abierta (RGBA): guarda
    `<base>.<huella>.webp` y devuelve (nombre, informe). [origen] solo sale en
    los errores."""
    huella = huella_pixeles(rgba)
    nombre = f"{base}.{huella[:8]}.webp"
    destino = os.path.join(carpeta_destino, nombre)
    rgba.save(destino, "WEBP", quality=CALIDAD_COLOR, alpha_quality=100, method=6)

    with Image.open(destino) as vuelta:
        leida = np.array(vuelta.convert("RGBA"), dtype=np.int16)
    antes = np.array(rgba, dtype=np.int16)
    if not np.array_equal(leida[..., 3], antes[..., 3]):
        os.remove(destino)
        raise ErrorArte(f"{origen}: el alfa no sale idéntico en el WebP")
    # El color se mide donde se ve (alfa >= 128): en los bordes casi
    # transparentes la diferencia es grande y no se nota.
    opaco = antes[..., 3] >= 128
    error = np.abs(leida[..., :3] - antes[..., :3])[opaco]
    informe = {
        "kb": round(os.path.getsize(destino) / 1024, 1),
        "huella": huella,
        "error_color_medio": round(float(error.mean()), 1) if error.size else 0.0,
        "error_color_p99": int(np.percentile(error, 99)) if error.size else 0,
    }
    return nombre, informe


def mascara_cristal(rgba, origen):
    """La máscara del cristal de una ventana (T-112b): RGBA del tamaño del
    lienzo, blanca y opaca donde la ventana es transparente (alfa <
    ALFA_CRISTAL) y está encerrada por el marco; transparente en el resto. Lo
    transparente que toca el borde del lienzo, o se une a él, es de fuera."""
    transparente = np.array(rgba, dtype=np.uint8)[..., 3] < ALFA_CRISTAL
    alto, ancho = transparente.shape
    fuera = np.zeros_like(transparente)
    pila = [(y, x) for x in range(ancho) for y in (0, alto - 1) if transparente[y, x]]
    pila += [(y, x) for y in range(alto) for x in (0, ancho - 1) if transparente[y, x]]
    for y, x in pila:
        fuera[y, x] = True
    while pila:
        y, x = pila.pop()
        for ny, nx in ((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)):
            if 0 <= ny < alto and 0 <= nx < ancho and transparente[ny, nx] and not fuera[ny, nx]:
                fuera[ny, nx] = True
                pila.append((ny, nx))
    cristal = transparente & ~fuera
    if cristal.sum() < CRISTAL_MINIMO * alto * ancho:
        raise ErrorArte(f"{origen}: no tiene cristal (lo transparente encerrado por el marco es "
                        f"menos del {CRISTAL_MINIMO:.0%} del lienzo)")
    mascara = np.zeros((alto, ancho, 4), np.uint8)
    mascara[cristal] = (255, 255, 255, 255)
    return Image.fromarray(mascara, "RGBA")


def silueta_y_base(rgba, origen):
    """La silueta (caja [x0, y0, x1, y1], con x1 e y1 incluidos) y la base
    ([xa, xb, yb]: de dónde a dónde va la pieza en sus filas de abajo, y la fila
    de más abajo) en px del lienzo, como `sombra_contacto` de escena.py."""
    a = np.array(rgba, dtype=np.uint8)[..., 3] > ALFA_SILUETA
    ys, xs = np.nonzero(a)
    if ys.size == 0:
        raise ErrorArte(f"{origen}: la pieza está vacía (nada con alfa > {ALFA_SILUETA})")
    y0, y1 = int(ys.min()), int(ys.max())
    filas = ys > y1 - max(BASE_MIN_PX, BASE_FRACCION * (y1 - y0))
    silueta = [int(xs.min()), y0, int(xs.max()), y1]
    base = [int(xs[filas].min()), int(xs[filas].max()), y1]
    return silueta, base


def comprobar_imagen(ruta, tamano_esperado, que):
    """Que [ruta] es un PNG en minúsculas, se abre y mide [tamano_esperado]."""
    nombre = os.path.basename(ruta)
    if not nombre.endswith(".png") or nombre != nombre.lower():
        raise ErrorArte(f"{ruta}: {que} tiene que ser un .png en minúsculas")
    if not os.path.isfile(ruta):
        raise ErrorArte(f"{ruta}: falta ({que})")
    try:
        with Image.open(ruta) as img:
            img.verify()
        with Image.open(ruta) as img:
            tamano = img.size
    except (OSError, SyntaxError) as e:
        raise ErrorArte(f"{ruta}: no es un PNG que se pueda leer ({e})") from e
    if tuple(tamano) != tuple(tamano_esperado):
        raise ErrorArte(f"{ruta}: {que} mide {tamano[0]} x {tamano[1]}, no "
                        f"{tamano_esperado[0]} x {tamano_esperado[1]}")


def codigo_objeto(codigo):
    """`cama_brote` → `OBJETO_CAMA_BROTE`; las de CODIGOS_PRODUCTO, la suya."""
    return CODIGOS_PRODUCTO.get(codigo, f"OBJETO_{codigo.upper()}")


def leer_casa(carpeta):
    """Las piezas de una tanda del cuarto: [(código de producto, entrada sin
    rutas, {clave: ruta del PNG}, patas o None, es ventana, código de la
    pieza)], ya comprobadas. Las claves son `imagen`, `tarjeta` y `luz`."""
    ruta_json = os.path.join(carpeta, "casa.json")
    if not os.path.isfile(ruta_json):
        raise ErrorArte(f"{carpeta}: falta casa.json")
    datos = leer_json(ruta_json)
    piezas = datos.get("piezas") if isinstance(datos, dict) else None
    if not isinstance(piezas, list) or not piezas:
        raise ErrorArte(f"{ruta_json}: no trae «piezas»")
    carpeta_png = os.path.join(carpeta, "piezas")
    if not os.path.isdir(carpeta_png):
        carpeta_png = carpeta

    salida = []
    for i, pieza in enumerate(piezas):
        if not isinstance(pieza, dict):
            raise ErrorArte(f"{ruta_json}: la pieza {i} no es un objeto JSON")
        codigo = pieza.get("codigo")
        if not isinstance(codigo, str) or not re.fullmatch(r"[a-z][a-z0-9_]*", codigo):
            raise ErrorArte(f"{ruta_json}: código de pieza no válido: {codigo!r}")
        casilla = pieza.get("casilla")
        if casilla not in CASILLAS:
            raise ErrorArte(f"{ruta_json}: {codigo}: la casilla tiene que ser una de {CASILLAS}: {casilla!r}")
        lienzo = pieza.get("lienzo_px")
        if (not isinstance(lienzo, list) or len(lienzo) != 2
                or any(isinstance(v, bool) or not isinstance(v, int) or v <= 0 for v in lienzo)):
            raise ErrorArte(f"{ruta_json}: {codigo}: «lienzo_px» no es [ancho, alto] en px: {lienzo!r}")
        archivo = pieza.get("archivo")
        if not isinstance(archivo, str):
            raise ErrorArte(f"{ruta_json}: {codigo}: falta «archivo»")
        if os.path.splitext(archivo)[0] != codigo:
            raise ErrorArte(f"{ruta_json}: {codigo}: el archivo tiene que llamarse {codigo}.png, no {archivo}")
        imagenes = {"imagen": os.path.join(carpeta_png, archivo)}
        comprobar_imagen(imagenes["imagen"], lienzo, "la pieza")
        for clave, tamano in (("tarjeta", (LADO_TARJETA, LADO_TARJETA)), ("luz", lienzo)):
            nombre = pieza.get(clave)
            if nombre is None:
                continue
            if not isinstance(nombre, str) or os.path.splitext(nombre)[0] != f"{codigo}_{clave}":
                raise ErrorArte(f"{ruta_json}: {codigo}: «{clave}» tiene que ser {codigo}_{clave}.png: {nombre!r}")
            # Las tarjetas de marketing vienen en su propia carpeta `tarjetas/`
            # (T-112g); si no está ahí, junto a las piezas.
            ruta = os.path.join(carpeta, "tarjetas", nombre)
            imagenes[clave] = ruta if os.path.isfile(ruta) else os.path.join(carpeta_png, nombre)
            comprobar_imagen(imagenes[clave], tamano, f"la {clave}")
        patas = pieza.get("patas_px")
        if patas is not None:
            if (not isinstance(patas, list) or not patas or any(
                    not isinstance(p, list) or len(p) != 3
                    or any(isinstance(v, bool) or not isinstance(v, int) for v in p)
                    or not (0 <= p[0] <= lienzo[0] and 0 <= p[1] <= lienzo[1] and p[2] > 0)
                    for p in patas)):
                raise ErrorArte(f"{ruta_json}: {codigo}: «patas_px» son [x, y, ancho] dentro del lienzo: {patas!r}")
            patas = [list(p) for p in patas]
        salida.append((codigo_objeto(codigo), {"sitio": casilla}, imagenes, patas, casilla == "ventana",
                       codigo))
    return salida


def leer_comidas(carpeta):
    """Los PNG de [carpeta] (la `para-la-app/` de la entrega de marketing):
    exactamente los de `COMIDAS`, RGBA de LADO_COMIDA x LADO_COMIDA. Lo que no
    es `.png` (`huellas.txt`) se ignora. Devuelve [(código, ruta)]."""
    if not os.path.isdir(carpeta):
        raise ErrorArte(f"{carpeta}: no es una carpeta (--comidas)")
    pngs = sorted(n for n in os.listdir(carpeta) if n.lower().endswith(".png"))
    sobran = [n for n in pngs if n not in COMIDAS]
    if sobran:
        raise ErrorArte(f"{carpeta}: no son comidas conocidas: {sobran} "
                        f"(se esperan {sorted(COMIDAS)})")
    faltan = sorted(set(COMIDAS) - set(pngs))
    if faltan:
        raise ErrorArte(f"{carpeta}: faltan comidas: {faltan}")
    comidas = []
    for nombre in sorted(COMIDAS):
        ruta = os.path.join(carpeta, nombre)
        comprobar_imagen(ruta, (LADO_COMIDA, LADO_COMIDA), "la comida")
        with Image.open(ruta) as img:
            modo = img.mode
        if modo != "RGBA":
            raise ErrorArte(f"{ruta}: es {modo}, no RGBA (la comida necesita el alfa)")
        comidas.append((COMIDAS[nombre], ruta))
    return comidas


def fecha(texto):
    try:
        return datetime.date.fromisoformat(texto).isoformat()
    except ValueError as e:
        raise ErrorArte(f"fecha no válida: {texto!r} (AAAA-MM-DD)") from e


def codigo_producto(prenda):
    """`gorro_noel` o `PRENDA_GORRO_NOEL` → `PRENDA_GORRO_NOEL`."""
    if re.fullmatch(r"PRENDA_[A-Z0-9_]+", prenda):
        return prenda
    if re.fullmatch(r"[a-z][a-z0-9_]*", prenda):
        return f"PRENDA_{prenda.upper()}"
    raise ErrorArte(f"--login: {prenda!r} no es un código de prenda (gorro_noel o PRENDA_GORRO_NOEL)")


def periodos_login(periodos, prendas_manifiesto):
    """El apartado `login` a partir de `--login DESDE HASTA PRENDA...` (uno por
    periodo), comprobado contra las prendas del manifiesto final. Ordenado por
    fecha. Lanza `ErrorArte` si algo no vale: así no se publica a medias."""
    salida = []
    for periodo in periodos:
        if len(periodo) < 3:
            raise ErrorArte(f"--login necesita DESDE HASTA y al menos una prenda: {periodo!r}")
        desde, hasta = fecha(periodo[0]), fecha(periodo[1])
        if desde > hasta:
            raise ErrorArte(f"--login: el periodo empieza ({desde}) después de acabar ({hasta})")
        codigos = [codigo_producto(p) for p in periodo[2:]]
        sitios = {}
        for codigo in codigos:
            entrada = prendas_manifiesto.get(codigo)
            if not isinstance(entrada, dict):
                raise ErrorArte(f"--login: {codigo} no está en el manifiesto")
            sitio = entrada.get("sitio")
            if sitio in sitios:
                raise ErrorArte(f"--login: {sitios[sitio]} y {codigo} van las dos en «{sitio}» ({desde} a {hasta})")
            sitios[sitio] = codigo
        salida.append({"desde": desde, "hasta": hasta, "prendas": codigos})
    salida.sort(key=lambda p: p["desde"])
    for antes, despues in zip(salida, salida[1:]):
        if despues["desde"] <= antes["hasta"]:
            raise ErrorArte(f"--login: los periodos {antes['desde']}–{antes['hasta']} y "
                            f"{despues['desde']}–{despues['hasta']} se pisan")
    return salida


def publicar(carpetas, salida, manifiesto=None, nieve=None, sin_nieve=False,
             login=None, sin_login=False, casas=None, comidas=None):
    """Hace todo y devuelve el informe por imagen. Si algo falla, lanza
    `ErrorArte` y no deja nada en la salida.

    La salida tiene que estar vacía (o no existir): así lo que se copia al
    servidor es justo lo de esta pasada, sin un manifiesto viejo ni WebP de
    otra vez."""
    destino = os.path.join(salida, "arte")
    if os.path.isdir(salida) and os.listdir(salida):
        raise ErrorArte(f"{salida}: tiene que estar vacía")
    if manifiesto:
        datos = leer_json(manifiesto)
        if not isinstance(datos, dict) or not isinstance(datos.get("prendas", {}), dict):
            raise ErrorArte(f"{manifiesto}: no es un manifiesto")
        if datos.get("version") != VERSION_MANIFIESTO:
            raise ErrorArte(f"{manifiesto}: versión {datos.get('version')!r}, se esperaba {VERSION_MANIFIESTO}")
    else:
        datos = {"version": VERSION_MANIFIESTO, "prendas": {}}
    datos.setdefault("prendas", {})

    if sin_nieve:
        datos.pop("nieve", None)
    elif nieve:
        desde, hasta = fecha(nieve[0]), fecha(nieve[1])
        if desde > hasta:
            raise ErrorArte(f"la nieve empieza ({desde}) después de acabar ({hasta})")
        datos["nieve"] = {"desde": desde, "hasta": hasta}

    if manifiesto and not isinstance(datos.get("objetos", {}), dict):
        raise ErrorArte(f"{manifiesto}: «objetos» no es un mapa")
    if manifiesto and not isinstance(datos.get("comidas", {}), dict):
        raise ErrorArte(f"{manifiesto}: «comidas» no es un mapa")

    prendas = [leer_prenda(c) for c in carpetas]
    codigos = [c for c, _, _ in prendas]
    if len(set(codigos)) != len(codigos):
        raise ErrorArte(f"una prenda sale dos veces: {codigos}")
    objetos = [o for c in (casas or []) for o in leer_casa(c)]
    codigos_objetos = [o[0] for o in objetos]
    if len(set(codigos_objetos)) != len(codigos_objetos):
        raise ErrorArte(f"un objeto sale dos veces: {codigos_objetos}")
    lista_comidas = leer_comidas(comidas) if comidas else []
    if not prendas and not objetos and not lista_comidas:
        raise ErrorArte("no hay nada que publicar: ni carpetas de prenda, ni --casa, ni --comidas")

    carpeta_prendas = os.path.join(destino, "prendas")
    carpeta_objetos = os.path.join(destino, "objetos")
    if prendas:
        os.makedirs(carpeta_prendas, exist_ok=True)
    if objetos:
        os.makedirs(carpeta_objetos, exist_ok=True)
    carpeta_comidas = os.path.join(destino, "comidas")
    if lista_comidas:
        os.makedirs(carpeta_comidas, exist_ok=True)
    os.makedirs(destino, exist_ok=True)
    try:
        informe = {}
        for codigo, entrada, imagenes in prendas:
            entrada["imagenes"] = {}
            for clave, ruta in sorted(imagenes.items()):
                nombre, inf = a_webp(ruta, carpeta_prendas)
                entrada["imagenes"][clave] = f"prendas/{nombre}"
                informe[nombre] = inf
            datos["prendas"][f"PRENDA_{codigo.upper()}"] = entrada

        if objetos:
            datos.setdefault("objetos", {})
        for producto, entrada, imagenes, patas, es_ventana, pieza in objetos:
            for clave, ruta in sorted(imagenes.items()):
                nombre, inf = a_webp(ruta, carpeta_objetos)
                entrada[clave] = f"objetos/{nombre}"
                informe[nombre] = inf
            if es_ventana:
                with Image.open(imagenes["imagen"]) as img:
                    mascara = mascara_cristal(img.convert("RGBA"), imagenes["imagen"])
                nombre, inf = imagen_a_webp(mascara, f"{pieza}_cristal", carpeta_objetos,
                                            imagenes["imagen"])
                entrada["cristal"] = f"objetos/{nombre}"
                # La caja del cristal (px del lienzo, extremos incluidos): el
                # exterior la cubre centrado, como BoxFit.cover (T-112g).
                caja = mascara.getchannel("A").getbbox()
                entrada["cristal_caja"] = [caja[0], caja[1], caja[2] - 1, caja[3] - 1]
                informe[nombre] = inf
            if patas:
                entrada["patas"] = patas
            if entrada["sitio"] not in FONDOS:
                with Image.open(imagenes["imagen"]) as img:
                    entrada["silueta"], entrada["base"] = silueta_y_base(img.convert("RGBA"),
                                                                         imagenes["imagen"])
            datos["objetos"][producto] = entrada

        if lista_comidas:
            datos.setdefault("comidas", {})
        for producto, ruta in lista_comidas:
            # Tal cual: sin escalar ni tocar los píxeles (el pedido del 9-dic).
            nombre, inf = a_webp(ruta, carpeta_comidas)
            datos["comidas"][producto] = {"imagen": f"comidas/{nombre}"}
            informe[nombre] = inf

        if sin_login:
            datos.pop("login", None)
        elif login:
            datos["login"] = periodos_login(login, datos["prendas"])

        ruta_manifiesto = os.path.join(destino, "manifiesto-v1.json")
        with open(ruta_manifiesto, "w", encoding="utf-8") as f:
            json.dump(datos, f, ensure_ascii=False, indent=2, sort_keys=True)
            f.write("\n")
    except BaseException:
        # A medias no se queda nada: ni WebP sueltos ni manifiesto.
        shutil.rmtree(destino, ignore_errors=True)
        raise
    return informe


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    p.add_argument("carpetas", nargs="*", help="carpetas de prenda (con prenda.json)")
    p.add_argument("--casa", action="append", metavar="CARPETA",
                   help="una tanda de objetos del cuarto (con casa.json y sus PNG); se puede repetir")
    p.add_argument("--comidas", metavar="CARPETA",
                   help="la carpeta para-la-app/ de las comidas de marketing (los seis PNG)")
    p.add_argument("--salida", required=True, help="donde se deja arte/")
    p.add_argument("--manifiesto", help="el manifiesto del que se parte (el del servidor)")
    nieve = p.add_mutually_exclusive_group()
    nieve.add_argument("--nieve", nargs=2, metavar=("DESDE", "HASTA"))
    nieve.add_argument("--sin-nieve", action="store_true")
    login = p.add_mutually_exclusive_group()
    login.add_argument("--login", nargs="+", action="append", metavar="DESDE HASTA PRENDA",
                       help="un periodo de la Nori del login: DESDE HASTA PRENDA [PRENDA...]")
    login.add_argument("--sin-login", action="store_true")
    args = p.parse_args(argv)
    if not args.manifiesto:
        print("Ojo: sin --manifiesto se parte de cero. El que se suba sustituye al del "
              "servidor: tiene que llevar todas las prendas, los objetos y las comidas.", file=sys.stderr)
    try:
        informe = publicar(args.carpetas, args.salida, args.manifiesto, args.nieve, args.sin_nieve,
                           args.login, args.sin_login, args.casa, args.comidas)
    except ErrorArte as e:
        print(f"No se publica nada: {e}", file=sys.stderr)
        return 1
    for nombre, inf in informe.items():
        print(f"{nombre}: {inf['kb']} KB, alfa idéntico, color: media ±{inf['error_color_medio']}, "
              f"p99 ±{inf['error_color_p99']}")
    print(f"Manifiesto: {os.path.join(args.salida, 'arte', 'manifiesto-v1.json')}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
