import React, { useMemo, useState } from "react";
import { ArrowLeft, Check, Minus, Plus, X, Sparkles, Drumstick, CupSoda, UtensilsCrossed } from "lucide-react";
import { RedTopStripes } from "./TopStripesHeader";

function StepIcon({ stepId }) {
  if (stepId === "mejora") return <Sparkles className="w-5 h-5 text-[#202124]" />;
  if (stepId === "receta") return <Drumstick className="w-5 h-5 text-[#202124]" />;
  if (stepId === "complementos") return <UtensilsCrossed className="w-5 h-5 text-[#202124]" />;
  return <CupSoda className="w-5 h-5 text-[#202124]" />;
}

export default function ProductWizardModal({
  product,
  initialConfig = null,
  onClose,
  onConfirm,
}) {
  const steps = product?.wizard?.steps || [];
  const hasWizard = product?.wizard?.hasWizard && steps.length > 0;

  const [stepIdx, setStepIdx] = useState(0);
  const [quantity, setQuantity] = useState(initialConfig?.cantidad || 1);
  const [selectedMejoras, setSelectedMejoras] = useState(
    initialConfig?.mejoras || []
  );
  const [selectedReceta, setSelectedReceta] = useState(
    initialConfig?.receta || null
  );
  const [selectedComplementos, setSelectedComplementos] = useState(
    initialConfig?.complementos || []
  );
  const [drinkCounts, setDrinkCounts] = useState(
    initialConfig?.drinkCounts || {}
  );

  const currentStep = steps[stepIdx];

  const totalDrinksChosen = useMemo(
    () => Object.values(drinkCounts).reduce((a, b) => a + b, 0),
    [drinkCounts]
  );

  const extrasUnitTotal = useMemo(() => {
    const m = selectedMejoras.reduce((s, o) => s + Number(o.price || 0), 0);
    const c = selectedComplementos.reduce((s, o) => s + Number(o.price || 0), 0);
    return m + c;
  }, [selectedMejoras, selectedComplementos]);

  const grandTotal = useMemo(() => {
    return (Number(product.precio || 0) + extrasUnitTotal) * quantity;
  }, [product.precio, extrasUnitTotal, quantity]);

  const isCurrentStepValid = useMemo(() => {
    if (!currentStep) return true;
    if (currentStep.id === "receta") {
      return Boolean(selectedReceta);
    }
    if (currentStep.id === "bebidas") {
      return totalDrinksChosen >= (currentStep.min || 1);
    }
    return true;
  }, [currentStep, selectedReceta, totalDrinksChosen]);

  const toggleMultiOption = (opt, list, setList, max) => {
    const exists = list.some((x) => x.id === opt.id);
    if (exists) {
      setList(list.filter((x) => x.id !== opt.id));
    } else if (list.length < max) {
      setList([...list, opt]);
    }
  };

  const adjustDrink = (optName, delta, maxDrinks) => {
    setDrinkCounts((prev) => {
      const cur = prev[optName] || 0;
      const totalOthers = Object.entries(prev)
        .filter(([k]) => k !== optName)
        .reduce((a, [, v]) => a + v, 0);

      if (delta > 0 && totalOthers + cur >= maxDrinks) return prev;
      const nextVal = Math.max(0, cur + delta);
      const copy = { ...prev };
      if (nextVal === 0) delete copy[optName];
      else copy[optName] = nextVal;
      return copy;
    });
  };

  const buildCartItem = () => {
    const bebidasArray = [];
    for (const [name, cnt] of Object.entries(drinkCounts)) {
      for (let i = 0; i < cnt; i++) bebidasArray.push(name);
    }
    return {
      cartKey: initialConfig?.cartKey || `${product.id_producto}-${Date.now()}`,
      id_producto: product.id_producto,
      nombre: product.nombre,
      descripcion: product.descripcion,
      imagen_url: product.imagen_url,
      precio_unitario: Number(product.precio || 0),
      cantidad: quantity,
      receta: selectedReceta,
      mejoras: selectedMejoras,
      complementos: selectedComplementos,
      drinkCounts,
      bebidas: bebidasArray,
      extras: [...selectedMejoras, ...selectedComplementos],
      wizardProduct: product,
    };
  };

  const handleFinish = (goToPay) => {
    onConfirm(buildCartItem(), goToPay);
  };

  // Simple product modal (e.g. Sundae, Agua, Papas)
  if (!hasWizard) {
    return (
      <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-[2px] flex items-end sm:items-center justify-center p-0 sm:p-4">
        <div className="bg-white w-full max-w-md rounded-t-3xl sm:rounded-3xl shadow-2xl overflow-hidden animate-kfc-modal">
          <RedTopStripes />
          <div className="p-6">
            <div className="flex justify-end">
              <button
                type="button"
                onClick={onClose}
                className="inline-flex items-center gap-1 text-xs font-bold text-neutral-600 hover:text-black cursor-pointer"
              >
                SALIR <X className="w-4 h-4" />
              </button>
            </div>
            <div className="flex flex-col items-center text-center mt-2">
              <img
                src={product.imagen_url}
                alt={product.nombre}
                className="w-44 h-44 object-contain mb-3"
              />
              <h2 className="font-kfc-serif-italic text-xl text-[#202124] uppercase">
                {product.nombre}
              </h2>
              <p className="font-kfc-light text-xs text-neutral-500 uppercase mt-1">
                {product.descripcion}
              </p>
              <div className="text-xl font-bold text-[#202124] mt-3">
                $ {Number(product.precio || 0).toFixed(2)}
              </div>

              <div className="mt-4 inline-flex items-center gap-4 border border-neutral-300 rounded-full px-3 py-1">
                <button
                  type="button"
                  onClick={() => setQuantity((q) => Math.max(1, q - 1))}
                  className="w-7 h-7 rounded-full flex items-center justify-center hover:bg-neutral-100 cursor-pointer"
                >
                  <Minus className="w-4 h-4" />
                </button>
                <span className="font-bold text-base w-5 text-center">{quantity}</span>
                <button
                  type="button"
                  onClick={() => setQuantity((q) => q + 1)}
                  className="w-7 h-7 rounded-full flex items-center justify-center hover:bg-neutral-100 cursor-pointer"
                >
                  <Plus className="w-4 h-4" />
                </button>
              </div>
            </div>

            <div className="mt-6 grid grid-cols-2 gap-3">
              <button
                type="button"
                onClick={() => handleFinish(false)}
                className="bg-[#1F242A] hover:bg-black text-white py-3 px-4 rounded-full text-xs sm:text-sm font-bold cursor-pointer"
              >
                Agregar y seguir
              </button>
              <button
                type="button"
                onClick={() => handleFinish(true)}
                className="bg-[#E4002B] hover:bg-[#c50025] text-white py-3 px-4 rounded-full text-xs sm:text-sm font-bold cursor-pointer"
              >
                Agregar y pagar · $ {grandTotal.toFixed(2)}
              </button>
            </div>
          </div>
        </div>
      </div>
    );
  }

  const isLastStep = stepIdx === steps.length - 1;

  return (
    <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-[2px] flex items-end sm:items-center justify-center p-0 sm:p-4">
      <div className="bg-white w-full max-w-xl rounded-t-3xl sm:rounded-3xl shadow-2xl overflow-hidden animate-kfc-modal max-h-[94vh] flex flex-col">
        <RedTopStripes />

        {/* Product Summary Header (Screenshots 4-7) */}
        <div className="px-5 pt-2 pb-3 border-b border-neutral-100">
          <div className="flex justify-end">
            <button
              type="button"
              onClick={onClose}
              className="inline-flex items-center gap-1 text-xs font-bold tracking-wide text-neutral-600 hover:text-black cursor-pointer"
            >
              <span>SALIR</span>
              <X className="w-4 h-4" />
            </button>
          </div>

          <div className="flex items-center gap-4 mt-1">
            <img
              src={product.imagen_url}
              alt={product.nombre}
              className="w-24 h-24 sm:w-28 sm:h-28 object-contain shrink-0"
            />
            <div className="flex-1 min-w-0">
              <div className="flex items-start justify-between gap-2">
                <h2 className="font-kfc-serif-italic text-base sm:text-xl text-[#202124] uppercase leading-tight">
                  {product.nombre}
                </h2>
                <span className="font-bold text-base sm:text-lg text-[#202124] shrink-0">
                  $ {Number(product.precio || 0).toFixed(2)}
                </span>
              </div>
              <p className="font-kfc-light text-[11px] text-neutral-500 uppercase mt-1 line-clamp-2">
                {product.descripcion}
              </p>

              {/* Quantity stepper */}
              <div className="mt-2.5 inline-flex items-center gap-3">
                <button
                  type="button"
                  onClick={() => setQuantity((q) => Math.max(1, q - 1))}
                  className="w-7 h-7 rounded-full border border-neutral-300 flex items-center justify-center hover:bg-neutral-100 cursor-pointer"
                >
                  <Minus className="w-3.5 h-3.5" />
                </button>
                <span className="font-bold text-sm w-4 text-center">{quantity}</span>
                <button
                  type="button"
                  onClick={() => setQuantity((q) => q + 1)}
                  className="w-7 h-7 rounded-full border border-neutral-300 flex items-center justify-center hover:bg-neutral-100 cursor-pointer"
                >
                  <Plus className="w-3.5 h-3.5" />
                </button>
              </div>
            </div>
          </div>

          {/* Segmented Red Progress Bar */}
          <div className="mt-3 grid gap-2" style={{ gridTemplateColumns: `repeat(${steps.length}, 1fr)` }}>
            {steps.map((st, idx) => (
              <div
                key={st.id}
                className={`h-1.5 rounded-full transition-colors duration-300 ${
                  idx <= stepIdx ? "bg-[#E4002B]" : "bg-neutral-200"
                }`}
              />
            ))}
          </div>
        </div>

        {/* Scrollable Step Content */}
        <div className="flex-1 overflow-y-auto px-5 py-4">
          {stepIdx > 0 && (
            <button
              type="button"
              onClick={() => setStepIdx((i) => Math.max(0, i - 1))}
              className="mb-3 inline-flex items-center gap-2 text-xs font-bold text-neutral-700 hover:text-[#E4002B] cursor-pointer"
            >
              <span className="w-7 h-7 rounded-full border border-neutral-300 flex items-center justify-center">
                <ArrowLeft className="w-3.5 h-3.5" />
              </span>
              <span>ATRÁS</span>
            </button>
          )}

          {/* Step Heading */}
          <div className="flex items-center justify-between gap-2 mb-4">
            <div className="flex items-center gap-2.5">
              <div className="w-9 h-9 rounded-lg bg-[#F5F3F0] flex items-center justify-center">
                <StepIcon stepId={currentStep.id} />
              </div>
              <div>
                <h3 className="text-sm sm:text-base font-bold text-[#202124]">
                  {currentStep.title}
                </h3>
                <p className="text-[11px] text-neutral-500">
                  {currentStep.subtitle}
                </p>
              </div>
            </div>

            {currentStep.badge && (
              <span className="px-3 py-1 rounded-full bg-neutral-100 text-neutral-700 text-[11px] font-bold">
                {currentStep.badge}
              </span>
            )}
            {currentStep.id === "receta" && (
              <span className="px-3 py-1 rounded-full bg-neutral-100 text-neutral-700 text-[11px] font-bold">
                {selectedReceta ? "1/1" : "0/1"}
              </span>
            )}
            {currentStep.id === "bebidas" && (
              <span
                className={`px-3 py-1 rounded-full text-[11px] font-bold ${
                  totalDrinksChosen >= currentStep.min
                    ? "bg-emerald-50 text-emerald-700"
                    : "bg-neutral-100 text-neutral-700"
                }`}
              >
                {totalDrinksChosen}/{currentStep.max}
              </span>
            )}
          </div>

          {/* Step Options Grid */}
          <div className="grid grid-cols-3 gap-2.5 sm:gap-3">
            {currentStep.options.map((opt) => {
              // 1) Multi-select steps (Mejora tu combo / Complementa tu festin)
              if (currentStep.type === "multi") {
                const targetList =
                  currentStep.id === "mejora"
                    ? selectedMejoras
                    : selectedComplementos;
                const setTargetList =
                  currentStep.id === "mejora"
                    ? setSelectedMejoras
                    : setSelectedComplementos;
                const isSelected = targetList.some((x) => x.id === opt.id);

                return (
                  <button
                    key={opt.id}
                    type="button"
                    onClick={() =>
                      toggleMultiOption(
                        opt,
                        targetList,
                        setTargetList,
                        currentStep.max
                      )
                    }
                    className={`relative rounded-xl border p-2.5 flex flex-col items-start text-left transition cursor-pointer ${
                      isSelected
                        ? "border-[#E4002B] bg-red-50/40 shadow-sm"
                        : "border-neutral-200 hover:border-neutral-300 bg-white"
                    }`}
                  >
                    <span
                      className={`absolute top-2 right-2 w-6 h-6 rounded-full border flex items-center justify-center text-xs font-bold transition ${
                        isSelected
                          ? "bg-[#E4002B] border-[#E4002B] text-white"
                          : "border-neutral-400 text-neutral-700 bg-white"
                      }`}
                    >
                      {isSelected ? <Check className="w-3.5 h-3.5" /> : "+"}
                    </span>

                    <div className="w-full h-24 flex items-center justify-center my-2">
                      <img
                        src={opt.image}
                        alt={opt.name}
                        className="max-h-22 object-contain"
                      />
                    </div>
                    {Number(opt.price) > 0 && (
                      <div className="text-xs font-bold text-[#202124]">
                        $ {Number(opt.price).toFixed(2)}
                      </div>
                    )}
                    <div className="text-[11px] font-bold text-[#202124] uppercase leading-tight mt-0.5">
                      {opt.name}
                    </div>
                  </button>
                );
              }

              // 2) Single-select step (Original / Crispy / Mitad)
              if (currentStep.type === "single") {
                const isSelected = selectedReceta === opt.name;
                return (
                  <button
                    key={opt.id}
                    type="button"
                    onClick={() => setSelectedReceta(opt.name)}
                    className={`relative rounded-xl border p-2.5 flex flex-col items-start text-left transition cursor-pointer ${
                      isSelected
                        ? "border-[#E4002B] bg-red-50/40 shadow-sm"
                        : "border-neutral-200 hover:border-neutral-300 bg-white"
                    }`}
                  >
                    <span
                      className={`absolute top-2 right-2 w-5 h-5 rounded-full border flex items-center justify-center ${
                        isSelected
                          ? "border-[#E4002B] bg-[#E4002B]"
                          : "border-neutral-400 bg-white"
                      }`}
                    >
                      {isSelected && <span className="w-2 h-2 rounded-full bg-white" />}
                    </span>
                    <div className="w-full h-24 flex items-center justify-center my-2">
                      <img
                        src={opt.image}
                        alt={opt.name}
                        className="max-h-22 object-contain"
                      />
                    </div>
                    <div className="text-xs font-bold text-[#202124] leading-tight">
                      {opt.name}
                    </div>
                  </button>
                );
              }

              // 3) Drink Quantity Selector (Agua, 7Up, Fresa, Manzana, Pepsi, Sens Tea)
              const count = drinkCounts[opt.name] || 0;
              return (
                <div
                  key={opt.id}
                  onClick={() =>
                    adjustDrink(opt.name, 1, currentStep.max || 2)
                  }
                  className={`relative rounded-xl border p-2.5 flex flex-col items-start text-left transition cursor-pointer ${
                    count > 0
                      ? "border-[#E4002B] bg-red-50/40 shadow-sm"
                      : "border-neutral-200 hover:border-neutral-300 bg-white"
                  }`}
                >
                  {count === 0 ? (
                    <span className="absolute top-2 right-2 w-6 h-6 rounded-full border border-neutral-400 bg-white text-neutral-700 flex items-center justify-center text-xs font-bold">
                      +
                    </span>
                  ) : (
                    <div
                      className="absolute top-2 right-2 flex items-center gap-1 bg-[#E4002B] text-white rounded-full px-1.5 py-0.5 text-[11px] font-bold shadow-sm"
                      onClick={(e) => e.stopPropagation()}
                    >
                      <button
                        type="button"
                        onClick={() =>
                          adjustDrink(opt.name, -1, currentStep.max || 2)
                        }
                        className="w-4 h-4 flex items-center justify-center cursor-pointer"
                      >
                        -
                      </button>
                      <span>{count}</span>
                      <button
                        type="button"
                        onClick={() =>
                          adjustDrink(opt.name, 1, currentStep.max || 2)
                        }
                        className="w-4 h-4 flex items-center justify-center cursor-pointer"
                      >
                        +
                      </button>
                    </div>
                  )}

                  <div className="w-full h-24 flex items-center justify-center my-2">
                    <img
                      src={opt.image}
                      alt={opt.name}
                      className="max-h-20 object-contain"
                    />
                  </div>
                  <div className="text-[11px] font-bold text-[#202124] uppercase leading-tight">
                    {opt.name}
                  </div>
                </div>
              );
            })}
          </div>
        </div>

        {/* Sticky Footer Action Buttons */}
        <div className="px-5 py-3.5 border-t border-neutral-200 bg-white flex flex-col gap-2">
          {!isLastStep ? (
            <div className="flex items-center justify-between gap-4">
              <div className="text-left">
                <span className="text-xs font-bold text-neutral-500 uppercase">
                  TOTAL{" "}
                </span>
                <span className="text-lg font-extrabold text-[#202124]">
                  $ {grandTotal.toFixed(2)}
                </span>
              </div>
              <button
                type="button"
                disabled={!isCurrentStepValid}
                onClick={() => setStepIdx((i) => i + 1)}
                className={`px-9 py-3 rounded-full text-sm font-bold transition ${
                  isCurrentStepValid
                    ? "bg-[#E4002B] hover:bg-[#c50025] text-white shadow cursor-pointer active:scale-95"
                    : "bg-neutral-300 text-white cursor-not-allowed"
                }`}
              >
                Continuar
              </button>
            </div>
          ) : (
            <div className="flex flex-col sm:flex-row items-center justify-between gap-2.5">
              <div className="grid grid-cols-2 gap-2.5 w-full sm:w-auto flex-1">
                <button
                  type="button"
                  disabled={!isCurrentStepValid}
                  onClick={() => handleFinish(false)}
                  className={`py-3 px-4 rounded-full text-xs sm:text-sm font-bold transition ${
                    isCurrentStepValid
                      ? "bg-[#1F242A] hover:bg-black text-white cursor-pointer"
                      : "bg-neutral-300 text-white cursor-not-allowed"
                  }`}
                >
                  Agregar y seguir comprando
                </button>
                <button
                  type="button"
                  disabled={!isCurrentStepValid}
                  onClick={() => handleFinish(true)}
                  className={`py-3 px-4 rounded-full text-xs sm:text-sm font-bold transition ${
                    isCurrentStepValid
                      ? "bg-[#E4002B] hover:bg-[#c50025] text-white shadow cursor-pointer"
                      : "bg-neutral-300 text-white cursor-not-allowed"
                  }`}
                >
                  Agregar y pagar
                </button>
              </div>
              <div className="text-right shrink-0">
                <span className="text-xs font-bold text-neutral-500">TOTAL </span>
                <span className="text-lg font-extrabold text-[#202124]">
                  $ {grandTotal.toFixed(2)}
                </span>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
