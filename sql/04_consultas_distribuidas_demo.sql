/* ============================================================================
   04_consultas_distribuidas_demo.sql
   GUION DE CONSULTAS EN VIVO PARA DEFENSA EN CLASE (SSMS)
   Usando exactamente las 14 tablas del modelo relacional + 3 sucursales/maquinas
   ============================================================================ */

/* 1. VERIFICAR LAS 3 SUCURSALES Y 3 MAQUINAS INTERACTIVAS */
USE KFC_Sierra;
SELECT s.id_sucursal, s.region, s.codigo_local, s.nombre AS sucursal, s.ciudad,
       m.id_maquina, m.codigo AS maquina, m.ubicacion
FROM dbo.SUCURSAL s
INNER JOIN dbo.MAQUINA m ON s.id_sucursal = m.id_sucursal
ORDER BY s.id_sucursal;
GO

/* 2. VERIFICAR PEDIDOS DE HOY EN EL NODO LOCAL (AUN SIN ENVIAR A MASTER) */
SELECT
    p.id_pedido,
    p.region_nodo,
    p.numero_orden,
    p.fecha_hora,
    p.sincronizado,
    m.codigo AS maquina,
    s.nombre AS sucursal,
    pg.monto,
    mp.nombre AS metodo_pago,
    cf.numero_factura,
    cf.nombre_cliente
FROM dbo.PEDIDO p
INNER JOIN dbo.MAQUINA m ON p.id_maquina = m.id_maquina
INNER JOIN dbo.SUCURSAL s ON m.id_sucursal = s.id_sucursal
LEFT JOIN dbo.PAGO pg ON p.id_pedido = pg.id_pedido
LEFT JOIN dbo.METODO_PAGO mp ON pg.id_metodo_pago = mp.id_metodo_pago
LEFT JOIN dbo.CABECERA_FACTURA cf ON p.id_pedido = cf.id_pedido
WHERE p.sincronizado = 0
ORDER BY p.id_pedido DESC;
GO

/* 3. VERIFICAR ESTADO ACTUAL EN KFC_Master ANTES DE LA NOCHE */
SELECT COUNT(*) AS pedidos_en_master FROM KFC_Master.dbo.PEDIDO;
GO

/* 4. DISPARAR MANUALMENTE LA SINCRONIZACION NOCTURNA (SIMULANDO 23:59 PM) */
USE KFC_Master;
EXEC dbo.sp_SincronizarTodo;   -- trae a KFC_Master lo pendiente de SIERRA, COSTA y ORIENTE
GO

/* 5. CONSULTA CONSOLIDADA EN KFC_Master POR LAS 3 REGIONES / SUCURSALES */
SELECT
    p.region_origen AS Region,
    s.nombre AS Sucursal,
    m.codigo AS Maquina,
    COUNT(*) AS Total_Pedidos,
    ISNULL(SUM(pg.monto), 0) AS Ventas_Totales_USD,
    MAX(p.fecha_hora) AS Ultimo_Pedido
FROM KFC_Master.dbo.PEDIDO p
INNER JOIN KFC_Master.dbo.MAQUINA m ON p.id_maquina = m.id_maquina
INNER JOIN KFC_Master.dbo.SUCURSAL s ON m.id_sucursal = s.id_sucursal
LEFT JOIN KFC_Master.dbo.PAGO pg ON p.id_pedido = pg.id_pedido
GROUP BY p.region_origen, s.nombre, m.codigo
ORDER BY Ventas_Totales_USD DESC;
GO

/* 6. FACTURAS ELECTRONICAS SRI CONSOLIDADAS EN MASTER */
SELECT TOP 10
    p.region_origen,
    p.numero_orden,
    cf.numero_factura,
    cf.identificacion_cliente,
    cf.nombre_cliente,
    pg.monto,
    mp.nombre AS metodo_pago
FROM KFC_Master.dbo.CABECERA_FACTURA cf
INNER JOIN KFC_Master.dbo.PEDIDO p ON cf.id_pedido = p.id_pedido
INNER JOIN KFC_Master.dbo.PAGO pg ON p.id_pedido = pg.id_pedido
INNER JOIN KFC_Master.dbo.METODO_PAGO mp ON pg.id_metodo_pago = mp.id_metodo_pago
ORDER BY cf.id_factura DESC;
GO

/* 7. TOP PRODUCTOS VENDIDOS EN TODO EL PAIS (KFC_Master) */
SELECT TOP 10
    pr.nombre AS Producto,
    SUM(df.cantidad) AS Unidades_Vendidas,
    SUM(df.total) AS Total_Facturado_USD
FROM KFC_Master.dbo.DETALLE_FACTURA df
INNER JOIN KFC_Master.dbo.PRODUCTO pr ON df.id_producto = pr.id_producto
GROUP BY pr.nombre
ORDER BY Unidades_Vendidas DESC;
GO
