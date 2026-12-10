/* >>> VERSIÓN REVISADA (cambios respecto al archivo original del compañero):
       - Corregidos textos dañados por codificación (pequeñas, SÁNDUCHE, PORCIÓN).
       - Columnas de texto con COLLATE Modern_Spanish_CI_AS (igual que la base local),
       para que los UNION entre sedes no den conflicto de intercalación.
   <<< */
/* ============================================================================
   02_AZURE_KFC_Oriente_Amazonia_Completo.sql
   NODO ORIENTE / AMAZONIA (Azure SQL Database PaaS o Azure VM)

   IMPORTANTE PARA AZURE SQL DATABASE (PaaS):
     Azure SQL Database NO permite cambiar de base con USE ni ejecutar CREATE DATABASE
     dentro del mismo lote. Por eso:
       1. En SSMS, conectate al servidor de Azure y en el selector de base de datos
          elige "KFC_Amazonia" (o "KFC_Oriente").
       2. Abre este archivo y presiona F5.

   Incluye:
     - Las 14 tablas exactas del modelo relacional + columnas del Kiosko
     - Las 3 sucursales (1 por region) y 3 maquinas (KIOSK-ORIENTE-01 = id 3)
     - Catalogo completo de KFC Ecuador (25 categorias, 119 productos)
     - 5 clientes y 5 pedidos iniciales en Tena (listos con sincronizado = 0)
   ============================================================================ */

SET NOCOUNT ON;
GO

/* ======================== 1. ESTRUCTURA (14 TABLAS) ======================== */
DROP TABLE IF EXISTS dbo.DETALLE_FACTURA;
DROP TABLE IF EXISTS dbo.CABECERA_FACTURA;
DROP TABLE IF EXISTS dbo.COMPROBANTE_PAGO;
DROP TABLE IF EXISTS dbo.PAGO;
DROP TABLE IF EXISTS dbo.PEDIDO;
DROP TABLE IF EXISTS dbo.PRODUCTO;
DROP TABLE IF EXISTS dbo.CATEGORIA;
DROP TABLE IF EXISTS dbo.CLIENTE;
DROP TABLE IF EXISTS dbo.TIPO_COMPROBANTE;
DROP TABLE IF EXISTS dbo.METODO_PAGO;
DROP TABLE IF EXISTS dbo.MODALIDAD_CONSUMO;
DROP TABLE IF EXISTS dbo.MAQUINA;
DROP TABLE IF EXISTS dbo.SUCURSAL;
DROP TABLE IF EXISTS dbo.MATRIZ;
DROP SEQUENCE IF EXISTS dbo.seq_cabecera_factura_orden;
GO

CREATE SEQUENCE dbo.seq_cabecera_factura_orden
    AS INT
    START WITH 1
    INCREMENT BY 1;
GO

CREATE TABLE dbo.MATRIZ (
    id_matriz                       INT IDENTITY(1,1) NOT NULL,
    ruc                             VARCHAR(13) COLLATE Modern_Spanish_CI_AS,
    razon_social                    VARCHAR(100) COLLATE Modern_Spanish_CI_AS,
    nombre_comercial                VARCHAR(100) COLLATE Modern_Spanish_CI_AS,
    provincia                       VARCHAR(50) COLLATE Modern_Spanish_CI_AS,
    ciudad                          VARCHAR(50) COLLATE Modern_Spanish_CI_AS,
    parroquia                       VARCHAR(50) COLLATE Modern_Spanish_CI_AS,
    direccion                       VARCHAR(200) COLLATE Modern_Spanish_CI_AS,
    resolucion_gran_contribuyente   VARCHAR(30) COLLATE Modern_Spanish_CI_AS,
    resolucion_contrib_especial     VARCHAR(30) COLLATE Modern_Spanish_CI_AS,
    obligado_contabilidad           BIT,
    CONSTRAINT PK_MATRIZ PRIMARY KEY (id_matriz)
);
GO

CREATE TABLE dbo.SUCURSAL (
    id_sucursal             INT IDENTITY(1,1) NOT NULL,
    id_matriz               INT          NOT NULL,
    codigo_establecimiento  VARCHAR(3) COLLATE Modern_Spanish_CI_AS,
    codigo_local            VARCHAR(10) COLLATE Modern_Spanish_CI_AS,
    nombre                  VARCHAR(100) COLLATE Modern_Spanish_CI_AS,
    provincia               VARCHAR(50) COLLATE Modern_Spanish_CI_AS,
    ciudad                  VARCHAR(50) COLLATE Modern_Spanish_CI_AS,
    parroquia               VARCHAR(50) COLLATE Modern_Spanish_CI_AS,
    direccion               VARCHAR(200) COLLATE Modern_Spanish_CI_AS,
    telefono                VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
    estado                  VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
    region                  VARCHAR(20) COLLATE Modern_Spanish_CI_AS  NULL,
    CONSTRAINT PK_SUCURSAL PRIMARY KEY (id_sucursal),
    CONSTRAINT FK_SUCURSAL_MATRIZ FOREIGN KEY (id_matriz) REFERENCES dbo.MATRIZ (id_matriz)
);
GO

CREATE TABLE dbo.MAQUINA (
    id_maquina      INT IDENTITY(1,1) NOT NULL,
    id_sucursal     INT          NOT NULL,
    codigo          VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
    ubicacion       VARCHAR(100) COLLATE Modern_Spanish_CI_AS,
    estado          VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
    CONSTRAINT PK_MAQUINA PRIMARY KEY (id_maquina),
    CONSTRAINT FK_MAQUINA_SUCURSAL FOREIGN KEY (id_sucursal) REFERENCES dbo.SUCURSAL (id_sucursal)
);
GO

CREATE TABLE dbo.MODALIDAD_CONSUMO (
    id_modalidad    INT IDENTITY(1,1) NOT NULL,
    nombre          VARCHAR(30) COLLATE Modern_Spanish_CI_AS,
    CONSTRAINT PK_MODALIDAD_CONSUMO PRIMARY KEY (id_modalidad)
);
GO

CREATE TABLE dbo.METODO_PAGO (
    id_metodo_pago  INT IDENTITY(1,1) NOT NULL,
    nombre          VARCHAR(30) COLLATE Modern_Spanish_CI_AS,
    activo          BIT,
    CONSTRAINT PK_METODO_PAGO PRIMARY KEY (id_metodo_pago)
);
GO

CREATE TABLE dbo.TIPO_COMPROBANTE (
    id_tipo         INT IDENTITY(1,1) NOT NULL,
    nombre          VARCHAR(30) COLLATE Modern_Spanish_CI_AS,
    CONSTRAINT PK_TIPO_COMPROBANTE PRIMARY KEY (id_tipo)
);
GO

CREATE TABLE dbo.CLIENTE (
    id_cliente          INT IDENTITY(1,1) NOT NULL,
    identificacion      VARCHAR(13) COLLATE Modern_Spanish_CI_AS,
    tipo_identificacion VARCHAR(10) COLLATE Modern_Spanish_CI_AS,
    nombre              VARCHAR(100) COLLATE Modern_Spanish_CI_AS,
    telefono            VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
    direccion           VARCHAR(150) COLLATE Modern_Spanish_CI_AS,
    correo              VARCHAR(100) COLLATE Modern_Spanish_CI_AS,
    CONSTRAINT PK_CLIENTE PRIMARY KEY (id_cliente),
    CONSTRAINT UQ_CLIENTE_identificacion UNIQUE (identificacion)
);
GO

CREATE TABLE dbo.CATEGORIA (
    id_categoria    INT IDENTITY(1,1) NOT NULL,
    nombre          VARCHAR(50) COLLATE Modern_Spanish_CI_AS,
    activa          BIT,
    slug            VARCHAR(80) COLLATE Modern_Spanish_CI_AS  NULL,
    imagen_url      VARCHAR(300) COLLATE Modern_Spanish_CI_AS NULL,
    orden_visual    INT NOT NULL CONSTRAINT DF_CATEGORIA_orden DEFAULT (99),
    CONSTRAINT PK_CATEGORIA PRIMARY KEY (id_categoria)
);
GO

CREATE TABLE dbo.PRODUCTO (
    id_producto     INT IDENTITY(1,1) NOT NULL,
    id_categoria    INT          NOT NULL,
    nombre          VARCHAR(80) COLLATE Modern_Spanish_CI_AS,
    descripcion     VARCHAR(200) COLLATE Modern_Spanish_CI_AS,
    precio          DECIMAL(10,2),
    es_combo        BIT,
    disponible      BIT,
    codigo_externo  VARCHAR(40) COLLATE Modern_Spanish_CI_AS  NULL,
    imagen_url      VARCHAR(300) COLLATE Modern_Spanish_CI_AS NULL,
    precio_anterior DECIMAL(10,2) NULL,
    badge           VARCHAR(50) COLLATE Modern_Spanish_CI_AS  NULL,
    CONSTRAINT PK_PRODUCTO PRIMARY KEY (id_producto),
    CONSTRAINT FK_PRODUCTO_CATEGORIA FOREIGN KEY (id_categoria) REFERENCES dbo.CATEGORIA (id_categoria)
);
GO

CREATE TABLE dbo.PEDIDO (
    id_pedido               INT IDENTITY(1,1) NOT NULL,
    id_maquina              INT          NOT NULL,
    id_modalidad            INT          NOT NULL,
    numero_orden            VARCHAR(10) COLLATE Modern_Spanish_CI_AS,
    fecha_hora              DATETIME2(0),
    estado_pedido           VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
    region_nodo             VARCHAR(20) COLLATE Modern_Spanish_CI_AS  NOT NULL CONSTRAINT DF_PEDIDO_region_nodo DEFAULT ('ORIENTE'),
    sincronizado            BIT          NOT NULL CONSTRAINT DF_PEDIDO_sincronizado DEFAULT (0),
    fecha_sincronizacion    DATETIME2(0) NULL,
    detalle_personalizacion NVARCHAR(MAX) COLLATE Modern_Spanish_CI_AS NULL,
    CONSTRAINT PK_PEDIDO PRIMARY KEY (id_pedido),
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
    estado          VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
    CONSTRAINT PK_PAGO PRIMARY KEY (id_pago),
    CONSTRAINT FK_PAGO_PEDIDO      FOREIGN KEY (id_pedido)      REFERENCES dbo.PEDIDO (id_pedido),
    CONSTRAINT FK_PAGO_METODO_PAGO FOREIGN KEY (id_metodo_pago) REFERENCES dbo.METODO_PAGO (id_metodo_pago)
);
GO

CREATE TABLE dbo.COMPROBANTE_PAGO (
    id_comprobante_pago INT IDENTITY(1,1) NOT NULL,
    id_pago             INT          NOT NULL,
    nombre_comercial    VARCHAR(50) COLLATE Modern_Spanish_CI_AS,
    ruc_comercio        VARCHAR(13) COLLATE Modern_Spanish_CI_AS,
    direccion_comercio  VARCHAR(200) COLLATE Modern_Spanish_CI_AS,
    telefono_comercio   VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
    ciudad              VARCHAR(50) COLLATE Modern_Spanish_CI_AS,
    marca_tarjeta       VARCHAR(30) COLLATE Modern_Spanish_CI_AS,
    adquirente          VARCHAR(30) COLLATE Modern_Spanish_CI_AS,
    tarjeta_enmascarada VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
    lote                VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
    referencia          VARCHAR(30) COLLATE Modern_Spanish_CI_AS,
    codigo_comercio     VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
    codigo_terminal     VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
    tienda              VARCHAR(10) COLLATE Modern_Spanish_CI_AS,
    canal               VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
    fecha_hora          DATETIME2(0),
    base_consumo_15     DECIMAL(10,2),
    base_consumo_0      DECIMAL(10,2),
    subtotal_consumo    DECIMAL(10,2),
    iva                 DECIMAL(10,2),
    total               DECIMAL(10,2),
    nombre_cliente      VARCHAR(100) COLLATE Modern_Spanish_CI_AS,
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
    numero_factura          VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
    numero_comprobante      VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
    clave_acceso            VARCHAR(49) COLLATE Modern_Spanish_CI_AS,
    transaccion             VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
    codigo_local            VARCHAR(10) COLLATE Modern_Spanish_CI_AS,
    fecha_emision           DATETIME2(0),
    orden                   INT          NOT NULL
                            CONSTRAINT DF_CABECERA_FACTURA_orden
                            DEFAULT (NEXT VALUE FOR dbo.seq_cabecera_factura_orden),
    ambiente                VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
    tipo_emision            VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
    identificacion_cliente  VARCHAR(13) COLLATE Modern_Spanish_CI_AS,
    nombre_cliente          VARCHAR(100) COLLATE Modern_Spanish_CI_AS,
    telefono_cliente        VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
    direccion_cliente       VARCHAR(150) COLLATE Modern_Spanish_CI_AS,
    correo_cliente          VARCHAR(100) COLLATE Modern_Spanish_CI_AS,
    cajero                  VARCHAR(20) COLLATE Modern_Spanish_CI_AS,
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
    descripcion             VARCHAR(250) COLLATE Modern_Spanish_CI_AS,
    precio_unitario         DECIMAL(12,4),
    valor                   DECIMAL(12,4),
    descuento               DECIMAL(10,2),
    subtotal_sin_impuestos  DECIMAL(10,2),
    subtotal_iva_15         DECIMAL(10,2),
    iva_15                  DECIMAL(10,2),
    total                   DECIMAL(10,2),
    forma_pago              VARCHAR(50) COLLATE Modern_Spanish_CI_AS,
    CONSTRAINT PK_DETALLE_FACTURA PRIMARY KEY (id_detalle_factura),
    CONSTRAINT FK_DETALLE_FACTURA_CABECERA FOREIGN KEY (id_factura)  REFERENCES dbo.CABECERA_FACTURA (id_factura),
    CONSTRAINT FK_DETALLE_FACTURA_PRODUCTO FOREIGN KEY (id_producto) REFERENCES dbo.PRODUCTO (id_producto)
);
GO
/* ======================== 2. CATALOGOS BASE ======================== */
SET IDENTITY_INSERT dbo.MATRIZ ON;
INSERT INTO dbo.MATRIZ (id_matriz, ruc, razon_social, nombre_comercial, provincia, ciudad, parroquia, direccion, resolucion_gran_contribuyente, resolucion_contrib_especial, obligado_contabilidad) VALUES (1, N'1790016919001', N'DELI INTERNACIONAL S.A.', N'KFC ECUADOR', N'PICHINCHA', N'QUITO', N'IÑAQUITO', N'AV. AMAZONAS N36-152 Y NACIONES UNIDAS, EDIF. VIVANCO', N'RES-NAC-DNCRASC20-00000001', N'RES-00247', 1);
SET IDENTITY_INSERT dbo.MATRIZ OFF;
GO

SET IDENTITY_INSERT dbo.SUCURSAL ON;
INSERT INTO dbo.SUCURSAL (id_sucursal, id_matriz, codigo_establecimiento, codigo_local, nombre, provincia, ciudad, parroquia, direccion, telefono, estado, region) VALUES (1, 1, N'001', N'KFC-CCI', N'KFC Centro Comercial Iñaquito', N'PICHINCHA', N'QUITO', N'IÑAQUITO', N'Av. Amazonas y Av. Naciones Unidas, CC Iñaquito Local 120', N'022924100', N'ACTIVA', N'SIERRA');
INSERT INTO dbo.SUCURSAL (id_sucursal, id_matriz, codigo_establecimiento, codigo_local, nombre, provincia, ciudad, parroquia, direccion, telefono, estado, region) VALUES (2, 1, N'002', N'KFC-MSOL', N'KFC Mall del Sol', N'GUAYAS', N'GUAYAQUIL', N'TARQUI', N'Av. Joaquín Orrantia y Juan Tanca Marengo, Mall del Sol Local P-15', N'042082100', N'ACTIVA', N'COSTA');
INSERT INTO dbo.SUCURSAL (id_sucursal, id_matriz, codigo_establecimiento, codigo_local, nombre, provincia, ciudad, parroquia, direccion, telefono, estado, region) VALUES (3, 1, N'003', N'KFC-TENA', N'KFC Tena Amazónico', N'NAPO', N'TENA', N'TENA', N'Av. 15 de Noviembre y Juan Montalvo, Plaza Tena Local 4', N'062886100', N'ACTIVA', N'ORIENTE');
SET IDENTITY_INSERT dbo.SUCURSAL OFF;
GO

SET IDENTITY_INSERT dbo.MAQUINA ON;
INSERT INTO dbo.MAQUINA (id_maquina, id_sucursal, codigo, ubicacion, estado) VALUES (1, 1, N'KIOSK-SIERRA-01', N'Tótem Interactivo Sierra · PC Local SSMS', N'OPERATIVA');
INSERT INTO dbo.MAQUINA (id_maquina, id_sucursal, codigo, ubicacion, estado) VALUES (2, 2, N'KIOSK-COSTA-01', N'Tótem Interactivo Costa · AWS EC2', N'OPERATIVA');
INSERT INTO dbo.MAQUINA (id_maquina, id_sucursal, codigo, ubicacion, estado) VALUES (3, 3, N'KIOSK-ORIENTE-01', N'Tótem Interactivo Oriente · Azure VM', N'OPERATIVA');
SET IDENTITY_INSERT dbo.MAQUINA OFF;
GO

SET IDENTITY_INSERT dbo.MODALIDAD_CONSUMO ON;
INSERT INTO dbo.MODALIDAD_CONSUMO (id_modalidad, nombre) VALUES (1, N'COMER EN EL LOCAL');
INSERT INTO dbo.MODALIDAD_CONSUMO (id_modalidad, nombre) VALUES (2, N'PARA LLEVAR');
SET IDENTITY_INSERT dbo.MODALIDAD_CONSUMO OFF;
GO

SET IDENTITY_INSERT dbo.METODO_PAGO ON;
INSERT INTO dbo.METODO_PAGO (id_metodo_pago, nombre, activo) VALUES (1, N'TARJETA DE DEBITO', 1);
INSERT INTO dbo.METODO_PAGO (id_metodo_pago, nombre, activo) VALUES (2, N'TARJETA DE CREDITO', 1);
INSERT INTO dbo.METODO_PAGO (id_metodo_pago, nombre, activo) VALUES (3, N'TRANSFERENCIA / DEUNA QR', 1);
INSERT INTO dbo.METODO_PAGO (id_metodo_pago, nombre, activo) VALUES (4, N'EFECTIVO EN CAJA', 1);
SET IDENTITY_INSERT dbo.METODO_PAGO OFF;
GO

SET IDENTITY_INSERT dbo.TIPO_COMPROBANTE ON;
INSERT INTO dbo.TIPO_COMPROBANTE (id_tipo, nombre) VALUES (1, N'FACTURA ELECTRONICA');
INSERT INTO dbo.TIPO_COMPROBANTE (id_tipo, nombre) VALUES (2, N'CONSUMIDOR FINAL');
SET IDENTITY_INSERT dbo.TIPO_COMPROBANTE OFF;
GO

SET IDENTITY_INSERT dbo.CATEGORIA ON;
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (1, N'COMBOS INDIVIDUALES', 1, NULL, NULL, 99);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (2, N'COMBOS FAMILIARES Y MEGAS', 1, NULL, NULL, 99);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (3, N'SANDWICHES Y BURGERS', 1, NULL, NULL, 99);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (4, N'ALITAS Y STRIPS', 1, NULL, NULL, 99);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (5, N'SNACKS Y COMPLEMENTOS', 1, NULL, NULL, 99);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (6, N'BEBIDAS', 1, NULL, NULL, 99);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (7, N'POSTRES', 1, NULL, NULL, 99);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (8, N'REWARDS', 1, N'rewards', N'/images/categories/rewards.webp', 1);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (9, N'MENU DOOM', 1, N'menu-doom', N'/images/categories/menu-doom.webp', 2);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (10, N'ALITAS TODOS LOS DIAS', 1, N'alitas-todos-los-dias', N'/images/categories/alitas-todos-los-dias.webp', 3);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (11, N'LOS MAS VENDIDOS', 1, N'los-mas-vendidos', N'/images/categories/los-mas-vendidos.webp', 4);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (12, N'FESTINES Y PRESAS SOLAS', 1, N'festines-y-presas-solas', N'/images/categories/festines-y-presas-solas.webp', 5);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (13, N'PARA COMPARTIR 2 O 3 PERSONAS', 1, N'para-compartir-2-o-3-personas', N'/images/categories/para-compartir-2-o-3-personas.webp', 6);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (14, N'BOXES', 1, N'boxes', N'/images/categories/boxes.webp', 7);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (15, N'COMBOS', 1, N'combos', N'/images/categories/combos.webp', 8);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (16, N'HAMBURGUESAS Y TWISTERS', 1, N'hamburguesas-y-twisters', N'/images/categories/hamburguesas-y-twisters.webp', 9);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (17, N'ALITAS, POPCORN Y STRIPS', 1, N'alitas-popcorn-y-strips', N'/images/categories/alitas-popcorn-y-strips.webp', 10);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (18, N'WOW BOXES', 1, N'wow-boxes', N'/images/categories/wow-boxes.webp', 11);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (19, N'COMPLEMENTOS', 1, N'complementos', N'/images/categories/complementos.webp', 12);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (20, N'POSTRES Y HELADOS', 1, N'postres-y-helados', N'/images/categories/postres-y-helados.webp', 13);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (21, N'PONTE PILAS', 1, N'ponte-pilas', N'/images/categories/ponte-pilas.webp', 14);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (22, N'CHICKY LUNCH', 1, N'chicky-lunch', N'/images/categories/chicky-lunch.webp', 15);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (23, N'CYBER MONDAY', 1, N'cyber-monday', N'/images/categories/para-compartir-2-o-3-personas.webp', 2);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (24, N'CUPONES APP', 1, N'cupones-app', N'/images/categories/para-compartir-2-o-3-personas.webp', 90);
INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES (25, N'EXTRAS Y AGRANDADOS', 1, N'extras-y-agrandados', N'/images/extras/mejora-tu-combo-mega-agrandado.webp', 91);
SET IDENTITY_INSERT dbo.CATEGORIA OFF;
GO

SET IDENTITY_INSERT dbo.PRODUCTO ON;
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (1, 1, N'Combo Big Box Receta Secreta', N'2 presas de pollo, 1 papa frita mediana, 1 ensalada de col, 1 gaseosa 500ml', 8.50, 1, 1, NULL, N'/images/products/264642-big-box-recargado.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (2, 1, N'Combo 2 Presas Clásico', N'2 presas de pollo frito receta secreta o crispy, 1 papa mediana, 1 gaseosa 500ml', 4.99, 1, 1, NULL, N'/images/products/264644-combo-completo.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (3, 1, N'Combo 3 Presas Original', N'3 presas de pollo frito receta secreta o crispy, 1 papa mediana, 1 gaseosa 500ml', 6.25, 1, 1, NULL, N'/images/products/264643-combo-ideal.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (4, 1, N'Combo Twister Clásico', N'Tortilla de trigo rellena con strips de pollo, lechuga, tomate y mayonesa, papas y gaseosa', 5.50, 1, 1, NULL, N'/images/products/264648-combo-twister.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (5, 3, N'Combo Coronel Burger', N'Hamburguesa con filete de pollo crocante, mayonesa coronel y lechuga fresca, papas y gaseosa', 5.99, 1, 1, NULL, N'/images/products/264647-combo-burger-original.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (6, 3, N'Combo Kentucky Crunch Sandwich', N'Filete de pechuga extra crocante con pepinillos y salsa tártara, papas y gaseosa', 6.50, 1, 1, NULL, N'/images/products/264647-combo-burger-original.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (7, 3, N'Kentucky BBQ Bacon Burger', N'Filete de pechuga frita con queso cheddar, tocino ahumado y salsa BBQ dulce', 4.75, 0, 1, NULL, NULL, NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (8, 2, N'Mega 8 Presas Receta Secreta', N'8 presas de pollo, 2 porciones papas medianas, 1 ensalada familiar y 4 panes de la casa', 15.99, 1, 1, NULL, N'/images/products/264652-festin-variedad.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (9, 2, N'Mega 12 Presas Familiar', N'12 presas de pollo crocante, 3 porciones papas medianas, 1 ensalada familiar y 6 panes', 22.99, 1, 1, NULL, N'/images/products/264652-festin-variedad.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (10, 2, N'Festín 10 Presas con Gaseosa', N'10 presas de pollo, 1 papa frita familiar y 1 gaseosa de 1.5 litros', 19.99, 1, 1, NULL, N'/images/products/264652-festin-variedad.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (11, 4, N'6 Alitas Hot Wings Picantes', N'6 deliciosas alitas de pollo empanizadas con toque picante especial KFC', 4.99, 0, 1, NULL, N'/images/products/268153-6-alitas-picantes.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (12, 4, N'10 Alitas Hot Wings Picantes', N'10 deliciosas alitas crocantes con salsa BBQ ahumada', 7.50, 0, 1, NULL, N'/images/products/268153-6-alitas-picantes.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (13, 4, N'Combo 4 Crispy Strips', N'4 filetes tiernos de pechuga de pollo crocante, 1 papa mediana, salsa y gaseosa', 5.75, 1, 1, NULL, N'/images/products/268153-6-alitas-picantes.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (14, 5, N'Popcorn Chicken Mediano', N'Bocaditos de 100% pechuga de pollo frita súper crujiente', 3.50, 0, 1, NULL, N'/images/extras/complementa-tu-orden-con-pop-corn-grande.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (15, 5, N'Popcorn Chicken Grande', N'Porción generosa de trocitos crocantes de pechuga de pollo', 5.25, 0, 1, NULL, N'/images/extras/complementa-tu-orden-con-pop-corn-grande.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (16, 5, N'Papas Fritas Medianas', N'Papas doradas y crocantes con sal marina', 1.75, 0, 1, NULL, N'/images/extras/complementa-tu-orden-con-papa-frita-grande.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (17, 5, N'Papas Fritas Grandes', N'Porción grande de papas clásicas KFC', 2.50, 0, 1, NULL, N'/images/extras/complementa-tu-orden-con-papa-frita-grande.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (18, 5, N'Ensalada de Col Mediana', N'Tradicional ensalada de col y zanahoria con aderezo dulce agridulce', 1.50, 0, 1, NULL, N'/images/extras/complementa-tu-orden-con-ensalada-de-col-gr.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (19, 5, N'Menestra de Fréjol con Arroz', N'Típica menestra ecuatoriana de fréjol casero acompañada de arroz blanco', 2.50, 0, 1, NULL, NULL, NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (20, 5, N'Pan de la Casa (x 4 unidades)', N'Tiernos y esponjosos panecillos recién horneados', 1.20, 0, 1, NULL, NULL, NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (21, 6, N'Gaseosa Coca-Cola Original 500ml', N'Bebida gaseosa refrescante personal', 1.50, 0, 1, NULL, N'/images/extras/sabor-de-bebida-pepsi-black.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (22, 6, N'Gaseosa Coca-Cola Zero 500ml', N'Bebida gaseosa sin azúcar 500ml', 1.50, 0, 1, NULL, N'/images/extras/sabor-de-bebida-pepsi-black.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (23, 6, N'Gaseosa Sprite 500ml', N'Bebida gaseosa sabor lima limón 500ml', 1.50, 0, 1, NULL, N'/images/extras/sabor-de-bebida-pepsi-black.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (24, 6, N'Agua Dasani sin Gas 600ml', N'Agua purificada sin gas en botella', 1.00, 0, 1, NULL, N'/images/extras/sabor-de-bebida-cambio-vaso-cola-x-agua.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (25, 6, N'Jugo del Valle Durazno 400ml', N'Néctar de fruta con pulpa natural', 1.25, 0, 1, NULL, N'/images/extras/sabor-de-bebida-pepsi-black.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (26, 7, N'Sundae de Chocolate', N'Helado suave de vainilla bañado en exquisita salsa fudge de chocolate', 1.75, 0, 1, NULL, N'/images/extras/complementa-tu-orden-con-avalancha-oreo-extra.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (27, 7, N'Sundae de Frutilla', N'Helado suave con salsa dulce de frutillas seleccionadas', 1.75, 0, 1, NULL, N'/images/extras/complementa-tu-orden-con-avalancha-oreo-extra.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (28, 7, N'Avalanche Oreo', N'Cremoso helado mezclado con trozos crujientes de galleta Oreo', 2.50, 0, 1, NULL, N'/images/extras/complementa-tu-orden-con-avalancha-oreo-extra.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (29, 7, N'Tarta de Manzana Caliente (Apple Pie)', N'Crujiente pastelito relleno de compota tibia de manzana y canela', 1.50, 0, 1, NULL, N'/images/extras/complementa-tu-orden-con-avalancha-oreo-extra.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (30, 9, N'DOOM FIZZ', N'SODA SABOR MANZANA VERDE CON BUBBLES DE ARANDANOS', 2.25, 1, 1, N'281252', N'/images/products/281252-doom-fizz.webp', NULL, N'AVENGERS DOOMSDAY');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (31, 9, N'FESTIN DOOM XL', N'11 PRESAS + 10 ALITAS PICANTES + 1 POPCORN GRANDE + 1 PAPA FRITA GRANDE + 1 BEBIDA FAMILIAR + 2 SALSAS INDIVIDUALES', 27.99, 1, 1, N'281255', N'/images/products/281255-festin-doom-xl.webp', NULL, N'AVENGERS DOOMSDAY');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (32, 9, N'FESTIN DOOM', N'9 PRESAS + 8 ALITAS PICANTES + 1 POPCORN GRANDE + 1 PAPA FRITA GRANDE + 1 BEBIDA FAMILIAR + 2 SALSAS INDIVIDUALES', 24.50, 1, 1, N'281248', N'/images/products/281248-festin-doom.webp', NULL, N'AVENGERS DOOMSDAY');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (33, 9, N'DOOM PARTE Y COMPARTE', N'4 PRESAS + 6 ALITAS PICANTES + 1 POPCORN GRANDE + 2 PAPAS FRITAS REG + 2 BEBIDAS REG + 1 SALSA INDIVIDUAL + 1 COLECCIONABLE DOOM', 16.99, 1, 1, N'281249', N'/images/products/281249-doom-parte-y-comparte.webp', NULL, N'AVENGERS DOOMSDAY');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (34, 9, N'DOOM BURGER + DOOM FIZZ', N'1 DOOM BURGER + 1 PAPA FRITA REG + 1 DOOM FIZZ', 6.99, 1, 1, N'281537', N'/images/products/281537-doom-burger-doom-fizz.webp', NULL, N'AVENGERS DOOMSDAY');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (35, 9, N'DOOM BIG BOX', N'1 DOOM BURGER + 3 ALITAS PICANTES + 1 PAPA FRITA REG + 1 BEBIDA REG + 1 HELADO JR DE MORA + 1 SALSA 2 OZ.', 7.50, 1, 1, N'281253', N'/images/products/281253-doom-big-box.webp', NULL, N'AVENGERS DOOMSDAY');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (36, 9, N'DOOM STRIPS', N'4 CRISPY STRIPS + 1 PAPA REG + 1 BEBIDA REG + 1 SALSA INDIVIDUAL', 5.50, 1, 1, N'268251', N'/images/products/268251-doom-strips.webp', NULL, N'AVENGERS DOOMSDAY');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (37, 9, N'DOOM BURGER', N'1 DOOM BURGER + 1 PAPA FRITA REG + 1 BEBIDA REG', 5.50, 1, 1, N'281250', N'/images/products/281250-doom-burger.webp', NULL, N'AVENGERS DOOMSDAY');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (38, 9, N'DOOM BURGER SOLA', N'1 DOOM BURGER SOLA', 4.50, 1, 1, N'281256', N'/images/products/281256-doom-burger-sola.webp', NULL, N'AVENGERS DOOMSDAY');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (39, 9, N'SALSA INDIVIDUAL', N'SALSA INDIVIDUAL', 1.25, 1, 1, N'268243', N'/images/products/268243-salsa-individual.webp', NULL, N'AVENGERS DOOMSDAY');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (40, 9, N'SALSA FAMILIAR', N'SALSA FAMILIAR', 2.50, 1, 1, N'268245', N'/images/products/268245-salsa-familiar.webp', NULL, N'AVENGERS DOOMSDAY');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (41, 10, N'ALITAS PROMO APP', N'1 ALITA PICANTE', 0.39, 0, 1, N'280554', N'/images/products/280554-alitas-promo-app.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (42, 11, N'PARTE Y COMPARTE XL', N'4 PRESAS +  4 ALITAS PICANTES + 2 PAPAS FRITAS REG + 2 BEBIDAS REG + 2 SUNDAES BROWNIE', 14.99, 1, 1, N'264657', N'/images/products/264657-parte-y-comparte-xl.webp', NULL, N'EL MAS VENDIDO');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (43, 11, N'BIG BOX RECARGADO', N'2 PRESAS + 2 ALITAS +1 PAPA FRITA REG + 1 ENSALADA DE COL REG + 1 VASO 12OZ + 1 HELADO JR 4 ONZ', 6.99, 1, 1, N'258341', N'/images/products/258341-big-box-recargado.webp', NULL, N'EL MAS VENDIDO');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (44, 11, N'COMBO IDEAL', N'3 PRESAS + 1 PAPA FRITA REG. + 1 VASO 12 OZ.', 6.25, 1, 1, N'258250', N'/images/products/258250-combo-ideal.webp', NULL, N'EL MAS VENDIDO');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (45, 11, N'SUPER COMBO 2', N'2 PRESAS + ARROZ + MENESTRA + ENSALADA DE LECHUGA Y TOMATE + 1 VASO 12 ONZ', 5.25, 1, 1, N'258882', N'/images/products/258882-super-combo-2.webp', NULL, N'EL MAS VENDIDO');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (46, 12, N'FESTIN VARIEDAD', N'7 PRESAS + 6 ALITAS PICANTES + 1 POPCORN GRANDE + 1 PAPA FRITA GRANDE + 1 BEBIDA FAMILIAR + 4 HELADOS JR', 22.99, 1, 1, N'281246', N'/images/products/281246-festin-variedad.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (47, 12, N'FESTIN STRIPS', N'8 PRESAS + 6 STRIPS + PAPA FRITA GRANDE + SALSA FAMILIAR + BEBIDA FAMILIAR', 20.99, 1, 1, N'273339', N'/images/products/273339-festin-strips.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (48, 12, N'FESTIN SIN IGUAL', N'9 PRESAS + 1 PAPA FRITA GDE + 1 GASEOSA FAMILIAR', 16.99, 1, 1, N'258233', N'/images/products/258233-festin-sin-igual.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (49, 12, N'15 PRESAS', N'15 PRESAS', 22.99, 1, 1, N'258307', N'/images/products/258307-15-presas.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (50, 12, N'12 PRESAS KFC', N'12 PRESAS', 18.50, 1, 1, N'258234', N'/images/products/258234-12-presas-kfc.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (51, 12, N'10 PRESAS KFC', N'10 Presas', 15.99, 1, 1, N'258232', N'/images/products/258232-10-presas-kfc.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (52, 12, N'7 PRESAS', N'7 presas', 12.25, 1, 1, N'258857', N'/images/products/258857-7-presas.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (53, 13, N'PARTE Y COMPARTE STRIPS', N'6 STRIPS + 6 ALITAS PICANTES + 1 POPCORN GRANDE + 2 PAPAS FRITAS REG + 2 BEBIDAS REG + 1 SALSA INDIVIDUAL', 12.99, 1, 1, N'281251', N'/images/products/281251-parte-y-comparte-strips.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (54, 13, N'PARTE Y COMPARTE 5 PRESAS', N'5 presas + 2 papas fritas pequeñas + 2 bebidas', 10.99, 1, 1, N'258279', N'/images/products/258279-parte-y-comparte-5-presas.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (55, 14, N'BIG BOX GAMER', N'1 PRESA + 2 ALITAS + 1 PAPA FRITA REG + 1 POPCORN REG + VASO REG + 1 SALSA INDIVIDUAL', 6.50, 1, 1, N'258323', N'/images/products/258323-big-box-gamer.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (56, 14, N'BIG BOX ULTRA HELADO', N'1 RUSTER CON QUESO + 3 ALITAS PICANTES + 1 PAPA FRITA REG. + 1 HELADO JR  4 ONZ + 1 VASO 12 OZ', 5.99, 1, 1, N'258309', N'/images/products/258309-big-box-ultra-helado.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (57, 14, N'BIG BOX COMPLETO', N'2 PRESAS + PAPA FRITA REG + VASO 12 ONZ + 1 HELADO JR 4 ONZ', 5.50, 1, 1, N'266717', N'/images/products/266717-big-box-completo.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (58, 15, N'COMBO COMPLETO', N'2 PRESAS + 1 PAPA FRITA REG.  + 1 VASO 12 OZ.', 5.25, 1, 1, N'258249', N'/images/products/258249-combo-completo.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (59, 15, N'SUPER COMBO 3', N'3 PRESAS + ARROZ + MENESTRA + ENSALADA DE LECHUGA Y TOMATE + 1 VASO 12 ONZ', 6.35, 1, 1, N'258456', N'/images/products/258456-super-combo-3.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (60, 15, N'MEGA COMBO 2', N'2 PRESAS + 3 ALITAS PICANTES + ARROZ + MENESTRA + ENSALADA DE LECHUGA Y TOMATE + VASO 12 ONZ', 6.35, 1, 1, N'258458', N'/images/products/258458-mega-combo-2.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (61, 15, N'MEGA COMBO 1 ALITAS', N'1 PRESA + 3 ALITAS + ARROZ + MENESTRA + ENSALADA LECHUGA Y TOMATE + 1 BEBIDA (12 ONZ)', 4.50, 1, 1, N'258300', N'/images/products/258300-mega-combo-1-alitas.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (62, 15, N'MEGA COMBO VARIADO', N'1 PRESA + 2 ALITAS PICANTES + 1 STRIP + ARROZ + MENESTRA + ENSALADA MIXTA + 1 VASO REG', 4.75, 1, 1, N'268434', N'/images/products/268434-mega-combo-variado.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (63, 15, N'SUPER COMBO 1', N'1 PRESA + ARROZ + MENESTRA + ENSALADA LECHUGA Y TOMATE + 1 BEBIDA (12 ONZ)', 3.75, 1, 1, N'258858', N'/images/products/258858-super-combo-1.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (64, 15, N'COMBO ECONOMICO', N'1 PRESA + 1 PAPA FRITA REG + VASO 12 ONZ + ENSALADA COL PEQ GRATIS', 3.50, 1, 1, N'258853', N'/images/products/258853-combo-economico.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (65, 15, N'ENSALADA KFC', N'LECHUGA + POP CORN + ZANAHORIA + TOMATE + MAIZ DULCE', 2.50, 1, 1, N'258861', N'/images/products/258861-ensalada-kfc.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (66, 16, N'COMBO BURGER CRISPY BBQ', N'PECHUGA DE POLLO CON 1 QUESO + TOCINO + CEBOLLAS CRISPY + SALSA BBQ + PAPA FRITA REG + VASO 12 OZ', 6.50, 1, 1, N'258371', N'/images/products/258371-combo-burger-crispy-bbq.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (67, 16, N'COMBO BURGER ORIGINAL', N'PECHUGA DE POLLO + QUESO + MAYONESA +  PAPA FRITA REG + VASO 12 OZ', 4.99, 1, 1, N'258327', N'/images/products/258327-combo-burger-original.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (68, 16, N'COMBO TWISTER', N'2 CRISPY STRIPS SOBRE TORTILLA DE TRIGO + SALSA TWISTER + TOMATE + LECHUGA + PAPA FRITA REG + VASO 12 ONZ', 4.25, 1, 1, N'258854', N'/images/products/258854-combo-twister.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (69, 16, N'COMBO RUSTER CON QUESO', N'SÁNDUCHE CON FILETE DE POLLO 60 GR CON QUESO +LECHUGA + TOMATE + MAYONESA + PAPA FRITA REG + VASO 12 ONZ', 3.50, 1, 1, N'258499', N'/images/products/258499-combo-ruster-con-queso.webp', NULL, N'AHORA A MENOR PRECIO');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (70, 16, N'COMBO RUSTER HOT', N'SANDUCHE CON FILETE DE POLLO PICANTE+LECHUGA+MAYONESA+ PAPA REG+VASO REG', 2.50, 1, 1, N'264586', N'/images/products/264586-combo-ruster-hot.webp', NULL, N'AHORA A MENOR PRECIO');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (71, 16, N'COMBO RUSTER', N'SÁNDUCHE CON FILETE DE POLLO 60 GR + LECHUGA + MAYONESA + PAPA FRITA REG + VASO 12 ONZ', 2.50, 1, 1, N'258422', N'/images/products/258422-combo-ruster.webp', NULL, N'AHORA A MENOR PRECIO');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (72, 16, N'CHICKEN BURGER CRISPY BBQ', N'PECHUGA DE POLLO CON 1 QUESO + TOCINO + CEBOLLAS CRISPY + SALSA BBQ', 5.25, 0, 1, N'258372', N'/images/products/258372-chicken-burger-crispy-bbq.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (73, 16, N'CHICKEN BURGER ORIGINAL', N'PECHUGA DE POLLO + QUESO + MAYONESA', 3.75, 0, 1, N'258326', N'/images/products/258326-chicken-burger-original.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (74, 16, N'TWISTER', N'2 CRISPY STRIPS SOBRE TORTILLA DE TRIGO + SALSA TWISTER + TOMATE + LECHUGA', 2.75, 0, 1, N'258855', N'/images/products/258855-twister.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (75, 16, N'RUSTER CON QUESO', N'SÁNDUCHE CON FILETE DE POLLO 60 GR CON QUESO +LECHUGA + TOMATE + MAYONESA', 2.25, 0, 1, N'258497', N'/images/products/258497-ruster-con-queso.webp', NULL, N'AHORA A MENOR PRECIO');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (76, 16, N'RUSTER HOT', N'SANDUCHE CON FILETE DE POLLO PICANTE+LECHUGA+MAYONESA', 1.99, 0, 1, N'264585', N'/images/products/264585-ruster-hot.webp', NULL, N'AHORA A MENOR PRECIO');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (77, 16, N'RUSTER', N'SÁNDUCHE CON FILETE DE POLLO 60 GR +LECHUGA + MAYONESA', 1.99, 0, 1, N'258423', N'/images/products/258423-ruster.webp', NULL, N'AHORA A MENOR PRECIO');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (78, 17, N'COMBO SNACKS', N'2 STRIPS + 4 ALITAS PICANTES + PAPA FRITA REGULAR + SALSA INDIVIDUAL + BEBIDA REGULAR', 5.99, 1, 1, N'280285', N'/images/products/280285-combo-snacks.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (79, 17, N'COMBO ALITAS DIPEO', N'8 ALITAS PICANTES + 1 PAPA FRITA REG + 1 VASO REG + 1 SALSA INDIVIDUAL', 5.99, 1, 1, N'272083', N'/images/products/272083-combo-alitas-dipeo.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (80, 17, N'CONAZO POP CORN', N'CONAZO POP CORN + PAPA FRITA REG + VASO 12 ONZ', 3.99, 1, 1, N'258303', N'/images/products/258303-conazo-pop-corn.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (81, 17, N'CONAZO 6 ALITAS', N'CONAZO 6 ALITAS + PAPA FRITA REG + VASO 12 ONZ', 4.50, 1, 1, N'258304', N'/images/products/258304-conazo-6-alitas.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (82, 17, N'COMBO POPCORN QUESO CHEDDAR', N'POP CORN REGULAR + PAPAS FRITAS GRANDES + SALSA DE QUESO + POLVO DE QUESO + VASO REGULAR', 4.25, 1, 1, N'258516', N'/images/products/258516-combo-popcorn-queso-cheddar.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (83, 17, N'POP CORN FAMILIAR', N'POP CORN FAMILIAR', 5.50, 0, 1, N'258263', N'/images/products/258263-pop-corn-familiar.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (84, 17, N'POP CORN GRANDE', N'POP CORN GRANDE', 1.99, 0, 1, N'264919', N'/images/products/264919-pop-corn-grande.webp', NULL, N'AHORA A MENOR PRECIO');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (85, 17, N'POPCORN QUESO CHEDDAR', N'POP CORN REGULAR + PAPAS FRITAS GRANDES + SALSA DE QUESO + POLVO DE QUESO', 3.75, 0, 1, N'258514', N'/images/products/258514-popcorn-queso-cheddar.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (86, 17, N'6 ALITAS PICANTES', N'6 ALITAS PICANTES', 3.99, 0, 1, N'258253', N'/images/products/258253-6-alitas-picantes.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (87, 17, N'8 CRISPY STRIPS', N'8 CRISPY STRIPS', 6.25, 0, 1, N'258860', N'/images/products/258860-8-crispy-strips.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (88, 17, N'4 CRISPY STRIPS', N'4 CRISPY STRIPS', 3.25, 0, 1, N'258859', N'/images/products/258859-4-crispy-strips.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (89, 18, N'WOW COMBO KRUNCH', N'1 RUSTER + 1 PRESA +  PAPA FRITA REG +  VASO REG', 4.99, 1, 1, N'258546', N'/images/products/258546-wow-combo-krunch.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (90, 18, N'WOW COMBO RUSTER', N'SANDUCHE RUSTER + POP CORN REG + PAPA FRITA REG + VASO REG', 4.85, 1, 1, N'258492', N'/images/products/258492-wow-combo-ruster.webp', NULL, N'AHORA A MENOR PRECIO');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (91, 18, N'WOW COMBO PRESA POPCORN', N'1  PRESA + POPCORN REG + PAPA FRITA REG + VASO 12 ONZ', 3.99, 1, 1, N'280905', N'/images/products/280905-wow-combo-presa-popcorn.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (92, 19, N'COMBO AROS', N'10 AROS + PAPA FRITA GDE. + SALSA INDIVIDUAL', 3.99, 1, 1, N'274168', N'/images/products/274168-combo-aros.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (93, 19, N'AROS DE CEBOLLA X8', N'8 AROS DE CEBOLLA', 1.50, 0, 1, N'274170', N'/images/products/274170-aros-de-cebolla-x8.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (94, 19, N'AROS DE CEBOLLA X 5', N'5 AROS DE CEBOLLA', 0.99, 0, 1, N'276964', N'/images/products/276964-aros-de-cebolla-x-5.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (95, 19, N'PAPAS QUESO CHEDDAR', N'PAPAS FRITAS GRANDES + SALSA DE QUESO + POLVO DE QUESO', 3.25, 0, 1, N'258517', N'/images/products/258517-papas-queso-cheddar.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (96, 19, N'PAPA FRITA GRANDE', N'PAPA FRITA GRANDE.', 2.99, 0, 1, N'258243', N'/images/products/258243-papa-frita-grande.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (97, 19, N'PAPA FRITA MEDIANA', N'PAPA FRITA MEDIANA', 2.25, 0, 1, N'258245', N'/images/products/258245-papa-frita-mediana.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (98, 19, N'PAPA FRITA CHICA', N'PAPA FRITA CHICA', 1.60, 0, 1, N'258242', N'/images/products/258242-papa-frita-chica.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (99, 19, N'ENSALADA DE COL GR.', N'ENSALADA DE COL GRANDE', 2.50, 0, 1, N'258237', N'/images/products/258237-ensalada-de-col-gr.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (100, 19, N'ENSALADA COL MED', N'ENSALADA DE COL MEDIANA', 1.50, 0, 1, N'258265', N'/images/products/258265-ensalada-col-med.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (101, 19, N'ENSALADA DE COL PQ.', N'ENSALADA DE COL PEQUENA', 0.99, 0, 1, N'258238', N'/images/products/258238-ensalada-de-col-pq.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (102, 19, N'GASEOSA 22 ONZ.', N'GASEOSA 22 ONZ', 1.99, 0, 1, N'258231', N'/images/products/258231-gaseosa-22-onz.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (103, 19, N'GASEOSA 15 ONZ.', N'Gaseosa de 15 onzas', 1.65, 0, 1, N'258230', N'/images/products/258230-gaseosa-15-onz.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (104, 19, N'AGUA NATURAL', N'Agua natural', 0.65, 0, 1, N'258856', N'/images/products/258856-agua-natural.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (105, 19, N'PORCION ARROZ KFC', N'ARROZ KFC', 1.30, 0, 1, N'258246', N'/images/products/258246-porcion-arroz-kfc.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (106, 19, N'PORCION DE MENESTRA', N'PORCIÓN MENESTRA KFC', 1.30, 0, 1, N'258247', N'/images/products/258247-porcion-de-menestra.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (107, 20, N'AVALANCHA OREO', N'AVALANCHA OREO', 2.80, 0, 1, N'258365', N'/images/products/258365-avalancha-oreo.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (108, 20, N'SUNDAE BROWNIE', N'110 GR DE HELADO SOFT CON BROWNIE TROCEADO Y TOPPING DE MANJAR', 1.99, 0, 1, N'280697', N'/images/products/280697-sundae-brownie.webp', NULL, N'NUEVO');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (109, 20, N'SUNDAE MORA', N'HELADO DE VAINILLA + TOPPING DE MORA', 1.85, 0, 1, N'258359', N'/images/products/258359-sundae-mora.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (110, 21, N'2 PAPAS GRANDES PYR', N'2 PAPAS FRITAS GRANDES', 3.99, 0, 1, N'258425', N'/images/products/258425-2-papas-grandes-pyr.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (111, 21, N'PARTE Y COMPARTE CRUNCH', N'6 PRESAS + 2 RUSTER CON QUESO + 1 PAPA FRITA GRANDE + GASEOSA 1 LT', 14.99, 1, 1, N'258428', N'/images/products/258428-parte-y-comparte-crunch.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (112, 22, N'CHICKY LUNCH RUSTER', N'1  RUSTER + 1 PAPA FRITA REG + 1 JUGO DELI + 1 KINDER JOY', 5.50, 1, 1, N'258545', N'/images/products/258545-chicky-lunch-ruster.webp', NULL, N'AHORA A MENOR PRECIO');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (113, 22, N'CHICKY LUNCH', N'1 PRESA + 1 PAPA FRITA REG + JUGO TRU + KINDER JOY', 5.50, 1, 1, N'258332', N'/images/products/258332-chicky-lunch.webp', NULL, NULL);
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (114, 23, N'FESTIN VARIEDAD APP', N'7 PRESAS DE POLLO KFC + 6 ALITAS PICANTES + 1 POP CORN GRANDE + 1 PAPA FRITA GRANDE + 1 GASEOSA 1.5L', 18.40, 1, 1, N'KFC-CYBER-1', N'/images/products/281246-festin-variedad.webp', 22.99, N'-20% OFF');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (115, 23, N'PARTE Y COMPARTE ALITAS APP', N'4 PRESAS DE POLLO + 6 ALITAS PICANTES + 1 POP CORN + 2 PAPAS FRITAS + 2 BEBIDAS', 11.60, 1, 1, N'KFC-CYBER-2', N'/images/products/264657-parte-y-comparte-xl.webp', 14.50, N'-20% OFF');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (116, 24, N'CUPON PARTE Y COMPARTE 5 PRESAS APP', N'5 PRESAS + 2 PAPAS FRITAS REGULARES + 2 BEBIDAS PERSONALES', 9.50, 1, 1, N'KFC-CUPON-5P', N'/images/products/258279-parte-y-comparte-5-presas.webp', 13.50, N'CUPON APP');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (117, 25, N'AGRANDA A VASO 22 ONZ', N'AGRANDA TU BEBIDA A VASO DE 22 ONZAS', 0.70, 0, 1, N'KFC-EXT-22OZ', N'/images/extras/sabor-de-bebida-pepsi-black.webp', NULL, N'EXTRA');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (118, 25, N'MEGA AGRANDADO', N'AGRANDA PAPA REG. A GDE. Y BEBIDA DE 12 OZ. A 22 OZ.', 1.50, 0, 1, N'KFC-EXT-MEGA', N'/images/extras/mejora-tu-combo-mega-agrandado.webp', NULL, N'EXTRA');
INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES (119, 25, N'CAMBIO PAPAS X AROS DE CEBOLLA X5', N'CAMBIA TUS PAPAS REGULARES POR 5 AROS DE CEBOLLA', 0.99, 0, 1, N'KFC-EXT-AROS', N'/images/products/276964-aros-de-cebolla-x-5.webp', NULL, N'EXTRA');
SET IDENTITY_INSERT dbo.PRODUCTO OFF;
GO
/* ======================== 3. CLIENTES Y PEDIDOS INICIALES (ORIENTE) ======================== */
SET IDENTITY_INSERT dbo.CLIENTE ON;
INSERT INTO dbo.CLIENTE (id_cliente, identificacion, tipo_identificacion, nombre, telefono, direccion, correo) VALUES (1, N'9999999999999', N'FINAL', N'CONSUMIDOR FINAL', N'062886100', N'Av. 15 de Noviembre y Juan Montalvo, Plaza Tena Local 4', N'consumidorfinal@kfc.com.ec');
INSERT INTO dbo.CLIENTE (id_cliente, identificacion, tipo_identificacion, nombre, telefono, direccion, correo) VALUES (2, N'1500456122', N'CEDULA', N'MATEO GREFA SHIGUANGO', N'0993344556', N'Barrio Central Av. 15 de Noviembre 210', N'mgrefa@gmail.com');
INSERT INTO dbo.CLIENTE (id_cliente, identificacion, tipo_identificacion, nombre, telefono, direccion, correo) VALUES (3, N'1500789233', N'CEDULA', N'VALERIA YUMBO TAPUY', N'0982233445', N'Parroquia Archidona Calle Rocafuerte', N'vyumbo@hotmail.com');
INSERT INTO dbo.CLIENTE (id_cliente, identificacion, tipo_identificacion, nombre, telefono, direccion, correo) VALUES (4, N'1600345670', N'CEDULA', N'DIEGO CERDA ANDI', N'0996677889', N'Sector Paushiyacu Av. Pano', N'dcerda@outlook.com');
INSERT INTO dbo.CLIENTE (id_cliente, identificacion, tipo_identificacion, nombre, telefono, direccion, correo) VALUES (5, N'1710034065', N'CEDULA', N'SOFIA CHAVEZ VILLACIS', N'062881234', N'Barrio San Jose Calle Juan Montalvo 85', N'schavez@gmail.com');
SET IDENTITY_INSERT dbo.CLIENTE OFF;
GO

-- Pedido #1 (ORIENTE)
SET IDENTITY_INSERT dbo.PEDIDO ON;
INSERT INTO dbo.PEDIDO (id_pedido, id_maquina, id_modalidad, numero_orden, fecha_hora, estado_pedido, region_nodo, sincronizado, fecha_sincronizacion, detalle_personalizacion) VALUES (1, 3, 1, N'O-101', N'2026-12-07 11:38:00', N'PAGADO', N'ORIENTE', 0, NULL, N'Receta Original · Bebida Pepsi');
SET IDENTITY_INSERT dbo.PEDIDO OFF;
SET IDENTITY_INSERT dbo.PAGO ON;
INSERT INTO dbo.PAGO (id_pago, id_pedido, id_metodo_pago, monto, fecha_hora, estado) VALUES (1, 1, 1, 8.50, N'2026-12-07 11:38:00', N'APROBADO');
SET IDENTITY_INSERT dbo.PAGO OFF;
SET IDENTITY_INSERT dbo.COMPROBANTE_PAGO ON;
INSERT INTO dbo.COMPROBANTE_PAGO (id_comprobante_pago, id_pago, nombre_comercial, ruc_comercio, direccion_comercio, telefono_comercio, ciudad, marca_tarjeta, adquirente, tarjeta_enmascarada, lote, referencia, codigo_comercio, codigo_terminal, tienda, canal, fecha_hora, base_consumo_15, base_consumo_0, subtotal_consumo, iva, total, nombre_cliente) VALUES (1, 1, N'KFC ECUADOR', N'1790016919001', N'Av. 15 de Noviembre y Juan Montalvo, Plaza Tena Local 4', N'062886100', N'TENA', N'VISA', N'DATAFAST', N'****4321', N'000105', N'REF-O101', N'1790016919', N'KIOSK-ORIENTE-01', N'003', N'KIOSKO', N'2026-12-07 11:38:00', 7.39, 0.00, 7.39, 1.11, 8.50, N'CONSUMIDOR FINAL');
SET IDENTITY_INSERT dbo.COMPROBANTE_PAGO OFF;
SET IDENTITY_INSERT dbo.CABECERA_FACTURA ON;
INSERT INTO dbo.CABECERA_FACTURA (id_factura, id_pedido, id_cliente, id_tipo, numero_factura, numero_comprobante, clave_acceso, transaccion, codigo_local, fecha_emision, ambiente, tipo_emision, identificacion_cliente, nombre_cliente, telefono_cliente, direccion_cliente, correo_cliente, cajero) VALUES (1, 1, 1, 2, N'003-101-000001001', N'000001001', N'0712202601179001691900120031010000010011234567811', N'TRX-O101', N'KFC-TENA', N'2026-12-07 11:38:00', N'PRODUCCION', N'NORMAL', N'9999999999999', N'CONSUMIDOR FINAL', N'062886100', N'Av. 15 de Noviembre y Juan Montalvo, Plaza Tena Local 4', N'consumidorfinal@kfc.com.ec', N'KIOSK-ORIENTE-01');
SET IDENTITY_INSERT dbo.CABECERA_FACTURA OFF;
INSERT INTO dbo.DETALLE_FACTURA (id_factura, id_producto, cantidad, descripcion, precio_unitario, valor, descuento, subtotal_sin_impuestos, subtotal_iva_15, iva_15, total, forma_pago) VALUES (1, 1, 1, N'Combo Big Box Receta Secreta', 7.3913, 7.3913, 0.00, 7.39, 7.39, 1.11, 8.50, N'TARJETA DE DEBITO');
GO

-- Pedido #2 (ORIENTE)
SET IDENTITY_INSERT dbo.PEDIDO ON;
INSERT INTO dbo.PEDIDO (id_pedido, id_maquina, id_modalidad, numero_orden, fecha_hora, estado_pedido, region_nodo, sincronizado, fecha_sincronizacion, detalle_personalizacion) VALUES (2, 3, 2, N'O-102', N'2026-12-07 12:01:00', N'PAGADO', N'ORIENTE', 0, NULL, N'Receta Original · Bebida Pepsi');
SET IDENTITY_INSERT dbo.PEDIDO OFF;
SET IDENTITY_INSERT dbo.PAGO ON;
INSERT INTO dbo.PAGO (id_pago, id_pedido, id_metodo_pago, monto, fecha_hora, estado) VALUES (2, 2, 2, 10.49, N'2026-12-07 12:01:00', N'APROBADO');
SET IDENTITY_INSERT dbo.PAGO OFF;
SET IDENTITY_INSERT dbo.COMPROBANTE_PAGO ON;
INSERT INTO dbo.COMPROBANTE_PAGO (id_comprobante_pago, id_pago, nombre_comercial, ruc_comercio, direccion_comercio, telefono_comercio, ciudad, marca_tarjeta, adquirente, tarjeta_enmascarada, lote, referencia, codigo_comercio, codigo_terminal, tienda, canal, fecha_hora, base_consumo_15, base_consumo_0, subtotal_consumo, iva, total, nombre_cliente) VALUES (2, 2, N'KFC ECUADOR', N'1790016919001', N'Av. 15 de Noviembre y Juan Montalvo, Plaza Tena Local 4', N'062886100', N'TENA', N'VISA', N'DATAFAST', N'****4321', N'000105', N'REF-O102', N'1790016919', N'KIOSK-ORIENTE-01', N'003', N'KIOSKO', N'2026-12-07 12:01:00', 9.12, 0.00, 9.12, 1.37, 10.49, N'MATEO GREFA SHIGUANGO');
SET IDENTITY_INSERT dbo.COMPROBANTE_PAGO OFF;
SET IDENTITY_INSERT dbo.CABECERA_FACTURA ON;
INSERT INTO dbo.CABECERA_FACTURA (id_factura, id_pedido, id_cliente, id_tipo, numero_factura, numero_comprobante, clave_acceso, transaccion, codigo_local, fecha_emision, ambiente, tipo_emision, identificacion_cliente, nombre_cliente, telefono_cliente, direccion_cliente, correo_cliente, cajero) VALUES (2, 2, 2, 1, N'003-101-000001002', N'000001002', N'0712202601179001691900120031010000010021234567811', N'TRX-O102', N'KFC-TENA', N'2026-12-07 12:01:00', N'PRODUCCION', N'NORMAL', N'1500456122', N'MATEO GREFA SHIGUANGO', N'0993344556', N'Barrio Central Av. 15 de Noviembre 210', N'mgrefa@gmail.com', N'KIOSK-ORIENTE-01');
SET IDENTITY_INSERT dbo.CABECERA_FACTURA OFF;
INSERT INTO dbo.DETALLE_FACTURA (id_factura, id_producto, cantidad, descripcion, precio_unitario, valor, descuento, subtotal_sin_impuestos, subtotal_iva_15, iva_15, total, forma_pago) VALUES (2, 2, 1, N'Combo 2 Presas Clásico', 4.3391, 4.3391, 0.00, 4.34, 4.34, 0.65, 4.99, N'TARJETA DE CREDITO');
INSERT INTO dbo.DETALLE_FACTURA (id_factura, id_producto, cantidad, descripcion, precio_unitario, valor, descuento, subtotal_sin_impuestos, subtotal_iva_15, iva_15, total, forma_pago) VALUES (2, 4, 1, N'Combo Twister Clásico', 4.7826, 4.7826, 0.00, 4.78, 4.78, 0.72, 5.50, N'TARJETA DE CREDITO');
GO

-- Pedido #3 (ORIENTE)
SET IDENTITY_INSERT dbo.PEDIDO ON;
INSERT INTO dbo.PEDIDO (id_pedido, id_maquina, id_modalidad, numero_orden, fecha_hora, estado_pedido, region_nodo, sincronizado, fecha_sincronizacion, detalle_personalizacion) VALUES (3, 3, 1, N'O-103', N'2026-12-07 12:24:00', N'PAGADO', N'ORIENTE', 0, NULL, N'Receta Original · Bebida Pepsi');
SET IDENTITY_INSERT dbo.PEDIDO OFF;
SET IDENTITY_INSERT dbo.PAGO ON;
INSERT INTO dbo.PAGO (id_pago, id_pedido, id_metodo_pago, monto, fecha_hora, estado) VALUES (3, 3, 3, 6.25, N'2026-12-07 12:24:00', N'APROBADO');
SET IDENTITY_INSERT dbo.PAGO OFF;
SET IDENTITY_INSERT dbo.COMPROBANTE_PAGO ON;
INSERT INTO dbo.COMPROBANTE_PAGO (id_comprobante_pago, id_pago, nombre_comercial, ruc_comercio, direccion_comercio, telefono_comercio, ciudad, marca_tarjeta, adquirente, tarjeta_enmascarada, lote, referencia, codigo_comercio, codigo_terminal, tienda, canal, fecha_hora, base_consumo_15, base_consumo_0, subtotal_consumo, iva, total, nombre_cliente) VALUES (3, 3, N'KFC ECUADOR', N'1790016919001', N'Av. 15 de Noviembre y Juan Montalvo, Plaza Tena Local 4', N'062886100', N'TENA', N'DEUNA QR', N'DATAFAST', N'****4321', N'000105', N'REF-O103', N'1790016919', N'KIOSK-ORIENTE-01', N'003', N'KIOSKO', N'2026-12-07 12:24:00', 5.43, 0.00, 5.43, 0.82, 6.25, N'VALERIA YUMBO TAPUY');
SET IDENTITY_INSERT dbo.COMPROBANTE_PAGO OFF;
SET IDENTITY_INSERT dbo.CABECERA_FACTURA ON;
INSERT INTO dbo.CABECERA_FACTURA (id_factura, id_pedido, id_cliente, id_tipo, numero_factura, numero_comprobante, clave_acceso, transaccion, codigo_local, fecha_emision, ambiente, tipo_emision, identificacion_cliente, nombre_cliente, telefono_cliente, direccion_cliente, correo_cliente, cajero) VALUES (3, 3, 3, 1, N'003-101-000001003', N'000001003', N'0712202601179001691900120031010000010031234567811', N'TRX-O103', N'KFC-TENA', N'2026-12-07 12:24:00', N'PRODUCCION', N'NORMAL', N'1500789233', N'VALERIA YUMBO TAPUY', N'0982233445', N'Parroquia Archidona Calle Rocafuerte', N'vyumbo@hotmail.com', N'KIOSK-ORIENTE-01');
SET IDENTITY_INSERT dbo.CABECERA_FACTURA OFF;
INSERT INTO dbo.DETALLE_FACTURA (id_factura, id_producto, cantidad, descripcion, precio_unitario, valor, descuento, subtotal_sin_impuestos, subtotal_iva_15, iva_15, total, forma_pago) VALUES (3, 3, 1, N'Combo 3 Presas Original', 5.4348, 5.4348, 0.00, 5.43, 5.43, 0.82, 6.25, N'TRANSFERENCIA / DEUNA QR');
GO

-- Pedido #4 (ORIENTE)
SET IDENTITY_INSERT dbo.PEDIDO ON;
INSERT INTO dbo.PEDIDO (id_pedido, id_maquina, id_modalidad, numero_orden, fecha_hora, estado_pedido, region_nodo, sincronizado, fecha_sincronizacion, detalle_personalizacion) VALUES (4, 3, 2, N'O-104', N'2026-12-07 12:47:00', N'PAGADO', N'ORIENTE', 0, NULL, N'Receta Original · Bebida Pepsi');
SET IDENTITY_INSERT dbo.PEDIDO OFF;
SET IDENTITY_INSERT dbo.PAGO ON;
INSERT INTO dbo.PAGO (id_pago, id_pedido, id_metodo_pago, monto, fecha_hora, estado) VALUES (4, 4, 4, 12.00, N'2026-12-07 12:47:00', N'APROBADO');
SET IDENTITY_INSERT dbo.PAGO OFF;
SET IDENTITY_INSERT dbo.COMPROBANTE_PAGO ON;
INSERT INTO dbo.COMPROBANTE_PAGO (id_comprobante_pago, id_pago, nombre_comercial, ruc_comercio, direccion_comercio, telefono_comercio, ciudad, marca_tarjeta, adquirente, tarjeta_enmascarada, lote, referencia, codigo_comercio, codigo_terminal, tienda, canal, fecha_hora, base_consumo_15, base_consumo_0, subtotal_consumo, iva, total, nombre_cliente) VALUES (4, 4, N'KFC ECUADOR', N'1790016919001', N'Av. 15 de Noviembre y Juan Montalvo, Plaza Tena Local 4', N'062886100', N'TENA', N'EFECTIVO', N'DATAFAST', N'****4321', N'000105', N'REF-O104', N'1790016919', N'KIOSK-ORIENTE-01', N'003', N'KIOSKO', N'2026-12-07 12:47:00', 10.43, 0.00, 10.43, 1.57, 12.00, N'DIEGO CERDA ANDI');
SET IDENTITY_INSERT dbo.COMPROBANTE_PAGO OFF;
SET IDENTITY_INSERT dbo.CABECERA_FACTURA ON;
INSERT INTO dbo.CABECERA_FACTURA (id_factura, id_pedido, id_cliente, id_tipo, numero_factura, numero_comprobante, clave_acceso, transaccion, codigo_local, fecha_emision, ambiente, tipo_emision, identificacion_cliente, nombre_cliente, telefono_cliente, direccion_cliente, correo_cliente, cajero) VALUES (4, 4, 4, 1, N'003-101-000001004', N'000001004', N'0712202601179001691900120031010000010041234567811', N'TRX-O104', N'KFC-TENA', N'2026-12-07 12:47:00', N'PRODUCCION', N'NORMAL', N'1600345670', N'DIEGO CERDA ANDI', N'0996677889', N'Sector Paushiyacu Av. Pano', N'dcerda@outlook.com', N'KIOSK-ORIENTE-01');
SET IDENTITY_INSERT dbo.CABECERA_FACTURA OFF;
INSERT INTO dbo.DETALLE_FACTURA (id_factura, id_producto, cantidad, descripcion, precio_unitario, valor, descuento, subtotal_sin_impuestos, subtotal_iva_15, iva_15, total, forma_pago) VALUES (4, 4, 1, N'Combo Twister Clásico', 4.7826, 4.7826, 0.00, 4.78, 4.78, 0.72, 5.50, N'EFECTIVO EN CAJA');
INSERT INTO dbo.DETALLE_FACTURA (id_factura, id_producto, cantidad, descripcion, precio_unitario, valor, descuento, subtotal_sin_impuestos, subtotal_iva_15, iva_15, total, forma_pago) VALUES (4, 6, 1, N'Combo Kentucky Crunch Sandwich', 5.6522, 5.6522, 0.00, 5.65, 5.65, 0.85, 6.50, N'EFECTIVO EN CAJA');
GO

-- Pedido #5 (ORIENTE)
SET IDENTITY_INSERT dbo.PEDIDO ON;
INSERT INTO dbo.PEDIDO (id_pedido, id_maquina, id_modalidad, numero_orden, fecha_hora, estado_pedido, region_nodo, sincronizado, fecha_sincronizacion, detalle_personalizacion) VALUES (5, 3, 1, N'O-105', N'2026-12-07 13:10:00', N'PAGADO', N'ORIENTE', 0, NULL, N'Receta Original · Bebida Pepsi');
SET IDENTITY_INSERT dbo.PEDIDO OFF;
SET IDENTITY_INSERT dbo.PAGO ON;
INSERT INTO dbo.PAGO (id_pago, id_pedido, id_metodo_pago, monto, fecha_hora, estado) VALUES (5, 5, 1, 5.99, N'2026-12-07 13:10:00', N'APROBADO');
SET IDENTITY_INSERT dbo.PAGO OFF;
SET IDENTITY_INSERT dbo.COMPROBANTE_PAGO ON;
INSERT INTO dbo.COMPROBANTE_PAGO (id_comprobante_pago, id_pago, nombre_comercial, ruc_comercio, direccion_comercio, telefono_comercio, ciudad, marca_tarjeta, adquirente, tarjeta_enmascarada, lote, referencia, codigo_comercio, codigo_terminal, tienda, canal, fecha_hora, base_consumo_15, base_consumo_0, subtotal_consumo, iva, total, nombre_cliente) VALUES (5, 5, N'KFC ECUADOR', N'1790016919001', N'Av. 15 de Noviembre y Juan Montalvo, Plaza Tena Local 4', N'062886100', N'TENA', N'VISA', N'DATAFAST', N'****4321', N'000105', N'REF-O105', N'1790016919', N'KIOSK-ORIENTE-01', N'003', N'KIOSKO', N'2026-12-07 13:10:00', 5.21, 0.00, 5.21, 0.78, 5.99, N'SOFIA CHAVEZ VILLACIS');
SET IDENTITY_INSERT dbo.COMPROBANTE_PAGO OFF;
SET IDENTITY_INSERT dbo.CABECERA_FACTURA ON;
INSERT INTO dbo.CABECERA_FACTURA (id_factura, id_pedido, id_cliente, id_tipo, numero_factura, numero_comprobante, clave_acceso, transaccion, codigo_local, fecha_emision, ambiente, tipo_emision, identificacion_cliente, nombre_cliente, telefono_cliente, direccion_cliente, correo_cliente, cajero) VALUES (5, 5, 5, 1, N'003-101-000001005', N'000001005', N'0712202601179001691900120031010000010051234567811', N'TRX-O105', N'KFC-TENA', N'2026-12-07 13:10:00', N'PRODUCCION', N'NORMAL', N'1710034065', N'SOFIA CHAVEZ VILLACIS', N'062881234', N'Barrio San Jose Calle Juan Montalvo 85', N'schavez@gmail.com', N'KIOSK-ORIENTE-01');
SET IDENTITY_INSERT dbo.CABECERA_FACTURA OFF;
INSERT INTO dbo.DETALLE_FACTURA (id_factura, id_producto, cantidad, descripcion, precio_unitario, valor, descuento, subtotal_sin_impuestos, subtotal_iva_15, iva_15, total, forma_pago) VALUES (5, 5, 1, N'Combo Coronel Burger', 5.2087, 5.2087, 0.00, 5.21, 5.21, 0.78, 5.99, N'TARJETA DE DEBITO');
GO

/* Verificacion final */
SELECT N'SUCURSAL' AS Tabla, COUNT(*) AS Registros FROM dbo.SUCURSAL
UNION ALL SELECT N'MAQUINA', COUNT(*) FROM dbo.MAQUINA
UNION ALL SELECT N'CATEGORIA', COUNT(*) FROM dbo.CATEGORIA
UNION ALL SELECT N'PRODUCTO', COUNT(*) FROM dbo.PRODUCTO
UNION ALL SELECT N'CLIENTE', COUNT(*) FROM dbo.CLIENTE
UNION ALL SELECT N'PEDIDO', COUNT(*) FROM dbo.PEDIDO;
GO
