/* ============================================================================
   03_Sync_Pull_Desde_AWS_y_Azure_a_Master.sql
   Ejecutar en el servidor MASTER (ej. localhost\SQLDEV en tu PC con SSMS)
   cuando AWS RDS (KFC_Costa) y Azure SQL PaaS (KFC_Amazonia / KFC_Oriente)
   ya esten creados con los scripts 01 y 02.

   Importante:
     1) Azure SQL Database (PaaS) NO soporta Linked Servers salientes, por eso
        este script usa arquitectura PULL: KFC_Master consulta y trae los pedidos
        pendientes (sincronizado = 0) desde AWS y Azure y luego los marca como 1.
     2) Reemplaza <<PASSWORD_AWS>> y <<PASSWORD_AZURE>> antes de presionar F5.
   ============================================================================ */

USE master;
GO

DECLARE @srv_aws   NVARCHAR(256) = N'kfc-costa.ctuqcm82yfon.us-east-2.rds.amazonaws.com,1433';
DECLARE @user_aws  NVARCHAR(128) = N'admin';
DECLARE @pwd_aws   NVARCHAR(128) = N'<<PASSWORD_AWS>>';

DECLARE @srv_az    NVARCHAR(256) = N'kfcamazonia-dpinto.database.windows.net,1433';
DECLARE @db_az     NVARCHAR(128) = N'KFC_Amazonia'; -- o KFC_Oriente segun como la crearon
DECLARE @user_az   NVARCHAR(128) = N'dpinto';
DECLARE @pwd_az    NVARCHAR(128) = N'<<PASSWORD_AZURE>>';

DECLARE @prov SYSNAME = N'MSOLEDBSQL';
CREATE TABLE #prov (nombre SYSNAME, parse_name NVARCHAR(255), descripcion NVARCHAR(255));
INSERT INTO #prov EXEC master.dbo.xp_enum_oledb_providers;
IF NOT EXISTS (SELECT 1 FROM #prov WHERE nombre = N'MSOLEDBSQL')
   AND EXISTS (SELECT 1 FROM #prov WHERE nombre = N'SQLNCLI11')
    SET @prov = N'SQLNCLI11';
DROP TABLE #prov;

IF EXISTS (SELECT 1 FROM sys.servers WHERE name = N'AWS_COSTA')
    EXEC sp_dropserver @server = N'AWS_COSTA', @droplogins = 'droplogins';
IF EXISTS (SELECT 1 FROM sys.servers WHERE name = N'AZURE_AMAZONIA')
    EXEC sp_dropserver @server = N'AZURE_AMAZONIA', @droplogins = 'droplogins';

EXEC sp_addlinkedserver
    @server     = N'AWS_COSTA',
    @srvproduct = N'',
    @provider   = @prov,
    @datasrc    = @srv_aws,
    @catalog    = N'KFC_Costa',
    @provstr    = N'Encrypt=yes;TrustServerCertificate=yes;';

EXEC sp_addlinkedsrvlogin
    @rmtsrvname  = N'AWS_COSTA',
    @useself     = N'False',
    @locallogin  = NULL,
    @rmtuser     = @user_aws,
    @rmtpassword = @pwd_aws;

EXEC sp_serveroption N'AWS_COSTA', N'rpc', N'true';
EXEC sp_serveroption N'AWS_COSTA', N'rpc out', N'true';
EXEC sp_serveroption N'AWS_COSTA', N'remote proc transaction promotion', N'false';
EXEC sp_serveroption N'AWS_COSTA', N'connect timeout', N'60';
EXEC sp_serveroption N'AWS_COSTA', N'query timeout', N'120';

EXEC sp_addlinkedserver
    @server     = N'AZURE_AMAZONIA',
    @srvproduct = N'',
    @provider   = @prov,
    @datasrc    = @srv_az,
    @catalog    = @db_az,
    @provstr    = N'Encrypt=yes;TrustServerCertificate=no;';

EXEC sp_addlinkedsrvlogin
    @rmtsrvname  = N'AZURE_AMAZONIA',
    @useself     = N'False',
    @locallogin  = NULL,
    @rmtuser     = @user_az,
    @rmtpassword = @pwd_az;

EXEC sp_serveroption N'AZURE_AMAZONIA', N'rpc', N'true';
EXEC sp_serveroption N'AZURE_AMAZONIA', N'rpc out', N'true';
EXEC sp_serveroption N'AZURE_AMAZONIA', N'remote proc transaction promotion', N'false';
EXEC sp_serveroption N'AZURE_AMAZONIA', N'connect timeout', N'90';
EXEC sp_serveroption N'AZURE_AMAZONIA', N'query timeout', N'120';
GO

USE KFC_Master;
GO

CREATE OR ALTER PROCEDURE dbo.sp_SincronizarDesdeLinkedServer
    @LinkedServer SYSNAME,       -- 'AWS_COSTA' o 'AZURE_AMAZONIA'
    @BaseRemota   SYSNAME,       -- 'KFC_Costa' o 'KFC_Amazonia'
    @Region       VARCHAR(20)    -- 'COSTA' o 'ORIENTE'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sql NVARCHAR(MAX);
    CREATE TABLE #RemPend (
        id_pedido               INT PRIMARY KEY,
        id_maquina              INT,
        id_modalidad            INT,
        numero_orden            VARCHAR(10),
        fecha_hora              DATETIME2(0),
        estado_pedido           VARCHAR(20),
        detalle_personalizacion NVARCHAR(MAX),
        cli_ident               VARCHAR(13),
        cli_tipo                VARCHAR(10),
        cli_nom                 VARCHAR(100),
        cli_tel                 VARCHAR(20),
        cli_dir                 VARCHAR(150),
        cli_cor                 VARCHAR(100),
        id_metodo_pago          INT,
        monto                   DECIMAL(10,2),
        pago_estado             VARCHAR(20),
        id_tipo                 INT,
        numero_factura          VARCHAR(20),
        numero_comprobante      VARCHAR(20),
        clave_acceso            VARCHAR(49),
        transaccion             VARCHAR(20),
        codigo_local            VARCHAR(10),
        ambiente                VARCHAR(20),
        tipo_emision            VARCHAR(20),
        cajero                  VARCHAR(20)
    );

    SET @sql = N'
    SELECT p.id_pedido, p.id_maquina, p.id_modalidad, p.numero_orden, p.fecha_hora, p.estado_pedido,
           p.detalle_personalizacion,
           ISNULL(cl.identificacion, ''9999999999999''), ISNULL(cl.tipo_identificacion, ''FINAL''),
           ISNULL(cl.nombre, ''CONSUMIDOR FINAL''), cl.telefono, cl.direccion, cl.correo,
           ISNULL(pg.id_metodo_pago, 1), ISNULL(pg.monto, 0), ISNULL(pg.estado, ''APROBADO''),
           ISNULL(cf.id_tipo, 2), cf.numero_factura, cf.numero_comprobante, cf.clave_acceso,
           cf.transaccion, cf.codigo_local, cf.ambiente, cf.tipo_emision, cf.cajero
    FROM ' + QUOTENAME(@LinkedServer) + N'.' + QUOTENAME(@BaseRemota) + N'.dbo.PEDIDO p
    LEFT JOIN ' + QUOTENAME(@LinkedServer) + N'.' + QUOTENAME(@BaseRemota) + N'.dbo.PAGO pg ON pg.id_pedido = p.id_pedido
    LEFT JOIN ' + QUOTENAME(@LinkedServer) + N'.' + QUOTENAME(@BaseRemota) + N'.dbo.CABECERA_FACTURA cf ON cf.id_pedido = p.id_pedido
    LEFT JOIN ' + QUOTENAME(@LinkedServer) + N'.' + QUOTENAME(@BaseRemota) + N'.dbo.CLIENTE cl ON cl.id_cliente = cf.id_cliente
    WHERE p.sincronizado = 0;';

    INSERT INTO #RemPend EXEC sp_executesql @sql;

    DECLARE @Cnt INT = (SELECT COUNT(*) FROM #RemPend);
    IF @Cnt = 0
    BEGIN
        SELECT @Region AS region, 0 AS pedidos_sincronizados, 0.00 AS monto_total, 'SIN_PENDIENTES' AS estado;
        RETURN;
    END

    DECLARE @TotalMonto DECIMAL(12,2) = (SELECT ISNULL(SUM(monto), 0) FROM #RemPend);

    DECLARE
        @rId INT, @rMaq INT, @rMod INT, @rOrd VARCHAR(10), @rFec DATETIME2(0), @rEst VARCHAR(20),
        @rDet NVARCHAR(MAX), @cIdn VARCHAR(13), @cTip VARCHAR(10), @cNom VARCHAR(100), @cTel VARCHAR(20),
        @cDir VARCHAR(150), @cCor VARCHAR(100), @mId INT, @mMon DECIMAL(10,2), @mEst VARCHAR(20),
        @fTip INT, @fNum VARCHAR(20), @fComp VARCHAR(20), @fClave VARCHAR(49), @fTrx VARCHAR(20),
        @fLoc VARCHAR(10), @fAmb VARCHAR(20), @fEm VARCHAR(20), @fCaj VARCHAR(20),
        @idCliM INT, @idPedM INT, @idPagM INT, @idFacM INT;

    DECLARE cur CURSOR LOCAL FAST_FORWARD FOR SELECT * FROM #RemPend;
    OPEN cur;
    FETCH NEXT FROM cur INTO @rId, @rMaq, @rMod, @rOrd, @rFec, @rEst, @rDet, @cIdn, @cTip, @cNom, @cTel, @cDir, @cCor, @mId, @mMon, @mEst, @fTip, @fNum, @fComp, @fClave, @fTrx, @fLoc, @fAmb, @fEm, @fCaj;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.PEDIDO WHERE region_origen = @Region AND id_pedido_nodo = @rId)
        BEGIN
            SELECT TOP 1 @idCliM = id_cliente FROM dbo.CLIENTE WHERE identificacion = @cIdn;
            IF @idCliM IS NULL
            BEGIN
                INSERT INTO dbo.CLIENTE (identificacion, tipo_identificacion, nombre, telefono, direccion, correo)
                VALUES (@cIdn, @cTip, @cNom, @cTel, @cDir, @cCor);
                SET @idCliM = SCOPE_IDENTITY();
            END

            INSERT INTO dbo.PEDIDO (id_maquina, id_modalidad, numero_orden, fecha_hora, estado_pedido, region_origen, id_pedido_nodo, detalle_personalizacion)
            VALUES (@rMaq, @rMod, @rOrd, @rFec, @rEst, @Region, @rId, @rDet);
            SET @idPedM = SCOPE_IDENTITY();

            INSERT INTO dbo.PAGO (id_pedido, id_metodo_pago, monto, fecha_hora, estado)
            VALUES (@idPedM, @mId, @mMon, @rFec, @mEst);

            INSERT INTO dbo.CABECERA_FACTURA (id_pedido, id_cliente, id_tipo, numero_factura, numero_comprobante, clave_acceso, transaccion, codigo_local, fecha_emision, ambiente, tipo_emision, identificacion_cliente, nombre_cliente, telefono_cliente, direccion_cliente, correo_cliente, cajero)
            VALUES (@idPedM, @idCliM, @fTip, @fNum, @fComp, @fClave, @fTrx, @fLoc, @rFec, @fAmb, @fEm, @cIdn, @cNom, @cTel, @cDir, @cCor, @fCaj);
        END

        -- Marcar como sincronizado en el nodo remoto
        DECLARE @upd NVARCHAR(MAX) = N'UPDATE ' + QUOTENAME(@LinkedServer) + N'.' + QUOTENAME(@BaseRemota) + N'.dbo.PEDIDO SET sincronizado = 1, fecha_sincronizacion = SYSDATETIME() WHERE id_pedido = @pid;';
        EXEC sp_executesql @upd, N'@pid INT', @pid = @rId;

        FETCH NEXT FROM cur INTO @rId, @rMaq, @rMod, @rOrd, @rFec, @rEst, @rDet, @cIdn, @cTip, @cNom, @cTel, @cDir, @cCor, @mId, @mMon, @mEst, @fTip, @fNum, @fComp, @fClave, @fTrx, @fLoc, @fAmb, @fEm, @fCaj;
    END
    CLOSE cur;
    DEALLOCATE cur;

    INSERT INTO dbo.LOG_SINCRONIZACION (region_origen, servidor_origen, pedidos_enviados, monto_sincronizado, estado, observacion)
    VALUES (@Region, @LinkedServer, @Cnt, @TotalMonto, 'OK', N'Sincronizacion nocturna PULL desde nodo en la nube');

    SELECT @Region AS region, @Cnt AS pedidos_sincronizados, @TotalMonto AS monto_total, 'OK' AS estado;
END
GO

-- Ejemplo de ejecucion manual en clase:
-- EXEC dbo.sp_SincronizarDesdeLinkedServer N'AWS_COSTA', N'KFC_Costa', 'COSTA';
-- EXEC dbo.sp_SincronizarDesdeLinkedServer N'AZURE_AMAZONIA', N'KFC_Amazonia', 'ORIENTE';
