/* >>> PASO 5 - Ejecutar en DIEGXAV DESPUÉS del PASO 4 (KFC_Sierra), porque copia
       las categorías y productos desde KFC_Sierra. Archivo de tu compañero SIN cambios. <<< */
/* ============================================================================
   02_crear_master_consolidada.sql
   Crea la base de datos consolidada KFC_Master usando EXACTAMENTE las 14
   tablas del modelo original (kfc_modelo_sqlserver.sql):
     MATRIZ -> SUCURSAL -> MAQUINA -> PEDIDO -> CABECERA_FACTURA -> DETALLE_FACTURA
                                       PEDIDO -> PAGO -> COMPROBANTE_PAGO
   + MODALIDAD_CONSUMO, METODO_PAGO, TIPO_COMPROBANTE, CLIENTE, CATEGORIA, PRODUCTO
   + LOG_SINCRONIZACION (auditoria de envios nocturnos desde Sierra, Costa y Oriente).
   ============================================================================ */

USE master;
GO

IF DB_ID(N'KFC_Master') IS NOT NULL
BEGIN
    ALTER DATABASE KFC_Master SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE KFC_Master;
END
GO

CREATE DATABASE KFC_Master COLLATE Modern_Spanish_CI_AS;
GO

USE KFC_Master;
GO

SET NOCOUNT ON;
GO

CREATE SEQUENCE dbo.seq_cabecera_factura_orden
    AS INT
    START WITH 1
    INCREMENT BY 1;
GO

CREATE TABLE dbo.MATRIZ (
    id_matriz                       INT IDENTITY(1,1) NOT NULL,
    ruc                             VARCHAR(13),
    razon_social                    VARCHAR(100),
    nombre_comercial                VARCHAR(100),
    provincia                       VARCHAR(50),
    ciudad                          VARCHAR(50),
    parroquia                       VARCHAR(50),
    direccion                       VARCHAR(200),
    resolucion_gran_contribuyente   VARCHAR(30),
    resolucion_contrib_especial     VARCHAR(30),
    obligado_contabilidad           BIT,
    CONSTRAINT PK_MATRIZ PRIMARY KEY (id_matriz)
);
GO

CREATE TABLE dbo.SUCURSAL (
    id_sucursal             INT IDENTITY(1,1) NOT NULL,
    id_matriz               INT          NOT NULL,
    codigo_establecimiento  VARCHAR(3),
    codigo_local            VARCHAR(10),
    nombre                  VARCHAR(100),
    provincia               VARCHAR(50),
    ciudad                  VARCHAR(50),
    parroquia               VARCHAR(50),
    direccion               VARCHAR(200),
    telefono                VARCHAR(20),
    estado                  VARCHAR(20),
    region                  VARCHAR(20),
    CONSTRAINT PK_SUCURSAL PRIMARY KEY (id_sucursal),
    CONSTRAINT FK_SUCURSAL_MATRIZ FOREIGN KEY (id_matriz) REFERENCES dbo.MATRIZ (id_matriz)
);
GO

CREATE TABLE dbo.MAQUINA (
    id_maquina      INT IDENTITY(1,1) NOT NULL,
    id_sucursal     INT          NOT NULL,
    codigo          VARCHAR(20),
    ubicacion       VARCHAR(100),
    estado          VARCHAR(20),
    CONSTRAINT PK_MAQUINA PRIMARY KEY (id_maquina),
    CONSTRAINT FK_MAQUINA_SUCURSAL FOREIGN KEY (id_sucursal) REFERENCES dbo.SUCURSAL (id_sucursal)
);
GO

CREATE TABLE dbo.MODALIDAD_CONSUMO (
    id_modalidad    INT IDENTITY(1,1) NOT NULL,
    nombre          VARCHAR(30),
    CONSTRAINT PK_MODALIDAD_CONSUMO PRIMARY KEY (id_modalidad)
);
GO

CREATE TABLE dbo.METODO_PAGO (
    id_metodo_pago  INT IDENTITY(1,1) NOT NULL,
    nombre          VARCHAR(30),
    activo          BIT,
    CONSTRAINT PK_METODO_PAGO PRIMARY KEY (id_metodo_pago)
);
GO

CREATE TABLE dbo.TIPO_COMPROBANTE (
    id_tipo         INT IDENTITY(1,1) NOT NULL,
    nombre          VARCHAR(30),
    CONSTRAINT PK_TIPO_COMPROBANTE PRIMARY KEY (id_tipo)
);
GO

CREATE TABLE dbo.CLIENTE (
    id_cliente          INT IDENTITY(1,1) NOT NULL,
    identificacion      VARCHAR(13),
    tipo_identificacion VARCHAR(10),
    nombre              VARCHAR(100),
    telefono            VARCHAR(20),
    direccion           VARCHAR(150),
    correo              VARCHAR(100),
    CONSTRAINT PK_CLIENTE PRIMARY KEY (id_cliente),
    CONSTRAINT UQ_CLIENTE_identificacion UNIQUE (identificacion)
);
GO

CREATE TABLE dbo.CATEGORIA (
    id_categoria    INT IDENTITY(1,1) NOT NULL,
    nombre          VARCHAR(50),
    activa          BIT,
    slug            VARCHAR(80)  NULL,
    imagen_url      VARCHAR(300) NULL,
    orden_visual    INT NOT NULL CONSTRAINT DF_CAT_orden DEFAULT (99),
    CONSTRAINT PK_CATEGORIA PRIMARY KEY (id_categoria)
);
GO

CREATE TABLE dbo.PRODUCTO (
    id_producto     INT IDENTITY(1,1) NOT NULL,
    id_categoria    INT          NOT NULL,
    nombre          VARCHAR(80),
    descripcion     VARCHAR(200),
    precio          DECIMAL(10,2),
    es_combo        BIT,
    disponible      BIT,
    codigo_externo  VARCHAR(40)  NULL,
    imagen_url      VARCHAR(300) NULL,
    precio_anterior DECIMAL(10,2) NULL,
    badge           VARCHAR(50)  NULL,
    CONSTRAINT PK_PRODUCTO PRIMARY KEY (id_producto),
    CONSTRAINT FK_PRODUCTO_CATEGORIA FOREIGN KEY (id_categoria) REFERENCES dbo.CATEGORIA (id_categoria)
);
GO

CREATE TABLE dbo.PEDIDO (
    id_pedido               INT IDENTITY(1,1) NOT NULL,
    id_maquina              INT          NOT NULL,
    id_modalidad            INT          NOT NULL,
    numero_orden            VARCHAR(10),
    fecha_hora              DATETIME2(0),
    estado_pedido           VARCHAR(20),
    region_origen           VARCHAR(20)  NOT NULL,
    id_pedido_nodo          INT          NOT NULL,
    detalle_personalizacion NVARCHAR(MAX) NULL,
    fecha_recepcion_master  DATETIME2(0) NOT NULL CONSTRAINT DF_PEDIDO_MASTER_rec DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_PEDIDO PRIMARY KEY (id_pedido),
    CONSTRAINT UQ_PEDIDO_MASTER_ORIGEN UNIQUE (region_origen, id_pedido_nodo),
    CONSTRAINT FK_PEDIDO_MAQUINA   FOREIGN KEY (id_maquina)   REFERENCES dbo.MAQUINA (id_maquina),
    CONSTRAINT FK_PEDIDO_MODALIDAD FOREIGN KEY (id_modalidad) REFERENCES dbo.MODALIDAD_CONSUMO (id_modalidad)
);
GO

CREATE TABLE dbo.PAGO (
    id_pago         INT IDENTITY(1,1) NOT NULL,
    id_pedido       INT          NOT NULL,
    id_metodo_pago  INT          NOT NULL,
    monto           DECIMAL(10,2),
    fecha_hora      DATETIME2(0),
    estado          VARCHAR(20),
    CONSTRAINT PK_PAGO PRIMARY KEY (id_pago),
    CONSTRAINT FK_PAGO_PEDIDO      FOREIGN KEY (id_pedido)      REFERENCES dbo.PEDIDO (id_pedido),
    CONSTRAINT FK_PAGO_METODO_PAGO FOREIGN KEY (id_metodo_pago) REFERENCES dbo.METODO_PAGO (id_metodo_pago)
);
GO

CREATE TABLE dbo.COMPROBANTE_PAGO (
    id_comprobante_pago INT IDENTITY(1,1) NOT NULL,
    id_pago             INT          NOT NULL,
    nombre_comercial    VARCHAR(50),
    ruc_comercio        VARCHAR(13),
    direccion_comercio  VARCHAR(200),
    telefono_comercio   VARCHAR(20),
    ciudad              VARCHAR(50),
    marca_tarjeta       VARCHAR(30),
    adquirente          VARCHAR(30),
    tarjeta_enmascarada VARCHAR(20),
    lote                VARCHAR(20),
    referencia          VARCHAR(30),
    codigo_comercio     VARCHAR(20),
    codigo_terminal     VARCHAR(20),
    tienda              VARCHAR(10),
    canal               VARCHAR(20),
    fecha_hora          DATETIME2(0),
    base_consumo_15     DECIMAL(10,2),
    base_consumo_0      DECIMAL(10,2),
    subtotal_consumo    DECIMAL(10,2),
    iva                 DECIMAL(10,2),
    total               DECIMAL(10,2),
    nombre_cliente      VARCHAR(100),
    CONSTRAINT PK_COMPROBANTE_PAGO PRIMARY KEY (id_comprobante_pago),
    CONSTRAINT UQ_COMPROBANTE_PAGO_id_pago UNIQUE (id_pago),
    CONSTRAINT FK_COMPROBANTE_PAGO_PAGO FOREIGN KEY (id_pago) REFERENCES dbo.PAGO (id_pago)
);
GO

CREATE TABLE dbo.CABECERA_FACTURA (
    id_factura              INT IDENTITY(1,1) NOT NULL,
    id_pedido               INT          NOT NULL,
    id_cliente              INT,
    id_tipo                 INT          NOT NULL,
    numero_factura          VARCHAR(20),
    numero_comprobante      VARCHAR(20),
    clave_acceso            VARCHAR(49),
    transaccion             VARCHAR(20),
    codigo_local            VARCHAR(10),
    fecha_emision           DATETIME2(0),
    orden                   INT          NOT NULL
                            CONSTRAINT DF_CABECERA_FACTURA_orden
                            DEFAULT (NEXT VALUE FOR dbo.seq_cabecera_factura_orden),
    ambiente                VARCHAR(20),
    tipo_emision            VARCHAR(20),
    identificacion_cliente  VARCHAR(13),
    nombre_cliente          VARCHAR(100),
    telefono_cliente        VARCHAR(20),
    direccion_cliente       VARCHAR(150),
    correo_cliente          VARCHAR(100),
    cajero                  VARCHAR(20),
    CONSTRAINT PK_CABECERA_FACTURA PRIMARY KEY (id_factura),
    CONSTRAINT UQ_CABECERA_FACTURA_id_pedido UNIQUE (id_pedido),
    CONSTRAINT FK_CABECERA_FACTURA_PEDIDO  FOREIGN KEY (id_pedido)  REFERENCES dbo.PEDIDO (id_pedido),
    CONSTRAINT FK_CABECERA_FACTURA_CLIENTE FOREIGN KEY (id_cliente) REFERENCES dbo.CLIENTE (id_cliente),
    CONSTRAINT FK_CABECERA_FACTURA_TIPO    FOREIGN KEY (id_tipo)    REFERENCES dbo.TIPO_COMPROBANTE (id_tipo)
);
GO

CREATE TABLE dbo.DETALLE_FACTURA (
    id_detalle_factura      INT IDENTITY(1,1) NOT NULL,
    id_factura              INT          NOT NULL,
    id_producto             INT          NOT NULL,
    cantidad                INT,
    descripcion             VARCHAR(250),
    precio_unitario         DECIMAL(12,4),
    valor                   DECIMAL(12,4),
    descuento               DECIMAL(10,2),
    subtotal_sin_impuestos  DECIMAL(10,2),
    subtotal_iva_15         DECIMAL(10,2),
    iva_15                  DECIMAL(10,2),
    total                   DECIMAL(10,2),
    forma_pago              VARCHAR(50),
    CONSTRAINT PK_DETALLE_FACTURA PRIMARY KEY (id_detalle_factura),
    CONSTRAINT FK_DETALLE_FACTURA_CABECERA FOREIGN KEY (id_factura)  REFERENCES dbo.CABECERA_FACTURA (id_factura),
    CONSTRAINT FK_DETALLE_FACTURA_PRODUCTO FOREIGN KEY (id_producto) REFERENCES dbo.PRODUCTO (id_producto)
);
GO

CREATE TABLE dbo.LOG_SINCRONIZACION (
    id_log              INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    region_origen       VARCHAR(20)  NOT NULL,
    servidor_origen     VARCHAR(100) NULL,
    pedidos_enviados    INT          NOT NULL,
    monto_sincronizado  DECIMAL(12,2) NOT NULL,
    fecha_ejecucion     DATETIME2(0) NOT NULL CONSTRAINT DF_LOG_SYNC_fecha DEFAULT (SYSDATETIME()),
    estado              VARCHAR(30)  NOT NULL,
    observacion         VARCHAR(300) NULL
);
GO

/* ===== CATALOGOS MAESTROS (MATRIZ, 3 SUCURSALES, 3 MAQUINAS, ETC.) ===== */
SET IDENTITY_INSERT dbo.MATRIZ ON;
INSERT INTO dbo.MATRIZ (id_matriz, ruc, razon_social, nombre_comercial, provincia, ciudad, parroquia, direccion, resolucion_gran_contribuyente, resolucion_contrib_especial, obligado_contabilidad)
VALUES (1, N'1790016919001', N'DELI INTERNACIONAL S.A.', N'KFC ECUADOR', N'PICHINCHA', N'QUITO', N'IÑAQUITO', N'AV. AMAZONAS N36-152 Y NACIONES UNIDAS, EDIF. VIVANCO', N'RES-NAC-DNCRASC20-00000001', N'RES-00247', 1);
SET IDENTITY_INSERT dbo.MATRIZ OFF;
GO

SET IDENTITY_INSERT dbo.SUCURSAL ON;
INSERT INTO dbo.SUCURSAL (id_sucursal, id_matriz, codigo_establecimiento, codigo_local, nombre, provincia, ciudad, parroquia, direccion, telefono, estado, region) VALUES
    (1, 1, N'001', N'KFC-CCI',  N'KFC Centro Comercial Iñaquito', N'PICHINCHA', N'QUITO',     N'IÑAQUITO', N'Av. Amazonas y Av. Naciones Unidas, CC Iñaquito Local 120',         N'022924100', N'ACTIVA', 'SIERRA'),
    (2, 1, N'002', N'KFC-MSOL', N'KFC Mall del Sol',                N'GUAYAS',    N'GUAYAQUIL', N'TARQUI',   N'Av. Joaquín Orrantia y Juan Tanca Marengo, Mall del Sol Local P-15', N'042082100', N'ACTIVA', 'COSTA'),
    (3, 1, N'003', N'KFC-TENA', N'KFC Tena Amazónico',              N'NAPO',      N'TENA',      N'TENA',     N'Av. 15 de Noviembre y Juan Montalvo, Plaza Tena Local 4',            N'062886100', N'ACTIVA', 'ORIENTE');
SET IDENTITY_INSERT dbo.SUCURSAL OFF;
GO

SET IDENTITY_INSERT dbo.MAQUINA ON;
INSERT INTO dbo.MAQUINA (id_maquina, id_sucursal, codigo, ubicacion, estado) VALUES
    (1, 1, N'KIOSK-SIERRA-01',  N'Tótem Interactivo Sierra · PC Local SSMS', N'OPERATIVA'),
    (2, 2, N'KIOSK-COSTA-01',   N'Tótem Interactivo Costa · AWS EC2',       N'OPERATIVA'),
    (3, 3, N'KIOSK-ORIENTE-01', N'Tótem Interactivo Oriente · Azure VM',    N'OPERATIVA');
SET IDENTITY_INSERT dbo.MAQUINA OFF;
GO

SET IDENTITY_INSERT dbo.MODALIDAD_CONSUMO ON;
INSERT INTO dbo.MODALIDAD_CONSUMO (id_modalidad, nombre) VALUES
    (1, N'COMER EN EL LOCAL'),
    (2, N'PARA LLEVAR');
SET IDENTITY_INSERT dbo.MODALIDAD_CONSUMO OFF;
GO

SET IDENTITY_INSERT dbo.METODO_PAGO ON;
INSERT INTO dbo.METODO_PAGO (id_metodo_pago, nombre, activo) VALUES
    (1, N'TARJETA DE DEBITO', 1),
    (2, N'TARJETA DE CREDITO', 1),
    (3, N'TRANSFERENCIA / DEUNA QR', 1),
    (4, N'EFECTIVO EN CAJA', 1);
SET IDENTITY_INSERT dbo.METODO_PAGO OFF;
GO

SET IDENTITY_INSERT dbo.TIPO_COMPROBANTE ON;
INSERT INTO dbo.TIPO_COMPROBANTE (id_tipo, nombre) VALUES
    (1, N'FACTURA ELECTRONICA'),
    (2, N'CONSUMIDOR FINAL');
SET IDENTITY_INSERT dbo.TIPO_COMPROBANTE OFF;
GO

SET IDENTITY_INSERT dbo.CLIENTE ON;
INSERT INTO dbo.CLIENTE (id_cliente, identificacion, tipo_identificacion, nombre, telefono, direccion, correo) VALUES
    (1, N'9999999999999', N'FINAL', N'CONSUMIDOR FINAL', N'9999999999', N'AV. AMAZONAS N36-152', N'consumidorfinal@kfc.com.ec');
SET IDENTITY_INSERT dbo.CLIENTE OFF;
GO

/* Sincronizar catalogo de categorias y productos desde KFC_Sierra (si existe en esta instancia) */
IF DB_ID(N'KFC_Sierra') IS NOT NULL
BEGIN
    SET IDENTITY_INSERT dbo.CATEGORIA ON;
    INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual)
    SELECT id_categoria, nombre, activa, slug, imagen_url, orden_visual
    FROM KFC_Sierra.dbo.CATEGORIA;
    SET IDENTITY_INSERT dbo.CATEGORIA OFF;

    SET IDENTITY_INSERT dbo.PRODUCTO ON;
    INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
    SELECT id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge
    FROM KFC_Sierra.dbo.PRODUCTO;
    SET IDENTITY_INSERT dbo.PRODUCTO OFF;
END
GO

PRINT 'KFC_Master creada con las 14 tablas exactas del modelo original.';
GO
