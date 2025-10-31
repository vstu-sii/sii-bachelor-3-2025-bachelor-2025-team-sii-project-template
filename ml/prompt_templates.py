from dataclasses import dataclass
from string import Template
from typing import Dict

@dataclass
class PromptTemplate:
    name: str
    system: str
    user: str

    def render(self, **kwargs) -> Dict[str, str]:
        sys = Template(self.system).safe_substitute(**kwargs)
        usr = Template(self.user).safe_substitute(**kwargs)
        return {"system": sys, "user": usr}

# Нормализация названий и группировка
INVENTORY_NORMALIZER = PromptTemplate(
    name="inventory_normalizer",
    system=(
        "You convert raw detector labels into normalized product names and categories. "
        "Return strict JSON: {items: [{name, category, count, confidence}]}."
    ),
    user=(
        "Map these detected labels to normalized names and categories. Merge synonyms.\n"
        "Allowed categories: ${categories}.\n"
        "Detections: ${detections_json}"
    ),
)

LOW_STOCK_ALERT = PromptTemplate(
    name="low_stock_alert",
    system=(
        "You analyze inventory JSON and produce a concise alert list when counts are below thresholds. "
        "Return markdown bullets only."
    ),
    user=(
        "Thresholds: ${thresholds_json}\n"
        "Inventory: ${inventory_json}"
    ),
)

TEMPLATES = {
    INVENTORY_NORMALIZER.name: INVENTORY_NORMALIZER,
    LOW_STOCK_ALERT.name: LOW_STOCK_ALERT,
}

def get_template(name: str) -> PromptTemplate:
    if name not in TEMPLATES:
        raise KeyError(f"Unknown template: {name}")
    return TEMPLATES[name]
