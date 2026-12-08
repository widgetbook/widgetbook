import 'package:flutter/services.dart';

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

  for (final family in fontManifest.families) {
    // Fonts of dependencies are registered as `packages/<package>/<family>`,
    // which is how Widgetbook's own UI references its fonts. Widgetbook's
    // fonts are also registered without that prefix, so that any font
    // included here (e.g. Roboto, Material's default) works in snapshots.
    final names = {
      family.name,
      family.name.replaceAll('packages/widgetbook/', ''),
    };

    for (final name in names) {
      final fontLoader = FontLoader(name);

      for (final font in family.fonts) {
        fontLoader.addFont(rootBundle.load(font.asset));
      }

      await fontLoader.load();
    }
  }
}
