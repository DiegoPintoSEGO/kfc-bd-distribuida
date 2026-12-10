const express = require("express");
const cors = require("cors");
const dotenv = require("dotenv");
const { sql, getPool, getLocalPool, normRegion, REGIONES } = require("./db");
const { enviarFacturaPorCorreo, verificarMailer, mailerConfigurado, correoValido, htmlFactura } = require("./mailer");
const { validateBillingData } = require("./ecuadorValidators");
const {
  seedData,
  COUPONS_CATALOG,
  buildWizardConfigForProduct,
} = require("./catalogExtras");

dotenv.config();

const app = express();
app.use(cors());
app.use(express.json({ limit: "2mb" }));

const PORT = Number(process.env.PORT || 3001);
const NODO_REGION = (process.env.NODO_REGION || "SIERRA").toUpperCase();
const NODO_PROVEEDOR = process.env.NODO_PROVEEDOR || "LOCAL SSMS (localhost\\SQLDEV)";
const MASTER_DB = process.env.DB_MASTER_NAME || "KFC_Master";
// Hora de Ecuador (AWS y Azure trabajan en UTC)
const NOW_EC = "CAST(SYSDATETIMEOFFSET() AT TIME ZONE 'SA Pacific Standard Time' AS DATETIME2(0))";

function padZero(num, len) {
  return String(num).padStart(len, "0");
}

function generateSriAccessKey(fecha, ruc, estab, ptoEmi, secuencial) {
  const dd = padZero(fecha.getDate(), 2);
  const mm = padZero(fecha.getMonth() + 1, 2);
  const yyyy = String(fecha.getFullYear());
  const base48 = `${dd}${mm}${yyyy}01${ruc.padEnd(13, "0").slice(0, 13)}2${estab}${ptoEmi}${secuencial}123456781`;
  // Compute Modulo 11 check digit
  let factor = 2;
  let sum = 0;
  for (let i = base48.length - 1; i >= 0; i--) {
    sum += Number(base48[i]) * factor;
    factor = factor === 7 ? 2 : factor + 1;
  }
  const mod = 11 - (sum % 11);
  const dv = mod === 11 ? 0 : mod === 10 ? 1 : mod;
  return `${base48}${dv}`;
}

app.get("/api/health", async (_req, res) => {
  // Respuesta rápida (solo base local): la usa "Iniciar KFC.bat" para saber si el servidor arrancó
  try {
    const pool = await getLocalPool();
    const r = await pool.request().query("SELECT DB_NAME() AS db, @@SERVERNAME AS srv");
    res.json({
      ok: true,
      nodo: NODO_REGION,
      proveedor: NODO_PROVEEDOR,
      database: r.recordset[0]?.db,
      server: r.recordset[0]?.srv,
    });
  } catch (err) {
    res.status(500).json({ ok: false, error: err.message });
  }
});

// Correo: ¿está bien configurado?  -> http://localhost:3001/api/mail/estado
app.get("/api/mail/estado", async (_req, res) => {
  res.json(await verificarMailer());
});

// Correo: enviar una factura de ejemplo -> http://localhost:3001/api/mail/prueba?para=tucorreo@gmail.com
app.get("/api/mail/prueba", async (req, res) => {
  const para = String(req.query?.para || "").trim();
  if (!correoValido(para)) return res.status(400).json({ ok: false, error: "Indica ?para=correo@valido.com" });
  try {
    const info = await enviarFacturaPorCorreo({
      numero_orden: "99K",
      numero_factura: "001-010-000000999",
      clave_acceso: "0812202601179001691900120010100000009991234567811",
      fecha: new Date(),
      ambiente: "PRUEBAS",
      region: "SIERRA",
      maquina: "KIOSK-SIERRA-01",
      modalidad: "PARA LLEVAR",
      metodo_pago: "TARJETA DE CREDITO",
      emisor: { razon_social: "DELI INTERNACIONAL S.A.", nombre_comercial: "KFC ECUADOR", ruc: "1790016919001" },
      sucursal: { nombre: "KFC Centro Comercial Iñaquito", direccion: "Av. Amazonas y Av. Naciones Unidas", ciudad: "QUITO", telefono: "022924100" },
      cliente: { nombre: "CLIENTE DE PRUEBA", identificacion: "1722601810", tipo_identificacion: "CEDULA", direccion: "Quito", telefono: "0991234567", correo: para },
      lineas: [
        { cantidad: 1, descripcion: "BIG BOX RECARGADO", total: 6.99 },
        { cantidad: 2, descripcion: "GASEOSA 22 ONZ.", total: 3.98 },
      ],
      subtotal: 9.54,
      iva: 1.43,
      total: 10.97,
    });
    res.json({ ok: true, enviado_a: para, messageId: info.messageId });
  } catch (e) {
    res.status(500).json({ ok: false, error: e.message });
  }
});

// Correo: ver cómo se ve la factura en el navegador (no envía nada) -> http://localhost:3001/api/mail/vista-previa
app.get("/api/mail/vista-previa", (_req, res) => {
  res.type("html").send(
    htmlFactura({
      numero_orden: "99K", numero_factura: "001-010-000000999",
      clave_acceso: "0812202601179001691900120010100000009991234567811",
      fecha: new Date(), ambiente: "PRUEBAS", region: "SIERRA", maquina: "KIOSK-SIERRA-01",
      modalidad: "PARA LLEVAR", metodo_pago: "TARJETA DE CREDITO",
      emisor: { razon_social: "DELI INTERNACIONAL S.A.", nombre_comercial: "KFC ECUADOR", ruc: "1790016919001" },
      sucursal: { nombre: "KFC Centro Comercial Iñaquito", direccion: "Av. Amazonas y Av. Naciones Unidas", ciudad: "QUITO", telefono: "022924100" },
      cliente: { nombre: "CLIENTE DE PRUEBA", identificacion: "1722601810", tipo_identificacion: "CEDULA", direccion: "Quito", telefono: "0991234567", correo: "cliente@ejemplo.com" },
      lineas: [ { cantidad: 1, descripcion: "BIG BOX RECARGADO", total: 6.99 }, { cantidad: 2, descripcion: "GASEOSA 22 ONZ.", total: 3.98 } ],
      subtotal: 9.54, iva: 1.43, total: 10.97,
    })
  );
});

app.get("/api/sedes", async (_req, res) => {
  // Prueba de conexión a las 3 sedes (Sierra local, Costa AWS, Oriente Azure)
  const sedes = await Promise.all(
    REGIONES.map(async (reg) => {
      try {
        const pr = await getPool(reg);
        const x = await pr.request().query("SELECT DB_NAME() AS db, COUNT(*) AS pedidos FROM dbo.PEDIDO");
        return { region: reg, ok: true, database: x.recordset[0]?.db, pedidos: x.recordset[0]?.pedidos };
      } catch (e) {
        return { region: reg, ok: false, error: e.message };
      }
    })
  );
  res.json({ ok: sedes.every((x) => x.ok), sedes });
});

app.get("/api/config", async (_req, res) => {
  try {
    const pool = await getPool();
    const [matrizR, sucR, maqR, modR, metR] = await Promise.all([
      pool.request().query("SELECT TOP 1 * FROM dbo.MATRIZ"),
      pool.request().query("SELECT * FROM dbo.SUCURSAL ORDER BY id_sucursal"),
      pool
        .request()
        .query(
          `SELECT m.*, s.nombre AS sucursal_nombre, s.codigo_local, s.ciudad, s.region, s.codigo_establecimiento, s.direccion, s.telefono
           FROM dbo.MAQUINA m
           INNER JOIN dbo.SUCURSAL s ON m.id_sucursal = s.id_sucursal
           ORDER BY m.id_maquina`
        ),
      pool.request().query("SELECT * FROM dbo.MODALIDAD_CONSUMO ORDER BY id_modalidad"),
      pool.request().query("SELECT * FROM dbo.METODO_PAGO WHERE activo = 1 ORDER BY id_metodo_pago"),
    ]);

    res.json({
      nodo: {
        region: NODO_REGION,
        proveedor: NODO_PROVEEDOR,
        defaultIdMaquina: Number(process.env.DEFAULT_ID_MAQUINA || 1),
        database: process.env.DB_NAME || "KFC_Sierra",
        masterDatabase: MASTER_DB,
      },
      matriz: matrizR.recordset[0] || null,
      sucursales: sucR.recordset,
      maquinas: maqR.recordset,
      modalidades: modR.recordset,
      metodosPago: metR.recordset,
    });
  } catch (err) {
    console.error("[GET /api/config]", err);
    res.status(500).json({ error: err.message });
  }
});

app.get("/api/menu", async (_req, res) => {
  try {
    const pool = await getPool();
    const [catR, prodR] = await Promise.all([
      pool
        .request()
        .query(
          "SELECT id_categoria, nombre, activa, slug, imagen_url, orden_visual FROM dbo.CATEGORIA WHERE activa = 1 ORDER BY orden_visual, id_categoria"
        ),
      pool
        .request()
        .query(
          `SELECT p.id_producto, p.id_categoria, p.nombre, p.descripcion, p.precio, p.es_combo, p.disponible,
                  p.codigo_externo, p.imagen_url, p.precio_anterior, p.badge, c.nombre AS categoria_nombre
           FROM dbo.PRODUCTO p
           INNER JOIN dbo.CATEGORIA c ON p.id_categoria = c.id_categoria
           WHERE p.disponible = 1
           ORDER BY p.id_producto`
        ),
    ]);

    const dbProducts = prodR.recordset;
    const dbProductByName = new Map();
    const dbProductByExt = new Map();
    for (const p of dbProducts) {
      dbProductByName.set((p.nombre || "").toUpperCase().trim(), p);
      if (p.codigo_externo) dbProductByExt.set(String(p.codigo_externo), p);
    }

    // Build sections aligned with KFC Ecuador order + include CYBER MONDAY from screenshots
    const sections = [];
    const seenCatSlugs = new Set();

    const cyberProds = dbProducts
      .filter((p) => p.codigo_externo && String(p.codigo_externo).startsWith("KFC-CYBER"))
      .map((p) => enrichProduct(p));

    // Order from user's screenshots: REWARDS, CYBER MONDAY, then all KFC Ecuador categories
    for (const cat of seedData.categories) {
      if (seenCatSlugs.has(cat.slug)) continue;
      seenCatSlugs.add(cat.slug);

      const matchedProds = [];
      const seenLocalIds = new Set();

      for (const sp of cat.products) {
        const match =
          dbProductByExt.get(String(sp.externalId)) ||
          dbProductByName.get((sp.name || "").toUpperCase().trim());
        if (match && !seenLocalIds.has(match.id_producto)) {
          seenLocalIds.add(match.id_producto);
          matchedProds.push(
            enrichProduct({
              ...match,
              imagen_url: match.imagen_url || sp.image,
              badge: match.badge || sp.badge,
              precio_anterior: match.precio_anterior ?? sp.oldPrice,
            })
          );
        }
      }

      // Also include any legacy DB products for matching category names (e.g. Bebidas / Postres)
      const dbCat = catR.recordset.find(
        (c) => (c.slug && c.slug === cat.slug) || c.nombre.toUpperCase() === cat.name.toUpperCase()
      );

      sections.push({
        id_categoria: dbCat?.id_categoria || cat.order,
        slug: cat.slug,
        nombre: cat.name,
        imagen_url: cat.image || dbCat?.imagen_url || "/images/categories/combos.webp",
        orden_visual: cat.order,
        productos: matchedProds,
      });

      // Inject CYBER MONDAY right after REWARDS just like screenshot
      if (cat.slug === "rewards" && cyberProds.length > 0) {
        sections.push({
          id_categoria: dbCat?.id_categoria || 99,
          slug: "cyber-monday",
          nombre: "CYBER MONDAY",
          imagen_url: "/images/categories/para-compartir-2-o-3-personas.webp",
          orden_visual: 2,
          productos: cyberProds,
        });
      }
    }

    // Add Bebidas & Legacy items section if user wants individual drinks from original SQL seed
    const drinksAndClassic = dbProducts
      .filter((p) => p.id_producto >= 21 && p.id_producto <= 25)
      .map((p) => enrichProduct(p));

    // Add upsell items for CartView
    const upsellProducts = dbProducts
      .filter((p) =>
        ["PAPA FRITA GRANDE", "6 ALITAS PICANTES", "AROS DE CEBOLLA X 5", "AVALANCHA OREO"].some(
          (u) => (p.nombre || "").toUpperCase().includes(u)
        )
      )
      .slice(0, 4)
      .map((p) => enrichProduct(p));

    res.json({
      categories: sections,
      allProducts: dbProducts.map((p) => enrichProduct(p)),
      drinksClassic: drinksAndClassic,
      upsellProducts,
      coupons: COUPONS_CATALOG.map((c) => {
        const dbMatch = dbProductByExt.get(String(c.codigoExterno)) || dbProductByName.get(c.name.toUpperCase());
        return {
          ...c,
          id_producto: dbMatch?.id_producto || 1,
          wizard: buildWizardConfigForProduct({
            nombre: c.name,
            descripcion: c.description,
            es_combo: true,
            categoria_nombre: "CUPONES APP",
          }),
        };
      }),
    });
  } catch (err) {
    console.error("[GET /api/menu]", err);
    res.status(500).json({ error: err.message });
  }
});

function enrichProduct(p) {
  return {
    id_producto: p.id_producto,
    id_categoria: p.id_categoria,
    nombre: p.nombre,
    descripcion: p.descripcion,
    precio: Number(p.precio || 0),
    precio_anterior: p.precio_anterior ? Number(p.precio_anterior) : null,
    badge: p.badge || null,
    es_combo: Boolean(p.es_combo),
    imagen_url: p.imagen_url || "/images/products/258250-combo-ideal.webp",
    codigo_externo: p.codigo_externo || null,
    categoria_nombre: p.categoria_nombre || "",
    wizard: buildWizardConfigForProduct(p),
  };
}

app.get("/api/clientes/:identificacion", async (req, res) => {
  try {
    const ident = (req.params.identificacion || "").trim();
    if (!ident || ident === "9999999999999") {
      return res.json({ found: false, cliente: null });
    }
    // Se busca en la región pedida (?region=) o en las 3 sedes (primero la local)
    const regiones = req.query?.region ? [normRegion(req.query.region)] : REGIONES;
    for (const reg of regiones) {
      try {
        const pool = await getPool(reg);
        const r = await pool
          .request()
          .input("ident", sql.VarChar(13), ident)
          .query("SELECT TOP 1 * FROM dbo.CLIENTE WHERE identificacion = @ident");
        if (r.recordset.length > 0) {
          return res.json({ found: true, cliente: r.recordset[0], region: reg });
        }
      } catch (e) {
        console.warn(`[GET /api/clientes] sede ${reg} no disponible: ${e.message}`);
      }
    }
    res.json({ found: false, cliente: null });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post("/api/cupones/validar", async (req, res) => {
  try {
    const rawCode = String(req.body?.code || "KFC5PRESAS").trim().toUpperCase();
    const coupon =
      COUPONS_CATALOG.find((c) => c.code === rawCode) || COUPONS_CATALOG[0];

    const pool = await getPool();
    const r = await pool
      .request()
      .input("ext", sql.VarChar(40), coupon.codigoExterno)
      .input("nom", sql.VarChar(80), coupon.name)
      .query(
        "SELECT TOP 1 * FROM dbo.PRODUCTO WHERE codigo_externo = @ext OR UPPER(nombre) = UPPER(@nom)"
      );

    const dbProd = r.recordset[0];
    res.json({
      valid: true,
      coupon: {
        ...coupon,
        id_producto: dbProd?.id_producto || 1,
        imagen_url: dbProd?.imagen_url || coupon.image,
        wizard: buildWizardConfigForProduct({
          nombre: coupon.name,
          descripcion: coupon.description,
          es_combo: true,
          categoria_nombre: "CUPONES APP",
        }),
      },
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post("/api/pedidos", async (req, res) => {
  const {
    id_maquina = Number(process.env.DEFAULT_ID_MAQUINA || 1),
    id_modalidad = 2,
    id_metodo_pago = 1,
    metodo_pago_label = "TARJETA (MEDIANET)",
    region_nodo,
    cliente = {},
    es_consumidor_final = true,
    items = [],
  } = req.body || {};

  if (!Array.isArray(items) || items.length === 0) {
    return res.status(400).json({ error: "El carrito esta vacio." });
  }

  if (!es_consumidor_final) {
    const validation = validateBillingData(cliente);
    if (!validation.valid) {
      return res.status(400).json({
        error: validation.firstError,
        fieldErrors: validation.errors,
      });
    }
  }

  // La región de la máquina decide en qué base se guarda el pedido:
  // SIERRA -> KFC_Sierra (local) | COSTA -> KFC_Costa (AWS) | ORIENTE -> KFC_Amazonia (Azure)
  let regionPedido;
  let pool;
  try {
    const localPool = await getLocalPool();
    const regRes = await localPool
      .request()
      .input("idMaq", sql.Int, Number(id_maquina))
      .query(`SELECT TOP 1 s.region FROM dbo.MAQUINA m
              INNER JOIN dbo.SUCURSAL s ON m.id_sucursal = s.id_sucursal
              WHERE m.id_maquina = @idMaq`);
    regionPedido = normRegion(regRes.recordset[0]?.region || region_nodo || NODO_REGION);
    pool = await getPool(regionPedido);
  } catch (err) {
    console.error("[POST /api/pedidos] conexión", err);
    return res.status(503).json({ error: err.message });
  }
  const transaction = new sql.Transaction(pool);

  try {
    await transaction.begin();

    // 1. Lookup Machine + Branch + Matriz info
    const infoReq = new sql.Request(transaction);
    infoReq.input("idMaq", sql.Int, Number(id_maquina));
    const infoRes = await infoReq.query(`
      SELECT TOP 1
        m.id_maquina, m.codigo AS codigo_maquina,
        s.id_sucursal, s.codigo_establecimiento, s.codigo_local, s.nombre AS sucursal_nombre,
        s.ciudad, s.direccion AS sucursal_direccion, s.telefono AS sucursal_telefono, s.region,
        mt.ruc AS ruc_matriz, mt.nombre_comercial, mt.razon_social
      FROM dbo.MAQUINA m
      INNER JOIN dbo.SUCURSAL s ON m.id_sucursal = s.id_sucursal
      INNER JOIN dbo.MATRIZ mt ON s.id_matriz = mt.id_matriz
      WHERE m.id_maquina = @idMaq
    `);

    const nodeInfo = infoRes.recordset[0];
    if (!nodeInfo) {
      throw new Error(`Maquina ${id_maquina} no encontrada en SQL Server.`);
    }

    const effectiveRegion = regionPedido;

    // 2. Resolve or upsert CLIENTE
    let idCliente = 1;
    let cliIdent = "9999999999999";
    let cliTipoIdent = "FINAL";
    let cliNombre = "CONSUMIDOR FINAL";
    let cliTel = "9999999999";
    let cliDir = nodeInfo.sucursal_direccion || "AV. AMAZONAS N36-152";
    let cliCorreo = "consumidorfinal@kfc.com.ec";
    let idTipoComprobante = 2; // 2 = CONSUMIDOR FINAL

    if (!es_consumidor_final && cliente?.identificacion && cliente?.nombre) {
      cliIdent = String(cliente.identificacion).trim().slice(0, 13);
      cliTipoIdent = (cliente.tipo_identificacion || (cliIdent.length === 13 ? "RUC" : "CEDULA")).toUpperCase();
      cliNombre = String(cliente.nombre).trim().slice(0, 100);
      cliTel = String(cliente.telefono).trim().slice(0, 20);
      cliDir = String(cliente.direccion).trim().slice(0, 150);
      cliCorreo = String(cliente.correo).trim().slice(0, 100);
      idTipoComprobante = 1; // 1 = FACTURA ELECTRONICA

      const cliCheckReq = new sql.Request(transaction);
      cliCheckReq.input("ident", sql.VarChar(13), cliIdent);
      const cliExisting = await cliCheckReq.query(
        "SELECT TOP 1 id_cliente FROM dbo.CLIENTE WHERE identificacion = @ident"
      );

      if (cliExisting.recordset.length > 0) {
        idCliente = cliExisting.recordset[0].id_cliente;
        const cliUpd = new sql.Request(transaction);
        cliUpd
          .input("idCli", sql.Int, idCliente)
          .input("tipo", sql.VarChar(10), cliTipoIdent)
          .input("nom", sql.VarChar(100), cliNombre)
          .input("tel", sql.VarChar(20), cliTel)
          .input("dir", sql.VarChar(150), cliDir)
          .input("cor", sql.VarChar(100), cliCorreo);
        await cliUpd.query(
          "UPDATE dbo.CLIENTE SET tipo_identificacion=@tipo, nombre=@nom, telefono=@tel, direccion=@dir, correo=@cor WHERE id_cliente=@idCli"
        );
      } else {
        const cliIns = new sql.Request(transaction);
        cliIns
          .input("ident", sql.VarChar(13), cliIdent)
          .input("tipo", sql.VarChar(10), cliTipoIdent)
          .input("nom", sql.VarChar(100), cliNombre)
          .input("tel", sql.VarChar(20), cliTel)
          .input("dir", sql.VarChar(150), cliDir)
          .input("cor", sql.VarChar(100), cliCorreo);
        const insertedCli = await cliIns.query(
          "INSERT INTO dbo.CLIENTE (identificacion, tipo_identificacion, nombre, telefono, direccion, correo) OUTPUT INSERTED.id_cliente VALUES (@ident, @tipo, @nom, @tel, @dir, @cor)"
        );
        idCliente = insertedCli.recordset[0].id_cliente;
      }
    }

    // 3. Calculate totals & build line items (15% IVA included in kiosk prices)
    let grandTotal = 0;
    const invoiceLines = [];

    for (const item of items) {
      const qty = Math.max(1, Number(item.cantidad || 1));
      const basePrice = Number(item.precio_unitario || item.precio || 0);
      const extrasSum = Array.isArray(item.extras)
        ? item.extras.reduce((acc, ex) => acc + Number(ex.price || 0) * Number(ex.qty || 1), 0)
        : 0;
      const unitTotal = Number((basePrice + extrasSum).toFixed(2));
      const lineTotal = Number((unitTotal * qty).toFixed(2));
      grandTotal += lineTotal;

      const subNoTax = Number((lineTotal / 1.15).toFixed(2));
      const tax15 = Number((lineTotal - subNoTax).toFixed(2));
      const unitNoTax = Number((unitTotal / 1.15).toFixed(4));
      const valNoTax = Number((unitNoTax * qty).toFixed(4));

      const detailSummary = [
        item.nombre,
        item.receta ? `(${item.receta})` : "",
        item.bebidas?.length ? `[${item.bebidas.join(", ")}]` : "",
      ]
        .filter(Boolean)
        .join(" ")
        .slice(0, 240);

      invoiceLines.push({
        id_producto: Number(item.id_producto || 1),
        cantidad: qty,
        descripcion: detailSummary,
        precio_unitario: unitNoTax,
        valor: valNoTax,
        subtotal_sin_impuestos: subNoTax,
        subtotal_iva_15: subNoTax,
        iva_15: tax15,
        total: lineTotal,
      });
    }

    grandTotal = Number(grandTotal.toFixed(2));
    const totalBase15 = Number((grandTotal / 1.15).toFixed(2));
    const totalIva15 = Number((grandTotal - totalBase15).toFixed(2));

    // 4. Generate Order Number like 48K, 49K, 50K...
    const seqReq = new sql.Request(transaction);
    const maxRes = await seqReq.query("SELECT ISNULL(MAX(id_pedido), 35) AS max_id FROM dbo.PEDIDO");
    const nextOrderNum = Number(maxRes.recordset[0].max_id) + 13; // starts around 49K+
    const numeroOrden = `${nextOrderNum}K`;

    const ahora = new Date();
    const resumenPersonalizacion = JSON.stringify(
      items.map((it) => ({
        nombre: it.nombre,
        cantidad: it.cantidad,
        receta: it.receta || null,
        bebidas: it.bebidas || [],
        extras: (it.extras || []).map((e) => e.name),
      }))
    );

    // 5. INSERT PEDIDO (sincronizado = 0 so it stays queued locally until night sync!)
    const pedReq = new sql.Request(transaction);
    pedReq
      .input("idMaq", sql.Int, Number(id_maquina))
      .input("idMod", sql.Int, Number(id_modalidad))
      .input("numOrd", sql.VarChar(10), numeroOrden)
      .input("estado", sql.VarChar(20), "PAGADO")
      .input("region", sql.VarChar(20), effectiveRegion)
      .input("detPers", sql.NVarChar(sql.MAX), resumenPersonalizacion);

    const pedIns = await pedReq.query(`
      INSERT INTO dbo.PEDIDO (id_maquina, id_modalidad, numero_orden, fecha_hora, estado_pedido, region_nodo, sincronizado, detalle_personalizacion)
      OUTPUT INSERTED.id_pedido, INSERTED.fecha_hora
      VALUES (@idMaq, @idMod, @numOrd, ${NOW_EC}, @estado, @region, 0, @detPers)
    `);
    const idPedido = pedIns.recordset[0].id_pedido;

    // 6. INSERT PAGO
    const mpReq = new sql.Request(transaction);
    mpReq.input("idMp", sql.Int, Number(id_metodo_pago));
    const mpRes = await mpReq.query("SELECT TOP 1 * FROM dbo.METODO_PAGO WHERE id_metodo_pago = @idMp");
    const mpNombre = mpRes.recordset[0]?.nombre || metodo_pago_label || "TARJETA DE CREDITO";

    const pagoReq = new sql.Request(transaction);
    pagoReq
      .input("idPed", sql.Int, idPedido)
      .input("idMp", sql.Int, Number(id_metodo_pago))
      .input("monto", sql.Decimal(10, 2), grandTotal)
      .input("estado", sql.VarChar(20), mpNombre.includes("EFECTIVO") ? "PENDIENTE CAJA" : "APROBADO");

    const pagoIns = await pagoReq.query(`
      INSERT INTO dbo.PAGO (id_pedido, id_metodo_pago, monto, fecha_hora, estado)
      OUTPUT INSERTED.id_pago
      VALUES (@idPed, @idMp, @monto, ${NOW_EC}, @estado)
    `);
    const idPago = pagoIns.recordset[0].id_pago;

    // 7. INSERT COMPROBANTE_PAGO
    const adquirente = mpNombre.includes("DEUNA")
      ? "BANCO PICHINCHA"
      : mpNombre.includes("EFECTIVO")
      ? "CAJA LOCAL"
      : "MEDIANET";
    const marca = mpNombre.includes("DEUNA")
      ? "DEUNA QR"
      : mpNombre.includes("EFECTIVO")
      ? "EFECTIVO"
      : "VISA / MASTERCARD";
    const masked = mpNombre.includes("DEUNA")
      ? "DEUNA-PAGO-MOVIL"
      : mpNombre.includes("EFECTIVO")
      ? "PAGO-EN-CAJA"
      : "XXXX-XXXX-XXXX-4812";

    const compReq = new sql.Request(transaction);
    compReq
      .input("idPago", sql.Int, idPago)
      .input("nomCom", sql.VarChar(50), nodeInfo.nombre_comercial || "KFC ECUADOR")
      .input("rucCom", sql.VarChar(13), nodeInfo.ruc_matriz || "1790016919001")
      .input("dirCom", sql.VarChar(200), nodeInfo.sucursal_direccion)
      .input("telCom", sql.VarChar(20), nodeInfo.sucursal_telefono)
      .input("ciudad", sql.VarChar(50), nodeInfo.ciudad)
      .input("marca", sql.VarChar(30), marca)
      .input("adq", sql.VarChar(30), adquirente)
      .input("mask", sql.VarChar(20), masked)
      .input("lote", sql.VarChar(20), "000104")
      .input("ref", sql.VarChar(30), `REF-${padZero(idPedido * 1387, 6)}`)
      .input("codCom", sql.VarChar(20), `COM-${nodeInfo.codigo_establecimiento}892`)
      .input("codTerm", sql.VarChar(20), `POS-${nodeInfo.codigo_maquina}`.slice(0, 20))
      .input("tienda", sql.VarChar(10), nodeInfo.codigo_local)
      .input("canal", sql.VarChar(20), "AUTOPEDIDO")
      .input("base15", sql.Decimal(10, 2), totalBase15)
      .input("base0", sql.Decimal(10, 2), 0)
      .input("sub", sql.Decimal(10, 2), totalBase15)
      .input("iva", sql.Decimal(10, 2), totalIva15)
      .input("tot", sql.Decimal(10, 2), grandTotal)
      .input("nomCli", sql.VarChar(100), cliNombre);

    await compReq.query(`
      INSERT INTO dbo.COMPROBANTE_PAGO (
        id_pago, nombre_comercial, ruc_comercio, direccion_comercio, telefono_comercio, ciudad,
        marca_tarjeta, adquirente, tarjeta_enmascarada, lote, referencia, codigo_comercio, codigo_terminal,
        tienda, canal, fecha_hora, base_consumo_15, base_consumo_0, subtotal_consumo, iva, total, nombre_cliente
      ) VALUES (
        @idPago, @nomCom, @rucCom, @dirCom, @telCom, @ciudad,
        @marca, @adq, @mask, @lote, @ref, @codCom, @codTerm,
        @tienda, @canal, ${NOW_EC}, @base15, @base0, @sub, @iva, @tot, @nomCli
      )
    `);

    // 8. INSERT CABECERA_FACTURA
    const estab = padZero(nodeInfo.codigo_establecimiento || "001", 3);
    const ptoEmi = "010";
    const sec9 = padZero(idPedido, 9);
    const numeroFactura = `${estab}-${ptoEmi}-${sec9}`;
    const numeroComprobante = `FAC-${sec9}`;
    const claveAcceso = generateSriAccessKey(
      ahora,
      nodeInfo.ruc_matriz || "1790016919001",
      estab,
      ptoEmi,
      sec9
    );

    const facReq = new sql.Request(transaction);
    facReq
      .input("idPed", sql.Int, idPedido)
      .input("idCli", sql.Int, idCliente)
      .input("idTipo", sql.Int, idTipoComprobante)
      .input("numFac", sql.VarChar(20), numeroFactura)
      .input("numComp", sql.VarChar(20), numeroComprobante)
      .input("clave", sql.VarChar(49), claveAcceso)
      .input("trx", sql.VarChar(20), `TRX-${padZero(idPedido, 7)}`)
      .input("codLoc", sql.VarChar(10), nodeInfo.codigo_local)
      .input("amb", sql.VarChar(20), "PRODUCCION")
      .input("tipEmi", sql.VarChar(20), "NORMAL")
      .input("idCliStr", sql.VarChar(13), cliIdent)
      .input("nomCli", sql.VarChar(100), cliNombre)
      .input("telCli", sql.VarChar(20), cliTel)
      .input("dirCli", sql.VarChar(150), cliDir)
      .input("corCli", sql.VarChar(100), cliCorreo)
      .input("cajero", sql.VarChar(20), nodeInfo.codigo_maquina.slice(0, 20));

    const facIns = await facReq.query(`
      INSERT INTO dbo.CABECERA_FACTURA (
        id_pedido, id_cliente, id_tipo, numero_factura, numero_comprobante, clave_acceso,
        transaccion, codigo_local, fecha_emision, ambiente, tipo_emision,
        identificacion_cliente, nombre_cliente, telefono_cliente, direccion_cliente, correo_cliente, cajero
      )
      OUTPUT INSERTED.id_factura, INSERTED.orden
      VALUES (
        @idPed, @idCli, @idTipo, @numFac, @numComp, @clave,
        @trx, @codLoc, ${NOW_EC}, @amb, @tipEmi,
        @idCliStr, @nomCli, @telCli, @dirCli, @corCli, @cajero
      )
    `);
    const idFactura = facIns.recordset[0].id_factura;

    // 9. INSERT DETALLE_FACTURA
    for (const line of invoiceLines) {
      const detReq = new sql.Request(transaction);
      detReq
        .input("idFac", sql.Int, idFactura)
        .input("idProd", sql.Int, line.id_producto)
        .input("cant", sql.Int, line.cantidad)
        .input("desc", sql.VarChar(250), line.descripcion)
        .input("pu", sql.Decimal(12, 4), line.precio_unitario)
        .input("val", sql.Decimal(12, 4), line.valor)
        .input("descuento", sql.Decimal(10, 2), 0)
        .input("subSin", sql.Decimal(10, 2), line.subtotal_sin_impuestos)
        .input("sub15", sql.Decimal(10, 2), line.subtotal_iva_15)
        .input("iva15", sql.Decimal(10, 2), line.iva_15)
        .input("tot", sql.Decimal(10, 2), line.total)
        .input("fp", sql.VarChar(50), mpNombre);

      await detReq.query(`
        INSERT INTO dbo.DETALLE_FACTURA (
          id_factura, id_producto, cantidad, descripcion, precio_unitario, valor, descuento,
          subtotal_sin_impuestos, subtotal_iva_15, iva_15, total, forma_pago
        ) VALUES (
          @idFac, @idProd, @cant, @desc, @pu, @val, @descuento,
          @subSin, @sub15, @iva15, @tot, @fp
        )
      `);
    }

    await transaction.commit();

    // 10. Enviar la factura por correo (en segundo plano: no hace esperar al kiosko)
    let facturaEmail = { destino: null, estado: "SIN_CORREO" };
    if (!es_consumidor_final && correoValido(cliCorreo)) {
      if (!mailerConfigurado()) {
        facturaEmail = { destino: cliCorreo, estado: "NO_CONFIGURADO" };
      } else {
        facturaEmail = { destino: cliCorreo, estado: "ENVIANDO" };
        const datosFactura = {
          numero_orden: numeroOrden,
          numero_factura: numeroFactura,
          clave_acceso: claveAcceso,
          fecha: ahora,
          ambiente: "PRUEBAS",
          region: effectiveRegion,
          maquina: nodeInfo.codigo_maquina,
          modalidad: Number(id_modalidad) === 1 ? "COMER EN EL LOCAL" : "PARA LLEVAR",
          metodo_pago: mpNombre,
          emisor: {
            razon_social: nodeInfo.razon_social || "DELI INTERNACIONAL S.A.",
            nombre_comercial: nodeInfo.nombre_comercial || "KFC ECUADOR",
            ruc: nodeInfo.ruc_matriz || "1790016919001",
          },
          sucursal: {
            nombre: nodeInfo.sucursal_nombre,
            direccion: nodeInfo.sucursal_direccion,
            ciudad: nodeInfo.ciudad,
            telefono: nodeInfo.sucursal_telefono,
          },
          cliente: {
            nombre: cliNombre,
            identificacion: cliIdent,
            tipo_identificacion: cliTipoIdent,
            direccion: cliDir,
            telefono: cliTel,
            correo: cliCorreo,
          },
          lineas: invoiceLines,
          subtotal: totalBase15,
          iva: totalIva15,
          total: grandTotal,
        };
        enviarFacturaPorCorreo(datosFactura)
          .then((info) => console.log(`[MAIL] Factura ${numeroFactura} enviada a ${cliCorreo} (${info.messageId})`))
          .catch((e) => console.error(`[MAIL] No se pudo enviar la factura ${numeroFactura} a ${cliCorreo}: ${e.message}`));
      }
    }

    res.status(201).json({
      ok: true,
      pedido: {
        id_pedido: idPedido,
        numero_orden: numeroOrden,
        region_nodo: effectiveRegion,
        base_datos: pool.config.database,
        sincronizado: false,
        sucursal: nodeInfo.sucursal_nombre,
        maquina: nodeInfo.codigo_maquina,
        modalidad: Number(id_modalidad) === 1 ? "COMER EN EL LOCAL" : "PARA LLEVAR",
        metodo_pago: mpNombre,
        subtotal_sin_impuestos: totalBase15,
        iva_15: totalIva15,
        total: grandTotal,
        factura: {
          id_factura: idFactura,
          numero_factura: numeroFactura,
          clave_acceso: claveAcceso,
          identificacion: cliIdent,
          nombre: cliNombre,
        },
        factura_email: facturaEmail,
      },
    });
  } catch (err) {
    try {
      await transaction.rollback();
    } catch (_e) {
      // ignore rollback error
    }
    console.error("[POST /api/pedidos]", err);
    res.status(500).json({ error: err.message });
  }
});

app.get("/api/sync/estado", async (req, res) => {
  try {
    const localPool = await getLocalPool();
    const region = req.query?.region ? normRegion(req.query.region) : null;

    // Pedidos de la sede elegida (o de las 3 sedes en vivo si no se indica región)
    let resumen;
    let ultimos;
    if (region) {
      const pool = await getPool(region);
      const [pendR, ultR] = await Promise.all([
        pool.request().query(`
          SELECT
            ISNULL(SUM(CASE WHEN sincronizado = 0 THEN 1 ELSE 0 END), 0) AS pendientes,
            ISNULL(SUM(CASE WHEN sincronizado = 1 THEN 1 ELSE 0 END), 0) AS sincronizados,
            COUNT(*) AS total_local
          FROM dbo.PEDIDO
        `),
        pool.request().query(`
          SELECT TOP 10
            p.id_pedido, p.numero_orden, p.region_nodo, p.fecha_hora, p.sincronizado, p.fecha_sincronizacion,
            m.codigo AS maquina, s.nombre AS sucursal, pg.monto, mp.nombre AS metodo_pago, cf.numero_factura, cf.nombre_cliente
          FROM dbo.PEDIDO p
          INNER JOIN dbo.MAQUINA m ON p.id_maquina = m.id_maquina
          INNER JOIN dbo.SUCURSAL s ON m.id_sucursal = s.id_sucursal
          LEFT JOIN dbo.PAGO pg ON p.id_pedido = pg.id_pedido
          LEFT JOIN dbo.METODO_PAGO mp ON pg.id_metodo_pago = mp.id_metodo_pago
          LEFT JOIN dbo.CABECERA_FACTURA cf ON p.id_pedido = cf.id_pedido
          ORDER BY p.id_pedido DESC
        `),
      ]);
      resumen = pendR.recordset[0];
      ultimos = ultR.recordset;
    } else {
      const vivoR = await localPool.request().query(`
        SELECT region AS region_nodo, id_pedido, numero_orden, fecha_hora, sincronizado,
               sucursal, metodo_pago, monto, numero_factura, nombre_cliente
        FROM [${MASTER_DB}].dbo.vw_Pedidos_EnVivo
      `);
      const rows = vivoR.recordset;
      resumen = {
        pendientes: rows.filter((r) => !r.sincronizado).length,
        sincronizados: rows.filter((r) => r.sincronizado).length,
        total_local: rows.length,
      };
      ultimos = [...rows].sort((a, b) => new Date(b.fecha_hora) - new Date(a.fecha_hora)).slice(0, 10);
    }

    // Consolidado y log: siempre desde KFC_Master (servidor local)
    const [masterSummaryR, masterLogsR] = await Promise.all([
      localPool
        .request()
        .query(
          `SELECT p.region_origen, s.nombre AS sucursal, m.codigo AS maquina,
                  COUNT(*) AS total_pedidos, ISNULL(SUM(pg.monto), 0) AS total_ventas,
                  MAX(p.fecha_recepcion_master) AS ultima_sync
           FROM [${MASTER_DB}].[dbo].[PEDIDO] p
           INNER JOIN [${MASTER_DB}].[dbo].[MAQUINA] m ON p.id_maquina = m.id_maquina
           INNER JOIN [${MASTER_DB}].[dbo].[SUCURSAL] s ON m.id_sucursal = s.id_sucursal
           LEFT JOIN [${MASTER_DB}].[dbo].[PAGO] pg ON p.id_pedido = pg.id_pedido
           GROUP BY p.region_origen, s.nombre, m.codigo`
        )
        .catch(() => ({ recordset: [] })),
      localPool
        .request()
        .query(`SELECT TOP 6 * FROM [${MASTER_DB}].[dbo].[LOG_SINCRONIZACION] ORDER BY id_log DESC`)
        .catch(() => ({ recordset: [] })),
    ]);

    res.json({
      nodo: region || "TODAS",
      resumenLocal: resumen || { pendientes: 0, sincronizados: 0, total_local: 0 },
      ultimosPedidosLocales: ultimos || [],
      consolidadoMaster: masterSummaryR.recordset,
      logsMaster: masterLogsR.recordset,
    });
  } catch (err) {
    console.error("[GET /api/sync/estado]", err);
    res.status(500).json({ error: err.message });
  }
});

app.post("/api/sync/ejecutar", async (req, res) => {
  try {
    // region = SIERRA | COSTA | ORIENTE | TODAS
    const regionRaw = String(req.body?.region || "TODAS").toUpperCase();
    const pool = await getLocalPool();
    let filas;
    if (regionRaw === "TODAS") {
      const r = await pool.request().execute(`${MASTER_DB}.dbo.sp_SincronizarTodo`);
      filas = (r.recordsets || []).map((rs) => rs[0]).filter(Boolean);
    } else {
      const r = await pool
        .request()
        .input("Region", sql.VarChar(20), normRegion(regionRaw))
        .execute(`${MASTER_DB}.dbo.sp_SincronizarRegion`);
      filas = [r.recordset[0]].filter(Boolean);
    }
    const resultado = {
      pedidos_sincronizados: filas.reduce((a, f) => a + Number(f.pedidos_copiados || 0), 0),
      monto_total: filas.reduce((a, f) => a + Number(f.monto || 0), 0),
      errores: filas.reduce((a, f) => a + Number(f.errores || 0), 0),
      estado: filas.every((f) => ["OK", "SIN_PENDIENTES"].includes(f.estado)) ? "OK" : "CON ERRORES",
      detalle: filas,
    };
    res.json({ ok: resultado.estado === "OK", resultado });
  } catch (err) {
    console.error("[POST /api/sync/ejecutar]", err);
    res.status(500).json({ error: err.message });
  }
});

async function deleteUnsyncedOrders(pool, { region = null, idPedido = null } = {}) {
  const transaction = new sql.Transaction(pool);
  await transaction.begin();
  try {
    const filterSql = idPedido
      ? "p.sincronizado = 0 AND p.id_pedido = @idPed"
      : region
      ? "p.sincronizado = 0 AND UPPER(p.region_nodo) = UPPER(@reg)"
      : "p.sincronizado = 0";

    const addInputs = (reqObj) => {
      if (idPedido) reqObj.input("idPed", sql.Int, Number(idPedido));
      if (region) reqObj.input("reg", sql.VarChar(20), String(region));
      return reqObj;
    };

    const countRes = await addInputs(new sql.Request(transaction)).query(
      `SELECT COUNT(*) AS total FROM dbo.PEDIDO p WHERE ${filterSql}`
    );
    const totalToDelete = Number(countRes.recordset[0]?.total || 0);

    if (totalToDelete === 0) {
      await transaction.commit();
      return { eliminados: 0 };
    }

    await addInputs(new sql.Request(transaction)).query(`
      DELETE df
      FROM dbo.DETALLE_FACTURA df
      INNER JOIN dbo.CABECERA_FACTURA cf ON df.id_factura = cf.id_factura
      INNER JOIN dbo.PEDIDO p ON cf.id_pedido = p.id_pedido
      WHERE ${filterSql}
    `);

    await addInputs(new sql.Request(transaction)).query(`
      DELETE cf
      FROM dbo.CABECERA_FACTURA cf
      INNER JOIN dbo.PEDIDO p ON cf.id_pedido = p.id_pedido
      WHERE ${filterSql}
    `);

    await addInputs(new sql.Request(transaction)).query(`
      DELETE cp
      FROM dbo.COMPROBANTE_PAGO cp
      INNER JOIN dbo.PAGO pg ON cp.id_pago = pg.id_pago
      INNER JOIN dbo.PEDIDO p ON pg.id_pedido = p.id_pedido
      WHERE ${filterSql}
    `);

    await addInputs(new sql.Request(transaction)).query(`
      DELETE pg
      FROM dbo.PAGO pg
      INNER JOIN dbo.PEDIDO p ON pg.id_pedido = p.id_pedido
      WHERE ${filterSql}
    `);

    await addInputs(new sql.Request(transaction)).query(`
      DELETE p
      FROM dbo.PEDIDO p
      WHERE ${filterSql}
    `);

    await transaction.commit();
    return { eliminados: totalToDelete };
  } catch (err) {
    try {
      await transaction.rollback();
    } catch (_e) {
      // ignore rollback error
    }
    throw err;
  }
}

app.delete("/api/sync/pendientes", async (req, res) => {
  try {
    // Borra los no sincronizados de la sede indicada (?region=); por defecto la local
    const pool = await getPool(req.query?.region || "SIERRA");
    const result = await deleteUnsyncedOrders(pool, {});
    res.json({ ok: true, ...result });
  } catch (err) {
    console.error("[DELETE /api/sync/pendientes]", err);
    res.status(500).json({ error: err.message });
  }
});

app.delete("/api/sync/pendientes/:idPedido", async (req, res) => {
  try {
    const idPedido = Number(req.params.idPedido);
    if (!Number.isInteger(idPedido) || idPedido <= 0) {
      return res.status(400).json({ error: "ID de pedido inválido." });
    }
    const pool = await getPool(req.query?.region || "SIERRA");
    const result = await deleteUnsyncedOrders(pool, { idPedido });
    res.json({ ok: true, ...result });
  } catch (err) {
    console.error("[DELETE /api/sync/pendientes/:idPedido]", err);
    res.status(500).json({ error: err.message });
  }
});

app.listen(PORT, "0.0.0.0", () => {
  console.log(`=====================================================`);
  console.log(` KFC Kiosk Backend corriendo en http://localhost:${PORT}`);
  console.log(` Sedes: SIERRA (local) | COSTA (AWS) | ORIENTE (Azure) -> ${MASTER_DB}`);
  console.log(`=====================================================`);
});
