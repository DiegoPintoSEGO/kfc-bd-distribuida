/* ============================================================================
   01_preparar_nodo_local.sql
   Prepara un nodo regional (SIERRA = Local SSMS | COSTA = AWS | ORIENTE = Azure)
   respetando el modelo original de 14 tablas y reduciendo estrictamente a:
     - 3 Sucursales (1 por region: Quito Iñaquito, Guayaquil Mall del Sol, Tena)
     - 3 Maquinas interactivas (KIOSK-SIERRA-01, KIOSK-COSTA-01, KIOSK-ORIENTE-01)
   Es 100% idempotente y debe ejecutarse con UTF-8 (-f 65001 en sqlcmd).
   ============================================================================ */

SET NOCOUNT ON;
GO

/* Cambiar a 'COSTA' en AWS o 'ORIENTE' en Azure cuando despliegues los otros nodos */
DECLARE @RegionDeEsteNodo VARCHAR(20) = 'SIERRA';

/* 1. Extender SUCURSAL con region geografica */
IF COL_LENGTH('dbo.SUCURSAL', 'region') IS NULL
    ALTER TABLE dbo.SUCURSAL ADD region VARCHAR(20) NULL;
GO

/* 2. Extender PEDIDO con control de nodo y sincronizacion nocturna */
IF COL_LENGTH('dbo.PEDIDO', 'region_nodo') IS NULL
BEGIN
    ALTER TABLE dbo.PEDIDO
        ADD region_nodo VARCHAR(20) NOT NULL
            CONSTRAINT DF_PEDIDO_region_nodo DEFAULT ('SIERRA');
END
IF COL_LENGTH('dbo.PEDIDO', 'sincronizado') IS NULL
BEGIN
    ALTER TABLE dbo.PEDIDO
        ADD sincronizado BIT NOT NULL
            CONSTRAINT DF_PEDIDO_sincronizado DEFAULT (0);
END
IF COL_LENGTH('dbo.PEDIDO', 'fecha_sincronizacion') IS NULL
    ALTER TABLE dbo.PEDIDO ADD fecha_sincronizacion DATETIME2(0) NULL;
IF COL_LENGTH('dbo.PEDIDO', 'detalle_personalizacion') IS NULL
    ALTER TABLE dbo.PEDIDO ADD detalle_personalizacion NVARCHAR(MAX) NULL;
GO

/* 3. Corregir longitud de DETALLE_FACTURA.descripcion (100 -> 250) para evitar truncamientos */
ALTER TABLE dbo.DETALLE_FACTURA ALTER COLUMN descripcion VARCHAR(250);
GO

/* 4. Asegurar las 3 UNICAS sucursales oficiales (1 por region) con UTF-8 limpio */
UPDATE dbo.SUCURSAL
SET codigo_establecimiento = N'001',
    codigo_local = N'KFC-CCI',
    nombre = N'KFC Centro Comercial Iñaquito',
    provincia = N'PICHINCHA',
    ciudad = N'QUITO',
    parroquia = N'IÑAQUITO',
    direccion = N'Av. Amazonas y Av. Naciones Unidas, CC Iñaquito Local 120',
    telefono = N'022924100',
    estado = N'ACTIVA',
    region = 'SIERRA'
WHERE id_sucursal = 1;

UPDATE dbo.SUCURSAL
SET codigo_establecimiento = N'002',
    codigo_local = N'KFC-MSOL',
    nombre = N'KFC Mall del Sol',
    provincia = N'GUAYAS',
    ciudad = N'GUAYAQUIL',
    parroquia = N'TARQUI',
    direccion = N'Av. Joaquín Orrantia y Juan Tanca Marengo, Mall del Sol Local P-15',
    telefono = N'042082100',
    estado = N'ACTIVA',
    region = 'COSTA'
WHERE id_sucursal = 2;

UPDATE dbo.SUCURSAL
SET codigo_establecimiento = N'003',
    codigo_local = N'KFC-TENA',
    nombre = N'KFC Tena Amazónico',
    provincia = N'NAPO',
    ciudad = N'TENA',
    parroquia = N'TENA',
    direccion = N'Av. 15 de Noviembre y Juan Montalvo, Plaza Tena Local 4',
    telefono = N'062886100',
    estado = N'ACTIVA',
    region = 'ORIENTE'
WHERE id_sucursal = 3;
GO

/* 5. Asegurar las 3 UNICAS maquinas interactivas (1 por sucursal/region) */
UPDATE dbo.MAQUINA
SET id_sucursal = 1,
    codigo = N'KIOSK-SIERRA-01',
    ubicacion = N'Tótem Interactivo Sierra · PC Local SSMS',
    estado = N'OPERATIVA'
WHERE id_maquina = 1;

UPDATE dbo.MAQUINA
SET id_sucursal = 2,
    codigo = N'KIOSK-COSTA-01',
    ubicacion = N'Tótem Interactivo Costa · AWS EC2',
    estado = N'OPERATIVA'
WHERE id_maquina = 2;

UPDATE dbo.MAQUINA
SET id_sucursal = 3,
    codigo = N'KIOSK-ORIENTE-01',
    ubicacion = N'Tótem Interactivo Oriente · Azure VM',
    estado = N'OPERATIVA'
WHERE id_maquina = 3;
GO

/* 6. Reasignar pedidos historicos del nodo al id_maquina = 1 (Sierra Local)
      y limpiar las sucursales/maquinas sobrantes (> 3) */
UPDATE dbo.PEDIDO
SET id_maquina = 1,
    region_nodo = 'SIERRA',
    sincronizado = 1,
    fecha_sincronizacion = ISNULL(fecha_sincronizacion, fecha_hora)
WHERE id_pedido <= 35;

UPDATE dbo.PEDIDO
SET id_maquina = CASE
    WHEN region_nodo = 'COSTA' THEN 2
    WHEN region_nodo = 'ORIENTE' THEN 3
    ELSE 1
END
WHERE id_maquina > 3;

DELETE FROM dbo.MAQUINA WHERE id_maquina > 3;
DELETE FROM dbo.SUCURSAL WHERE id_sucursal > 3;

DBCC CHECKIDENT ('dbo.MAQUINA', RESEED, 3);
DBCC CHECKIDENT ('dbo.SUCURSAL', RESEED, 3);
GO

/* 7. Asegurar metodo de pago EFECTIVO EN CAJA */
IF NOT EXISTS (SELECT 1 FROM dbo.METODO_PAGO WHERE UPPER(nombre) LIKE N'%EFECTIVO%')
BEGIN
    INSERT INTO dbo.METODO_PAGO (nombre, activo) VALUES (N'EFECTIVO EN CAJA', 1);
END
GO

/* 8. Extender CATEGORIA y PRODUCTO con columnas visuales del kiosko */
IF COL_LENGTH('dbo.CATEGORIA', 'slug') IS NULL
    ALTER TABLE dbo.CATEGORIA ADD slug VARCHAR(80) NULL;
IF COL_LENGTH('dbo.CATEGORIA', 'imagen_url') IS NULL
    ALTER TABLE dbo.CATEGORIA ADD imagen_url VARCHAR(300) NULL;
IF COL_LENGTH('dbo.CATEGORIA', 'orden_visual') IS NULL
    ALTER TABLE dbo.CATEGORIA ADD orden_visual INT NOT NULL CONSTRAINT DF_CATEGORIA_orden DEFAULT (99);
GO

IF COL_LENGTH('dbo.PRODUCTO', 'codigo_externo') IS NULL
    ALTER TABLE dbo.PRODUCTO ADD codigo_externo VARCHAR(40) NULL;
IF COL_LENGTH('dbo.PRODUCTO', 'imagen_url') IS NULL
    ALTER TABLE dbo.PRODUCTO ADD imagen_url VARCHAR(300) NULL;
IF COL_LENGTH('dbo.PRODUCTO', 'precio_anterior') IS NULL
    ALTER TABLE dbo.PRODUCTO ADD precio_anterior DECIMAL(10,2) NULL;
IF COL_LENGTH('dbo.PRODUCTO', 'badge') IS NULL
    ALTER TABLE dbo.PRODUCTO ADD badge VARCHAR(50) NULL;
GO

PRINT 'Nodo local actualizado: exactamente 3 sucursales y 3 maquinas configuradas.';
GO
