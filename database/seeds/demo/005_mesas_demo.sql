-- LIMPIAR DATOS PREVIOS
delete from mesas where numero between 1 and 8;

-- INSERTAR MESAS DE DEMOSTRACIÓN
insert into mesas (numero, codigo_qr, estado, capacidad, ubicacion) values
(1, 'https://qr.restaurante.com/mesa/1', 'libre', 4, 'Zona A - Ventana'),
(2, 'https://qr.restaurante.com/mesa/2', 'libre', 4, 'Zona A - Centro'),
(3, 'https://qr.restaurante.com/mesa/3', 'libre', 2, 'Zona A - Barra'),
(4, 'https://qr.restaurante.com/mesa/4', 'libre', 6, 'Zona B - Grande'),
(5, 'https://qr.restaurante.com/mesa/5', 'libre', 4, 'Zona B - Centro'),
(6, 'https://qr.restaurante.com/mesa/6', 'libre', 2, 'Zona B - Barra'),
(7, 'https://qr.restaurante.com/mesa/7', 'libre', 4, 'Zona C - Terraza'),
(8, 'https://qr.restaurante.com/mesa/8', 'libre', 4, 'Zona C - Terraza');