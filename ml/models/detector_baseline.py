from __future__ import annotations
import argparse, json
from pathlib import Path
from collections import Counter
import pandas as pd
from tqdm import tqdm

try:
    from ultralytics import YOLO
except Exception:
    raise SystemExit("Установи ultralytics: pip install ultralytics")

# COCO-класс -> наша категория (пример, поправишь под свой кейс)
COCO_TO_CATEGORY = {
    "bottle": "beverages",
    "cup": "cups",
    "bowl": "dishes",
    "banana": "food",
}

DEF_CONF = 0.35

def run(images_dir: Path, conf: float = DEF_CONF):
    model = YOLO("yolov8n.pt")  # файл подтянется сам при первом запуске, если его нет
    image_paths = [p for p in Path(images_dir).glob("**/*")
                   if p.suffix.lower() in {".jpg", ".jpeg", ".png"}]

    all_rows = []
    per_image_json = []

    for img in tqdm(image_paths, desc="Predicting"):
        res = model.predict(source=str(img), conf=conf, verbose=False)[0]
        dets, cat_counter = [], Counter()
        for b in res.boxes:
            cls_name = res.names[int(b.cls)]
            cat = COCO_TO_CATEGORY.get(cls_name)
            if not cat:
                continue
            dets.append({"name": cls_name, "category": cat, "confidence": float(b.conf)})
            cat_counter[cat] += 1

        # агрегируем по категориям
        for k, v in cat_counter.items():
            all_rows.append({"image": img.name, "category": k, "count": v})

        per_image_json.append({"image": img.name, "items": dets})

    Path("reports").mkdir(parents=True, exist_ok=True)
    pd.DataFrame(all_rows).to_csv("reports/inventory.csv", index=False)
    with open("reports/baseline_counts.json", "w", encoding="utf-8") as f:
        json.dump(per_image_json, f, ensure_ascii=False, indent=2)
    print("✅ Saved: reports/inventory.csv и reports/baseline_counts.json")

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--images", type=Path, required=True)
    ap.add_argument("--conf", type=float, default=DEF_CONF)
    args = ap.parse_args()
    run(args.images, args.conf)

if __name__ == "__main__":
    main()
