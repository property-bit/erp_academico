# Gestión del proyecto · TicketDrams

**Responsable:** Ángel Yaguache (Administrador del proyecto)

## 1. Equipo y roles

| Integrante | Rol | Responsabilidades |
|---|---|---|
| Williams Quilligana | Desarrollador | Programar los módulos en Django y MongoDB y subir el código a GitHub |
| Said Ñacata | Control de calidad | Probar los casos válidos y las excepciones, reportar errores y aprobar los Pull Requests |
| Ángel Yaguache | Administrador del proyecto | Planificar, coordinar al equipo, documentar e integrar los cambios aprobados |

## 2. Plan de trabajo

| Fase | Entregable | Responsable | Fecha |
|---|---|---|---|
| Propuesta | Propuesta del proyecto TicketDrams S.A. | Todo el equipo | 27/10/2026 |
| Análisis | Problema, usuarios, módulos e indicadores (README §1–§3) | Ángel | _(fecha)_ |
| Diseño | BPMN y modelo de datos (`docs/`) | Ángel y Williams | _(fecha)_ |
| Desarrollo | Aplicación en Django + MongoDB | Williams | _(fecha)_ |
| Pruebas | Plan y resultados de pruebas (`docs/pruebas.md`) | Said | _(fecha)_ |
| Integración | Revisión y merge de los Pull Requests | Ángel y Said | _(fecha)_ |
| Entrega | Repositorio en GitHub y documento Word | Todo el equipo | 11/12/2026 |
| Sustentación | Demostración en vivo | Todo el equipo | _(fecha)_ |

## 3. Cómo nos coordinamos

- **Comunicación:** grupo de WhatsApp del equipo _(agrega lo que usaron: reuniones presenciales, Meet, etc.)_.
- **Control de versiones:** GitHub. Cada cambio se hace en una rama y se propone con un Pull Request.
- **Flujo de revisión:** el desarrollador o el autor abre el Pull Request → control de calidad lo prueba y lo aprueba → el administrador lo integra a `main`.

## 4. Reuniones y decisiones

| Fecha | Tema | Decisión |
|---|---|---|
| _(fecha)_ | _(por ejemplo: elección de MongoDB)_ | _(por ejemplo: usar MongoDB para obtener los 10 puntos de persistencia)_ |
| _(fecha)_ | _(por ejemplo: política de devoluciones)_ | _(por ejemplo: solo dentro de 24 horas o si el evento se cancela)_ |

## 5. Cómo leer el BPMN

- **Cliente:** elige el evento y sus asientos, inicia sesión y paga. Si no cumple las reglas (sin cupo o más de 6 entradas), ve el motivo y la compra no se hace.
- **Sistema:** valida las reglas, autoriza la tarjeta y, si el pago se aprueba, descuenta los cupos, emite los tickets con QR, registra la transacción VENTA y envía el correo. Si la tarjeta se rechaza, el intento queda en el libro de transacciones y el cliente puede reintentar.
- **Administrador:** cuando el cliente paga por transferencia, verifica el depósito en la cuenta recaudadora. Si no llega en 24 horas, la reserva se anula y los cupos vuelven a la venta.
- **Organizador:** el día del evento escanea el QR. Si el ticket ya se usó o fue anulado, se niega el ingreso; si es válido, se registra el CHECKIN.
- Las compuertas (rombos) son las decisiones del proceso y las rutas en rojo son las excepciones.
