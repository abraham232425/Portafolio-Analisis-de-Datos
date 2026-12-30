-- Exporta el modelo en estrella para Power BI. Usa las vistas creadas en 03_limpiar_datos.sql
CREATE TEMP TABLE trad_categoria (categoria text PRIMARY KEY, nombre text);
INSERT INTO trad_categoria VALUES ('agro_industry_and_commerce','Agroindustria'),('air_conditioning','Aire acondicionado'),('art','Arte'),('arts_and_craftmanship','Artesanías'),('audio','Audio'),('auto','Automotriz'),('baby','Bebés'),('bed_bath_table','Cama, baño y mesa'),('books_general_interest','Libros de interés general'),('books_imported','Libros importados'),('books_technical','Libros técnicos'),('cds_dvds_musicals','CD y DVD musicales'),('christmas_supplies','Navidad'),('cine_photo','Cine y fotografía'),('computers','Computadoras'),('computers_accessories','Accesorios de cómputo'),('consoles_games','Consolas y videojuegos'),('construction_tools_construction','Construcción: herramientas'),('construction_tools_lights','Construcción: iluminación'),('construction_tools_safety','Construcción: seguridad'),('cool_stuff','Artículos novedosos'),('costruction_tools_garden','Construcción: jardín'),('costruction_tools_tools','Construcción: equipo'),('diapers_and_hygiene','Pañales e higiene'),('drinks','Bebidas'),('dvds_blu_ray','DVD y Blu-ray'),('electronics','Electrónica'),('fashio_female_clothing','Moda: ropa de mujer'),('fashion_bags_accessories','Moda: bolsas y accesorios'),('fashion_childrens_clothes','Moda: ropa infantil'),('fashion_male_clothing','Moda: ropa de hombre'),('fashion_shoes','Moda: calzado'),('fashion_sport','Moda: deportiva'),('fashion_underwear_beach','Moda: ropa interior y playa'),('fixed_telephony','Telefonía fija'),('flowers','Flores'),('food','Alimentos'),('food_drink','Alimentos y bebidas'),('furniture_bedroom','Muebles de recámara'),('furniture_decor','Muebles y decoración'),('furniture_living_room','Muebles de sala'),('furniture_mattress_and_upholstery','Colchones y tapicería'),('garden_tools','Jardinería'),('health_beauty','Salud y belleza'),('home_appliances','Electrodomésticos'),('home_appliances_2','Electrodomésticos 2'),('home_comfort_2','Confort del hogar 2'),('home_confort','Confort del hogar'),('home_construction','Construcción del hogar'),('housewares','Artículos para el hogar'),('industry_commerce_and_business','Industria y comercio'),('kitchen_dining_laundry_garden_furniture','Muebles de cocina y jardín'),('la_cuisine','Cocina gourmet'),('luggage_accessories','Maletas y accesorios'),('market_place','Marketplace'),('music','Música'),('musical_instruments','Instrumentos musicales'),('office_furniture','Muebles de oficina'),('party_supplies','Fiestas'),('pc_gamer','PC gamer'),('perfumery','Perfumería'),('pet_shop','Mascotas'),('portateis_cozinha_e_preparadores_de_alimentos','Preparadores de alimentos'),('security_and_services','Seguridad y servicios'),('signaling_and_security','Señalización y seguridad'),('sin_categoria','Sin categoría'),('small_appliances','Electrodomésticos pequeños'),('small_appliances_home_oven_and_coffee','Hornos y cafeteras'),('sports_leisure','Deportes y tiempo libre'),('stationery','Papelería'),('tablets_printing_image','Tabletas e impresión'),('telephony','Telefonía'),('toys','Juguetes'),('watches_gifts','Relojes y regalos');

CREATE TEMP TABLE dim_fecha AS
SELECT d::date AS fecha, EXTRACT(year FROM d)::int AS anio, EXTRACT(month FROM d)::int AS mes_num,
       (ARRAY['Ene','Feb','Mar','Abr','May','Jun','Jul','Ago','Sep','Oct','Nov','Dic'])[EXTRACT(month FROM d)::int] AS mes,
       DATE_TRUNC('month', d)::date AS inicio_mes
FROM generate_series(DATE '2017-01-01', DATE '2018-08-31', INTERVAL '1 day') d;

CREATE TEMP TABLE dim_estado (estado text PRIMARY KEY, nombre_estado text);
INSERT INTO dim_estado VALUES ('AC','Acre'),('AL','Alagoas'),('AM','Amazonas'),('AP','Amapá'),('BA','Bahía'),('CE','Ceará'),('DF','Distrito Federal'),('ES','Espírito Santo'),('GO','Goiás'),('MA','Maranhão'),('MG','Minas Gerais'),('MS','Mato Grosso do Sul'),('MT','Mato Grosso'),('PA','Pará'),('PB','Paraíba'),('PE','Pernambuco'),('PI','Piauí'),('PR','Paraná'),('RJ','Río de Janeiro'),('RN','Rio Grande do Norte'),('RO','Rondônia'),('RR','Roraima'),('RS','Rio Grande do Sul'),('SC','Santa Catarina'),('SE','Sergipe'),('SP','São Paulo'),('TO','Tocantins');

CREATE TEMP TABLE dim_producto AS
SELECT ROW_NUMBER() OVER (ORDER BY producto_id) AS producto_key, producto_id, t.nombre AS categoria
FROM olist.productos LEFT JOIN trad_categoria t USING (categoria);

CREATE TEMP TABLE dim_vendedor AS
WITH v AS (SELECT vendedor_id, SUM(precio) AS ventas FROM olist.v_ventas GROUP BY 1)
SELECT ROW_NUMBER() OVER (ORDER BY vendedor_id) AS vendedor_key, vendedor_id, NTILE(10) OVER (ORDER BY ventas DESC, vendedor_id) AS decil
FROM v;

CREATE TEMP TABLE dim_cliente AS
WITH rfm AS (
    SELECT cliente_unico_id, DATE '2018-08-31' - MAX(fecha_compra)::date AS rec, COUNT(DISTINCT pedido_id) AS compras, SUM(precio) AS monto
    FROM olist.v_ventas GROUP BY 1
), q AS (SELECT *, NTILE(5) OVER (ORDER BY monto, cliente_unico_id) AS qm FROM rfm)
SELECT ROW_NUMBER() OVER (ORDER BY cliente_unico_id) AS cliente_key, cliente_unico_id, compras,
       CASE WHEN compras >= 2 THEN 'Recurrentes'
            WHEN qm = 5 AND rec <= 180 THEN 'Alto valor, recientes'
            WHEN qm = 5 THEN 'Alto valor, inactivos'
            WHEN rec <= 180 THEN 'Valor medio o bajo, recientes'
            ELSE 'Valor medio o bajo, inactivos' END AS segmento
FROM q;

CREATE TEMP TABLE pedido AS SELECT ROW_NUMBER() OVER (ORDER BY pedido_id) AS pedido_key, pedido_id FROM olist.pedidos;

CREATE TEMP TABLE hecho_ventas AS
SELECT p.pedido_key, v.fecha_compra::date AS fecha, v.estado, c.cliente_key, pr.producto_key, ve.vendedor_key, v.precio, v.flete
FROM olist.v_ventas v JOIN pedido p USING (pedido_id) JOIN dim_cliente c USING (cliente_unico_id)
JOIN dim_producto pr USING (producto_id) JOIN dim_vendedor ve USING (vendedor_id);

CREATE TEMP TABLE hecho_entregas AS
SELECT p.pedido_key AS entrega_key, e.fecha_compra::date AS fecha, e.estado, e.dias_entrega, e.dias_retraso, e.llego_tarde::int AS llego_tarde,
       CASE WHEN dias_retraso <= 0 THEN 'A tiempo' WHEN dias_retraso <= 3 THEN '1 a 3 días' WHEN dias_retraso <= 7 THEN '4 a 7 días'
            WHEN dias_retraso <= 14 THEN '8 a 14 días' ELSE 'Más de 14 días' END AS retraso,
       CASE WHEN dias_retraso <= 0 THEN 1 WHEN dias_retraso <= 3 THEN 2 WHEN dias_retraso <= 7 THEN 3 WHEN dias_retraso <= 14 THEN 4 ELSE 5 END AS retraso_orden,
       r.calificacion
FROM olist.v_entregas e JOIN pedido p USING (pedido_id) LEFT JOIN olist.resenas r USING (pedido_id);

\copy (SELECT * FROM dim_fecha ORDER BY 1) TO 'datos/dim_fecha.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy (SELECT * FROM dim_estado ORDER BY 1) TO 'datos/dim_estado.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy (SELECT * FROM dim_producto ORDER BY 1) TO 'datos/dim_producto.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy (SELECT * FROM dim_vendedor ORDER BY 1) TO 'datos/dim_vendedor.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy (SELECT * FROM dim_cliente ORDER BY 1) TO 'datos/dim_cliente.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy (SELECT * FROM hecho_ventas ORDER BY 1) TO 'datos/hecho_ventas.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy (SELECT * FROM hecho_entregas ORDER BY 1) TO 'datos/hecho_entregas.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

SELECT 'ventas' AS control, SUM(precio) = (SELECT SUM(precio) FROM olist.v_ventas) AND COUNT(*) = (SELECT COUNT(*) FROM olist.v_ventas) AS ok FROM hecho_ventas
UNION ALL SELECT 'entregas', COUNT(*) = (SELECT COUNT(*) FROM olist.v_entregas) FROM hecho_entregas
UNION ALL SELECT 'categorias sin nombre', COUNT(*) = 0 FROM dim_producto WHERE categoria IS NULL
UNION ALL SELECT 'estados completos', COUNT(*) = 0 FROM hecho_ventas LEFT JOIN dim_estado USING (estado) WHERE nombre_estado IS NULL;
