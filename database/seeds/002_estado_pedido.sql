-- LIMPIAR DATOS PREVIOS
delete from estados_pedido where nombre in ('pendiente', 'aprobado', 'en_preparacion', 'listo', 'entregado', 'cerrado');

-- INSERTAR ESTADOS
insert into estados_pedido (nombre, descripcion, orden) values
('pendiente', 'Pedido creado, esperando aprobación del mesero', 1),
('aprobado', 'Mesero aprobó el pedido, enviado a cocina', 2),
('en_preparacion', 'Cocina está preparando el pedido', 3),
('listo', 'Pedido listo para entregar', 4),
('entregado', 'Mesero entregó el pedido al cliente', 5),
('cerrado', 'Pedido pagado y completado', 6);