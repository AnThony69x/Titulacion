# Base de Datos - Sistema de Pedidos por QR

Diseno profesional, escalable y listo para produccion + tesis.
Todas las variables y nombres se mantienen en espanol, alineados con los archivos SQL del proyecto.

## 1) Estructura real del repositorio

Esta es la estructura actual del proyecto:

~~~text
database/
├── docs/
│   ├── DiagramaDataBase.png
│   ├── EsquemaDataBase.png
│   └── RestaurantePedidosQR.puml
├── migration/
│   ├── 001_crear_tablas.sql
│   ├── 002_relaciones.sql
│   ├── 003_politicas_rls.sql
│   └── 004_registro_cliente_invitado.sql
└── seeds/
    ├── 001_roles.sql
    ├── 002_estado_pedido.sql
    ├── 003_categorias.sql
    └── demo/
        ├── 004_usuarios_demo.sql
        ├── 005_mesas_demo.sql
        ├── 006_productos_demo.sql
        ├── 007_asignaciones_demo.sql
      ├── 008_tablas_auditoria.sql
      └── 009_pedidos_invitado_demo.sql
~~~

Nota importante:
- El archivo 008_tablas_auditoria.sql contiene funciones y triggers (objetos de esquema), pero hoy esta ubicado en seeds/demo.
- En este README se respeta su ubicacion actual y se documenta el orden correcto para ejecutarlo.

Esquema visual creado:
- Ya esta creado el esquema de la base de datos en la imagen docs/EsquemaDataBase.png.
- Fuente editable del esquema (actualizado con pedidos de invitado): docs/RestaurantePedidosQR.puml.

![Esquema de la base de datos](docs/EsquemaDataBase.png)

## 2) Que construye esta base de datos

- 13 tablas relacionales para operacion, seguridad, auditoria y analitica.
- Claves primarias UUID en todas las tablas.
- Relaciones con llaves foraneas y reglas ON DELETE segun criticidad.
- Restricciones de unicidad para evitar duplicados en campos sensibles.
- 15 indices para mejorar rendimiento de consultas frecuentes.
- Politicas RLS para control de acceso por rol.
- Triggers de auditoria para trazabilidad operativa.

## 3) Requisitos previos

- PostgreSQL 12 o superior.
- Extension uuid-ossp habilitada (ya incluida en 001_crear_tablas.sql).
- Entorno de autenticacion compatible con auth.uid() para RLS (por ejemplo Supabase).

Advertencia de seguridad:
- Si auth.uid() no esta disponible en tu entorno, las politicas RLS no funcionaran como se espera.

## 4) Instalacion paso a paso

### Paso 1: crear tablas base

Ejecuta:

~~~bash
psql -U <usuario> -d <base_datos> -f database/migration/001_crear_tablas.sql
~~~

### Paso 2: aplicar relaciones e indices

Ejecuta:

~~~bash
psql -U <usuario> -d <base_datos> -f database/migration/002_relaciones.sql
~~~

### Paso 3: habilitar registro de cliente invitado por QR

Ejecuta:

~~~bash
psql -U <usuario> -d <base_datos> -f database/migration/004_registro_cliente_invitado.sql
~~~

### Paso 4: cargar datos iniciales (en orden)

Ejecuta:

~~~bash
psql -U <usuario> -d <base_datos> -f database/seeds/001_roles.sql
psql -U <usuario> -d <base_datos> -f database/seeds/002_estado_pedido.sql
psql -U <usuario> -d <base_datos> -f database/seeds/003_categorias.sql
~~~

### Paso 5: activar seguridad RLS

Ejecuta:

~~~bash
psql -U <usuario> -d <base_datos> -f database/migration/003_politicas_rls.sql
~~~

### Paso 6: cargar datos demo y auditoria

Ejecuta (desarrollo y pruebas):

~~~bash
psql -U <usuario> -d <base_datos> -f database/seeds/demo/004_usuarios_demo.sql
psql -U <usuario> -d <base_datos> -f database/seeds/demo/005_mesas_demo.sql
psql -U <usuario> -d <base_datos> -f database/seeds/demo/006_productos_demo.sql
psql -U <usuario> -d <base_datos> -f database/seeds/demo/007_asignaciones_demo.sql
psql -U <usuario> -d <base_datos> -f database/seeds/demo/008_tablas_auditoria.sql
psql -U <usuario> -d <base_datos> -f database/seeds/demo/009_pedidos_invitado_demo.sql
~~~

### Paso 7: ejecutar consultas de prueba (test)

Ejecuta:

~~~bash
psql -U <usuario> -d <base_datos> -f database/tests/001_consultas_prueba.sql
~~~

Que valida este test:
- Presencia de las 13 tablas principales.
- Conteos base de catalogos y datos cargados.
- Duplicados en campos unicos (debe devolver 0 filas).
- Huerfanos referenciales (debe devolver 0 en cada prueba).
- Assert base obligatorio y assert demo opcional.
- Formato, coherencia y duplicados de token para pedidos de cliente invitado.

## 5) Proteccion contra duplicados y re-ejecucion segura

### Migraciones

- 001_crear_tablas.sql
  - Usa drop table if exists ... cascade en cada tabla.
  - Permite reconstruir el esquema desde cero de forma repetible.

- 002_relaciones.sql
  - Elimina FKs previas y recrea constraints.
  - Usa drop index if exists para indices.
  - Permite reaplicar relaciones sin romper ejecuciones repetidas.

- 003_politicas_rls.sql
  - Elimina politicas previas con bloque DO.
  - Elimina/recrea funciones con drop function if exists.

- 004_registro_cliente_invitado.sql
   - Agrega en pedidos los campos del cliente invitado (nombre, telefono, identificacion, token y bandera QR).
   - Crea indice unico parcial para token de seguimiento y validacion basica de nombre.

### Seeds

- 001_roles.sql: limpia por nombre antes de insertar.
- 002_estado_pedido.sql: limpia por nombre antes de insertar.
- 003_categorias.sql: limpia por nombre antes de insertar.
- 004_usuarios_demo.sql: limpia por correo antes de insertar.
- 005_mesas_demo.sql: limpia rango de mesas demo antes de insertar.
- 006_productos_demo.sql: limpia por nombre de producto antes de insertar.
- 007_asignaciones_demo.sql: limpia asignaciones previas de meseros demo.
- 009_pedidos_invitado_demo.sql: limpia por token e inserta pedidos QR con datos basicos de cliente invitado y su detalle.

### Auditoria

- 008_tablas_auditoria.sql
  - Usa drop trigger if exists.
  - Usa drop function if exists.
  - Re-crea triggers y funciones de forma idempotente.

## 6) Tablas del sistema (13)

1. roles
   - Catalogo de roles del sistema: admin, mesero, cocina, cajero, cliente.

2. usuarios
   - Usuarios internos con rol, estado activo y ultimo acceso.

3. mesas
   - Mesas fisicas con numero, estado y codigo QR.

4. mesero_mesas
   - Relacion entre meseros y mesas.
   - Proteccion anti duplicado: unique(id_mesero, id_mesa).

5. categorias
   - Categorias del menu con orden y estado activo.

6. productos
   - Productos del menu con precio, categoria y tiempo de preparacion.

7. estados_pedido
   - Flujo de estados operativos del pedido.

8. pedidos
   - Cabecera transaccional del pedido, estado actual y trazabilidad temporal.
   - Incluye datos basicos de cliente invitado por QR: nombre_cliente_invitado, telefono_cliente_invitado, identificacion_cliente_invitado, token_seguimiento_cliente y creado_desde_qr.

9. detalle_pedido
   - Lineas del pedido con cantidad, precio y observacion.

10. pagos
   - Registro de pago por pedido.
   - Proteccion 1:1: id_pedido unique.
   - Campo calculado: cambio.

11. eventos_pedido
   - Auditoria de cambios de estado del pedido.

12. sesiones_usuario
   - Registro de sesiones y duracion en minutos (campo generado).

13. eventos_analitica
   - Eventos para medicion operativa y analisis.

## 7) Integridad de datos

### Unicidad (anti duplicados)

- roles.nombre
- usuarios.correo
- mesas.numero
- mesas.codigo_qr
- mesero_mesas(id_mesero, id_mesa)
- pagos.id_pedido

### Relaciones clave (FK)

Se aplican estrategias ON DELETE segun el caso:
- cascade para entidades hijas transaccionales.
- restrict para evitar borrar catalogos referenciados.
- set null cuando se conserva historial aunque un usuario ya no exista.

### Registro de cliente invitado (QR)

Cuando el cliente escanea QR e ingresa como invitado, el pedido puede guardar:
- nombre_cliente_invitado
- telefono_cliente_invitado
- identificacion_cliente_invitado
- token_seguimiento_cliente (unico cuando existe)
- creado_desde_qr (true/false)

Esto permite registrar pedidos de clientes sin credenciales, sin afectar el acceso del personal del restaurante.

## 8) Seguridad por rol (RLS)

RLS se habilita sobre tablas operativas y de auditoria.

Resumen funcional por rol:

- cliente
  - Puede crear pedidos y consultar informacion publica operativa.

- mesero
  - Ve y actualiza pedidos de sus mesas asignadas.

- cocina
  - Ve pedidos en estados de preparacion.

- cajero
  - Gestiona pagos y cierre operativo de pedidos.

- admin
  - Acceso total de administracion.

Nota tecnica:
- La funcion obtener_rol_usuario_actual usa auth.uid() para determinar el rol del usuario en sesion.

## 9) Triggers y auditoria automatica

Archivo: database/seeds/demo/008_tablas_auditoria.sql

Incluye:

1. registrar_cambio_estado_pedido
- Trigger en pedidos al cambiar id_estado.
- Inserta en eventos_pedido estado_anterior, estado_nuevo, usuario, rol y detalles JSON.

2. registrar_acceso_usuario
- Trigger en usuarios al actualizar ultimo_acceso.
- Inserta evento de sesion en sesiones_usuario.

3. registrar_cambio_producto
- Trigger en productos al actualizar registro.
- Inserta evento analitico en eventos_analitica.

## 10) Datos de demostracion incluidos

- Roles base: 5
- Estados de pedido: 6
- Categorias: 5
- Usuarios demo: 6
- Mesas demo: 8
- Productos demo: 14
- Asignaciones mesero-mesa demo: 6
- Pedidos invitado demo: 2

## 11) Consultas utiles

### Productos mas vendidos

~~~sql
select
    p.nombre,
    count(*) as cantidad_vendida,
    sum(dp.cantidad * dp.precio) as ingresos
from productos p
join detalle_pedido dp on p.id = dp.id_producto
group by p.id, p.nombre
order by cantidad_vendida desc;
~~~

### Horarios de mayor demanda

~~~sql
select
    extract(hour from p.creado_en) as hora,
    count(*) as cantidad_pedidos
from pedidos p
group by hora
order by cantidad_pedidos desc;
~~~

### Tiempo promedio de aprobacion

~~~sql
select
    avg(extract(epoch from (aprobado_en - creado_en)) / 60) as minutos_promedio
from pedidos
where aprobado_en is not null;
~~~

### Meseros con mayor volumen

~~~sql
select
    u.nombre,
    count(p.id) as total_pedidos,
    coalesce(sum(p.total), 0) as ingresos_generados
from usuarios u
join pedidos p on u.id = p.id_mesero_asignado
group by u.id, u.nombre
order by total_pedidos desc;
~~~

## 12) Operacion y mantenimiento

### Respaldo

~~~bash
pg_dump -h <host> -U <usuario> -d <base_datos> > respaldo.sql
~~~

### Puntos de monitoreo

- Revisar eventos_pedido para trazabilidad de estados.
- Revisar sesiones_usuario para patrones de acceso.
- Validar consistencia entre pedidos cerrados y pagos.
- Revisar eventos_analitica para comportamiento del menu.

## 13) Riesgos y consideraciones

1. Dependencia de autenticacion
- RLS y triggers usan auth.uid().
- Sin proveedor compatible, la seguridad por sesion no sera valida.

2. Ubicacion de auditoria
- 008_tablas_auditoria.sql esta en seeds/demo aunque define objetos de esquema.
- Se mantiene asi en este proyecto, pero requiere disciplina de orden de ejecucion.

3. Datos demo
- Correos, hashes y URLs QR son de ejemplo.
- No usar credenciales demo en produccion.

## 14) Resumen final

- 13 tablas relacionadas para operacion completa.
- Registro de cliente invitado por QR integrado en pedidos.
- Seguridad con RLS por rol.
- Auditoria automatica por triggers.
- Datos de prueba listos para desarrollo.
- Proteccion contra duplicados y ejecucion repetible en migraciones y semillas.
- Listo para tesis y evolucion a entorno productivo.
