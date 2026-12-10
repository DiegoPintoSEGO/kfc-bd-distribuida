/* ============================================================================
   03_linked_server_y_sync_nocturno.sql
   1) Linked Server LINK_KFC_MASTER
   2) Stored Procedure dbo.sp_SincronizarPedidosNocturno que empuja los pedidos
      pendientes (sincronizado = 0) hacia las 14 tablas reales de KFC_Master
      (CLIENTE, PEDIDO, PAGO, COMPROBANTE_PAGO, CABECERA_FACTURA, DETALLE_FACTURA)
      evitando colisiones de IDENTITY entre Sierra, Costa y Oriente.
   3) SQL Server Agent Job nocturno (23:59 todos los dias).
   ============================================================================ */

USE master;
GO

IF EXISTS (SELECT 1 FROM sys.servers WHERE name = N'LINK_KFC_MASTER')
    EXEC master.dbo.sp_dropserver @server = N'LINK_KFC_MASTER', @droplogins = 'droplogins';
GO

DECLARE @LocalSrv SYSNAME = @@SERVERNAME;
EXEC master.dbo.sp_addlinkedserver
    @server     = N'LINK_KFC_MASTER',
    @srvproduct = N'',
    @provider   = N'MSOLEDBSQL',
    @datasrc    = @LocalSrv, -- En AWS/Azure cambiar por IP Tailscale o DNS de Master
    @provstr    = N'Encrypt=Optional;TrustServerCertificate=Yes;';

EXEC master.dbo.sp_addlinkedsrvlogin
    @rmtsrvname = N'LINK_KFC_MASTER',
    @useself    = N'True';

EXEC master.dbo.sp_serveroption @server=N'LINK_KFC_MASTER', @optname=N'rpc',     @optvalue=N'true';
EXEC master.dbo.sp_serveroption @server=N'LINK_KFC_MASTER', @optname=N'rpc out', @optvalue=N'true';
GO

USE KFC_Sierra;
GO

CREATE OR ALTER PROCEDURE dbo.sp_SincronizarPedidosNocturno
    @RegionNodo  VARCHAR(20) = 'SIERRA',
    @ModoDestino VARCHAR(20) = 'LOCAL_MASTER'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Pendientes TABLE (
        id_pedido               INT PRIMARY KEY,
        id_maquina              INT,
        id_modalidad            INT,
        numero_orden            VARCHAR(10),
        fecha_hora              DATETIME2(0),
        estado_pedido           VARCHAR(20),
        region_nodo             VARCHAR(20),
        detalle_personalizacion NVARCHAR(MAX)
    );

    INSERT INTO @Pendientes
    SELECT id_pedido, id_maquina, id_modalidad, numero_orden, fecha_hora, estado_pedido,
           ISNULL(region_nodo, @RegionNodo), detalle_personalizacion
    FROM dbo.PEDIDO
    WHERE sincronizado = 0;

    DECLARE @Cantidad INT = (SELECT COUNT(*) FROM @Pendientes);
    IF @Cantidad = 0
    BEGIN
        SELECT 0 AS pedidos_sincronizados, 0.00 AS monto_total, 'SIN_PENDIENTES' AS estado;
        RETURN;
    END

    DECLARE @MontoTotal DECIMAL(12,2) = (
        SELECT ISNULL(SUM(pg.monto), 0)
        FROM dbo.PAGO pg
        INNER JOIN @Pendientes t ON pg.id_pedido = t.id_pedido
    );

    DECLARE @UsarLinkedRemoto BIT = 0;
    IF @ModoDestino = 'LINKED_SERVER'
       AND EXISTS (SELECT 1 FROM sys.servers WHERE name = N'LINK_KFC_MASTER' AND data_source <> @@SERVERNAME)
        SET @UsarLinkedRemoto = 1;

    BEGIN TRANSACTION;

    IF @UsarLinkedRemoto = 1
    BEGIN
        /* Camino remoto via Linked Server (para cuando AWS/Azure empujen a Master por red) */
        DECLARE @RemoteSql NVARCHAR(MAX);
        DECLARE
            @pId INT, @pMaq INT, @pMod INT, @pOrd VARCHAR(10), @pFec DATETIME2(0),
            @pEst VARCHAR(20), @pReg VARCHAR(20), @pDet NVARCHAR(MAX);

        DECLARE cur_rem CURSOR LOCAL FAST_FORWARD FOR
            SELECT id_pedido, id_maquina, id_modalidad, numero_orden, fecha_hora, estado_pedido, region_nodo, detalle_personalizacion
            FROM @Pendientes;

        OPEN cur_rem;
        FETCH NEXT FROM cur_rem INTO @pId, @pMaq, @pMod, @pOrd, @pFec, @pEst, @pReg, @pDet;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            /* Invoca procedimiento receptor o insercion via 4-part names remotos */
            INSERT INTO [LINK_KFC_MASTER].[KFC_Master].[dbo].[PEDIDO]
                (id_maquina, id_modalidad, numero_orden, fecha_hora, estado_pedido, region_origen, id_pedido_nodo, detalle_personalizacion)
            SELECT @pMaq, @pMod, @pOrd, @pFec, @pEst, @pReg, @pId, @pDet
            WHERE NOT EXISTS (
                SELECT 1 FROM [LINK_KFC_MASTER].[KFC_Master].[dbo].[PEDIDO]
                WHERE region_origen = @pReg AND id_pedido_nodo = @pId
            );

            FETCH NEXT FROM cur_rem INTO @pId, @pMaq, @pMod, @pOrd, @pFec, @pEst, @pReg, @pDet;
        END
        CLOSE cur_rem;
        DEALLOCATE cur_rem;

        INSERT INTO [LINK_KFC_MASTER].[KFC_Master].[dbo].[LOG_SINCRONIZACION]
            (region_origen, servidor_origen, pedidos_enviados, monto_sincronizado, estado, observacion)
        VALUES (@RegionNodo, @@SERVERNAME, @Cantidad, @MontoTotal, 'OK', 'Sincronizacion remota via LINK_KFC_MASTER');
    END
    ELSE
    BEGIN
        /* Camino directo en instancia compartida / demo local hacia las 14 tablas reales de KFC_Master */
        DECLARE
            @idPed INT, @idMaq INT, @idMod INT, @numOrd VARCHAR(10), @fecPed DATETIME2(0),
            @estPed VARCHAR(20), @regOri VARCHAR(20), @detPers NVARCHAR(MAX),
            @idPedMaster INT, @idPagoLocal INT, @idPagoMaster INT,
            @idFacLocal INT, @idFacMaster INT,
            @cliIdent VARCHAR(13), @cliTipo VARCHAR(10), @cliNom VARCHAR(100),
            @cliTel VARCHAR(20), @cliDir VARCHAR(150), @cliCor VARCHAR(100),
            @idCliMaster INT;

        DECLARE cur_loc CURSOR LOCAL FAST_FORWARD FOR
            SELECT id_pedido, id_maquina, id_modalidad, numero_orden, fecha_hora, estado_pedido, region_nodo, detalle_personalizacion
            FROM @Pendientes;

        OPEN cur_loc;
        FETCH NEXT FROM cur_loc INTO @idPed, @idMaq, @idMod, @numOrd, @fecPed, @estPed, @regOri, @detPers;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF NOT EXISTS (
                SELECT 1 FROM KFC_Master.dbo.PEDIDO
                WHERE region_origen = @regOri AND id_pedido_nodo = @idPed
            )
            BEGIN
                /* 1. Sincronizar CLIENTE por identificacion unica */
                SELECT TOP 1
                    @cliIdent = c.identificacion,
                    @cliTipo  = c.tipo_identificacion,
                    @cliNom   = c.nombre,
                    @cliTel   = c.telefono,
                    @cliDir   = c.direccion,
                    @cliCor   = c.correo
                FROM dbo.CABECERA_FACTURA cf
                INNER JOIN dbo.CLIENTE c ON cf.id_cliente = c.id_cliente
                WHERE cf.id_pedido = @idPed;

                SET @idCliMaster = NULL;
                IF @cliIdent IS NOT NULL
                BEGIN
                    SELECT TOP 1 @idCliMaster = id_cliente
                    FROM KFC_Master.dbo.CLIENTE
                    WHERE identificacion = @cliIdent;

                    IF @idCliMaster IS NULL
                    BEGIN
                        INSERT INTO KFC_Master.dbo.CLIENTE (identificacion, tipo_identificacion, nombre, telefono, direccion, correo)
                        VALUES (@cliIdent, @cliTipo, @cliNom, @cliTel, @cliDir, @cliCor);
                        SET @idCliMaster = SCOPE_IDENTITY();
                    END
                END
                IF @idCliMaster IS NULL SET @idCliMaster = 1;

                /* 2. Insertar en KFC_Master.dbo.PEDIDO */
                INSERT INTO KFC_Master.dbo.PEDIDO
                    (id_maquina, id_modalidad, numero_orden, fecha_hora, estado_pedido, region_origen, id_pedido_nodo, detalle_personalizacion)
                VALUES
                    (@idMaq, @idMod, @numOrd, @fecPed, @estPed, @regOri, @idPed, @detPers);
                SET @idPedMaster = SCOPE_IDENTITY();

                /* 3. Insertar en KFC_Master.dbo.PAGO y COMPROBANTE_PAGO */
                SELECT TOP 1 @idPagoLocal = id_pago FROM dbo.PAGO WHERE id_pedido = @idPed;
                IF @idPagoLocal IS NOT NULL
                BEGIN
                    INSERT INTO KFC_Master.dbo.PAGO (id_pedido, id_metodo_pago, monto, fecha_hora, estado)
                    SELECT @idPedMaster, id_metodo_pago, monto, fecha_hora, estado
                    FROM dbo.PAGO WHERE id_pago = @idPagoLocal;
                    SET @idPagoMaster = SCOPE_IDENTITY();

                    INSERT INTO KFC_Master.dbo.COMPROBANTE_PAGO (
                        id_pago, nombre_comercial, ruc_comercio, direccion_comercio, telefono_comercio, ciudad,
                        marca_tarjeta, adquirente, tarjeta_enmascarada, lote, referencia, codigo_comercio,
                        codigo_terminal, tienda, canal, fecha_hora, base_consumo_15, base_consumo_0,
                        subtotal_consumo, iva, total, nombre_cliente
                    )
                    SELECT
                        @idPagoMaster, nombre_comercial, ruc_comercio, direccion_comercio, telefono_comercio, ciudad,
                        marca_tarjeta, adquirente, tarjeta_enmascarada, lote, referencia, codigo_comercio,
                        codigo_terminal, tienda, canal, fecha_hora, base_consumo_15, base_consumo_0,
                        subtotal_consumo, iva, total, nombre_cliente
                    FROM dbo.COMPROBANTE_PAGO WHERE id_pago = @idPagoLocal;
                END

                /* 4. Insertar en KFC_Master.dbo.CABECERA_FACTURA y DETALLE_FACTURA */
                SELECT TOP 1 @idFacLocal = id_factura FROM dbo.CABECERA_FACTURA WHERE id_pedido = @idPed;
                IF @idFacLocal IS NOT NULL
                BEGIN
                    INSERT INTO KFC_Master.dbo.CABECERA_FACTURA (
                        id_pedido, id_cliente, id_tipo, numero_factura, numero_comprobante, clave_acceso,
                        transaccion, codigo_local, fecha_emision, ambiente, tipo_emision,
                        identificacion_cliente, nombre_cliente, telefono_cliente, direccion_cliente, correo_cliente, cajero
                    )
                    SELECT
                        @idPedMaster, @idCliMaster, id_tipo, numero_factura, numero_comprobante, clave_acceso,
                        transaccion, codigo_local, fecha_emision, ambiente, tipo_emision,
                        identificacion_cliente, nombre_cliente, telefono_cliente, direccion_cliente, correo_cliente, cajero
                    FROM dbo.CABECERA_FACTURA WHERE id_factura = @idFacLocal;
                    SET @idFacMaster = SCOPE_IDENTITY();

                    INSERT INTO KFC_Master.dbo.DETALLE_FACTURA (
                        id_factura, id_producto, cantidad, descripcion, precio_unitario, valor, descuento,
                        subtotal_sin_impuestos, subtotal_iva_15, iva_15, total, forma_pago
                    )
                    SELECT
                        @idFacMaster, id_producto, cantidad, descripcion, precio_unitario, valor, descuento,
                        subtotal_sin_impuestos, subtotal_iva_15, iva_15, total, forma_pago
                    FROM dbo.DETALLE_FACTURA WHERE id_factura = @idFacLocal;
                END
            END

            FETCH NEXT FROM cur_loc INTO @idPed, @idMaq, @idMod, @numOrd, @fecPed, @estPed, @regOri, @detPers;
        END
        CLOSE cur_loc;
        DEALLOCATE cur_loc;

        INSERT INTO KFC_Master.dbo.LOG_SINCRONIZACION
            (region_origen, servidor_origen, pedidos_enviados, monto_sincronizado, estado, observacion)
        VALUES (@RegionNodo, @@SERVERNAME, @Cantidad, @MontoTotal, 'OK', 'Sincronizacion completa (14 tablas modelo) hacia KFC_Master');
    END

    /* Marcar pedidos locales como sincronizados */
    UPDATE p
    SET p.sincronizado = 1,
        p.fecha_sincronizacion = SYSDATETIME()
    FROM dbo.PEDIDO p
    INNER JOIN @Pendientes t ON p.id_pedido = t.id_pedido;

    COMMIT TRANSACTION;

    SELECT @Cantidad AS pedidos_sincronizados, @MontoTotal AS monto_total, 'OK' AS estado;
END
GO

/* Job Nocturno SQL Server Agent (23:59 todos los dias) */
IF EXISTS (SELECT 1 FROM msdb.dbo.sysjobs WHERE name = N'Job_KFC_Sync_Nocturna_Master')
    EXEC msdb.dbo.sp_delete_job @job_name = N'Job_KFC_Sync_Nocturna_Master';
GO

EXEC msdb.dbo.sp_add_job
    @job_name = N'Job_KFC_Sync_Nocturna_Master',
    @enabled = 1,
    @description = N'Envia en la noche los pedidos del nodo local hacia KFC_Master.';
GO

EXEC msdb.dbo.sp_add_jobstep
    @job_name = N'Job_KFC_Sync_Nocturna_Master',
    @step_name = N'Sincronizar_Pedidos_Nocturno',
    @subsystem = N'TSQL',
    @database_name = N'KFC_Sierra',
    @command = N'EXEC dbo.sp_SincronizarPedidosNocturno @RegionNodo = ''SIERRA'', @ModoDestino = ''LINKED_SERVER'';';
GO

EXEC msdb.dbo.sp_add_schedule
    @schedule_name = N'Horario_Nocturno_2359',
    @freq_type = 4,
    @freq_interval = 1,
    @active_start_time = 235900;
GO

EXEC msdb.dbo.sp_attach_schedule
    @job_name = N'Job_KFC_Sync_Nocturna_Master',
    @schedule_name = N'Horario_Nocturno_2359';
GO

EXEC msdb.dbo.sp_add_jobserver
    @job_name = N'Job_KFC_Sync_Nocturna_Master';
GO

PRINT 'Stored Procedure (14 tablas) y Job Nocturno actualizados.';
GO
