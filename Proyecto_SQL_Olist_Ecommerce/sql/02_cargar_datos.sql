-- 02. Carga de los CSV. Ejecutar desde la carpeta del proyecto, con los archivos en datos/

\copy crudo.clientes FROM 'datos/olist_customers_dataset.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy crudo.pedidos FROM 'datos/olist_orders_dataset.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy crudo.articulos FROM 'datos/olist_order_items_dataset.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy crudo.pagos FROM 'datos/olist_order_payments_dataset.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy crudo.resenas FROM 'datos/olist_order_reviews_dataset.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy crudo.productos FROM 'datos/olist_products_dataset.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy crudo.vendedores FROM 'datos/olist_sellers_dataset.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy crudo.traduccion FROM 'datos/product_category_name_translation.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
