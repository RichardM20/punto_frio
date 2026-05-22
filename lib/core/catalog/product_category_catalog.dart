/// Entrada del catálogo fijo de categorías (Fase 1).
typedef ProductCategoryEntry = ({String id, String label});

/// Id de categoría «Otros» (texto libre obligatorio al guardar).
const String kCategoryIdOtros = 'otros';

/// Catálogo cerrado Fase 1 — ver `docs/modulo_productos/productos_configurables_dc3bf16c.md`.
const List<ProductCategoryEntry> kProductCategories = [
  (id: 'cervezas', label: 'Cervezas'),
  (id: 'gaseosas_jugos', label: 'Gaseosas y jugos'),
  (id: 'licores', label: 'Licores y vinos'),
  (id: 'comidas_rapidas', label: 'Comidas rápidas'),
  (id: 'snacks', label: 'Snacks y pasabocas'),
  (id: 'lacteos', label: 'Lácteos'),
  (id: 'abarrotes', label: 'Abarrotes y enlatados'),
  (id: 'congelados', label: 'Congelados'),
  (id: 'cigarrillos_tabaco', label: 'Cigarrillos y tabaco'),
  (id: kCategoryIdOtros, label: 'Otros'),
];

ProductCategoryEntry? productCategoryById(String? id) {
  if (id == null) return null;
  for (final c in kProductCategories) {
    if (c.id == id) return c;
  }
  return null;
}

String productCategoryLabel(String? id) =>
    productCategoryById(id)?.label ?? id ?? '';
