import React, { useEffect, useMemo, useRef, useState } from "react";
import { api } from "./api";
import TopStripesHeader from "./components/TopStripesHeader";
import WelcomeModalidadScreen from "./components/WelcomeModalidadScreen";
import MenuView from "./components/MenuView";
import CouponModal from "./components/CouponModal";
import ProductWizardModal from "./components/ProductWizardModal";
import CartView from "./components/CartView";
import BillingModal from "./components/BillingModal";
import PaymentView from "./components/PaymentView";
import OrderProcessingAndSuccess from "./components/OrderProcessingAndSuccess";
import DistributedDbDrawer from "./components/DistributedDbDrawer";

export default function App() {
  const scrollContainerRef = useRef(null);

  const [loading, setLoading] = useState(true);
  const [loadError, setLoadError] = useState("");
  const [config, setConfig] = useState(null);
  const [menuData, setMenuData] = useState({
    categories: [],
    upsellProducts: [],
    coupons: [],
  });

  // Distributed Node / Machine state
  const [activeRegion, setActiveRegion] = useState("SIERRA");
  const [selectedMaquinaId, setSelectedMaquinaId] = useState(1);
  const [pendingSyncCount, setPendingSyncCount] = useState(0);

  // Fullscreen toggle for ASUS Zenbook Flip 15 4K touch kiosk
  const [isFullscreen, setIsFullscreen] = useState(false);

  const toggleFullscreen = async () => {
    try {
      if (!document.fullscreenElement) {
        await document.documentElement.requestFullscreen();
        setIsFullscreen(true);
      } else {
        await document.exitFullscreen();
        setIsFullscreen(false);
      }
    } catch {
      // ignore fullscreen permission issues
    }
  };

  useEffect(() => {
    const onFsChange = () => setIsFullscreen(Boolean(document.fullscreenElement));
    document.addEventListener("fullscreenchange", onFsChange);
    return () => document.removeEventListener("fullscreenchange", onFsChange);
  }, []);

  // Kiosk Navigation Screen: 'welcome' | 'menu' | 'cart' | 'payment' | 'processing' | 'success'
  const [screen, setScreen] = useState("welcome");
  const [menuViewMode, setMenuViewMode] = useState("categories");
  const [modalidad, setModalidad] = useState({
    id_modalidad: 2,
    nombre: "PARA LLEVAR",
  });

  // Active Modals
  const [showCouponModal, setShowCouponModal] = useState(false);
  const [wizardTarget, setWizardTarget] = useState(null); // { product, initialConfig }
  const [showBillingModal, setShowBillingModal] = useState(false);
  const [showDbDrawer, setShowDbDrawer] = useState(false);

  // Order & Cart state
  const [cart, setCart] = useState([]);
  const [cartAnimate, setCartAnimate] = useState(false);
  const [billing, setBilling] = useState({
    es_consumidor_final: true,
    tipo_identificacion: "FINAL",
    identificacion: "9999999999999",
    nombre: "CONSUMIDOR FINAL",
  });
  const [orderResult, setOrderResult] = useState(null);
  const [lastPaymentIsCash, setLastPaymentIsCash] = useState(false);

  const refreshSyncBadge = () => {
    api
      .getSyncEstado()
      .then((s) => setPendingSyncCount(Number(s?.resumenLocal?.pendientes || 0)))
      .catch(() => {});
  };

  useEffect(() => {
    Promise.all([api.getConfig(), api.getMenu()])
      .then(([cfg, menu]) => {
        setConfig(cfg);
        setMenuData(menu);
        const reg = cfg?.nodo?.region || "SIERRA";
        setActiveRegion(reg);
        setSelectedMaquinaId(cfg?.nodo?.defaultIdMaquina || 1);
        refreshSyncBadge();
      })
      .catch((err) => setLoadError(err.message))
      .finally(() => setLoading(false));
  }, []);

  const handleSelectRegion = (regionKey) => {
    setActiveRegion(regionKey);
    const firstMachine = (config?.maquinas || []).find(
      (m) => (m.region || "SIERRA").toUpperCase() === regionKey
    );
    if (firstMachine) setSelectedMaquinaId(firstMachine.id_maquina);
  };

  const activeMaquina = useMemo(() => {
    return (
      (config?.maquinas || []).find((m) => m.id_maquina === selectedMaquinaId) ||
      config?.maquinas?.[0] ||
      { codigo: "KIOSK-001-01", sucursal_nombre: "KFC CCI" }
    );
  }, [config, selectedMaquinaId]);

  const cartCount = useMemo(
    () => cart.reduce((s, it) => s + it.cantidad, 0),
    [cart]
  );

  const cartTotal = useMemo(
    () =>
      cart.reduce((s, it) => {
        const ext = (it.extras || []).reduce((a, e) => a + Number(e.price || 0), 0);
        return s + (Number(it.precio_unitario || 0) + ext) * it.cantidad;
      }, 0),
    [cart]
  );

  const triggerCartPop = () => {
    setCartAnimate(false);
    setTimeout(() => setCartAnimate(true), 10);
    setTimeout(() => setCartAnimate(false), 500);
  };

  const handleConfirmWizardItem = (newItem, goToPay) => {
    setCart((prev) => {
      const idx = prev.findIndex((x) => x.cartKey === newItem.cartKey);
      if (idx >= 0) {
        const copy = [...prev];
        copy[idx] = newItem;
        return copy;
      }
      return [...prev, newItem];
    });
    setWizardTarget(null);
    triggerCartPop();
    if (goToPay) {
      setScreen("cart");
    }
  };

  const handleQuickAddUpsell = (product) => {
    setCart((prev) => [
      ...prev,
      {
        cartKey: `${product.id_producto}-${Date.now()}`,
        id_producto: product.id_producto,
        nombre: product.nombre,
        descripcion: product.descripcion,
        imagen_url: product.imagen_url,
        precio_unitario: Number(product.precio || 0),
        cantidad: 1,
        extras: [],
        bebidas: [],
        wizardProduct: product,
      },
    ]);
    triggerCartPop();
  };

  const handleSelectPaymentMethod = async (methodInfo) => {
    setLastPaymentIsCash(Boolean(methodInfo.isCash));
    setScreen("processing");

    try {
      const payload = {
        id_maquina: selectedMaquinaId,
        id_modalidad: modalidad.id_modalidad,
        id_metodo_pago: methodInfo.id_metodo_pago,
        metodo_pago_label: methodInfo.label,
        region_nodo: activeRegion,
        es_consumidor_final: Boolean(billing?.es_consumidor_final),
        cliente: billing,
        items: cart,
      };

      const [res] = await Promise.all([
        api.crearPedido(payload),
        new Promise((r) => setTimeout(r, 2200)),
      ]);
      setOrderResult(res.pedido);
      refreshSyncBadge();
      setScreen("success");
    } catch (err) {
      alert(`No se pudo registrar el pedido en SQL Server: ${err.message}`);
      setScreen("payment");
    }
  };

  const handleResetKiosk = () => {
    setCart([]);
    setOrderResult(null);
    setMenuViewMode("categories");
    setBilling({
      es_consumidor_final: true,
      tipo_identificacion: "FINAL",
      identificacion: "9999999999999",
      nombre: "CONSUMIDOR FINAL",
    });
    setScreen("welcome");
  };

  const handleHeaderBack = () => {
    if (screen === "menu") {
      if (menuViewMode === "sections") {
        setMenuViewMode("categories");
        if (scrollContainerRef.current) scrollContainerRef.current.scrollTop = 0;
        return;
      }
      if (cart.length === 0) {
        setScreen("welcome");
      }
    } else if (screen === "cart") {
      setScreen("menu");
    } else if (screen === "payment") {
      setScreen("cart");
    }
  };

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-[#F3F2EF]">
        <div className="bg-white rounded-3xl p-10 shadow-xl text-center">
          <div className="w-14 h-14 border-4 border-neutral-200 border-t-[#E4002B] rounded-full animate-spin mx-auto mb-4" />
          <div className="font-kfc-stripes text-2xl text-[#E4002B] uppercase">
            CARGANDO KIOSKO KFC...
          </div>
          <p className="text-xs text-neutral-500 mt-1">
            Conectando con SQL Server ({activeRegion})
          </p>
        </div>
      </div>
    );
  }

  if (loadError) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-[#F3F2EF] p-4">
        <div className="bg-white rounded-3xl p-8 max-w-md w-full shadow-xl text-center">
          <div className="font-kfc-stripes text-2xl text-[#E4002B] uppercase mb-2">
            ERROR DE CONEXIÓN
          </div>
          <p className="text-sm text-neutral-600 mb-4">{loadError}</p>
          <button
            type="button"
            onClick={() => window.location.reload()}
            className="bg-[#E4002B] text-white px-6 py-2.5 rounded-full text-sm font-bold cursor-pointer"
          >
            Reintentar
          </button>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-dvh bg-[#E9E6E1] flex items-center justify-center sm:py-3 sm:px-3 portrait:p-0">
      {/* Kiosk Red Frame Container: fills 100% edge-to-edge in vertical portrait (Zenbook Flip 15 4K) or fullscreen */}
      <div
        className={`w-full bg-[#D40026] flex flex-col transition-all ${
          isFullscreen
            ? "h-dvh max-w-none rounded-none p-2 sm:p-3"
            : "h-dvh sm:h-[95dvh] max-w-[58rem] sm:rounded-[2rem] sm:p-3 portrait:h-dvh portrait:max-w-none portrait:rounded-none portrait:p-2.5 shadow-[0_24px_60px_rgba(0,0,0,0.28)]"
        }`}
      >
        {/* Top Physical Totem Banner */}
        <div className="flex items-center justify-between px-3 pb-2 text-white">
          <span className="font-kfc-stripes text-xs sm:text-sm tracking-wide uppercase">
            ORDENA AQUÍ CON EFECTIVO O TARJETA
          </span>
          <div className="flex items-center gap-2.5">
            <span className="text-[11px] font-bold opacity-95 truncate max-w-[16rem] sm:max-w-none">
              {activeMaquina.sucursal_nombre} · {activeMaquina.codigo}
            </span>
            <button
              type="button"
              onClick={toggleFullscreen}
              className="px-2.5 py-0.5 rounded-full bg-white/15 hover:bg-white/25 text-[10px] font-bold uppercase tracking-wider cursor-pointer"
            >
              {isFullscreen ? "Salir Fullscreen" : "Pantalla Completa"}
            </button>
          </div>
        </div>

        {/* Inner Interactive Kiosk Screen */}
        <div
          ref={scrollContainerRef}
          className={`flex-1 bg-white overflow-y-auto overflow-x-hidden relative flex flex-col ${
            isFullscreen ? "rounded-[1.25rem]" : "rounded-[1.25rem] sm:rounded-[1.5rem]"
          }`}
        >
          {screen === "welcome" && (
            <WelcomeModalidadScreen
              modalidades={config?.modalidades}
              maquinas={config?.maquinas}
              selectedMaquinaId={selectedMaquinaId}
              onSelectMaquina={setSelectedMaquinaId}
              activeRegion={activeRegion}
              onSelectRegion={handleSelectRegion}
              onOpenDbPanel={() => setShowDbDrawer(true)}
              onChooseModalidad={(mod) => {
                setModalidad(mod);
                setMenuViewMode("categories");
                setScreen("menu");
              }}
            />
          )}

          {(screen === "menu" || screen === "cart" || screen === "payment") && (
            <>
              <TopStripesHeader
                title={
                  screen === "cart"
                    ? "TU CARRITO"
                    : screen === "payment"
                    ? "ORDEN"
                    : "MENÚ"
                }
                subtitle={screen === "payment" ? modalidad.nombre : undefined}
                showBack={
                  screen === "menu"
                    ? menuViewMode === "sections" || cart.length === 0
                    : true
                }
                hasCartItems={cart.length > 0}
                onCancelOrder={handleResetKiosk}
                onBack={handleHeaderBack}
                onOpenCoupon={() => setShowCouponModal(true)}
                onOpenCart={() => setScreen("cart")}
                onOpenDbPanel={() => setShowDbDrawer(true)}
                cartCount={cartCount}
                cartTotal={cartTotal}
                modalidadNombre={modalidad.nombre}
                cartAnimate={cartAnimate}
                activeRegion={activeRegion}
                activeMaquinaCodigo={activeMaquina.codigo}
                pendingSyncCount={pendingSyncCount}
                hideCouponAndCart={screen === "payment"}
              />

              <div className="flex-1">
                {screen === "menu" && (
                  <MenuView
                    categories={menuData.categories}
                    scrollContainerRef={scrollContainerRef}
                    viewMode={menuViewMode}
                    onChangeViewMode={setMenuViewMode}
                    onSelectProduct={(prod) =>
                      setWizardTarget({ product: prod, initialConfig: null })
                    }
                  />
                )}

                {screen === "cart" && (
                  <CartView
                    cart={cart}
                    upsellProducts={menuData.upsellProducts}
                    modalidadNombre={modalidad.nombre}
                    onUpdateQty={(key, delta) =>
                      setCart((prev) =>
                        prev
                          .map((it) =>
                            it.cartKey === key
                              ? { ...it, cantidad: it.cantidad + delta }
                              : it
                          )
                          .filter((it) => it.cantidad > 0)
                      )
                    }
                    onRemoveItem={(key) =>
                      setCart((prev) => prev.filter((it) => it.cartKey !== key))
                    }
                    onEditItem={(item) =>
                      setWizardTarget({
                        product: item.wizardProduct,
                        initialConfig: item,
                      })
                    }
                    onClearCart={() => setCart([])}
                    onContinueShopping={() => setScreen("menu")}
                    onQuickAddUpsell={handleQuickAddUpsell}
                    onCancelOrder={handleResetKiosk}
                    onGoToBilling={() => setShowBillingModal(true)}
                  />
                )}

                {screen === "payment" && (
                  <PaymentView
                    billing={billing}
                    metodosPago={config?.metodosPago}
                    onEditBilling={() => setShowBillingModal(true)}
                    onClearBillingToFinal={() =>
                      setBilling({
                        es_consumidor_final: true,
                        tipo_identificacion: "FINAL",
                        identificacion: "9999999999999",
                        nombre: "CONSUMIDOR FINAL",
                      })
                    }
                    onSelectPaymentMethod={handleSelectPaymentMethod}
                  />
                )}
              </div>
            </>
          )}

          {(screen === "processing" || screen === "success") && (
            <OrderProcessingAndSuccess
              phase={screen}
              orderResult={orderResult}
              isCash={lastPaymentIsCash}
              onResetKiosk={handleResetKiosk}
              onOpenDbPanel={() => setShowDbDrawer(true)}
            />
          )}
        </div>

        {/* Bottom Physical KFC Emblem */}
        <div className="hidden sm:flex items-center justify-center pt-1.5 text-white font-kfc-serif-italic text-lg tracking-wider">
          KFC
        </div>
      </div>

      {/* Modals */}
      {showCouponModal && (
        <CouponModal
          coupons={menuData.coupons}
          onClose={() => setShowCouponModal(false)}
          onCouponApplied={(coupon) => {
            setShowCouponModal(false);
            setWizardTarget({
              product: {
                id_producto: coupon.id_producto,
                nombre: coupon.name,
                descripcion: coupon.description,
                precio: coupon.price,
                imagen_url: coupon.imagen_url || coupon.image,
                wizard: coupon.wizard,
              },
              initialConfig: null,
            });
          }}
        />
      )}

      {wizardTarget && (
        <ProductWizardModal
          product={wizardTarget.product}
          initialConfig={wizardTarget.initialConfig}
          onClose={() => setWizardTarget(null)}
          onConfirm={handleConfirmWizardItem}
        />
      )}

      {showBillingModal && (
        <BillingModal
          initialBilling={billing}
          onClose={() => setShowBillingModal(false)}
          onUseConsumidorFinal={() => {
            setBilling({
              es_consumidor_final: true,
              tipo_identificacion: "FINAL",
              identificacion: "9999999999999",
              nombre: "CONSUMIDOR FINAL",
            });
            setShowBillingModal(false);
            setScreen("payment");
          }}
          onSaveBilling={(data) => {
            setBilling(data);
            setShowBillingModal(false);
            setScreen("payment");
          }}
        />
      )}

      <DistributedDbDrawer
        isOpen={showDbDrawer}
        onClose={() => setShowDbDrawer(false)}
        activeRegion={activeRegion}
        onSelectRegion={handleSelectRegion}
        maquinas={config?.maquinas}
        selectedMaquinaId={selectedMaquinaId}
        onSelectMaquina={setSelectedMaquinaId}
        onSyncCompleted={refreshSyncBadge}
      />
    </div>
  );
}
