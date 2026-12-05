-- Datos de prueba - Tienda IMPACTO

-- Categorias de ropa y accesorios
INSERT INTO categoria (nombre) VALUES
('Camisa'), ('Polera'), ('Saco'), ('Traje'), ('Pantalón'), ('Short'),
('Bermuda'), ('Billetera'), ('Corbata'), ('Corbatín'), ('Cinturón'),
('Medias'), ('Bóxer');

-- Marcas que vende la tienda
INSERT INTO marca (nombre) VALUES
('Fariani'), ('Jordache'), ('Oleg Cassini'), ('Ted Lapidus'), ('Mahi'),
('Hummer'), ('Givenchy'), ('Carven'), ('Oscar de la Renta'),
('Natural Issue'), ('Ruffini'), ('Azzaro');

-- Usuarios del sistema (dueña y vendedora)
INSERT INTO usuario (nombre, usuario, contrasena, rol) VALUES
('Laura', 'laura', 'clave_de_prueba_1', 'dueña'),
('Carla Quispe', 'carla', 'clave_de_prueba_2', 'vendedora');

-- Prendas con sus tallas, colores, precios y stock
INSERT INTO prenda (id_categoria, id_marca, talla, color, corte, manga, cuello, precio, stock, stock_defectuoso) VALUES
(1,  3,  'M',     'Blanco',      NULL,          'M/L', NULL,  250,  13, 0),
(1,  3,  '2XL',   'Celeste',     NULL,          'M/L', NULL,  280,   3, 0),
(1,  1,  'L',     'Azul',        NULL,          'M/C', NULL,  180,   7, 0),
(2,  6,  'M',     'Negro',       NULL,          NULL,  'C/C', 150,  18, 0),
(2,  2,  'L',     'Gris',        NULL,          NULL,  'S/C', 120,  11, 0),
(5,  7,  '32',    'Azul marino', 'Slim Fit',    NULL,  NULL,  320,   9, 1),
(5,  2,  '30',    'Azul',        'Regular Fit', NULL,  NULL,  220,   7, 0),
(3,  8,  'L',     'Gris',        NULL,          NULL,  NULL,  650,   4, 0),
(4,  4,  '40',    'Negro',       NULL,          NULL,  NULL, 1200,   1, 0),
(9,  7,  'Única', 'Rojo',        NULL,          NULL,  NULL,  120,   3, 0),
(11, 12, 'Única', 'Café',        NULL,          NULL,  NULL,  150,   4, 0),
(8,  9,  'Única', 'Negro',       NULL,          NULL,  NULL,  180,   3, 0),
(13, 5,  'M',     'Gris',        NULL,          NULL,  NULL,   45,  33, 0),
(12, 11, 'Única', 'Negro',       NULL,          NULL,  NULL,   25,  15, 0);

-- Inventarios realizados (carga inicial y conteo de octubre)
INSERT INTO inventario (fecha_inicio, fecha_fin, es_carga_inicial, efectivo_contado, qr_segun_zas, id_usuario) VALUES
('2026-09-01', '2026-09-01', TRUE,  3000, NULL, 1),
('2026-10-30', '2026-10-31', FALSE,  690, 1242, 1);

-- Detalle del conteo por prenda en cada inventario
INSERT INTO detalle_inventario (id_inventario, id_prenda, cantidad_sistema, cantidad_contada, costo_unitario, costo_estimado) VALUES
(1,  1, 0, 10, 150, FALSE),
(1,  2, 0,  4, 170, FALSE),
(1,  3, 0,  8, 100, TRUE),
(1,  4, 0, 10,  80, FALSE),
(1,  5, 0, 12,  60, TRUE),
(1,  6, 0,  6, 190, FALSE),
(1,  7, 0,  8, 120, FALSE),
(1,  8, 0,  3, 400, FALSE),
(1,  9, 0,  2, 750, FALSE),
(1, 10, 0,  6,  60, FALSE),
(1, 11, 0,  5,  80, TRUE),
(1, 12, 0,  4, 100, FALSE),
(1, 13, 0, 20,  20, FALSE),
(1, 14, 0, 15,  10, FALSE),
(2,  1, 14, 14, 153.75, FALSE),
(2,  2,  4,  4, 170,    FALSE),
(2,  3,  8,  8, 100,    TRUE),
(2,  4, 18, 18,  82.50, FALSE),
(2,  5, 10, 11,  60,    TRUE),
(2,  6,  9,  9, 194,    FALSE),
(2,  7,  7,  7, 120,    FALSE),
(2,  8,  2,  2, 400,    FALSE),
(2,  9,  1,  1, 750,    FALSE),
(2, 10,  5,  4,  60,    FALSE),
(2, 11,  4,  4,  80,    TRUE),
(2, 12,  3,  3, 100,    FALSE),
(2, 13, 37, 35,  21,    FALSE),
(2, 14, 15, 15,  10,    FALSE);

-- Proveedores, sus telefonos y las categorias que venden
INSERT INTO proveedor (nombres, apellido_paterno, apellido_materno, calle, numero, zona, ciudad) VALUES
('Jorge',  'Mamani',  'Quispe', 'Av. Buenos Aires', '1450', 'Gran Poder',  'La Paz'),
('Rosa',   'Condori', 'Choque', 'Calle 3',          '220',  'Ciudad Satélite', 'El Alto'),
('Marco',  'Vargas',  'Rojas',  'Av. Ayacucho',     '880',  'Centro',      'Cochabamba'),
('Silvia', 'Flores',  NULL,     NULL,               NULL,   NULL,          'Santa Cruz');

INSERT INTO proveedor_telefono (id_proveedor, telefono) VALUES
(1, '71234567'), (1, '22456789'), (2, '76543210'), (3, '68811223'), (4, '75500112');

INSERT INTO proveedor_categoria (id_proveedor, id_categoria) VALUES
(1, 1), (1, 5), (2, 2), (2, 13), (3, 3), (3, 4), (4, 12);

-- Compras realizadas a proveedores y su detalle
INSERT INTO compra (id_proveedor, fecha, tipo_pago, fecha_pago_acordada, total) VALUES
(1, '2026-09-10', 'contado', NULL,         1760),
(2, '2026-09-20', 'credito', '2026-10-20', 1290),
(3, '2026-11-05', 'credito', '2026-12-05',  840);

INSERT INTO detalle_compra (id_compra, id_prenda, cantidad, costo_unitario) VALUES
(1,  1,  6, 160),
(1,  6,  4, 200),
(2,  4, 10,  85),
(2, 13, 20,  22),
(3,  8,  2, 420);

-- Ofertas creadas por la dueña y prendas incluidas
INSERT INTO oferta (motivo, tipo_descuento, valor, fecha_inicio, fecha_quitada, id_usuario) VALUES
('Fin de temporada de invierno', 'porcentaje', 20, '2026-09-15', '2026-10-15', 1),
('No se vende',                  'Bs',         30, '2026-10-01', NULL,         1);

INSERT INTO oferta_prenda (id_oferta, id_prenda) VALUES
(1, 5), (1, 8), (2, 7);

-- Ventas registradas y sus prendas vendidas
INSERT INTO venta (fecha_hora, rebaja_regateo, motivo_regateo, id_usuario) VALUES
('2026-09-03 10:15', 0,  NULL,                                   2),
('2026-09-03 17:40', 20, 'Cliente frecuente',                    1),
('2026-09-18 11:00', 0,  NULL,                                   2),
('2026-09-25 16:30', 20, 'El cliente regateó',                   1),
('2026-10-04 12:00', 0,  NULL,                                   2),
('2026-10-10 18:20', 40, 'Llevó dos prendas',                    2),
('2026-10-22 10:45', 80, 'Traje para matrimonio, cliente conocido', 1),
('2026-11-02 15:00', 0,  NULL,                                   2),
('2026-11-14 11:30', 0,  NULL,                                   2),
('2026-11-14 17:10', 0,  NULL,                                   1);

INSERT INTO detalle_venta (id_venta, id_prenda, cantidad, precio_unitario, descuento_oferta, descuento_defecto, motivo_descuento) VALUES
(1,  1, 2,  250,   0,  0, NULL),
(1, 10, 1,  120,   0,  0, NULL),
(2,  6, 1,  320,   0,  0, NULL),
(3,  5, 2,  120,  48,  0, NULL),
(3, 13, 3,   45,   0,  0, NULL),
(4,  8, 1,  650, 130,  0, NULL),
(5,  4, 2,  150,   0, 30, 'Mancha pequeña en el cuello'),
(6,  7, 1,  220,  30,  0, NULL),
(6, 11, 1,  150,   0,  0, NULL),
(7,  9, 1, 1200,   0,  0, NULL),
(7, 12, 1,  180,   0,  0, NULL),
(8,  3, 2,  180,   0,  0, NULL),
(9,  1, 1,  250,   0,  0, NULL),
(9, 13, 2,   45,   0,  0, NULL),
(10, 2, 1,  280,   0,  0, NULL),
(10, 10, 1, 120,   0,  0, NULL);

-- Devolucion de una prenda
INSERT INTO devolucion (id_venta, id_prenda, fecha_hora, cantidad, monto_reembolsado, motivo, con_defecto) VALUES
(8, 3, '2026-11-04 10:30', 1, 180, 'No le quedó al cumpleañero', FALSE);

-- Movimientos de dinero en caja (cobros, gastos, pagos a proveedores, retiros y reembolsos)
INSERT INTO movimiento_caja (fecha_hora, tipo, metodo, monto, concepto, id_usuario, id_venta, id_devolucion, id_compra) VALUES
('2026-09-03 10:15', 'pago_venta',     'efectivo',  620, NULL, 2, 1,    NULL, NULL),
('2026-09-03 17:40', 'pago_venta',     'efectivo',  150, NULL, 1, 2,    NULL, NULL),
('2026-09-03 17:40', 'pago_venta',     'QR',        150, NULL, 1, 2,    NULL, NULL),
('2026-09-05 09:00', 'gasto',          'QR',         85, 'Luz septiembre', 1, NULL, NULL, NULL),
('2026-09-10 12:00', 'pago_proveedor', 'efectivo', 1760, NULL, 1, NULL, NULL, 1),
('2026-09-12 19:00', 'gasto',          'efectivo',  350, 'Sueldo semanal vendedora', 1, NULL, NULL, NULL),
('2026-09-18 11:00', 'pago_venta',     'QR',        327, NULL, 2, 3,    NULL, NULL),
('2026-09-20 09:30', 'gasto',          'efectivo',   60, 'Rollo de bolsas plásticas', 1, NULL, NULL, NULL),
('2026-09-25 16:00', 'gasto',          'efectivo',   10, 'Café', 1, NULL, NULL, NULL),
('2026-09-25 16:30', 'pago_venta',     'efectivo',  300, NULL, 1, 4,    NULL, NULL),
('2026-09-25 16:30', 'pago_venta',     'QR',        200, NULL, 1, 4,    NULL, NULL),
('2026-10-04 12:00', 'pago_venta',     'efectivo',  270, NULL, 2, 5,    NULL, NULL),
('2026-10-05 09:00', 'gasto',          'QR',        150, 'Internet octubre', 1, NULL, NULL, NULL),
('2026-10-05 10:00', 'pago_proveedor', 'QR',        500, NULL, 1, NULL, NULL, 2),
('2026-10-10 18:20', 'pago_venta',     'QR',        300, NULL, 2, 6,    NULL, NULL),
('2026-10-12 19:00', 'gasto',          'efectivo',  350, 'Sueldo semanal vendedora', 1, NULL, NULL, NULL),
('2026-10-15 18:00', 'retiro',         'efectivo',  800, 'Depósito en la cuenta del Banco Económico', 1, NULL, NULL, NULL),
('2026-10-18 11:00', 'gasto',          'efectivo',  200, 'Arreglo del aire acondicionado', 1, NULL, NULL, NULL),
('2026-10-20 10:00', 'pago_proveedor', 'efectivo',  400, NULL, 1, NULL, NULL, 2),
('2026-10-22 10:45', 'pago_venta',     'QR',       1000, NULL, 1, 7,    NULL, NULL),
('2026-10-22 10:45', 'pago_venta',     'efectivo',  300, NULL, 1, 7,    NULL, NULL),
('2026-11-02 15:00', 'pago_venta',     'efectivo',  360, NULL, 2, 8,    NULL, NULL),
('2026-11-04 10:30', 'reembolso',      'efectivo',  180, NULL, 2, NULL, 1,    NULL),
('2026-11-05 09:00', 'gasto',          'efectivo',   40, 'Agua noviembre', 1, NULL, NULL, NULL),
('2026-11-10 19:00', 'gasto',          'efectivo',  350, 'Sueldo semanal vendedora', 1, NULL, NULL, NULL),
('2026-11-14 11:30', 'pago_venta',     'QR',        340, NULL, 2, 9,    NULL, NULL),
('2026-11-14 17:10', 'pago_venta',     'efectivo',  200, NULL, 1, 10,   NULL, NULL),
('2026-11-14 17:10', 'pago_venta',     'QR',        200, NULL, 1, 10,   NULL, NULL);