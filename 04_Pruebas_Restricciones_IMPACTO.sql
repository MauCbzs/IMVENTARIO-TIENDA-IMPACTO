-- Pruebas de las restricciones del DDL - Tienda IMPACTO
-- Ejecutar despues de 04_DDL_IMPACTO.sql
-- Las pruebas de la parte 4 deben dar error porque prueban que las reglas funcionan

-- 1. Ver cuantas tablas se crearon (deben ser 17)
SELECT COUNT(*) AS tablas
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE';

-- 2. Contar las restricciones por tipo (p = PK, f = FK, u = UNIQUE, c = CHECK)
SELECT contype AS tipo, COUNT(*) AS cantidad
FROM pg_constraint c
JOIN pg_namespace n ON n.oid = c.connamespace
WHERE n.nspname = 'public' AND contype IN ('p', 'f', 'u', 'c')
GROUP BY contype
ORDER BY contype;

-- 3. Datos validos de prueba (estos si deben entrar)
INSERT INTO categoria (nombre) VALUES ('Camisa'), ('Polera'), ('Pantalón'), ('Traje');
INSERT INTO marca (nombre) VALUES ('Fariani'), ('Jordache');
INSERT INTO usuario (nombre, usuario, contrasena, rol)
VALUES ('Dueña (prueba)', 'duena', 'hash_de_prueba', 'dueña'),
       ('Vendedora (prueba)', 'vendedora1', 'hash_de_prueba', 'vendedora');
INSERT INTO prenda (id_categoria, id_marca, talla, color, manga, precio, stock, stock_defectuoso)
VALUES (1, 1, 'M', 'Blanco', 'M/L', 100.00, 5, 1);
INSERT INTO prenda (id_categoria, id_marca, talla, color, corte, precio, stock)
VALUES (3, 2, '32', 'Azul', 'Slim Fit', 150.00, 3);
INSERT INTO venta (rebaja_regateo, motivo_regateo, id_usuario) VALUES (10.00, 'Regateo', 2);
INSERT INTO detalle_venta (id_venta, id_prenda, cantidad, precio_unitario, descuento_defecto, motivo_descuento)
VALUES (1, 1, 1, 100.00, 15.00, 'Mancha en el cuello');
INSERT INTO movimiento_caja (tipo, metodo, monto, id_usuario, id_venta)
VALUES ('pago_venta', 'efectivo', 40.00, 2, 1), ('pago_venta', 'QR', 35.00, 2, 1);
INSERT INTO proveedor (nombres, apellido_paterno, ciudad) VALUES ('Proveedor', 'Prueba', 'La Paz');
INSERT INTO proveedor_telefono VALUES (1, '71234567'), (1, '+59160000000');
INSERT INTO compra (id_proveedor, tipo_pago, fecha_pago_acordada, total)
VALUES (1, 'credito', CURRENT_DATE + 15, 300.00);
INSERT INTO detalle_compra (id_compra, id_prenda, cantidad, costo_unitario) VALUES (1, 2, 3, 100.00);
INSERT INTO movimiento_caja (tipo, metodo, monto, id_usuario, id_compra)
VALUES ('pago_proveedor', 'efectivo', 100.00, 1, 1);
INSERT INTO movimiento_caja (tipo, metodo, monto, concepto, id_usuario)
VALUES ('gasto', 'QR', 10.00, 'Rollo de bolsas', 1);
INSERT INTO inventario (es_carga_inicial, id_usuario) VALUES (TRUE, 1);

-- 4. Pruebas que deben fallar (para comprobar que las restricciones bloquean datos malos)

-- Esto hace que falle si meten un rol que no sea dueña o vendedora (RN40)
INSERT INTO usuario (nombre, usuario, contrasena, rol) VALUES ('X', 'x', 'h', 'admin');

-- Esto comprueba que la manga solo sea M/L o M/C (RN08)
INSERT INTO prenda (id_categoria, id_marca, talla, color, manga, precio) VALUES (1, 2, 'L', 'Gris', 'M/X', 90.00);

-- Esto comprueba que el cuello solo sea C/C o S/C (RN08)
INSERT INTO prenda (id_categoria, id_marca, talla, color, cuello, precio) VALUES (2, 1, 'L', 'Negro', 'V', 80.00);

-- Esto evita que una prenda tenga manga y cuello al mismo tiempo (RN08)
INSERT INTO prenda (id_categoria, id_marca, talla, color, manga, cuello, precio) VALUES (2, 1, 'L', 'Negro', 'M/C', 'C/C', 80.00);

-- Esto hace que no se puedan guardar prendas con precio 0
INSERT INTO prenda (id_categoria, id_marca, talla, color, manga, precio) VALUES (1, 1, 'S', 'Celeste', 'M/C', 0);

-- Esto evita registrar una venta con cantidad 0
INSERT INTO detalle_venta (id_venta, id_prenda, cantidad, precio_unitario) VALUES (1, 2, 0, 150.00);

-- Esto controla que el descuento no sea mayor al precio de la prenda (RN18, RN20)
INSERT INTO detalle_venta (id_venta, id_prenda, cantidad, precio_unitario, descuento_oferta)
VALUES (1, 2, 1, 150.00, 200.00);

-- Esto obliga a poner motivo cuando hay descuento por defecto (RN18, RF08)
INSERT INTO detalle_venta (id_venta, id_prenda, cantidad, precio_unitario, descuento_defecto)
VALUES (1, 2, 1, 150.00, 10.00);

-- Esto hace que solo se acepte efectivo o QR como metodo de pago (RN23)
INSERT INTO movimiento_caja (tipo, metodo, monto, id_usuario, id_venta) VALUES ('pago_venta', 'tarjeta', 20.00, 2, 1);

-- Esto evita guardar un pago de venta sin asociarlo a una venta (RN23)
INSERT INTO movimiento_caja (tipo, metodo, monto, id_usuario) VALUES ('pago_venta', 'efectivo', 20.00, 2);

-- Esto hace que los retiros de caja sean solo en efectivo y no por QR (RN34)
INSERT INTO movimiento_caja (tipo, metodo, monto, concepto, id_usuario) VALUES ('retiro', 'QR', 50.00, 'Deposito', 1);

-- Esto evita crear una oferta con mas del 100 por ciento de descuento (RN16)
INSERT INTO oferta (motivo, tipo_descuento, valor, id_usuario) VALUES ('Temporada', 'porcentaje', 150, 1);

-- Esto evita que haya mas prendas defectuosas que el stock total (RN19)
UPDATE prenda SET stock_defectuoso = 9 WHERE id_prenda = 1;

-- Esto hace que una compra al contado no tenga fecha de pago acordada (RN31)
INSERT INTO compra (id_proveedor, tipo_pago, fecha_pago_acordada, total) VALUES (1, 'contado', CURRENT_DATE, 50.00);

-- Esto evita poner un regateo negativo (RN17)
INSERT INTO venta (rebaja_regateo, id_usuario) VALUES (-5, 2);

-- Esto obliga a que todas las prendas tengan color (RN04)
INSERT INTO prenda (id_categoria, id_marca, talla, precio) VALUES (1, 2, 'S', 90.00);

-- Esto evita registrar dos veces la misma marca (RN03)
INSERT INTO marca (nombre) VALUES ('Fariani');

-- Esto evita que existan dos usuarios con el mismo nombre de usuario (RN41)
INSERT INTO usuario (nombre, usuario, contrasena, rol) VALUES ('Otra', 'vendedora1', 'h', 'vendedora');

-- Esto evita registrar dos veces exactamente la misma prenda
INSERT INTO prenda (id_categoria, id_marca, talla, color, manga, precio) VALUES (1, 1, 'M', 'Blanco', 'M/L', 120.00);

-- Esto evita repetir la misma prenda en una misma compra (RN29)
INSERT INTO detalle_compra (id_compra, id_prenda, cantidad, costo_unitario) VALUES (1, 2, 1, 90.00);

-- Esto evita guardar el mismo telefono repetido para un proveedor (RN28)
INSERT INTO proveedor_telefono VALUES (1, '71234567');

-- Esto falla porque la prenda 999 no existe (llave foranea)
INSERT INTO detalle_venta (id_venta, id_prenda, cantidad, precio_unitario) VALUES (1, 999, 1, 100.00);

-- Esto falla porque el usuario 999 no existe (llave foranea)
INSERT INTO venta (id_usuario) VALUES (999);

-- Esto no deja borrar un usuario que ya registro ventas
DELETE FROM usuario WHERE id_usuario = 2;

-- Esto no deja borrar una venta que ya tiene pagos registrados
DELETE FROM venta WHERE id_venta = 1;

-- 5. Prueba de borrado en cascada (al borrar proveedor se borran sus telefonos)
INSERT INTO proveedor (nombres, apellido_paterno, ciudad) VALUES ('Otro', 'Proveedor', 'El Alto');
INSERT INTO proveedor_telefono VALUES (2, '76543210');
DELETE FROM proveedor WHERE id_proveedor = 2;
SELECT COUNT(*) AS telefonos_del_proveedor_2 FROM proveedor_telefono WHERE id_proveedor = 2;

-- 6. Limpiar los datos de prueba
DELETE FROM detalle_inventario;
DELETE FROM inventario;
DELETE FROM movimiento_caja;
DELETE FROM detalle_compra;
DELETE FROM compra;
DELETE FROM proveedor_categoria;
DELETE FROM proveedor_telefono;
DELETE FROM proveedor;
DELETE FROM devolucion;
DELETE FROM detalle_venta;
DELETE FROM venta;
DELETE FROM oferta_prenda;
DELETE FROM oferta;
DELETE FROM prenda;
DELETE FROM usuario;
DELETE FROM marca;
DELETE FROM categoria;