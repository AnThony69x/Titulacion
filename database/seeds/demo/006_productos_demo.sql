-- LIMPIAR DATOS PREVIOS
delete from productos where nombre in (
    'Coca Cola', 'Agua Natural', 'Jugo de Naranja', 'Cerveza Corona',
    'Tabla de Quesos', 'Tabla de Embutidos', 'Alitas de Pollo BBQ',
    'Bistec con Papas', 'Pechuga de Pollo Grillada', 'Salmón a la Mantequilla',
    'Pasta Carbonara', 'Tiramisú', 'Chocolate Caliente', 'Fresas con Crema'
);

-- BEBIDAS
insert into productos (nombre, descripcion, precio, id_categoria, url_imagen, disponible, minutos_preparacion) values
('Coca Cola', 'Refresco carbonatado', 3.50, (select id from categorias where nombre = 'Bebidas'), '/imagenes/coca-cola.jpg', true, 1),
('Agua Natural', 'Agua purificada', 2.00, (select id from categorias where nombre = 'Bebidas'), '/imagenes/agua.jpg', true, 1),
('Jugo de Naranja', 'Jugo natural exprimido', 4.50, (select id from categorias where nombre = 'Bebidas'), '/imagenes/jugo-naranja.jpg', true, 3),
('Cerveza Corona', 'Cerveza importada', 5.50, (select id from categorias where nombre = 'Bebidas Alcohólicas'), '/imagenes/corona.jpg', true, 1);

-- ENTRADAS
insert into productos (nombre, descripcion, precio, id_categoria, url_imagen, disponible, minutos_preparacion) values
('Tabla de Quesos', 'Variedad de quesos gourmet', 12.00, (select id from categorias where nombre = 'Entradas'), '/imagenes/tabla-quesos.jpg', true, 5),
('Tabla de Embutidos', 'Jamón serrano y otros embutidos', 14.00, (select id from categorias where nombre = 'Entradas'), '/imagenes/tabla-embutidos.jpg', true, 3),
('Alitas de Pollo BBQ', 'Alitas crujientes con salsa BBQ', 9.50, (select id from categorias where nombre = 'Entradas'), '/imagenes/alitas.jpg', true, 8);

-- PLATOS FUERTES
insert into productos (nombre, descripcion, precio, id_categoria, url_imagen, disponible, minutos_preparacion) values
('Bistec con Papas', 'Carne de res con papas fritas', 18.50, (select id from categorias where nombre = 'Platos Fuertes'), '/imagenes/bistec.jpg', true, 15),
('Pechuga de Pollo Grillada', 'Pechuga a la parrilla con verduras', 15.00, (select id from categorias where nombre = 'Platos Fuertes'), '/imagenes/pechuga.jpg', true, 12),
('Salmón a la Mantequilla', 'Salmón fresco con salsa de mantequilla', 20.00, (select id from categorias where nombre = 'Platos Fuertes'), '/imagenes/salmon.jpg', true, 14),
('Pasta Carbonara', 'Pasta italiana tradicional', 12.50, (select id from categorias where nombre = 'Platos Fuertes'), '/imagenes/carbonara.jpg', true, 10);

-- POSTRES
insert into productos (nombre, descripcion, precio, id_categoria, url_imagen, disponible, minutos_preparacion) values
('Tiramisú', 'Postre italiano clásico', 7.50, (select id from categorias where nombre = 'Postres'), '/imagenes/tiramisu.jpg', true, 2),
('Chocolate Caliente', 'Bebida chocolatada caliente', 4.00, (select id from categorias where nombre = 'Postres'), '/imagenes/chocolate.jpg', true, 5),
('Fresas con Crema', 'Fresas frescas con crema batida', 6.50, (select id from categorias where nombre = 'Postres'), '/imagenes/fresas.jpg', true, 3);