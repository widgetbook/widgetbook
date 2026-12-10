import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:widgetbook/src/core/docs/doc_markdown.dart';
import 'package:widgetbook/src/generator/framework/doc_comment.dart';

String _emit(Expression expression) =>
    expression.accept(DartEmitter()).toString();

void main() {
  group('cleanDocComment', () {
    test('strips `///` markers and one following space', () {
      expect(
        cleanDocComment('/// Summary.\n///\n///     indented code'),
        'Summary.\n\n    indented code',
      );
    });

    test('keeps `///` inside the text', () {
      expect(cleanDocComment('/// a /// b'), 'a /// b');
    });

    test('keeps trailing spaces for hard line breaks', () {
      expect(cleanDocComment('/// a  \n/// b'), 'a  \nb');
    });

    test('keeps Markdown in a single-line block comment', () {
      expect(
        cleanDocComment('/** **Important** widget. */'),
        '**Important** widget.',
      );
    });

    test('strips the border of block comments', () {
      expect(
        cleanDocComment('/**\n * **Bold** text.\n *\n * * Item\n */'),
        '**Bold** text.\n\n* Item',
      );
    });

    test('dedents block comments without a border', () {
      expect(
        cleanDocComment('/**\n  Summary.\n\n  * First\n      code\n  */'),
        'Summary.\n\n* First\n    code',
      );
    });

    test('keeps nested comments and `///` in block comment code', () {
      expect(
        cleanDocComment(
          '/**\n * ```dart\n * /* inner */\n * /// x\n * ```\n */',
        ),
        '```dart\n/* inner */\n/// x\n```',
      );
    });

    test('removes directives outside of code blocks only', () {
      expect(
        cleanDocComment(
          '/// {@template a}\n/// Text {@macro b} here.\n/// {@endtemplate}\n'
          '///\n/// ```\n/// {@tool snippet}\n/// ```',
        ),
        'Text  here.\n\n```\n{@tool snippet}\n```',
      );
    });

    test('only closes code blocks with a matching fence without info', () {
      expect(
        cleanDocComment(
          '/// ```\n/// ```dart\n/// {@macro x}\n/// ```\n/// {@macro y}',
        ),
        '```\n```dart\n{@macro x}\n```',
      );
    });

    test('does not open code blocks for inline code with backticks', () {
      expect(
        cleanDocComment(
          '/// ```dart``` is a tag\n/// {@macro foo}\n/// After.',
        ),
        '```dart``` is a tag\nAfter.',
      );
    });

    test('keeps directives in code spans', () {
      expect(
        cleanDocComment('/// Use `{@macro foo}` to {@macro bar}embed.'),
        'Use `{@macro foo}` to embed.',
      );
    });

    test('does not mistake emphasis for a block comment border', () {
      expect(
        cleanDocComment('/**\n  **Bold** text.\n  More.\n*/'),
        '**Bold** text.\nMore.',
      );
    });

    test('returns null for empty comments', () {
      expect(cleanDocComment(null), isNull);
      expect(cleanDocComment('/// {@category Widgets}'), isNull);
    });
  });

  group('docStringLiteral', () {
    test('uses a raw multi-line string when possible', () {
      expect(_emit(docStringLiteral(r'a\b $c')), r"r'''a\b $c'''");
    });

    test('escapes text that ends with a quote or contains triple quotes', () {
      expect(_emit(docStringLiteral("it's'")), r"'it\'s\''");
      expect(_emit(docStringLiteral("'''\n\$x\\")), r"'\'\'\'\n\$x\\'");
    });
  });

  group('normalizeReference', () {
    test('removes `new` and `()`', () {
      expect(normalizeReference('new Foo'), 'Foo');
      expect(normalizeReference('Foo.bar()'), 'Foo.bar');
    });

    test('returns null for non-identifiers', () {
      expect(normalizeReference('Press Enter'), isNull);
      expect(normalizeReference('1'), isNull);
    });
  });

  group('collectReferenceNames', () {
    test('collects shortcut, full and adjacent references', () {
      // The label of a full reference is collected too, as it is looked up if
      // the reference does not resolve.
      expect(
        collectReferenceNames(
          'Uses [A] [B], [foo()] and [text][C], but not `[D]`, [E](url), '
          r'\[F\] or [not a reference].',
        ),
        {'A', 'B', 'foo', 'C', 'text'},
      );
    });

    test('collects full references with formatted text', () {
      expect(collectReferenceNames('[`Foo`][Foo] and [*the* bar][Bar]'), {
        'Foo',
        'Bar',
      });
    });

    test('splits index access into separate references', () {
      expect(collectReferenceNames('matrix[row][col]'), {'row', 'col'});
    });
  });
}
