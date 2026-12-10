import React, { useState } from "react";
import { X, QrCode, Smartphone } from "lucide-react";
import { RedTopStripes } from "./TopStripesHeader";
import { api } from "../api";

const STEPS = [
  "INGRESA AL APP KFC CON TU CUENTA DESDE TU MÓVIL",
  "SELECCIONA CUPONES Y ELIGE LA CATEGORÍA KIOSKOS",
  "ESCANEA EL CÓDIGO QR DE TU CUPÓN EN EL LECTOR DEL KIOSKO",
  "RETIRA TU MÓVIL AL ESCUCHAR EL SONIDO ESCÁNER",
];

export default function CouponModal({ coupons = [], onClose, onCouponApplied }) {
  const [phase, setPhase] = useState("instructions"); // 'instructions' | 'applying'
  const [manualCode, setManualCode] = useState("");
  const [error, setError] = useState("");

  const handleApplyCoupon = async (codeToUse) => {
    setError("");
    setPhase("applying");
    try {
      const [res] = await Promise.all([
        api.validarCupon(codeToUse),
        new Promise((r) => setTimeout(r, 1400)),
      ]);
      onCouponApplied(res.coupon);
    } catch (err) {
      setPhase("instructions");
      setError(err.message || "No se pudo validar el cupón");
    }
  };

  return (
    <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-[2px] flex items-end sm:items-center justify-center p-0 sm:p-4">
      <div className="bg-white w-full max-w-lg rounded-t-3xl sm:rounded-3xl shadow-2xl overflow-hidden animate-kfc-modal max-h-[92vh] flex flex-col">
        <RedTopStripes />

        {phase === "applying" ? (
          <div className="py-24 px-8 flex flex-col items-center justify-center text-center">
            {/* Minimal rotating arc spinner matching screenshot 3 */}
            <div className="w-20 h-20 rounded-full border-[6px] border-neutral-200 border-t-[#202124] border-r-[#202124] animate-spin mb-7" />
            <h2 className="font-kfc-stripes text-2xl sm:text-3xl text-[#202124] uppercase tracking-wide">
              APLICANDO TU CUPÓN
            </h2>
            <p className="text-sm text-neutral-500 mt-2 font-medium">
              Esto tardará unos segundos
            </p>
          </div>
        ) : (
          <div className="px-6 pt-3 pb-7 overflow-y-auto">
            <div className="flex justify-end">
              <button
                type="button"
                onClick={onClose}
                className="w-9 h-9 rounded-full hover:bg-neutral-100 flex items-center justify-center text-neutral-600 cursor-pointer"
              >
                <X className="w-5 h-5" />
              </button>
            </div>

            {/* Scanner Circle Visual */}
            <div className="flex justify-center mt-1 mb-5">
              <div className="w-32 h-32 rounded-full bg-[#EFECE8] flex flex-col items-center justify-center relative border border-neutral-200">
                <Smartphone className="w-10 h-10 text-[#202124] mb-1" />
                <div className="w-12 h-2.5 bg-[#202124] rounded-sm" />
                <QrCode className="w-5 h-5 text-[#E4002B] absolute bottom-5 right-7 bg-white rounded p-0.5" />
              </div>
            </div>

            <h2 className="font-kfc-stripes text-xl sm:text-2xl text-center text-[#202124] uppercase tracking-wide">
              ESCANEA TU CUPÓN DESDE TU APP DE KFC
            </h2>

            <ol className="mt-5 space-y-3">
              {STEPS.map((text, idx) => (
                <li key={idx} className="flex items-start gap-3">
                  <span className="w-7 h-7 rounded-full bg-[#E4002B] text-white text-xs font-bold flex items-center justify-center shrink-0 mt-0.5">
                    {idx + 1}
                  </span>
                  <span className="text-xs sm:text-sm font-semibold text-[#202124] uppercase leading-snug">
                    {text}
                  </span>
                </li>
              ))}
            </ol>

            {error && (
              <div className="mt-4 p-2.5 rounded-lg bg-red-50 text-[#E4002B] text-xs font-semibold text-center">
                {error}
              </div>
            )}

            {/* Interactive QR Scan Simulator for Live Demo */}
            <div className="mt-6 pt-5 border-t border-neutral-200">
              <p className="text-[11px] font-bold uppercase tracking-wider text-neutral-500 mb-2.5 text-center">
                Simular lectura QR o ingresar código promocional:
              </p>

              <div className="grid grid-cols-1 gap-2 mb-3">
                {(coupons.length
                  ? coupons
                  : [
                      {
                        code: "KFC5PRESAS",
                        name: "CUPON PARTE Y COMPARTE 5 PRESAS APP",
                        price: 9.5,
                      },
                    ]
                ).map((c) => (
                  <button
                    key={c.code}
                    type="button"
                    onClick={() => handleApplyCoupon(c.code)}
                    className="w-full flex items-center justify-between gap-3 px-4 py-2.5 rounded-xl border border-neutral-200 hover:border-[#E4002B] hover:bg-red-50/40 transition text-left cursor-pointer"
                  >
                    <div className="flex items-center gap-3 min-w-0">
                      <QrCode className="w-5 h-5 text-[#E4002B] shrink-0" />
                      <div className="min-w-0">
                        <div className="text-xs font-bold text-[#202124] truncate uppercase">
                          {c.name}
                        </div>
                        <div className="text-[10px] text-neutral-500 font-semibold">
                          Código QR: {c.code}
                        </div>
                      </div>
                    </div>
                    <span className="text-sm font-bold text-[#E4002B] shrink-0">
                      $ {Number(c.price).toFixed(2)}
                    </span>
                  </button>
                ))}
              </div>

              <div className="flex gap-2">
                <input
                  type="text"
                  value={manualCode}
                  onChange={(e) => setManualCode(e.target.value)}
                  placeholder="O escribe código (ej. KFC5PRESAS)"
                  className="flex-1 border border-neutral-300 rounded-full px-4 py-2 text-xs font-semibold focus:outline-none focus:border-[#E4002B]"
                />
                <button
                  type="button"
                  onClick={() => handleApplyCoupon(manualCode || "KFC5PRESAS")}
                  className="bg-[#1F242A] hover:bg-black text-white px-5 py-2 rounded-full text-xs font-bold cursor-pointer"
                >
                  Validar
                </button>
              </div>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
