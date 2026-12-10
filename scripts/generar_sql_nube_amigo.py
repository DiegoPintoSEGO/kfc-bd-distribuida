"""
Genera los scripts SQL autocontenidos (Estructura de 14 tablas + Catalogo completo
de 25 categorias y 119 productos + 3 Sucursales + 3 Maquinas + Pedidos iniciales)
para enviarlos al companero que administra AWS (KFC_Costa) y Azure (KFC_Oriente / KFC_Amazonia).
"""

from pathlib import Path
from datetime import datetime, timedelta
import pyodbc

CONN_STR = (
    "DRIVER={ODBC Driver 17 for SQL Server};"
    "SERVER=localhost\\SQLDEV;"
    "DATABASE=KFC_Sierra;"
    "Trusted_Connection=yes;"
)

OUT_DIR = Path(r"c:\Universidad\5to Semestre\GBD\Parcial 2\sql\para_amigo_nube")
OUT_DIR.mkdir(parents=True, exist_ok=True)


def sql_str(val):
    if val is None:
        return "NULL"
    s = str(val).replace("'", "''")
    return f"N'{s}'"


def sql_num(val):
    if val is None:
        return "NULL"
    return str(val)


def sql_bit(val):
    if val is None:
        return "NULL"
    return "1" if bool(val) else "0"


def ecuador_mod10_cedula(prefix9: str) -> str:
    """Construye una cedula ecuatoriana 100% valida segun modulo 10."""
    coeffs = [2, 1, 2, 1, 2, 1, 2, 1, 2]
    total = 0
    for i, ch in enumerate(prefix9):
        p = int(ch) * coeffs[i]
        if p >= 10:
            p -= 9
        total += p
    dv = (10 - (total % 10)) % 10
    return f"{prefix9}{dv}"


def build_schema_ddl(default_region: str) -> str:
    return f"""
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
    region                  VARCHAR(20)  NULL,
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
    orden_visual    INT NOT NULL CONSTRAINT DF_CATEGORIA_orden DEFAULT (99),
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
    region_nodo             VARCHAR(20)  NOT NULL CONSTRAINT DF_PEDIDO_region_nodo DEFAULT ('{default_region}'),
    sincronizado            BIT          NOT NULL CONSTRAINT DF_PEDIDO_sincronizado DEFAULT (0),
    fecha_sincronizacion    DATETIME2(0) NULL,
    detalle_personalizacion NVARCHAR(MAX) NULL,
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
"""


def fetch_catalogs(cur):
    matriz = cur.execute(
        "SELECT id_matriz, ruc, razon_social, nombre_comercial, provincia, ciudad, parroquia, direccion, resolucion_gran_contribuyente, resolucion_contrib_especial, obligado_contabilidad FROM dbo.MATRIZ ORDER BY id_matriz"
    ).fetchall()
    sucursales = cur.execute(
        "SELECT id_sucursal, id_matriz, codigo_establecimiento, codigo_local, nombre, provincia, ciudad, parroquia, direccion, telefono, estado, region FROM dbo.SUCURSAL ORDER BY id_sucursal"
    ).fetchall()
    maquinas = cur.execute(
        "SELECT id_maquina, id_sucursal, codigo, ubicacion, estado FROM dbo.MAQUINA ORDER BY id_maquina"
    ).fetchall()
    modalidades = cur.execute(
        "SELECT id_modalidad, nombre FROM dbo.MODALIDAD_CONSUMO ORDER BY id_modalidad"
    ).fetchall()
    metodos = cur.execute(
        "SELECT id_metodo_pago, nombre, activo FROM dbo.METODO_PAGO ORDER BY id_metodo_pago"
    ).fetchall()
    tipos = cur.execute(
        "SELECT id_tipo, nombre FROM dbo.TIPO_COMPROBANTE ORDER BY id_tipo"
    ).fetchall()
    categorias = cur.execute(
        "SELECT id_categoria, nombre, activa, slug, imagen_url, orden_visual FROM dbo.CATEGORIA ORDER BY id_categoria"
    ).fetchall()
    productos = cur.execute(
        "SELECT id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge FROM dbo.PRODUCTO ORDER BY id_producto"
    ).fetchall()
    return {
        "matriz": matriz,
        "sucursales": sucursales,
        "maquinas": maquinas,
        "modalidades": modalidades,
        "metodos": metodos,
        "tipos": tipos,
        "categorias": categorias,
        "productos": productos,
    }


def build_seed_catalogs_sql(cat_data) -> str:
    lines = ["/* ======================== 2. CATALOGOS BASE ======================== */"]

    lines.append("SET IDENTITY_INSERT dbo.MATRIZ ON;")
    for r in cat_data["matriz"]:
        lines.append(
            f"INSERT INTO dbo.MATRIZ (id_matriz, ruc, razon_social, nombre_comercial, provincia, ciudad, parroquia, direccion, resolucion_gran_contribuyente, resolucion_contrib_especial, obligado_contabilidad) VALUES "
            f"({r[0]}, {sql_str(r[1])}, {sql_str(r[2])}, {sql_str(r[3])}, {sql_str(r[4])}, {sql_str(r[5])}, {sql_str(r[6])}, {sql_str(r[7])}, {sql_str(r[8])}, {sql_str(r[9])}, {sql_bit(r[10])});"
        )
    lines.append("SET IDENTITY_INSERT dbo.MATRIZ OFF;\nGO\n")

    lines.append("SET IDENTITY_INSERT dbo.SUCURSAL ON;")
    for r in cat_data["sucursales"]:
        lines.append(
            f"INSERT INTO dbo.SUCURSAL (id_sucursal, id_matriz, codigo_establecimiento, codigo_local, nombre, provincia, ciudad, parroquia, direccion, telefono, estado, region) VALUES "
            f"({r[0]}, {r[1]}, {sql_str(r[2])}, {sql_str(r[3])}, {sql_str(r[4])}, {sql_str(r[5])}, {sql_str(r[6])}, {sql_str(r[7])}, {sql_str(r[8])}, {sql_str(r[9])}, {sql_str(r[10])}, {sql_str(r[11])});"
        )
    lines.append("SET IDENTITY_INSERT dbo.SUCURSAL OFF;\nGO\n")

    lines.append("SET IDENTITY_INSERT dbo.MAQUINA ON;")
    for r in cat_data["maquinas"]:
        lines.append(
            f"INSERT INTO dbo.MAQUINA (id_maquina, id_sucursal, codigo, ubicacion, estado) VALUES "
            f"({r[0]}, {r[1]}, {sql_str(r[2])}, {sql_str(r[3])}, {sql_str(r[4])});"
        )
    lines.append("SET IDENTITY_INSERT dbo.MAQUINA OFF;\nGO\n")

    lines.append("SET IDENTITY_INSERT dbo.MODALIDAD_CONSUMO ON;")
    for r in cat_data["modalidades"]:
        lines.append(
            f"INSERT INTO dbo.MODALIDAD_CONSUMO (id_modalidad, nombre) VALUES ({r[0]}, {sql_str(r[1])});"
        )
    lines.append("SET IDENTITY_INSERT dbo.MODALIDAD_CONSUMO OFF;\nGO\n")

    lines.append("SET IDENTITY_INSERT dbo.METODO_PAGO ON;")
    for r in cat_data["metodos"]:
        lines.append(
            f"INSERT INTO dbo.METODO_PAGO (id_metodo_pago, nombre, activo) VALUES ({r[0]}, {sql_str(r[1])}, {sql_bit(r[2])});"
        )
    lines.append("SET IDENTITY_INSERT dbo.METODO_PAGO OFF;\nGO\n")

    lines.append("SET IDENTITY_INSERT dbo.TIPO_COMPROBANTE ON;")
    for r in cat_data["tipos"]:
        lines.append(
            f"INSERT INTO dbo.TIPO_COMPROBANTE (id_tipo, nombre) VALUES ({r[0]}, {sql_str(r[1])});"
        )
    lines.append("SET IDENTITY_INSERT dbo.TIPO_COMPROBANTE OFF;\nGO\n")

    lines.append("SET IDENTITY_INSERT dbo.CATEGORIA ON;")
    for r in cat_data["categorias"]:
        lines.append(
            f"INSERT INTO dbo.CATEGORIA (id_categoria, nombre, activa, slug, imagen_url, orden_visual) VALUES "
            f"({r[0]}, {sql_str(r[1])}, {sql_bit(r[2])}, {sql_str(r[3])}, {sql_str(r[4])}, {sql_num(r[5])});"
        )
    lines.append("SET IDENTITY_INSERT dbo.CATEGORIA OFF;\nGO\n")

    lines.append("SET IDENTITY_INSERT dbo.PRODUCTO ON;")
    for r in cat_data["productos"]:
        lines.append(
            f"INSERT INTO dbo.PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge) VALUES "
            f"({r[0]}, {r[1]}, {sql_str(r[2])}, {sql_str(r[3])}, {sql_num(r[4])}, {sql_bit(r[5])}, {sql_bit(r[6])}, {sql_str(r[7])}, {sql_str(r[8])}, {sql_num(r[9])}, {sql_str(r[10])});"
        )
    lines.append("SET IDENTITY_INSERT dbo.PRODUCTO OFF;\nGO\n")

    return "\n".join(lines)


def build_regional_clients_and_orders(region: str, cat_data) -> str:
    products = cat_data["productos"]
    # Pick 6 real products with valid IDs, names, and prices
    sample_prods = [p for p in products if p[6] and float(p[4] or 0) > 2.0][:6]

    if region == "COSTA":
        id_maquina = 2
        estab = "002"
        codigo_local = "KFC-MSOL"
        dir_comercio = "Av. Joaquin Orrantia y Juan Tanca Marengo, Mall del Sol Local P-15"
        tel_comercio = "042082100"
        ciudad = "GUAYAQUIL"
        terminal = "KIOSK-COSTA-01"
        pref = "C"
        clientes = [
            (1, "9999999999999", "FINAL", "CONSUMIDOR FINAL", "042082100", dir_comercio, "consumidorfinal@kfc.com.ec"),
            (2, ecuador_mod10_cedula("092345678"), "CEDULA", "CARLOS MENDOZA VERA", "0994123456", "Cdla. Alborada 5ta Etapa Mz 24 V 10", "cmendoza@gmail.com"),
            (3, ecuador_mod10_cedula("091876543"), "CEDULA", "ANDREA ZAMBRANO SOLIS", "0987654321", "Av. Francisco de Orellana Km 2.5", "azambrano@hotmail.com"),
            (4, ecuador_mod10_cedula("093210987"), "CEDULA", "LUIS NOBOA CEVALLOS", "0991122334", "Urdesa Central Calle Victor Emilio Estrada 412", "lnoboa@outlook.com"),
            (5, ecuador_mod10_cedula("094561234"), "CEDULA", "MARIA JOSE MACIAS", "042681234", "Cdla. Kennedy Norte Av. Luis Orrantia", "mjmacias@yahoo.com"),
        ]
    else:  # ORIENTE
        id_maquina = 3
        estab = "003"
        codigo_local = "KFC-TENA"
        dir_comercio = "Av. 15 de Noviembre y Juan Montalvo, Plaza Tena Local 4"
        tel_comercio = "062886100"
        ciudad = "TENA"
        terminal = "KIOSK-ORIENTE-01"
        pref = "O"
        clientes = [
            (1, "9999999999999", "FINAL", "CONSUMIDOR FINAL", "062886100", dir_comercio, "consumidorfinal@kfc.com.ec"),
            (2, ecuador_mod10_cedula("150045612"), "CEDULA", "MATEO GREFA SHIGUANGO", "0993344556", "Barrio Central Av. 15 de Noviembre 210", "mgrefa@gmail.com"),
            (3, ecuador_mod10_cedula("150078923"), "CEDULA", "VALERIA YUMBO TAPUY", "0982233445", "Parroquia Archidona Calle Rocafuerte", "vyumbo@hotmail.com"),
            (4, ecuador_mod10_cedula("160034567"), "CEDULA", "DIEGO CERDA ANDI", "0996677889", "Sector Paushiyacu Av. Pano", "dcerda@outlook.com"),
            (5, ecuador_mod10_cedula("171003406"), "CEDULA", "SOFIA CHAVEZ VILLACIS", "062881234", "Barrio San Jose Calle Juan Montalvo 85", "schavez@gmail.com"),
        ]

    lines = [f"/* ======================== 3. CLIENTES Y PEDIDOS INICIALES ({region}) ======================== */"]
    lines.append("SET IDENTITY_INSERT dbo.CLIENTE ON;")
    for c in clientes:
        lines.append(
            f"INSERT INTO dbo.CLIENTE (id_cliente, identificacion, tipo_identificacion, nombre, telefono, direccion, correo) VALUES "
            f"({c[0]}, {sql_str(c[1])}, {sql_str(c[2])}, {sql_str(c[3])}, {sql_str(c[4])}, {sql_str(c[5])}, {sql_str(c[6])});"
        )
    lines.append("SET IDENTITY_INSERT dbo.CLIENTE OFF;\nGO\n")

    metodos_map = {1: "TARJETA DE DEBITO", 2: "TARJETA DE CREDITO", 3: "TRANSFERENCIA / DEUNA QR", 4: "EFECTIVO EN CAJA"}
    base_dt = datetime(2026, 12, 7, 11, 15, 0)

    for idx in range(1, 6):
        id_ped = idx
        id_mod = 1 if idx % 2 == 1 else 2
        id_met = ((idx - 1) % 4) + 1
        id_cli = idx
        id_tipo = 2 if id_cli == 1 else 1
        cli = clientes[idx - 1]
        p1 = sample_prods[(idx - 1) % len(sample_prods)]
        p2 = sample_prods[(idx + 1) % len(sample_prods)]

        qty1 = 1
        qty2 = 1 if idx % 2 == 0 else 0
        total1 = round(float(p1[4]) * qty1, 2)
        total2 = round(float(p2[4]) * qty2, 2) if qty2 else 0.0
        grand_total = round(total1 + total2, 2)
        base15 = round(grand_total / 1.15, 2)
        iva15 = round(grand_total - base15, 2)

        dt = base_dt + timedelta(minutes=idx * 23)
        dt_str = dt.strftime("%Y-%m-%d %H:%M:%S")
        num_orden = f"{pref}-{100 + idx}"
        seq_str = str(1000 + idx).zfill(9)
        num_fac = f"{estab}-101-{seq_str}"
        clave = f"{dt.strftime('%d%m%Y')}0117900169190012{estab}101{seq_str}1234567811"[:49]

        lines.append(f"-- Pedido #{idx} ({region})")
        lines.append("SET IDENTITY_INSERT dbo.PEDIDO ON;")
        lines.append(
            f"INSERT INTO dbo.PEDIDO (id_pedido, id_maquina, id_modalidad, numero_orden, fecha_hora, estado_pedido, region_nodo, sincronizado, fecha_sincronizacion, detalle_personalizacion) VALUES "
            f"({id_ped}, {id_maquina}, {id_mod}, {sql_str(num_orden)}, {sql_str(dt_str)}, N'PAGADO', {sql_str(region)}, 0, NULL, {sql_str('Receta Original · Bebida Pepsi')});"
        )
        lines.append("SET IDENTITY_INSERT dbo.PEDIDO OFF;")

        lines.append("SET IDENTITY_INSERT dbo.PAGO ON;")
        lines.append(
            f"INSERT INTO dbo.PAGO (id_pago, id_pedido, id_metodo_pago, monto, fecha_hora, estado) VALUES "
            f"({id_ped}, {id_ped}, {id_met}, {grand_total:.2f}, {sql_str(dt_str)}, N'APROBADO');"
        )
        lines.append("SET IDENTITY_INSERT dbo.PAGO OFF;")

        marca = "VISA" if id_met in (1, 2) else ("DEUNA QR" if id_met == 3 else "EFECTIVO")
        lines.append("SET IDENTITY_INSERT dbo.COMPROBANTE_PAGO ON;")
        lines.append(
            f"INSERT INTO dbo.COMPROBANTE_PAGO (id_comprobante_pago, id_pago, nombre_comercial, ruc_comercio, direccion_comercio, telefono_comercio, ciudad, marca_tarjeta, adquirente, tarjeta_enmascarada, lote, referencia, codigo_comercio, codigo_terminal, tienda, canal, fecha_hora, base_consumo_15, base_consumo_0, subtotal_consumo, iva, total, nombre_cliente) VALUES "
            f"({id_ped}, {id_ped}, N'KFC ECUADOR', N'1790016919001', {sql_str(dir_comercio)}, {sql_str(tel_comercio)}, {sql_str(ciudad)}, {sql_str(marca)}, N'DATAFAST', N'****4321', N'000105', {sql_str(f'REF-{pref}{100+idx}')}, N'1790016919', {sql_str(terminal)}, {sql_str(estab)}, N'KIOSKO', {sql_str(dt_str)}, {base15:.2f}, 0.00, {base15:.2f}, {iva15:.2f}, {grand_total:.2f}, {sql_str(cli[3])});"
        )
        lines.append("SET IDENTITY_INSERT dbo.COMPROBANTE_PAGO OFF;")

        lines.append("SET IDENTITY_INSERT dbo.CABECERA_FACTURA ON;")
        lines.append(
            f"INSERT INTO dbo.CABECERA_FACTURA (id_factura, id_pedido, id_cliente, id_tipo, numero_factura, numero_comprobante, clave_acceso, transaccion, codigo_local, fecha_emision, ambiente, tipo_emision, identificacion_cliente, nombre_cliente, telefono_cliente, direccion_cliente, correo_cliente, cajero) VALUES "
            f"({id_ped}, {id_ped}, {id_cli}, {id_tipo}, {sql_str(num_fac)}, {sql_str(seq_str)}, {sql_str(clave)}, {sql_str(f'TRX-{pref}{100+idx}')}, {sql_str(codigo_local)}, {sql_str(dt_str)}, N'PRODUCCION', N'NORMAL', {sql_str(cli[1])}, {sql_str(cli[3])}, {sql_str(cli[4])}, {sql_str(cli[5])}, {sql_str(cli[6])}, {sql_str(terminal)});"
        )
        lines.append("SET IDENTITY_INSERT dbo.CABECERA_FACTURA OFF;")

        # Detalle(s)
        det_items = [(p1, qty1, total1)]
        if qty2 > 0:
            det_items.append((p2, qty2, total2))
        for p_item, q, t_line in det_items:
            sub_line = round(t_line / 1.15, 2)
            iva_line = round(t_line - sub_line, 2)
            pu_no_tax = round(float(p_item[4]) / 1.15, 4)
            val_no_tax = round(pu_no_tax * q, 4)
            lines.append(
                f"INSERT INTO dbo.DETALLE_FACTURA (id_factura, id_producto, cantidad, descripcion, precio_unitario, valor, descuento, subtotal_sin_impuestos, subtotal_iva_15, iva_15, total, forma_pago) VALUES "
                f"({id_ped}, {p_item[0]}, {q}, {sql_str(p_item[2])}, {pu_no_tax:.4f}, {val_no_tax:.4f}, 0.00, {sub_line:.2f}, {sub_line:.2f}, {iva_line:.2f}, {t_line:.2f}, {sql_str(metodos_map[id_met])});"
            )
        lines.append("GO\n")

    lines.append("""/* Verificacion final */
SELECT N'SUCURSAL' AS Tabla, COUNT(*) AS Registros FROM dbo.SUCURSAL
UNION ALL SELECT N'MAQUINA', COUNT(*) FROM dbo.MAQUINA
UNION ALL SELECT N'CATEGORIA', COUNT(*) FROM dbo.CATEGORIA
UNION ALL SELECT N'PRODUCTO', COUNT(*) FROM dbo.PRODUCTO
UNION ALL SELECT N'CLIENTE', COUNT(*) FROM dbo.CLIENTE
UNION ALL SELECT N'PEDIDO', COUNT(*) FROM dbo.PEDIDO;
GO
""")
    return "\n".join(lines)


def build_pull_sync_script() -> str:
    return """/* ============================================================================
   03_Sync_Pull_Desde_AWS_y_Azure_a_Master.sql
   Ejecutar en el servidor MASTER (ej. localhost\\SQLDEV en tu PC con SSMS)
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
"""


def main():
    cn = pyodbc.connect(CONN_STR)
    cur = cn.cursor()
    cat_data = fetch_catalogs(cur)
    cn.close()

    catalogs_sql = build_seed_catalogs_sql(cat_data)

    # 1. AWS SQL (KFC_Costa)
    aws_header = """/* ============================================================================
   01_AWS_KFC_Costa_Completo.sql
   NODO COSTA (AWS RDS SQL Server - Base de Datos: KFC_Costa)

   Incluye:
     - Creacion de BD KFC_Costa (si no existe)
     - Las 14 tablas exactas del modelo relacional + columnas del Kiosko
     - Las 3 sucursales (1 por region) y 3 maquinas (KIOSK-COSTA-01 = id 2)
     - Catalogo completo de KFC Ecuador (25 categorias, 119 productos)
     - 5 clientes y 5 pedidos iniciales en Guayaquil (listos con sincronizado = 0)

   Instrucciones: Abrir en SSMS conectado a AWS RDS y presionar F5.
   ============================================================================ */

USE master;
GO

IF DB_ID(N'KFC_Costa') IS NULL
BEGIN
    CREATE DATABASE KFC_Costa COLLATE Modern_Spanish_CI_AS;
END
GO

USE KFC_Costa;
GO

SET NOCOUNT ON;
GO
"""
    aws_content = (
        aws_header
        + build_schema_ddl("COSTA")
        + catalogs_sql
        + build_regional_clients_and_orders("COSTA", cat_data)
    )
    (OUT_DIR / "01_AWS_KFC_Costa_Completo.sql").write_text(aws_content, encoding="utf-8-sig")

    # 2. AZURE SQL (KFC_Amazonia / KFC_Oriente) - Sin USE para soportar Azure SQL PaaS!
    azure_header = """/* ============================================================================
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
"""
    azure_content = (
        azure_header
        + build_schema_ddl("ORIENTE")
        + catalogs_sql
        + build_regional_clients_and_orders("ORIENTE", cat_data)
    )
    (OUT_DIR / "02_AZURE_KFC_Oriente_Amazonia_Completo.sql").write_text(azure_content, encoding="utf-8-sig")

    # 3. Sync Pull script para Master
    (OUT_DIR / "03_Sync_Pull_Desde_AWS_y_Azure_a_Master.sql").write_text(build_pull_sync_script(), encoding="utf-8-sig")

    print(f"Generados 3 archivos en: {OUT_DIR}")
    for f in sorted(OUT_DIR.glob("*.sql")):
        print(f" - {f.name}: {f.stat().st_size} bytes")


if __name__ == "__main__":
    main()
