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

    testWidgets(
      'links self-references to their API docs',
      (tester) async {
        final state = _createState(
          docComment: 'Sized by [size].',
          docReferences: const {
            'size': DocReference(
              _cardId,
              url: 'https://api.flutter.dev/flutter/widgets/Card/size.html',
            ),
          },
        );

        await tester.pumpWidgetWithState(
          state: state,
          builder: (_) => const DocsPreview(),
        );
        await tester.pumpAndSettle();

        expect(_findSpan(tester, 'size')?.recognizer, isNotNull);
      },
    );

    testWidgets(
      'links full references with their label',
      (tester) async {
        final state = _createState(
          docComment: 'Use [a button][Button] or [x][Missing].',
          docReferences: const {'Button': DocReference(_buttonId)},
        );

        await tester.pumpWidgetWithState(
          state: state,
          builder: (_) => const DocsPreview(),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Use a button or xMissing.', findRichText: true),
          findsOneWidget,
        );

        await _tapSpan(tester, 'a button');

        expect(state.path, 'widgets/Button/Docs');
      },
    );

    testWidgets(
      'renders tables, quotes, rules and nested and ordered lists',
      (tester) async {
        await tester.pumpWidgetWithMaterialApp(
          const SingleChildScrollView(
            child: MarkdownDocBlock('''
| Name | Value |
| :--- | ----: |
| a    | 1     |

> A quote.

---

3. Third
4. Fourth
   * Nested'''),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(Table), findsOneWidget);
        expect(find.text('Value', findRichText: true), findsOneWidget);
        expect(find.text('A quote.', findRichText: true), findsOneWidget);
        expect(find.byType(Divider), findsOneWidget);
        expect(find.text('3.'), findsOneWidget);
        expect(find.text('4.'), findsOneWidget);
        expect(find.text('Nested', findRichText: true), findsOneWidget);
      },
    );

    testWidgets(
      'keeps unresolved references as written by default',
      (tester) async {
        await tester.pumpWidgetWithMaterialApp(
          const MarkdownDocBlock('Press [Enter] to submit list[i].'),
        );

        expect(
          find.text('Press [Enter] to submit list[i].', findRichText: true),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'only links URLs with web or mail schemes',
      (tester) async {
        await tester.pumpWidgetWithMaterialApp(
          const MarkdownDocBlock(
            '[web](https://widgetbook.io) and [script](javascript:alert(1))',
          ),
        );

        expect(_findSpan(tester, 'script')?.recognizer, isNull);

        // Opening the link fails in tests, which must not throw.
        await _tapSpan(tester, 'web');
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'hides HTML comments and tags of HTML blocks',
      (tester) async {
        await tester.pumpWidgetWithMaterialApp(
          const MarkdownDocBlock(
            '<!-- hidden -->\n\n<div>\nShown\n</div>\n\nVisible.',
          ),
        );

        expect(find.textContaining('hidden', findRichText: true), findsNothing);
        expect(find.textContaining('<div>', findRichText: true), findsNothing);
        expect(find.text('Shown'), findsOneWidget);
        expect(find.text('Visible.', findRichText: true), findsOneWidget);
      },
    );

    testWidgets(
      'makes linked images tappable',
      (tester) async {
        await tester.pumpWidgetWithMaterialApp(
          const MarkdownDocBlock(
            '[![Badge](https://widgetbook.io/badge.png)](https://widgetbook.io)',
          ),
        );

        expect(
          find.ancestor(
            of: find.byType(Image),
            matching: find.byType(GestureDetector),
          ),
          findsWidgets,
        );
      },
    );

    testWidgets(
      'keeps a tap on a link when rebuilt during the tap',
      (tester) async {
        final state = _createState(
          docComment: '[Button]',
          docReferences: const {'Button': DocReference(_buttonId)},
        );

        await tester.pumpWidgetWithState(
          state: state,
          builder: (context) => WidgetbookState.of(context).docs == null
              ? const SizedBox()
              : const DocsPreview(),
        );
        await tester.pumpAndSettle();

        final link = find.descendant(
          of: find.byType(MarkdownDocBlock),
          matching: find.byType(RichText),
        );
        // The text starts at the left of the full-width paragraph.
        final gesture = await tester.startGesture(
          tester.getTopLeft(link) + const Offset(8, 8),
        );

        // Rebuilds the docs while the pointer is down.
        state.updateQuery('');
        await tester.pump();

        await gesture.up();
        await tester.pumpAndSettle();

        expect(state.path, 'widgets/Button/Docs');
      },
    );

    testWidgets(
      'keeps inline text that starts with angle brackets',
      (tester) async {
        await tester.pumpWidgetWithMaterialApp(
          const MarkdownDocBlock(
            '* <T> is the type\n* `List` <String> of **names**',
          ),
        );

        expect(
          find.text('<T> is the type', findRichText: true),
          findsOneWidget,
        );
        expect(
          find.text('List <String> of names', findRichText: true),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'keeps escaped brackets and formatted reference text',
      (tester) async {
        await tester.pumpWidgetWithMaterialApp(
          const MarkdownDocBlock(
            r'Escaped \[Button\], linked [`the` *button*][Button].',
            references: {'Button': DocReference(_buttonId)},
            unresolvedReferencesAsCode: true,
          ),
        );

        expect(
          find.text('Escaped [Button], linked the button.', findRichText: true),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'keeps unresolved full references as written by default',
      (tester) async {
        await tester.pumpWidgetWithMaterialApp(
          const MarkdownDocBlock('Call [foo][bar()] or [a][new Baz][].'),
        );

        expect(
          find.text('Call [foo][bar()] or [a][new Baz][].', findRichText: true),
          findsOneWidget,
        );
      },
    );

    testWidgets('updates when its references change', (tester) async {
      await tester.pumpWidgetWithMaterialApp(const MarkdownDocBlock('[Foo]'));
      expect(find.text('[Foo]', findRichText: true), findsOneWidget);

      await tester.pumpWidgetWithMaterialApp(
        const MarkdownDocBlock(
          '[Foo]',
          references: {
            'Foo': DocReference('a#Foo', url: 'https://widgetbook.io'),
          },
        ),
      );
      expect(_findSpan(tester, 'Foo')?.recognizer, isNotNull);
    });

    testWidgets('updates when its data changes', (tester) async {
      await tester.pumpWidgetWithMaterialApp(const MarkdownDocBlock('First'));
      await tester.pumpWidgetWithMaterialApp(const MarkdownDocBlock('Second'));

      expect(find.text('Second', findRichText: true), findsOneWidget);
      expect(find.text('First', findRichText: true), findsNothing);
    });
  });

  group('$DartCommentDocBlock', () {
    testWidgets('shows a placeholder without a doc comment', (tester) async {
      final state = WidgetbookState(
        path: 'Empty/Docs',
        config: Config(
          components: [
            Component<SizedBox, _Args>(
              name: 'Empty',
              stories: [_Story('Default')],
            ),
          ],
        ),
      );

      await tester.pumpWidgetWithState(
        state: state,
        builder: (_) => const DocsPreview(),
      );
      await tester.pumpAndSettle();

      expect(find.text('No documentation available.'), findsOneWidget);
    });
  });
}
