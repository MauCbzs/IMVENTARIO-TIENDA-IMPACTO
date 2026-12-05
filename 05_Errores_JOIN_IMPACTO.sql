-- Ejemplos de errores comunes al hacer JOIN - Tienda IMPACTO

-- E1 MAL (RN02): Usar JOIN normal en vez de LEFT JOIN hace que no salgan las categorias sin prendas
-- Por eso desaparecen Short, Bermuda y Corbatin
SELECT c.nombre AS categoria, COUNT(p.id_prenda) AS prendas_registradas
FROM categoria c
JOIN prenda p ON p.id_categoria = c.id_categoria
GROUP BY c.nombre
ORDER BY c.nombre;

-- E2 MAL (RN28): Juntar proveedor con telefonos y categorias en la misma consulta repite filas
-- Si un proveedor tiene 2 telefonos y 2 categorias, salen 4 filas repetidas
SELECT CONCAT_WS(' ', p.nombres, p.apellido_paterno) AS proveedor,
       pt.telefono,
       c.nombre AS categoria_que_vende
FROM proveedor p
JOIN proveedor_telefono pt ON pt.id_proveedor = p.id_proveedor
JOIN proveedor_categoria pc ON pc.id_proveedor = p.id_proveedor
JOIN categoria c ON c.id_categoria = pc.id_categoria
ORDER BY proveedor;

-- E3 MAL (RN16): Mostrar prendas en oferta sin filtrar fecha_quitada IS NULL
-- Esto hace que aparezcan ofertas viejas que la dueña ya quito
SELECT o.motivo, o.valor, c.nombre AS categoria, m.nombre AS marca
FROM oferta o
JOIN oferta_prenda op ON op.id_oferta = o.id_oferta
JOIN prenda p ON p.id_prenda = op.id_prenda
JOIN categoria c ON c.id_categoria = p.id_categoria
JOIN marca m ON m.id_marca = p.id_marca;

-- E4 MAL (RN23): Sumar pagos uniendolos con detalle_venta duplica el dinero cobrado
-- Si una venta tiene 2 prendas y 1 pago de 620 Bs, suma 620 dos veces
SELECT v.id_venta, SUM(m.monto) AS cobrado_duplicado
FROM venta v
JOIN detalle_venta d ON d.id_venta = v.id_venta
JOIN movimiento_caja m ON m.id_venta = v.id_venta AND m.tipo = 'pago_venta'
GROUP BY v.id_venta
ORDER BY v.id_venta;