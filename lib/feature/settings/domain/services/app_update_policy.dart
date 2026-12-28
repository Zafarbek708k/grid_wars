import 'package:grid_wars/feature/settings/domain/entities/version_info_entity.dart';

enum AppUpdateRequirement { none, optional, required }

class AppUpdatePolicy {
  const AppUpdatePolicy._();

  static AppUpdateRequirement evaluate({
    required String currentVersion,
    required VersionInfoEntity remoteVersion,
  }) {
    final current = _parts(currentVersion);
    if (current == null) return AppUpdateRequirement.none;

    final minimum = _parts(remoteVersion.minRequiredVersion);
    if (minimum != null && _compare(current, minimum) < 0) {
      return AppUpdateRequirement.required;
    }

    final latest = _parts(remoteVersion.lastVersion);
    if (latest != null && _compare(current, latest) < 0) {
      return AppUpdateRequirement.optional;
    }

    return AppUpdateRequirement.none;
  }

  static List<int>? _parts(String value) {
    final matches = RegExp(r'\d+').allMatches(value).toList();
    if (matches.isEmpty) return null;
    return matches.map((match) => int.parse(match.group(0)!)).toList();
  }

  static int _compare(List<int> left, List<int> right) {
    final length = left.length > right.length ? left.length : right.length;
    for (var index = 0; index < length; index++) {
      final a = index < left.length ? left[index] : 0;
      final b = index < right.length ? right[index] : 0;
      if (a != b) return a.compareTo(b);
    }
    return 0;
  }
}
