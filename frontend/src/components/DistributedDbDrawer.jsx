import React, { useEffect, useState } from "react";
import { X, RefreshCw, Database, CloudUpload, CheckCircle2, Clock, Trash2 } from "lucide-react";
import { api } from "../api";

export default function DistributedDbDrawer({
  isOpen,
  onClose,
  activeRegion,
  onSelectRegion,
  maquinas = [],
  onSyncCompleted,
}) {
  const [estado, setEstado] = useState(null);
  const [loading, setLoading] = useState(false);
  const [syncing, setSyncing] = useState(false);
  const [deleting, setDeleting] = useState(false);
  const [confirmDeleteAll, setConfirmDeleteAll] = useState(false);
  const [syncMessage, setSyncMessage] = useState("");

  const loadEstado = async () => {
    setLoading(true);
    try {
      const data = await api.getSyncEstado(activeRegion);
      setEstado(data);
    } catch (err) {
      setSyncMessage(`Error consultando BD: ${err.message}`);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    if (isOpen) {
      loadEstado();
      setSyncMessage("");
      setConfirmDeleteAll(false);
    }
  }, [isOpen, activeRegion]);

  const handleEliminarTodosPendientes = async () => {
    setDeleting(true);
    setSyncMessage("");
    try {
      const res = await api.eliminarPendientesNoSincronizados(activeRegion);
      setConfirmDeleteAll(false);
      setSyncMessage(
        `Se eliminaron ${res.eliminados || 0} pedido(s) no sincronizados (sincronizado = 0) de la sede ${activeRegion}.`
      );
      await loadEstado();
      if (onSyncCompleted) onSyncCompleted();
    } catch (err) {
      setSyncMessage(`Error al eliminar no sincronizados: ${err.message}`);
    } finally {
      setDeleting(false);
    }
  };

  const handleEliminarPedido = async (idPedido) => {
    setDeleting(true);
    setSyncMessage("");
    try {
      const res = await api.eliminarPedidoPendiente(idPedido, activeRegion);
      setSyncMessage(
        res.eliminados
          ? `Pedido #${idPedido} no sincronizado eliminado de la sede ${activeRegion}.`
          : `No se pudo eliminar (el pedido #${idPedido} ya está sincronizado).`
      );
      await loadEstado();
      if (onSyncCompleted) onSyncCompleted();
    } catch (err) {
      setSyncMessage(`Error al eliminar pedido: ${err.message}`);
    } finally {
      setDeleting(false);
    }
  };

  const handleEjecutarSync = async () => {
    setSyncing(true);
    setSyncMessage("");
    try {
      // Un solo clic: sincroniza las 3 sedes (KFC_Master.dbo.sp_SincronizarTodo)
      const res = await api.ejecutarSyncNocturno("TODAS");
      const r = res.resultado || {};
      const porSede = (r.detalle || [])
        .map((d) =>
          ["OK", "SIN_PENDIENTES"].includes(d.estado)
            ? `${d.region}: ${d.pedidos_copiados || 0}`
            : `${d.region}: error (${d.ultimo_error || d.estado})`
        )
        .join(" · ");
      setSyncMessage(
        r.estado === "OK"
          ? `Sincronización de las 3 sedes → KFC_Master completada: ${r.pedidos_sincronizados || 0} pedido(s) copiados ($ ${Number(
              r.monto_total || 0
            ).toFixed(2)}). Detalle: ${porSede}.`
          : `Sincronización con errores: ${porSede}`
      );
      await loadEstado();
      if (onSyncCompleted) onSyncCompleted();
    } catch (err) {
      setSyncMessage(`Error al sincronizar: ${err.message}`);
    } finally {
      setSyncing(false);
    }
  };

  if (!isOpen) return null;

  const regionMachines = maquinas.filter(
    (m) => (m.region || "SIERRA").toUpperCase() === activeRegion
  );

  return (
    <div className="fixed inset-0 z-50 bg-black/55 backdrop-blur-[2px] flex justify-end">
      <div className="bg-white w-full max-w-2xl h-full overflow-y-auto shadow-2xl p-5 sm:p-6 flex flex-col gap-5 animate-kfc-fade">
        <div className="flex items-center justify-between border-b border-neutral-200 pb-4">
          <div className="flex items-center gap-2.5">
            <div className="w-10 h-10 rounded-xl bg-red-50 text-[#E4002B] flex items-center justify-center">
              <Database className="w-5 h-5" />
            </div>
            <div>
              <h2 className="font-kfc-stripes text-xl sm:text-2xl text-[#202124] uppercase">
                PANEL DE ARQUITECTURA DISTRIBUIDA
              </h2>
              <p className="text-xs text-neutral-500">
                Local (Sierra) · AWS (Costa) · Azure (Oriente) → Linked Server → KFC_Master
              </p>
            </div>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="w-9 h-9 rounded-full hover:bg-neutral-100 flex items-center justify-center cursor-pointer"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        {/* 3-Machine Switcher (1 sucursal / 1 máquina por región) */}
        <div className="bg-[#F8F7F5] border border-neutral-200 rounded-2xl p-4 space-y-2.5">
          <div className="text-xs font-bold uppercase text-neutral-700">
            3 Sucursales / 3 Máquinas Interactivas (1 por Región)
          </div>
          <div className="grid grid-cols-1 sm:grid-cols-3 gap-2">
            {[
              { id: "SIERRA", idMaq: 1, label: "SIERRA (Local SSMS)", fallbackSuc: "KFC CC Iñaquito" },
              { id: "COSTA", idMaq: 2, label: "COSTA (AWS EC2)", fallbackSuc: "KFC Mall del Sol" },
              { id: "ORIENTE", idMaq: 3, label: "ORIENTE (Azure VM)", fallbackSuc: "KFC Tena Amazónico" },
            ].map((r) => {
              const m = maquinas.find((x) => x.id_maquina === r.idMaq);
              return (
                <button
                  key={r.id}
                  type="button"
                  onClick={() => onSelectRegion(r.id)}
                  className={`py-2.5 px-3 rounded-xl text-left border transition cursor-pointer ${
                    activeRegion === r.id
                      ? "bg-[#1F242A] text-white border-[#1F242A]"
                      : "bg-white text-neutral-700 border-neutral-200 hover:border-neutral-400"
                  }`}
                >
                  <div className="text-xs font-extrabold">{r.label}</div>
                  <div className="text-[10px] opacity-80 truncate">
                    {m?.sucursal_nombre || r.fallbackSuc} · {m?.codigo || `KIOSK-${r.id}-01`}
                  </div>
                </button>
              );
            })}
          </div>
        </div>

        {/* Local vs Synced KPIs */}
        <div className="grid grid-cols-3 gap-3">
          <div className="rounded-2xl border border-amber-200 bg-amber-50/70 p-3.5">
            <div className="flex items-center gap-1.5 text-[11px] font-bold text-amber-800 uppercase">
              <Clock className="w-3.5 h-3.5" />
              <span>Pendientes (Hoy)</span>
            </div>
            <div className="font-kfc-stripes text-3xl text-amber-900 mt-1">
              {estado?.resumenLocal?.pendientes ?? 0}
            </div>
            <div className="text-[10px] text-amber-700">sincronizado = 0</div>
          </div>

          <div className="rounded-2xl border border-emerald-200 bg-emerald-50/70 p-3.5">
            <div className="flex items-center gap-1.5 text-[11px] font-bold text-emerald-800 uppercase">
              <CheckCircle2 className="w-3.5 h-3.5" />
              <span>En Master</span>
            </div>
            <div className="font-kfc-stripes text-3xl text-emerald-900 mt-1">
              {estado?.resumenLocal?.sincronizados ?? 0}
            </div>
            <div className="text-[10px] text-emerald-700">sincronizado = 1</div>
          </div>

          <div className="rounded-2xl border border-neutral-200 bg-neutral-50 p-3.5">
            <div className="text-[11px] font-bold text-neutral-600 uppercase">
              Total Nodo {activeRegion}
            </div>
            <div className="font-kfc-stripes text-3xl text-[#202124] mt-1">
              {estado?.resumenLocal?.total_local ?? 0}
            </div>
            <div className="text-[10px] text-neutral-500">dbo.PEDIDO</div>
          </div>
        </div>

        {/* Sync Action Button */}
        <div className="bg-[#1F242A] text-white rounded-2xl p-4 flex flex-col sm:flex-row items-center justify-between gap-3">
          <div>
            <div className="font-bold text-sm">
              Simular Tarea Nocturna (23:59 PM → Master)
            </div>
            <p className="text-xs text-neutral-300 mt-0.5">
              Ejecuta <code className="text-amber-300">EXEC KFC_Master.dbo.sp_SincronizarTodo</code>: trae a la Master lo pendiente de Sierra, Costa y Oriente (PULL vía Linked Servers <code className="text-amber-300">AWS_COSTA</code> / <code className="text-amber-300">AZURE_AMAZONIA</code>).
            </p>
          </div>
          <div className="flex items-center gap-2 shrink-0">
            <button
              type="button"
              onClick={loadEstado}
              disabled={loading}
              className="p-2.5 rounded-full bg-white/10 hover:bg-white/20 cursor-pointer"
              title="Refrescar"
            >
              <RefreshCw className={`w-4 h-4 ${loading ? "animate-spin" : ""}`} />
            </button>
            <button
              type="button"
              onClick={handleEjecutarSync}
              disabled={syncing || deleting}
              className="inline-flex items-center gap-2 bg-[#E4002B] hover:bg-[#c50025] text-white px-5 py-2.5 rounded-full text-xs font-bold shadow cursor-pointer disabled:opacity-50"
            >
              <CloudUpload className="w-4 h-4" />
              <span>{syncing ? "Sincronizando 3 sedes..." : "Sincronizar las 3 sedes"}</span>
            </button>
          </div>
        </div>

        {/* Delete Unsynced Local Orders Bar */}
        <div className="bg-red-50/70 border border-red-200 rounded-2xl p-3.5 flex flex-col sm:flex-row items-center justify-between gap-3">
          <div className="text-xs text-neutral-700">
            <span className="font-bold text-[#202124]">
              Limpiar datos locales no sincronizados:
            </span>{" "}
            Elimina únicamente los pedidos con <code className="text-[#E4002B] font-bold">sincronizado = 0</code> que aún no han subido a <code className="font-bold">KFC_Master</code>.
          </div>

          {!confirmDeleteAll ? (
            <button
              type="button"
              onClick={() => setConfirmDeleteAll(true)}
              disabled={deleting || syncing || Number(estado?.resumenLocal?.pendientes || 0) === 0}
              className="inline-flex items-center gap-1.5 px-4 py-2 rounded-full border border-[#E4002B] text-[#E4002B] hover:bg-[#E4002B] hover:text-white text-xs font-bold transition cursor-pointer disabled:opacity-40 disabled:cursor-not-allowed shrink-0"
            >
              <Trash2 className="w-3.5 h-3.5" />
              <span>Eliminar no sincronizados ({estado?.resumenLocal?.pendientes ?? 0})</span>
            </button>
          ) : (
            <div className="flex items-center gap-2 shrink-0">
              <button
                type="button"
                onClick={handleEliminarTodosPendientes}
                disabled={deleting}
                className="px-4 py-2 rounded-full bg-[#E4002B] text-white text-xs font-bold cursor-pointer disabled:opacity-50"
              >
                {deleting ? "Eliminando..." : "Confirmar borrado"}
              </button>
              <button
                type="button"
                onClick={() => setConfirmDeleteAll(false)}
                disabled={deleting}
                className="px-3 py-2 rounded-full bg-white border border-neutral-300 text-xs font-bold text-neutral-700 cursor-pointer"
              >
                Cancelar
              </button>
            </div>
          )}
        </div>

        {syncMessage && (
          <div
            className={`p-3 rounded-xl border text-xs font-semibold ${
              /error/i.test(syncMessage)
                ? "bg-red-50 border-red-200 text-red-800"
                : "bg-emerald-50 border-emerald-200 text-emerald-900"
            }`}
          >
            {syncMessage}
          </div>
        )}

        {/* Latest Local Orders Table */}
        <div>
          <h3 className="text-xs font-bold uppercase tracking-wider text-neutral-700 mb-2">
            Últimos Pedidos en la sede {activeRegion} ({activeRegion === "COSTA" ? "KFC_Costa · AWS" : activeRegion === "ORIENTE" ? "KFC_Amazonia · Azure" : "KFC_Sierra · Local"})
          </h3>
          <div className="border border-neutral-200 rounded-xl overflow-hidden overflow-x-auto">
            <table className="w-full text-left text-xs">
              <thead className="bg-neutral-100 text-neutral-700 font-bold">
                <tr>
                  <th className="px-3 py-2">Orden</th>
                  <th className="px-3 py-2">Región / Máq</th>
                  <th className="px-3 py-2">Cliente / Factura</th>
                  <th className="px-3 py-2">Monto</th>
                  <th className="px-3 py-2">Estado Sync</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-neutral-200">
                {(estado?.ultimosPedidosLocales || []).map((p) => (
                  <tr key={p.id_pedido} className="hover:bg-neutral-50">
                    <td className="px-3 py-2 font-bold text-[#E4002B]">
                      {p.numero_orden}
                    </td>
                    <td className="px-3 py-2">
                      <div className="font-semibold">{p.region_nodo}</div>
                      <div className="text-[10px] text-neutral-500">{p.maquina}</div>
                    </td>
                    <td className="px-3 py-2">
                      <div className="truncate max-w-[160px] font-medium">
                        {p.nombre_cliente}
                      </div>
                      <div className="text-[10px] text-neutral-500">
                        {p.numero_factura}
                      </div>
                    </td>
                    <td className="px-3 py-2 font-bold">
                      $ {Number(p.monto || 0).toFixed(2)}
                    </td>
                    <td className="px-3 py-2">
                      {p.sincronizado ? (
                        <span className="px-2 py-0.5 rounded-full bg-emerald-100 text-emerald-800 text-[10px] font-bold">
                          SYNC = 1
                        </span>
                      ) : (
                        <div className="inline-flex items-center gap-1.5">
                          <span className="px-2 py-0.5 rounded-full bg-amber-100 text-amber-800 text-[10px] font-bold">
                            LOCAL = 0
                          </span>
                          <button
                            type="button"
                            onClick={() => handleEliminarPedido(p.id_pedido)}
                            disabled={deleting}
                            title="Eliminar este pedido no sincronizado"
                            className="p-1 rounded-full text-[#E4002B] hover:bg-red-100 transition cursor-pointer disabled:opacity-40"
                          >
                            <Trash2 className="w-3.5 h-3.5" />
                          </button>
                        </div>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Master Consolidated Summary */}
        <div>
          <h3 className="text-xs font-bold uppercase tracking-wider text-neutral-700 mb-2">
            Consolidado en KFC_Master (Por Región)
          </h3>
          {estado?.consolidadoMaster?.length ? (
            <div className="grid grid-cols-1 sm:grid-cols-3 gap-2.5">
              {estado.consolidadoMaster.map((row) => (
                <div
                  key={row.region_origen}
                  className="p-3 rounded-xl border border-neutral-200 bg-white"
                >
                  <div className="text-xs font-extrabold text-[#E4002B]">
                    {row.region_origen} · {row.maquina || ""}
                  </div>
                  <div className="text-[10px] text-neutral-500 truncate">
                    {row.sucursal || ""}
                  </div>
                  <div className="text-sm font-bold text-[#202124] mt-0.5">
                    {row.total_pedidos} pedidos · $ {Number(row.total_ventas).toFixed(2)}
                  </div>
                </div>
              ))}
            </div>
          ) : (
            <div className="text-xs text-neutral-500 bg-neutral-50 border border-dashed border-neutral-300 rounded-xl p-4 text-center">
              Aún no hay pedidos sincronizados en KFC_Master. Haz un pedido en el kiosko y presiona "Sincronizar las 3 sedes".
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
