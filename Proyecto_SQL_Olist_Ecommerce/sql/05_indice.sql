-- 05. Efecto de un índice al consultar los artículos de un vendedor
-- La llave primaria de articulos es (pedido_id, articulo_num), así que buscar por vendedor recorre toda la tabla.

DROP INDEX IF EXISTS olist.idx_articulos_vendedor;

EXPLAIN (ANALYZE, BUFFERS)
SELECT pedido_id, precio FROM olist.articulos
WHERE vendedor_id = '3442f8959a84dea7ee197c632cb2df15';

CREATE INDEX idx_articulos_vendedor ON olist.articulos (vendedor_id);
ANALYZE olist.articulos;

EXPLAIN (ANALYZE, BUFFERS)
SELECT pedido_id, precio FROM olist.articulos
WHERE vendedor_id = '3442f8959a84dea7ee197c632cb2df15';
