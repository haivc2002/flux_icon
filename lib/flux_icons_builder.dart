import 'package:analyzer/dart/element/element.dart';
import 'package:build/build.dart';
import 'package:glob/glob.dart';

/// Generates the app catalog and typed getters for annotated icons.
Builder fluxIconsBuilder(BuilderOptions options) => _FluxIconsBuilder();

const _package = 'package:flux_icon/flux_icon.dart';
const _output = 'flux_icons.g.dart';

class _FluxIconsBuilder implements Builder {
  @override
  Map<String, List<String>> get buildExtensions => const {
    r'$lib$': [_output],
  };

  @override
  Future<void> build(BuildStep step) async {
    final icons = <String, ClassElement>{};
    final sources = step.findAssets(Glob('lib/**.dart'));
    await for (final asset in sources) {
      if (asset.path.endsWith('.g.dart')) continue;
      final source = await step.readAsString(asset);
      if (!source.contains('IconNamed') ||
          !await step.resolver.isLibrary(asset)) {
        continue;
      }
      final library = await step.resolver.libraryFor(asset);
      for (final type in library.classes) {
        for (final annotation in type.metadata.annotations) {
          final value = annotation.computeConstantValue();
          final owner = value?.type?.element;
          if (owner?.name != 'FIconNamed' ||
              owner?.library?.uri.toString() != _package) {
            continue;
          }
          final name = value?.getField('name')?.toStringValue() ?? '';
          if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9_]*$').hasMatch(name)) {
            throw StateError(
              'Invalid icon name "$name" on ${type.name} in $asset.',
            );
          }
          final previous = icons[name];
          if (previous != null) {
            throw StateError(
              'Duplicate FIcons.ext.$name on '
              '${previous.name} and ${type.name}.',
            );
          }
          _validate(type);
          if (icons.containsValue(type)) {
            throw StateError('Use only one @FIconNamed on ${type.name}.');
          }
          icons[name] = type;
        }
      }
    }

    final names = icons.keys.toList()..sort();
    final prefixes = <String, String>{};
    final instances = StringBuffer();
    final getters = StringBuffer();
    for (final name in names) {
      final type = icons[name]!;
      final uri = type.library.uri.toString();
      final prefix = prefixes.putIfAbsent(uri, () => 'i${prefixes.length}');
      final ref = '$prefix.${type.name}';
      instances.writeln('  $ref(),');
      getters.writeln('  $ref get $name => FluxIconsAdditional.get<$ref>();');
    }
    final result = StringBuffer()
      ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND')
      ..writeln('// ignore_for_file: non_constant_identifier_names')
      ..writeln()
      ..writeln("import '$_package';");
    for (final entry in prefixes.entries) {
      result.writeln("import '${entry.key}' as ${entry.value};");
    }
    result
      ..writeln()
      ..writeln("export '$_package';")
      ..writeln()
      ..writeln('const appIcons = <FIconsData>[')
      ..write(instances)
      ..writeln('];');
    if (names.isNotEmpty) {
      result
        ..writeln()
        ..writeln('extension AppIconGetters on FluxIconsAdditional {')
        ..write(getters)
        ..writeln('}');
    }
    await step.writeAsString(step.allowedOutputs.single, result.toString());
  }

  void _validate(ClassElement type) {
    final constructor = type.unnamedConstructor;
    if (type.isPrivate ||
        type.isAbstract ||
        type.typeParameters.isNotEmpty ||
        constructor == null ||
        !constructor.isConst ||
        constructor.formalParameters.any((p) => p.isRequired) ||
        !type.allSupertypes.any(
          (s) =>
              s.element.name == 'FIconsData' &&
              s.element.library.uri.toString() == _package,
        )) {
      throw StateError(
        '${type.library.uri}: ${type.name} must be a public, '
        'concrete, non-generic FluxIconData with a const unnamed '
        'constructor callable without arguments.',
      );
    }
  }
}
