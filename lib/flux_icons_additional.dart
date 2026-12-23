part of 'flux_icon.dart';

/// Generates a typed getter on [FIcons.ext] for a const application icon.
/// For example, `@FIconNamed('order')` generates `FIcons.ext.order`.
final class FIconNamed {
  const FIconNamed(this.name);

  final String name;
}

typedef FluxIconNamed = FIconNamed;

/// App-defined icons indexed by their concrete class.
final class FluxIconsAdditional {
  const FluxIconsAdditional._();

  static Map<Type, FIconsData> _icons = const {};

  /// Replace the application catalog. Each concrete type may occur once.
  static void initialized(Iterable<FIconsData> icons) {
    final next = <Type, FIconsData>{};
    for (final icon in icons) {
      final type = icon.runtimeType;
      if (next.containsKey(type)) {
        throw ArgumentError('Duplicate icon registration for $type.');
      }
      next[type] = icon;
    }
    _icons = next;
  }

  /// Look up a registered icon by its concrete class.
  static T get<T extends FIconsData>() {
    final icon = _icons[T];
    if (icon == null) {
      throw StateError(
        'Register $T with FluxIconsAdditional.initialized before use.',
      );
    }
    return icon as T;
  }

  /// Registered icons in declaration order.
  static Iterable<FIconsData> get values => _icons.values;
}
