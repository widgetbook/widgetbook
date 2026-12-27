import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/test.dart';
import 'package:widgetbook/widgetbook.dart';

/// A trivial widget; these stories are about where snapshots get written, not
/// about what is rendered.
class _Box extends StatelessWidget {
  const _Box();

  @override
  Widget build(BuildContext context) => const SizedBox.square(dimension: 10);
}

class _BoxArgs extends StoryArgs<_Box> {
  const _BoxArgs();

  @override
  List<Arg?> get list => const [];
}

class _BoxStory extends Story<_Box, _BoxArgs> {
  _BoxStory({super.name, super.scenarios})
    : super(
        args: const _BoxArgs(),
        builder: (context, args) => const _Box(),
      );
}

/// A component name no other test writes snapshots for.
const componentName = 'SameNamedComponent';

/// Mirrors the location `testWidgetbook` writes to.
const outputDir = 'build/.widgetbook';

/// The folders of the components, where `''` is the root.
const componentPaths = ['', 'same_named/material', 'same_named/custom'];

Future<void> main() async {
  for (final path in ['same_named', componentName]) {
    final directory = Directory('$outputDir/$path');
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  }

  final config = Config(
    components: [
      for (final path in componentPaths)
        Component<_Box, _BoxArgs>(
          name: componentName,
          path: path,
          stories: [
            _BoxStory(
              name: 'Story',
              scenarios: [
                Scenario<_Box, _BoxArgs>(name: 'scenario'),
              ],
            ),
          ],
        ),
    ],
  );

  await testWidgetbook(config);

  // Run after the scenario tests registered by `testWidgetbook` above.
  for (final path in componentPaths) {
    test('keeps the snapshot of the $componentName in "$path"', () {
      final parent = path.isEmpty ? outputDir : '$outputDir/$path';
      final basename = '$parent/$componentName/Story/scenario';
      final jsonFile = File('$basename.json');

      expect(File('$basename.png').existsSync(), isTrue);
      expect(jsonFile.existsSync(), isTrue);

      final metadata = jsonDecode(jsonFile.readAsStringSync()) as Map;
      expect(metadata['component'], {'name': componentName, 'path': path});
      expect((metadata['image'] as Map)['path'], '$basename.png');
    });
  }
}
