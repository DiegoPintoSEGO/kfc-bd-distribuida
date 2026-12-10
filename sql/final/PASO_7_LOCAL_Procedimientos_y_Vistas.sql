/* ============================================================================
   PASO 7 - Registro de pedidos, vistas y consultas desde Quito
   Ejecutar en DIEGXAV después del PASO 6 (necesita los linked servers).

   Crea:
     1. dbo.sp_RegistrarPedidoLocal en las 3 sedes (KFC_Sierra, KFC_Costa en AWS,
        KFC_Amazonia en Azure). Es el procedimiento que puede llamar el kiosko de
        cada región conectado a SU base. Inserta PEDIDO (sincronizado = 0), PAGO,
        COMPROBANTE_PAGO, CABECERA_FACTURA y DETALLE_FACTURA en una transacción,
        con el mismo formato que los datos de ejemplo (C-106, 002-101-000001006...).
        Solo acepta máquinas de la región de esa sede.
     2. En KFC_Master:
        - dbo.sp_RegistrarPedido     : registra un pedido de CUALQUIER región
                                        desde Quito (lo envía a la sede correcta).
        - dbo.vw_Pedidos_EnVivo      : pedidos de las 3 sedes en tiempo real
                                        (incluye los aún no sincronizados).
        - dbo.vw_Ventas_Consolidadas : ventas ya sincronizadas en KFC_Master.
        - dbo.sp_ConsultarCiudad     : desde Quito, pedidos de una ciudad (en vivo).

   Parámetro @items (JSON): [{"id_producto":1,"cantidad":2},{"id_producto":21,"cantidad":1}]
   Se puede volver a ejecutar (CREATE OR ALTER).
   ============================================================================ */

/* ========== 1a. Procedimiento en KFC_Sierra (local) ========== */
USE KFC_Sierra;
GO
CREATE OR ALTER PROCEDURE dbo.sp_RegistrarPedidoLocal
    @codigo_maquina         VARCHAR(20),            -- ej. 'KIOSK-ORIENTE-01'
    @id_modalidad           INT,                    -- 1 comer en el local, 2 para llevar
    @id_metodo_pago         INT,                    -- 1 débito, 2 crédito, 3 DeUna QR, 4 efectivo
    @items                  NVARCHAR(4000),         -- JSON: [{"id_producto":1,"cantidad":2}, ...]
    @identificacion_cliente VARCHAR(13)  = NULL,    -- NULL = consumidor final
    @tipo_identificacion    VARCHAR(10)  = NULL,    -- CEDULA / RUC / PASAPORTE (solo cliente nuevo)
    @nombre_cliente         VARCHAR(100) = NULL,    -- obligatorio solo si el cliente es nuevo
    @telefono_cliente       VARCHAR(20)  = NULL,
    @direccion_cliente      VARCHAR(150) = NULL,
    @correo_cliente         VARCHAR(100) = NULL,
    @marca_tarjeta          VARCHAR(30)  = NULL,    -- VISA, MASTERCARD... (pagos con tarjeta)
    @tarjeta_enmascarada    VARCHAR(20)  = NULL,    -- ****1234
    @detalle_personalizacion NVARCHAR(4000) = NULL  -- ej. 'Receta Original · Bebida Pepsi'
AS
/* Registra un pedido completo EN ESTA SEDE:
   PEDIDO -> PAGO -> COMPROBANTE_PAGO -> CABECERA_FACTURA -> DETALLE_FACTURA
   Todo en una sola transacción. Precios de PRODUCTO incluyen IVA 15 %. */
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- Hora de Ecuador (Azure y AWS trabajan en UTC)
    DECLARE @ahora DATETIME2(0) =
        CAST(SYSDATETIMEOFFSET() AT TIME ZONE 'SA Pacific Standard Time' AS DATETIME2(0));

    ------------------------------------------------------------ Validaciones
    DECLARE @id_maquina INT, @estab VARCHAR(3), @codigo_local VARCHAR(10), @region VARCHAR(20),
            @suc_nombre VARCHAR(100), @suc_ciudad VARCHAR(50),
            @suc_dir VARCHAR(200), @suc_tel VARCHAR(20);

    SELECT @id_maquina   = m.id_maquina,
           @estab        = s.codigo_establecimiento,
           @codigo_local = s.codigo_local,
           @suc_nombre   = s.nombre,
           @suc_ciudad   = s.ciudad,
           @suc_dir      = s.direccion,
           @suc_tel      = s.telefono,
           @region       = s.region
    FROM dbo.MAQUINA m
    JOIN dbo.SUCURSAL s ON s.id_sucursal = m.id_sucursal
    WHERE m.codigo = @codigo_maquina
      AND m.estado = 'OPERATIVA'
      AND s.estado = 'ACTIVA';

    IF @id_maquina IS NULL
        THROW 50001, N'La máquina no existe en esta sede o no está operativa.', 1;

    -- Cada sede solo registra pedidos de SU región (según el DEFAULT de PEDIDO.region_nodo)
    DECLARE @region_sede VARCHAR(20) =
        (SELECT REPLACE(REPLACE(REPLACE(definition, '(', ''), ')', ''), '''', '')
         FROM sys.default_constraints WHERE name = 'DF_PEDIDO_region_nodo');
    IF @region_sede IS NOT NULL AND @region <> @region_sede
        THROW 50009, N'La máquina pertenece a otra región; use dbo.sp_RegistrarPedido en KFC_Master.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.MODALIDAD_CONSUMO WHERE id_modalidad = @id_modalidad)
        THROW 50002, N'Modalidad de consumo no válida.', 1;

    DECLARE @metodo_nombre VARCHAR(30);
    SELECT @metodo_nombre = nombre FROM dbo.METODO_PAGO
    WHERE id_metodo_pago = @id_metodo_pago AND activo = 1;
    IF @metodo_nombre IS NULL
        THROW 50003, N'Método de pago no válido o inactivo.', 1;

    IF ISJSON(@items) <> 1
        THROW 50004, N'El parámetro @items no es un JSON válido.', 1;

    DECLARE @det TABLE (
        id_producto INT PRIMARY KEY,
        cantidad    INT,
        nombre      VARCHAR(80),
        precio      DECIMAL(10,2)
    );
    INSERT INTO @det (id_producto, cantidad)
    SELECT id_producto, SUM(cantidad)
    FROM OPENJSON(@items) WITH (id_producto INT '$.id_producto', cantidad INT '$.cantidad')
    GROUP BY id_producto;

    IF NOT EXISTS (SELECT 1 FROM @det)
        THROW 50005, N'El pedido no tiene productos.', 1;
    IF EXISTS (SELECT 1 FROM @det WHERE id_producto IS NULL OR cantidad IS NULL OR cantidad <= 0)
        THROW 50006, N'Hay productos sin id o con cantidad inválida.', 1;

    UPDATE d SET d.nombre = p.nombre, d.precio = p.precio
    FROM @det d
    JOIN dbo.PRODUCTO p ON p.id_producto = d.id_producto AND p.disponible = 1;

    IF EXISTS (SELECT 1 FROM @det WHERE precio IS NULL)
        THROW 50007, N'Algún producto no existe o no está disponible.', 1;

    DECLARE @ruc VARCHAR(13), @nombre_comercial VARCHAR(100);
    SELECT TOP (1) @ruc = ruc, @nombre_comercial = nombre_comercial
    FROM dbo.MATRIZ ORDER BY id_matriz;

    ------------------------------------------------------------ Totales
    DECLARE @total DECIMAL(10,2), @base DECIMAL(10,2), @iva DECIMAL(10,2);
    SELECT @total = SUM(precio * cantidad),
           @base  = SUM(ROUND(precio * cantidad / 1.15, 2))
    FROM @det;
    SET @iva = @total - @base;

    BEGIN TRY
        BEGIN TRANSACTION;

        -------------------------------------------------------- Cliente
        DECLARE @id_cliente INT, @id_tipo INT;

        IF @identificacion_cliente IS NULL OR @identificacion_cliente = '9999999999999'
        BEGIN
            SELECT @id_cliente = id_cliente FROM dbo.CLIENTE WHERE identificacion = '9999999999999';
            SET @id_tipo = 2;   -- CONSUMIDOR FINAL
        END
        ELSE
        BEGIN
            SELECT @id_cliente = id_cliente
            FROM dbo.CLIENTE WITH (UPDLOCK, HOLDLOCK)
            WHERE identificacion = @identificacion_cliente;

            IF @id_cliente IS NULL
            BEGIN
                IF @nombre_cliente IS NULL
                    THROW 50008, N'Cliente nuevo: falta @nombre_cliente.', 1;

                INSERT INTO dbo.CLIENTE (identificacion, tipo_identificacion, nombre, telefono, direccion, correo)
                VALUES (@identificacion_cliente,
                        COALESCE(@tipo_identificacion, CASE WHEN LEN(@identificacion_cliente) = 13 THEN 'RUC' ELSE 'CEDULA' END),
                        @nombre_cliente, @telefono_cliente, @direccion_cliente, @correo_cliente);
                SET @id_cliente = SCOPE_IDENTITY();
            END
            SET @id_tipo = 1;   -- FACTURA ELECTRONICA
        END

        DECLARE @cli_ident VARCHAR(13), @cli_nombre VARCHAR(100), @cli_tel VARCHAR(20),
                @cli_dir VARCHAR(150), @cli_correo VARCHAR(100);
        SELECT @cli_ident = identificacion, @cli_nombre = nombre, @cli_tel = telefono,
               @cli_dir = direccion, @cli_correo = correo
        FROM dbo.CLIENTE WHERE id_cliente = @id_cliente;

        -------------------------------------------------------- PEDIDO
        DECLARE @id_pedido INT, @numero_orden VARCHAR(10);
        INSERT INTO dbo.PEDIDO (id_maquina, id_modalidad, numero_orden, fecha_hora, estado_pedido,
                                region_nodo, sincronizado, detalle_personalizacion)
        VALUES (@id_maquina, @id_modalidad, 'TEMP', @ahora, 'PAGADO',
                ISNULL(@region, 'SIERRA'), 0, @detalle_personalizacion);
        SET @id_pedido = SCOPE_IDENTITY();
        -- Mismo formato que los datos de ejemplo: S-101, C-106, O-107...
        SET @numero_orden = CONCAT(LEFT(ISNULL(@region, 'S'), 1), '-', 100 + @id_pedido);
        UPDATE dbo.PEDIDO SET numero_orden = @numero_orden WHERE id_pedido = @id_pedido;

        -------------------------------------------------------- PAGO
        DECLARE @id_pago INT;
        INSERT INTO dbo.PAGO (id_pedido, id_metodo_pago, monto, fecha_hora, estado)
        VALUES (@id_pedido, @id_metodo_pago, @total, @ahora, 'APROBADO');
        SET @id_pago = SCOPE_IDENTITY();

        -------------------------------------------------------- COMPROBANTE_PAGO
        DECLARE @marca VARCHAR(30), @adquirente VARCHAR(30), @tarjeta VARCHAR(20);
        IF @id_metodo_pago = 3
            SELECT @marca = 'DEUNA QR', @adquirente = 'BANCO PICHINCHA', @tarjeta = 'DEUNA-PAGO-MOVIL';
        ELSE IF @id_metodo_pago = 4
            SELECT @marca = 'EFECTIVO', @adquirente = NULL, @tarjeta = NULL;
        ELSE
            SELECT @marca      = COALESCE(@marca_tarjeta, 'VISA'),
                   @adquirente = CASE WHEN COALESCE(@marca_tarjeta, 'VISA') IN ('MASTERCARD', 'DISCOVER') THEN 'MEDIANET' ELSE 'DATAFAST' END,
                   @tarjeta    = COALESCE(@tarjeta_enmascarada, '****0000');

        INSERT INTO dbo.COMPROBANTE_PAGO (id_pago, nombre_comercial, ruc_comercio, direccion_comercio, telefono_comercio,
            ciudad, marca_tarjeta, adquirente, tarjeta_enmascarada, lote, referencia, codigo_comercio, codigo_terminal,
            tienda, canal, fecha_hora, base_consumo_15, base_consumo_0, subtotal_consumo, iva, total, nombre_cliente)
        VALUES (@id_pago, LEFT(@nombre_comercial, 50), @ruc, @suc_dir, @suc_tel,
            @suc_ciudad, @marca, @adquirente, @tarjeta, FORMAT(@ahora, 'yyMMdd'),
            CONCAT('REF-', REPLACE(@numero_orden, '-', '')),
            LEFT(@ruc, 10), @codigo_maquina,
            @estab, 'KIOSKO', @ahora, @base, 0, @base, @iva, @total, @cli_nombre);

        -------------------------------------------------------- CABECERA_FACTURA
        -- Secuencial por establecimiento, punto de emisión 101 (002-101-000001006)
        DECLARE @sec INT;
        SELECT @sec = ISNULL(MAX(TRY_CAST(RIGHT(numero_factura, 9) AS INT)), 1000) + 1
        FROM dbo.CABECERA_FACTURA WITH (UPDLOCK, HOLDLOCK)
        WHERE LEFT(numero_factura, 3) = @estab;

        DECLARE @numero_factura VARCHAR(20) = CONCAT(@estab, '-101-', FORMAT(@sec, '000000000'));

        -- Clave de acceso SRI: fecha + tipo(01) + RUC + ambiente(2) + serie + secuencial
        --                      + código numérico(8) + tipo emisión(1) + dígito verificador (módulo 11)
        DECLARE @clave VARCHAR(49) = CONCAT(
            FORMAT(@ahora, 'ddMMyyyy'), '01', @ruc, '2', @estab, '101', FORMAT(@sec, '000000000'),
            RIGHT(CONCAT('00000000', ABS(CHECKSUM(NEWID()) % 100000000)), 8), '1');
        DECLARE @i INT = LEN(@clave), @f INT = 2, @suma INT = 0, @dv INT;
        WHILE @i > 0
        BEGIN
            SET @suma += CAST(SUBSTRING(@clave, @i, 1) AS INT) * @f;
            SET @f = CASE WHEN @f = 7 THEN 2 ELSE @f + 1 END;
            SET @i -= 1;
        END;
        SET @dv = 11 - (@suma % 11);
        SET @dv = CASE @dv WHEN 11 THEN 0 WHEN 10 THEN 1 ELSE @dv END;
        SET @clave = CONCAT(@clave, @dv);

        DECLARE @id_factura INT;
        INSERT INTO dbo.CABECERA_FACTURA (id_pedido, id_cliente, id_tipo, numero_factura, numero_comprobante,
            clave_acceso, transaccion, codigo_local, fecha_emision, ambiente, tipo_emision,
            identificacion_cliente, nombre_cliente, telefono_cliente, direccion_cliente, correo_cliente, cajero)
        VALUES (@id_pedido, @id_cliente, @id_tipo, @numero_factura,
            FORMAT(@sec, '000000000'),
            @clave, CONCAT('TRX-', REPLACE(@numero_orden, '-', '')), @codigo_local, @ahora,
            'PRODUCCION', 'NORMAL', @cli_ident, @cli_nombre, @cli_tel, @cli_dir, @cli_correo,
            @codigo_maquina);
        SET @id_factura = SCOPE_IDENTITY();

        -------------------------------------------------------- DETALLE_FACTURA
        INSERT INTO dbo.DETALLE_FACTURA (id_factura, id_producto, cantidad, descripcion, precio_unitario, valor,
            descuento, subtotal_sin_impuestos, subtotal_iva_15, iva_15, total, forma_pago)
        SELECT @id_factura, id_producto, cantidad, nombre,
               ROUND(precio / 1.15, 4),
               ROUND(ROUND(precio / 1.15, 4) * cantidad, 4),
               0,
               ROUND(precio * cantidad / 1.15, 2),
               ROUND(precio * cantidad / 1.15, 2),
               precio * cantidad - ROUND(precio * cantidad / 1.15, 2),
               precio * cantidad,
               @metodo_nombre
        FROM @det;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    ------------------------------------------------------------ Resultado
    SELECT DB_NAME()       AS base_datos,
           @region         AS region,
           @suc_ciudad     AS ciudad,
           @suc_nombre     AS sucursal,
           @id_pedido      AS id_pedido,
           @numero_orden   AS numero_orden,
           @numero_factura AS numero_factura,
           @clave          AS clave_acceso,
           @cli_nombre     AS cliente,
           @base           AS subtotal,
           @iva            AS iva,
           @total          AS total,
           @ahora          AS fecha_hora;
END
GO

/* ========== 1b. El mismo procedimiento en AWS (KFC_Costa) ========== */
USE KFC_Master;
GO
EXEC (N'CREATE OR ALTER PROCEDURE dbo.sp_RegistrarPedidoLocal
    @codigo_maquina         VARCHAR(20),            -- ej. ''KIOSK-ORIENTE-01''
    @id_modalidad           INT,                    -- 1 comer en el local, 2 para llevar
    @id_metodo_pago         INT,                    -- 1 débito, 2 crédito, 3 DeUna QR, 4 efectivo
    @items                  NVARCHAR(4000),         -- JSON: [{"id_producto":1,"cantidad":2}, ...]
    @identificacion_cliente VARCHAR(13)  = NULL,    -- NULL = consumidor final
    @tipo_identificacion    VARCHAR(10)  = NULL,    -- CEDULA / RUC / PASAPORTE (solo cliente nuevo)
    @nombre_cliente         VARCHAR(100) = NULL,    -- obligatorio solo si el cliente es nuevo
    @telefono_cliente       VARCHAR(20)  = NULL,
    @direccion_cliente      VARCHAR(150) = NULL,
    @correo_cliente         VARCHAR(100) = NULL,
    @marca_tarjeta          VARCHAR(30)  = NULL,    -- VISA, MASTERCARD... (pagos con tarjeta)
    @tarjeta_enmascarada    VARCHAR(20)  = NULL,    -- ****1234
    @detalle_personalizacion NVARCHAR(4000) = NULL  -- ej. ''Receta Original · Bebida Pepsi''
AS
/* Registra un pedido completo EN ESTA SEDE:
   PEDIDO -> PAGO -> COMPROBANTE_PAGO -> CABECERA_FACTURA -> DETALLE_FACTURA
   Todo en una sola transacción. Precios de PRODUCTO incluyen IVA 15 %. */
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- Hora de Ecuador (Azure y AWS trabajan en UTC)
    DECLARE @ahora DATETIME2(0) =
        CAST(SYSDATETIMEOFFSET() AT TIME ZONE ''SA Pacific Standard Time'' AS DATETIME2(0));

    ------------------------------------------------------------ Validaciones
    DECLARE @id_maquina INT, @estab VARCHAR(3), @codigo_local VARCHAR(10), @region VARCHAR(20),
            @suc_nombre VARCHAR(100), @suc_ciudad VARCHAR(50),
            @suc_dir VARCHAR(200), @suc_tel VARCHAR(20);

    SELECT @id_maquina   = m.id_maquina,
           @estab        = s.codigo_establecimiento,
           @codigo_local = s.codigo_local,
           @suc_nombre   = s.nombre,
           @suc_ciudad   = s.ciudad,
           @suc_dir      = s.direccion,
           @suc_tel      = s.telefono,
           @region       = s.region
    FROM dbo.MAQUINA m
    JOIN dbo.SUCURSAL s ON s.id_sucursal = m.id_sucursal
    WHERE m.codigo = @codigo_maquina
      AND m.estado = ''OPERATIVA''
      AND s.estado = ''ACTIVA'';

    IF @id_maquina IS NULL
        THROW 50001, N''La máquina no existe en esta sede o no está operativa.'', 1;

    -- Cada sede solo registra pedidos de SU región (según el DEFAULT de PEDIDO.region_nodo)
    DECLARE @region_sede VARCHAR(20) =
        (SELECT REPLACE(REPLACE(REPLACE(definition, ''('', ''''), '')'', ''''), '''''''', '''')
         FROM sys.default_constraints WHERE name = ''DF_PEDIDO_region_nodo'');
    IF @region_sede IS NOT NULL AND @region <> @region_sede
        THROW 50009, N''La máquina pertenece a otra región; use dbo.sp_RegistrarPedido en KFC_Master.'', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.MODALIDAD_CONSUMO WHERE id_modalidad = @id_modalidad)
        THROW 50002, N''Modalidad de consumo no válida.'', 1;

    DECLARE @metodo_nombre VARCHAR(30);
    SELECT @metodo_nombre = nombre FROM dbo.METODO_PAGO
    WHERE id_metodo_pago = @id_metodo_pago AND activo = 1;
    IF @metodo_nombre IS NULL
        THROW 50003, N''Método de pago no válido o inactivo.'', 1;

    IF ISJSON(@items) <> 1
        THROW 50004, N''El parámetro @items no es un JSON válido.'', 1;

    DECLARE @det TABLE (
        id_producto INT PRIMARY KEY,
        cantidad    INT,
        nombre      VARCHAR(80),
        precio      DECIMAL(10,2)
    );
    INSERT INTO @det (id_producto, cantidad)
    SELECT id_producto, SUM(cantidad)
    FROM OPENJSON(@items) WITH (id_producto INT ''$.id_producto'', cantidad INT ''$.cantidad'')
    GROUP BY id_producto;

    IF NOT EXISTS (SELECT 1 FROM @det)
        THROW 50005, N''El pedido no tiene productos.'', 1;
    IF EXISTS (SELECT 1 FROM @det WHERE id_producto IS NULL OR cantidad IS NULL OR cantidad <= 0)
        THROW 50006, N''Hay productos sin id o con cantidad inválida.'', 1;

    UPDATE d SET d.nombre = p.nombre, d.precio = p.precio
    FROM @det d
    JOIN dbo.PRODUCTO p ON p.id_producto = d.id_producto AND p.disponible = 1;

    IF EXISTS (SELECT 1 FROM @det WHERE precio IS NULL)
        THROW 50007, N''Algún producto no existe o no está disponible.'', 1;

    DECLARE @ruc VARCHAR(13), @nombre_comercial VARCHAR(100);
    SELECT TOP (1) @ruc = ruc, @nombre_comercial = nombre_comercial
    FROM dbo.MATRIZ ORDER BY id_matriz;

    ------------------------------------------------------------ Totales
    DECLARE @total DECIMAL(10,2), @base DECIMAL(10,2), @iva DECIMAL(10,2);
    SELECT @total = SUM(precio * cantidad),
           @base  = SUM(ROUND(precio * cantidad / 1.15, 2))
    FROM @det;
    SET @iva = @total - @base;

    BEGIN TRY
        BEGIN TRANSACTION;

        -------------------------------------------------------- Cliente
        DECLARE @id_cliente INT, @id_tipo INT;

        IF @identificacion_cliente IS NULL OR @identificacion_cliente = ''9999999999999''
        BEGIN
            SELECT @id_cliente = id_cliente FROM dbo.CLIENTE WHERE identificacion = ''9999999999999'';
            SET @id_tipo = 2;   -- CONSUMIDOR FINAL
        END
        ELSE
        BEGIN
            SELECT @id_cliente = id_cliente
            FROM dbo.CLIENTE WITH (UPDLOCK, HOLDLOCK)
            WHERE identificacion = @identificacion_cliente;

            IF @id_cliente IS NULL
            BEGIN
                IF @nombre_cliente IS NULL
                    THROW 50008, N''Cliente nuevo: falta @nombre_cliente.'', 1;

                INSERT INTO dbo.CLIENTE (identificacion, tipo_identificacion, nombre, telefono, direccion, correo)
                VALUES (@identificacion_cliente,
                        COALESCE(@tipo_identificacion, CASE WHEN LEN(@identificacion_cliente) = 13 THEN ''RUC'' ELSE ''CEDULA'' END),
                        @nombre_cliente, @telefono_cliente, @direccion_cliente, @correo_cliente);
                SET @id_cliente = SCOPE_IDENTITY();
            END
            SET @id_tipo = 1;   -- FACTURA ELECTRONICA
        END

        DECLARE @cli_ident VARCHAR(13), @cli_nombre VARCHAR(100), @cli_tel VARCHAR(20),
                @cli_dir VARCHAR(150), @cli_correo VARCHAR(100);
        SELECT @cli_ident = identificacion, @cli_nombre = nombre, @cli_tel = telefono,
               @cli_dir = direccion, @cli_correo = correo
        FROM dbo.CLIENTE WHERE id_cliente = @id_cliente;

        -------------------------------------------------------- PEDIDO
        DECLARE @id_pedido INT, @numero_orden VARCHAR(10);
        INSERT INTO dbo.PEDIDO (id_maquina, id_modalidad, numero_orden, fecha_hora, estado_pedido,
                                region_nodo, sincronizado, detalle_personalizacion)
        VALUES (@id_maquina, @id_modalidad, ''TEMP'', @ahora, ''PAGADO'',
                ISNULL(@region, ''SIERRA''), 0, @detalle_personalizacion);
        SET @id_pedido = SCOPE_IDENTITY();
        -- Mismo formato que los datos de ejemplo: S-101, C-106, O-107...
        SET @numero_orden = CONCAT(LEFT(ISNULL(@region, ''S''), 1), ''-'', 100 + @id_pedido);
        UPDATE dbo.PEDIDO SET numero_orden = @numero_orden WHERE id_pedido = @id_pedido;

        -------------------------------------------------------- PAGO
        DECLARE @id_pago INT;
        INSERT INTO dbo.PAGO (id_pedido, id_metodo_pago, monto, fecha_hora, estado)
        VALUES (@id_pedido, @id_metodo_pago, @total, @ahora, ''APROBADO'');
        SET @id_pago = SCOPE_IDENTITY();

        -------------------------------------------------------- COMPROBANTE_PAGO
        DECLARE @marca VARCHAR(30), @adquirente VARCHAR(30), @tarjeta VARCHAR(20);
        IF @id_metodo_pago = 3
            SELECT @marca = ''DEUNA QR'', @adquirente = ''BANCO PICHINCHA'', @tarjeta = ''DEUNA-PAGO-MOVIL'';
        ELSE IF @id_metodo_pago = 4
            SELECT @marca = ''EFECTIVO'', @adquirente = NULL, @tarjeta = NULL;
        ELSE
            SELECT @marca      = COALESCE(@marca_tarjeta, ''VISA''),
                   @adquirente = CASE WHEN COALESCE(@marca_tarjeta, ''VISA'') IN (''MASTERCARD'', ''DISCOVER'') THEN ''MEDIANET'' ELSE ''DATAFAST'' END,
                   @tarjeta    = COALESCE(@tarjeta_enmascarada, ''****0000'');

        INSERT INTO dbo.COMPROBANTE_PAGO (id_pago, nombre_comercial, ruc_comercio, direccion_comercio, telefono_comercio,
            ciudad, marca_tarjeta, adquirente, tarjeta_enmascarada, lote, referencia, codigo_comercio, codigo_terminal,
            tienda, canal, fecha_hora, base_consumo_15, base_consumo_0, subtotal_consumo, iva, total, nombre_cliente)
        VALUES (@id_pago, LEFT(@nombre_comercial, 50), @ruc, @suc_dir, @suc_tel,
            @suc_ciudad, @marca, @adquirente, @tarjeta, FORMAT(@ahora, ''yyMMdd''),
            CONCAT(''REF-'', REPLACE(@numero_orden, ''-'', '''')),
            LEFT(@ruc, 10), @codigo_maquina,
            @estab, ''KIOSKO'', @ahora, @base, 0, @base, @iva, @total, @cli_nombre);

        -------------------------------------------------------- CABECERA_FACTURA
        -- Secuencial por establecimiento, punto de emisión 101 (002-101-000001006)
        DECLARE @sec INT;
        SELECT @sec = ISNULL(MAX(TRY_CAST(RIGHT(numero_factura, 9) AS INT)), 1000) + 1
        FROM dbo.CABECERA_FACTURA WITH (UPDLOCK, HOLDLOCK)
        WHERE LEFT(numero_factura, 3) = @estab;

        DECLARE @numero_factura VARCHAR(20) = CONCAT(@estab, ''-101-'', FORMAT(@sec, ''000000000''));

        -- Clave de acceso SRI: fecha + tipo(01) + RUC + ambiente(2) + serie + secuencial
        --                      + código numérico(8) + tipo emisión(1) + dígito verificador (módulo 11)
        DECLARE @clave VARCHAR(49) = CONCAT(
            FORMAT(@ahora, ''ddMMyyyy''), ''01'', @ruc, ''2'', @estab, ''101'', FORMAT(@sec, ''000000000''),
            RIGHT(CONCAT(''00000000'', ABS(CHECKSUM(NEWID()) % 100000000)), 8), ''1'');
        DECLARE @i INT = LEN(@clave), @f INT = 2, @suma INT = 0, @dv INT;
        WHILE @i > 0
        BEGIN
            SET @suma += CAST(SUBSTRING(@clave, @i, 1) AS INT) * @f;
            SET @f = CASE WHEN @f = 7 THEN 2 ELSE @f + 1 END;
            SET @i -= 1;
        END;
        SET @dv = 11 - (@suma % 11);
        SET @dv = CASE @dv WHEN 11 THEN 0 WHEN 10 THEN 1 ELSE @dv END;
        SET @clave = CONCAT(@clave, @dv);

        DECLARE @id_factura INT;
        INSERT INTO dbo.CABECERA_FACTURA (id_pedido, id_cliente, id_tipo, numero_factura, numero_comprobante,
            clave_acceso, transaccion, codigo_local, fecha_emision, ambiente, tipo_emision,
            identificacion_cliente, nombre_cliente, telefono_cliente, direccion_cliente, correo_cliente, cajero)
        VALUES (@id_pedido, @id_cliente, @id_tipo, @numero_factura,
            FORMAT(@sec, ''000000000''),
            @clave, CONCAT(''TRX-'', REPLACE(@numero_orden, ''-'', '''')), @codigo_local, @ahora,
            ''PRODUCCION'', ''NORMAL'', @cli_ident, @cli_nombre, @cli_tel, @cli_dir, @cli_correo,
            @codigo_maquina);
        SET @id_factura = SCOPE_IDENTITY();

        -------------------------------------------------------- DETALLE_FACTURA
        INSERT INTO dbo.DETALLE_FACTURA (id_factura, id_producto, cantidad, descripcion, precio_unitario, valor,
            descuento, subtotal_sin_impuestos, subtotal_iva_15, iva_15, total, forma_pago)
        SELECT @id_factura, id_producto, cantidad, nombre,
               ROUND(precio / 1.15, 4),
               ROUND(ROUND(precio / 1.15, 4) * cantidad, 4),
               0,
               ROUND(precio * cantidad / 1.15, 2),
               ROUND(precio * cantidad / 1.15, 2),
               precio * cantidad - ROUND(precio * cantidad / 1.15, 2),
               precio * cantidad,
               @metodo_nombre
        FROM @det;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    ------------------------------------------------------------ Resultado
    SELECT DB_NAME()       AS base_datos,
           @region         AS region,
           @suc_ciudad     AS ciudad,
           @suc_nombre     AS sucursal,
           @id_pedido      AS id_pedido,
           @numero_orden   AS numero_orden,
           @numero_factura AS numero_factura,
           @clave          AS clave_acceso,
           @cli_nombre     AS cliente,
           @base           AS subtotal,
           @iva            AS iva,
           @total          AS total,
           @ahora          AS fecha_hora;
END') AT AWS_COSTA;
GO

/* ========== 1c. El mismo procedimiento en Azure (KFC_Amazonia) ========== */
EXEC (N'CREATE OR ALTER PROCEDURE dbo.sp_RegistrarPedidoLocal
    @codigo_maquina         VARCHAR(20),            -- ej. ''KIOSK-ORIENTE-01''
    @id_modalidad           INT,                    -- 1 comer en el local, 2 para llevar
    @id_metodo_pago         INT,                    -- 1 débito, 2 crédito, 3 DeUna QR, 4 efectivo
    @items                  NVARCHAR(4000),         -- JSON: [{"id_producto":1,"cantidad":2}, ...]
    @identificacion_cliente VARCHAR(13)  = NULL,    -- NULL = consumidor final
    @tipo_identificacion    VARCHAR(10)  = NULL,    -- CEDULA / RUC / PASAPORTE (solo cliente nuevo)
    @nombre_cliente         VARCHAR(100) = NULL,    -- obligatorio solo si el cliente es nuevo
    @telefono_cliente       VARCHAR(20)  = NULL,
    @direccion_cliente      VARCHAR(150) = NULL,
    @correo_cliente         VARCHAR(100) = NULL,
    @marca_tarjeta          VARCHAR(30)  = NULL,    -- VISA, MASTERCARD... (pagos con tarjeta)
    @tarjeta_enmascarada    VARCHAR(20)  = NULL,    -- ****1234
    @detalle_personalizacion NVARCHAR(4000) = NULL  -- ej. ''Receta Original · Bebida Pepsi''
AS
/* Registra un pedido completo EN ESTA SEDE:
   PEDIDO -> PAGO -> COMPROBANTE_PAGO -> CABECERA_FACTURA -> DETALLE_FACTURA
   Todo en una sola transacción. Precios de PRODUCTO incluyen IVA 15 %. */
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- Hora de Ecuador (Azure y AWS trabajan en UTC)
    DECLARE @ahora DATETIME2(0) =
        CAST(SYSDATETIMEOFFSET() AT TIME ZONE ''SA Pacific Standard Time'' AS DATETIME2(0));

    ------------------------------------------------------------ Validaciones
    DECLARE @id_maquina INT, @estab VARCHAR(3), @codigo_local VARCHAR(10), @region VARCHAR(20),
            @suc_nombre VARCHAR(100), @suc_ciudad VARCHAR(50),
            @suc_dir VARCHAR(200), @suc_tel VARCHAR(20);

    SELECT @id_maquina   = m.id_maquina,
           @estab        = s.codigo_establecimiento,
           @codigo_local = s.codigo_local,
           @suc_nombre   = s.nombre,
           @suc_ciudad   = s.ciudad,
           @suc_dir      = s.direccion,
           @suc_tel      = s.telefono,
           @region       = s.region
    FROM dbo.MAQUINA m
    JOIN dbo.SUCURSAL s ON s.id_sucursal = m.id_sucursal
    WHERE m.codigo = @codigo_maquina
      AND m.estado = ''OPERATIVA''
      AND s.estado = ''ACTIVA'';

    IF @id_maquina IS NULL
        THROW 50001, N''La máquina no existe en esta sede o no está operativa.'', 1;

    -- Cada sede solo registra pedidos de SU región (según el DEFAULT de PEDIDO.region_nodo)
    DECLARE @region_sede VARCHAR(20) =
        (SELECT REPLACE(REPLACE(REPLACE(definition, ''('', ''''), '')'', ''''), '''''''', '''')
         FROM sys.default_constraints WHERE name = ''DF_PEDIDO_region_nodo'');
    IF @region_sede IS NOT NULL AND @region <> @region_sede
        THROW 50009, N''La máquina pertenece a otra región; use dbo.sp_RegistrarPedido en KFC_Master.'', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.MODALIDAD_CONSUMO WHERE id_modalidad = @id_modalidad)
        THROW 50002, N''Modalidad de consumo no válida.'', 1;

    DECLARE @metodo_nombre VARCHAR(30);
    SELECT @metodo_nombre = nombre FROM dbo.METODO_PAGO
    WHERE id_metodo_pago = @id_metodo_pago AND activo = 1;
    IF @metodo_nombre IS NULL
        THROW 50003, N''Método de pago no válido o inactivo.'', 1;

    IF ISJSON(@items) <> 1
        THROW 50004, N''El parámetro @items no es un JSON válido.'', 1;

    DECLARE @det TABLE (
        id_producto INT PRIMARY KEY,
        cantidad    INT,
        nombre      VARCHAR(80),
        precio      DECIMAL(10,2)
    );
    INSERT INTO @det (id_producto, cantidad)
    SELECT id_producto, SUM(cantidad)
    FROM OPENJSON(@items) WITH (id_producto INT ''$.id_producto'', cantidad INT ''$.cantidad'')
    GROUP BY id_producto;

    IF NOT EXISTS (SELECT 1 FROM @det)
        THROW 50005, N''El pedido no tiene productos.'', 1;
    IF EXISTS (SELECT 1 FROM @det WHERE id_producto IS NULL OR cantidad IS NULL OR cantidad <= 0)
        THROW 50006, N''Hay productos sin id o con cantidad inválida.'', 1;

    UPDATE d SET d.nombre = p.nombre, d.precio = p.precio
    FROM @det d
    JOIN dbo.PRODUCTO p ON p.id_producto = d.id_producto AND p.disponible = 1;

    IF EXISTS (SELECT 1 FROM @det WHERE precio IS NULL)
        THROW 50007, N''Algún producto no existe o no está disponible.'', 1;

    DECLARE @ruc VARCHAR(13), @nombre_comercial VARCHAR(100);
    SELECT TOP (1) @ruc = ruc, @nombre_comercial = nombre_comercial
    FROM dbo.MATRIZ ORDER BY id_matriz;

    ------------------------------------------------------------ Totales
    DECLARE @total DECIMAL(10,2), @base DECIMAL(10,2), @iva DECIMAL(10,2);
    SELECT @total = SUM(precio * cantidad),
           @base  = SUM(ROUND(precio * cantidad / 1.15, 2))
    FROM @det;
    SET @iva = @total - @base;

    BEGIN TRY
        BEGIN TRANSACTION;

        -------------------------------------------------------- Cliente
        DECLARE @id_cliente INT, @id_tipo INT;

        IF @identificacion_cliente IS NULL OR @identificacion_cliente = ''9999999999999''
        BEGIN
            SELECT @id_cliente = id_cliente FROM dbo.CLIENTE WHERE identificacion = ''9999999999999'';
            SET @id_tipo = 2;   -- CONSUMIDOR FINAL
        END
        ELSE
        BEGIN
            SELECT @id_cliente = id_cliente
            FROM dbo.CLIENTE WITH (UPDLOCK, HOLDLOCK)
            WHERE identificacion = @identificacion_cliente;

            IF @id_cliente IS NULL
            BEGIN
                IF @nombre_cliente IS NULL
                    THROW 50008, N''Cliente nuevo: falta @nombre_cliente.'', 1;

                INSERT INTO dbo.CLIENTE (identificacion, tipo_identificacion, nombre, telefono, direccion, correo)
                VALUES (@identificacion_cliente,
                        COALESCE(@tipo_identificacion, CASE WHEN LEN(@identificacion_cliente) = 13 THEN ''RUC'' ELSE ''CEDULA'' END),
                        @nombre_cliente, @telefono_cliente, @direccion_cliente, @correo_cliente);
                SET @id_cliente = SCOPE_IDENTITY();
            END
            SET @id_tipo = 1;   -- FACTURA ELECTRONICA
        END

        DECLARE @cli_ident VARCHAR(13), @cli_nombre VARCHAR(100), @cli_tel VARCHAR(20),
                @cli_dir VARCHAR(150), @cli_correo VARCHAR(100);
        SELECT @cli_ident = identificacion, @cli_nombre = nombre, @cli_tel = telefono,
               @cli_dir = direccion, @cli_correo = correo
        FROM dbo.CLIENTE WHERE id_cliente = @id_cliente;

        -------------------------------------------------------- PEDIDO
        DECLARE @id_pedido INT, @numero_orden VARCHAR(10);
        INSERT INTO dbo.PEDIDO (id_maquina, id_modalidad, numero_orden, fecha_hora, estado_pedido,
                                region_nodo, sincronizado, detalle_personalizacion)
        VALUES (@id_maquina, @id_modalidad, ''TEMP'', @ahora, ''PAGADO'',
                ISNULL(@region, ''SIERRA''), 0, @detalle_personalizacion);
        SET @id_pedido = SCOPE_IDENTITY();
        -- Mismo formato que los datos de ejemplo: S-101, C-106, O-107...
        SET @numero_orden = CONCAT(LEFT(ISNULL(@region, ''S''), 1), ''-'', 100 + @id_pedido);
        UPDATE dbo.PEDIDO SET numero_orden = @numero_orden WHERE id_pedido = @id_pedido;

        -------------------------------------------------------- PAGO
        DECLARE @id_pago INT;
        INSERT INTO dbo.PAGO (id_pedido, id_metodo_pago, monto, fecha_hora, estado)
        VALUES (@id_pedido, @id_metodo_pago, @total, @ahora, ''APROBADO'');
        SET @id_pago = SCOPE_IDENTITY();

        -------------------------------------------------------- COMPROBANTE_PAGO
        DECLARE @marca VARCHAR(30), @adquirente VARCHAR(30), @tarjeta VARCHAR(20);
        IF @id_metodo_pago = 3
            SELECT @marca = ''DEUNA QR'', @adquirente = ''BANCO PICHINCHA'', @tarjeta = ''DEUNA-PAGO-MOVIL'';
        ELSE IF @id_metodo_pago = 4
            SELECT @marca = ''EFECTIVO'', @adquirente = NULL, @tarjeta = NULL;
        ELSE
            SELECT @marca      = COALESCE(@marca_tarjeta, ''VISA''),
                   @adquirente = CASE WHEN COALESCE(@marca_tarjeta, ''VISA'') IN (''MASTERCARD'', ''DISCOVER'') THEN ''MEDIANET'' ELSE ''DATAFAST'' END,
                   @tarjeta    = COALESCE(@tarjeta_enmascarada, ''****0000'');

        INSERT INTO dbo.COMPROBANTE_PAGO (id_pago, nombre_comercial, ruc_comercio, direccion_comercio, telefono_comercio,
            ciudad, marca_tarjeta, adquirente, tarjeta_enmascarada, lote, referencia, codigo_comercio, codigo_terminal,
            tienda, canal, fecha_hora, base_consumo_15, base_consumo_0, subtotal_consumo, iva, total, nombre_cliente)
        VALUES (@id_pago, LEFT(@nombre_comercial, 50), @ruc, @suc_dir, @suc_tel,
            @suc_ciudad, @marca, @adquirente, @tarjeta, FORMAT(@ahora, ''yyMMdd''),
            CONCAT(''REF-'', REPLACE(@numero_orden, ''-'', '''')),
            LEFT(@ruc, 10), @codigo_maquina,
            @estab, ''KIOSKO'', @ahora, @base, 0, @base, @iva, @total, @cli_nombre);

        -------------------------------------------------------- CABECERA_FACTURA
        -- Secuencial por establecimiento, punto de emisión 101 (002-101-000001006)
        DECLARE @sec INT;
        SELECT @sec = ISNULL(MAX(TRY_CAST(RIGHT(numero_factura, 9) AS INT)), 1000) + 1
        FROM dbo.CABECERA_FACTURA WITH (UPDLOCK, HOLDLOCK)
        WHERE LEFT(numero_factura, 3) = @estab;

        DECLARE @numero_factura VARCHAR(20) = CONCAT(@estab, ''-101-'', FORMAT(@sec, ''000000000''));

        -- Clave de acceso SRI: fecha + tipo(01) + RUC + ambiente(2) + serie + secuencial
        --                      + código numérico(8) + tipo emisión(1) + dígito verificador (módulo 11)
        DECLARE @clave VARCHAR(49) = CONCAT(
            FORMAT(@ahora, ''ddMMyyyy''), ''01'', @ruc, ''2'', @estab, ''101'', FORMAT(@sec, ''000000000''),
            RIGHT(CONCAT(''00000000'', ABS(CHECKSUM(NEWID()) % 100000000)), 8), ''1'');
        DECLARE @i INT = LEN(@clave), @f INT = 2, @suma INT = 0, @dv INT;
        WHILE @i > 0
        BEGIN
            SET @suma += CAST(SUBSTRING(@clave, @i, 1) AS INT) * @f;
            SET @f = CASE WHEN @f = 7 THEN 2 ELSE @f + 1 END;
            SET @i -= 1;
        END;
        SET @dv = 11 - (@suma % 11);
        SET @dv = CASE @dv WHEN 11 THEN 0 WHEN 10 THEN 1 ELSE @dv END;
        SET @clave = CONCAT(@clave, @dv);

        DECLARE @id_factura INT;
        INSERT INTO dbo.CABECERA_FACTURA (id_pedido, id_cliente, id_tipo, numero_factura, numero_comprobante,
            clave_acceso, transaccion, codigo_local, fecha_emision, ambiente, tipo_emision,
            identificacion_cliente, nombre_cliente, telefono_cliente, direccion_cliente, correo_cliente, cajero)
        VALUES (@id_pedido, @id_cliente, @id_tipo, @numero_factura,
            FORMAT(@sec, ''000000000''),
            @clave, CONCAT(''TRX-'', REPLACE(@numero_orden, ''-'', '''')), @codigo_local, @ahora,
            ''PRODUCCION'', ''NORMAL'', @cli_ident, @cli_nombre, @cli_tel, @cli_dir, @cli_correo,
            @codigo_maquina);
        SET @id_factura = SCOPE_IDENTITY();

        -------------------------------------------------------- DETALLE_FACTURA
        INSERT INTO dbo.DETALLE_FACTURA (id_factura, id_producto, cantidad, descripcion, precio_unitario, valor,
            descuento, subtotal_sin_impuestos, subtotal_iva_15, iva_15, total, forma_pago)
        SELECT @id_factura, id_producto, cantidad, nombre,
               ROUND(precio / 1.15, 4),
               ROUND(ROUND(precio / 1.15, 4) * cantidad, 4),
               0,
               ROUND(precio * cantidad / 1.15, 2),
               ROUND(precio * cantidad / 1.15, 2),
               precio * cantidad - ROUND(precio * cantidad / 1.15, 2),
               precio * cantidad,
               @metodo_nombre
        FROM @det;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    ------------------------------------------------------------ Resultado
    SELECT DB_NAME()       AS base_datos,
           @region         AS region,
           @suc_ciudad     AS ciudad,
           @suc_nombre     AS sucursal,
           @id_pedido      AS id_pedido,
           @numero_orden   AS numero_orden,
           @numero_factura AS numero_factura,
           @clave          AS clave_acceso,
           @cli_nombre     AS cliente,
           @base           AS subtotal,
           @iva            AS iva,
           @total          AS total,
           @ahora          AS fecha_hora;
END') AT AZURE_AMAZONIA;
GO

/* ========== 2. Objetos en KFC_Master ========== */
USE KFC_Master;
GO

CREATE OR ALTER PROCEDURE dbo.sp_RegistrarPedido
    @codigo_maquina          VARCHAR(20),
    @id_modalidad            INT,
    @id_metodo_pago          INT,
    @items                   NVARCHAR(4000),
    @identificacion_cliente  VARCHAR(13)  = NULL,
    @tipo_identificacion     VARCHAR(10)  = NULL,
    @nombre_cliente          VARCHAR(100) = NULL,
    @telefono_cliente        VARCHAR(20)  = NULL,
    @direccion_cliente       VARCHAR(150) = NULL,
    @correo_cliente          VARCHAR(100) = NULL,
    @marca_tarjeta           VARCHAR(30)  = NULL,
    @tarjeta_enmascarada     VARCHAR(20)  = NULL,
    @detalle_personalizacion NVARCHAR(4000) = NULL
AS
/* Desde Quito: mira a qué región pertenece la máquina y registra el pedido
   en esa sede (SIERRA = KFC_Sierra, COSTA = AWS, ORIENTE = Azure).
   El pedido llega luego a KFC_Master con dbo.sp_SincronizarTodo. */
BEGIN
    SET NOCOUNT ON;
    DECLARE @region VARCHAR(20);
    SELECT @region = s.region
    FROM dbo.MAQUINA m JOIN dbo.SUCURSAL s ON s.id_sucursal = m.id_sucursal
    WHERE m.codigo = @codigo_maquina;

    IF @region = 'SIERRA'
        EXEC KFC_Sierra.dbo.sp_RegistrarPedidoLocal
             @codigo_maquina = @codigo_maquina, @id_modalidad = @id_modalidad, @id_metodo_pago = @id_metodo_pago,
             @items = @items, @identificacion_cliente = @identificacion_cliente, @tipo_identificacion = @tipo_identificacion,
             @nombre_cliente = @nombre_cliente, @telefono_cliente = @telefono_cliente, @direccion_cliente = @direccion_cliente,
             @correo_cliente = @correo_cliente, @marca_tarjeta = @marca_tarjeta, @tarjeta_enmascarada = @tarjeta_enmascarada,
             @detalle_personalizacion = @detalle_personalizacion;
    ELSE IF @region = 'COSTA'
        EXEC AWS_COSTA.KFC_Costa.dbo.sp_RegistrarPedidoLocal
             @codigo_maquina = @codigo_maquina, @id_modalidad = @id_modalidad, @id_metodo_pago = @id_metodo_pago,
             @items = @items, @identificacion_cliente = @identificacion_cliente, @tipo_identificacion = @tipo_identificacion,
             @nombre_cliente = @nombre_cliente, @telefono_cliente = @telefono_cliente, @direccion_cliente = @direccion_cliente,
             @correo_cliente = @correo_cliente, @marca_tarjeta = @marca_tarjeta, @tarjeta_enmascarada = @tarjeta_enmascarada,
             @detalle_personalizacion = @detalle_personalizacion;
    ELSE IF @region = 'ORIENTE'
        EXEC AZURE_AMAZONIA.KFC_Amazonia.dbo.sp_RegistrarPedidoLocal
             @codigo_maquina = @codigo_maquina, @id_modalidad = @id_modalidad, @id_metodo_pago = @id_metodo_pago,
             @items = @items, @identificacion_cliente = @identificacion_cliente, @tipo_identificacion = @tipo_identificacion,
             @nombre_cliente = @nombre_cliente, @telefono_cliente = @telefono_cliente, @direccion_cliente = @direccion_cliente,
             @correo_cliente = @correo_cliente, @marca_tarjeta = @marca_tarjeta, @tarjeta_enmascarada = @tarjeta_enmascarada,
             @detalle_personalizacion = @detalle_personalizacion;
    ELSE
        THROW 50000, N'No existe una máquina con ese código.', 1;
END;
GO

-- Pedidos de las 3 sedes en tiempo real (consulta distribuida)
CREATE OR ALTER VIEW dbo.vw_Pedidos_EnVivo AS
SELECT N'SIERRA' AS region, p.id_pedido, p.numero_orden, p.fecha_hora, p.estado_pedido, p.sincronizado,
       s.nombre AS sucursal, s.ciudad, mp.nombre AS metodo_pago, pg.monto, cf.numero_factura, cf.nombre_cliente
FROM KFC_Sierra.dbo.PEDIDO p
JOIN KFC_Sierra.dbo.MAQUINA m      ON m.id_maquina = p.id_maquina
JOIN KFC_Sierra.dbo.SUCURSAL s     ON s.id_sucursal = m.id_sucursal
LEFT JOIN KFC_Sierra.dbo.PAGO pg   ON pg.id_pedido = p.id_pedido
LEFT JOIN KFC_Sierra.dbo.METODO_PAGO mp ON mp.id_metodo_pago = pg.id_metodo_pago
LEFT JOIN KFC_Sierra.dbo.CABECERA_FACTURA cf ON cf.id_pedido = p.id_pedido
UNION ALL
SELECT N'COSTA', * FROM OPENQUERY(AWS_COSTA, '
    SELECT p.id_pedido, p.numero_orden, p.fecha_hora, p.estado_pedido, p.sincronizado,
           s.nombre AS sucursal, s.ciudad, mp.nombre AS metodo_pago, pg.monto, cf.numero_factura, cf.nombre_cliente
    FROM KFC_Costa.dbo.PEDIDO p
    JOIN KFC_Costa.dbo.MAQUINA m      ON m.id_maquina = p.id_maquina
    JOIN KFC_Costa.dbo.SUCURSAL s     ON s.id_sucursal = m.id_sucursal
    LEFT JOIN KFC_Costa.dbo.PAGO pg   ON pg.id_pedido = p.id_pedido
    LEFT JOIN KFC_Costa.dbo.METODO_PAGO mp ON mp.id_metodo_pago = pg.id_metodo_pago
    LEFT JOIN KFC_Costa.dbo.CABECERA_FACTURA cf ON cf.id_pedido = p.id_pedido')
UNION ALL
SELECT N'ORIENTE', * FROM OPENQUERY(AZURE_AMAZONIA, '
    SELECT p.id_pedido, p.numero_orden, p.fecha_hora, p.estado_pedido, p.sincronizado,
           s.nombre AS sucursal, s.ciudad, mp.nombre AS metodo_pago, pg.monto, cf.numero_factura, cf.nombre_cliente
    FROM dbo.PEDIDO p
    JOIN dbo.MAQUINA m      ON m.id_maquina = p.id_maquina
    JOIN dbo.SUCURSAL s     ON s.id_sucursal = m.id_sucursal
    LEFT JOIN dbo.PAGO pg   ON pg.id_pedido = p.id_pedido
    LEFT JOIN dbo.METODO_PAGO mp ON mp.id_metodo_pago = pg.id_metodo_pago
    LEFT JOIN dbo.CABECERA_FACTURA cf ON cf.id_pedido = p.id_pedido');
GO

-- Ventas ya consolidadas en KFC_Master (después de sincronizar)
CREATE OR ALTER VIEW dbo.vw_Ventas_Consolidadas AS
SELECT p.region_origen AS region, s.nombre AS sucursal, s.ciudad,
       COUNT(*) AS pedidos, SUM(pg.monto) AS total_ventas,
       MAX(p.fecha_recepcion_master) AS ultima_sincronizacion
FROM dbo.PEDIDO p
JOIN dbo.MAQUINA m  ON m.id_maquina = p.id_maquina
JOIN dbo.SUCURSAL s ON s.id_sucursal = m.id_sucursal
LEFT JOIN dbo.PAGO pg ON pg.id_pedido = p.id_pedido
GROUP BY p.region_origen, s.nombre, s.ciudad;
GO

-- Desde Quito: pedidos de una ciudad en tiempo real. Ej.: EXEC dbo.sp_ConsultarCiudad N'TENA';
CREATE OR ALTER PROCEDURE dbo.sp_ConsultarCiudad
    @ciudad VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT region, ciudad, sucursal, numero_orden, fecha_hora, estado_pedido,
           CASE sincronizado WHEN 1 THEN 'SI' ELSE 'PENDIENTE' END AS en_master,
           metodo_pago, monto, numero_factura, nombre_cliente
    FROM dbo.vw_Pedidos_EnVivo
    WHERE ciudad = @ciudad
    ORDER BY fecha_hora DESC;
END;
GO

PRINT 'Procedimientos y vistas creados.';
GO
