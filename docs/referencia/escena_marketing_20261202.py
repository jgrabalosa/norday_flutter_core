# Escena del cuarto, primera versión para la app (2-dic-2026): las piezas en sus casillas, Nori,
# las sombras (contacto, pared y patas del sillón) y la capa de luz de la casa.
# Sin estados de día y noche: el exterior de la ventana es el provisional de día.
import json, copy, numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageChops
import os, sys; sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')); import rutas
import montar_muebles as m, montar_ventana as mv, interfaz_app as ia

E = rutas.ENTREGA
W, A = 1080, 2340
LUZ = (0.23, 0.20)          # la ventana, de donde viene la luz (fracción de pantalla aprox.)
SUELO_Y = 1052               # línea pared-suelo
HORIZ = 690                  # altura de los ojos

def caja(cas, k):
    v = cas[k]; RW, RH = 1080, 1015; OY = m.j['cuarto_arriba_px']
    return (v['x'][0] * RW, OY + v['y'][0] * RH, v['x'][1] * RW, OY + v['y'][1] * RH)

def pieza_px(png, cas, k):
    """Devuelve la pieza escalada a su casilla y su posición en la pantalla."""
    x0, y0, x1, y1 = caja(cas, k); p = Image.open(png).convert('RGBA').resize((round(x1 - x0), round(y1 - y0)), Image.LANCZOS)
    return p, (round(x0), round(y0))

def capa_rgba(color, alfa_L):
    c = Image.new('RGBA', alfa_L.size, color + (255,)); c.putalpha(alfa_L); return c

def sombra_contacto(c, p, pos, fuerza=1.0):
    """Dos capas bajo el apoyo: un núcleo oscuro y apretado (oclusión) y una sombra ancha, desplazada lejos de la ventana."""
    a = np.asarray(p.getchannel('A')) > 40; ys, xs = np.where(a)
    if len(ys) == 0: return
    yb = pos[1] + ys.max(); filas = ys > ys.max() - max(6, 0.04 * (ys.max() - ys.min()))
    xa, xb = float(pos[0] + xs[filas].min()), float(pos[0] + xs[filas].max()); w = xb - xa; cx = (xa + xb) / 2; yb = float(yb)
    # el suelo se ve más aplastado cuanto más cerca del horizonte
    aplast = float(np.clip((yb - HORIZ) / 1600, 0.10, 0.35))
    L = Image.new('L', c.size, 0); d = ImageDraw.Draw(L)
    d.ellipse((cx - w * 0.55, yb - w * aplast * 0.35, cx + w * 0.55, yb + w * aplast * 0.35), fill=int(110 * fuerza))
    L = L.filter(ImageFilter.GaussianBlur(max(3, w * 0.03)))
    L2 = Image.new('L', c.size, 0); d2 = ImageDraw.Draw(L2); dx = w * 0.18
    d2.ellipse((cx - w * 0.6 + dx, yb - w * aplast * 0.5, cx + w * 0.75 + dx, yb + w * aplast * 0.9), fill=int(70 * fuerza))
    L2 = L2.filter(ImageFilter.GaussianBlur(max(8, w * 0.09)))
    c.alpha_composite(capa_rgba((70, 45, 25), ImageChops.lighter(L, L2)))

def sombra_huella(c, p, pos, fuerza=1.0):
    """Muebles con patas vistos de 3/4: sombra en la huella, entre las patas y algo hacia atrás, y un núcleo bajo cada pata."""
    from scipy import ndimage
    a = np.asarray(p.getchannel('A')) > 40; ys, xs = np.where(a)
    if len(ys) == 0: return
    y0, y1 = ys.min(), ys.max(); h = y1 - y0
    # patas: picos hacia abajo del perfil inferior de la silueta
    from scipy.signal import find_peaks
    fondo = np.array([np.where(a[:, x])[0].max() if a[:, x].any() else -1 for x in range(a.shape[1])], float)
    from scipy.signal import peak_widths
    picos, _ = find_peaks(fondo, prominence=0.03 * h, width=3)
    anchos = peak_widths(fondo, picos, rel_height=0.04)[0] if len(picos) else []
    patas = [(float(pos[0] + x), float(pos[1] + fondo[x]), float(max(8, an))) for x, an in zip(picos, anchos)]
    if not patas: return
    px = [q[0] for q in patas]; py = [q[1] for q in patas]
    cx = (min(px) + max(px)) / 2; cy = float(np.mean(py) - 0.04 * h); sx = float(max(max(px) - min(px), 0.3 * p.width) * 0.62)
    L = Image.new('L', c.size, 0); d = ImageDraw.Draw(L)
    d.ellipse((cx - sx * 0.9, cy - 0.1 * h, cx + sx * 1.15, cy + 0.04 * h), fill=int(150 * fuerza))
    L = L.filter(ImageFilter.GaussianBlur(max(8, sx * 0.1)))
    P = Image.new('L', c.size, 0); dp = ImageDraw.Draw(P)
    for x, y, an in patas:
        r = max(an * 0.9, 0.055 * p.width); dp.ellipse((x - r, y - r * 0.32, x + r * 1.3, y + r * 0.3), fill=int(170 * fuerza))
    P = P.filter(ImageFilter.GaussianBlur(3))
    c.alpha_composite(capa_rgba((70, 45, 25), ImageChops.lighter(L, P)))

def sombra_pared(c, p, pos, fuerza=1.0):
    """Sombra suave de la pieza sobre la pared, hacia la derecha (la luz entra por la ventana, a la izquierda)."""
    L = Image.new('L', c.size, 0); L.paste(p.getchannel('A'), (pos[0] + 16, pos[1] - 6))
    L = L.filter(ImageFilter.GaussianBlur(16)).point(lambda v: int(v * 0.22 * fuerza))
    corte = Image.new('L', c.size, 0); ImageDraw.Draw(corte).rectangle((0, 0, W, SUELO_Y + 4), fill=255)
    L = ImageChops.multiply(L, corte); c.alpha_composite(capa_rgba((90, 60, 35), L))

def luz_casa(c):
    """Capa común: más clara junto a la ventana y más oscura hacia la derecha y abajo (multiplicar)."""
    yy, xx = np.mgrid[0:A, 0:W].astype(np.float32); d = np.hypot((xx / W - LUZ[0]) * 1.0, (yy / A - LUZ[1]) * 0.9)
    f = 1.0 - 0.16 * np.clip(d / 0.9, 0, 1) ** 1.3
    arr = np.asarray(c.convert('RGB')).astype(np.float32) * f[..., None]
    return Image.fromarray(arr.clip(0, 255).astype(np.uint8)).convert('RGBA')

def escena(cas, fondo, ventana, cf, cortina, piezas, con_sombras=True, interfaz=True):
    """piezas: lista (casilla, png) en orden de dibujo; Nori se pinta entre ellas con la clave 'nori'."""
    m.j['casillas'] = cas; mv.j['casillas'] = cas
    c = Image.open(fondo).convert('RGB')
    x0, y0, x1, y1 = caja(cas, 'ventana'); w, h = x1 - x0, y1 - y0
    vx0, vy0, vx1, vy1 = [round(v) for v in (x0 + cf[0] * w, y0 + cf[1] * h, x0 + cf[2] * w, y0 + cf[3] * h)]
    v = Image.open(ventana).convert('RGBA').resize((round(w), round(h)), Image.LANCZOS)
    from scipy import ndimage
    tr = np.asarray(v)[..., 3] < 20; lab, n = ndimage.label(tr); borde = set(np.unique(np.r_[lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    hue = ndimage.binary_dilation(np.isin(lab, [i for i in range(1, n + 1) if i not in borde]), iterations=3)
    ext = Image.new('RGB', v.size); ext.paste(mv.exterior(vx1 - vx0, vy1 - vy0), (vx0 - round(x0), vy0 - round(y0)))
    c.paste(ext, (round(x0), round(y0)), Image.fromarray((hue * 255).astype(np.uint8)))
    c = c.convert('RGBA'); c.alpha_composite(v, (round(x0), round(y0)))
    if cortina:
        p, pos = pieza_px(cortina, cas, 'cortina'); c.alpha_composite(p, pos)
    for k, png in piezas:
        if k == 'nori':
            nori = mv.rec(Image.open(rutas.NORI).convert('RGBA')); nx0, ny0, nx1, ny1 = caja(cas, 'nori')
            s = (ny1 - ny0) / nori.height; nori = nori.resize((round(nori.width * s), round(nori.height * s)), Image.LANCZOS)
            pos = (round((nx0 + nx1) / 2 - nori.width / 2), round(ny1 - nori.height))
            if con_sombras: sombra_contacto(c, nori, pos, 1.2)
            c.alpha_composite(nori, pos); continue
        p, pos = pieza_px(png, cas, k)
        apoyo = cas[k]['apoyo']
        if con_sombras and apoyo.startswith('abajo'):
            if cas[k]['y'][1] <= 0.73 or k in ('cama',): sombra_pared(c, p, pos)
            if k == 'sillon': sombra_huella(c, p, pos)
            else: sombra_contacto(c, p, pos)
        if k == 'lampara_techo':
            bb = p.getchannel('A').getbbox(); ImageDraw.Draw(c).line((pos[0] + p.width / 2, 0, pos[0] + p.width / 2, pos[1] + bb[1] + 2), fill=(120, 95, 70), width=3)
        c.alpha_composite(p, pos)
    c.alpha_composite(Image.open(fondo).convert('RGBA').crop((0, 1520, 1080, 1760)), (0, 1520))
    if con_sombras: c = luz_casa(c)
    c = c.convert('RGB')
    return ia.interfaz(c) if interfaz else c
