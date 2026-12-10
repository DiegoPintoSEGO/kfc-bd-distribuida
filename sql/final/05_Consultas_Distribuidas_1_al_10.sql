/* =====================================================================
   KFC ECUADOR - BASE DE DATOS DISTRIBUIDA
   10 CONSULTAS DISTRIBUIDAS
   Ejecutar en: DIEGXAV  (SQL Server local, Sierra / Quito)
   Sedes:  SIERRA  -> KFC_Sierra (local)
           COSTA   -> AWS_COSTA.KFC_Costa      (AWS RDS)
           ORIENTE -> AZURE_AMAZONIA.KFC_Amazonia (Azure SQL)
           MASTER  -> KFC_Master (consolidado, sincronización PULL)
   Tip: selecciona un bloque y presiona F5 para ejecutar solo esa consulta.
   ===================================================================== */
USE KFC_Master;
GO

/* =====================================================================
   1) PEDIDOS EN VIVO DE LAS 3 SEDES
      Cuántos pedidos hay en cada región y cuántos faltan sincronizar
   ===================================================================== */
SELECT region,
       COUNT(*) AS pedidos,
       SUM(CASE WHEN sincronizado = 0 THEN 1 ELSE 0 END) AS pendientes,
       SUM(monto) AS total
FROM dbo.vw_Pedidos_EnVivo
GROUP BY region;
GO

/* =====================================================================
   2) ÚLTIMOS 15 PEDIDOS DE TODO EL PAÍS (en vivo)
   ===================================================================== */
SELECT TOP (15) region, ciudad, sucursal, numero_orden, fecha_hora,
       CASE sincronizado WHEN 1 THEN 'SI' ELSE 'PENDIENTE' END AS en_master,
       metodo_pago, monto, numero_factura, nombre_cliente
FROM dbo.vw_Pedidos_EnVivo
ORDER BY fecha_hora DESC;
GO

/* =====================================================================
   3) VENTAS YA CONSOLIDADAS EN KFC_MASTER
   ===================================================================== */
SELECT * FROM dbo.vw_Ventas_Consolidadas ORDER BY region;
GO

/* =====================================================================
   4) HISTORIAL DE SINCRONIZACIONES (últimas 10)
   ===================================================================== */
SELECT TOP (10) * FROM dbo.LOG_SINCRONIZACION ORDER BY id_log DESC;
GO

/* =====================================================================
   5) FACTURAS DE HOY CON SU DETALLE DE PRODUCTOS (ya en la Master)
   ===================================================================== */
SELECT p.region_origen, p.numero_orden, cf.numero_factura, cf.nombre_cliente,
       d.descripcion, d.cantidad, d.total
FROM dbo.PEDIDO p
JOIN dbo.CABECERA_FACTURA cf ON cf.id_pedido = p.id_pedido
JOIN dbo.DETALLE_FACTURA d   ON d.id_factura = cf.id_factura
WHERE CAST(p.fecha_hora AS DATE) = CAST(GETDATE() AS DATE)
ORDER BY p.region_origen, p.id_pedido;
GO

/* =====================================================================
   6) CLIENTES REGISTRADOS EN CADA SEDE (en vivo, nombres de 4 partes)
      servidor.base.esquema.tabla  -> local + AWS + Azure en una consulta
   ===================================================================== */
SELECT 'SIERRA' AS region, 'SQL Server local' AS servidor, COUNT(*) AS clientes_registrados
FROM KFC_Sierra.dbo.CLIENTE
WHERE identificacion <> '9999999999999'
UNION ALL
SELECT 'COSTA', 'AWS RDS', COUNT(*)
FROM AWS_COSTA.KFC_Costa.dbo.CLIENTE
WHERE identificacion <> '9999999999999'
UNION ALL
SELECT 'ORIENTE', 'Azure SQL', COUNT(*)
FROM AZURE_AMAZONIA.KFC_Amazonia.dbo.CLIENTE
WHERE identificacion <> '9999999999999';
GO

/* =====================================================================
   7) VENTAS POR MÉTODO DE PAGO EN CADA REGIÓN (con porcentaje)
   ===================================================================== */
SELECT p.region_origen AS region,
       mp.nombre       AS metodo_pago,
       COUNT(*)        AS pedidos,
       SUM(pg.monto)   AS total_vendido,
       CAST(100.0 * SUM(pg.monto) / SUM(SUM(pg.monto)) OVER (PARTITION BY p.region_origen)
            AS DECIMAL(5,2)) AS porcentaje_region
FROM dbo.PEDIDO p
JOIN dbo.PAGO pg        ON pg.id_pedido      = p.id_pedido
JOIN dbo.METODO_PAGO mp ON mp.id_metodo_pago = pg.id_metodo_pago
GROUP BY p.region_origen, mp.nombre
ORDER BY p.region_origen, total_vendido DESC;
GO

/* =====================================================================
   8) TOP 10 CLIENTES QUE MÁS HAN GASTADO EN TODO EL PAÍS
      (sin consumidor final) y en cuántas regiones compraron
   ===================================================================== */
SELECT TOP (10)
       cf.identificacion_cliente       AS identificacion,
       cf.nombre_cliente               AS cliente,
       COUNT(*)                        AS pedidos,
       SUM(pg.monto)                   AS total_gastado,
       CAST(AVG(pg.monto) AS DECIMAL(10,2)) AS gasto_promedio,
       COUNT(DISTINCT p.region_origen) AS regiones_donde_compro,
       MAX(p.fecha_hora)               AS ultima_compra
FROM dbo.PEDIDO p
JOIN dbo.CABECERA_FACTURA cf ON cf.id_pedido = p.id_pedido
JOIN dbo.PAGO pg             ON pg.id_pedido = p.id_pedido
WHERE cf.identificacion_cliente <> '9999999999999'
GROUP BY cf.identificacion_cliente, cf.nombre_cliente
ORDER BY total_gastado DESC;
GO

/* =====================================================================
   9) RESUMEN ECONÓMICO POR REGIÓN
      Total, IVA, subtotal, ticket promedio, pedido mayor/menor y modalidad
   ===================================================================== */
WITH iva_pedido AS (
    SELECT cf.id_pedido, SUM(d.iva_15) AS iva
    FROM dbo.CABECERA_FACTURA cf
    JOIN dbo.DETALLE_FACTURA d ON d.id_factura = cf.id_factura
    GROUP BY cf.id_pedido
)
SELECT p.region_origen                         AS region,
       COUNT(*)                                AS pedidos,
       SUM(pg.monto)                           AS total_vendido,
       SUM(ISNULL(i.iva, 0))                   AS iva_15_recaudado,
       SUM(pg.monto) - SUM(ISNULL(i.iva, 0))   AS subtotal_sin_iva,
       CAST(AVG(pg.monto) AS DECIMAL(10,2))    AS ticket_promedio,
       MAX(pg.monto)                           AS pedido_mayor,
       MIN(pg.monto)                           AS pedido_menor,
       SUM(CASE WHEN p.id_modalidad = 1 THEN 1 ELSE 0 END) AS comer_en_local,
       SUM(CASE WHEN p.id_modalidad = 2 THEN 1 ELSE 0 END) AS para_llevar
FROM dbo.PEDIDO p
JOIN dbo.PAGO pg       ON pg.id_pedido = p.id_pedido
LEFT JOIN iva_pedido i ON i.id_pedido  = p.id_pedido
GROUP BY p.region_origen
ORDER BY total_vendido DESC;
GO

/* =====================================================================
   10) AUDITORÍA DISTRIBUIDA: ¿cuadran las sedes con la Master?
       Compara EN VIVO lo que hay en cada sede contra lo consolidado
   ===================================================================== */
WITH en_sedes AS (
    SELECT region, COUNT(*) AS pedidos, SUM(monto) AS monto
    FROM dbo.vw_Pedidos_EnVivo
    GROUP BY region
),
en_master AS (
    SELECT p.region_origen AS region, COUNT(*) AS pedidos, SUM(pg.monto) AS monto
    FROM dbo.PEDIDO p
    LEFT JOIN dbo.PAGO pg ON pg.id_pedido = p.id_pedido
    GROUP BY p.region_origen
)
SELECT s.region,
       s.pedidos                        AS pedidos_en_sede,
       ISNULL(m.pedidos, 0)             AS pedidos_en_master,
       s.pedidos - ISNULL(m.pedidos, 0) AS diferencia,
       s.monto                          AS monto_en_sede,
       ISNULL(m.monto, 0)               AS monto_en_master,
       CASE WHEN s.pedidos = ISNULL(m.pedidos, 0)
            THEN 'CUADRA' ELSE 'FALTA SINCRONIZAR' END AS estado
FROM en_sedes s
LEFT JOIN en_master m ON m.region = s.region
ORDER BY s.region;
GO

/* =====================================================================
   EXTRA (opcional) - TOP 5 PRODUCTOS MÁS VENDIDOS EN CADA REGIÓN
   ===================================================================== */
WITH ventas_producto AS (
    SELECT p.region_origen,
           pr.nombre       AS producto,
           SUM(d.cantidad) AS unidades,
           SUM(d.total)    AS ventas,
           ROW_NUMBER() OVER (PARTITION BY p.region_origen
                              ORDER BY SUM(d.cantidad) DESC, SUM(d.total) DESC) AS puesto
    FROM dbo.PEDIDO p
    JOIN dbo.CABECERA_FACTURA cf ON cf.id_pedido   = p.id_pedido
    JOIN dbo.DETALLE_FACTURA d   ON d.id_factura   = cf.id_factura
    JOIN dbo.PRODUCTO pr         ON pr.id_producto = d.id_producto
    GROUP BY p.region_origen, pr.nombre
)
SELECT region_origen AS region, puesto, producto, unidades, ventas
FROM ventas_producto
WHERE puesto <= 5
ORDER BY region_origen, puesto;
GO
