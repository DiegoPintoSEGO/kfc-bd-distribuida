import React from "react";
import { Minus, Plus, PlusCircle, ShoppingCart } from "lucide-react";

export default function CartView({
  cart = [],
  upsellProducts = [],
  modalidadNombre = "PARA LLEVAR",
  onUpdateQty,
  onRemoveItem,
  onEditItem,
  onClearCart,
  onContinueShopping,
  onQuickAddUpsell,
  onCancelOrder,
  onGoToBilling,
}) {
  const getItemUnitTotal = (item) => {
    const extrasSum = (item.extras || []).reduce(
      (s, e) => s + Number(e.price || 0),
      0
    );
    return Number(item.precio_unitario || 0) + extrasSum;
  };

  const totalCount = cart.reduce((s, it) => s + it.cantidad, 0);
  const grandTotal = cart.reduce(
    (s, it) => s + getItemUnitTotal(it) * it.cantidad,
    0
  );

  return (
    <div className="min-h-full flex flex-col justify-between bg-white animate-kfc-fade">
      {/* Main Cart Items */}
      <div className="px-4 sm:px-6 py-4 space-y-5 flex-1">
        {cart.length === 0 ? (
          <div className="py-16 text-center">
            <ShoppingCart className="w-14 h-14 text-neutral-300 mx-auto mb-3" />
            <h2 className="font-kfc-serif-italic text-xl text-[#202124] uppercase">
              Tu carrito está vacío
            </h2>
            <p className="text-xs text-neutral-500 mt-1">
              Agrega tus combos o presas favoritas para continuar.
            </p>
            <button
              type="button"
              onClick={onContinueShopping}
              className="mt-5 bg-[#E4002B] text-white px-6 py-2.5 rounded-full text-sm font-bold cursor-pointer"
            >
              Ir al Menú
            </button>
          </div>
        ) : (
          <>
            <div className="divide-y divide-neutral-200">
              {cart.map((item) => {
                const itemTotal = getItemUnitTotal(item) * item.cantidad;
                const subLines = [
                  item.receta,
                  ...(item.bebidas || []),
                  ...(item.extras || []).map((e) => e.name),
                ].filter(Boolean);

                return (
                  <div key={item.cartKey} className="py-4">
                    <div className="flex items-start gap-3">
                      <img
                        src={item.imagen_url}
                        alt={item.nombre}
                        className="w-20 h-20 object-contain shrink-0 rounded-lg bg-white"
                      />
                      <div className="flex-1 min-w-0">
                        <div className="flex items-start justify-between gap-2">
                          <h3 className="font-kfc-serif-italic text-sm sm:text-base text-[#202124] uppercase leading-tight">
                            {item.nombre}
                          </h3>
                          <span className="font-bold text-sm sm:text-base text-[#202124] shrink-0">
                            $ {itemTotal.toFixed(2)}
                          </span>
                        </div>

                        {subLines.length > 0 && (
                          <div className="mt-1 space-y-0.5">
                            {subLines.map((line, i) => (
                              <div
                                key={i}
                                className="text-[11px] font-medium text-neutral-500 uppercase"
                              >
                                {line}
                              </div>
                            ))}
                          </div>
                        )}
                      </div>
                    </div>

                    {/* Item Controls: Eliminar | Editar | - 1 + */}
                    <div className="mt-3 flex items-center justify-end gap-2 sm:gap-3">
                      <button
                        type="button"
                        onClick={() => onRemoveItem(item.cartKey)}
                        className="px-4 py-1.5 rounded-full border border-neutral-300 text-xs font-bold text-[#202124] hover:bg-neutral-100 cursor-pointer"
                      >
                        Eliminar
                      </button>

                      {item.wizardProduct?.wizard?.hasWizard && (
                        <button
                          type="button"
                          onClick={() => onEditItem(item)}
                          className="px-4 py-1.5 rounded-full border border-neutral-300 text-xs font-bold text-[#202124] hover:bg-neutral-100 cursor-pointer"
                        >
                          Editar
                        </button>
                      )}

                      <div className="inline-flex items-center gap-2 ml-1">
                        <button
                          type="button"
                          onClick={() => onUpdateQty(item.cartKey, -1)}
                          className="w-8 h-8 rounded-full border border-neutral-300 flex items-center justify-center hover:bg-neutral-100 cursor-pointer"
                        >
                          <Minus className="w-3.5 h-3.5" />
                        </button>
                        <span className="font-bold text-sm w-4 text-center">
                          {item.cantidad}
                        </span>
                        <button
                          type="button"
                          onClick={() => onUpdateQty(item.cartKey, 1)}
                          className="w-8 h-8 rounded-full bg-[#1F242A] text-white flex items-center justify-center hover:bg-black cursor-pointer"
                        >
                          <Plus className="w-3.5 h-3.5" />
                        </button>
                      </div>
                    </div>
                  </div>
                );
              })}
            </div>

            {/* Vaciar carrito & Seguir comprando */}
            <div className="flex items-center justify-between gap-3 pt-2">
              <button
                type="button"
                onClick={onClearCart}
                className="px-5 py-2.5 rounded-full border border-neutral-300 text-xs sm:text-sm font-bold text-[#202124] hover:bg-neutral-100 cursor-pointer"
              >
                Vaciar carrito
              </button>
              <button
                type="button"
                onClick={onContinueShopping}
                className="flex-1 max-w-xs inline-flex items-center justify-center gap-2 bg-[#1F242A] hover:bg-black text-white py-2.5 px-5 rounded-full text-xs sm:text-sm font-bold cursor-pointer"
              >
                <PlusCircle className="w-4 h-4" />
                <span>Seguir comprando</span>
              </button>
            </div>
          </>
        )}
      </div>

      {/* Dark Upsell Banner + DETALLE DE COMPRA Footer (Screenshot 8) */}
      {cart.length > 0 && (
        <div>
          {upsellProducts.length > 0 && (
            <div className="bg-[#23272D] px-4 sm:px-6 py-4">
              <h3 className="font-kfc-stripes text-base sm:text-lg text-white uppercase tracking-wide mb-3">
                ¿QUIERES AGREGAR ALGO MÁS A TU PEDIDO?
              </h3>
              <div className="flex gap-3 overflow-x-auto no-scrollbar pb-1">
                {upsellProducts.map((up) => (
                  <div
                    key={up.id_producto}
                    className="min-w-[215px] bg-white rounded-xl p-2.5 flex items-center gap-2.5 shadow-sm"
                  >
                    <img
                      src={up.imagen_url}
                      alt={up.nombre}
                      className="w-14 h-14 object-contain shrink-0"
                    />
                    <div className="flex-1 min-w-0">
                      <div className="font-kfc-serif-italic text-[11px] text-[#202124] uppercase leading-tight line-clamp-2">
                        {up.nombre}
                      </div>
                      <div className="text-xs font-bold text-[#202124] mt-0.5">
                        $ {Number(up.precio).toFixed(2)}
                      </div>
                    </div>
                    <button
                      type="button"
                      onClick={() => onQuickAddUpsell(up)}
                      className="w-7 h-7 rounded-full bg-[#E4002B] hover:bg-[#c50025] text-white flex items-center justify-center shrink-0 cursor-pointer active:scale-90"
                    >
                      <Plus className="w-4 h-4" />
                    </button>
                  </div>
                ))}
              </div>
            </div>
          )}

          {/* DETALLE DE COMPRA Sticky Footer */}
          <div className="bg-white border-t border-neutral-200 px-4 sm:px-6 py-4">
            <h4 className="font-kfc-stripes text-xl text-[#202124] uppercase mb-3">
              DETALLE DE COMPRA
            </h4>
            <div className="flex items-center justify-between gap-3">
              <button
                type="button"
                onClick={onCancelOrder}
                className="px-4 py-2.5 rounded-full text-xs sm:text-sm font-bold text-neutral-600 hover:bg-neutral-100 cursor-pointer"
              >
                Cancelar orden
              </button>

              <div className="flex items-center gap-3">
                <div className="flex items-center gap-2">
                  <div className="relative">
                    <ShoppingCart className="w-6 h-6 text-[#202124]" />
                    <span className="absolute -top-2 -right-2 w-4 h-4 rounded-full bg-[#E4002B] text-white text-[10px] font-bold flex items-center justify-center">
                      {totalCount}
                    </span>
                  </div>
                  <div className="leading-tight">
                    <div className="text-sm sm:text-base font-extrabold text-[#202124]">
                      $ {grandTotal.toFixed(2)}
                    </div>
                    <div className="text-[10px] font-bold text-neutral-500 uppercase">
                      {modalidadNombre}
                    </div>
                  </div>
                </div>

                <button
                  type="button"
                  onClick={onGoToBilling}
                  className="bg-[#E4002B] hover:bg-[#c50025] text-white px-7 py-3 rounded-full text-sm font-bold shadow cursor-pointer active:scale-95"
                >
                  Pagar
                </button>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
