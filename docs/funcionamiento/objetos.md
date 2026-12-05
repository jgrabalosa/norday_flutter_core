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
