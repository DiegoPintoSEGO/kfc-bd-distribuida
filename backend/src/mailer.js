/* ============================================================================
   mailer.js - Envío de la factura electrónica por correo (Nodemailer + SMTP)
   Configuración en backend/.env:
     MAIL_ENABLED=true
     SMTP_HOST=smtp.gmail.com
     SMTP_PORT=465
     SMTP_SECURE=true
     SMTP_USER=tucorreo@gmail.com
     SMTP_PASS=contraseña de aplicación de 16 letras (NO la clave normal de Gmail)
     MAIL_FROM="KFC Kiosko - Proyecto ESPE <tucorreo@gmail.com>"
   ============================================================================ */
const nodemailer = require("nodemailer");

let transporter = null;

function mailerConfigurado() {
  return (
    String(process.env.MAIL_ENABLED || "false").toLowerCase() === "true" &&
    !!process.env.SMTP_HOST &&
    !!process.env.SMTP_USER &&
    !!process.env.SMTP_PASS
  );
}

function getTransporter() {
  if (!transporter) {
    const port = Number(process.env.SMTP_PORT || 465);
    transporter = nodemailer.createTransport({
      host: process.env.SMTP_HOST,
      port,
      secure: String(process.env.SMTP_SECURE ?? (port === 465)).toLowerCase() === "true",
      auth: { user: process.env.SMTP_USER, pass: process.env.SMTP_PASS },
    });
  }
  return transporter;
}

function correoValido(correo) {
  const c = String(correo || "").trim().toLowerCase();
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(c)) return false;
  if (c === "consumidorfinal@kfc.com.ec") return false;
  return true;
}

const esc = (v) =>
  String(v ?? "")
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;");
const money = (n) => `$ ${Number(n || 0).toFixed(2)}`;

function fechaEcuador(d) {
  return new Date(d).toLocaleString("es-EC", {
    timeZone: "America/Guayaquil",
    dateStyle: "short",
    timeStyle: "short",
  });
}

/** HTML de la factura (tablas + estilos en línea para que se vea bien en Gmail/Outlook). */
function htmlFactura(f) {
  const filas = f.lineas
    .map(
      (l) => `
        <tr>
          <td style="padding:8px 6px;border-bottom:1px solid #eee;text-align:center;">${l.cantidad}</td>
          <td style="padding:8px 6px;border-bottom:1px solid #eee;">${esc(l.descripcion)}</td>
          <td style="padding:8px 6px;border-bottom:1px solid #eee;text-align:right;white-space:nowrap;">${money(
            l.total / l.cantidad
          )}</td>
          <td style="padding:8px 6px;border-bottom:1px solid #eee;text-align:right;white-space:nowrap;font-weight:bold;">${money(
            l.total
          )}</td>
        </tr>`
    )
    .join("");

  const franjas = `
    <table role="presentation" cellpadding="0" cellspacing="0" style="margin:0 auto;"><tr>
      <td style="width:22px;height:14px;background:#ffffff;"></td><td style="width:10px;"></td>
      <td style="width:22px;height:14px;background:#ffffff;"></td><td style="width:10px;"></td>
      <td style="width:22px;height:14px;background:#ffffff;"></td>
    </tr></table>`;

  return `<!DOCTYPE html>
<html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"></head>
<body style="margin:0;padding:0;background:#f2efea;font-family:Arial,Helvetica,sans-serif;color:#202124;">
  <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#f2efea;padding:24px 0;">
    <tr><td align="center">
      <table role="presentation" width="600" cellpadding="0" cellspacing="0" style="max-width:600px;width:100%;background:#ffffff;border-radius:14px;overflow:hidden;">

        <!-- Cabecera roja -->
        <tr><td style="background:#E4002B;padding:14px 24px 22px;text-align:center;">
          ${franjas}
          <div style="font-size:40px;font-weight:900;font-style:italic;color:#ffffff;letter-spacing:-1px;margin-top:10px;">KFC</div>
          <div style="font-size:13px;font-weight:bold;color:#ffffff;letter-spacing:2px;">FACTURA ELECTRÓNICA</div>
        </td></tr>

        <!-- Saludo y número de orden -->
        <tr><td style="padding:24px 24px 8px;text-align:center;">
          <div style="font-size:16px;">¡Gracias por tu compra, <strong>${esc(f.cliente.nombre)}</strong>!</div>
          <div style="font-size:12px;color:#666;margin-top:14px;text-transform:uppercase;letter-spacing:1px;">Tu número de orden</div>
          <div style="font-size:44px;font-weight:900;font-style:italic;color:#E4002B;line-height:1.1;">${esc(f.numero_orden)}</div>
          <div style="font-size:12px;color:#666;">${esc(f.modalidad)} · ${esc(f.sucursal.nombre)}</div>
        </td></tr>

        <!-- Datos del emisor y del comprobante -->
        <tr><td style="padding:16px 24px 0;">
          <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="font-size:12px;background:#f8f7f5;border-radius:10px;">
            <tr><td style="padding:12px 14px;vertical-align:top;width:50%;">
              <div style="font-weight:bold;font-size:13px;">${esc(f.emisor.razon_social)}</div>
              <div>${esc(f.emisor.nombre_comercial)}</div>
              <div>RUC: ${esc(f.emisor.ruc)}</div>
              <div>${esc(f.sucursal.direccion)}</div>
              <div>${esc(f.sucursal.ciudad)}${f.sucursal.telefono ? " · Tel. " + esc(f.sucursal.telefono) : ""}</div>
              <div>Obligado a llevar contabilidad: SÍ</div>
            </td>
            <td style="padding:12px 14px;vertical-align:top;">
              <div style="font-weight:bold;font-size:13px;">FACTURA No. ${esc(f.numero_factura)}</div>
              <div>Fecha de emisión: ${esc(fechaEcuador(f.fecha))}</div>
              <div>Ambiente: ${esc(f.ambiente)} · Emisión: NORMAL</div>
              <div>Forma de pago: ${esc(f.metodo_pago)}</div>
              <div>Kiosko: ${esc(f.maquina)} (${esc(f.region)})</div>
            </td></tr>
          </table>
        </td></tr>

        <!-- Cliente -->
        <tr><td style="padding:12px 24px 0;font-size:12px;">
          <div style="font-weight:bold;text-transform:uppercase;color:#E4002B;margin-bottom:4px;">Datos del cliente</div>
          <div><strong>${esc(f.cliente.nombre)}</strong> · ${esc(f.cliente.tipo_identificacion)}: ${esc(
    f.cliente.identificacion
  )}</div>
          <div>${esc(f.cliente.direccion)}${f.cliente.telefono ? " · Tel. " + esc(f.cliente.telefono) : ""}</div>
          <div>${esc(f.cliente.correo)}</div>
        </td></tr>

        <!-- Detalle -->
        <tr><td style="padding:16px 24px 0;">
          <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="font-size:12px;border-collapse:collapse;">
            <tr style="background:#202124;color:#ffffff;">
              <th style="padding:8px 6px;text-align:center;">Cant.</th>
              <th style="padding:8px 6px;text-align:left;">Descripción</th>
              <th style="padding:8px 6px;text-align:right;">P. Unit.</th>
              <th style="padding:8px 6px;text-align:right;">Total</th>
            </tr>
            ${filas}
          </table>
        </td></tr>

        <!-- Totales -->
        <tr><td style="padding:12px 24px 0;">
          <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="font-size:13px;">
            <tr><td style="text-align:right;padding:3px 6px;">Subtotal 15%</td><td style="text-align:right;padding:3px 6px;width:110px;">${money(
              f.subtotal
            )}</td></tr>
            <tr><td style="text-align:right;padding:3px 6px;">Subtotal 0%</td><td style="text-align:right;padding:3px 6px;">${money(
              0
            )}</td></tr>
            <tr><td style="text-align:right;padding:3px 6px;">IVA 15%</td><td style="text-align:right;padding:3px 6px;">${money(
              f.iva
            )}</td></tr>
            <tr><td style="text-align:right;padding:8px 6px;font-size:16px;font-weight:900;">TOTAL</td>
                <td style="text-align:right;padding:8px 6px;font-size:18px;font-weight:900;color:#E4002B;">${money(f.total)}</td></tr>
          </table>
        </td></tr>

        <!-- Clave de acceso -->
        <tr><td style="padding:12px 24px 0;">
          <div style="font-size:11px;color:#555;background:#f8f7f5;border-radius:8px;padding:10px 12px;">
            <div style="font-weight:bold;">Número de autorización / clave de acceso</div>
            <div style="font-family:'Courier New',monospace;word-break:break-all;font-size:12px;color:#202124;">${esc(
              f.clave_acceso
            )}</div>
          </div>
        </td></tr>

        <!-- Pie -->
        <tr><td style="padding:20px 24px 24px;text-align:center;font-size:11px;color:#777;">
          Documento generado automáticamente por el kiosko de autopedido.<br>
          <strong>Proyecto académico ESPE — simulación sin validez tributaria.</strong>
        </td></tr>
        <tr><td style="background:#E4002B;height:8px;"></td></tr>
      </table>
    </td></tr>
  </table>
</body></html>`;
}

function textoFactura(f) {
  const lineas = f.lineas.map((l) => `  ${l.cantidad} x ${l.descripcion} ... ${money(l.total)}`).join("\n");
  return [
    `KFC - FACTURA ELECTRÓNICA No. ${f.numero_factura}`,
    `Orden: ${f.numero_orden} · ${f.sucursal.nombre}`,
    `Cliente: ${f.cliente.nombre} (${f.cliente.identificacion})`,
    "",
    lineas,
    "",
    `Subtotal 15%: ${money(f.subtotal)}`,
    `IVA 15%: ${money(f.iva)}`,
    `TOTAL: ${money(f.total)}`,
    "",
    `Clave de acceso: ${f.clave_acceso}`,
    "Proyecto académico ESPE — simulación sin validez tributaria.",
  ].join("\n");
}

/** Envía la factura. Devuelve la info de Nodemailer o lanza error. */
async function enviarFacturaPorCorreo(f) {
  if (!mailerConfigurado()) throw new Error("Correo no configurado (MAIL_ENABLED / SMTP_* en .env).");
  if (!correoValido(f.cliente.correo)) throw new Error(`Correo inválido: ${f.cliente.correo}`);
  return getTransporter().sendMail({
    from: process.env.MAIL_FROM || process.env.SMTP_USER,
    to: f.cliente.correo,
    subject: `Tu factura KFC No. ${f.numero_factura} - Orden ${f.numero_orden}`,
    text: textoFactura(f),
    html: htmlFactura(f),
  });
}

async function verificarMailer() {
  if (!mailerConfigurado()) return { ok: false, error: "Correo no configurado en .env" };
  try {
    await getTransporter().verify();
    return { ok: true, usuario: process.env.SMTP_USER };
  } catch (e) {
    return { ok: false, error: e.message };
  }
}

module.exports = { enviarFacturaPorCorreo, verificarMailer, mailerConfigurado, correoValido, htmlFactura };
