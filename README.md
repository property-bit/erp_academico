# TicketDrams · ERP de venta de entradas para eventos

**Proyecto final de ERP · Fundamentos de Sistemas de Información · PUCE**
Docente: Mgtr. Sebastián Felipe Tamayo Proaño · Entrega: 11 de diciembre de 2026

ERP web construido con **Django 5.2** y **MongoDB** para **TicketDrams S.A.**, una empresa ecuatoriana que vende entradas online para conciertos, teatro, deportes, festivales y stand-up en estadios, coliseos y teatros de todo el país (Quito, Guayaquil, Cuenca y más). Integra la tienda online, el inventario de cada evento, las ventas y pagos (TPS), el CRM de clientes, el portal de los organizadores, el control de acceso con QR, un panel gerencial (MIS) y un apoyo a decisiones de precios (DSS).

![Tienda online de TicketDrams](docs/capturas/01_tienda.png)

| Integrante | Rol |
|---|---|
| Williams Quilligana | Desarrollador |
| Said Ñacata | Control de calidad |
| Ángel Yaguache | Administrador del proyecto |

> **▶ Cómo ejecutarlo:** descarga el repositorio (**Code → Download ZIP**), abre la carpeta `ticketdrams` y haz **doble clic en `instalar.bat`**. Se abre en http://127.0.0.1:8000 · administrador `admin` / `admin123` · cliente `cliente@ticketdrams.ec` / `cliente123`. Para usar nuestra base **MongoDB Atlas**, copia antes en esa carpeta el archivo `.env` enviado por el aula virtual. Detalles en la [§6 Instalación](#6-instalación-y-ejecución).

---

## Dónde está cada evidencia de la rúbrica

| Criterio (puntos) | Evidencia en este repositorio |
|---|---|
| **Análisis del SI y del ERP (20)** | [§1 Alcance](#1-alcance-del-erp): problema, usuarios y necesidades de información; por qué es un ERP. [§2 Análisis](#2-análisis-del-sistema-de-información): seguimiento de un dato TPS → MIS → DSS, efecto comprobado y medición del impacto |
| **BPMN y modelo de datos (15)** | [§4 BPMN](#4-modelo-bpmn): responsables, decisiones y rutas de excepción. [§5 Modelo de datos](#5-modelo-de-datos-mongodb): colecciones, identificadores y relaciones |
| **Módulos integrados en Django (20)** | [§1 Módulos](#módulos-que-se-entregan-funcionando) con sus operaciones; [§8 Reglas](#8-reglas-del-negocio); libro de transacciones en [core/ledger.py](ticketdrams/core/ledger.py) |
| **MIS (10)** | [§3 MIS](#mis--panel-gerencial-panel): 2 indicadores con fórmula, período y pregunta. Código: [gerencia/mis.py](ticketdrams/gerencia/mis.py) |
| **DSS (10)** | [§3 DSS](#dss--estrategia-de-precios-panelprecios): decisión, restricciones, 6 alternativas y recomendación al variar un supuesto. Código: [gerencia/dss.py](ticketdrams/gerencia/dss.py) |
| **Persistencia (10)** | Todo en **MongoDB** (MongoDB Atlas) desde Django con PyMongo: [core/db.py](ticketdrams/core/db.py) y [evidencia](#persistencia-en-mongodb-evidencia) |
| **Gestión del equipo (5)** | [§9 Registro del equipo](#9-registro-del-equipo), [commits](../../commits/main) y [Pull Requests revisados](../../pulls?q=is%3Apr) |
| **Diseño e interfaz (5)** | [§11 Capturas](#11-capturas): navegación por rol, pantallas consistentes y mensajes de confirmación o error |
| **Ejecución: caso válido y excepción** | [§6 Instalación](#6-instalación-y-ejecución) y [§7 Casos de prueba](#7-datos-de-prueba-caso-válido-y-excepciones), con el resultado esperado |

## Lo que hace TicketDrams

- **Tienda online** con cartelera por ciudad, mapa real de cada recinto (Estadio Olímpico Atahualpa, Coliseo General Rumiñahui, Plaza de Toros Quito, teatros) y **elección de asientos** numerados.
- Los asientos elegidos quedan **apartados 10 minutos** mientras el cliente paga; dos personas nunca compran el mismo asiento.
- Pago con **tarjeta** o **transferencia** a la cuenta recaudadora, con verificación del administrador en 24 horas.
- **Tickets con QR** por correo, para guardar en el celular y añadir al calendario; **datos de factura** (cédula, RUC o consumidor final).
- **Control de acceso** en la puerta: cada QR sirve una sola vez.
- **Portal del organizador** con sus ventas en tiempo real.
- **Panel gerencial (MIS)** y **estrategia de precios (DSS)** que aplica el precio con un clic.

---

## Contenido

1. [Alcance del ERP](#1-alcance-del-erp)
2. [Análisis del sistema de información](#2-análisis-del-sistema-de-información)
3. [TPS, MIS y DSS](#3-tps-mis-y-dss)
4. [Modelo BPMN](#4-modelo-bpmn)
5. [Modelo de datos (MongoDB)](#5-modelo-de-datos-mongodb)
6. [Instalación y ejecución](#6-instalación-y-ejecución)
7. [Datos de prueba: caso válido y excepciones](#7-datos-de-prueba-caso-válido-y-excepciones)
8. [Reglas del negocio](#8-reglas-del-negocio)
9. [Registro del equipo](#9-registro-del-equipo)
10. [Estructura del proyecto](#10-estructura-del-proyecto)
11. [Capturas](#11-capturas)

---

## 1. Alcance del ERP

### La empresa y el problema

TicketDrams S.A. vende entradas a nombre de productoras y organizadores que no tienen su propio sistema. Antes del ERP la venta se hacía por WhatsApp y transferencias anotadas en hojas de cálculo. Eso causaba cuatro problemas:

- **Sobreventa:** dos vendedores podían vender el mismo cupo.
- **Fraude en la puerta:** las entradas eran capturas de pantalla fáciles de copiar.
- **Pagos sin verificar:** no se sabía qué transferencia correspondía a qué compra.
- **Decisiones a ciegas:** la gerencia no sabía qué eventos se estaban quedando vacíos ni si convenía bajar o subir los precios.

### Usuarios y la información que necesitan

| Usuario | Para qué usa el ERP | Información que necesita |
|---|---|---|
| **Cliente** | Comprar entradas en la tienda, ver sus tickets QR, pedir devoluciones | Cartelera, precios, cupos disponibles, estado de su pago |
| **Administrador** (TicketDrams) | Crear eventos y organizadores, verificar transferencias, vender en taquilla, atender clientes | Inventario por localidad, pagos pendientes, libro de transacciones |
| **Organizador** (productora) | Ver solo sus eventos y validar el ingreso con QR | Entradas vendidas, monto por liquidar, asistencia |
| **Gerencia** | Supervisar el negocio y decidir precios | Ocupación, ventas netas contra la meta, ritmo de venta |

### Módulos que se entregan funcionando

| Módulo (app de Django) | Necesidad que atiende | Operaciones propias | Cómo se integra |
|---|---|---|---|
| **Eventos e inventario** (`eventos`) | Controlar el aforo, los asientos y los precios de cada localidad | Crear eventos eligiendo el lugar de un catálogo de 26 recintos de Ecuador (el plano se asigna solo); subir afiche; agregar localidades; asientos numerados; ajustar aforo y precio; cancelar | Su inventario (`localidades[].disponibles`) lo descuenta Ventas y lo leen el MIS y el DSS |
| **Ventas y pagos · TPS** (`ventas`) | Vender sin sobreventa y con pagos verificables | Cotizar, vender (tienda y taquilla), autorizar tarjeta, reservar y verificar transferencias, reembolsar, validar el ingreso con QR | Descuenta cupos en Eventos, emite tickets, registra cada operación en `transacciones` y notifica al cliente |
| **Tienda online** (`tienda`) | Que el cliente compre solo | Cartelera por ciudad, mapa del recinto (estadio, coliseo, plaza de toros, teatro), elección de asientos apartados 10 min, pago, datos de factura, *Mis entradas*, guardar el ticket en el celular y en el calendario, recuperar contraseña | Usa los servicios de Ventas y de Clientes |
| **Clientes · CRM** (`clientes`) | Conocer al cliente y atenderlo | Cuentas con contraseña, ficha del cliente, solicitudes de soporte y devoluciones | `cliente_id` une ventas, tickets, solicitudes y correos; una devolución aprobada ejecuta el reembolso del TPS |
| **Organizadores** (`organizadores`) | Dar a cada productora su propio portal | Alta, desactivación y portal con sus ventas y su control de acceso | `organizador_id` en eventos limita lo que ve cada organizador |
| **Gerencia · MIS y DSS** (`gerencia`) | Supervisar y decidir | Panel con 2 indicadores; análisis de estrategias de precio; aplicar el precio recomendado | Lee eventos, ventas y transacciones; al aplicar una decisión cambia el precio en Eventos (`AJUSTE_PRECIO`) |
| **Núcleo** (`core`) | Servicios comunes | Conexión a MongoDB, roles, libro de transacciones, imágenes, correos | Lo usan todos los módulos |

### Flujo integrado y datos compartidos

```
Tienda (cliente) ──▶ Ventas/TPS ──▶ Eventos: disponibles −N, vendidas +N
                         │──▶ Tickets con QR (venta_id, evento_id, cliente_id)
                         │──▶ Transacciones: TX-… tipo VENTA (trazabilidad)
                         │──▶ Correos: tickets con QR al cliente
                         ▼
Control de acceso (organizador) ──▶ ticket "usado" + TX CHECKIN
                         ▼
MIS (ocupación, ventas netas) ──▶ DSS (estrategia de precio) ──▶ Eventos: nuevo precio + TX AJUSTE_PRECIO
```

Los datos compartidos son `evento_id`, `cliente_id`, `venta_id` y el código `TX-…` de cada transacción.

**Por qué es un ERP:** no es una tienda aislada. Una sola base de datos (MongoDB) comparte los datos de cuatro áreas de la empresa: comercial (tienda y taquilla), operaciones (eventos, aforo y acceso), servicio al cliente (CRM y soporte) y gerencia (MIS y DSS). Cuando un área registra una operación, el cambio se ve de inmediato en las demás, sin volver a digitar nada.

---

## 2. Análisis del sistema de información

### Seguimiento de un dato: una venta, desde el TPS hasta el DSS

1. **TPS · registro.** El cliente elige 2 asientos de *Preferencia* en el mapa del Coliseo General Rumiñahui y paga. `ventas.services.vender()`:
   - valida las reglas (cupo, máximo 6 entradas por compra, cierre de venta 2 h antes);
   - reserva los cupos y los asientos elegidos de forma atómica en MongoDB (`$inc` con la condición `disponibles >= cantidad` y `ocupados` sin esos asientos, así no hay sobreventa ni asientos repetidos);
   - autoriza el pago;
   - guarda la venta `V-…`, emite 2 tickets `TD-…` y registra la transacción `TX-…` de tipo **VENTA**, con `venta_id` y `evento_id`.
2. **Efecto en otro módulo.** En **Eventos**, la localidad baja `disponibles` en 2 y sube `vendidas` en 2. En **Clientes** la compra aparece en la ficha del cliente, y en **Correos** queda el correo con los QR. Desde el libro de transacciones se puede ir a la venta, y desde la venta al evento: el cambio queda unido a la operación que lo originó.
3. **MIS · uso.** El **Panel gerencial** recalcula la ocupación del mes (Σ vendidas ÷ Σ aforo) y las ventas netas (Σ ventas pagadas − reembolsos) con esa misma venta.
4. **DSS · uso.** La **Estrategia de precios** toma las entradas emitidas en los últimos 14 días (ritmo de venta), los cupos que quedan y los días que faltan. Con eso compara 6 alternativas de precio. Si la gerencia aplica la recomendada, el precio cambia en Eventos y se registra la transacción `AJUSTE_PRECIO`.

### Efecto comprobado en el prototipo

- Después de una compra en la tienda, en **MongoDB Compass** se ve que `eventos.localidades[].disponibles` bajó, que hay documentos nuevos en `ventas`, `tickets`, `transacciones` y `correos`, y que el KPI de ocupación del panel subió.
- Un pago rechazado (tarjeta `4000 0000 0000 0002`) **no** cambia el inventario y deja una transacción con `estado: "rechazada"` como evidencia.
- Escanear dos veces el mismo QR muestra **"Ticket YA USADO"** y no registra un segundo ingreso.

### Cómo se mediría el impacto en la empresa

| Indicador de impacto | Datos necesarios | Meta |
|---|---|---|
| **Tasa de sobreventa** = entradas vendidas sobre el aforo ÷ entradas vendidas | `eventos.localidades` (aforo, vendidas) antes y después del ERP | 0 % (antes había casos todos los meses) |
| **Ingresos rechazados en puerta por QR duplicado o anulado** | `transacciones` tipo CHECKIN y los intentos rechazados del control de acceso | Detectar el 100 % de las copias |
| **Tiempo de verificación de una transferencia** = fecha de verificación − fecha de reserva | `ventas.fecha`, `ventas.verificacion.fecha` | Menos de 6 h en promedio |
| **Ocupación promedio y ventas netas contra la meta** | Indicadores del MIS, mes a mes | Ocupación ≥ 70 % y $25 000 al mes |
| **Ingreso adicional por decisiones de precio** | `decisiones` aplicadas y las ventas posteriores de esa localidad | Ingreso real ≥ ingreso estimado por el DSS |

---

## 3. TPS, MIS y DSS

### TPS · Procesamiento de transacciones

Ventas en la tienda y en taquilla, pagos con tarjeta o transferencia, reembolsos y check-in. Cada operación deja un registro en el **Libro de transacciones** (`/ventas/transacciones/`) con su código `TX-…`, el usuario, el módulo de origen y el enlace a la venta. También se guardan los intentos rechazados, con el motivo.

### MIS · Panel gerencial (`/panel/`)

| | Indicador 1 · Ocupación de eventos | Indicador 2 · Ventas netas del mes |
|---|---|---|
| **Fórmula** | Σ entradas vendidas ÷ Σ aforo de los eventos del mes × 100 | Σ ventas pagadas del mes − Σ reembolsos del mes · cumplimiento = ventas netas ÷ meta ($25 000) × 100 |
| **Período** | Eventos cuya fecha cae en el mes seleccionado | Mes calendario, según la fecha de cada transacción |
| **Pregunta de gestión** | ¿Qué eventos necesitan más promoción para llenar su aforo? | ¿Estamos alcanzando la meta mensual de ventas y qué canal y categoría las impulsan? |
| **Fuente** | `eventos.localidades[].vendidas` y `aforo` | `ventas` (pagadas o reembolsadas) y `transacciones` tipo REEMBOLSO |

El panel compara cada indicador con el mes anterior, marca los eventos bajo la meta de 70 % y muestra una tendencia de 6 meses.

### DSS · Estrategia de precios (`/panel/precios/`)

- **Decisión:** qué precio conviene aplicar a una localidad de un evento para lo que queda de la venta.
- **Alternativas (6):** mantener el precio, promoción −10 %, promoción −20 %, subir +10 %, subir +20 % y precio por etapas.
- **Datos del ERP:** precio actual y precio mínimo del organizador, aforo, vendidas, disponibles, ritmo de venta de los últimos 14 días y días restantes.
- **Modelo:** demanda = ritmo diario × días restantes × (1 + ajuste); al cambiar el precio en Δ, la demanda cambia en (1 + Δ)^(−elasticidad).
- **Restricciones:** no vender más que el cupo disponible, no bajar del precio mínimo del organizador y alcanzar la ocupación mínima (70 %).
- **Criterio de recomendación:** entre las alternativas factibles, la de mayor ingreso adicional; si empatan, la de mayor ocupación.
- **Supuestos que se pueden variar:** elasticidad, ajuste de demanda y ocupación mínima. Con los controles deslizantes se ve cómo cambia la recomendación, y la tabla de sensibilidad lo muestra para varios valores.
- **Resultado:** la gerencia puede **Aplicar el precio** (cambia el precio en Eventos y registra `AJUSTE_PRECIO`) o solo guardar el análisis en `decisiones`.

**Recomendación con los datos del ERP y qué cambia al variar un supuesto** (datos de prueba del `seed`; los valores exactos dependen de la fecha en que se carguen):

| Evento · localidad | Datos del ERP | Elasticidad 1.4 | Elasticidad 2.5 |
|---|---|---|---|
| Festival Raíces 2027 · Preferencia | 191 de 200 libres, vende ~4.5 por día, faltan 52 días | **Subir precio +20 %** | **Subir precio +10 %** |
| Sanjuanito Fusión · General | 85 de 220 libres, vende ~2.9 por día, faltan 9 días | **Promoción −20 %** (≈ $592 adicionales) | **Promoción −20 %** (≈ $768 adicionales) |
| Clásico Capitalino Sub-20 · General | 431 de 600 libres, vende ~3.6 por día, faltan 23 días | Ninguna estrategia llega al 70 % | Ninguna estrategia llega al 70 % |

- **Festival Raíces:** la demanda esperada supera los cupos, así que conviene subir el precio. Pero si el público es más sensible (elasticidad 2.5), subir 20 % deja asientos vacíos y el DSS baja la recomendación a +10 %. **El supuesto cambia la decisión.**
- **Sanjuanito:** quedan pocos días y muchos cupos, así que la promoción gana en ambos casos; con público más sensible, la promoción rinde todavía más.
- **Clásico Capitalino:** ningún precio por sí solo cumple la ocupación mínima. El DSS lo indica como "ninguna factible", lo que le dice a la gerencia que necesita otra acción (publicidad o bajar la meta) y no solo cambiar el precio.

**Recomendación del equipo:** aplicar la estrategia que el DSS marca como factible con mayor ingreso, pero revisar antes la tabla de sensibilidad. Si la recomendación cambia con una elasticidad razonable (como en Festival Raíces), elegir la opción más prudente (+10 %), que sigue cumpliendo la ocupación mínima en los dos escenarios.

---

## 4. Modelo BPMN

Muestra los responsables (carriles: cliente, sistema, administrador y organizador), las decisiones (compuertas) y las rutas de excepción (en rojo): reglas incumplidas, pago rechazado, transferencia no verificada en 24 h y QR inválido o ya usado.

![BPMN del proceso de venta e ingreso](docs/bpmn_ticketdrams.png)

El diagrama se genera con `python docs/generar_bpmn.py`. Versión vectorial: [docs/bpmn_ticketdrams.svg](docs/bpmn_ticketdrams.svg).

---

## 5. Modelo de datos (MongoDB)

Base `ticketdrams`, con 12 colecciones (incluye `bloqueos`: asientos apartados 10 minutos, con índice único por asiento). Cada documento tiene `_id` (ObjectId) y un código legible único (`EVT-0001`, `V-000001`, `TX-000001`, `TD-XXXX-XXXX`, `CLI-00001`). Las relaciones entre módulos usan referencias (`evento_id`, `cliente_id`, `venta_id`, `organizador_id`). Las localidades, los ítems de la venta y los mensajes van embebidos.

![Modelo de datos](docs/modelo_datos.png)

El diagrama se genera con `python docs/generar_modelo_datos.py`. Índices únicos: `ensure_indexes()` en [core/db.py](ticketdrams/core/db.py).

### Persistencia en MongoDB (evidencia)

- Django guarda y consulta **todo** en MongoDB con PyMongo ([core/db.py](ticketdrams/core/db.py)). El proyecto no usa la base relacional de Django (`DATABASES = {}`).
- Las imágenes de los afiches y los comprobantes también se guardan en MongoDB (colección `imagenes`, tipo `Binary`).
- En el ERP, la barra superior del administrador indica que está conectado a **MongoDB**.
- Para verlo: en **MongoDB Atlas → Data Explorer** (opción A) o en **MongoDB Compass** con `mongodb://localhost:27017` (opción B), abre la base `ticketdrams`.

![Base ticketdrams en MongoDB Compass](docs/capturas/15_mongodb_compass.png)

*La base `ticketdrams` en MongoDB Compass, con sus colecciones; aquí, los afiches guardados como `Binary` en `imagenes`.*

---

## 6. Instalación y ejecución

Requisito: **Python 3.10 o superior** (recomendado 3.12). No hace falta instalar MongoDB.

### Pasos (Windows)

1. Descarga el repositorio: botón verde **Code → Download ZIP** y descomprímelo.
2. **Solo para usar nuestra base MongoDB Atlas:** copia el archivo **`.env`** que enviamos al docente por el aula virtual dentro de la carpeta `ticketdrams`, junto a `manage.py`. (No está en GitHub porque contiene la contraseña.)
3. Abre la carpeta `ticketdrams` y haz **doble clic en `instalar.bat`**. La primera vez crea el entorno, instala las dependencias y abre http://127.0.0.1:8000.
4. Ingresa con las cuentas de la tabla de abajo.

**¿Con o sin el archivo `.env`?**

| | Con el `.env` enviado (paso 2) | Sin `.env` |
|---|---|---|
| Base de datos | **MongoDB Atlas** (en la nube) | MongoDB simulada en memoria (mongomock) |
| Datos de prueba | Ya cargados en Atlas | Se cargan solos al arrancar (1 a 2 min la primera vez) |
| ¿Se guardan los cambios? | **Sí**: cada venta, reembolso o cambio de precio queda en Atlas y se ve en el Data Explorer | No: se borran al apagar el servidor |
| Indicador en la barra superior del ERP | «MongoDB Atlas conectado» | «Modo demostración (memoria)» |

Con MongoDB instalado en la computadora también se puede usar una base local: crea un `.env` con `MONGO_URI=mongodb://localhost:27017` y carga los datos con `python manage.py seed`.

Sin el instalador, los comandos equivalentes son:

```powershell
cd ticketdrams
py -m venv .venv
.\.venv\Scripts\activate
pip install -r requirements.txt
python manage.py runserver
```

| Quién | Dónde | Usuario | Contraseña |
|---|---|---|---|
| Cliente (tienda) | http://127.0.0.1:8000/ | `cliente@ticketdrams.ec` | `cliente123` |
| Administrador | http://127.0.0.1:8000/login/ | `admin` | `admin123` |
| Organizador | http://127.0.0.1:8000/login/ | `condor` | `condor2026` |
| Organizador desactivado | http://127.0.0.1:8000/login/ | `liga.u` | `ligau2026` |

El seed crea 19 eventos con sus afiches, 8 organizadores, unos 240 clientes, unas 1 900 ventas con sus tickets y transacciones, solicitudes de soporte y transferencias por verificar.

**Configuración opcional (`.env`, ver [.env.example](ticketdrams/.env.example)):**

- `MONGO_URI`: por ejemplo, MongoDB Atlas.
- `EMAIL_HOST_USER` y `EMAIL_HOST_PASSWORD`: una contraseña de aplicación de Gmail, para enviar correos reales. Sin ellas, los correos se muestran en la terminal y en *Auditoría → Correos enviados*.

**Pruebas automáticas** (23 pruebas, usan una base en memoria):

```powershell
$env:MONGO_URI="mongomock://"; python manage.py test tests -v 2
```

---

## 7. Datos de prueba: caso válido y excepciones

Tarjetas de prueba (no son reales): vencimiento `09/29` y CVV `123`.

| # | Caso | Pasos | Resultado esperado |
|---|---|---|---|
| 1 | ✅ **Compra válida con tarjeta** | Tienda → evento → 2 entradas → pagar con `4111 1111 1111 1111` | "¡Listo! Tus entradas están confirmadas", 2 tickets con QR y correo enviado. En Compass: `disponibles` −2, nueva venta `pagada`, 2 tickets y TX **VENTA** |
| 2 | ❌ **Fondos insuficientes** | Mismo flujo con `4000 0000 0000 0002` | Mensaje "Pago rechazado por el banco: fondos insuficientes…"; no hay tickets; el inventario **no cambia**; TX con `estado: rechazada` en el libro |
| 3 | ❌ **Tarjeta bloqueada** | Con `4000 0000 0000 0010` | Mensaje de tarjeta bloqueada, sin cobro y con el intento registrado |
| 4 | ✅ **Transferencia verificada** | Pagar con transferencia, comprobante `12345678` → admin → *Transferencias* → **Confirmar** | Primero "Reservamos tus entradas" (venta `pendiente`, sin tickets); al confirmar se emiten los tickets, se registra TX **VENTA** y llega el correo |
| 5 | ❌ **Transferencia rechazada o vencida** | Admin → *Transferencias* → **Rechazar** (o esperar 24 h) | Reserva anulada, cupos devueltos al inventario y correo al cliente con el motivo |
| 6 | ❌ **Comprobante repetido** | Usar dos veces el mismo número de comprobante | "Ese número de comprobante ya fue usado en otra compra" |
| 7 | ❌ **Límite por persona** | Elegir más de 6 asientos (o comprar más si ya tienes entradas del evento) | "Puedes comprar máximo 6 entradas por persona para cada evento" |
| 7b | ❌ **Asiento ya vendido o apartado** | Dos personas eligen el mismo asiento | El segundo ve "Alguien acaba de apartar uno de esos asientos. Elige otros"; nunca se vende dos veces |
| 7c | ❌ **Tiempo agotado** | Elegir asientos y esperar más de 10 minutos en el pago | "Se acabaron los 10 minutos… tus asientos se liberaron" |
| 8 | ✅ / ❌ **Ingreso con QR** | Admin → *Control de acceso* → código de un ticket del evento de hoy (*Electro Mitad del Mundo*) | 1.ª vez: "Ingreso permitido" + TX **CHECKIN**. 2.ª vez: "Ticket YA USADO" |
| 9 | ❌ **Devolución fuera de plazo** | *Mis entradas* → pedir devolución de una compra de hace más de 24 h | No se permite: la política solo acepta devoluciones dentro de las 24 h o si el evento se cancela |
| 10 | ✅ **Decisión de precio** | Admin → *Estrategia de precios* → mover la elasticidad → **Aplicar precio** | Cambia la recomendación; al aplicarla cambia el precio del evento en la tienda y se registra TX **AJUSTE_PRECIO** |
| 11 | ❌ **Organizador desactivado** | Ingresar con `liga.u` | "Tu cuenta está desactivada…" |

---

## 8. Reglas del negocio

Están configuradas en `REGLAS` de [config/settings.py](ticketdrams/config/settings.py):

| Regla | Valor |
|---|---|
| Cargo por servicio | 8 % del subtotal |
| Máximo de entradas por persona y evento | 6, sumando todas sus compras y reservas por transferencia |
| Asientos | Numerados por fila; quedan apartados 10 minutos mientras el cliente paga |
| Cierre de la venta online | 2 h antes del evento |
| Devolución | Solo dentro de las 24 h siguientes a la compra (y antes del evento), o si el evento se cancela |
| Plazo para verificar una transferencia | 24 h; si no se verifica, se anula sola y se liberan los cupos |
| Comprobante de transferencia | De 6 a 20 dígitos, sin repetirse |
| Factura | A nombre del cliente, de otra persona o empresa (cédula, RUC o pasaporte validados) o consumidor final |
| Efectivo | Solo en taquilla |
| Ventana de ingreso con QR | Desde 6 h antes hasta 6 h después del inicio; cada QR sirve una sola vez |
| Organizador | No puede desactivarse si tiene eventos en venta |
| Meta de gestión | Ocupación ≥ 70 % y ventas netas de $25 000 al mes |

**Cuenta recaudadora para transferencias:** Banco Pichincha, cuenta de ahorros N.º 2210468214, a nombre de Williams David Quilligana Guzmán (C.I. 0803624022). Concepto: `TICKETDRAMS` + cédula del cliente.

---

## 9. Registro del equipo

| Integrante | Rol | Tareas asignadas | Aporte realizado | Evidencia en el repositorio |
|---|---|---|---|---|
| **Williams Quilligana** | Desarrollador | Programar los módulos en Django y MongoDB, la tienda online, los pagos, el MIS y el DSS; subir el código a GitHub | Desarrollo de los módulos (eventos, ventas y pagos, tienda con mapa de asientos, clientes, organizadores, gerencia), pruebas automáticas y despliegue local | [Commits de código](../../commits/main) · [ventas/](ticketdrams/ventas/) · [tienda/](ticketdrams/tienda/) · [gerencia/](ticketdrams/gerencia/) · [eventos/](ticketdrams/eventos/) |
| **Said Ñacata** | Control de calidad | Probar cada caso válido y cada excepción, reportar errores y aprobar los cambios antes de integrarlos | Plan y resultados de pruebas de los casos de la sección 7; revisión y aprobación de los Pull Requests de código | [docs/pruebas.md](ticketdrams/docs/pruebas.md) · [Pull Requests revisados](../../pulls?q=is%3Apr) |
| **Ángel Yaguache** | Administrador del proyecto | Planificar el trabajo, coordinar al equipo, documentar el análisis y el BPMN, e integrar los cambios aprobados | Plan de trabajo y cronograma, explicación del BPMN, integración (merge) de los Pull Requests aprobados | [docs/gestion.md](docs/gestion.md) · [§4 BPMN](#4-modelo-bpmn) · [Pull Requests integrados](../../pulls?q=is%3Apr+is%3Amerged) |

**Cómo revisamos e integramos el trabajo:**

- **Autoría y subida del código:** el código de la aplicación lo desarrolló Williams Quilligana (desarrollador). Por indicación del docente, la **subida** al repositorio se dividió entre los tres integrantes: Williams subió el núcleo y los módulos de negocio (`core`, `config`, `eventos`, `ventas`, `tienda`); Said, las pantallas, los estilos y las pruebas (`templates`, `static`, `tests`, `docs/pruebas.md`); y Ángel, la documentación y los módulos de gestión (`docs`, `gerencia`, `clientes`, `organizadores`, `segno`, `README.md`). Cada integrante revisó la parte que subió y la explica en la sustentación según su rol.

- El desarrollador subió el código base a la rama `main`. Cada cambio posterior se hizo en una rama propia y se propuso con un **Pull Request** desde la cuenta de GitHub de quien lo hizo.
- **Control de calidad** (Said) revisó cada Pull Request de código, probó los casos de la sección 7 y lo aprobó; el **administrador del proyecto** (Ángel) lo integró a `main`. Los cambios de Said y Ángel los revisó el desarrollador.
- Antes de integrar cambios de código se corrió `python manage.py test tests` (23 pruebas automáticas).
- Las reglas del negocio y los campos compartidos (`evento_id`, `cliente_id`, `venta_id`) se acordaron primero en el modelo de datos, para que los módulos encajaran.
- Los [commits](../../commits/main) y los [Pull Requests](../../pulls?q=is%3Apr) son la evidencia del aporte de cada integrante.

---

## 10. Estructura del proyecto

```
docs/                BPMN, modelo de datos, gestión del equipo y capturas
ticketdrams/         código de la aplicación (Django)
├── instalar.bat     instala y abre la aplicación con doble clic
├── config/          settings (reglas del negocio, cuenta recaudadora, correo) y urls
├── core/            MongoDB, roles, libro de transacciones, imágenes, correos, seed
├── eventos/         eventos, localidades, aforo y precios
├── ventas/          TPS: venta, pagos, transferencias, reembolsos, check-in
├── tienda/          tienda online para clientes
├── clientes/        CRM, cuentas de cliente, soporte
├── organizadores/   administración y portal de organizadores
├── gerencia/        MIS (mis.py) y DSS (dss.py)
├── templates/       pantallas (HTML) y correos
├── static/          estilos, JS y librerías locales (Chart.js, iconos, Inter)
├── segno/           librería de QR incluida (licencia BSD)
├── tests/           pruebas automáticas del flujo
└── docs/            plan y resultados de pruebas (pruebas.md)
```

---

## 11. Capturas

| | |
|---|---|
| ![Evento](docs/capturas/02_evento.png) Mapa del recinto y elección de asientos | ![Pago](docs/capturas/03_pago.png) Pago seguro con tarjeta o transferencia |
| ![Excepción](docs/capturas/04_excepcion_fondos.png) **Excepción:** pago rechazado, sin cobro | ![Tickets](docs/capturas/05_tickets_qr.png) Tickets confirmados con QR |
| ![MIS](docs/capturas/06_panel_mis.png) **MIS:** panel gerencial | ![DSS](docs/capturas/07_dss_precios.png) **DSS:** estrategia de precios |
| ![Transferencias](docs/capturas/08_transferencias.png) Verificación de transferencias | ![Libro](docs/capturas/09_transacciones.png) Libro de transacciones (trazabilidad) |
| ![Correo](docs/capturas/10_correo_tickets.png) Correo con los tickets QR | ![Organizadores](docs/capturas/11_organizadores.png) Administración de organizadores |
| ![Login](docs/capturas/12_login_interno.png) Ingreso de administración | ![Portal](docs/capturas/13_portal_organizador.png) Portal del organizador |
| ![Acceso](docs/capturas/14_control_acceso.png) Control de acceso: resultado al centro | |
