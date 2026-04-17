-- ELIMINAR RESTRICCIONES PREVIAS SI EXISTEN
-- Se hace por nombre explicito para asegurar idempotencia en re-ejecuciones.
alter table if exists usuarios drop constraint if exists fk_usuario_rol;
alter table if exists mesero_mesas drop constraint if exists fk_mesero_usuario;
alter table if exists mesero_mesas drop constraint if exists fk_mesero_mesa;
alter table if exists productos drop constraint if exists fk_producto_categoria;
alter table if exists pedidos drop constraint if exists fk_pedido_mesa;
alter table if exists pedidos drop constraint if exists fk_pedido_mesero_asignado;
alter table if exists pedidos drop constraint if exists fk_pedido_usuario_aprobó;
alter table if exists pedidos drop constraint if exists fk_pedido_usuario_cobró;
alter table if exists pedidos drop constraint if exists fk_pedido_estado;
alter table if exists detalle_pedido drop constraint if exists fk_detalle_pedido;
alter table if exists detalle_pedido drop constraint if exists fk_detalle_producto;
alter table if exists pagos drop constraint if exists fk_pago_pedido;
alter table if exists pagos drop constraint if exists fk_pago_cajero;
alter table if exists eventos_pedido drop constraint if exists fk_evento_pedido;
alter table if exists eventos_pedido drop constraint if exists fk_evento_usuario;
alter table if exists sesiones_usuario drop constraint if exists fk_sesion_usuario;
alter table if exists eventos_analitica drop constraint if exists fk_evento_usuario_analitica;

-- ELIMINAR ÍNDICES PREVIOS SI EXISTEN
drop index if exists idx_usuarios_id_rol;
drop index if exists idx_usuarios_correo;
drop index if exists idx_pedidos_id_mesa;
drop index if exists idx_pedidos_id_estado;
drop index if exists idx_pedidos_creado_en;
drop index if exists idx_detalle_pedido_id_pedido;
drop index if exists idx_detalle_pedido_id_producto;
drop index if exists idx_productos_id_categoria;
drop index if exists idx_mesero_mesas_id_mesero;
drop index if exists idx_mesero_mesas_id_mesa;
drop index if exists idx_pagos_id_pedido;
drop index if exists idx_sesiones_usuario_id_usuario;
drop index if exists idx_eventos_analitica_creado_en;

--------------------------------------------------
-- USUARIOS → ROLES
--------------------------------------------------
alter table usuarios
add constraint fk_usuario_rol
foreign key (id_rol) references roles(id) on delete restrict;

--------------------------------------------------
-- MESERO_MESAS → USUARIOS (MESERO)
--------------------------------------------------
alter table mesero_mesas
add constraint fk_mesero_usuario
foreign key (id_mesero) references usuarios(id) on delete cascade;

--------------------------------------------------
-- MESERO_MESAS → MESAS
--------------------------------------------------
alter table mesero_mesas
add constraint fk_mesero_mesa
foreign key (id_mesa) references mesas(id) on delete cascade;

--------------------------------------------------
-- PRODUCTOS → CATEGORIAS
--------------------------------------------------
alter table productos
add constraint fk_producto_categoria
foreign key (id_categoria) references categorias(id) on delete restrict;

--------------------------------------------------
-- PEDIDOS → MESAS
--------------------------------------------------
alter table pedidos
add constraint fk_pedido_mesa
foreign key (id_mesa) references mesas(id) on delete cascade;

--------------------------------------------------
-- PEDIDOS → MESERO ASIGNADO
--------------------------------------------------
alter table pedidos
add constraint fk_pedido_mesero_asignado
foreign key (id_mesero_asignado) references usuarios(id) on delete set null;

--------------------------------------------------
-- PEDIDOS → USUARIO QUE APROBÓ
--------------------------------------------------
alter table pedidos
add constraint fk_pedido_usuario_aprobó
foreign key (id_usuario_aprobó) references usuarios(id) on delete set null;

--------------------------------------------------
-- PEDIDOS → USUARIO QUE COBRÓ
--------------------------------------------------
alter table pedidos
add constraint fk_pedido_usuario_cobró
foreign key (id_usuario_cobró) references usuarios(id) on delete set null;

--------------------------------------------------
-- PEDIDOS → ESTADO
--------------------------------------------------
alter table pedidos
add constraint fk_pedido_estado
foreign key (id_estado) references estados_pedido(id) on delete restrict;

--------------------------------------------------
-- DETALLE → PEDIDO
--------------------------------------------------
alter table detalle_pedido
add constraint fk_detalle_pedido
foreign key (id_pedido) references pedidos(id) on delete cascade;

--------------------------------------------------
-- DETALLE → PRODUCTO
--------------------------------------------------
alter table detalle_pedido
add constraint fk_detalle_producto
foreign key (id_producto) references productos(id) on delete restrict;

--------------------------------------------------
-- PAGOS → PEDIDO
--------------------------------------------------
alter table pagos
add constraint fk_pago_pedido
foreign key (id_pedido) references pedidos(id) on delete cascade;

--------------------------------------------------
-- PAGOS → CAJERO
--------------------------------------------------
alter table pagos
add constraint fk_pago_cajero
foreign key (id_cajero) references usuarios(id) on delete restrict;

--------------------------------------------------
-- EVENTOS_PEDIDO → PEDIDO
--------------------------------------------------
alter table eventos_pedido
add constraint fk_evento_pedido
foreign key (id_pedido) references pedidos(id) on delete cascade;

--------------------------------------------------
-- EVENTOS_PEDIDO → USUARIO
--------------------------------------------------
alter table eventos_pedido
add constraint fk_evento_usuario
foreign key (id_usuario) references usuarios(id) on delete set null;

--------------------------------------------------
-- SESIONES → USUARIO
--------------------------------------------------
alter table sesiones_usuario
add constraint fk_sesion_usuario
foreign key (id_usuario) references usuarios(id) on delete cascade;

--------------------------------------------------
-- ANALÍTICA → USUARIO
--------------------------------------------------
alter table eventos_analitica
add constraint fk_evento_usuario_analitica
foreign key (id_usuario) references usuarios(id) on delete set null;

--------------------------------------------------
-- ÍNDICES PARA OPTIMIZACIÓN
--------------------------------------------------
create index idx_usuarios_id_rol on usuarios(id_rol);
create index idx_usuarios_correo on usuarios(correo);
create index idx_pedidos_id_mesa on pedidos(id_mesa);
create index idx_pedidos_id_estado on pedidos(id_estado);
create index idx_pedidos_creado_en on pedidos(creado_en);
create index idx_detalle_pedido_id_pedido on detalle_pedido(id_pedido);
create index idx_detalle_pedido_id_producto on detalle_pedido(id_producto);
create index idx_productos_id_categoria on productos(id_categoria);
create index idx_mesero_mesas_id_mesero on mesero_mesas(id_mesero);
create index idx_mesero_mesas_id_mesa on mesero_mesas(id_mesa);
create index idx_pagos_id_pedido on pagos(id_pedido);
create index idx_sesiones_usuario_id_usuario on sesiones_usuario(id_usuario);
create index idx_eventos_analitica_creado_en on eventos_analitica(creado_en);

--------------------------------------------------
-- TRIGGERS PARA actualizacion de timestamp
--------------------------------------------------
drop trigger if exists trg_actualizar_timestamp_usuarios on usuarios;
drop trigger if exists trg_actualizar_timestamp_mesas on mesas;
drop trigger if exists trg_actualizar_timestamp_categorias on categorias;
drop trigger if exists trg_actualizar_timestamp_productos on productos;
drop trigger if exists trg_actualizar_timestamp_pedidos on pedidos;

drop function if exists actualizar_timestamp_generico();

create or replace function actualizar_timestamp_generico()
returns trigger as $$
begin
	new.actualizado_en := now();
	return new;
end;
$$ language plpgsql;

create trigger trg_actualizar_timestamp_usuarios
before update on usuarios
for each row
execute function actualizar_timestamp_generico();

create trigger trg_actualizar_timestamp_mesas
before update on mesas
for each row
execute function actualizar_timestamp_generico();

create trigger trg_actualizar_timestamp_categorias
before update on categorias
for each row
execute function actualizar_timestamp_generico();

create trigger trg_actualizar_timestamp_productos
before update on productos
for each row
execute function actualizar_timestamp_generico();

create trigger trg_actualizar_timestamp_pedidos
before update on pedidos
for each row
execute function actualizar_timestamp_generico();