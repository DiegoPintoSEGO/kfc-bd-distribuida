import json
from pathlib import Path
from PIL import Image, ImageEnhance, ImageFilter

BASE_DIR = Path(__file__).resolve().parent.parent
RAW_DIR = BASE_DIR / "scripts" / "raw_assets"
FRONTEND_DIR = BASE_DIR / "frontend"
BACKEND_DIR = BASE_DIR / "backend"
IMAGES_DIR = FRONTEND_DIR / "public" / "images"


def enhance_local_image(raw_path_str: str, dest_path: Path, target_size: int = 800) -> str:
    if not raw_path_str:
        return ""
    raw_path = Path(raw_path_str)
    if not raw_path.exists():
        return ""

    dest_path.parent.mkdir(parents=True, exist_ok=True)
    rel_url = "/" + dest_path.relative_to(FRONTEND_DIR / "public").as_posix()

    try:
        img = Image.open(raw_path).convert("RGBA")
        w, h = img.size
        scale = target_size / max(w, h)
        if scale > 1.02 or max(w, h) > target_size:
            new_w = max(1, int(round(w * scale)))
            new_h = max(1, int(round(h * scale)))
            img = img.resize((new_w, new_h), Image.Resampling.LANCZOS)

        r_ch, g_ch, b_ch, a_ch = img.split()
        rgb = Image.merge("RGB", (r_ch, g_ch, b_ch))
        # AI-grade clarity & micro-contrast pipeline
        rgb = rgb.filter(ImageFilter.UnsharpMask(radius=1.5, percent=135, threshold=2))
        rgb = ImageEnhance.Contrast(rgb).enhance(1.06)
        rgb = ImageEnhance.Color(rgb).enhance(1.08)
        rgb = ImageEnhance.Sharpness(rgb).enhance(1.14)

        r2, g2, b2 = rgb.split()
        enhanced = Image.merge("RGBA", (r2, g2, b2, a_ch))
        enhanced.save(dest_path, format="WEBP", quality=92, method=5)
        return rel_url
    except Exception as exc:
        print(f"[WARN] Failed enhancing {raw_path}: {exc}")
        return ""


def get_price_value(prices_obj):
    if not prices_obj or not isinstance(prices_obj, dict):
        return 0.0, None
    normal = prices_obj.get("NORMAL") or next(iter(prices_obj.values()), None)
    if not isinstance(normal, dict):
        return 0.0, None
    net = float(normal.get("netPrice") or 0)
    sale_val = float(normal.get("saleValue") or 0)
    before = float(normal.get("priceBeforeSale") or 0)
    if sale_val > 0 and sale_val < net:
        return round(sale_val, 2), round(net, 2)
    if before > net and net > 0:
        return round(net, 2), round(before, 2)
    return round(net, 2), None


def main():
    raw_json = RAW_DIR / "raw_catalog.json"
    data = json.loads(raw_json.read_text(encoding="utf-8-sig"))

    categories_out = []
    products_out = []
    seen_pids = set()

    for cat in data.get("categories", []):
        cname = cat["name"]
        cslug = cat["slug"]
        local_cat_img = enhance_local_image(
            cat.get("rawFile", ""), IMAGES_DIR / "categories" / f"{cslug}.webp", target_size=640
        )

        cat_prods = []
        for p in cat.get("products", []):
            pid = str(p["productId"])
            pname = p["name"]
            pslug = p["slug"]
            price, old_price = get_price_value(p.get("prices"))
            local_p_img = enhance_local_image(
                p.get("rawFile", ""), IMAGES_DIR / "products" / f"{pslug}.webp", target_size=760
            )

            discount_pct = None
            if old_price and old_price > price > 0:
                discount_pct = int(round(((old_price - price) / old_price) * 100))

            badge = None
            upper_cat = cname.upper()
            upper_name = pname.upper()
            if "MAS VENDIDO" in upper_cat or any(k in upper_name for k in ("PARTE Y COMPARTE XL", "COMBO IDEAL", "BIG BOX RECARGADO", "SUPER COMBO 2")):
                badge = "EL MAS VENDIDO"
            if "DOOM" in upper_name or ("SALSA" in upper_name and "DOOM" in upper_cat):
                badge = "AVENGERS DOOMSDAY"
            if "BROWNIE" in upper_name:
                badge = "NUEVO"
            if "RUSTER" in upper_name or "POP CORN GRANDE" in upper_name:
                badge = "AHORA A MENOR PRECIO"
            if discount_pct and discount_pct >= 5:
                badge = f"-{discount_pct}% OFF"

            rec = {
                "externalId": pid,
                "name": pname,
                "description": p.get("description", ""),
                "price": price,
                "oldPrice": old_price,
                "discountPct": discount_pct,
                "badge": badge,
                "image": local_p_img,
                "categorySlug": cslug,
                "categoryName": cname,
                "isCombo": any(
                    k in upper_name
                    for k in ("COMBO", "FESTIN", "BOX", "PARTE Y COMPARTE", "CHICKY", "CONAZO", "MEGA", "SUPER")
                )
                or any(
                    k in upper_cat
                    for k in ("COMBOS", "FESTINES", "BOXES", "COMPARTIR", "CHICKY", "DOOM", "MAS VENDIDOS")
                ),
            }
            cat_prods.append(rec)
            if pid not in seen_pids:
                seen_pids.add(pid)
                products_out.append(rec)

        categories_out.append({
            "externalId": cat["categoryId"],
            "slug": cslug,
            "name": cname,
            "order": cat["order"],
            "image": local_cat_img,
            "productCount": len(cat_prods),
            "products": cat_prods,
        })

    questions_out = []
    extras_images = {}
    for q in data.get("wizardQuestions", []):
        ans_out = []
        for a in q.get("answers", []):
            aprice, _ = get_price_value(a.get("prices"))
            aslug = a["slug"]
            local_a_img = enhance_local_image(
                a.get("rawFile", ""), IMAGES_DIR / "extras" / f"{aslug}.webp", target_size=480
            )
            if local_a_img:
                extras_images[aslug] = local_a_img
            ans_out.append({
                "name": a["name"],
                "description": a.get("description", ""),
                "price": aprice,
                "image": local_a_img,
            })
        questions_out.append({
            "name": q["name"],
            "min": q.get("min", 0),
            "max": q.get("max", 1),
            "answers": ans_out,
        })

    payload = {
        "categories": categories_out,
        "products": products_out,
        "wizardQuestions": questions_out,
        "extrasImages": extras_images,
    }

    (FRONTEND_DIR / "src" / "data" / "kfcCatalogAssets.json").write_text(
        json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    (BACKEND_DIR / "src" / "data" / "kfcCatalogSeed.json").write_text(
        json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    print(f"=== ENHANCED DONE: {len(categories_out)} categories, {len(products_out)} unique products, {len(extras_images)} extra images ===")


if __name__ == "__main__":
    main()
