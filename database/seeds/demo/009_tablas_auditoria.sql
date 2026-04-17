-- ELIMINAR TRIGGERS Y FUNCIONES PREVIAS SI EXISTEN
drop trigger if exists disparador_registrar_cambio_estado on pedidos;
drop trigger if exists disparador_registrar_acceso on usuarios;
drop trigger if exists disparador_registrar_cambio_producto on productos;

drop function if exists registrar_cambio_estado_pedido();
drop function if exists registrar_acceso_usuario();
drop function if exists registrar_cambio_producto();
drop function if exists obtener_uid_actual_seguro();

-- En entornos sin auth.uid() (por ejemplo PostgreSQL local), retorna null.
create or replace function obtener_uid_actual_seguro()
returns uuid as $$
declare
    uid_actual uuid;
begin
    begin
        execute 'select auth.uid()' into uid_actual;
    exception
        when undefined_function then
            uid_actual := null;
    end;

    return uid_actual;
end;
$$ language plpgsql stable;

--------------------------------------------------
-- LOG DE CAMBIOS DE ESTADO (TRIGGER)
--------------------------------------------------
create or replace function registrar_cambio_estado_pedido()
returns trigger as $$
declare
    uid_actual uuid;
begin
    uid_actual := obtener_uid_actual_seguro();

    if old.id_estado != new.id_estado then
        insert into eventos_pedido (
            id_pedido,
            estado_anterior,
            estado_nuevo,
            id_usuario,
            rol_usuario,
            detalles,
            creado_en
        ) values (
            new.id,
            (select nombre from estados_pedido where id = old.id_estado),
            (select nombre from estados_pedido where id = new.id_estado),
            uid_actual,
            (select roles.nombre from usuarios join roles on usuarios.id_rol = roles.id where usuarios.id = uid_actual),
            jsonb_build_object(
                'timestamp_anterior', old.actualizado_en,
                'timestamp_nuevo', new.actualizado_en,
                'numero_mesa', (select numero from mesas where id = new.id_mesa)
            ),
            now()
        );
    end if;
    return new;
end;
$$ language plpgsql;

create trigger disparador_registrar_cambio_estado
after update of id_estado on pedidos
for each row
execute function registrar_cambio_estado_pedido();

--------------------------------------------------
-- LOG DE ACCESO A USUARIOS
--------------------------------------------------
create or replace function registrar_acceso_usuario()
returns trigger as $$
begin
    if new.ultimo_acceso != old.ultimo_acceso then
        insert into sesiones_usuario (
            id_usuario,
            rol_accedido,
            inicio_sesion,
            cierre_sesion
        ) values (
            new.id,
            (select roles.nombre from roles where id = new.id_rol),
            now(),
            null
        );
    end if;
    return new;
end;
$$ language plpgsql;

create trigger disparador_registrar_acceso
after update of ultimo_acceso on usuarios
for each row
execute function registrar_acceso_usuario();

--------------------------------------------------
-- LOG DE CAMBIOS EN PRODUCTOS
--------------------------------------------------
create or replace function registrar_cambio_producto()
returns trigger as $$
declare
    uid_actual uuid;
begin
    uid_actual := obtener_uid_actual_seguro();

    insert into eventos_analitica (
        tipo_evento,
        descripcion,
        id_referencia,
        id_usuario,
        creado_en
    ) values (
        'producto_modificado',
        concat('Producto: ', coalesce(new.nombre, old.nombre)),
        new.id,
        uid_actual,
        now()
    );
    return new;
end;
$$ language plpgsql;

create trigger disparador_registrar_cambio_producto
after update on productos
for each row
execute function registrar_cambio_producto();