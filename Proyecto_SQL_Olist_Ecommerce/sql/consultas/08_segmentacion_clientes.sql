-- 8. ¿Qué clientes son más valiosos? Segmentación RFM (recencia, frecuencia, monto)
-- Casi todos compraron una vez, así que la frecuencia se separa en "una" o "varias" compras:
-- dividirla en quintiles repartiría al azar a clientes idénticos.
WITH rfm AS (
    SELECT cliente_unico_id,
           DATE '2018-08-31' - MAX(fecha_compra)::date AS recencia_dias,
           COUNT(DISTINCT pedido_id)                   AS frecuencia,
           SUM(precio)                                 AS monto
    FROM olist.v_ventas
    GROUP BY cliente_unico_id
),
puntajes AS (
    SELECT *, NTILE(5) OVER (ORDER BY monto, cliente_unico_id) AS quintil_monto
    FROM rfm
),
segmentos AS (
    SELECT *,
           CASE
               WHEN frecuencia >= 2                              THEN 'Recurrentes'
               WHEN quintil_monto = 5 AND recencia_dias <= 180   THEN 'Alto valor, recientes'
               WHEN quintil_monto = 5                            THEN 'Alto valor, inactivos'
               WHEN recencia_dias <= 180                         THEN 'Valor medio o bajo, recientes'
               ELSE                                                   'Valor medio o bajo, inactivos'
           END AS segmento
    FROM puntajes
)
SELECT segmento,
       COUNT(*)                                                    AS clientes,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)          AS pct_clientes,
       ROUND(AVG(monto), 2)                                        AS gasto_promedio,
       ROUND(100.0 * SUM(monto) / SUM(SUM(monto)) OVER (), 1)      AS pct_ventas,
       ROUND(AVG(recencia_dias))                                   AS recencia_promedio_dias
FROM segmentos
GROUP BY segmento
ORDER BY pct_ventas DESC;
