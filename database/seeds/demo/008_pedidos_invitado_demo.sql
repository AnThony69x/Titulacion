-- LIMPIAR DATOS PREVIOS
delete from pedidos
where token_seguimiento_cliente in (
    'QRM1-INVITADO-0001',
    'QRM4-INVITADO-0002'
);

-- INSERTAR PEDIDOS DEMO DE CLIENTE INVITADO (QR)
insert into pedidos (
    id_mesa,
    id_mesero_asignado,
    id_estado,
    total,
    notas_especiales,
    nombre_cliente_invitado,
    telefono_cliente_invitado,
    identificacion_cliente_invitado,
    token_seguimiento_cliente,
    creado_desde_qr,
    enviado_en
) values
(
    (select id from mesas where numero = 1),
    (select id from usuarios where correo = 'juan.perez@restaurante.com'),
    (select id from estados_pedido where nombre = 'pendiente'),
    12.00,
    'Pedido QR invitado mesa 1',
    'Carlos Ruiz',
    '0991112233',
    '1723456789',
    'QRM1-INVITADO-0001',
    true,
    now()
),
(
    (select id from mesas where numero = 4),
    (select id from usuarios where correo = 'maria.garcia@restaurante.com'),
    (select id from estados_pedido where nombre = 'pendiente'),
    19.50,
    'Pedido QR invitado mesa 4',
    'Lucia Mora',
    '0987654321',
    '1755512345',
    'QRM4-INVITADO-0002',
    true,
    now()
);

-- DETALLE DEMO DE PEDIDOS INVITADO
insert into detalle_pedido (id_pedido, id_producto, cantidad, precio, observacion, estado) values
(
    (select id from pedidos where token_seguimiento_cliente = 'QRM1-INVITADO-0001'),
    (select id from productos where nombre = 'Coca Cola'),
    1,
    3.50,
    'Sin hielo',
    'pendiente'
),
(
    (select id from pedidos where token_seguimiento_cliente = 'QRM1-INVITADO-0001'),
    (select id from productos where nombre = 'Agua Natural'),
    1,
    2.00,
    'Sin gas',
    'pendiente'
),
(
    (select id from pedidos where token_seguimiento_cliente = 'QRM1-INVITADO-0001'),
    (select id from productos where nombre = 'Fresas con Crema'),
    1,
    6.50,
    null,
    'pendiente'
),
(
    (select id from pedidos where token_seguimiento_cliente = 'QRM4-INVITADO-0002'),
    (select id from productos where nombre = 'Pechuga de Pollo Grillada'),
    1,
    15.00,
    'Sin cebolla',
    'pendiente'
),
(
    (select id from pedidos where token_seguimiento_cliente = 'QRM4-INVITADO-0002'),
    (select id from productos where nombre = 'Jugo de Naranja'),
    1,
    4.50,
    'Sin azucar',
    'pendiente'
);
