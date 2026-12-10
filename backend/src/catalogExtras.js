const fs = require("fs");
const path = require("path");

const seedPath = path.join(__dirname, "data", "kfcCatalogSeed.json");
const seedData = fs.existsSync(seedPath)
  ? JSON.parse(fs.readFileSync(seedPath, "utf8"))
  : { categories: [], products: [], wizardQuestions: [], extrasImages: {} };

const WIZARD_STEPS_TEMPLATE = {
  mejoraCombo: {
    id: "mejora",
    title: "Mejora tu combo",
    subtitle: "Puede seleccionar hasta 2 opciones",
    badge: "Extras",
    min: 0,
    max: 2,
    type: "multi",
    options: [
      {
        id: "ext-22oz",
        codigoExterno: "KFC-EXT-22OZ",
        name: "AGRANDA A VASO 22 ONZ",
        description: "AGRANDA TU BEBIDA A VASO DE 22 ONZAS",
        price: 0.70,
        image: "/images/extras/sabor-de-bebida-pepsi-black.webp",
      },
      {
        id: "ext-mega",
        codigoExterno: "KFC-EXT-MEGA",
        name: "MEGA AGRANDADO",
        description: "AGRANDA PAPA REG. A GDE. Y BEBIDA DE 12 OZ. A 22 OZ.",
        price: 1.50,
        image: "/images/extras/mejora-tu-combo-mega-agrandado.webp",
      },
      {
        id: "ext-aros",
        codigoExterno: "KFC-EXT-AROS",
        name: "CAMBIO PAPAS X AROS DE CEBOLLA X5",
        description: "CAMBIA TUS PAPAS POR 5 AROS DE CEBOLLA",
        price: 0.99,
        image: "/images/products/276964-aros-de-cebolla-x-5.webp",
      },
    ],
  },
  tipoReceta: {
    id: "receta",
    title: "Elige tipo de receta",
    subtitle: "Es necesario elegir una",
    min: 1,
    max: 1,
    type: "single",
    options: [
      {
        id: "rec-original",
        name: "Original",
        description: "Receta secreta con 11 hierbas y especias",
        price: 0,
        image: "/images/extras/elige-tipo-de-receta-original.webp",
      },
      {
        id: "rec-crispy",
        name: "Crispy",
        description: "Extra crujiente por fuera y jugoso por dentro",
        price: 0,
        image: "/images/extras/elige-tipo-de-receta-crispy.webp",
      },
      {
        id: "rec-mitad",
        name: "MITAD ORIGINAL / CRISPY",
        description: "Combina lo mejor de ambas recetas",
        price: 0,
        image: "/images/products/258279-parte-y-comparte-5-presas.webp",
      },
    ],
  },
  complementaFestin: {
    id: "complementos",
    title: "Complementa tu festín",
    subtitle: "Puede seleccionar hasta 7 opciones",
    badge: "Extras",
    min: 0,
    max: 7,
    type: "multi",
    options: [
      {
        id: "comp-ensalada",
        name: "ENSALADA DE COL GR.",
        description: "ENSALADA DE COL GRANDE",
        price: 2.50,
        image: "/images/extras/complementa-tu-orden-con-ensalada-de-col-gr.webp",
      },
      {
        id: "comp-papa-gde",
        name: "PAPA FRITA GRANDE",
        description: "PAPA FRITA GRANDE",
        price: 2.50,
        image: "/images/extras/complementa-tu-orden-con-papa-frita-grande.webp",
      },
      {
        id: "comp-hot-wings",
        name: "12A HOT WINGS 12 UNIDADES",
        description: "12 ALITAS PICANTES",
        price: 6.99,
        image: "/images/products/258253-6-alitas-picantes.webp",
      },
      {
        id: "comp-popcorn",
        name: "POP CORN GRANDE",
        description: "POP CORN GRANDE",
        price: 1.99,
        image: "/images/extras/complementa-tu-orden-con-pop-corn-grande.webp",
      },
      {
        id: "comp-avalancha",
        name: "AVALANCHA OREO EXTRA",
        description: "AVALANCHA OREO",
        price: 1.99,
        image: "/images/extras/complementa-tu-orden-con-avalancha-oreo-extra.webp",
      },
    ],
  },
  saboresBebida: {
    id: "bebidas",
    title: "Elija el sabor de tus bebidas",
    subtitle: "Seleccione sus sabores incluidos",
    min: 1,
    max: 2,
    type: "qty",
    options: [
      {
        id: "beb-agua",
        name: "CAMBIO VASO COLA X AGUA",
        price: 0,
        image: "/images/extras/sabor-de-bebida-cambio-vaso-cola-x-agua.webp",
      },
      {
        id: "beb-limon",
        name: "LIMON",
        price: 0,
        image: "/images/extras/sabor-de-bebida-limon.webp",
      },
      {
        id: "beb-fresa",
        name: "FRESA",
        price: 0,
        image: "/images/extras/sabor-de-bebida-fresa.webp",
      },
      {
        id: "beb-manzana",
        name: "Manzana",
        price: 0,
        image: "/images/extras/sabor-de-bebida-manzana.webp",
      },
      {
        id: "beb-pepsi",
        name: "NEGRA",
        price: 0,
        image: "/images/extras/sabor-de-bebida-pepsi-black.webp",
      },
      {
        id: "beb-senstea",
        name: "SENS TEA",
        price: 0,
        image: "/images/extras/sabor-de-bebida-sens-tea.webp",
      },
    ],
  },
};

const COUPONS_CATALOG = [
  {
    code: "KFC5PRESAS",
    codigoExterno: "KFC-CUPON-5P",
    name: "CUPON PARTE Y COMPARTE 5 PRESAS APP",
    description: "5 PRESAS + 2 PAPAS FRITAS REGULARES + 2 BEBIDAS PERSONALES",
    price: 9.50,
    oldPrice: 13.50,
    image: "/images/products/258279-parte-y-comparte-5-presas.webp",
    drinksRequired: 2,
  },
  {
    code: "CYBERVARIEDAD",
    codigoExterno: "KFC-CYBER-1",
    name: "FESTIN VARIEDAD APP",
    description: "7 PRESAS DE POLLO KFC + 6 ALITAS PICANTES + 1 POP CORN GRANDE + 1 PAPA FRITA GRANDE + 1 GASEOSA 1.5L",
    price: 18.40,
    oldPrice: 22.99,
    image: "/images/products/281246-festin-variedad.webp",
    drinksRequired: 1,
  },
  {
    code: "DOOMAPP",
    codigoExterno: "281253",
    name: "DOOM BIG BOX",
    description: "1 DOOM BURGER + 3 ALITAS PICANTES + 1 PAPA FRITA REG + 1 BEBIDA REG + 1 HELADO JR DE MORA",
    price: 7.50,
    oldPrice: 8.99,
    image: "/images/products/281253-doom-big-box.webp",
    drinksRequired: 1,
  },
];

function getDrinkRequirement(productName = "", description = "") {
  const txt = `${productName} ${description}`.toUpperCase();
  if (txt.includes("2 BEBIDAS") || txt.includes("PARTE Y COMPARTE") || txt.includes("2 VASOS")) {
    return 2;
  }
  if (
    txt.includes("BEBIDA") ||
    txt.includes("GASEOSA") ||
    txt.includes("VASO") ||
    txt.includes("COMBO") ||
    txt.includes("BOX") ||
    txt.includes("FESTIN") ||
    txt.includes("CHICKY") ||
    txt.includes("CONAZO")
  ) {
    return 1;
  }
  return 0;
}

function needsRecipeChoice(productName = "", categoryName = "") {
  const txt = `${productName} ${categoryName}`.toUpperCase();
  return (
    txt.includes("PRESA") ||
    txt.includes("FESTIN") ||
    txt.includes("PARTE Y COMPARTE") ||
    txt.includes("COMBO") ||
    txt.includes("BOX") ||
    txt.includes("CHICKY") ||
    txt.includes("DOOM") ||
    txt.includes("MAS VENDIDO")
  ) && !txt.includes("FIZZ") && !txt.includes("SALSA");
}

function buildWizardConfigForProduct(product) {
  const name = product.nombre || product.name || "";
  const desc = product.descripcion || product.description || "";
  const cat = product.categoria_nombre || product.categoryName || "";

  const isDrinkOrDessertOrSauce =
    /AGUA|GASEOSA|JUGO|SUNDAE|AVALANCHA|TARTA|SALSA|FIZZ|AROS|ENSALADA|PAPA|ARROZ|MENESTRA|PAN DE LA CASA/i.test(name) &&
    !/COMBO|BOX|FESTIN/i.test(name);

  if (isDrinkOrDessertOrSauce) {
    return {
      hasWizard: false,
      steps: [],
    };
  }

  const steps = [];
  if (product.es_combo || needsRecipeChoice(name, cat)) {
    steps.push(WIZARD_STEPS_TEMPLATE.mejoraCombo);
  }
  if (needsRecipeChoice(name, cat)) {
    steps.push(WIZARD_STEPS_TEMPLATE.tipoReceta);
  }
  steps.push(WIZARD_STEPS_TEMPLATE.complementaFestin);

  const drinkQty = getDrinkRequirement(name, desc);
  if (drinkQty > 0) {
    steps.push({
      ...WIZARD_STEPS_TEMPLATE.saboresBebida,
      min: drinkQty,
      max: drinkQty,
      subtitle:
        drinkQty === 1
          ? "Seleccione 1 opción de bebida"
          : `Seleccione al menos ${drinkQty} opciones y máximo ${drinkQty} opciones`,
    });
  }

  return {
    hasWizard: true,
    steps,
  };
}

module.exports = {
  seedData,
  WIZARD_STEPS_TEMPLATE,
  COUPONS_CATALOG,
  buildWizardConfigForProduct,
};
