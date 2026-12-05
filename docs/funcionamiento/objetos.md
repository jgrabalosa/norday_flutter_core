# Estado de un objeto (`EstadoObjeto`)

Decidido en D-95 (`encargos/tienda-sistema.md`): una sola lista de estados, cada
uno con un solo texto y un solo color, para la Tienda, las hojas del cuarto y
Apariencia. Vive en `lib/models/estado_objeto.dart`.

`EstadoObjeto.de(precio, saldo, tuyo, equipado, probando, cantidad, hasta)`
elige el estado por orden: probando > equipado > tuyo > a la venta (llega el
saldo o es gratis) > te faltan.

| Estado | Texto (es) | Color |
|---|---|---|
| nada | Nada | `textMuted` |
| equipado | Equipado | `primary` |
| probando | Probando | `primary` |
| tuyo | Tuyo (con más de 1: «Tienes N») | `textMuted` |
| aLaVenta | «350 monedas» / «Gratis» | `pointsText` / `successText` (gratis) |
| teFaltan | «Te faltan N monedas» | `textMuted` |

Con `hasta` (aLaVenta y teFaltan) el texto añade « · hasta el 7 ene».

- `destacado`: equipado o probando. `conMoneda`: aLaVenta con precio > 0 o
  teFaltan (va con el icono de monedas).
- `filoDiscontinuo`: solo probando. **Solo se marca**: el filo discontinuo se
  dibuja en `TarjetaObjeto` (paso 4); hasta entonces las hojas dibujan su filo
  de siempre.

## Quién lo usa hoy

- Hojas del cuarto (`hoja_nori.dart`): `estadoObjetoDeTarjeta` traduce cada
  `EstadoTarjeta` y `textoEstadoTarjeta(l, tarjeta, locale)` devuelve su texto.
- Apariencia: la identidad equipada dice `objetoEquipado`.
- La Tienda sigue con sus textos de antes hasta el paso 6; las claves viejas
  (`hojaEnUso`, `hojaLoTienes`…) no se han borrado.

# La pastilla del saldo (`PastillaSaldo`)

Decidido en D-95 (4 y 5-dic): el saldo se ve siempre con **una sola pieza**,
`lib/widgets/objeto/pastilla_saldo.dart`: el icono de monedas y la cifra
(separador de miles del idioma: «1.240») dentro de una pastilla con la forma de
la identidad (`formaIdentidad` con `radioSecundario`). Misma forma y mismo icono
siempre; **el color depende de dónde esté**:

| Dónde | Colores |
|---|---|
| Barra del cuarto (crema fija, D-90) | Fijos, los mismos en las tres identidades: `PastillaSaldo.barraCuarto` (fondo ámbar al 16 %, texto `#633806`) |
| Cabecera de la Tienda (escaparate) y `FranjaPrueba` de las hojas | Los de la identidad (`points` al 14 %, icono `points`, cifra `pointsText`) |

- Sin `colores`, la pastilla usa la identidad; con `colores`, los que se le dan.
- En `FranjaPrueba` va arriba a la derecha, en la fila de «Gorro · 30 puntos».
- TalkBack lee `objetoPrecio(saldo)` («1.240 monedas»).
- Pendiente: la tienda «de siempre» (`escaparate: false`) y la pantalla de
  Logros siguen con su saldo de antes.

# El botón de precio (`BotonPrecio`)

Decidido en D-95 (4 y 5-dic): **un solo botón de compra**,
`lib/widgets/objeto/boton_precio.dart`, que sustituye al «Comprar» de la
Tienda, al de la vista previa de una identidad, al «Comprar y poner» de
`FranjaPrueba` y al «Te faltan N» (que era unas veces botón y otras texto).
Lleva **solo el precio**, sin verbo.

| Estado | Se ve | Botón | TalkBack |
|---|---|---|---|
| precio > 0 y `saldo >= precio` | icono de monedas y la cifra («350», «1.240») | activo | `objetoComprarPor(objetoPrecio(precio))` («Comprar por 350 monedas») |
| precio 0 | «Gratis» (`objetoGratis`) | activo | `objetoConseguirGratis` |
| precio > saldo | icono y `objetoTeFaltanCorto(falta)` | apagado | `objetoTeFaltan(falta)` (la frase entera) |

- Relleno con `t.primary` y tinta `t.tinta`, con `formaIdentidad` y
  `radioSecundario`; apagado, con los colores de deshabilitado del tema.
- `comprando`: ruedecita de 20 en lugar del contenido, y apagado.
- `alto`: 40 por defecto; la franja de prueba usa 48.
- En la franja de prueba que se pone lo dice la propia franja, no el botón.

# La tarjeta de objeto (`TarjetaObjeto`)

`widgets/objeto/tarjeta_objeto.dart` (T-129, D-95). Hoy solo el tamaño
`TarjetaObjeto.compacta`, el de las hojas del cuarto (`HojaNori` la usa para
cada `TarjetaHoja`); el de rejilla llegará con la Tienda.

- Recibe `clave`, `nombre`, `dibujo`, `estado` (`EstadoObjeto`), `detalle`,
  `nueva`, `ocupada` y `alTocar`. Las claves de test son `tarjeta_$clave` (la
  `SuperficieIdentidad`) y `punto_$clave` (el punto de «nuevo»).
- El texto y el color del estado salen de `estado.texto(...)` y
  `estado.color(t)`. TalkBack: «nombre, estado, detalle, Nuevo».
- `ocupada`: no deja tocar y pinta una ruedecita encima.
- **Filo.** Equipado: `BorderSide(t.primary, 2)` continuo en la
  `SuperficieIdentidad`. Probando (`EstadoObjeto.filoDiscontinuo`): la
  superficie va sin `filo` y encima, en un `IgnorePointer`, un `CustomPaint`
  (`PintorFiloDiscontinuo`, clave `filo_discontinuo_$clave`) que recorre el
  contorno de `formaIdentidad(id, radio: radioSecundario)` a trazos de 6 con
  huecos de 4, en `t.primary` y grosor 2. **Sigue la forma de cada identidad**
  (redondeada, achaflanada o en píldora).

# El dibujo de un objeto (`DibujoObjeto`)

`widgets/objeto/dibujo_objeto.dart` (T-129). `DibujoObjeto({codigo, categoria,
lado = 48})`, con estas reglas por orden:

1. `codigo == null` («Nada»): `Icon(circleOff, 32)`.
2. `categoria` en `casillasCasa`: `ObjetoCasa(tarjeta: true)` en `lado`×`lado`.
3. `categoria == 'Consumible'` (`categoriaComida`): `DibujoComida`.
4. `categoria` en `sitiosPrenda`: `NoriVestida(CRIA, feliz)` con solo esa prenda.
5. `Avatar` con código en `catalogoAvatares`: el PNG en un círculo.
6. Lo demás: el icono de la categoría (Tema, Protección, Avatar, Consumible) o
   `package` si no se conoce.

Vestir (T-130) usa `DibujoObjeto` (Nori con la prenda puesta; «Nada», su icono);
la Tienda sigue con sus propios dibujos hasta el paso 6.
