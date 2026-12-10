import json
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent
SEED_JSON = BASE_DIR / "backend" / "src" / "data" / "kfcCatalogSeed.json"
OUT_SQL = BASE_DIR / "sql" / "01b_catalogo_kfc_completo.sql"


def esc(val: str | None) -> str:
    if val is None:
        return "NULL"
    return "N'" + str(val).replace("'", "''") + "'"


def main():
    data = json.loads(SEED_JSON.read_text(encoding="utf-8"))
    lines = [
        "/* ============================================================================",
        "   01b_catalogo_kfc_completo.sql",
        "   Inserta/actualiza en SQL Server todas las categorias y productos del Kiosko",
        "   KFC Ecuador (incluyendo Menu Doom, Chicky Lunch, Cupones y Extras).",
        "   Es idempotente y mantiene intactos los IDs 1..29 usados en facturas historicas.",
        "   ============================================================================ */",
        "SET NOCOUNT ON;",
        "GO",
        "",
    ]

    # Map existing 1..7 categories or insert new categories cleanly
    for cat in data["categories"]:
        cname = cat["name"][:50]
        cslug = cat["slug"][:80]
        cimg = cat.get("image") or ""
        corder = cat.get("order", 99)
        lines.append(
            f"""IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER({esc(cname)}))
    UPDATE dbo.CATEGORIA SET slug = {esc(cslug)}, imagen_url = {esc(cimg)}, orden_visual = {corder}, activa = 1 WHERE UPPER(nombre) = UPPER({esc(cname)});
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES ({esc(cname)}, 1, {esc(cslug)}, {esc(cimg)}, {corder});
GO"""
        )

    # Ensure CUPONES APP & EXTRAS DE KIOSKO categories exist
    extra_cats = [
        ("CYBER MONDAY", "cyber-monday", "/images/categories/para-compartir-2-o-3-personas.webp", 2),
        ("CUPONES APP", "cupones-app", "/images/categories/para-compartir-2-o-3-personas.webp", 90),
        ("EXTRAS Y AGRANDADOS", "extras-y-agrandados", "/images/extras/mejora-tu-combo-mega-agrandado.webp", 91),
    ]
    for cname, cslug, cimg, corder in extra_cats:
        lines.append(
            f"""IF EXISTS (SELECT 1 FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER({esc(cname)}))
    UPDATE dbo.CATEGORIA SET slug = {esc(cslug)}, imagen_url = {esc(cimg)}, orden_visual = {corder}, activa = 1 WHERE UPPER(nombre) = UPPER({esc(cname)});
ELSE
    INSERT INTO dbo.CATEGORIA (nombre, activa, slug, imagen_url, orden_visual) VALUES ({esc(cname)}, 1, {esc(cslug)}, {esc(cimg)}, {corder});
GO"""
        )

    # Products from official catalog
    for p in data["products"]:
        pname = p["name"][:80]
        pdesc = (p.get("description") or pname)[:200]
        price = float(p.get("price") or 0)
        old_price = p.get("oldPrice")
        old_sql = f"{float(old_price):.2f}" if old_price else "NULL"
        badge_sql = esc((p.get("badge") or "")[:50]) if p.get("badge") else "NULL"
        ext_id = esc(str(p["externalId"])[:40])
        img_sql = esc((p.get("image") or "")[:300])
        cat_name = p["categoryName"][:50]
        is_combo = 1 if p.get("isCombo") else 0

        lines.append(
            f"""DECLARE @catId_{p['externalId']} INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER({esc(cat_name)}));
IF @catId_{p['externalId']} IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = {ext_id} OR UPPER(nombre) = UPPER({esc(pname)}))
        UPDATE dbo.PRODUCTO
        SET id_categoria = @catId_{p['externalId']},
            descripcion = {esc(pdesc)},
            precio = {price:.2f},
            precio_anterior = {old_sql},
            badge = {badge_sql},
            codigo_externo = {ext_id},
            imagen_url = {img_sql},
            es_combo = {is_combo},
            disponible = 1
        WHERE codigo_externo = {ext_id} OR UPPER(nombre) = UPPER({esc(pname)});
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catId_{p['externalId']}, {esc(pname)}, {esc(pdesc)}, {price:.2f}, {is_combo}, 1, {ext_id}, {img_sql}, {old_sql}, {badge_sql});
END
GO"""
        )

    # Special Kiosk items from user screenshots (Cyber Monday, Cupon 5 Presas, Upgrades)
    kiosk_specials = [
        ("CYBER MONDAY", "FESTIN VARIEDAD APP", "7 PRESAS DE POLLO KFC + 6 ALITAS PICANTES + 1 POP CORN GRANDE + 1 PAPA FRITA GRANDE + 1 GASEOSA 1.5L", 18.40, 22.99, "-20% OFF", "KFC-CYBER-1", "/images/products/281246-festin-variedad.webp", 1),
        ("CYBER MONDAY", "PARTE Y COMPARTE ALITAS APP", "4 PRESAS DE POLLO + 6 ALITAS PICANTES + 1 POP CORN + 2 PAPAS FRITAS + 2 BEBIDAS", 11.60, 14.50, "-20% OFF", "KFC-CYBER-2", "/images/products/264657-parte-y-comparte-xl.webp", 1),
        ("CUPONES APP", "CUPON PARTE Y COMPARTE 5 PRESAS APP", "5 PRESAS + 2 PAPAS FRITAS REGULARES + 2 BEBIDAS PERSONALES", 9.50, 13.50, "CUPON APP", "KFC-CUPON-5P", "/images/products/258279-parte-y-comparte-5-presas.webp", 1),
        ("EXTRAS Y AGRANDADOS", "AGRANDA A VASO 22 ONZ", "AGRANDA TU BEBIDA A VASO DE 22 ONZAS", 0.70, None, "EXTRA", "KFC-EXT-22OZ", "/images/extras/sabor-de-bebida-pepsi-black.webp", 0),
        ("EXTRAS Y AGRANDADOS", "MEGA AGRANDADO", "AGRANDA PAPA REG. A GDE. Y BEBIDA DE 12 OZ. A 22 OZ.", 1.50, None, "EXTRA", "KFC-EXT-MEGA", "/images/extras/mejora-tu-combo-mega-agrandado.webp", 0),
        ("EXTRAS Y AGRANDADOS", "CAMBIO PAPAS X AROS DE CEBOLLA X5", "CAMBIA TUS PAPAS REGULARES POR 5 AROS DE CEBOLLA", 0.99, None, "EXTRA", "KFC-EXT-AROS", "/images/products/276964-aros-de-cebolla-x-5.webp", 0),
    ]
    for idx, (cname, pname, pdesc, price, oldp, badge, ext, img, isc) in enumerate(kiosk_specials):
        old_sql = f"{oldp:.2f}" if oldp else "NULL"
        lines.append(
            f"""DECLARE @catSp_{idx} INT = (SELECT TOP 1 id_categoria FROM dbo.CATEGORIA WHERE UPPER(nombre) = UPPER({esc(cname)}));
IF @catSp_{idx} IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTO WHERE codigo_externo = {esc(ext)})
        UPDATE dbo.PRODUCTO SET precio = {price:.2f}, precio_anterior = {old_sql}, imagen_url = {esc(img)}, badge = {esc(badge)}, disponible = 1 WHERE codigo_externo = {esc(ext)};
    ELSE
        INSERT INTO dbo.PRODUCTO (id_categoria, nombre, descripcion, precio, es_combo, disponible, codigo_externo, imagen_url, precio_anterior, badge)
        VALUES (@catSp_{idx}, {esc(pname)}, {esc(pdesc)}, {price:.2f}, {isc}, 1, {esc(ext)}, {esc(img)}, {old_sql}, {esc(badge)});
END
GO"""
        )

    # Also update legacy 1..29 products images if they don't have one yet so nothing is blank
    lines.append(
        """
UPDATE dbo.PRODUCTO SET imagen_url = '/images/products/258341-big-box-recargado.webp' WHERE id_producto IN (1) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/products/258249-combo-completo.webp' WHERE id_producto IN (2) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/products/258250-combo-ideal.webp' WHERE id_producto IN (3) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/products/258854-combo-twister.webp' WHERE id_producto IN (4) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/products/258327-combo-burger-original.webp' WHERE id_producto IN (5,6) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/products/281246-festin-variedad.webp' WHERE id_producto IN (8,9,10) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/products/258253-6-alitas-picantes.webp' WHERE id_producto IN (11,12,13) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/extras/complementa-tu-orden-con-pop-corn-grande.webp' WHERE id_producto IN (14,15) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/extras/complementa-tu-orden-con-papa-frita-grande.webp' WHERE id_producto IN (16,17) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/extras/complementa-tu-orden-con-ensalada-de-col-gr.webp' WHERE id_producto IN (18) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/extras/sabor-de-bebida-pepsi-black.webp' WHERE id_producto IN (21,22,23,25) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/extras/sabor-de-bebida-cambio-vaso-cola-x-agua.webp' WHERE id_producto IN (24) AND imagen_url IS NULL;
UPDATE dbo.PRODUCTO SET imagen_url = '/images/extras/complementa-tu-orden-con-avalancha-oreo-extra.webp' WHERE id_producto IN (26,27,28,29) AND imagen_url IS NULL;
GO
PRINT 'Catalogo completo KFC Ecuador sincronizado en SQL Server.';
GO
"""
    )

    OUT_SQL.write_text("\n".join(lines), encoding="utf-8")
    print(f"Generated {OUT_SQL} ({len(lines)} blocks)")


if __name__ == "__main__":
    main()
