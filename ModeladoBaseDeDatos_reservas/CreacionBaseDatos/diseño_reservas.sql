-- tabla de proveedores
CREATE TABLE proveedores (
    id_proveedor SERIAL PRIMARY KEY,
    nombre_empresa VARCHAR(100) NOT NULL,
    telefono VARCHAR(20),
    email VARCHAR(100)
);

-- tabla de clientes
CREATE TABLE clientes (
    id_cliente SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    telefono VARCHAR(20),
    puntos_fidelidad INTEGER DEFAULT 0
);

-- tabla de productos
CREATE TABLE productos (
    id_producto SERIAL PRIMARY KEY,
    titulo VARCHAR(150) NOT NULL,
    tipo VARCHAR(50),
    precio_unitario DECIMAL(10, 2) NOT NULL,
    stock INTEGER DEFAULT 0,
    id_proveedor INTEGER ON DELETE RESTRICT,
    FOREIGN KEY (id_proveedor) REFERENCES proveedores(id_proveedor)
);

-- tabla de reservas
CREATE TABLE reservas (
    id_reserva SERIAL PRIMARY KEY,
    id_cliente INTEGER ON DELETE RESTRICT,
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente),
    fecha_reserva TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_recogida TIMESTAMP,
    estado VARCHAR(50) DEFAULT 'Pendiente'
);

-- tabla de detalles de reserva
CREATE TABLE detalle_reserva (
    id_reserva INTEGER ON DELETE CASCADE,
    FOREIGN KEY (id_reserva) REFERENCES reservas(id_reserva),
    id_producto INTEGER ON DELETE RESTRICT,
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto),
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    subtotal DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (id_reserva, id_producto)
);

-- meter proveedores
INSERT INTO proveedores (nombre_empresa, telefono, email) VALUES ('Panini Cómics', '912344556', 'pedidos@panini.es'); -- ID 1
INSERT INTO proveedores (nombre_empresa, telefono, email) VALUES ('Asmodee Games', '934556677', 'ventas@asmodee.com'); -- ID 2
INSERT INTO proveedores (nombre_empresa, telefono, email) VALUES ('ECC Ediciones', '910002233', 'contacto@ecc.es');   -- ID 3
INSERT INTO proveedores (nombre_empresa, telefono, email) VALUES ('Devir Iberia', '932221100', 'info@devir.es');     -- ID 4

-- meter datos de clientes
INSERT INTO clientes (nombre, email, puntos_fidelidad) VALUES ('Frodo Bolsón', 'frodo@shire.com', 120);    -- ID 1
INSERT INTO clientes (nombre, email, puntos_fidelidad) VALUES ('Sam Gamyi', 'sam@jardin.com', 50);        -- ID 2
INSERT INTO clientes (nombre, email, puntos_fidelidad) VALUES ('Arwen Undómiel', 'arwen@rivendel.org', 300); -- ID 3
INSERT INTO clientes (nombre, email, puntos_fidelidad) VALUES ('Gandalf Grey', 'istari@maiar.com', 999);    -- ID 4

-- meter diferentes productos
INSERT INTO productos (titulo, tipo, precio_unitario, stock, id_proveedor) VALUES ('Spider-Man: Blue', 'Cómic', 22.00, 5, 1);    -- ID 1
INSERT INTO productos (titulo, tipo, precio_unitario, stock, id_proveedor) VALUES ('Catan', 'Juego de Mesa', 45.00, 2, 4);       -- ID 2
INSERT INTO productos (titulo, tipo, precio_unitario, stock, id_proveedor) VALUES ('Batman: Año Uno', 'Cómic', 18.00, 10, 3);    -- ID 3
INSERT INTO productos (titulo, tipo, precio_unitario, stock, id_proveedor) VALUES ('Dixit', 'Juego de Mesa', 30.00, 0, 2);       -- ID 4
INSERT INTO productos (titulo, tipo, precio_unitario, stock, id_proveedor) VALUES ('The Witcher', 'Novela', 20.00, 15, 1);       -- ID 5
INSERT INTO productos (titulo, tipo, precio_unitario, stock, id_proveedor) VALUES ('Watchmen', 'Cómic', 40.00, 4, 3);            -- ID 6
INSERT INTO productos (titulo, tipo, precio_unitario, stock, id_proveedor) VALUES ('Carcassonne', 'Juego de Mesa', 35.00, 6, 4); -- ID 7
INSERT INTO productos (titulo, tipo, precio_unitario, stock, id_proveedor) VALUES ('Dune', 'Novela', 25.00, 8, 1);               -- ID 8

-- meter reservas
INSERT INTO reservas (id_cliente, estado) VALUES (1, 'Recogido'); -- ID 1
INSERT INTO reservas (id_cliente, estado) VALUES (2, 'Pendiente'); -- ID 2
INSERT INTO reservas (id_cliente, estado) VALUES (3, 'Pendiente'); -- ID 3
INSERT INTO reservas (id_cliente, estado) VALUES (4, 'Recogido');  -- ID 4
INSERT INTO reservas (id_cliente, estado) VALUES (1, 'Pendiente'); -- ID 5
INSERT INTO reservas (id_cliente, estado) VALUES (3, 'Cancelado'); -- ID 6

-- AHORA DETALLES DE RESERVA

-- Reserva 1 (Frodo): Compró Spiderman
INSERT INTO detalle_reserva (id_reserva, id_producto, cantidad, subtotal) VALUES (1, 1, 1, 22.00);

-- Reserva 2 (Sam): Reservó Catan
INSERT INTO detalle_reserva (id_reserva, id_producto, cantidad, subtotal) VALUES (2, 2, 1, 45.00);

-- Reserva 3 (Arwen): Reservó Batman y Watchmen
INSERT INTO detalle_reserva (id_reserva, id_producto, cantidad, subtotal) VALUES (3, 3, 2, 36.00);
INSERT INTO detalle_reserva (id_reserva, id_producto, cantidad, subtotal) VALUES (3, 6, 1, 40.00);

-- Reserva 4 (Gandalf): Compró el juego Dixit y la novela Dune
INSERT INTO detalle_reserva (id_reserva, id_producto, cantidad, subtotal) VALUES (4, 4, 1, 30.00);
INSERT INTO detalle_reserva (id_reserva, id_producto, cantidad, subtotal) VALUES (4, 8, 1, 25.00);

-- Reserva 5 (Frodo): Reservó Carcassonne
INSERT INTO detalle_reserva (id_reserva, id_producto, cantidad, subtotal) VALUES (5, 7, 1, 35.00);

-- Reserva 6 (Arwen): Iba a reservar The Witcher pero se canceló
INSERT INTO detalle_reserva (id_reserva, id_producto, cantidad, subtotal) VALUES (6, 5, 1, 20.00);

-- CONSULTAS DE PRUEBA

-- listar todos los productos de tipo 'Cómic'
SELECT DISTINCT p.titulo, p.tipo
FROM productos p
JOIN detalle_reserva dr ON p.id_producto = dr.id_producto
WHERE p.tipo = 'Cómic';

-- cuanto dinero hay pendiente de reservas
SELECT SUM(total)
FROM detalle_reserva dr
JOIN reservas r ON dr.id_reserva = r.id_reserva
WHERE r.estado = 'Pendiente';

-- cuantos artículos distintos ha reservado cada cliente
SELECT c.nombre, COUNT(dr.id_producto)
FROM clientes c
JOIN reservas r ON c.id_cliente = r.id_cliente
JOIN detalle_reserva dr ON r.id_reserva = dr.id_reserva
GROUP BY c.nombre;

-- ventas realizadas (estado 'Recogido')
SELECT SUM(subtotal) 
FROM detalle_reserva dr
JOIN reservas r ON dr.id_reserva = r.id_reserva
WHERE r.estado = 'Recogido';

-- top 3 productos más vendidos (cantidad) en reservas recogidas
SELECT 
    p.titulo AS "Producto mas Vendido", 
    SUM(dr.cantidad) AS "Total Vendido"
FROM productos p
JOIN detalle_reserva dr ON p.id_producto = dr.id_producto
JOIN reservas r ON dr.id_reserva = r.id_reserva
WHERE r.estado = 'Recogido'
GROUP BY p.titulo
ORDER BY "Total Vendido" DESC
LIMIT 3;

-- valor total del stock por proveedor
SELECT 
    prov.nombre_empresa, 
    SUM(p.precio_unitario * p.stock) AS "Valor Total Stock"
FROM proveedores prov
JOIN productos p ON prov.id_proveedor = p.id_proveedor
GROUP BY prov.nombre_empresa
ORDER BY "Valor Total Stock" DESC;