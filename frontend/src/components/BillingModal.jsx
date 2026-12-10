import React, { useEffect, useState } from "react";
import { Info, X, Delete } from "lucide-react";
import { RedTopStripes } from "./TopStripesHeader";
import { api } from "../api";
import {
  validateBillingData,
  validateCedulaEcuador,
  validateRucEcuador,
} from "../utils/ecuadorValidators";

const EMAIL_DOMAINS = ["@gmail.com", "@hotmail.com", "@outlook.com", "@yahoo.com"];

const NUM_KEYS = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "BACK"];
const ALPHA_ROWS = [
  ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"],
  ["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P"],
  ["A", "S", "D", "F", "G", "H", "J", "K", "L", "-"],
  ["Z", "X", "C", "V", "B", "N", "M", "_", ".", "@", "BACK"],
];

export default function BillingModal({
  initialBilling,
  onClose,
  onUseConsumidorFinal,
  onSaveBilling,
}) {
  const hasCustomInitial =
    initialBilling && initialBilling.es_consumidor_final === false;

  const [tipo, setTipo] = useState(
    hasCustomInitial && initialBilling.tipo_identificacion === "RUC"
      ? "RUC"
      : "CEDULA"
  );
  const [identificacion, setIdentificacion] = useState(
    hasCustomInitial ? initialBilling.identificacion || "" : ""
  );
  const [nombre, setNombre] = useState(
    hasCustomInitial ? initialBilling.nombre || "" : ""
  );
  const [telefono, setTelefono] = useState(
    hasCustomInitial ? initialBilling.telefono || "" : ""
  );
  const [direccion, setDireccion] = useState(
    hasCustomInitial ? initialBilling.direccion || "" : ""
  );
  const [correo, setCorreo] = useState(
    hasCustomInitial ? initialBilling.correo || "" : ""
  );
  const [aceptoPrivacidad, setAceptoPrivacidad] = useState(false);
  const [activeField, setActiveField] = useState("identificacion");
  const [lookupBadge, setLookupBadge] = useState("");
  const [fieldErrors, setFieldErrors] = useState({});
  const [generalError, setGeneralError] = useState("");

  // Live lookup against dbo.CLIENTE in SQL Server only when a valid 10/13 digit Ecuador ID/RUC is entered
  useEffect(() => {
    const clean = identificacion.trim();
    const expectedLen = tipo === "RUC" ? 13 : 10;
    if (clean.length !== expectedLen) {
      setLookupBadge("");
      return;
    }

    const idRes =
      tipo === "RUC" ? validateRucEcuador(clean) : validateCedulaEcuador(clean);
    if (!idRes.valid) {
      setLookupBadge("");
      setFieldErrors((prev) => ({ ...prev, identificacion: idRes.message }));
      return;
    }

    setFieldErrors((prev) => {
      const next = { ...prev };
      delete next.identificacion;
      return next;
    });

    let cancelled = false;
    api
      .getClienteByIdentificacion(clean)
      .then((res) => {
        if (cancelled) return;
        if (res.found && res.cliente) {
          setNombre(res.cliente.nombre || "");
          setTelefono(res.cliente.telefono || "");
          setDireccion(res.cliente.direccion || "");
          setCorreo(res.cliente.correo || "");
          setFieldErrors({});
          setLookupBadge("Cliente encontrado en SQL Server");
        } else {
          setLookupBadge("Cédula/RUC válido · Se registrará como nuevo cliente");
        }
      })
      .catch(() => {});
    return () => {
      cancelled = true;
    };
  }, [identificacion, tipo]);

  const clearFieldError = (field) => {
    setFieldErrors((prev) => {
      if (!prev[field]) return prev;
      const next = { ...prev };
      delete next[field];
      return next;
    });
    setGeneralError("");
  };

  const handleIdentChange = (val) => {
    const digits = val.replace(/\D/g, "").slice(0, tipo === "RUC" ? 13 : 10);
    setIdentificacion(digits);
    clearFieldError("identificacion");
  };

  const handleTelChange = (val) => {
    const digits = val.replace(/\D/g, "").slice(0, 10);
    setTelefono(digits);
    clearFieldError("telefono");
  };

  const applyVirtualKey = (key) => {
    if (activeField === "identificacion") {
      const next =
        key === "BACK"
          ? identificacion.slice(0, -1)
          : `${identificacion}${key}`.replace(/\D/g, "").slice(0, tipo === "RUC" ? 13 : 10);
      setIdentificacion(next);
      clearFieldError("identificacion");
      return;
    }
    if (activeField === "telefono") {
      const next =
        key === "BACK"
          ? telefono.slice(0, -1)
          : `${telefono}${key}`.replace(/\D/g, "").slice(0, 10);
      setTelefono(next);
      clearFieldError("telefono");
      return;
    }

    const map = {
      nombre: [nombre, setNombre],
      direccion: [direccion, setDireccion],
      correo: [correo, setCorreo],
    };
    const [val, setter] = map[activeField] || map.nombre;
    clearFieldError(activeField);
    if (key === "BACK") {
      setter(val.slice(0, -1));
    } else if (key === "SPACE") {
      if (activeField !== "correo") setter(val + " ");
    } else {
      const charToAdd = activeField === "correo" ? key.toLowerCase() : key;
      setter(val + charToAdd);
    }
  };

  const appendDomain = (dom) => {
    const base = correo.split("@")[0].trim();
    setCorreo(`${base}${dom}`);
    clearFieldError("correo");
  };

  const handleSubmit = (e) => {
    e.preventDefault();
    setGeneralError("");

    const candidate = {
      tipo_identificacion: tipo,
      identificacion: identificacion.trim(),
      nombre: nombre.trim(),
      telefono: telefono.trim(),
      direccion: direccion.trim(),
      correo: correo.trim(),
    };

    const result = validateBillingData(candidate);
    if (!result.valid) {
      setFieldErrors(result.errors);
      setGeneralError(result.firstError);
      return;
    }

    if (!aceptoPrivacidad) {
      setGeneralError("Debes aceptar las políticas de privacidad para continuar.");
      return;
    }

    setFieldErrors({});
    onSaveBilling({
      es_consumidor_final: false,
      tipo_identificacion: tipo,
      identificacion: candidate.identificacion,
      nombre: candidate.nombre.toUpperCase(),
      telefono: candidate.telefono,
      direccion: candidate.direccion,
      correo: candidate.correo.toLowerCase(),
    });
  };

  const isNumericField =
    activeField === "identificacion" || activeField === "telefono";

  return (
    <div className="fixed inset-0 z-50 bg-black/55 backdrop-blur-[2px] flex items-end sm:items-center justify-center p-0 sm:p-4">
      <div className="bg-white w-full max-w-[38rem] rounded-t-3xl sm:rounded-3xl shadow-2xl overflow-hidden animate-kfc-modal max-h-[95dvh] flex flex-col">
        <RedTopStripes />

        <div className="px-5 pt-2 pb-4 overflow-y-auto flex-1">
          <div className="flex items-center justify-between mb-3">
            <h2 className="font-kfc-stripes text-2xl sm:text-3xl text-[#202124] uppercase">
              DATOS DE FACTURACIÓN
            </h2>
            <button
              type="button"
              onClick={onClose}
              className="w-9 h-9 rounded-full hover:bg-neutral-100 flex items-center justify-center text-neutral-600 cursor-pointer"
            >
              <X className="w-5 h-5" />
            </button>
          </div>

          <div className="bg-[#EFEBE4] rounded-xl p-3 flex items-start gap-2.5 text-xs text-neutral-700 mb-4">
            <Info className="w-4 h-4 text-neutral-600 shrink-0 mt-0.5" />
            <span>
              Por disposición del SRI, las facturas a Consumidor Final no pueden
              ser anuladas ni se reversan los pagos.
            </span>
          </div>

          <div className="grid grid-cols-2 bg-[#F3F2EF] p-1 rounded-full mb-4">
            {["CEDULA", "RUC"].map((t) => (
              <button
                key={t}
                type="button"
                onClick={() => {
                  setTipo(t);
                  setIdentificacion("");
                  setLookupBadge("");
                  clearFieldError("identificacion");
                  setActiveField("identificacion");
                }}
                className={`py-2.5 rounded-full text-xs sm:text-sm font-bold transition cursor-pointer ${
                  tipo === t
                    ? "bg-[#1F242A] text-white shadow-sm"
                    : "text-neutral-600 hover:text-black"
                }`}
              >
                {t}
              </button>
            ))}
          </div>

          <form onSubmit={handleSubmit} noValidate className="space-y-3">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <div>
                <label className="block text-[11px] font-bold uppercase text-neutral-600 mb-1">
                  {tipo} (Ecuador)
                </label>
                <input
                  type="text"
                  inputMode="numeric"
                  maxLength={tipo === "RUC" ? 13 : 10}
                  value={identificacion}
                  onFocus={() => setActiveField("identificacion")}
                  onChange={(e) => handleIdentChange(e.target.value)}
                  placeholder={tipo === "RUC" ? "Ej: 1790016919001" : "Ej: 1710034065"}
                  className={`w-full bg-[#EFEBE4]/70 border rounded-lg px-3 py-2 text-sm font-semibold placeholder:text-neutral-400 placeholder:font-normal focus:outline-none ${
                    fieldErrors.identificacion
                      ? "border-[#E4002B] bg-red-50/40"
                      : "border-neutral-200 focus:border-[#E4002B]"
                  }`}
                />
                {fieldErrors.identificacion ? (
                  <p className="text-[11px] font-semibold text-[#E4002B] mt-1">
                    {fieldErrors.identificacion}
                  </p>
                ) : (
                  lookupBadge && (
                    <p className="text-[10px] font-bold text-emerald-700 mt-1">
                      {lookupBadge}
                    </p>
                  )
                )}
              </div>

              <div>
                <label className="block text-[11px] font-bold uppercase text-neutral-600 mb-1">
                  Nombre o Razón Social
                </label>
                <input
                  type="text"
                  value={nombre}
                  onFocus={() => setActiveField("nombre")}
                  onChange={(e) => {
                    setNombre(e.target.value);
                    clearFieldError("nombre");
                  }}
                  placeholder="Ej: Juan Carlos Pérez"
                  className={`w-full bg-[#EFEBE4]/70 border rounded-lg px-3 py-2 text-sm font-semibold placeholder:text-neutral-400 placeholder:font-normal focus:outline-none ${
                    fieldErrors.nombre
                      ? "border-[#E4002B] bg-red-50/40"
                      : "border-neutral-200 focus:border-[#E4002B]"
                  }`}
                />
                {fieldErrors.nombre && (
                  <p className="text-[11px] font-semibold text-[#E4002B] mt-1">
                    {fieldErrors.nombre}
                  </p>
                )}
              </div>

              <div>
                <label className="block text-[11px] font-bold uppercase text-neutral-600 mb-1">
                  Teléfono (Ecuador)
                </label>
                <input
                  type="text"
                  inputMode="numeric"
                  maxLength={10}
                  value={telefono}
                  onFocus={() => setActiveField("telefono")}
                  onChange={(e) => handleTelChange(e.target.value)}
                  placeholder="Ej: 0991234567"
                  className={`w-full bg-[#EFEBE4]/70 border rounded-lg px-3 py-2 text-sm font-semibold placeholder:text-neutral-400 placeholder:font-normal focus:outline-none ${
                    fieldErrors.telefono
                      ? "border-[#E4002B] bg-red-50/40"
                      : "border-neutral-200 focus:border-[#E4002B]"
                  }`}
                />
                {fieldErrors.telefono && (
                  <p className="text-[11px] font-semibold text-[#E4002B] mt-1">
                    {fieldErrors.telefono}
                  </p>
                )}
              </div>

              <div>
                <label className="block text-[11px] font-bold uppercase text-neutral-600 mb-1">
                  Dirección
                </label>
                <input
                  type="text"
                  value={direccion}
                  onFocus={() => setActiveField("direccion")}
                  onChange={(e) => {
                    setDireccion(e.target.value);
                    clearFieldError("direccion");
                  }}
                  placeholder="Ej: Av. Amazonas y Naciones Unidas"
                  className={`w-full bg-[#EFEBE4]/70 border rounded-lg px-3 py-2 text-sm font-semibold placeholder:text-neutral-400 placeholder:font-normal focus:outline-none ${
                    fieldErrors.direccion
                      ? "border-[#E4002B] bg-red-50/40"
                      : "border-neutral-200 focus:border-[#E4002B]"
                  }`}
                />
                {fieldErrors.direccion && (
                  <p className="text-[11px] font-semibold text-[#E4002B] mt-1">
                    {fieldErrors.direccion}
                  </p>
                )}
              </div>
            </div>

            <div>
              <label className="block text-[11px] font-bold uppercase text-neutral-600 mb-1">
                Correo Electrónico
              </label>
              <input
                type="email"
                value={correo}
                onFocus={() => setActiveField("correo")}
                onChange={(e) => {
                  setCorreo(e.target.value);
                  clearFieldError("correo");
                }}
                placeholder="Ej: nombre@gmail.com"
                className={`w-full bg-[#EFEBE4]/70 border rounded-lg px-3 py-2 text-sm font-semibold placeholder:text-neutral-400 placeholder:font-normal focus:outline-none ${
                  fieldErrors.correo
                    ? "border-[#E4002B] bg-red-50/40"
                    : "border-neutral-200 focus:border-[#E4002B]"
                }`}
              />
              {fieldErrors.correo && (
                <p className="text-[11px] font-semibold text-[#E4002B] mt-1">
                  {fieldErrors.correo}
                </p>
              )}
              <div className="flex flex-wrap gap-1.5 mt-2">
                {EMAIL_DOMAINS.map((dom) => (
                  <button
                    key={dom}
                    type="button"
                    onClick={() => appendDomain(dom)}
                    className="px-2.5 py-1 rounded-full bg-neutral-100 hover:bg-neutral-200 text-[11px] font-semibold text-neutral-700 cursor-pointer"
                  >
                    {dom}
                  </button>
                ))}
              </div>
            </div>

            <label className="flex items-center gap-2 text-xs text-neutral-700 pt-1 cursor-pointer">
              <input
                type="checkbox"
                checked={aceptoPrivacidad}
                onChange={(e) => {
                  setAceptoPrivacidad(e.target.checked);
                  setGeneralError("");
                }}
                className="w-4 h-4 accent-[#E4002B]"
              />
              <span>
                He leído y acepto las{" "}
                <span className="underline font-semibold">
                  políticas de privacidad
                </span>
              </span>
            </label>

            {generalError && (
              <div className="p-2.5 rounded-lg bg-red-50 border border-red-200 text-[#E4002B] text-xs font-semibold">
                {generalError}
              </div>
            )}

            <div className="grid grid-cols-2 gap-3 pt-2">
              <button
                type="button"
                onClick={onUseConsumidorFinal}
                className="py-3 px-3 rounded-full bg-[#F3F2EF] hover:bg-neutral-200 text-[#202124] text-xs sm:text-sm font-bold cursor-pointer"
              >
                Factura con consumidor final
              </button>
              <button
                type="submit"
                className="py-3 px-3 rounded-full bg-[#E4002B] hover:bg-[#c50025] text-white text-xs sm:text-sm font-bold shadow cursor-pointer"
              >
                Guardar datos de facturación
              </button>
            </div>
          </form>
        </div>

        {/* Integrated On-Screen Touch Keyboard */}
        <div className="bg-[#ECECEC] border-t border-neutral-300 px-3 py-3 select-none">
          {isNumericField ? (
            <div className="grid grid-cols-3 gap-2 max-w-sm mx-auto">
              {NUM_KEYS.map((k) => (
                <button
                  key={k}
                  type="button"
                  onClick={() => applyVirtualKey(k)}
                  className="bg-white hover:bg-neutral-100 active:scale-95 rounded-xl py-3 text-base font-bold text-[#202124] shadow-sm flex items-center justify-center cursor-pointer"
                >
                  {k === "BACK" ? <Delete className="w-5 h-5" /> : k}
                </button>
              ))}
            </div>
          ) : (
            <div className="space-y-1.5 max-w-md mx-auto">
              {ALPHA_ROWS.map((row, ri) => (
                <div key={ri} className="flex justify-center gap-1">
                  {row.map((k) => (
                    <button
                      key={k}
                      type="button"
                      onClick={() => applyVirtualKey(k)}
                      className="flex-1 bg-white hover:bg-neutral-100 active:scale-95 rounded-lg py-2 text-xs sm:text-sm font-bold text-[#202124] shadow-sm flex items-center justify-center cursor-pointer"
                    >
                      {k === "BACK" ? <Delete className="w-4 h-4" /> : k}
                    </button>
                  ))}
                </div>
              ))}
              <button
                type="button"
                onClick={() => applyVirtualKey("SPACE")}
                className="w-full bg-white hover:bg-neutral-100 rounded-lg py-2 text-xs font-bold text-neutral-600 shadow-sm cursor-pointer"
              >
                ESPACIO
              </button>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
