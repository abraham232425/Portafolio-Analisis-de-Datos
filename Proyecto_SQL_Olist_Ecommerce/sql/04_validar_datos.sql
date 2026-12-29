-- 04. Validaciones: todas deben devolver OK, salvo las informativas

WITH pruebas (prueba, valor, esperado) AS (
    SELECT 'Clientes sin pérdida de filas',   (SELECT COUNT(*) FROM olist.clientes),   (SELECT COUNT(*) FROM crudo.clientes)
    UNION ALL
    SELECT 'Pedidos sin pérdida de filas',    (SELECT COUNT(*) FROM olist.pedidos),    (SELECT COUNT(*) FROM crudo.pedidos)
    UNION ALL
    SELECT 'Artículos sin pérdida de filas',  (SELECT COUNT(*) FROM olist.articulos),  (SELECT COUNT(*) FROM crudo.articulos)
    UNION ALL
    SELECT 'Pagos sin pérdida de filas',      (SELECT COUNT(*) FROM olist.pagos),      (SELECT COUNT(*) FROM crudo.pagos)
    UNION ALL
    SELECT 'Productos sin pérdida de filas',  (SELECT COUNT(*) FROM olist.productos),  (SELECT COUNT(*) FROM crudo.productos)
    UNION ALL
    SELECT 'Una reseña por pedido',           (SELECT COUNT(*) FROM olist.resenas),    (SELECT COUNT(DISTINCT order_id) FROM crudo.resenas)
    UNION ALL
    SELECT 'Entregas anteriores a la compra', (SELECT COUNT(*) FROM olist.pedidos WHERE fecha_entrega < fecha_compra), 0
)
SELECT prueba, valor, esperado, CASE WHEN valor = esperado THEN 'OK' ELSE 'REVISAR' END AS resultado
FROM pruebas;

-- Informativas
SELECT 'Pedidos entregados sin fecha de entrega (se excluyen)' AS dato, COUNT(*) AS valor
FROM olist.pedidos WHERE estatus = 'delivered' AND fecha_entrega IS NULL
UNION ALL
SELECT 'Productos sin categoría', COUNT(*) FROM olist.productos WHERE categoria = 'sin_categoria'
UNION ALL
SELECT 'Pedidos sin artículos', COUNT(*) FROM olist.pedidos p
WHERE NOT EXISTS (SELECT 1 FROM olist.articulos a WHERE a.pedido_id = p.pedido_id);

-- ¿Coincide lo pagado con precio + flete? Se admite 1 centavo por redondeo
WITH cobros AS (SELECT pedido_id, SUM(precio + flete) AS total FROM olist.articulos GROUP BY pedido_id),
     pagos  AS (SELECT pedido_id, SUM(monto) AS pagado FROM olist.pagos GROUP BY pedido_id)
SELECT COUNT(*) AS pedidos_comparados,
       ROUND(100.0 * COUNT(*) FILTER (WHERE ABS(total - pagado) <= 0.01) / COUNT(*), 2) AS pct_coincide
FROM cobros JOIN pagos USING (pedido_id);
