import React, { useEffect, useState } from "react";
import { Banknote, CheckCircle2, FileText, Database, Mail } from "lucide-react";
import { RedTopStripes } from "./TopStripesHeader";

export default function OrderProcessingAndSuccess({
  phase, // 'processing' | 'success'
  orderResult,
  isCash = false,
  onResetKiosk,
  onOpenDbPanel,
}) {
  const [secondsLeft, setSecondsLeft] = useState(59);
  const [showReceipt, setShowReceipt] = useState(false);

  useEffect(() => {
    if (phase !== "processing") return;
    setSecondsLeft(59);
    const t = setInterval(() => {
      setSecondsLeft((s) => (s > 1 ? s - 1 : 59));
    }, 1000);
    return () => clearInterval(t);
  }, [phase]);

  if (phase === "processing") {
    return (
      <div className="min-h-full bg-white flex flex-col justify-between px-6 pb-12">
        <RedTopStripes />

        <div className="my-auto flex flex-col items-center text-center">
          {/* Animated KFC Bucket matching Screenshot 11 */}
          <div className="relative w-36 h-36 flex items-center justify-center mb-6">
            <div className="animate-bucket-inner absolute -top-2 flex gap-1.5">
              <div className="w-7 h-10 rounded-full bg-[#D9822B] border-2 border-[#9E5211] rotate-[-18deg]" />
              <div className="w-8 h-11 rounded-full bg-[#E59337] border-2 border-[#9E5211] rotate-[10deg]" />
              <div className="w-7 h-9 rounded-full bg-[#CE7722] border-2 border-[#9E5211] rotate-[28deg]" />
            </div>

            <div className="animate-bucket-outer relative mt-6 w-28 h-24 bg-white border-2 border-neutral-800 rounded-b-2xl overflow-hidden shadow-md flex flex-col justify-between">
              <div className="grid grid-cols-5 h-full">
                <div className="bg-[#E4002B]" />
                <div className="bg-white" />
                <div className="bg-[#E4002B]" />
                <div className="bg-white" />
                <div className="bg-[#E4002B]" />
              </div>
              <div className="bg-neutral-100 py-1 text-center font-kfc-stripes text-xs text-[#202124] border-t border-neutral-300">
                KFC
              </div>
            </div>
          </div>

          <h2 className="font-kfc-stripes text-2xl sm:text-3xl text-[#202124] uppercase max-w-xs leading-tight">
            EL CORONEL ESTÁ REVISANDO LA RECETA SECRETA
          </h2>
          <p className="font-kfc-stripes text-sm sm:text-base text-neutral-700 uppercase mt-3">
            ESTO DEMORARÁ APROXIMADAMENTE 00:{String(secondsLeft).padStart(2, "0")}
          </p>
          <p className="text-xs text-neutral-400 mt-4">
            Guardando transacción en SQL Server local...
          </p>
        </div>

        <div />
      </div>
    );
  }

  return (
    <div className="min-h-full bg-white flex flex-col justify-between px-6 pb-8 animate-kfc-fade">
      <div>
        <RedTopStripes />

        <div className="mt-6 text-center">
          <div className="font-kfc-serif-italic text-4xl text-[#202124] font-black leading-none">
            KFC
          </div>
          <div className="font-kfc-stripes text-2xl text-[#202124] tracking-wider uppercase">
            EXPRESS
          </div>
        </div>
      </div>

      {/* Center Confirmation (Screenshot 12) */}
      <div className="my-6 flex flex-col items-center text-center">
        <div className="w-32 h-32 rounded-full bg-[#F3F2EF] flex flex-col items-center justify-center relative mb-6">
          <div className="bg-[#E4002B] text-white font-kfc-stripes text-xs px-4 py-1 rounded shadow-sm mb-2">
            {isCash ? "CAJA" : "DESPACHO"}
          </div>
          {isCash ? (
            <Banknote className="w-12 h-12 text-emerald-600" />
          ) : (
            <CheckCircle2 className="w-12 h-12 text-emerald-600" />
          )}
        </div>

        <h2 className="font-kfc-stripes text-2xl sm:text-3xl text-[#202124] uppercase">
          {isCash ? "DIRÍGETE A CAJA PARA PAGAR" : "TU PEDIDO ESTÁ EN PREPARACIÓN"}
        </h2>

        <p className="font-kfc-stripes text-sm sm:text-base text-neutral-700 uppercase mt-4">
          TU NÚMERO DE ORDEN ES:
        </p>

        <div className="font-kfc-stripes text-6xl sm:text-7xl text-[#E4002B] leading-none mt-2">
          {orderResult?.numero_orden || "48K"}
        </div>

        {/* Local DB / SRI Electronic Invoice Confirmation Pill */}
        {orderResult && (
          <div className="mt-5 w-full max-w-md space-y-2">
            <div className="inline-flex items-center gap-2 px-3 py-1.5 rounded-full bg-amber-50 border border-amber-200 text-amber-900 text-xs font-semibold">
              <Database className="w-3.5 h-3.5 text-[#E4002B]" />
              <span>
                Guardado en nodo {orderResult.region_nodo} (sincronizado = 0 hasta la noche)
              </span>
            </div>

            {orderResult.factura_email?.estado === "ENVIANDO" && (
              <div className="inline-flex items-center gap-2 px-3 py-1.5 rounded-full bg-emerald-50 border border-emerald-200 text-emerald-800 text-xs font-semibold">
                <Mail className="w-3.5 h-3.5" />
                <span>Factura enviada a {orderResult.factura_email.destino}</span>
              </div>
            )}
            {orderResult.factura_email?.estado === "NO_CONFIGURADO" && (
              <div className="inline-flex items-center gap-2 px-3 py-1.5 rounded-full bg-neutral-100 border border-neutral-200 text-neutral-600 text-xs font-semibold">
                <Mail className="w-3.5 h-3.5" />
                <span>Envío de factura por correo no configurado</span>
              </div>
            )}

            <div className="flex justify-center gap-3 pt-1">
              <button
                type="button"
                onClick={() => setShowReceipt((s) => !s)}
                className="inline-flex items-center gap-1.5 text-xs font-bold text-neutral-700 hover:text-[#E4002B] underline cursor-pointer"
              >
                <FileText className="w-3.5 h-3.5" />
                <span>{showReceipt ? "Ocultar Factura SRI" : "Ver Factura SRI generada"}</span>
              </button>
              <button
                type="button"
                onClick={onOpenDbPanel}
                className="inline-flex items-center gap-1.5 text-xs font-bold text-[#E4002B] hover:underline cursor-pointer"
              >
                <Database className="w-3.5 h-3.5" />
                <span>Ir a Sincronización Master</span>
              </button>
            </div>

            {showReceipt && (
              <div className="text-left bg-[#F8F7F5] border border-neutral-200 rounded-xl p-3.5 text-xs space-y-1">
                <div className="font-bold text-[#202124]">
                  Factura SRI: {orderResult.factura?.numero_factura}
                </div>
                <div className="text-neutral-600">
                  Cliente: {orderResult.factura?.nombre} ({orderResult.factura?.identificacion})
                </div>
                <div className="text-neutral-600">
                  Sucursal / Tótem: {orderResult.sucursal} · {orderResult.maquina}
                </div>
                <div className="text-neutral-600">
                  Método: {orderResult.metodo_pago} | Subtotal: $ {Number(orderResult.subtotal_sin_impuestos).toFixed(2)} | IVA 15%: $ {Number(orderResult.iva_15).toFixed(2)} |{" "}
                  <strong className="text-[#202124]">Total: $ {Number(orderResult.total).toFixed(2)}</strong>
                </div>
                <div className="text-[10px] font-mono text-neutral-500 break-all pt-1">
                  Clave de Acceso: {orderResult.factura?.clave_acceso}
                </div>
              </div>
            )}
          </div>
        )}
      </div>

      {/* Gracias Button */}
      <div className="flex justify-center">
        <button
          type="button"
          onClick={onResetKiosk}
          className="w-full max-w-xs bg-[#E4002B] hover:bg-[#c50025] text-white py-3.5 px-8 rounded-full text-base font-bold shadow-md transition active:scale-95 cursor-pointer"
        >
          Gracias
        </button>
      </div>
    </div>
  );
}
