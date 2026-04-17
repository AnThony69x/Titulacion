-- LIMPIAR DATOS PREVIOS
delete from mesero_mesas where id_mesero in (
    select id from usuarios where correo in ('juan.perez@restaurante.com', 'maria.garcia@restaurante.com')
);

-- ASIGNACIÓN DE MESAS A MESEROS
insert into mesero_mesas (id_mesero, id_mesa, activo) values
-- Juan Pérez: Mesas 1, 2, 3
((select id from usuarios where correo = 'juan.perez@restaurante.com'), (select id from mesas where numero = 1), true),
((select id from usuarios where correo = 'juan.perez@restaurante.com'), (select id from mesas where numero = 2), true),
((select id from usuarios where correo = 'juan.perez@restaurante.com'), (select id from mesas where numero = 3), true),

-- María García: Mesas 4, 5, 6
((select id from usuarios where correo = 'maria.garcia@restaurante.com'), (select id from mesas where numero = 4), true),
((select id from usuarios where correo = 'maria.garcia@restaurante.com'), (select id from mesas where numero = 5), true),
((select id from usuarios where correo = 'maria.garcia@restaurante.com'), (select id from mesas where numero = 6), true);a