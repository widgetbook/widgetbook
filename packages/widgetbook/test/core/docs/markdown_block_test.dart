import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/src/core/workbench/docs_preview.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../helper/helper.dart';

const _buttonId = 'package:app/src/button.dart#Button';
const _cardId = 'package:app/src/card.dart#Card';

class _Args extends StoryArgs<SizedBox> {
  const _Args();

  @override
  List<Arg?> get list => const [];
}

class _Story extends Story<SizedBox, _Args> {
  _Story(String name)
    : super(
        name: name,
        args: const _Args(),
        builder: (_, __) => const SizedBox(),
      );
}

WidgetbookState _createState({
  required String docComment,
  Map<String, DocReference> docReferences = const {},
  bool buttonHasDocs = true,
}) {
  final card = Component<SizedBox, _Args>(
    name: 'Card',
    path: 'widgets',
    typeId: _cardId,
    docComment: docComment,
    docReferences: docReferences,
    stories: [_Story('Default')],
  );

  final button = Component<SizedBox, _Args>(
    name: 'Button',
    path: 'widgets',
    typeId: _buttonId,
    docsBuilder: buttonHasDocs ? null : (_) => [],
    stories: [_Story('Primary')],
  );

  return WidgetbookState(
    path: card.docsPath,
    config: Config(components: [card, button]),
  );
}

/// Finds the [TextSpan] with the given [text] in the rendered [RichText]s.
TextSpan? _findSpan(WidgetTester tester, String text) {
  TextSpan? result;
  for (final richText in tester.widgetList<RichText>(find.byType(RichText))) {
    richText.text.visitChildren((span) {
      if (span is TextSpan && span.text == text) result = span;
      return result == null;
    });
  }
  return result;
}

/// Taps the [TextSpan] with the given [text].
Future<void> _tapSpan(WidgetTester tester, String text) async {
  final span = _findSpan(tester, text);
  expect(span, isNotNull, reason: 'No span with text "$text" found');
  (span!.recognizer! as TapGestureRecognizer).onTap!();
  await tester.pumpAndSettle();
}

void main() {
  group('$MarkdownDocBlock', () {
    testWidgets('renders Markdown blocks', (tester) async {
      final state = _createState(
        docComment: '''
A **bold** summary.

## Usage

```dart
Card(child: Text('hi'))
```

* First
* Second''',
      );

      await tester.pumpWidgetWithState(
        state: state,
        builder: (_) => const DocsPreview(),
      );
      await tester.pumpAndSettle();

      expect(find.text('A bold summary.', findRichText: true), findsOneWidget);
      expect(find.text('Usage', findRichText: true), findsOneWidget);
      expect(find.text("Card(child: Text('hi'))"), findsOneWidget);
      expect(find.text('First', findRichText: true), findsOneWidget);
      expect(find.text('Second', findRichText: true), findsOneWidget);
      expect(find.text('•'), findsNWidgets(2));
    });

    testWidgets(
      'links references to the docs of their component',
      (tester) async {
        final state = _createState(
          docComment: 'Use a [Button] or [Button.new].',
          docReferences: const {
            'Button': DocReference(_buttonId),
            'Button.new': DocReference(_buttonId),
          },
        );

        await tester.pumpWidgetWithState(
          state: state,
          builder: (_) => const DocsPreview(),
        );
        await tester.pumpAndSettle();

        await _tapSpan(tester, 'Button');

        expect(state.path, 'widgets/Button/Docs');
      },
    );

    testWidgets(
      'links references to the first story of components without docs',
      (tester) async {
        final state = _createState(
          docComment: 'Use a [Button].',
          docReferences: const {'Button': DocReference(_buttonId)},
          buttonHasDocs: false,
        );

        await tester.pumpWidgetWithState(
          state: state,
          // Navigating to a story leaves the docs page.
          builder: (context) => WidgetbookState.of(context).docs == null
              ? const SizedBox()
              : const DocsPreview(),
        );
        await tester.pumpAndSettle();

        await _tapSpan(tester, 'Button');

        expect(state.path, 'widgets/Button/Primary');
      },
    );

    testWidgets(
      'renders unresolved references and self-references as code',
      (tester) async {
        final state = _createState(
          docComment: 'Shows a [label] next to a [Missing] widget.',
          docReferences: const {'label': DocReference(_cardId)},
        );

        await tester.pumpWidgetWithState(
          state: state,
          builder: (_) => const DocsPreview(),
        );
        await tester.pumpAndSettle();

        expect(_findSpan(tester, 'label')?.recognizer, isNull);
        expect(_findSpan(tester, 'Missing')?.recognizer, isNull);
        expect(
          find.text(
            'Shows a label next to a Missing widget.',
            findRichText: true,
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'links references without a component to their API docs',
      (tester) async {
        final state = _createState(
          docComment: 'Uses a [Color].',
          docReferences: const {
            'Color': DocReference(
              'dart:ui#Color',
              url: 'https://api.flutter.dev/flutter/dart-ui/Color-class.html',
            ),
          },
        );

        await tester.pumpWidgetWithState(
          state: state,
          builder: (_) => const DocsPreview(),
        );
        await tester.pumpAndSettle();

        expect(_findSpan(tester, 'Color')?.recognizer, isNotNull);
      },
    );
  });
}
