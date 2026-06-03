import 'package:package_info_plus/package_info_plus.dart';

/// Helper centralizado para obtener la versión de la app instalada.
class AppVersionUtils {
  AppVersionUtils._();

  static Future<String>? _versionLabelFuture;
  static Future<String>? _versionKeyFuture;

  /// Clave de versión alineada a `pubspec.yaml`: `X.Y.Z+build` (p. ej. `2.2.1+25`).
  static Future<String> getVersionKey() {
    _versionKeyFuture ??= _resolveVersionKey();
    return _versionKeyFuture!;
  }

  /// Retorna la versión en formato `vX.Y.Z (build N)`.
  static Future<String> getVersionLabel() {
    _versionLabelFuture ??= _resolveVersionLabel();
    return _versionLabelFuture!;
  }

  static Future<String> _resolveVersionKey() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final buildNumber = packageInfo.buildNumber.trim();
    if (buildNumber.isEmpty) {
      return packageInfo.version.trim();
    }
    return '${packageInfo.version.trim()}+$buildNumber';
  }

  static Future<String> _resolveVersionLabel() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final buildNumber = packageInfo.buildNumber.trim();
    if (buildNumber.isEmpty) {
      return 'v${packageInfo.version}';
    }
    return 'v${packageInfo.version} ($buildNumber)';
  }
}
