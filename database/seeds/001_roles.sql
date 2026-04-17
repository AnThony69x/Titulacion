-- LIMPIAR DATOS PREVIOS
delete from roles where nombre in ('admin', 'mesero', 'cocina', 'cajero', 'cliente');

-- INSERTAR ROLES
insert into roles (nombre, descripcion) values
('admin', 'Administrador del sistema - acceso total'),
('mesero', 'Mesero - gestiona pedidos de sus mesas'),
('cocina', 'Personal de cocina - prepara pedidos'),
('cajero', 'Cajero - procesa pagos'),
('cliente', 'Cliente - acceso solo a menú y estado de pedidos');