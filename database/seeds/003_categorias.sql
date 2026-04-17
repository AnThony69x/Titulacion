-- LIMPIAR DATOS PREVIOS
delete from categorias where nombre in ('Bebidas', 'Platos Fuertes', 'Postres', 'Entradas', 'Bebidas Alcohólicas');

-- INSERTAR CATEGORÍAS
insert into categorias (nombre, descripcion, orden, activo) values
('Bebidas', 'Bebidas variadas del restaurante', 1, true),
('Platos Fuertes', 'Platos principales del menú', 2, true),
('Postres', 'Postres y dulces', 3, true),
('Entradas', 'Entradas y aperitivos', 4, true),
('Bebidas Alcohólicas', 'Bebidas con alcohol', 5, true);