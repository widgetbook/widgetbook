import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:widgetbook_cli/src/analyzer/analyzer.dart';

/// The collectors look for a superclass named `Widget`, so the sources don't
/// need to depend on Flutter.
const source = '''
abstract class Widget {
  const Widget();
}

class PlainWidget extends Widget {}

class GenericWidget<T> extends Widget {}

class BoundedWidget<T extends Object, K> extends Widget {}

class PrimaryWidget(final String label) extends Widget;

class const ConstPrimaryWidget<T>(final T value) extends Widget;

class _PrivateWidget<T> extends Widget {}

class const _PrivatePrimaryWidget(final String label) extends Widget;

// widgetbook: ignore
class IgnoredWidget<T> extends Widget {}

class NotAWidget<T> {}
''';

const widgets = {
  'PlainWidget',
  'GenericWidget',
  'BoundedWidget',
  'PrimaryWidget',
  'ConstPrimaryWidget',
};

void main() {
  late Directory package;

  setUp(() {
    package = Directory.systemTemp.createTempSync('widget_collectors_test');
    File(p.join(package.path, 'lib', 'widgets.dart'))
      ..createSync(recursive: true)
      ..writeAsStringSync(source);
  });

  tearDown(() => package.deleteSync(recursive: true));

  test('$WidgetNameCollector collects names without type parameters '
      'and constructor parameters', () async {
    final names = await DeepAnalyzer(
      package.resolveSymbolicLinksSync(),
    ).collect(WidgetNameCollector());

    // Unlike [WidgetInfoCollector], abstract classes are included.
    expect(names, {'Widget', ...widgets});
  });

  test('$WidgetInfoCollector collects names without type parameters '
      'and constructor parameters', () async {
    final infos = await DeepAnalyzer(
      package.resolveSymbolicLinksSync(),
    ).collect(WidgetInfoCollector());

    expect(infos.map((info) => info.name).toSet(), widgets);
  });
}
