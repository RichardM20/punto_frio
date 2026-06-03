/// Orden descendente por semver + build (`2.2.1+25` > `2.2.0+10`).
int compareReleaseVersionKeysDesc(String a, String b) {
  final parsedA = _parseVersionKey(a);
  final parsedB = _parseVersionKey(b);
  for (var i = 0; i < 3; i++) {
    final diff = parsedA.semver[i] - parsedB.semver[i];
    if (diff != 0) return -diff;
  }
  return -(parsedA.build - parsedB.build);
}

class _ParsedVersionKey {
  const _ParsedVersionKey({required this.semver, required this.build});

  final List<int> semver;
  final int build;
}

_ParsedVersionKey _parseVersionKey(String raw) {
  final trimmed = raw.trim();
  final plusIndex = trimmed.indexOf('+');
  final semverPart = plusIndex >= 0 ? trimmed.substring(0, plusIndex) : trimmed;
  final buildPart = plusIndex >= 0 ? trimmed.substring(plusIndex + 1) : '';
  final semver = semverPart.split('.').map((p) => int.tryParse(p) ?? 0).toList();
  while (semver.length < 3) {
    semver.add(0);
  }
  return _ParsedVersionKey(
    semver: semver.take(3).toList(),
    build: int.tryParse(buildPart.trim()) ?? 0,
  );
}
