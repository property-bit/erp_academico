# Plan y resultados de pruebas · TicketDrams

**Responsable:** Said Ñacata (Control de calidad)
**Versión probada:** rama main del repositorio
**Ambiente de pruebas automáticas:** Windows, entorno virtual del proyecto y MongoDB simulado en memoria (mongomock). Las pruebas manuales requieren un ambiente por verificar.
**Fecha de ejecución de pruebas automáticas:** 10 de diciembre de 2026

## 1. Pruebas automáticas

Comando: `$env:MONGO_URI="mongomock://"; python manage.py test tests -v 2`

| Resultado esperado | Resultado obtenido |
|---|---|
| 23 pruebas en verde (OK) | Ran 23 tests in 1.427s — OK; sin errores en la comprobación del sistema. |

Las pruebas abarcaron ventas, inventario, pagos, transferencias, reembolsos, acceso, cuentas, asientos, MIS y DSS. Se ejecutaron con datos en memoria; no verifican la persistencia en MongoDB real ni sustituyen la revisión manual de las pantallas.

## 2. Pruebas manuales (casos de la sección 7 del README)

**Estado: pendientes de ejecución manual.** Marca ✅ Cumple o ❌ No cumple y anota lo observado al realizar cada caso.

| # | Caso | Pasos | Resultado esperado | Resultado obtenido | Estado |
|---|---|---|---|---|---|
| 1 | Compra válida con tarjeta | Tienda → evento → elegir 2 asientos → pagar con 4111 1111 1111 1111, 09/29, CVV 123 | Tickets con QR y asiento; en Compass baja disponibles y aparece la venta pagada | | |
| 2 | Fondos insuficientes | Pagar con 4000 0000 0000 0002 | Pago rechazado; no cambia el inventario; transacción rechazada en el libro | | |
| 3 | Tarjeta bloqueada | Pagar con 4000 0000 0000 0010 | Mensaje de tarjeta bloqueada, sin cobro | | |
| 4 | Transferencia verificada | Pagar con transferencia (comprobante 12345678) → admin → Transferencias → Confirmar | Primero se reservan las entradas; al confirmar se emiten los tickets | | |
| 5 | Transferencia rechazada | Admin → Transferencias → Rechazar | Reserva anulada, cupos devueltos y aviso al cliente | | |
| 6 | Comprobante repetido | Usar dos veces el mismo comprobante | Se informa que el número de comprobante ya fue usado | | |
| 7 | Más de 6 entradas | Elegir 7 asientos | Se informa el límite de 6 entradas por persona y evento | | |
| 8 | Asiento ya apartado | Dos navegadores eligen el mismo asiento | Se informa al segundo usuario que el asiento está apartado | | |
| 9 | Tiempo agotado | Elegir asientos y esperar más de 10 minutos en el pago | Se informa que terminó el tiempo y se liberaron los asientos | | |
| 10 | Ingreso con QR | Control de acceso → código de un ticket de hoy, dos veces | Primera vez: ingreso permitido; segunda vez: ticket ya usado | | |
| 11 | Decisión de precio (DSS) | Estrategia de precios → mover la elasticidad → Aplicar precio | Cambia la recomendación; el precio cambia en la tienda | | |
| 12 | Organizador desactivado | Ingresar con liga.u / ligau2026 | Se informa que la cuenta está desactivada | | |

## 3. Errores encontrados y corrección

| Fecha | Error | Pantalla | Corregido por | Estado |
|---|---|---|---|---|
| Pendiente | Registrar errores si se encuentran | | | |

## 4. Conclusión

Las 23 pruebas automáticas finalizaron correctamente en el ambiente simulado. Quedan pendientes la ejecución y el registro de los casos manuales, así como la comprobación de persistencia con MongoDB real; este resultado por sí solo no confirma que el sistema esté listo para la entrega.
