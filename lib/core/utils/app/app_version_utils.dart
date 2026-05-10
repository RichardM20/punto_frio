import 'package:package_info_plus/package_info_plus.dart';

/// Helper centralizado para obtener la versión de la app instalada.
class AppVersionUtils {
  AppVersionUtils._();

  static Future<String>? _versionLabelFuture;

  /// Retorna la versión en formato `vX.Y.Z (build N)`.
  static Future<String> getVersionLabel() {
    _versionLabelFuture ??= _resolveVersionLabel();
    return _versionLabelFuture!;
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
