-- Consultas basicas - Tienda IMPACTO

-- 3 consultas basicas (filtros, orden y funciones)

-- C1 (RF22): Muestra las prendas que cuestan 200 Bs o mas, ordenadas de mayor a menor precio
-- Espero 6 filas porque de las 14 prendas registradas solo 6 tienen precio mayor o igual a 200
SELECT id_prenda, talla, color, precio, stock
FROM prenda
WHERE precio >= 200
ORDER BY precio DESC, id_prenda;

-- C2 (RF23): Muestra las ventas de octubre de 2026 e indica con CASE si tuvieron regateo
-- Espero 3 filas porque en octubre de 2026 solo se registraron las ventas 5, 6 y 7
SELECT id_venta,
       TO_CHAR(fecha_hora, 'DD/MM/YYYY HH24:MI') AS fecha,
       rebaja_regateo,
       CASE
           WHEN rebaja_regateo > 0 THEN 'Con regateo'
           ELSE 'Precio normal'
       END AS estado_venta
FROM venta
WHERE EXTRACT(YEAR FROM fecha_hora) = 2026
  AND EXTRACT(MONTH FROM fecha_hora) = 10
ORDER BY fecha_hora;

-- C3 (RF13): Lista los proveedores uniendo su nombre completo y poniendo la ciudad en mayusculas
-- Espero 4 filas porque hay 4 proveedores guardados y no hay ningun filtro WHERE
SELECT id_proveedor,
       CONCAT_WS(' ', nombres, apellido_paterno, apellido_materno) AS nombre_completo,
       UPPER(ciudad) AS ciudad
FROM proveedor
ORDER BY apellido_paterno, nombres;


-- 4 consultas con JOIN (incluye LEFT JOIN ... IS NULL)

-- C4 (RF22): Muestra todas las prendas con el nombre de su categoria y su marca
-- Espero 14 filas porque todas las prendas tienen categoria y marca asignadas
SELECT p.id_prenda, c.nombre AS categoria, m.nombre AS marca, p.talla, p.color, p.precio, p.stock
FROM prenda p
JOIN categoria c ON c.id_categoria = p.id_categoria
JOIN marca m ON m.id_marca = p.id_marca
ORDER BY c.nombre, m.nombre;

-- C5 (RF22): Busca las categorias que no tienen ninguna prenda registrada en la tienda
-- Espero 3 filas porque de las 13 categorias hay 3 sin prendas (Short, Bermuda y Corbatin)
SELECT c.id_categoria, c.nombre AS categoria_sin_prendas
FROM categoria c
LEFT JOIN prenda p ON p.id_categoria = c.id_categoria
WHERE p.id_prenda IS NULL
ORDER BY c.nombre;

-- C6 (RF19): Muestra las prendas que tienen unidades marcadas con defecto
-- Espero 1 fila porque solo el pantalon Givenchy (id 6) tiene stock_defectuoso mayor a 0
SELECT p.id_prenda, c.nombre AS categoria, m.nombre AS marca, p.color, p.stock, p.stock_defectuoso
FROM prenda p
JOIN categoria c ON c.id_categoria = p.id_categoria
JOIN marca m ON m.id_marca = p.id_marca
WHERE p.stock_defectuoso > 0;

-- C7 (RF23): Muestra cada venta junto con el nombre y rol de quien la registro
-- Espero 10 filas porque en total se registraron 10 ventas
SELECT v.id_venta, v.fecha_hora, u.nombre AS atendio, u.rol, v.rebaja_regateo
FROM venta v
JOIN usuario u ON u.id_usuario = v.id_usuario
ORDER BY v.fecha_hora;


-- 3 consultas con agregacion (GROUP BY y HAVING)

-- C8 (RF26): Suma cuanto entro en efectivo y cuanto por QR en las ventas
-- Espero 2 filas porque solo existen dos metodos de pago permitidos: efectivo y QR
SELECT metodo, COUNT(*) AS cantidad_pagos, SUM(monto) AS total_recaudado
FROM movimiento_caja
WHERE tipo = 'pago_venta'
GROUP BY metodo
HAVING SUM(monto) > 0
ORDER BY total_recaudado DESC;

-- C9 (RF28): Muestra los meses en los que el gasto total supero los 400 Bs
-- Espero 2 filas porque septiembre (505 Bs) y octubre (700 Bs) pasan de 400, pero noviembre (390 Bs) no
SELECT TO_CHAR(fecha_hora, 'YYYY-MM') AS mes,
       COUNT(*) AS cantidad_gastos,
       SUM(monto) AS total_gastos
FROM movimiento_caja
WHERE tipo = 'gasto'
GROUP BY TO_CHAR(fecha_hora, 'YYYY-MM')
HAVING SUM(monto) > 400
ORDER BY mes;

-- C10 (RF24): Muestra las prendas de las que se vendieron 2 o mas unidades en total
-- Espero 6 filas porque solo 6 prendas suman 2 o mas unidades vendidas en detalle_venta
SELECT p.id_prenda, c.nombre AS categoria, m.nombre AS marca, SUM(d.cantidad) AS total_vendido
FROM prenda p
JOIN categoria c ON c.id_categoria = p.id_categoria
JOIN marca m ON m.id_marca = p.id_marca
JOIN detalle_venta d ON d.id_prenda = p.id_prenda
GROUP BY p.id_prenda, c.nombre, m.nombre
HAVING SUM(d.cantidad) >= 2
ORDER BY total_vendido DESC, p.id_prenda;


-- 2 consultas con subconsultas

-- C11 (RF24): Busca las prendas que nunca se han vendido usando NOT IN
-- Espero 1 fila porque de las 14 prendas, 13 se vendieron alguna vez y solo las medias (id 14) no tienen ventas
SELECT p.id_prenda, c.nombre AS categoria, m.nombre AS marca, p.precio, p.stock
FROM prenda p
JOIN categoria c ON c.id_categoria = p.id_categoria
JOIN marca m ON m.id_marca = p.id_marca
WHERE p.id_prenda NOT IN (
    SELECT id_prenda
    FROM detalle_venta
)
ORDER BY p.id_prenda;

-- C12 (RF22): Muestra las prendas que cuestan mas que el precio promedio de toda la tienda
-- Espero 4 filas porque el promedio es 269.29 Bs y solo 4 prendas superan ese precio
SELECT p.id_prenda, c.nombre AS categoria, m.nombre AS marca, p.precio
FROM prenda p
JOIN categoria c ON c.id_categoria = p.id_categoria
JOIN marca m ON m.id_marca = p.id_marca
WHERE p.precio > (
    SELECT AVG(precio)
    FROM prenda
)
ORDER BY p.precio DESC;