-- 03. Limpieza: de texto crudo a tablas con tipos, llaves y reglas

BEGIN;
TRUNCATE olist.clientes, olist.vendedores, olist.productos, olist.pedidos, olist.articulos, olist.pagos, olist.resenas;

INSERT INTO olist.clientes
SELECT customer_id, customer_unique_id, zip, INITCAP(TRIM(city)), state
FROM crudo.clientes;

INSERT INTO olist.vendedores
SELECT seller_id, zip, INITCAP(TRIM(city)), state
FROM crudo.vendedores;

-- Categoría en inglés; si no hay traducción se usa la original, y si falta, 'sin_categoria'
INSERT INTO olist.productos
SELECT p.product_id, COALESCE(t.category_en, p.category, 'sin_categoria'), p.weight_g::integer
FROM crudo.productos p
LEFT JOIN crudo.traduccion t USING (category);

INSERT INTO olist.pedidos
SELECT order_id, customer_id, status, purchase_ts::timestamp, delivered_ts::timestamp, estimated_ts::date
FROM crudo.pedidos;

INSERT INTO olist.articulos
SELECT order_id, item_id::integer, product_id, seller_id, price::numeric, freight::numeric
FROM crudo.articulos;

INSERT INTO olist.pagos
SELECT order_id, sequential::integer, type, installments::integer, value::numeric
FROM crudo.pagos;

-- Algunos pedidos tienen varias reseñas: se conserva la más reciente
INSERT INTO olist.resenas
SELECT DISTINCT ON (order_id) order_id, score::smallint, answer_ts::timestamp
FROM crudo.resenas
ORDER BY order_id, answer_ts::timestamp DESC, review_id;
COMMIT;

-- Vistas con las reglas de negocio, para que todas las consultas usen las mismas definiciones.
-- Periodo: enero de 2017 a agosto de 2018, los meses con datos completos.

-- Ventas = precio de los artículos, sin flete, de pedidos no cancelados ni agotados
CREATE OR REPLACE VIEW olist.v_ventas AS
SELECT a.pedido_id, a.articulo_num, a.producto_id, a.vendedor_id, a.precio, a.flete,
       p.fecha_compra, c.cliente_unico_id, c.estado
FROM olist.articulos a
JOIN olist.pedidos  p USING (pedido_id)
JOIN olist.clientes c USING (cliente_id)
WHERE p.estatus NOT IN ('canceled', 'unavailable')
  AND p.fecha_compra >= DATE '2017-01-01'
  AND p.fecha_compra <  DATE '2018-09-01';

-- Un pedido llega tarde si se entrega después del día prometido
CREATE OR REPLACE VIEW olist.v_entregas AS
SELECT p.pedido_id, c.estado, p.fecha_compra,
       p.fecha_entrega::date - p.fecha_compra::date AS dias_entrega,
       p.fecha_entrega::date - p.fecha_prometida    AS dias_retraso,
       p.fecha_entrega::date > p.fecha_prometida    AS llego_tarde
FROM olist.pedidos  p
JOIN olist.clientes c USING (cliente_id)
WHERE p.estatus = 'delivered'
  AND p.fecha_entrega IS NOT NULL
  AND p.fecha_compra >= DATE '2017-01-01'
  AND p.fecha_compra <  DATE '2018-09-01';

ANALYZE;
