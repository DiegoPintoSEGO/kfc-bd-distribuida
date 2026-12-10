import React, { useEffect, useRef, useState } from "react";
import { LayoutGrid, ListOrdered } from "lucide-react";

/**
 * Animated Section Title that horizontally slides as the user scrolls
 * ("cada inicio de las secciones, por ejemplo lo de Chicky Lunch y lo de Cyber Monday,
 *  se mueve cada vez que se scrollea").
 */
function ScrollMovingSectionHeader({ title, scrollContainerRef }) {
  const headerRef = useRef(null);
  const [offsetX, setOffsetX] = useState(0);

  useEffect(() => {
    const container = scrollContainerRef?.current;
    if (!container) return;

    let rafId = null;
    const updatePosition = () => {
      if (!headerRef.current || !container) return;
      const cRect = container.getBoundingClientRect();
      const hRect = headerRef.current.getBoundingClientRect();

      // Normalized progress (-1 to +1) as the section header moves through viewport
      const centerDelta = (hRect.top - cRect.top) / Math.max(1, cRect.height);
      const clamped = Math.max(-0.6, Math.min(1.1, centerDelta));
      // Smoothly glide horizontally from +45px to -110px while scrolling down
      const shift = Math.round((0.35 - clamped) * 120);
      setOffsetX(shift);
    };

    const onScroll = () => {
      if (rafId) cancelAnimationFrame(rafId);
      rafId = requestAnimationFrame(updatePosition);
    };

    updatePosition();
    container.addEventListener("scroll", onScroll, { passive: true });
    window.addEventListener("resize", onScroll, { passive: true });

    return () => {
      container.removeEventListener("scroll", onScroll);
      window.removeEventListener("resize", onScroll);
      if (rafId) cancelAnimationFrame(rafId);
    };
  }, [scrollContainerRef]);

  return (
    <div ref={headerRef} className="pt-4 pb-2 overflow-hidden">
      <div className="h-[3px] w-28 bg-[#E4002B] rounded-full mb-2" />
      <h2
        style={{ transform: `translate3d(${offsetX}px, 0, 0)` }}
        className="font-kfc-stripes text-4xl sm:text-6xl text-[#E4002B] uppercase whitespace-nowrap leading-none will-change-transform transition-transform duration-75 ease-out select-none"
      >
        {title}
      </h2>
    </div>
  );
}

function ProductCard({ product, onSelect }) {
  const hasDiscount =
    product.precio_anterior && product.precio_anterior > product.precio;
  const isBestSeller = product.badge === "EL MAS VENDIDO";
  const isDoom = product.badge === "AVENGERS DOOMSDAY";
  const isLowerPrice = product.badge === "AHORA A MENOR PRECIO";
  const isNew = product.badge === "NUEVO";
  const isPctOff = product.badge && product.badge.includes("OFF");

  return (
    <button
      type="button"
      onClick={() => onSelect(product)}
      className="group text-left bg-white rounded-xl p-2.5 flex flex-col justify-between transition-all hover:shadow-md active:scale-[0.98] cursor-pointer"
    >
      <div>
        {/* Product Image Container with Authentic KFC Badges & Frames */}
        <div
          className={`relative aspect-square w-full rounded-lg bg-white flex items-center justify-center overflow-hidden mb-2.5 p-2 ${
            isBestSeller ? "kfc-red-card-frame" : "border border-neutral-100"
          }`}
        >
          {isBestSeller && (
            <div className="absolute top-1.5 left-1.5 z-10 bg-white/95 px-2 py-0.5 rounded shadow-sm border border-red-200">
              <span className="font-kfc-serif-italic text-[10px] sm:text-xs text-[#E4002B] font-black leading-none block">
                EL MÁS
              </span>
              <span className="text-[8px] font-bold text-[#202124] tracking-wider block">
                VENDIDO
              </span>
            </div>
          )}

          {isDoom && (
            <div className="absolute top-1.5 left-1.5 z-10 bg-emerald-600 text-white px-2 py-0.5 rounded text-[9px] font-black tracking-wider uppercase shadow-sm">
              DOOMSDAY
            </div>
          )}

          {isLowerPrice && (
            <div className="absolute top-1.5 left-1.5 z-10 -rotate-6 border-2 border-[#E4002B] bg-white text-[#E4002B] px-2 py-0.5 rounded-full text-[9px] font-black uppercase shadow-sm">
              A MENOR PRECIO
            </div>
          )}

          {isNew && (
            <div className="absolute top-1.5 left-1.5 z-10 bg-[#5C2D18] text-white px-2 py-0.5 rounded-full text-[10px] font-black uppercase shadow-sm">
              NUEVO
            </div>
          )}

          <img
            src={product.imagen_url}
            alt={product.nombre}
            loading="lazy"
            className="w-full h-full object-contain group-hover:scale-105 transition-transform duration-300"
          />
        </div>

        {/* Discount Pill matching Cyber Monday / Ruster screenshot */}
        {(isPctOff || hasDiscount) && (
          <div className="inline-flex items-center gap-1 border border-[#E4002B] text-[#E4002B] rounded-md px-2 py-0.5 text-[11px] font-bold mb-1.5">
            <span className="w-4 h-4 rounded-full bg-[#E4002B] text-white inline-flex items-center justify-center text-[9px]">
              %
            </span>
            <span>
              {isPctOff
                ? product.badge
                : `-${Math.round(
                    ((product.precio_anterior - product.precio) /
                      product.precio_anterior) *
                      100
                  )}% OFF`}
            </span>
          </div>
        )}

        {/* Product Name in Official KFC Heavy Italic */}
        <h3 className="font-kfc-serif-italic text-sm sm:text-[15px] text-[#202124] uppercase leading-tight line-clamp-2">
          {product.nombre}
        </h3>

        {/* Description in KFC Light Uppercase */}
        <p className="font-kfc-light text-[11px] text-neutral-500 uppercase leading-snug mt-1 line-clamp-2">
          {product.descripcion}
        </p>
      </div>

      {/* Price Row */}
      <div className="mt-2.5 flex items-baseline gap-2">
        <span
          className={`text-sm sm:text-base font-bold ${
            hasDiscount ? "text-[#E4002B]" : "text-[#202124]"
          }`}
        >
          $ {Number(product.precio || 0).toFixed(2)}
        </span>
        {hasDiscount && (
          <span className="text-xs text-neutral-400 line-through font-medium">
            $ {Number(product.precio_anterior).toFixed(2)}
          </span>
        )}
      </div>
    </button>
  );
}

export default function MenuView({
  categories = [],
  scrollContainerRef,
  onSelectProduct,
  viewMode: controlledViewMode,
  onChangeViewMode,
}) {
  const [internalViewMode, setInternalViewMode] = useState("categories");
  const viewMode = controlledViewMode ?? internalViewMode;
  const setViewMode = (mode) => {
    if (onChangeViewMode) onChangeViewMode(mode);
    else setInternalViewMode(mode);
  };
  const [activeSlug, setActiveSlug] = useState(categories[0]?.slug || "menu-doom");
  const tabsBarRef = useRef(null);

  const visibleSections = categories.filter(
    (c) => (c.productos && c.productos.length > 0) || c.slug === "rewards"
  );

  // Sync active tab with scroll position using IntersectionObserver
  useEffect(() => {
    if (viewMode !== "sections") return;
    const container = scrollContainerRef?.current;
    if (!container) return;

    const observer = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (entry.isIntersecting) {
            const slug = entry.target.getAttribute("data-section-slug");
            if (slug) setActiveSlug(slug);
          }
        }
      },
      {
        root: container,
        rootMargin: "-10% 0px -70% 0px",
        threshold: 0.05,
      }
    );

    const els = container.querySelectorAll("[data-section-slug]");
    els.forEach((el) => observer.observe(el));

    return () => observer.disconnect();
  }, [viewMode, visibleSections.length, scrollContainerRef]);

  const scrollToCategory = (slug) => {
    setActiveSlug(slug);
    if (viewMode !== "sections") {
      setViewMode("sections");
      setTimeout(() => {
        const el = document.getElementById(`sec-${slug}`);
        if (el) el.scrollIntoView({ behavior: "smooth", block: "start" });
      }, 80);
    } else {
      const el = document.getElementById(`sec-${slug}`);
      if (el) el.scrollIntoView({ behavior: "smooth", block: "start" });
    }
  };

  return (
    <div className="bg-white min-h-full">
      {/* Sub-navigation bar: Categorías Grid vs Catálogo Continuo */}
      <div className="px-4 sm:px-6 pt-3 pb-2 flex items-center justify-between gap-3 border-b border-neutral-100">
        <span className="font-kfc-sans text-xs sm:text-sm font-bold tracking-wider uppercase text-[#202124]">
          {viewMode === "categories" ? "CATEGORÍAS" : "EXPLORAR MENÚ"}
        </span>

        <div className="inline-flex bg-[#F3F2EF] p-1 rounded-full">
          <button
            type="button"
            onClick={() => setViewMode("categories")}
            className={`inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-bold transition cursor-pointer ${
              viewMode === "categories"
                ? "bg-[#202124] text-white shadow-sm"
                : "text-neutral-600 hover:text-black"
            }`}
          >
            <LayoutGrid className="w-3.5 h-3.5" />
            <span>Categorías</span>
          </button>
          <button
            type="button"
            onClick={() => setViewMode("sections")}
            className={`inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-bold transition cursor-pointer ${
              viewMode === "sections"
                ? "bg-[#E4002B] text-white shadow-sm"
                : "text-neutral-600 hover:text-black"
            }`}
          >
            <ListOrdered className="w-3.5 h-3.5" />
            <span>Menú Completo</span>
          </button>
        </div>
      </div>

      {/* MODE 1: KIOSK CATEGORIES GRID (Screenshot 1) */}
      {viewMode === "categories" && (
        <div className="p-4 sm:p-6 animate-kfc-fade">
          <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 sm:gap-4">
            {categories.map((cat) => (
              <button
                key={cat.slug}
                type="button"
                onClick={() => scrollToCategory(cat.slug)}
                className="group flex flex-col text-left cursor-pointer"
              >
                <div className="w-full aspect-square rounded-lg bg-white overflow-hidden kfc-red-card-frame flex items-center justify-center p-1.5 group-hover:shadow-md transition-transform group-hover:-translate-y-0.5">
                  <img
                    src={cat.imagen_url}
                    alt={cat.nombre}
                    loading="lazy"
                    className="w-full h-full object-contain group-hover:scale-105 transition-transform duration-300"
                  />
                </div>
                <span className="mt-2 font-kfc-serif-italic text-xs sm:text-sm text-[#202124] uppercase leading-tight line-clamp-2 px-0.5">
                  {cat.nombre}
                </span>
              </button>
            ))}
          </div>

          {/* Quick CTA to jump into scrolling sections */}
          <div className="mt-8 text-center">
            <button
              type="button"
              onClick={() => setViewMode("sections")}
              className="inline-flex items-center gap-2 bg-[#E4002B] hover:bg-[#c50025] text-white px-7 py-3 rounded-full text-sm font-bold shadow-sm transition active:scale-95 cursor-pointer"
            >
              Ver todo el catálogo con desplazamiento →
            </button>
          </div>
        </div>
      )}

      {/* MODE 2: CONTINUOUS SCROLLABLE MENU WITH STICKY TABS & MOVING SECTION HEADERS */}
      {viewMode === "sections" && (
        <div>
          {/* Sticky Scrollable Category Tabs */}
          <div className="sticky top-[102px] sm:top-[110px] z-20 bg-white/95 backdrop-blur border-b border-neutral-200 px-3">
            <ul
              ref={tabsBarRef}
              className="flex items-center gap-4 overflow-x-auto no-scrollbar py-0.5"
            >
              {visibleSections.map((sec) => {
                const isActive = activeSlug === sec.slug;
                return (
                  <li key={sec.slug} className="shrink-0">
                    <button
                      type="button"
                      onClick={() => scrollToCategory(sec.slug)}
                      className={`relative py-2.5 px-1 text-xs font-bold uppercase tracking-wide whitespace-nowrap transition cursor-pointer ${
                        isActive
                          ? "text-[#E4002B]"
                          : "text-neutral-600 hover:text-black"
                      }`}
                    >
                      {sec.nombre}
                      {isActive && (
                        <span className="absolute bottom-0 left-0 right-0 h-[3px] bg-[#E4002B] rounded-t-full" />
                      )}
                    </button>
                  </li>
                );
              })}
            </ul>
          </div>

          {/* All Sections */}
          <div className="px-4 sm:px-6 pb-16 space-y-8">
            {visibleSections.map((sec) => (
              <section
                key={sec.slug}
                id={`sec-${sec.slug}`}
                data-section-slug={sec.slug}
                className="scroll-mt-40"
              >
                <ScrollMovingSectionHeader
                  title={sec.nombre}
                  scrollContainerRef={scrollContainerRef}
                />

                {sec.productos && sec.productos.length > 0 ? (
                  <div className="mt-2 grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 gap-3 sm:gap-4">
                    {sec.productos.map((prod) => (
                      <ProductCard
                        key={`${sec.slug}-${prod.id_producto}`}
                        product={prod}
                        onSelect={onSelectProduct}
                      />
                    ))}
                  </div>
                ) : (
                  <div className="mt-2 rounded-2xl bg-[#E4002B] text-white p-5 flex items-center justify-between gap-4">
                    <div>
                      <div className="font-kfc-stripes text-2xl uppercase">
                        KFC REWARDS · YO INVITO
                      </div>
                      <p className="text-xs sm:text-sm opacity-90 mt-1">
                        Escanea tu cupón desde la app de KFC usando el botón superior "Aplicar Cupón".
                      </p>
                    </div>
                    <img
                      src={sec.imagen_url}
                      alt={sec.nombre}
                      className="w-20 h-20 object-contain rounded-lg bg-white/10 p-1"
                    />
                  </div>
                )}
              </section>
            ))}
          </div>
        </div>
      )}
    </div>
  );
}
