-- 01. Estructura de la base de datos
-- crudo: copia fiel de los CSV, todo como texto. olist: tablas limpias, con tipos, llaves y reglas.

DROP SCHEMA IF EXISTS crudo CASCADE;
DROP SCHEMA IF EXISTS olist CASCADE;
CREATE SCHEMA crudo;
CREATE SCHEMA olist;

-- ---------- Datos crudos ----------
CREATE TABLE crudo.clientes   (customer_id text, customer_unique_id text, zip text, city text, state text);
CREATE TABLE crudo.pedidos    (order_id text, customer_id text, status text, purchase_ts text, approved_ts text,
                               carrier_ts text, delivered_ts text, estimated_ts text);
CREATE TABLE crudo.articulos  (order_id text, item_id text, product_id text, seller_id text, shipping_limit text,
                               price text, freight text);
CREATE TABLE crudo.pagos      (order_id text, sequential text, type text, installments text, value text);
CREATE TABLE crudo.resenas    (review_id text, order_id text, score text, title text, message text,
                               creation_ts text, answer_ts text);
CREATE TABLE crudo.productos  (product_id text, category text, name_len text, desc_len text, photos text,
                               weight_g text, length_cm text, height_cm text, width_cm text);
CREATE TABLE crudo.vendedores (seller_id text, zip text, city text, state text);
CREATE TABLE crudo.traduccion (category text, category_en text);

-- ---------- Tablas limpias ----------
-- Cada pedido genera un cliente_id nuevo; cliente_unico_id identifica a la persona.
CREATE TABLE olist.clientes (
    cliente_id        text PRIMARY KEY,
    cliente_unico_id  text NOT NULL,
    codigo_postal     text NOT NULL,          -- texto, para conservar los ceros iniciales
    ciudad            text NOT NULL,
    estado            char(2) NOT NULL
);

CREATE TABLE olist.vendedores (
    vendedor_id    text PRIMARY KEY,
    codigo_postal  text NOT NULL,
    ciudad         text NOT NULL,
    estado         char(2) NOT NULL
);

CREATE TABLE olist.productos (
    producto_id  text PRIMARY KEY,
    categoria    text NOT NULL,
    peso_g       integer
);

CREATE TABLE olist.pedidos (
    pedido_id         text PRIMARY KEY,
    cliente_id        text NOT NULL REFERENCES olist.clientes,
    estatus           text NOT NULL,
    fecha_compra      timestamp NOT NULL,
    fecha_entrega     timestamp,              -- nulo si aún no se ha entregado
    fecha_prometida   date NOT NULL
);

CREATE TABLE olist.articulos (
    pedido_id    text NOT NULL REFERENCES olist.pedidos,
    articulo_num integer NOT NULL,
    producto_id  text NOT NULL REFERENCES olist.productos,
    vendedor_id  text NOT NULL REFERENCES olist.vendedores,
    precio       numeric(10,2) NOT NULL CHECK (precio > 0),
    flete        numeric(10,2) NOT NULL CHECK (flete >= 0),
    PRIMARY KEY (pedido_id, articulo_num)
);

CREATE TABLE olist.pagos (
    pedido_id   text NOT NULL REFERENCES olist.pedidos,
    secuencia   integer NOT NULL,
    tipo        text NOT NULL,
    cuotas      integer NOT NULL,
    monto       numeric(10,2) NOT NULL CHECK (monto >= 0),
    PRIMARY KEY (pedido_id, secuencia)
);

-- Una reseña por pedido: la más reciente
CREATE TABLE olist.resenas (
    pedido_id     text PRIMARY KEY REFERENCES olist.pedidos,
    calificacion  smallint NOT NULL CHECK (calificacion BETWEEN 1 AND 5),
    fecha         timestamp NOT NULL
);
