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
