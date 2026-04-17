-- LIMPIAR DATOS PREVIOS
delete from usuarios where correo in (
    'admin@restaurante.com',
    'juan.perez@restaurante.com',
    'maria.garcia@restaurante.com',
    'carlos@restaurante.com',
    'ana@restaurante.com',
    'pedro@restaurante.com'
);

-- INSERTAR USUARIOS DE DEMOSTRACIÓN
insert into usuarios (nombre, correo, contraseña, id_rol, activo) values
    -- Admin
    ('Admin Sistema', 'admin@restaurante.com', '$2b$10$hashedpassword123', (select id from roles where nombre = 'admin'), true),

    -- Meseros
    ('Juan Pérez', 'juan.perez@restaurante.com', '$2b$10$hashedpassword456', (select id from roles where nombre = 'mesero'), true),
    ('María García', 'maria.garcia@restaurante.com', '$2b$10$hashedpassword789', (select id from roles where nombre = 'mesero'), true),

    -- Cocina
    ('Carlos Rodríguez', 'carlos@restaurante.com', '$2b$10$hashedpassword101', (select id from roles where nombre = 'cocina'), true),
    ('Ana Martínez', 'ana@restaurante.com', '$2b$10$hashedpassword102', (select id from roles where nombre = 'cocina'), true),

    -- Cajero
    ('Pedro López', 'pedro@restaurante.com', '$2b$10$hashedpassword103', (select id from roles where nombre = 'cajero'), true);