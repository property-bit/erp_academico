# Plan y resultados de pruebas · TicketDrams

**Responsable:** Said Ñacata (Control de calidad)
**Versión probada:** rama `main` del repositorio
**Ambiente:** Windows, Python 3, MongoDB Community 9 local, navegador Chrome
**Fecha de ejecución:** _(escribe la fecha)_

## 1. Pruebas automáticas

Comando: `$env:MONGO_URI="mongomock://"; python manage.py test tests -v 2`

| Resultado esperado | Resultado obtenido |
|---|---|
| 23 pruebas en verde (`OK`) | _(escribe lo que salió, por ejemplo "Ran 23 tests … OK")_ |

## 2. Pruebas manuales (casos de la sección 7 del README)

Marca **✅ Cumple** o **❌ No cumple** y anota lo que viste.

| # | Caso | Pasos | Resultado esperado | Resultado obtenido | Estado |
|---|---|---|---|---|---|
| 1 | Compra válida con tarjeta | Tienda → evento → elegir 2 asientos → pagar con `4111 1111 1111 1111`, 09/29, CVV 123 | Tickets con QR y asiento; en Compass baja `disponibles` y aparece la venta `pagada` | | |
| 2 | Fondos insuficientes | Pagar con `4000 0000 0000 0002` | "Pago rechazado… fondos insuficientes"; no cambia el inventario; transacción rechazada en el libro | | |
| 3 | Tarjeta bloqueada | Pagar con `4000 0000 0000 0010` | Mensaje de tarjeta bloqueada, sin cobro | | |
| 4 | Transferencia verificada | Pagar con transferencia (comprobante `12345678`) → admin → Transferencias → Confirmar | Primero "Reservamos tus entradas"; al confirmar se emiten los tickets | | |
| 5 | Transferencia rechazada | Admin → Transferencias → Rechazar | Reserva anulada, cupos devueltos y aviso al cliente | | |
| 6 | Comprobante repetido | Usar dos veces el mismo comprobante | "Ese número de comprobante ya fue usado" | | |
| 7 | Más de 6 entradas | Elegir 7 asientos | "Puedes comprar máximo 6 entradas por persona para cada evento" | | |
| 8 | Asiento ya apartado | Dos navegadores eligen el mismo asiento | El segundo ve "Alguien acaba de apartar uno de esos asientos" | | |
| 9 | Tiempo agotado | Elegir asientos y esperar más de 10 minutos en el pago | "Se acabaron los 10 minutos… tus asientos se liberaron" | | |
| 10 | Ingreso con QR | Control de acceso → código de un ticket de hoy, dos veces | 1.ª vez "Ingreso permitido"; 2.ª vez "Ticket ya usado" | | |
| 11 | Decisión de precio (DSS) | Estrategia de precios → mover la elasticidad → Aplicar precio | Cambia la recomendación; el precio cambia en la tienda | | |
| 12 | Organizador desactivado | Ingresar con `liga.u` / `ligau2026` | "Tu cuenta está desactivada…" | | |

## 3. Errores encontrados y corrección

| Fecha | Error | Pantalla | Corregido por | Estado |
|---|---|---|---|---|
| _(fecha)_ | _(describe el error, si hubo)_ | | | |

## 4. Conclusión

_(Escribe en 2 o 3 líneas si el sistema está listo para la entrega y qué se probó.)_
