import React from "react";
import { Utensils, ShoppingBag, MapPin, Server } from "lucide-react";
import { RedTopStripes } from "./TopStripesHeader";

const REGIONS = [
  {
    key: "SIERRA",
    idMaquina: 1,
    label: "SIERRA · Local SSMS",
    sucursal: "KFC CC Iñaquito (Quito)",
    maquina: "KIOSK-SIERRA-01",
    color: "border-[#E4002B] bg-red-50/70 text-[#E4002B]",
  },
  {
    key: "COSTA",
    idMaquina: 2,
    label: "COSTA · AWS EC2",
    sucursal: "KFC Mall del Sol (Guayaquil)",
    maquina: "KIOSK-COSTA-01",
    color: "border-amber-500 bg-amber-50/70 text-amber-800",
  },
  {
    key: "ORIENTE",
    idMaquina: 3,
    label: "ORIENTE · Azure VM",
    sucursal: "KFC Tena Amazónico (Tena)",
    maquina: "KIOSK-ORIENTE-01",
    color: "border-emerald-600 bg-emerald-50/70 text-emerald-800",
  },
];

export default function WelcomeModalidadScreen({
  modalidades = [],
  maquinas = [],
  selectedMaquinaId,
  activeRegion,
  onSelectRegion,
  onChooseModalidad,
  onOpenDbPanel,
}) {
  const activeMaqObj = maquinas.find((m) => m.id_maquina === selectedMaquinaId);

  return (
    <div className="min-h-full flex flex-col justify-between bg-white px-5 pb-8">
      <div>
        <RedTopStripes />

        <div className="mt-6 text-center">
          <div className="inline-block bg-[#E4002B] text-white px-4 py-1 rounded-full text-xs font-bold tracking-widest uppercase mb-3">
            ORDENA AQUÍ CON EFECTIVO O TARJETA
          </div>
          <h1 className="font-kfc-stripes text-5xl sm:text-6xl text-[#E4002B] tracking-tight leading-none">
            KFC
          </h1>
          <p className="font-kfc-serif-italic text-xl sm:text-2xl text-[#202124] uppercase mt-2">
            ¿CÓMO PREFIERES TU PEDIDO HOY?
          </p>
        </div>

        {/* Two Main Kiosk Modality Cards */}
        <div className="mt-7 grid grid-cols-1 sm:grid-cols-2 gap-4 max-w-xl mx-auto">
          {(modalidades.length
            ? modalidades
            : [
                { id_modalidad: 1, nombre: "COMER EN EL LOCAL" },
                { id_modalidad: 2, nombre: "PARA LLEVAR" },
              ]
          ).map((mod) => {
            const isLocal = mod.id_modalidad === 1;
            return (
              <button
                key={mod.id_modalidad}
                type="button"
                onClick={() => onChooseModalidad(mod)}
                className="group relative bg-white border-2 border-neutral-200 hover:border-[#E4002B] rounded-2xl p-6 flex flex-col items-center justify-center gap-3 shadow-sm hover:shadow-lg transition-all active:scale-[0.98] cursor-pointer"
              >
                <div className="w-16 h-16 rounded-full bg-red-50 group-hover:bg-[#E4002B] text-[#E4002B] group-hover:text-white flex items-center justify-center transition-colors">
                  {isLocal ? (
                    <Utensils className="w-8 h-8" />
                  ) : (
                    <ShoppingBag className="w-8 h-8" />
                  )}
                </div>
                <span className="font-kfc-serif-italic text-lg sm:text-xl text-[#202124] uppercase text-center">
                  {mod.nombre}
                </span>
                <span className="text-xs text-neutral-500 font-medium">
                  {isLocal
                    ? "Disfrútalo recién hecho en salón"
                    : "Empacado listo para llevar"}
                </span>
              </button>
            );
          })}
        </div>
      </div>

      {/* 3-Machine Distributed Selector (Exactamente 1 sucursal y 1 máquina por región) */}
      <div className="mt-8 max-w-2xl mx-auto w-full bg-[#F8F7F5] border border-neutral-200 rounded-2xl p-4">
        <div className="flex items-center justify-between gap-2 mb-3">
          <div className="flex items-center gap-2 text-xs font-bold uppercase tracking-wider text-neutral-700">
            <Server className="w-4 h-4 text-[#E4002B]" />
            <span>3 Máquinas Interactivas (1 por Región)</span>
          </div>
          <button
            type="button"
            onClick={onOpenDbPanel}
            className="text-xs font-bold text-[#E4002B] hover:underline cursor-pointer"
          >
            Ver Estado BD / Master →
          </button>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-3 gap-2.5">
          {REGIONS.map((reg) => {
            const active = activeRegion === reg.key;
            const dbMaq = maquinas.find((m) => m.id_maquina === reg.idMaquina);
            return (
              <button
                key={reg.key}
                type="button"
                onClick={() => onSelectRegion(reg.key)}
                className={`text-left p-3 rounded-xl border transition cursor-pointer ${
                  active
                    ? `${reg.color} border-2 shadow-sm`
                    : "bg-white border-neutral-200 hover:border-neutral-300 text-neutral-700"
                }`}
              >
                <div className="text-xs font-extrabold">{reg.label}</div>
                <div className="text-[11px] font-semibold mt-0.5 truncate">
                  {dbMaq?.sucursal_nombre || reg.sucursal}
                </div>
                <div className="text-[10px] opacity-80 truncate">
                  {dbMaq?.codigo || reg.maquina}
                </div>
              </button>
            );
          })}
        </div>

        {activeMaqObj && (
          <div className="mt-2.5 flex items-center gap-1.5 text-[11px] text-neutral-600 font-medium">
            <MapPin className="w-3.5 h-3.5 text-[#E4002B] shrink-0" />
            <span>
              Conectado a: <strong>{activeMaqObj.sucursal_nombre}</strong> ({activeMaqObj.ciudad}) ·{" "}
              {activeMaqObj.codigo}
            </span>
          </div>
        )}
      </div>
    </div>
  );
}
