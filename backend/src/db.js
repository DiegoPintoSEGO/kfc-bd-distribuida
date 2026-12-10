/* ============================================================================
   db.js - Conexiones a las 3 sedes (una por región)
     SIERRA  -> SQL Server local (DIEGXAV)  / KFC_Sierra   (+ KFC_Master en el mismo servidor)
     COSTA   -> AWS RDS                     / KFC_Costa
     ORIENTE -> Azure SQL                   / KFC_Amazonia
   Todas usan autenticación SQL con el driver "mssql" (ya no se necesita Python).
   Los datos de conexión se leen del archivo .env (DB_SIERRA_*, DB_COSTA_*, DB_ORIENTE_*).
   ============================================================================ */
const sql = require("mssql");
const dotenv = require("dotenv");

dotenv.config();

const REGIONES = {
  SIERRA: "DB_SIERRA",
  COSTA: "DB_COSTA",
  ORIENTE: "DB_ORIENTE",
};

function normRegion(region) {
  const r = String(region || process.env.NODO_REGION || "SIERRA").trim().toUpperCase();
  if (r === "AMAZONIA") return "ORIENTE";
  if (!REGIONES[r]) throw new Error(`Región desconocida: ${region}`);
  return r;
}

function configFor(region) {
  const p = REGIONES[region];
  const env = (k, def) => process.env[`${p}_${k}`] ?? def;
  const server = env("SERVER");
  if (!server) throw new Error(`Falta ${p}_SERVER en backend/.env`);
  return {
    server,
    port: Number(env("PORT", 1433)),
    database: env("DATABASE"),
    user: env("USER"),
    password: env("PASSWORD"),
    options: {
      encrypt: env("ENCRYPT", "false") === "true",
      trustServerCertificate: true,
    },
    // Azure sin servidor puede tardar ~1 min en "despertar"
    connectionTimeout: Number(env("CONNECT_TIMEOUT_MS", 60000)),
    requestTimeout: Number(env("REQUEST_TIMEOUT_MS", 120000)),
    pool: { max: 10, min: 0, idleTimeoutMillis: 30000 },
  };
}

const pools = {};

/** Devuelve el pool de conexión de la región indicada (por defecto la SIERRA / local). */
async function getPool(region) {
  const r = normRegion(region);
  if (!pools[r]) {
    const pool = new sql.ConnectionPool(configFor(r));
    pools[r] = pool
      .connect()
      .then((p) => {
        console.log(`[DB] ${r} conectado (${p.config.server}/${p.config.database})`);
        return p;
      })
      .catch((err) => {
        delete pools[r];
        throw new Error(`No se pudo conectar a la sede ${r}: ${err.message}`);
      });
  }
  return pools[r];
}

/** Pool del servidor local (donde viven KFC_Sierra y KFC_Master). */
function getLocalPool() {
  return getPool("SIERRA");
}

module.exports = { sql, getPool, getLocalPool, normRegion, REGIONES: Object.keys(REGIONES) };
