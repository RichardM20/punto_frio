/// Nombre de archivo seguro para export PDF de lista de precios de venta.
String productSalePricesPdfFileName({required DateTime generatedAt}) {
  final stamp = '${generatedAt.year}'
      '${generatedAt.month.toString().padLeft(2, '0')}'
      '${generatedAt.day.toString().padLeft(2, '0')}_'
      '${generatedAt.hour.toString().padLeft(2, '0')}'
      '${generatedAt.minute.toString().padLeft(2, '0')}';
  return 'lista_precios_venta_$stamp.pdf';
}
