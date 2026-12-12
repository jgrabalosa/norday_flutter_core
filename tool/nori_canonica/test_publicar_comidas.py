"""Tests de las comidas en publicar_arte.py (T-134), con imágenes de mentira.

Uso, desde la raíz del paquete (Python 3 con Pillow y NumPy):
  py -m unittest discover -s tool/nori_canonica -p "test_*.py"
"""
import json
import os
import sys
import tempfile
import unittest

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import publicar_arte as pa  # noqa: E402


def comida(color=(200, 80, 60), lado=pa.LADO_COMIDA, modo="RGBA"):
    """Un círculo de color sobre transparente, como las de marketing."""
    img = np.zeros((lado, lado, 4), np.uint8)
    yy, xx = np.mgrid[:lado, :lado]
    dentro = (xx - lado / 2) ** 2 + (yy - lado / 2) ** 2 < (0.4 * lado) ** 2
    img[dentro] = (*color, 255)
    imagen = Image.fromarray(img, "RGBA")
    return imagen.convert(modo) if modo != "RGBA" else imagen


class PublicarComidas(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.raiz = self.tmp.name
        self.salida = os.path.join(self.raiz, "salida")

    def tearDown(self):
        self.tmp.cleanup()

    def entrega(self, nombre="para-la-app", imagenes=None, quitar=(), extra=None, huellas=True):
        """La carpeta para-la-app/: los seis PNG (cada uno de un color, o el de
        [imagenes]), sin los de [quitar], con [extra] y con su huellas.txt."""
        carpeta = os.path.join(self.raiz, nombre)
        os.makedirs(carpeta, exist_ok=True)
        imagenes = imagenes or {}
        for i, fichero in enumerate(sorted(pa.COMIDAS)):
            if fichero in quitar:
                continue
            img = imagenes.get(fichero) or comida(color=(40 * i, 200 - 20 * i, 90))
            img.save(os.path.join(carpeta, fichero))
        for fichero, img in (extra or {}).items():
            img.save(os.path.join(carpeta, fichero))
        if huellas:
            with open(os.path.join(carpeta, "huellas.txt"), "w", encoding="utf-8") as f:
                f.write("0123  agua_fresca.png\n")
        return carpeta

    def manifiesto(self, salida=None):
        with open(os.path.join(salida or self.salida, "arte", "manifiesto-v1.json"), encoding="utf-8") as f:
            return json.load(f)

    def test_publica_las_seis_con_su_codigo_de_producto(self):
        pa.publicar([], self.salida, comidas=self.entrega())
        comidas = self.manifiesto()["comidas"]
        self.assertEqual(set(comidas), set(pa.COMIDAS.values()))
        self.assertTrue(comidas["COMIDA_BASICA"]["imagen"].startswith("comidas/bayas."))
        self.assertTrue(comidas["COMIDA_AGUA_GAS"]["imagen"].startswith("comidas/agua_gas."))
        for entrada in comidas.values():
            self.assertEqual(set(entrada), {"imagen"})
            ruta = os.path.join(self.salida, "arte", entrada["imagen"])
            self.assertTrue(os.path.isfile(ruta), ruta)
            self.assertRegex(entrada["imagen"], r"^comidas/[a-z_]+\.[0-9a-f]{8}\.webp$")
        self.assertEqual(len(os.listdir(os.path.join(self.salida, "arte", "comidas"))), 6)

    def test_el_nombre_es_la_huella_de_los_pixeles_y_el_alfa_sale_identico(self):
        carpeta = self.entrega()
        informe = pa.publicar([], self.salida, comidas=carpeta)
        with Image.open(os.path.join(carpeta, "miel.png")) as img:
            huella = pa.huella_pixeles(img)
        imagen = self.manifiesto()["comidas"]["COMIDA_MIEL"]["imagen"]
        self.assertEqual(imagen, f"comidas/miel.{huella[:8]}.webp")
        with Image.open(os.path.join(self.salida, "arte", imagen)) as webp, \
                Image.open(os.path.join(carpeta, "miel.png")) as png:
            self.assertEqual(webp.size, (pa.LADO_COMIDA, pa.LADO_COMIDA))
            self.assertTrue(np.array_equal(np.array(webp.convert("RGBA"))[..., 3],
                                           np.array(png.convert("RGBA"))[..., 3]))
        self.assertEqual(len(informe), 6)

    def test_con_manifiesto_conserva_lo_demas_y_solo_cambia_las_comidas(self):
        partida = {
            "version": 1,
            "prendas": {"PRENDA_GORRO_NOEL": {"sitio": "cabeza", "imagenes": {"cria": "prendas/x.webp"}}},
            "objetos": {"OBJETO_CAMA_BROTE": {"sitio": "cama", "imagen": "objetos/c.webp"}},
            "nieve": {"desde": "2026-11-20", "hasta": "2027-01-06"},
            "login": [{"desde": "2026-11-24", "hasta": "2027-01-07", "prendas": ["PRENDA_GORRO_NOEL"]}],
            "comidas": {"COMIDA_VIEJA": {"imagen": "comidas/vieja.webp"}},
        }
        ruta = os.path.join(self.raiz, "manifiesto.json")
        with open(ruta, "w", encoding="utf-8") as f:
            json.dump(partida, f)
        pa.publicar([], self.salida, manifiesto=ruta, comidas=self.entrega())
        m = self.manifiesto()
        for clave in ("version", "prendas", "objetos", "nieve", "login"):
            self.assertEqual(m[clave], partida[clave], clave)
        self.assertEqual(m["comidas"]["COMIDA_VIEJA"], {"imagen": "comidas/vieja.webp"})
        self.assertEqual(len(m["comidas"]), 7)

    def test_un_manifiesto_con_comidas_que_no_son_un_mapa_falla(self):
        ruta = os.path.join(self.raiz, "manifiesto.json")
        with open(ruta, "w", encoding="utf-8") as f:
            json.dump({"version": 1, "prendas": {}, "comidas": ["no"]}, f)
        with self.assertRaisesRegex(pa.ErrorArte, "comidas"):
            pa.publicar([], self.salida, manifiesto=ruta, comidas=self.entrega())
        self.assertFalse(os.path.exists(os.path.join(self.salida, "arte")))

    def test_un_png_de_256_falla_y_no_deja_nada(self):
        carpeta = self.entrega(imagenes={"turron.png": comida(lado=256)})
        with self.assertRaisesRegex(pa.ErrorArte, "256 x 256"):
            pa.publicar([], self.salida, comidas=carpeta)
        self.assertFalse(os.path.exists(os.path.join(self.salida, "arte")))

    def test_un_png_sin_alfa_falla(self):
        carpeta = self.entrega(imagenes={"bayas.png": comida(modo="RGB")})
        with self.assertRaisesRegex(pa.ErrorArte, "RGBA"):
            pa.publicar([], self.salida, comidas=carpeta)

    def test_un_nombre_que_no_es_una_comida_falla(self):
        carpeta = self.entrega(extra={"tarta.png": comida()})
        with self.assertRaisesRegex(pa.ErrorArte, "tarta.png"):
            pa.publicar([], self.salida, comidas=carpeta)

    def test_si_falta_una_falla(self):
        carpeta = self.entrega(quitar=("chocolate.png",))
        with self.assertRaisesRegex(pa.ErrorArte, "chocolate.png"):
            pa.publicar([], self.salida, comidas=carpeta)

    def test_huellas_txt_y_lo_que_no_es_png_no_molestan(self):
        carpeta = self.entrega()
        with open(os.path.join(carpeta, "LEEME.md"), "w", encoding="utf-8") as f:
            f.write("nada\n")
        pa.publicar([], self.salida, comidas=carpeta)
        self.assertEqual(len(self.manifiesto()["comidas"]), 6)

    def test_el_mismo_dibujo_dos_veces_da_el_mismo_nombre(self):
        carpeta = self.entrega()
        pa.publicar([], self.salida, comidas=carpeta)
        otra = os.path.join(self.raiz, "otra")
        pa.publicar([], otra, comidas=carpeta)
        self.assertEqual(self.manifiesto()["comidas"], self.manifiesto(otra)["comidas"])

    def test_sin_nada_que_publicar_falla_y_solo_comidas_vale(self):
        with self.assertRaisesRegex(pa.ErrorArte, "--comidas"):
            pa.publicar([], self.salida)
        pa.publicar([], self.salida, comidas=self.entrega())
        self.assertNotIn("objetos", self.manifiesto())

    def test_desde_la_linea_de_ordenes(self):
        carpeta = self.entrega()
        self.assertEqual(pa.main(["--comidas", carpeta, "--salida", self.salida]), 0)
        self.assertEqual(len(self.manifiesto()["comidas"]), 6)


if __name__ == "__main__":
    unittest.main()
