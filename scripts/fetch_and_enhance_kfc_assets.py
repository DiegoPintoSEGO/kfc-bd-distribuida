import io
import json
import os
import re
import unicodedata
from pathlib import Path

import requests
from PIL import Image, ImageEnhance, ImageFilter

BASE_DIR = Path(__file__).resolve().parent.parent
FRONTEND_DIR = BASE_DIR / "frontend"
BACKEND_DIR = BASE_DIR / "backend"
FONTS_DIR = FRONTEND_DIR / "public" / "fonts"
IMAGES_DIR = FRONTEND_DIR / "public" / "images"

HEADERS = {
    "account": "1",
    "Platform": "web",
    "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36",
}

API_BASE = "https://kfc-ec-web.api.x-mart.io"
STORE_ID = "6158"
CATALOGUE_ID = "3"
CHANNEL_ID = "3"

FONT_URLS = {
    "kfc-stripes-heavy.ttf": "https://www.kfc.com.ec/_next/static/media/b814f9a2c948fade-s.p.ttf",
    "kfc-serif-heavy-italic.ttf": "https://www.kfc.com.ec/_next/static/media/32218ac1a817b7fd-s.p.ttf",
    "kfc-sans-regular.ttf": "https://www.kfc.com.ec/_next/static/media/f40f86a107d02aa5-s.p.ttf",
    "kfc-sans-light.ttf": "https://www.kfc.com.ec/_next/static/media/1d32091815e1bca5-s.p.ttf",
}


def slugify(text: str) -> str:
    text = unicodedata.normalize("NFKD", text or "").encode("ascii", "ignore").decode("ascii")
    text = re.sub(r"[^a-zA-Z0-9]+", "-", text.lower()).strip("-")
    return text or "item"


def download_fonts():
    FONTS_DIR.mkdir(parents=True, exist_ok=True)
    for fname, url in FONT_URLS.items():
        dest = FONTS_DIR / fname
        if dest.exists() and dest.stat().st_size > 10000:
            print(f"[FONT] Cached {fname}")
            continue
        r = requests.get(url, timeout=20)
        r.raise_for_status()
        dest.write_bytes(r.content)
        print(f"[FONT] Downloaded {fname} ({len(r.content)} bytes)")


def enhance_and_save_image(url: str, dest_path: Path, target_size: int = 800) -> str:
    dest_path.parent.mkdir(parents=True, exist_ok=True)
    rel_url = "/" + dest_path.relative_to(FRONTEND_DIR / "public").as_posix()
    if dest_path.exists() and dest_path.stat().st_size > 2000:
        return rel_url

    try:
        r = requests.get(url, timeout=20)
        r.raise_for_status()
        img = Image.open(io.BytesIO(r.content)).convert("RGBA")

        # High-resolution Lanczos super-sampling + clarity enhancement
        w, h = img.size
        scale = target_size / max(w, h)
        if scale > 1.05 or max(w, h) > target_size:
            new_w = max(1, int(round(w * scale)))
            new_h = max(1, int(round(h * scale)))
            img = img.resize((new_w, new_h), Image.Resampling.LANCZOS)

        # Preserve alpha channel cleanly while enhancing RGB channels
        r_ch, g_ch, b_ch, a_ch = img.split()
        rgb = Image.merge("RGB", (r_ch, g_ch, b_ch))
        rgb = rgb.filter(ImageFilter.UnsharpMask(radius=1.5, percent=135, threshold=2))
        rgb = ImageEnhance.Contrast(rgb).enhance(1.05)
        rgb = ImageEnhance.Color(rgb).enhance(1.07)
        rgb = ImageEnhance.Sharpness(rgb).enhance(1.12)

        r2, g2, b2 = rgb.split()
        enhanced = Image.merge("RGBA", (r2, g2, b2, a_ch))
        enhanced.save(dest_path, format="WEBP", quality=92, method=5)
        return rel_url
    except Exception as exc:
        print(f"[WARN] Could not download/enhance {url}: {exc}")
        return ""


def get_price_value(prices_obj: dict | None) -> tuple[float, float | None]:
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
    print("=== 1. Downloading Official KFC Ecuador Fonts ===")
    download_fonts()

    print("=== 2. Fetching KFC Ecuador Store Categories ===")
    cat_resp = requests.get(
        f"{API_BASE}/v2/store/categories",
        headers=HEADERS,
        params={
            "accountId": "1",
            "vendorId": "1",
            "storeId": STORE_ID,
            "channelId": CHANNEL_ID,
            "catalogueId": CATALOGUE_ID,
        },
        timeout=25,
    )
    cat_resp.raise_for_status()
    raw_categories = cat_resp.json().get("data", [])

    # Filter public kiosk/menu categories (skip hidden internal ones if displayInMenu is false unless PROMOCIONES/CUPONES)
    categories_out = []
    products_out = []
    seen_product_ids = set()
    extras_images = {}

    for c_idx, cat in enumerate(raw_categories):
        cat_id = cat.get("categoryId")
        cat_name = (cat.get("name") or "").strip()
        if not cat_id or not cat_name:
            continue
        if cat_name.upper() in ("CUPONES REWARDS", "UPSELL PICKUP", "CUPONES APP PCK", "PROMOCIONES PCK - LLEVAR"):
            continue

        imgs = cat.get("images") or []
        cat_img_url = ""
        for im in imgs:
            if im.get("url"):
                cat_img_url = im["url"]
                break

        cat_slug = slugify(cat_name)
        local_cat_img = ""
        if cat_img_url:
            local_cat_img = enhance_and_save_image(
                cat_img_url, IMAGES_DIR / "categories" / f"{cat_slug}.webp", target_size=640
            )

        # Fetch products for this category
        prod_resp = requests.get(
            f"{API_BASE}/api/v3/productsBy",
            headers=HEADERS,
            params={
                "accountId": "1",
                "vendorId": "1",
                "storeId": STORE_ID,
                "channelId": CHANNEL_ID,
                "catalogueId": CATALOGUE_ID,
                "categoryId": cat_id,
                "orderBy": "predefined",
                "orderMethod": "asc",
                "size": 30,
                "page": 1,
            },
            timeout=25,
        )
        cat_products = []
        if prod_resp.ok:
            cat_products = prod_resp.json().get("data") or []

        cat_product_refs = []
        for p in cat_products:
            pid = str(p.get("productId"))
            pname = (p.get("name") or "").strip()
            pdesc = (p.get("description") or "").strip()
            price, old_price = get_price_value(p.get("prices"))
            p_imgs = p.get("images") or []
            p_img_url = next((im.get("url") for im in p_imgs if im.get("url")), "")

            p_slug = f"{pid}-{slugify(pname)}"
            local_p_img = ""
            if p_img_url:
                local_p_img = enhance_and_save_image(
                    p_img_url, IMAGES_DIR / "products" / f"{p_slug}.webp", target_size=760
                )

            discount_pct = None
            if old_price and old_price > price > 0:
                discount_pct = int(round(((old_price - price) / old_price) * 100))

            badge = None
            if "MAS VENDIDO" in cat_name.upper() or "PARTE Y COMPARTE XL" in pname.upper() or "COMBO IDEAL" in pname.upper() or "BIG BOX RECARGADO" in pname.upper():
                badge = "EL MAS VENDIDO"
            if "DOOM" in pname.upper() or "SALSA" in pname.upper() and "DOOM" in cat_name.upper():
                badge = "AVENGERS DOOMSDAY"
            if "BROWNIE" in pname.upper():
                badge = "NUEVO"
            if discount_pct and discount_pct >= 5:
                badge = f"-{discount_pct}% OFF"

            prod_record = {
                "externalId": pid,
                "name": pname,
                "description": pdesc,
                "price": price,
                "oldPrice": old_price,
                "discountPct": discount_pct,
                "badge": badge,
                "image": local_p_img,
                "categorySlug": cat_slug,
                "categoryName": cat_name,
                "isCombo": any(k in pname.upper() for k in ("COMBO", "FESTIN", "BOX", "PARTE Y COMPARTE", "CHICKY", "CONAZO", "MEGA", "SUPER"))
                or any(k in cat_name.upper() for k in ("COMBOS", "FESTINES", "BOXES", "COMPARTIR", "CHICKY", "DOOM", "MAS VENDIDOS")),
            }
            cat_product_refs.append(prod_record)
            if pid not in seen_product_ids:
                seen_product_ids.add(pid)
                products_out.append(prod_record)

        categories_out.append({
            "externalId": cat_id,
            "slug": cat_slug,
            "name": cat_name,
            "order": c_idx + 1,
            "image": local_cat_img,
            "productCount": len(cat_product_refs),
            "products": cat_product_refs,
        })
        print(f"[CAT] {cat_name}: {len(cat_product_refs)} products")

    # Fetch real modifier images (Mejora tu combo, Receta Original/Crispy/Mitad, Complementa tu festín, Bebidas)
    print("=== 3. Fetching Official Modifier & Drink Assets (Product 264657) ===")
    det_resp = requests.get(
        f"{API_BASE}/v1/products/264657",
        headers=HEADERS,
        params={
            "accountId": "1",
            "vendorId": "1",
            "storeId": STORE_ID,
            "channelId": CHANNEL_ID,
            "catalogueId": CATALOGUE_ID,
            "categoryId": "F062A35E-5B1E-F111-88A9-D5B6EC9FC157",
        },
        timeout=25,
    )
    questions_out = []
    if det_resp.ok:
        questions = (det_resp.json().get("data") or {}).get("questions") or []
        for q in questions:
            q_name = (q.get("name") or "").strip()
            ans_list = []
            for a in q.get("answers") or []:
                aname = (a.get("name") or "").strip()
                adesc = (a.get("description") or "").strip()
                aprice, _ = get_price_value(a.get("prices"))
                a_imgs = a.get("images") or []
                a_img_url = next((im.get("url") for im in a_imgs if im.get("url")), "")
                local_a_img = ""
                if a_img_url:
                    aslug = f"{slugify(q_name)}-{slugify(aname)}"
                    local_a_img = enhance_and_save_image(
                        a_img_url, IMAGES_DIR / "extras" / f"{aslug}.webp", target_size=480
                    )
                    extras_images[aslug] = local_a_img
                ans_list.append({
                    "name": aname,
                    "description": adesc,
                    "price": aprice,
                    "image": local_a_img,
                })
            questions_out.append({
                "name": q_name,
                "min": q.get("min", 0),
                "max": q.get("max", 1),
                "answers": ans_list,
            })
            print(f"[MODIFIER] {q_name}: {len(ans_list)} options")

    # Also inspect Coupon / Cyber Monday category if present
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
    print(f"=== DONE: {len(categories_out)} categories, {len(products_out)} unique products, {len(questions_out)} modifier groups ===")


if __name__ == "__main__":
    main()
