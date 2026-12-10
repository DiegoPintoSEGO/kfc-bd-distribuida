function isAllSameDigits(str) {
  return /^(\d)\1+$/.test(str);
}

function validateProvince(code2) {
  const prov = Number(code2);
  return (prov >= 1 && prov <= 24) || prov === 30;
}

function validateCedulaEcuador(raw) {
  const ced = String(raw || "").trim();
  if (!/^\d{10}$/.test(ced)) {
    return { valid: false, message: "La cédula debe tener exactamente 10 dígitos numéricos." };
  }
  if (isAllSameDigits(ced)) {
    return { valid: false, message: "La cédula ingresada no es válida." };
  }
  if (!validateProvince(ced.slice(0, 2))) {
    return { valid: false, message: "Código de provincia inválido en la cédula (debe ser 01–24 o 30)." };
  }
  const third = Number(ced[2]);
  if (third > 5) {
    return { valid: false, message: "El tercer dígito de la cédula debe estar entre 0 y 5." };
  }

  const coef = [2, 1, 2, 1, 2, 1, 2, 1, 2];
  let sum = 0;
  for (let i = 0; i < 9; i++) {
    let prod = Number(ced[i]) * coef[i];
    if (prod >= 10) prod -= 9;
    sum += prod;
  }
  const check = (10 - (sum % 10)) % 10;
  if (check !== Number(ced[9])) {
    return { valid: false, message: "Cédula ecuatoriana inválida (dígito verificador incorrecto)." };
  }
  return { valid: true };
}

function validateRucEcuador(raw) {
  const ruc = String(raw || "").trim();
  if (!/^\d{13}$/.test(ruc)) {
    return { valid: false, message: "El RUC debe tener exactamente 13 dígitos numéricos." };
  }
  if (ruc === "9999999999999" || isAllSameDigits(ruc)) {
    return { valid: false, message: "Ingresa un RUC real válido (no Consumidor Final)." };
  }
  if (!validateProvince(ruc.slice(0, 2))) {
    return { valid: false, message: "Código de provincia inválido en el RUC (01–24 o 30)." };
  }

  const third = Number(ruc[2]);
  if (third >= 0 && third <= 5) {
    if (ruc.slice(10, 13) === "000") {
      return { valid: false, message: "El código de establecimiento del RUC no puede ser 000." };
    }
    const cedRes = validateCedulaEcuador(ruc.slice(0, 10));
    if (!cedRes.valid) {
      return { valid: false, message: "RUC de persona natural inválido (cédula base incorrecta)." };
    }
    return { valid: true };
  }

  if (third === 9) {
    if (ruc.slice(10, 13) === "000") {
      return { valid: false, message: "El establecimiento del RUC societario no puede ser 000." };
    }
    const coef = [4, 3, 2, 7, 6, 5, 4, 3, 2];
    let sum = 0;
    for (let i = 0; i < 9; i++) sum += Number(ruc[i]) * coef[i];
    const rem = sum % 11;
    const check = rem === 0 ? 0 : 11 - rem;
    if (check === 10 || check !== Number(ruc[9])) {
      return { valid: false, message: "RUC de sociedad privada inválido (dígito verificador incorrecto)." };
    }
    return { valid: true };
  }

  if (third === 6) {
    if (ruc.slice(9, 13) === "0000") {
      return { valid: false, message: "El establecimiento del RUC público no puede ser 0000." };
    }
    const coef = [3, 2, 7, 6, 5, 4, 3, 2];
    let sum = 0;
    for (let i = 0; i < 8; i++) sum += Number(ruc[i]) * coef[i];
    const rem = sum % 11;
    const check = rem === 0 ? 0 : 11 - rem;
    if (check === 10 || check !== Number(ruc[8])) {
      return { valid: false, message: "RUC de entidad pública inválido (dígito verificador incorrecto)." };
    }
    return { valid: true };
  }

  return { valid: false, message: "El tercer dígito del RUC ecuatoriano no es válido." };
}

function validateTelefonoEcuador(raw) {
  const tel = String(raw || "").trim();
  if (!/^\d+$/.test(tel)) {
    return { valid: false, message: "El teléfono debe contener solo números." };
  }
  if (/^09(\d)\1{7}$/.test(tel) || /^0[2-7](\d)\1{6}$/.test(tel)) {
    return { valid: false, message: "Ingresa un número de teléfono real de Ecuador." };
  }
  const isMobile = /^09\d{8}$/.test(tel);
  const isLandline = /^0[2-7]\d{7}$/.test(tel);
  if (!isMobile && !isLandline) {
    return {
      valid: false,
      message: "Teléfono inválido. Usa celular de 10 dígitos (09XXXXXXXX) o fijo de 9 dígitos (02–07).",
    };
  }
  return { valid: true };
}

function validateEmail(raw) {
  const email = String(raw || "").trim();
  if (!email || email.includes("..")) {
    return { valid: false, message: "Ingresa un correo electrónico válido." };
  }
  if (!/^[a-zA-Z0-9._%+-]{2,}@[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)*\.[a-zA-Z]{2,10}$/.test(email)) {
    return { valid: false, message: "Formato de correo electrónico inválido (ej: nombre@gmail.com)." };
  }
  return { valid: true };
}

function validateBillingData(cliente = {}) {
  const errors = {};
  const tipo = String(cliente.tipo_identificacion || "CEDULA").toUpperCase();
  const ident = String(cliente.identificacion || "").trim();
  const nombre = String(cliente.nombre || "").trim();
  const telefono = String(cliente.telefono || "").trim();
  const direccion = String(cliente.direccion || "").trim();
  const correo = String(cliente.correo || "").trim();

  const idCheck = tipo === "RUC" ? validateRucEcuador(ident) : validateCedulaEcuador(ident);
  if (!idCheck.valid) errors.identificacion = idCheck.message;

  if (nombre.length < 3 || !/[a-zA-ZáéíóúÁÉÍÓÚñÑ]/.test(nombre)) {
    errors.nombre = "Ingresa un nombre o razón social válido (mínimo 3 caracteres).";
  }

  const telCheck = validateTelefonoEcuador(telefono);
  if (!telCheck.valid) errors.telefono = telCheck.message;

  if (direccion.length < 5) {
    errors.direccion = "Ingresa una dirección válida (mínimo 5 caracteres).";
  }

  const mailCheck = validateEmail(correo);
  if (!mailCheck.valid) errors.correo = mailCheck.message;

  return {
    valid: Object.keys(errors).length === 0,
    errors,
    firstError: Object.values(errors)[0] || "",
  };
}

module.exports = {
  validateCedulaEcuador,
  validateRucEcuador,
  validateTelefonoEcuador,
  validateEmail,
  validateBillingData,
};
