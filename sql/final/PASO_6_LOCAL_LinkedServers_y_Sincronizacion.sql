/* ============================================================================
   PASO 6 - Linked servers + sincronización PULL hacia KFC_Master
   Ejecutar en DIEGXAV (SQL Server local) después de los pasos 1 a 5.

   Basado en 03_Sync_Pull_Desde_AWS_y_Azure_a_Master.sql de tu compañero,
   con estas correcciones:
     1. Ahora también copia DETALLE_FACTURA y COMPROBANTE_PAGO (antes las
        facturas llegaban a KFC_Master sin productos).
     2. El cliente se busca de nuevo en cada pedido (antes se podía quedar
        con el cliente del pedido anterior).
     3. Cada pedido se copia dentro de su propia transacción: o se copia
        completo o no se copia; recién después se marca sincronizado = 1.
     4. La máquina se busca por su CÓDIGO (KIOSK-COSTA-01...) y no por id.
     5. También sincroniza la SIERRA (KFC_Sierra, en este mismo servidor).
     6. El log registra solo los pedidos realmente copiados y los errores.
     7. sp_SincronizarTodo ejecuta las 3 regiones; si una nube no responde,
        las otras se sincronizan igual.
     8. Las tablas temporales usan COLLATE DATABASE_DEFAULT (tempdb tiene otra
        intercalación que KFC_Master y daba 'collation conflict').

   ANTES DE EJECUTAR: reemplaza <<PASSWORD_AWS>> y <<PASSWORD_AZURE>>.
   Se puede volver a ejecutar sin problema.
   ============================================================================ */

USE master;
GO

/* ======================== 1. LINKED SERVERS ======================== */
DECLARE @srv_aws   NVARCHAR(256) = N'kfc-costa.ctuqcm82yfon.us-east-2.rds.amazonaws.com,1433';
DECLARE @user_aws  NVARCHAR(128) = N'admin';
DECLARE @pwd_aws   NVARCHAR(128) = N'<<PASSWORD_AWS>>';        -- CAMBIAR AQUÍ

DECLARE @srv_az    NVARCHAR(256) = N'kfcamazonia-dpinto.database.windows.net,1433';
DECLARE @db_az     NVARCHAR(128) = N'KFC_Amazonia';
DECLARE @user_az   NVARCHAR(128) = N'dpinto';
DECLARE @pwd_az    NVARCHAR(128) = N'<<PASSWORD_AZURE>>';      -- CAMBIAR AQUÍ

DECLARE @prov SYSNAME = N'MSOLEDBSQL';
CREATE TABLE #prov (nombre SYSNAME, parse_name NVARCHAR(255) COLLATE DATABASE_DEFAULT, descripcion NVARCHAR(255) COLLATE DATABASE_DEFAULT);
INSERT INTO #prov EXEC master.dbo.xp_enum_oledb_providers;
IF NOT EXISTS (SELECT 1 FROM #prov WHERE nombre = N'MSOLEDBSQL')
   AND EXISTS (SELECT 1 FROM #prov WHERE nombre = N'SQLNCLI11')
    SET @prov = N'SQLNCLI11';
DROP TABLE #prov;
PRINT 'Proveedor usado: ' + @prov;

IF EXISTS (SELECT 1 FROM sys.servers WHERE name = N'AWS_COSTA')
    EXEC sp_dropserver @server = N'AWS_COSTA', @droplogins = 'droplogins';
IF EXISTS (SELECT 1 FROM sys.servers WHERE name = N'AZURE_AMAZONIA')
    EXEC sp_dropserver @server = N'AZURE_AMAZONIA', @droplogins = 'droplogins';

EXEC sp_addlinkedserver @server = N'AWS_COSTA', @srvproduct = N'', @provider = @prov,
     @datasrc = @srv_aws, @catalog = N'KFC_Costa', @provstr = N'Encrypt=yes;TrustServerCertificate=yes;';
EXEC sp_addlinkedsrvlogin @rmtsrvname = N'AWS_COSTA', @useself = N'False', @locallogin = NULL,
     @rmtuser = @user_aws, @rmtpassword = @pwd_aws;
EXEC sp_serveroption N'AWS_COSTA', N'rpc', N'true';
EXEC sp_serveroption N'AWS_COSTA', N'rpc out', N'true';
EXEC sp_serveroption N'AWS_COSTA', N'remote proc transaction promotion', N'false';
EXEC sp_serveroption N'AWS_COSTA', N'connect timeout', N'60';
EXEC sp_serveroption N'AWS_COSTA', N'query timeout', N'120';

EXEC sp_addlinkedserver @server = N'AZURE_AMAZONIA', @srvproduct = N'', @provider = @prov,
     @datasrc = @srv_az, @catalog = @db_az, @provstr = N'Encrypt=yes;TrustServerCertificate=no;';
EXEC sp_addlinkedsrvlogin @rmtsrvname = N'AZURE_AMAZONIA', @useself = N'False', @locallogin = NULL,
     @rmtuser = @user_az, @rmtpassword = @pwd_az;
EXEC sp_serveroption N'AZURE_AMAZONIA', N'rpc', N'true';
EXEC sp_serveroption N'AZURE_AMAZONIA', N'rpc out', N'true';
EXEC sp_serveroption N'AZURE_AMAZONIA', N'remote proc transaction promotion', N'false';
EXEC sp_serveroption N'AZURE_AMAZONIA', N'connect timeout', N'90';
EXEC sp_serveroption N'AZURE_AMAZONIA', N'query timeout', N'120';
GO

EXEC sp_testlinkedserver N'AWS_COSTA';
PRINT 'AWS_COSTA: conexión OK';
GO
EXEC sp_testlinkedserver N'AZURE_AMAZONIA';
PRINT 'AZURE_AMAZONIA: conexión OK';
GO

/* ======================== 2. SINCRONIZACIÓN ======================== */
USE KFC_Master;
GO

-- El procedimiento anterior de tu compañero se reemplaza por este
DROP PROCEDURE IF EXISTS dbo.sp_SincronizarDesdeLinkedServer;
GO

CREATE OR ALTER PROCEDURE dbo.sp_SincronizarRegion
    @Region VARCHAR(20)          -- 'SIERRA', 'COSTA' u 'ORIENTE'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @src NVARCHAR(300) = CASE @Region
        WHEN 'SIERRA'  THEN N'[KFC_Sierra]'
        WHEN 'COSTA'   THEN N'[AWS_COSTA].[KFC_Costa]'
        WHEN 'ORIENTE' THEN N'[AZURE_AMAZONIA].[KFC_Amazonia]'
    END;
    IF @src IS NULL
        THROW 50100, N'Región no válida. Use SIERRA, COSTA u ORIENTE.', 1;

    DECLARE @sql NVARCHAR(MAX);

    ------------------------------------------------------------ 1. Traer pendientes
    CREATE TABLE #Ped (
        id_pedido INT PRIMARY KEY, codigo_maquina VARCHAR(20) COLLATE DATABASE_DEFAULT, id_modalidad INT,
        numero_orden VARCHAR(10) COLLATE DATABASE_DEFAULT, fecha_hora DATETIME2(0), estado_pedido VARCHAR(20) COLLATE DATABASE_DEFAULT,
        detalle_personalizacion NVARCHAR(MAX) COLLATE DATABASE_DEFAULT);

    CREATE TABLE #Pago (
        id_pedido INT, id_metodo_pago INT, monto DECIMAL(10,2), fecha_hora DATETIME2(0), estado VARCHAR(20) COLLATE DATABASE_DEFAULT);

    CREATE TABLE #Comp (
        id_pedido INT, nombre_comercial VARCHAR(50) COLLATE DATABASE_DEFAULT, ruc_comercio VARCHAR(13) COLLATE DATABASE_DEFAULT, direccion_comercio VARCHAR(200) COLLATE DATABASE_DEFAULT,
        telefono_comercio VARCHAR(20) COLLATE DATABASE_DEFAULT, ciudad VARCHAR(50) COLLATE DATABASE_DEFAULT, marca_tarjeta VARCHAR(30) COLLATE DATABASE_DEFAULT, adquirente VARCHAR(30) COLLATE DATABASE_DEFAULT,
        tarjeta_enmascarada VARCHAR(20) COLLATE DATABASE_DEFAULT, lote VARCHAR(20) COLLATE DATABASE_DEFAULT, referencia VARCHAR(30) COLLATE DATABASE_DEFAULT, codigo_comercio VARCHAR(20) COLLATE DATABASE_DEFAULT,
        codigo_terminal VARCHAR(20) COLLATE DATABASE_DEFAULT, tienda VARCHAR(10) COLLATE DATABASE_DEFAULT, canal VARCHAR(20) COLLATE DATABASE_DEFAULT, fecha_hora DATETIME2(0),
        base_consumo_15 DECIMAL(10,2), base_consumo_0 DECIMAL(10,2), subtotal_consumo DECIMAL(10,2),
        iva DECIMAL(10,2), total DECIMAL(10,2), nombre_cliente VARCHAR(100) COLLATE DATABASE_DEFAULT);

    CREATE TABLE #Cab (
        id_pedido INT, id_tipo INT, numero_factura VARCHAR(20) COLLATE DATABASE_DEFAULT, numero_comprobante VARCHAR(20) COLLATE DATABASE_DEFAULT,
        clave_acceso VARCHAR(49) COLLATE DATABASE_DEFAULT, transaccion VARCHAR(20) COLLATE DATABASE_DEFAULT, codigo_local VARCHAR(10) COLLATE DATABASE_DEFAULT, fecha_emision DATETIME2(0),
        ambiente VARCHAR(20) COLLATE DATABASE_DEFAULT, tipo_emision VARCHAR(20) COLLATE DATABASE_DEFAULT, identificacion_cliente VARCHAR(13) COLLATE DATABASE_DEFAULT, nombre_cliente VARCHAR(100) COLLATE DATABASE_DEFAULT,
        telefono_cliente VARCHAR(20) COLLATE DATABASE_DEFAULT, direccion_cliente VARCHAR(150) COLLATE DATABASE_DEFAULT, correo_cliente VARCHAR(100) COLLATE DATABASE_DEFAULT, cajero VARCHAR(20) COLLATE DATABASE_DEFAULT,
        cli_ident VARCHAR(13) COLLATE DATABASE_DEFAULT, cli_tipo VARCHAR(10) COLLATE DATABASE_DEFAULT, cli_nombre VARCHAR(100) COLLATE DATABASE_DEFAULT, cli_tel VARCHAR(20) COLLATE DATABASE_DEFAULT,
        cli_dir VARCHAR(150) COLLATE DATABASE_DEFAULT, cli_correo VARCHAR(100) COLLATE DATABASE_DEFAULT);

    CREATE TABLE #Det (
        id_pedido INT, id_producto INT, cantidad INT, descripcion VARCHAR(250) COLLATE DATABASE_DEFAULT, precio_unitario DECIMAL(12,4),
        valor DECIMAL(12,4), descuento DECIMAL(10,2), subtotal_sin_impuestos DECIMAL(10,2),
        subtotal_iva_15 DECIMAL(10,2), iva_15 DECIMAL(10,2), total DECIMAL(10,2), forma_pago VARCHAR(50) COLLATE DATABASE_DEFAULT);

    SET @sql = N'SELECT p.id_pedido, m.codigo, p.id_modalidad, p.numero_orden, p.fecha_hora, p.estado_pedido, p.detalle_personalizacion
                 FROM ' + @src + N'.dbo.PEDIDO p JOIN ' + @src + N'.dbo.MAQUINA m ON m.id_maquina = p.id_maquina
                 WHERE p.sincronizado = 0';
    INSERT INTO #Ped EXEC sp_executesql @sql;

    IF NOT EXISTS (SELECT 1 FROM #Ped)
    BEGIN
        SELECT @Region AS region, 0 AS pedidos_copiados, 0 AS errores, CAST(0 AS DECIMAL(12,2)) AS monto, 'SIN_PENDIENTES' AS estado;
        RETURN;
    END

    SET @sql = N'SELECT pg.id_pedido, pg.id_metodo_pago, pg.monto, pg.fecha_hora, pg.estado
                 FROM ' + @src + N'.dbo.PAGO pg JOIN ' + @src + N'.dbo.PEDIDO p ON p.id_pedido = pg.id_pedido
                 WHERE p.sincronizado = 0';
    INSERT INTO #Pago EXEC sp_executesql @sql;

    SET @sql = N'SELECT pg.id_pedido, c.nombre_comercial, c.ruc_comercio, c.direccion_comercio, c.telefono_comercio, c.ciudad,
                        c.marca_tarjeta, c.adquirente, c.tarjeta_enmascarada, c.lote, c.referencia, c.codigo_comercio,
                        c.codigo_terminal, c.tienda, c.canal, c.fecha_hora, c.base_consumo_15, c.base_consumo_0,
                        c.subtotal_consumo, c.iva, c.total, c.nombre_cliente
                 FROM ' + @src + N'.dbo.COMPROBANTE_PAGO c
                 JOIN ' + @src + N'.dbo.PAGO pg ON pg.id_pago = c.id_pago
                 JOIN ' + @src + N'.dbo.PEDIDO p ON p.id_pedido = pg.id_pedido
                 WHERE p.sincronizado = 0';
    INSERT INTO #Comp EXEC sp_executesql @sql;

    SET @sql = N'SELECT cf.id_pedido, cf.id_tipo, cf.numero_factura, cf.numero_comprobante, cf.clave_acceso, cf.transaccion,
                        cf.codigo_local, cf.fecha_emision, cf.ambiente, cf.tipo_emision, cf.identificacion_cliente,
                        cf.nombre_cliente, cf.telefono_cliente, cf.direccion_cliente, cf.correo_cliente, cf.cajero,
                        cl.identificacion, cl.tipo_identificacion, cl.nombre, cl.telefono, cl.direccion, cl.correo
                 FROM ' + @src + N'.dbo.CABECERA_FACTURA cf
                 JOIN ' + @src + N'.dbo.PEDIDO p ON p.id_pedido = cf.id_pedido
                 LEFT JOIN ' + @src + N'.dbo.CLIENTE cl ON cl.id_cliente = cf.id_cliente
                 WHERE p.sincronizado = 0';
    INSERT INTO #Cab EXEC sp_executesql @sql;

    SET @sql = N'SELECT cf.id_pedido, d.id_producto, d.cantidad, d.descripcion, d.precio_unitario, d.valor, d.descuento,
                        d.subtotal_sin_impuestos, d.subtotal_iva_15, d.iva_15, d.total, d.forma_pago
                 FROM ' + @src + N'.dbo.DETALLE_FACTURA d
                 JOIN ' + @src + N'.dbo.CABECERA_FACTURA cf ON cf.id_factura = d.id_factura
                 JOIN ' + @src + N'.dbo.PEDIDO p ON p.id_pedido = cf.id_pedido
                 WHERE p.sincronizado = 0';
    INSERT INTO #Det EXEC sp_executesql @sql;

    ------------------------------------------------------------ 2. Copiar pedido por pedido
    DECLARE @ok INT = 0, @yaExistian INT = 0, @errores INT = 0, @monto DECIMAL(12,2) = 0,
            @ultimoError NVARCHAR(300) = NULL;
    DECLARE @id INT, @idMaq INT, @idCli INT, @idPedM INT, @idPagM INT, @idFacM INT,
            @ident VARCHAR(13), @upd NVARCHAR(MAX), @ahora DATETIME2(0);

    DECLARE cur CURSOR LOCAL FAST_FORWARD FOR SELECT id_pedido FROM #Ped ORDER BY id_pedido;
    OPEN cur;
    FETCH NEXT FROM cur INTO @id;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        BEGIN TRY
            IF EXISTS (SELECT 1 FROM dbo.PEDIDO WHERE region_origen = @Region AND id_pedido_nodo = @id)
                SET @yaExistian += 1;      -- ya estaba copiado; solo falta marcarlo
            ELSE
            BEGIN
                SET @idMaq = NULL; SET @idCli = NULL; SET @idPedM = NULL; SET @idPagM = NULL; SET @idFacM = NULL;

                SELECT @idMaq = m.id_maquina
                FROM #Ped p JOIN dbo.MAQUINA m ON m.codigo = p.codigo_maquina
                WHERE p.id_pedido = @id;
                IF @idMaq IS NULL
                    THROW 50101, N'La máquina del pedido no existe en KFC_Master.', 1;

                SELECT @ident = ISNULL(cli_ident, '9999999999999') FROM #Cab WHERE id_pedido = @id;
                SET @ident = ISNULL(@ident, '9999999999999');

                BEGIN TRANSACTION;

                -- Cliente (se busca o se crea)
                SELECT @idCli = id_cliente FROM dbo.CLIENTE WHERE identificacion = @ident;
                IF @idCli IS NULL
                BEGIN
                    INSERT INTO dbo.CLIENTE (identificacion, tipo_identificacion, nombre, telefono, direccion, correo)
                    SELECT @ident, ISNULL(cli_tipo, 'FINAL'), ISNULL(cli_nombre, 'CONSUMIDOR FINAL'), cli_tel, cli_dir, cli_correo
                    FROM #Cab WHERE id_pedido = @id;
                    IF @@ROWCOUNT = 0
                        INSERT INTO dbo.CLIENTE (identificacion, tipo_identificacion, nombre)
                        VALUES (@ident, 'FINAL', 'CONSUMIDOR FINAL');
                    SET @idCli = SCOPE_IDENTITY();
                END

                -- Pedido
                INSERT INTO dbo.PEDIDO (id_maquina, id_modalidad, numero_orden, fecha_hora, estado_pedido,
                                        region_origen, id_pedido_nodo, detalle_personalizacion)
                SELECT @idMaq, id_modalidad, numero_orden, fecha_hora, estado_pedido, @Region, id_pedido, detalle_personalizacion
                FROM #Ped WHERE id_pedido = @id;
                SET @idPedM = SCOPE_IDENTITY();

                -- Pago
                INSERT INTO dbo.PAGO (id_pedido, id_metodo_pago, monto, fecha_hora, estado)
                SELECT TOP (1) @idPedM, id_metodo_pago, monto, fecha_hora, estado FROM #Pago WHERE id_pedido = @id;
                SET @idPagM = IIF(@@ROWCOUNT > 0, SCOPE_IDENTITY(), NULL);

                -- Comprobante de pago
                IF @idPagM IS NOT NULL
                    INSERT INTO dbo.COMPROBANTE_PAGO (id_pago, nombre_comercial, ruc_comercio, direccion_comercio, telefono_comercio,
                        ciudad, marca_tarjeta, adquirente, tarjeta_enmascarada, lote, referencia, codigo_comercio, codigo_terminal,
                        tienda, canal, fecha_hora, base_consumo_15, base_consumo_0, subtotal_consumo, iva, total, nombre_cliente)
                    SELECT TOP (1) @idPagM, nombre_comercial, ruc_comercio, direccion_comercio, telefono_comercio,
                        ciudad, marca_tarjeta, adquirente, tarjeta_enmascarada, lote, referencia, codigo_comercio, codigo_terminal,
                        tienda, canal, fecha_hora, base_consumo_15, base_consumo_0, subtotal_consumo, iva, total, nombre_cliente
                    FROM #Comp WHERE id_pedido = @id;

                -- Cabecera de factura
                INSERT INTO dbo.CABECERA_FACTURA (id_pedido, id_cliente, id_tipo, numero_factura, numero_comprobante, clave_acceso,
                    transaccion, codigo_local, fecha_emision, ambiente, tipo_emision, identificacion_cliente, nombre_cliente,
                    telefono_cliente, direccion_cliente, correo_cliente, cajero)
                SELECT TOP (1) @idPedM, @idCli, id_tipo, numero_factura, numero_comprobante, clave_acceso,
                    transaccion, codigo_local, fecha_emision, ambiente, tipo_emision, identificacion_cliente, nombre_cliente,
                    telefono_cliente, direccion_cliente, correo_cliente, cajero
                FROM #Cab WHERE id_pedido = @id;
                SET @idFacM = IIF(@@ROWCOUNT > 0, SCOPE_IDENTITY(), NULL);

                -- Detalle de factura
                IF @idFacM IS NOT NULL
                    INSERT INTO dbo.DETALLE_FACTURA (id_factura, id_producto, cantidad, descripcion, precio_unitario, valor,
                        descuento, subtotal_sin_impuestos, subtotal_iva_15, iva_15, total, forma_pago)
                    SELECT @idFacM, id_producto, cantidad, descripcion, precio_unitario, valor,
                        descuento, subtotal_sin_impuestos, subtotal_iva_15, iva_15, total, forma_pago
                    FROM #Det WHERE id_pedido = @id;

                COMMIT TRANSACTION;

                SET @ok += 1;
                SET @monto += ISNULL((SELECT TOP (1) monto FROM #Pago WHERE id_pedido = @id), 0);
            END

            -- Marcar como sincronizado en el nodo (fuera de la transacción: no necesita MSDTC)
            SET @upd = N'UPDATE ' + @src + N'.dbo.PEDIDO SET sincronizado = 1, fecha_sincronizacion = @fecha WHERE id_pedido = @pid;';
            SET @ahora = SYSDATETIME();
            EXEC sp_executesql @upd, N'@pid INT, @fecha DATETIME2(0)', @pid = @id, @fecha = @ahora;
        END TRY
        BEGIN CATCH
            IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
            SET @errores += 1;
            SET @ultimoError = LEFT(CONCAT(N'Pedido ', @id, N': ', ERROR_MESSAGE()), 300);
        END CATCH;

        FETCH NEXT FROM cur INTO @id;
    END
    CLOSE cur;
    DEALLOCATE cur;

    ------------------------------------------------------------ 3. Log
    INSERT INTO dbo.LOG_SINCRONIZACION (region_origen, servidor_origen, pedidos_enviados, monto_sincronizado, estado, observacion)
    VALUES (@Region, REPLACE(REPLACE(@src, '[', ''), ']', ''), @ok, @monto,
            CASE WHEN @errores = 0 THEN 'OK' ELSE 'CON ERRORES' END,
            CASE WHEN @errores = 0
                 THEN CONCAT(N'Sincronización PULL. Ya existían: ', @yaExistian)
                 ELSE @ultimoError END);

    SELECT @Region AS region, @ok AS pedidos_copiados, @yaExistian AS ya_existian, @errores AS errores,
           @monto AS monto, CASE WHEN @errores = 0 THEN 'OK' ELSE 'CON ERRORES' END AS estado, @ultimoError AS ultimo_error;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_SincronizarTodo
AS
/* Sincroniza las 3 regiones. Si una falla (p. ej. AWS apagado), las demás continúan. */
BEGIN
    SET NOCOUNT ON;
    DECLARE @r VARCHAR(20);
    DECLARE reg CURSOR LOCAL FAST_FORWARD FOR SELECT r FROM (VALUES ('SIERRA'), ('COSTA'), ('ORIENTE')) v(r);
    OPEN reg;
    FETCH NEXT FROM reg INTO @r;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        BEGIN TRY
            EXEC dbo.sp_SincronizarRegion @Region = @r;
        END TRY
        BEGIN CATCH
            INSERT INTO dbo.LOG_SINCRONIZACION (region_origen, servidor_origen, pedidos_enviados, monto_sincronizado, estado, observacion)
            VALUES (@r, NULL, 0, 0, 'ERROR', LEFT(ERROR_MESSAGE(), 300));
            SELECT @r AS region, 0 AS pedidos_copiados, 0 AS ya_existian, 1 AS errores,
                   CAST(0 AS DECIMAL(12,2)) AS monto, 'ERROR' AS estado, LEFT(ERROR_MESSAGE(), 300) AS ultimo_error;
        END CATCH;
        FETCH NEXT FROM reg INTO @r;
    END
    CLOSE reg;
    DEALLOCATE reg;
END
GO

PRINT 'Linked servers y procedimientos de sincronización listos en KFC_Master.';
GO
