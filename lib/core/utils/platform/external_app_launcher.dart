import 'package:url_launcher/url_launcher.dart';

/// Abre chat de WhatsApp con [phone] (normaliza dígitos para Colombia).
Future<bool> openWhatsAppChat(String phone) async {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return false;
  final normalized = digits.startsWith('57') ? digits : '57$digits';
  final uri = Uri.parse('https://wa.me/$normalized');
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// Abre ubicación en Google Maps (coordenadas o dirección).
Future<bool> openGoogleMaps({
  double? latitude,
  double? longitude,
  String? address,
}) async {
  final Uri uri;
  if (latitude != null && longitude != null) {
    uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
    );
  } else {
    final query = Uri.encodeComponent((address ?? '').trim());
    if (query.isEmpty) return false;
    uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$query',
    );
  }
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}
