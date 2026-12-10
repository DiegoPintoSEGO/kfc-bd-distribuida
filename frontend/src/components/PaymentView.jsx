import React, { useState } from "react";
import { CreditCard, Smartphone, Banknote, X, QrCode } from "lucide-react";

export default function PaymentView({
  billing,
  metodosPago = [],
  onEditBilling,
  onClearBillingToFinal,
  onSelectPaymentMethod,
}) {
  const [deunaPreview, setDeunaPreview] = useState(false);

  const findMetodoId = (keywords, fallbackId) => {
    const found = metodosPago.find((m) =>
      keywords.some((k) => (m.nombre || "").toUpperCase().includes(k))
    );
    return found ? found.id_metodo_pago : fallbackId;
  };

  const idTarjeta = findMetodoId(["CREDITO", "DEBITO", "TARJETA"], 2);
  const idDeuna = findMetodoId(["DEUNA", "TRANSFERENCIA"], 3);
  const idEfectivo = findMetodoId(["EFECTIVO"], 4);

  return (
    <div className="px-4 sm:px-6 py-5 space-y-6 bg-white min-h-full animate-kfc-fade">
      {/* Billing Summary Section (Screenshot 10) */}
      <div>
        <h2 className="font-kfc-stripes text-xl sm:text-2xl text-[#202124] uppercase mb-3">
          ¿QUIERES AÑADIR DATOS A TU FACTURA?
        </h2>

        <div className="bg-[#1F242A] text-white rounded-2xl p-4 flex items-center justify-between gap-3 shadow-md">
          <button
            type="button"
            onClick={onEditBilling}
            className="text-left flex-1 min-w-0 cursor-pointer"
          >
            <div className="text-[11px] text-neutral-300 uppercase tracking-wider font-semibold">
              DATOS DE FACTURACIÓN
            </div>
            <div className="font-kfc-stripes text-lg sm:text-xl uppercase tracking-wide truncate mt-0.5">
              {billing?.es_consumidor_final
                ? "CONSUMIDOR FINAL - 9999999999999"
                : `${billing?.nombre} - ${billing?.identificacion}`}
            </div>
            <div className="text-[11px] text-neutral-400 mt-0.5">
              Toca aquí para modificar datos SRI
            </div>
          </button>

          {!billing?.es_consumidor_final && (
            <button
              type="button"
              onClick={onClearBillingToFinal}
              title="Cambiar a Consumidor Final"
              className="w-8 h-8 rounded-full hover:bg-white/10 flex items-center justify-center shrink-0 cursor-pointer"
            >
              <X className="w-4 h-4" />
            </button>
          )}
        </div>
      </div>

      {/* Payment Method Selection (Screenshot 10) */}
      <div>
        <h2 className="font-kfc-stripes text-xl sm:text-2xl text-[#202124] uppercase mb-4">
          ESCOGE EL MÉTODO DE PAGO
        </h2>

        <div className="space-y-4">
          {/* 1. TARJETA (MEDIANET) */}
          <button
            type="button"
            onClick={() =>
              onSelectPaymentMethod({
                id_metodo_pago: idTarjeta,
                label: "TARJETA (MEDIANET)",
                isCash: false,
              })
            }
            className="relative w-full bg-white border border-neutral-200 hover:border-[#E4002B] rounded-2xl p-5 flex items-center gap-4 text-left shadow-sm hover:shadow-md transition active:scale-[0.99] cursor-pointer"
          >
            <span className="absolute -top-3 left-16 bg-[#E4002B] text-white text-[11px] font-bold px-3 py-1 rounded-full shadow-sm">
              Retira tu pedido sin hacer filas
            </span>

            <div className="w-14 h-14 rounded-xl bg-neutral-100 flex items-center justify-center shrink-0">
              <CreditCard className="w-8 h-8 text-[#202124]" />
            </div>

            <div className="flex-1 min-w-0">
              <div className="font-kfc-stripes text-xl text-[#202124] uppercase">
                TARJETA (MEDIANET)
              </div>
              <p className="text-xs text-neutral-500 mt-0.5">
                Paga con tu tarjeta y espera tu pedido en el despacho
              </p>
              <div className="flex flex-wrap gap-1.5 mt-2">
                {["DINERS", "AMEX", "MASTERCARD", "VISA", "DISCOVER"].map((b) => (
                  <span
                    key={b}
                    className="px-2 py-0.5 rounded bg-neutral-100 border border-neutral-200 text-[9px] font-extrabold text-neutral-700"
                  >
                    {b}
                  </span>
                ))}
              </div>
            </div>
          </button>

          {/* 2. DEUNA! */}
          <button
            type="button"
            onClick={() => setDeunaPreview(true)}
            className="w-full bg-white border border-neutral-200 hover:border-[#E4002B] rounded-2xl p-5 flex items-center gap-4 text-left shadow-sm hover:shadow-md transition active:scale-[0.99] cursor-pointer"
          >
            <div className="w-14 h-14 rounded-xl bg-purple-50 flex items-center justify-center shrink-0">
              <Smartphone className="w-8 h-8 text-[#4611CF]" />
            </div>
            <div className="flex-1">
              <div className="font-kfc-stripes text-xl text-[#202124] uppercase">
                DEUNA!
              </div>
              <p className="text-xs text-neutral-500 mt-0.5">
                Paga con Deuna! directo en el kiosco
              </p>
            </div>
          </button>

          {/* 3. EFECTIVO */}
          <button
            type="button"
            onClick={() =>
              onSelectPaymentMethod({
                id_metodo_pago: idEfectivo,
                label: "EFECTIVO",
                isCash: true,
              })
            }
            className="w-full bg-white border border-neutral-200 hover:border-[#E4002B] rounded-2xl p-5 flex items-center gap-4 text-left shadow-sm hover:shadow-md transition active:scale-[0.99] cursor-pointer"
          >
            <div className="w-14 h-14 rounded-xl bg-emerald-50 flex items-center justify-center shrink-0">
              <Banknote className="w-8 h-8 text-emerald-700" />
            </div>
            <div className="flex-1">
              <div className="font-kfc-stripes text-xl text-[#202124] uppercase">
                EFECTIVO
              </div>
              <p className="text-xs text-neutral-500 mt-0.5">
                Acércate a caja y paga tu pedido
              </p>
            </div>
          </button>
        </div>
      </div>

      {/* Quick QR Deuna Confirmation Modal */}
      {deunaPreview && (
        <div className="fixed inset-0 z-50 bg-black/55 flex items-center justify-center p-4">
          <div className="bg-white rounded-3xl max-w-sm w-full p-6 text-center shadow-2xl animate-kfc-modal">
            <div className="w-14 h-14 rounded-2xl bg-purple-100 text-[#4611CF] flex items-center justify-center mx-auto mb-3">
              <QrCode className="w-8 h-8" />
            </div>
            <h3 className="font-kfc-stripes text-2xl text-[#202124] uppercase">
              PAGA CON DEUNA!
            </h3>
            <p className="text-xs text-neutral-500 mt-1">
              Escanea el QR desde tu app Banco Pichincha / Deuna! y confirma el pago.
            </p>
            <div className="my-5 p-4 rounded-2xl border-2 border-dashed border-purple-300 bg-purple-50/40 inline-block">
              <QrCode className="w-28 h-28 text-[#202124]" />
            </div>
            <div className="grid grid-cols-2 gap-2.5">
              <button
                type="button"
                onClick={() => setDeunaPreview(false)}
                className="py-2.5 rounded-full border border-neutral-300 text-xs font-bold cursor-pointer"
              >
                Cancelar
              </button>
              <button
                type="button"
                onClick={() => {
                  setDeunaPreview(false);
                  onSelectPaymentMethod({
                    id_metodo_pago: idDeuna,
                    label: "DEUNA QR",
                    isCash: false,
                  });
                }}
                className="py-2.5 rounded-full bg-[#4611CF] text-white text-xs font-bold cursor-pointer"
              >
                Confirmar Pago QR
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
