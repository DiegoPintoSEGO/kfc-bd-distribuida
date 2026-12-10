/* ============================================================================
   PASO 8 - PRUEBAS / DEMO (ejecutar en DIEGXAV)
   Sirve también como guion para la defensa. Ejecuta bloque por bloque
   (selecciona el bloque con el mouse y presiona F5).
   OJO: los bloques B crean pedidos reales en cada sede.
   ============================================================================ */
USE KFC_Master;
GO

/* A) Pedidos en vivo de las 3 sedes (antes de sincronizar: todos "PENDIENTE") */
SELECT region, COUNT(*) AS pedidos,
       SUM(CASE WHEN sincronizado = 0 THEN 1 ELSE 0 END) AS pendientes,
       SUM(monto) AS total
FROM dbo.vw_Pedidos_EnVivo
GROUP BY region;
GO

/* B) Registrar un pedido en cada región DESDE QUITO */
-- SIERRA (KFC_Sierra local) - consumidor final, débito
EXEC dbo.sp_RegistrarPedido
     @codigo_maquina = 'KIOSK-SIERRA-01', @id_modalidad = 1, @id_metodo_pago = 1,
     @items = N'[{"id_producto":43,"cantidad":1},{"id_producto":102,"cantidad":1}]',
     @marca_tarjeta = 'MASTERCARD', @tarjeta_enmascarada = '****4821',
     @detalle_personalizacion = N'Receta Original · Bebida Pepsi';

-- COSTA (AWS) - cliente NUEVO con factura, crédito
EXEC dbo.sp_RegistrarPedido
     @codigo_maquina = 'KIOSK-COSTA-01', @id_modalidad = 2, @id_metodo_pago = 2,
     @items = N'[{"id_producto":46,"cantidad":1},{"id_producto":96,"cantidad":2}]',
     @identificacion_cliente = '0929083012', @nombre_cliente = 'CARLOS RAMIREZ JARAMILLO',
     @telefono_cliente = '0991112233', @direccion_cliente = 'Cdla. Garzota, Guayaquil',
     @correo_cliente = 'cramirez@email.com', @marca_tarjeta = 'VISA', @tarjeta_enmascarada = '****7310';

-- ORIENTE (Azure) - cliente que YA existe, efectivo
EXEC dbo.sp_RegistrarPedido
     @codigo_maquina = 'KIOSK-ORIENTE-01', @id_modalidad = 1, @id_metodo_pago = 4,
     @items = N'[{"id_producto":44,"cantidad":2},{"id_producto":108,"cantidad":2}]',
     @identificacion_cliente = '1500456122';
GO

/* C) Desde Quito, consultar una ciudad de otra región (en vivo) */
EXEC dbo.sp_ConsultarCiudad N'TENA';
EXEC dbo.sp_ConsultarCiudad N'GUAYAQUIL';
GO

/* D) Sincronización nocturna: trae a KFC_Master todo lo pendiente de las 3 sedes */
EXEC dbo.sp_SincronizarTodo;
GO

/* E) Resultado en KFC_Master */
SELECT * FROM dbo.vw_Ventas_Consolidadas ORDER BY region;
SELECT TOP (10) * FROM dbo.LOG_SINCRONIZACION ORDER BY id_log DESC;

-- Facturas con su detalle ya copiadas en la Master
SELECT p.region_origen, p.numero_orden, cf.numero_factura, cf.nombre_cliente,
       d.descripcion, d.cantidad, d.total
FROM dbo.PEDIDO p
JOIN dbo.CABECERA_FACTURA cf ON cf.id_pedido = p.id_pedido
JOIN dbo.DETALLE_FACTURA d   ON d.id_factura = cf.id_factura
ORDER BY p.region_origen, p.id_pedido;
GO

/* F) Comprobar: ahora en las sedes ya no hay pendientes */
SELECT region, SUM(CASE WHEN sincronizado = 0 THEN 1 ELSE 0 END) AS pendientes
FROM dbo.vw_Pedidos_EnVivo
GROUP BY region;
GO
