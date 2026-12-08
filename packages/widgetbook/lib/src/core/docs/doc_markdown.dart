// This library is shared by the runtime (`MarkdownDocBlock`) and the
// generator, so it must not depend on Flutter.

import 'package:markdown/markdown.dart' as md;

/// Parses [data] the way dartdoc parses doc comments: CommonMark with tables,
/// strikethrough and autolinks, but without GitHub's task lists and
/// footnotes, which dartdoc does not support either.
List<md.Node> parseDocMarkdown(String data) {
  final document = md.Document(
    extensionSet: md.ExtensionSet.none,
    blockSyntaxes: const [
      md.FencedCodeBlockSyntax(),
      md.TableSyntax(),
    ],
    inlineSyntaxes: [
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

/// Matches full references (`[text][Foo]`) and shortcut references
/// (`[Foo]`) in text that was not parsed as a Markdown link.
final _referenceRegExp = RegExp(r'\[([^\[\]]+)\]\[([^\[\]]+)\]|\[([^\[\]]+)\]');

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

/// A piece of doc comment text, as split by [splitReferences].
sealed class DocTextPart {
  const DocTextPart();
}

/// Plain text without references.
final class DocText extends DocTextPart {
  const DocText(this.text);

  final String text;
}

/// A reference to the Dart element [name] (already normalized), either as a
/// shortcut reference (`[name]`) or as a full reference with a custom
/// [label] (`[label][name]`).
final class DocReferenceText extends DocTextPart {
  const DocReferenceText(this.name, {this.label, required this.source});

  final String name;
  final String? label;

  /// The source text of the reference, including its brackets.
  final String source;
}

/// Splits [text] into plain text and references.
///
/// Unlike Markdown links, which `package:markdown` already parses, dartdoc
/// references are written as reference links without a definition, which
/// Markdown leaves as plain text.
List<DocTextPart> splitReferences(String text) {
  final parts = <DocTextPart>[];
  var start = 0;

  for (final match in _referenceRegExp.allMatches(text)) {
    if (match.start > start) {
      parts.add(DocText(text.substring(start, match.start)));
    }

    final label = match[1];
    final fullName = match[2];
    final shortcutName = match[3];

    if (label != null && fullName != null) {
      final name = normalizeReference(fullName);
      if (name != null) {
        parts.add(DocReferenceText(name, label: label, source: match[0]!));
      } else {
        // Not a reference to a Dart element, e.g. `matrix[row][col]` where
        // only parts may be references.
        parts.addAll(splitReferences('[$label]'));
        parts.addAll(splitReferences('[$fullName]'));
      }
    } else {
      final name = normalizeReference(shortcutName!);
      parts.add(
        name == null
            ? DocText(match[0]!)
            : DocReferenceText(name, source: match[0]!),
      );
    }

    start = match.end;
  }

  if (start < text.length) parts.add(DocText(text.substring(start)));
  return parts;
}

/// The elements whose text is not scanned for references.
const _verbatimTags = {'a', 'code', 'pre'};

/// Returns [nodes] with adjacent [md.Text] nodes merged, as the Markdown
/// parser splits unresolved reference links (e.g. `[Foo]`) into several
/// text nodes.
List<md.Node> mergeTextNodes(List<md.Node> nodes) {
  final result = <md.Node>[];
  for (final node in nodes) {
    final previous = result.lastOrNull;
    if (node is md.Text && previous is md.Text) {
      result[result.length - 1] = md.Text(previous.text + node.text);
    } else {
      result.add(node);
    }
  }
  return result;
}

/// Calls [onText] for each text of [nodes] that may contain references,
/// skipping links and code.
void visitReferenceTexts(
  List<md.Node> nodes,
  void Function(String text) onText,
) {
  for (final node in mergeTextNodes(nodes)) {
    switch (node) {
      case md.Text(:final text):
        onText(text);
      case md.Element(:final tag, :final children?)
          when !_verbatimTags.contains(tag):
        visitReferenceTexts(children, onText);
      default:
        break;
    }
  }
}

/// The normalized names of all references in the doc comment [data], as
/// `MarkdownDocBlock` looks them up.
Set<String> collectReferenceNames(String data) {
  final names = <String>{};
  visitReferenceTexts(parseDocMarkdown(data), (text) {
    for (final part in splitReferences(text)) {
      if (part is DocReferenceText) {
        names.add(part.name);
        // If the name of a full reference cannot be resolved, its label is
        // looked up as a reference, e.g. in `matrix[row][col]`.
        if (part.label case final label?) {
          if (normalizeReference(label) case final labelName?) {
            names.add(labelName);
          }
        }
      }
    }
  });
  return names;
}
