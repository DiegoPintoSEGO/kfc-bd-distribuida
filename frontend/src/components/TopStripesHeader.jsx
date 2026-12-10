import React, { useState } from "react";
import { ArrowLeft, ShoppingCart, Database, XCircle } from "lucide-react";

export function RedTopStripes() {
  return (
    <div className="flex justify-center gap-5 pointer-events-none select-none">
      <div className="w-6 h-4 bg-[#E4002B] rounded-b-[2px]" />
      <div className="w-6 h-4 bg-[#E4002B] rounded-b-[2px]" />
      <div className="w-6 h-4 bg-[#E4002B] rounded-b-[2px]" />
    </div>
  );
}

export default function TopStripesHeader({
  title = "MENÚ",
  subtitle,
  showBack = true,
  onBack,
  onCancelOrder,
  hasCartItems = false,
  onOpenCoupon,
  onOpenCart,
  onOpenDbPanel,
  cartCount = 0,
  cartTotal = 0,
  modalidadNombre = "PARA LLEVAR",
  cartAnimate = false,
  activeRegion = "SIERRA",
  activeMaquinaCodigo = "KIOSK-001-01",
  pendingSyncCount = 0,
  hideCouponAndCart = false,
}) {
  const [confirmCancel, setConfirmCancel] = useState(false);
  const regionBadgeColor =
    activeRegion === "COSTA"
      ? "bg-amber-50 text-amber-800 border-amber-200"
      : activeRegion === "ORIENTE"
      ? "bg-emerald-50 text-emerald-800 border-emerald-200"
      : "bg-red-50 text-[#E4002B] border-red-200";

  return (
    <header className="sticky top-0 z-30 bg-white border-b border-neutral-200/80 shadow-[0_2px_10px_rgba(0,0,0,0.03)]">
      <RedTopStripes />

      <div className="px-4 sm:px-6 pt-2 pb-3">
        {/* Top Row: Back button + Distributed DB Badge + Aplicar Cupón */}
        <div className="flex items-center justify-between gap-2">
          <div className="flex items-center gap-2 min-w-0">
            {showBack ? (
              <button
                type="button"
                onClick={onBack}
                className="inline-flex items-center gap-2 text-xs sm:text-sm font-semibold tracking-wide text-neutral-700 hover:text-[#E4002B] transition cursor-pointer"
              >
                <span className="w-8 h-8 rounded-full border border-neutral-300 flex items-center justify-center bg-white hover:border-[#E4002B]">
                  <ArrowLeft className="w-4 h-4" />
                </span>
                <span>VOLVER</span>
              </button>
            ) : hasCartItems ? (
              <div className="inline-flex items-center gap-2 flex-wrap">
                <span className="px-2.5 py-1 rounded-full bg-neutral-900 text-white text-[11px] font-bold uppercase tracking-wide">
                  {modalidadNombre}
                </span>
                {onCancelOrder && !confirmCancel && (
                  <button
                    type="button"
                    onClick={() => setConfirmCancel(true)}
                    className="inline-flex items-center gap-1 text-xs font-bold text-neutral-600 hover:text-[#E4002B] cursor-pointer"
                  >
                    <XCircle className="w-4 h-4" />
                    <span>Cancelar orden</span>
                  </button>
                )}
                {onCancelOrder && confirmCancel && (
                  <span className="inline-flex items-center gap-1.5 bg-red-50 border border-red-200 px-2.5 py-1 rounded-full text-[11px] font-bold text-[#E4002B]">
                    <span>¿Vaciar carrito?</span>
                    <button
                      type="button"
                      onClick={() => {
                        setConfirmCancel(false);
                        onCancelOrder();
                      }}
                      className="underline cursor-pointer"
                    >
                      Sí
                    </button>
                    <button
                      type="button"
                      onClick={() => setConfirmCancel(false)}
                      className="text-neutral-600 underline cursor-pointer"
                    >
                      No
                    </button>
                  </span>
                )}
              </div>
            ) : (
              <div className="font-kfc-stripes text-xl text-[#E4002B] tracking-tight">
                KFC
              </div>
            )}

            <button
              type="button"
              onClick={onOpenDbPanel}
              title="Abrir panel de Base de Datos Distribuida y Sincronización"
              className={`ml-1 inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full border text-[11px] font-semibold transition cursor-pointer hover:shadow-sm ${regionBadgeColor}`}
            >
              <Database className="w-3.5 h-3.5 shrink-0" />
              <span className="truncate max-w-[165px]">
                {activeRegion} · {activeMaquinaCodigo}
              </span>
              {pendingSyncCount > 0 && (
                <span className="ml-0.5 px-1.5 py-0.2 rounded-full bg-[#E4002B] text-white text-[10px]">
                  {pendingSyncCount} local
                </span>
              )}
            </button>
          </div>

          {!hideCouponAndCart && (
            <button
              type="button"
              onClick={onOpenCoupon}
              className="inline-flex items-center gap-2 bg-[#1F242A] hover:bg-black text-white px-3.5 py-1.5 rounded-full text-xs sm:text-sm font-semibold shadow-sm transition active:scale-95 cursor-pointer shrink-0"
            >
              <span className="w-5 h-5 rounded-full bg-[#E4002B] text-white flex items-center justify-center text-[11px] font-bold">
                %
              </span>
              <span>Aplicar Cupón</span>
            </button>
          )}
        </div>

        {/* Second Row: Page Title + Cart Summary */}
        <div className="mt-2.5 flex items-end justify-between gap-4">
          <div>
            <h1 className="font-kfc-stripes text-3xl sm:text-4xl text-[#202124] uppercase leading-none">
              {title}
            </h1>
            {subtitle && (
              <p className="text-[11px] sm:text-xs font-semibold tracking-wider text-neutral-500 uppercase mt-1">
                {subtitle}
              </p>
            )}
          </div>

          {!hideCouponAndCart && (
            <button
              type="button"
              onClick={onOpenCart}
              className={`flex items-center gap-2.5 px-3 py-1.5 rounded-xl hover:bg-neutral-100 transition cursor-pointer ${
                cartAnimate ? "animate-cart-pop" : ""
              }`}
            >
              <div className="relative">
                <ShoppingCart className="w-7 h-7 text-[#202124] stroke-[1.75]" />
                {cartCount > 0 && (
                  <span className="absolute -top-2 -right-2 min-w-[20px] h-5 px-1 rounded-full bg-[#E4002B] text-white text-[11px] font-bold flex items-center justify-center shadow">
                    {cartCount}
                  </span>
                )}
              </div>
              {cartCount > 0 && (
                <div className="text-left leading-tight">
                  <div className="text-sm sm:text-base font-bold text-[#202124]">
                    $ {cartTotal.toFixed(2)}
                  </div>
                  <div className="text-[10px] font-semibold uppercase tracking-wide text-neutral-500">
                    {modalidadNombre}
                  </div>
                </div>
              )}
            </button>
          )}
        </div>
      </div>
    </header>
  );
}
