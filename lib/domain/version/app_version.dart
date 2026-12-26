/// The number of a version, as 1.2.0.
final class AppVersion implements Comparable<AppVersion> {
  /// Creates the version `major.minor.patch`.
  const AppVersion(this.major, this.minor, this.patch);

  // No zero in front: each version has one way to be written.
  static final RegExp _format = RegExp(
    r'^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)$',
  );

  /// The first part of the number.
  final int major;

  /// The second part of the number.
  final int minor;

  /// The last part of the number.
  final int patch;

  /// Reads three numbers with dots between them, or returns null when [text]
  /// has anything else, or a number too big for an integer.
  static AppVersion? tryParse(String text) {
    if (!_format.hasMatch(text)) {
      return null;
    }
    return switch (text.split('.').map(int.tryParse).toList()) {
      [final int major, final int minor, final int patch] => AppVersion(
        major,
        minor,
        patch,
      ),
      _ => null,
    };
  }

  /// Number by number: 1.10.0 comes after 1.9.9.
  @override
  int compareTo(AppVersion other) {
    final byPart = [
      major.compareTo(other.major),
      minor.compareTo(other.minor),
      patch.compareTo(other.patch),
    ];
    return byPart.firstWhere((order) => order != 0, orElse: () => 0);
  }

  @override
  bool operator ==(Object other) =>
      other is AppVersion &&
      other.major == major &&
      other.minor == minor &&
      other.patch == patch;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}
