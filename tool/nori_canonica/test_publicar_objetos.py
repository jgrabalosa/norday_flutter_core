"""Tests de los objetos del cuarto en publicar_arte.py (T-112b), con piezas de mentira.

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


def pieza(ancho, alto, color=(150, 110, 70)):
    """Un rectángulo de color con un margen transparente."""
    img = np.zeros((alto, ancho, 4), np.uint8)
    img[alto // 8: alto - alto // 8, ancho // 8: ancho - ancho // 8] = (*color, 255)
    return Image.fromarray(img, "RGBA")


def ventana(ancho, alto, cerrada=True):
    """Un marco de 6 px con el centro transparente (el cristal) y un margen
    transparente fuera. Sin [cerrada], al marco le falta un trozo arriba: el
    cristal se une con lo de fuera."""
    img = np.zeros((alto, ancho, 4), np.uint8)
    x0, y0, x1, y1 = 10, 10, ancho - 10, alto - 10
    img[y0:y1, x0:x1] = (200, 160, 120, 255)
    img[y0 + 6:y1 - 6, x0 + 6:x1 - 6] = 0
    if not cerrada:
        img[y0:y0 + 6, ancho // 2 - 3:ancho // 2 + 3] = 0
    return Image.fromarray(img, "RGBA")


class PublicarObjetos(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.raiz = self.tmp.name
        self.salida = os.path.join(self.raiz, "salida")

    def tearDown(self):
        self.tmp.cleanup()

    def casa(self, piezas, nombre="tanda", imagenes=None, en_piezas=True):
        """Una carpeta de marketing: casa.json y un PNG por pieza (los de
        [imagenes] por nombre de fichero, o un rectángulo del lienzo)."""
        carpeta = os.path.join(self.raiz, nombre)
        carpeta_png = os.path.join(carpeta, "piezas") if en_piezas else carpeta
        os.makedirs(carpeta_png, exist_ok=True)
        imagenes = imagenes or {}
        for p in piezas:
            img = imagenes.get(p["archivo"]) or pieza(*p["lienzo_px"])
            img.save(os.path.join(carpeta_png, p["archivo"]))
            for clave in ("tarjeta", "luz"):
                if p.get(clave):
                    lado = (pa.LADO_TARJETA, pa.LADO_TARJETA) if clave == "tarjeta" else p["lienzo_px"]
                    (imagenes.get(p[clave]) or pieza(*lado)).save(os.path.join(carpeta_png, p[clave]))
        with open(os.path.join(carpeta, "casa.json"), "w", encoding="utf-8") as f:
            json.dump({"piezas": piezas, "capa_luz": "luz_casa.png"}, f)
        return carpeta

    @staticmethod
    def p(codigo, casilla, lienzo=(60, 40), **extra):
        return {"codigo": codigo, "casilla": casilla, "archivo": f"{codigo}.png",
                "tarjeta": None, "luz": None, "lienzo_px": list(lienzo), **extra}

    def manifiesto(self, salida=None):
        with open(os.path.join(salida or self.salida, "arte", "manifiesto-v1.json"), encoding="utf-8") as f:
            return json.load(f)

    def test_cada_pieza_entra_por_su_codigo_de_producto_con_su_casilla(self):
        carpeta = self.casa([self.p("cama_brote", "cama"), self.p("alfombra_basica", "alfombra")])
        pa.publicar([], self.salida, casas=[carpeta])
        objetos = self.manifiesto()["objetos"]
        self.assertEqual(set(objetos), {"OBJETO_CAMA_BROTE", "OBJETO_ALFOMBRA_REDONDA"})
        cama = objetos["OBJETO_CAMA_BROTE"]
        self.assertEqual(cama["sitio"], "cama")
        self.assertRegex(cama["imagen"], r"^objetos/cama_brote\.[0-9a-f]{8}\.webp$")
        self.assertTrue(os.path.isfile(os.path.join(self.salida, "arte", cama["imagen"])))
        self.assertNotIn("cristal", cama)
        self.assertNotIn("patas", cama)
        self.assertNotIn("tarjeta", cama)
        self.assertRegex(objetos["OBJETO_ALFOMBRA_REDONDA"]["imagen"], r"^objetos/alfombra_basica\.")

    def test_los_png_pueden_ir_sueltos_junto_a_casa_json(self):
        carpeta = self.casa([self.p("cama_brote", "cama")], en_piezas=False)
        pa.publicar([], self.salida, casas=[carpeta])
        self.assertIn("OBJETO_CAMA_BROTE", self.manifiesto()["objetos"])

    def test_la_ventana_lleva_su_cristal_encerrado_por_el_marco(self):
        lienzo = (80, 100)
        carpeta = self.casa([self.p("ventana_brote", "ventana", lienzo)],
                            imagenes={"ventana_brote.png": ventana(*lienzo)})
        pa.publicar([], self.salida, casas=[carpeta])
        entrada = self.manifiesto()["objetos"]["OBJETO_VENTANA_BROTE"]
        self.assertRegex(entrada["cristal"], r"^objetos/ventana_brote_cristal\.[0-9a-f]{8}\.webp$")
        with Image.open(os.path.join(self.salida, "arte", entrada["cristal"])) as img:
            alfa = np.array(img.convert("RGBA"))[..., 3]
        self.assertEqual(alfa.shape, (lienzo[1], lienzo[0]))
        esperado = np.zeros_like(alfa)
        esperado[16:lienzo[1] - 16, 16:lienzo[0] - 16] = 255
        np.testing.assert_array_equal(alfa, esperado)
        # La caja del cristal, con los extremos incluidos (T-112g).
        self.assertEqual(entrada["cristal_caja"], [16, 16, lienzo[0] - 17, lienzo[1] - 17])

    def test_una_ventana_sin_marco_cerrado_no_se_publica(self):
        lienzo = (80, 100)
        carpeta = self.casa([self.p("ventana_rota", "ventana", lienzo)],
                            imagenes={"ventana_rota.png": ventana(*lienzo, cerrada=False)})
        with self.assertRaisesRegex(pa.ErrorArte, "cristal"):
            pa.publicar([], self.salida, casas=[carpeta])
        self.assertFalse(os.path.exists(os.path.join(self.salida, "arte")))

    def test_las_patas_van_tal_cual(self):
        carpeta = self.casa([self.p("sillon_brote", "sillon", (100, 120),
                                    patas_px=[[15, 110, 4], [70, 119, 9]])])
        pa.publicar([], self.salida, casas=[carpeta])
        self.assertEqual(self.manifiesto()["objetos"]["OBJETO_SILLON_BROTE"]["patas"],
                         [[15, 110, 4], [70, 119, 9]])

    def test_tarjeta_y_luz_cuando_las_trae(self):
        carpeta = self.casa([self.p("lampara_leer_brote", "lampara_leer", (30, 90),
                                    tarjeta="lampara_leer_brote_tarjeta.png",
                                    luz="lampara_leer_brote_luz.png")])
        pa.publicar([], self.salida, casas=[carpeta])
        entrada = self.manifiesto()["objetos"]["OBJETO_LAMPARA_LEER_BROTE"]
        self.assertRegex(entrada["tarjeta"], r"^objetos/lampara_leer_brote_tarjeta\.")
        self.assertRegex(entrada["luz"], r"^objetos/lampara_leer_brote_luz\.")

    def test_la_tarjeta_se_busca_en_su_carpeta_tarjetas(self):
        # Como la entrega marketing (T-112g): casa.json, piezas/ y tarjetas/.
        carpeta = self.casa([self.p("cama_brote", "cama", tarjeta="cama_brote_tarjeta.png")])
        os.makedirs(os.path.join(carpeta, "tarjetas"))
        os.replace(os.path.join(carpeta, "piezas", "cama_brote_tarjeta.png"),
                   os.path.join(carpeta, "tarjetas", "cama_brote_tarjeta.png"))
        pa.publicar([], self.salida, casas=[carpeta])
        entrada = self.manifiesto()["objetos"]["OBJETO_CAMA_BROTE"]
        self.assertRegex(entrada["tarjeta"], r"^objetos/cama_brote_tarjeta\.[0-9a-f]{8}\.webp$")

    def test_parte_del_manifiesto_del_servidor_sin_tocar_lo_demas(self):
        previo = os.path.join(self.raiz, "previo.json")
        with open(previo, "w", encoding="utf-8") as f:
            json.dump({"version": 1, "prendas": {"PRENDA_X": {"sitio": "cabeza"}},
                       "comidas": {"COMIDA_MIEL": {"imagen": "comidas/miel.webp"}},
                       "objetos": {"OBJETO_VIEJO": {"sitio": "planta", "imagen": "objetos/v.webp"},
                                   "OBJETO_CAMA_BROTE": {"sitio": "cama", "imagen": "objetos/vieja.webp"}}}, f)
        carpeta = self.casa([self.p("cama_brote", "cama")])
        pa.publicar([], self.salida, manifiesto=previo, casas=[carpeta])
        datos = self.manifiesto()
        self.assertEqual(datos["prendas"], {"PRENDA_X": {"sitio": "cabeza"}})
        self.assertEqual(datos["comidas"], {"COMIDA_MIEL": {"imagen": "comidas/miel.webp"}})
        self.assertEqual(datos["objetos"]["OBJETO_VIEJO"], {"sitio": "planta", "imagen": "objetos/v.webp"})
        self.assertNotEqual(datos["objetos"]["OBJETO_CAMA_BROTE"]["imagen"], "objetos/vieja.webp")

    def test_lo_que_no_vale_no_publica_nada(self):
        casos = {
            "casilla": [self.p("cama_brote", "cocina")],
            "tamano": [self.p("cama_brote", "cama", (60, 40)) | {"lienzo_px": [61, 40]}],
            "archivo": [self.p("cama_brote", "cama") | {"archivo": "otra.png"}],
            "codigo": [self.p("Cama", "cama")],
            "patas": [self.p("sillon_brote", "sillon", (100, 120), patas_px=[[500, 1, 4]])],
            "duplicado": [self.p("cama_brote", "cama"), self.p("cama_brote", "cama")],
        }
        for nombre, piezas in casos.items():
            with self.subTest(nombre):
                if nombre == "tamano":
                    carpeta = self.casa([self.p("cama_brote", "cama", (60, 40))], nombre=nombre)
                    with open(os.path.join(carpeta, "casa.json"), "w", encoding="utf-8") as f:
                        json.dump({"piezas": piezas}, f)
                elif nombre == "archivo":
                    carpeta = self.casa([self.p("cama_brote", "cama")], nombre=nombre)
                    with open(os.path.join(carpeta, "casa.json"), "w", encoding="utf-8") as f:
                        json.dump({"piezas": piezas}, f)
                elif nombre == "codigo":
                    carpeta = os.path.join(self.raiz, nombre)
                    os.makedirs(carpeta)
                    with open(os.path.join(carpeta, "casa.json"), "w", encoding="utf-8") as f:
                        json.dump({"piezas": piezas}, f)
                elif nombre == "duplicado":
                    carpeta = self.casa(piezas[:1], nombre=nombre)
                    with open(os.path.join(carpeta, "casa.json"), "w", encoding="utf-8") as f:
                        json.dump({"piezas": piezas}, f)
                else:
                    carpeta = self.casa(piezas, nombre=nombre)
                salida = os.path.join(self.raiz, "salida_" + nombre)
                with self.assertRaises(pa.ErrorArte):
                    pa.publicar([], salida, casas=[carpeta])
                self.assertFalse(os.path.exists(os.path.join(salida, "arte")))

    def test_sin_nada_que_publicar_es_un_error(self):
        with self.assertRaisesRegex(pa.ErrorArte, "nada que publicar"):
            pa.publicar([], self.salida)

    def test_silueta_y_base_menos_en_los_fondos(self):
        # Un rectángulo de 46 × 30 con una «pata» estrecha que baja 30 px más:
        # la base (las filas a menos de 18 px de la de abajo) es solo la pata.
        img = np.zeros((100, 60, 4), np.uint8)
        img[10:40, 7:53] = (150, 110, 70, 255)
        img[40:70, 20:26] = (150, 110, 70, 255)
        carpeta = self.casa([self.p("cama_brote", "cama", (60, 100)), self.p("pared_brote", "pared", (60, 40))],
                            imagenes={"cama_brote.png": Image.fromarray(img, "RGBA")})
        pa.publicar([], self.salida, casas=[carpeta])
        objetos = self.manifiesto()["objetos"]
        self.assertEqual(objetos["OBJETO_CAMA_BROTE"]["silueta"], [7, 10, 52, 69])
        self.assertEqual(objetos["OBJETO_CAMA_BROTE"]["base"], [20, 25, 69])
        self.assertNotIn("silueta", objetos["OBJETO_PARED_BROTE"])
        self.assertNotIn("base", objetos["OBJETO_PARED_BROTE"])

    def test_una_pieza_vacia_no_se_publica(self):
        vacia = Image.new("RGBA", (60, 40), (0, 0, 0, 0))
        carpeta = self.casa([self.p("cama_brote", "cama")], imagenes={"cama_brote.png": vacia})
        with self.assertRaisesRegex(pa.ErrorArte, "vacía"):
            pa.publicar([], self.salida, casas=[carpeta])
        self.assertFalse(os.path.exists(os.path.join(self.salida, "arte")))

    def test_desde_la_linea_de_comandos(self):
        carpeta = self.casa([self.p("cama_brote", "cama")])
        self.assertEqual(pa.main(["--casa", carpeta, "--salida", self.salida]), 0)
        self.assertIn("OBJETO_CAMA_BROTE", self.manifiesto()["objetos"])
        self.assertEqual(pa.main(["--salida", os.path.join(self.raiz, "vacia")]), 1)


if __name__ == "__main__":
    unittest.main()
