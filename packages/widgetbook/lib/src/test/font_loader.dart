import 'package:flutter/services.dart';
import 'package:meta/meta.dart';

import 'font_manifest.dart';

/// Loads all fonts included in pubspec.yaml or dependencies.
///
/// There is no way to easily load the Material or Cupertino fonts.
/// To make them available in tests, an app needs to include
/// their own copies of them.
///
/// Widgetbook supplies Roboto because it is free to use.
Future<void> loadFonts() async {
  final fontManifest = await rootBundle.loadStructuredData(
    'FontManifest.json',
    (json) async => FontManifest.fromJson(json),
  );

  final names = fontFamilyNames(
    fontManifest.families.map((family) => family.name),
  );

  for (final family in fontManifest.families) {
    for (final name in names[family.name] ?? {family.name}) {
      final fontLoader = FontLoader(name);

      for (final font in family.fonts) {
        fontLoader.addFont(rootBundle.load(font.asset));
      }

      await fontLoader.load();
    }
  }
}

/// The bundled Roboto font of Widgetbook, as registered in the font manifest
/// of apps that depend on Widgetbook.
const _widgetbookRoboto = 'packages/widgetbook/Roboto';

/// Returns the names to register each of the [declaredFamilies] (as listed
/// in the font manifest) under.
///
/// Fonts are registered under their declared name, which is also how
/// Widgetbook's UI references its own fonts (e.g.
/// `packages/widgetbook/Roboto`). Widgetbook's Roboto is also registered as
/// `Roboto`, Material's default font, so that Material's default text renders
/// in snapshots, unless the app declares its own `Roboto`.
@visibleForTesting
Map<String, Set<String>> fontFamilyNames(Iterable<String> declaredFamilies) {
  final declared = declaredFamilies.toSet();

  return {
    for (final family in declared)
      family: {
        family,
        if (family == _widgetbookRoboto && !declared.contains('Roboto'))
          'Roboto',
      },
  };
}
