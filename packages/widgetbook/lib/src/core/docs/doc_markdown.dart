// This library is shared by the runtime (`MarkdownDocBlock`) and the
// generator, so it must not depend on Flutter.

import 'package:markdown/markdown.dart' as md;

/// The tag of the elements that [parseDocMarkdown] creates for dartdoc
/// references (e.g. `[Foo]`, `[Foo.bar()]` or `[text][Foo]`).
///
/// Its attributes are the normalized [referenceNameAttribute], the
/// [referenceSourceAttribute] as written, and, for full references whose
/// text is itself a reference (e.g. `matrix[row][col]`), the
/// [referenceLabelAttribute]. Full references have the parsed text as
/// children.
const docReferenceTag = 'doc-reference';

const referenceNameAttribute = 'name';
const referenceSourceAttribute = 'source';
const referenceLabelAttribute = 'label';

/// The tag of the elements that [parseDocMarkdown] creates for raw HTML
/// blocks, holding their text without tags and comments.
const htmlBlockTag = 'html-block';

/// Parses [data] the way dartdoc parses doc comments: CommonMark with tables,
/// strikethrough and autolinks, but without GitHub's task lists and
/// footnotes, which dartdoc does not support either.
///
/// dartdoc references become [docReferenceTag] elements, and raw HTML blocks
/// become [htmlBlockTag] elements.
List<md.Node> parseDocMarkdown(String data) {
  final document = md.Document(
    extensionSet: md.ExtensionSet.none,
    blockSyntaxes: const [
      _HtmlBlockSyntax(),
      md.FencedCodeBlockSyntax(),
      md.TableSyntax(),
    ],
    inlineSyntaxes: [
      _DocLinkSyntax(),
      md.StrikethroughSyntax(),
      md.AutolinkExtensionSyntax(),
    ],
    // The nodes are rendered as widgets, not as HTML.
    encodeHtml: false,
  );

  return document.parse(data);
}

/// Matches dartdoc references to Dart elements, e.g. `Foo`, `Foo.bar` or
/// `foo`, after [normalizeReference].
final _identifierRegExp = RegExp(
  r'^[A-Za-z_$][\w$]*(?:\.[A-Za-z_$][\w$]*)*$',
);

/// Normalizes a reference [name] the way dartdoc does, by removing the
/// deprecated `new` prefix and the optional `()` suffix.
///
/// Returns `null` if [name] does not reference a Dart element.
String? normalizeReference(String name) {
  var result = name.trim();
  if (result.startsWith('new ')) result = result.substring(4).trim();
  if (result.endsWith('()')) result = result.substring(0, result.length - 2);
  return _identifierRegExp.hasMatch(result) ? result : null;
}

/// The normalized names of all references in the doc comment [data], as
/// `MarkdownDocBlock` looks them up.
Set<String> collectReferenceNames(String data) {
  final names = <String>{};

  void visit(List<md.Node> nodes) {
    for (final node in nodes) {
      if (node is! md.Element) continue;

      if (node.tag == docReferenceTag) {
        names.add(node.attributes[referenceNameAttribute]!);
        // If the name of a full reference cannot be resolved, its text is
        // looked up as a reference, e.g. in `matrix[row][col]`.
        if (node.attributes[referenceLabelAttribute] case final label?) {
          names.add(label);
        }
      }

      visit(node.children ?? const []);
    }
  }

  visit(parseDocMarkdown(data));
  return names;
}

/// Parses dartdoc references, which are written as Markdown reference links
/// without a definition: shortcut references (`[Foo]`, `[Foo][]`) and full
/// references (`[text][Foo]`).
///
/// Being part of the inline parser, escaped brackets (`\[Foo\]`), code spans
/// and formatted text are handled like in any other Markdown link.
class _DocLinkSyntax extends md.LinkSyntax {
  _DocLinkSyntax() : super(linkResolver: _resolveShortcut);

  static md.Node? _resolveShortcut(String text, [String? _]) {
    final name = normalizeReference(text);
    if (name == null) return null;

    return md.Element(docReferenceTag, [])
      ..attributes[referenceNameAttribute] = name
      ..attributes[referenceSourceAttribute] = '[$text]';
  }

  @override
  Iterable<md.Node>? close(
    md.InlineParser parser,
    covariant md.SimpleDelimiter opener,
    md.Delimiter? closer, {
    String? tag,
    required List<md.Node> Function() getChildren,
  }) {
    // The parser is at the `]` closing the text. A full reference continues
    // with `[name]`, which `LinkSyntax` would only pass to the resolver
    // without the text.
    final source = parser.source;
    final targetStart = parser.pos + 1;

    // A collapsed reference (`[Foo][]`) is a shortcut reference.
    if (source.startsWith('[]', targetStart)) {
      final text = source.substring(opener.endPos, parser.pos);
      final reference = _resolveShortcut(text);
      if (reference is md.Element && !_isDefinedLink(parser, text)) {
        reference.attributes[referenceSourceAttribute] = '[$text][]';
        // Continue after the `]` of `[]`.
        parser.pos = targetStart + 1;
        return [reference];
      }
    }

    if (targetStart < source.length && source[targetStart] == '[') {
      final targetEnd = source.indexOf(']', targetStart + 1);
      final target = targetEnd == -1
          ? null
          : source.substring(targetStart + 1, targetEnd);
      final name = target == null || target.contains('[')
          ? null
          : normalizeReference(target);

      if (name != null && !_isDefinedLink(parser, target!)) {
        final text = source.substring(opener.endPos, parser.pos);
        final children = getChildren();
        // Continue after the `]` closing the name.
        parser.pos = targetEnd;

        return [
          md.Element(docReferenceTag, children)
            ..attributes[referenceNameAttribute] = name
            ..attributes[referenceSourceAttribute] = '[$text][$target]'
            ..attributes.addAll({
              if (normalizeReference(text) case final label?)
                referenceLabelAttribute: label,
            }),
        ];
      }
    }

    return super.close(
      parser,
      opener,
      closer,
      tag: tag,
      getChildren: getChildren,
    );
  }

  /// Whether [label] is defined as a Markdown link reference definition
  /// (e.g. `[label]: https://example.com`) in the document.
  bool _isDefinedLink(md.InlineParser parser, String label) {
    final normalized = label.trim().replaceAll(RegExp(r'\s+'), ' ');
    return parser.document.linkReferences.keys.any(
      (key) => key.toLowerCase() == normalized.toLowerCase(),
    );
  }
}

/// Parses raw HTML blocks into [htmlBlockTag] elements holding their text
/// without tags and comments, as HTML is not rendered.
class _HtmlBlockSyntax extends md.HtmlBlockSyntax {
  const _HtmlBlockSyntax();

  static final _htmlRegExp = RegExp(r'<!--.*?-->|<[^>]*>', dotAll: true);

  @override
  md.Node parse(md.BlockParser parser) {
    final node = super.parse(parser);
    final text = node.textContent.replaceAll(_htmlRegExp, '').trim();

    return md.Element(htmlBlockTag, [if (text.isNotEmpty) md.Text(text)]);
  }
}
