-- EXTENSIONES
create extension if not exists "uuid-ossp";

--------------------------------------------------
-- ROLES
--------------------------------------------------
drop table if exists roles cascade;
create table roles (
    id uuid primary key default uuid_generate_v4(),
    nombre varchar(50) not null unique,
    descripcion text,
    permisos jsonb default '{}'::jsonb
);

--------------------------------------------------
-- USUARIOS (MESERO, COCINA, CAJERO, ADMINISTRADOR)
--------------------------------------------------
drop table if exists usuarios cascade;
create table usuarios (
    id uuid primary key default uuid_generate_v4(),
    nombre varchar(100) not null,
    correo varchar(100) unique not null,
    contraseña text not null,
    id_rol uuid not null,
    activo boolean default true,
    ultimo_acceso timestamp,
    creado_en timestamp default now(),
    actualizado_en timestamp default now()
);

--------------------------------------------------
-- MESAS
--------------------------------------------------
drop table if exists mesas cascade;
create table mesas (
    id uuid primary key default uuid_generate_v4(),
    numero int not null unique,
    codigo_qr text unique not null,
    estado varchar(20) not null default 'libre' check (estado in ('libre', 'ocupada', 'reservada', 'en_limpieza')),
    capacidad int default 4,
    ubicacion varchar(100),
    creado_en timestamp default now(),
    actualizado_en timestamp default now()
);

--------------------------------------------------
-- ASIGNACIÓN DE MESAS A MESEROS
--------------------------------------------------
drop table if exists mesero_mesas cascade;
create table mesero_mesas (
    id uuid primary key default uuid_generate_v4(),
    id_mesero uuid not null,
    id_mesa uuid not null,
    asignado_en timestamp default now(),
    desasignado_en timestamp,
    activo boolean default true,
    unique(id_mesero, id_mesa)
);

--------------------------------------------------
-- CATEGORIAS
--------------------------------------------------
drop table if exists categorias cascade;
create table categorias (
    id uuid primary key default uuid_generate_v4(),
    nombre varchar(100) not null unique,
    descripcion text,
    url_imagen text,
    orden int default 0,
    activo boolean default true,
    creado_en timestamp default now(),
    actualizado_en timestamp default now()
);

--------------------------------------------------
-- PRODUCTOS
--------------------------------------------------
drop table if exists productos cascade;
create table productos (
    id uuid primary key default uuid_generate_v4(),
    nombre varchar(150) not null,
    descripcion text,
    precio numeric(10,2) not null,
    id_categoria uuid not null,
    url_imagen text,
    disponible boolean default true,
    minutos_preparacion int,
    creado_en timestamp default now(),
    actualizado_en timestamp default now(),
    unique(id_categoria, nombre)
);

--------------------------------------------------
-- ESTADOS PEDIDO
--------------------------------------------------
drop table if exists estados_pedido cascade;
create table estados_pedido (
    id uuid primary key default uuid_generate_v4(),
    nombre varchar(50) not null unique,
    descripcion text,
    orden int
);

--------------------------------------------------
-- PEDIDOS (CABECERA)
--------------------------------------------------
drop table if exists pedidos cascade;
create table pedidos (
    id uuid primary key default uuid_generate_v4(),
    id_mesa uuid not null,
    id_mesero_asignado uuid,
    id_usuario_aprobó uuid,
    id_usuario_cobró uuid,
    id_estado uuid not null,
    total numeric(10,2) default 0,
    notas_especiales text,
    creado_en timestamp default now(),
    enviado_en timestamp,
    aprobado_en timestamp,
    entregado_en timestamp,
    cerrado_en timestamp,
    actualizado_en timestamp default now()
);

--------------------------------------------------
-- DETALLE DEL PEDIDO
--------------------------------------------------
drop table if exists detalle_pedido cascade;
create table detalle_pedido (
    id uuid primary key default uuid_generate_v4(),
    id_pedido uuid not null,
    id_producto uuid not null,
    cantidad int not null check (cantidad > 0),
    precio numeric(10,2) not null check (precio >= 0),
    observacion text,
    estado varchar(30) not null default 'pendiente' check (estado in ('pendiente', 'aprobado', 'en_preparacion', 'listo', 'entregado', 'cancelado'))
);

--------------------------------------------------
-- PAGOS
--------------------------------------------------
drop table if exists pagos cascade;
create table pagos (
    id uuid primary key default uuid_generate_v4(),
    id_pedido uuid not null unique,
    id_cajero uuid not null,
    metodo_pago varchar(50) not null,
    total_cuenta numeric(10,2) not null,
    monto_recibido numeric(10,2) not null,
    cambio numeric(10,2) generated always as (monto_recibido - total_cuenta) stored,
    propina numeric(10,2) default 0,
    estado_pago varchar(20) default 'pagado',
    pagado_en timestamp default now()
);

--------------------------------------------------
-- AUDITORÍA DE CAMBIOS DE ESTADO
--------------------------------------------------
drop table if exists eventos_pedido cascade;
create table eventos_pedido (
    id uuid primary key default uuid_generate_v4(),
    id_pedido uuid not null,
    estado_anterior varchar(50),
    estado_nuevo varchar(50) not null,
    id_usuario uuid,
    rol_usuario varchar(50),
    detalles jsonb,
    creado_en timestamp default now()
);

--------------------------------------------------
-- SESIONES DE USUARIO
--------------------------------------------------
drop table if exists sesiones_usuario cascade;
create table sesiones_usuario (
    id uuid primary key default uuid_generate_v4(),
    id_usuario uuid not null,
    rol_accedido varchar(50),
    inicio_sesion timestamp default now(),
    cierre_sesion timestamp,
    duracion_minutos int generated always as (extract(epoch from (cierre_sesion - inicio_sesion))/60) stored
);

--------------------------------------------------
-- ANALÍTICA (EVENTOS)
--------------------------------------------------
drop table if exists eventos_analitica cascade;
create table eventos_analitica (
    id uuid primary key default uuid_generate_v4(),
    tipo_evento varchar(50),
    descripcion text,
    id_referencia uuid,
    id_usuario uuid,
    creado_en timestamp default now()
);