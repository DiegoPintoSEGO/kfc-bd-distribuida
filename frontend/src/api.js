const API_BASE = "/api";

async function request(path, options = {}) {
  const res = await fetch(`${API_BASE}${path}`, {
    headers: {
      "Content-Type": "application/json",
      ...(options.headers || {}),
    },
    ...options,
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    throw new Error(data.error || `Error HTTP ${res.status}`);
  }
  return data;
}

export const api = {
  health: () => request("/health"),
  getConfig: () => request("/config"),
  getMenu: () => request("/menu"),
  getClienteByIdentificacion: (ident) =>
    request(`/clientes/${encodeURIComponent(ident)}`),
  validarCupon: (code) =>
    request("/cupones/validar", {
      method: "POST",
      body: JSON.stringify({ code }),
    }),
  crearPedido: (payload) =>
    request("/pedidos", {
      method: "POST",
      body: JSON.stringify(payload),
    }),
  // region: SIERRA | COSTA | ORIENTE (sin región = las 3 sedes en vivo)
  getSyncEstado: (region) =>
    request(`/sync/estado${region ? `?region=${encodeURIComponent(region)}` : ""}`),
  // region: SIERRA | COSTA | ORIENTE | TODAS -> ejecuta la sincronización en KFC_Master
  ejecutarSyncNocturno: (region = "TODAS") =>
    request("/sync/ejecutar", {
      method: "POST",
      body: JSON.stringify({ region }),
    }),
  eliminarPendientesNoSincronizados: (region) =>
    request(`/sync/pendientes${region ? `?region=${encodeURIComponent(region)}` : ""}`, {
      method: "DELETE",
    }),
  eliminarPedidoPendiente: (idPedido, region) =>
    request(
      `/sync/pendientes/${encodeURIComponent(idPedido)}${region ? `?region=${encodeURIComponent(region)}` : ""}`,
      { method: "DELETE" }
    ),
};
