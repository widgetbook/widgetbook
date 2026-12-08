import 'package:flutter/gestures.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../framework/component.dart';
import '../state/state.dart';
import 'docs.dart';

/// A [DocBlock] that renders [data] as Markdown, the same way dartdoc renders
/// doc comments.
///
/// References in square brackets (e.g. `[Foo]` or `[Foo.bar]`) are looked up
/// in [references]:
///
/// * If the referenced type has a [Component] in the Widgetbook, the
///   reference links to the docs of that component.
/// * Otherwise, if the reference has a [DocReference.url] (e.g. for types of
///   the Flutter SDK), the reference links to its API docs.
/// * Otherwise, the reference is rendered as code, like dartdoc renders
///   references it cannot resolve.
class MarkdownDocBlock extends DocBlock {
  const MarkdownDocBlock(
    this.data, {
    super.key,
    this.references = const {},
  });

  /// The Markdown content to render.
  final String data;

  /// The resolved references in [data], keyed by their source text.
  final Map<String, DocReference> references;

  @override
  Widget build(BuildContext context) {
    return _MarkdownView(data: data, references: references);
  }
}

/// The attribute that marks an `a` element as a dartdoc-style reference,
/// holding the normalized reference name.
const _referenceAttribute = 'data-reference';

/// Matches references to Dart elements, e.g. `Foo`, `Foo.bar` or `foo`.
final _referenceRegExp = RegExp(r'^[A-Za-z_$][\w$]*(?:\.[A-Za-z_$][\w$]*)*$');

/// Normalizes a reference [name] the way dartdoc does, by removing the
/// deprecated `new` prefix and the optional `()` suffix.
String _normalizeReference(String name) {
  var result = name.trim();
  if (result.startsWith('new ')) result = result.substring(4).trim();
  if (result.endsWith('()')) result = result.substring(0, result.length - 2);
  return result;
}

/// Parses [data] into Markdown nodes, turning `[Foo]` references into
/// reference elements.
List<md.Node> _parse(String data) {
  final document = md.Document(
    extensionSet: md.ExtensionSet.gitHubFlavored,
    encodeHtml: false,
    linkResolver: (name, [_]) {
      final reference = _normalizeReference(name);
      if (!_referenceRegExp.hasMatch(reference)) return null;

      return md.Element('a', [md.Element.text('code', reference)])
        ..attributes[_referenceAttribute] = reference;
    },
  );

  return document.parse(data);
}

class _MarkdownView extends StatefulWidget {
  const _MarkdownView({
    required this.data,
    required this.references,
  });

  final String data;
  final Map<String, DocReference> references;

  @override
  State<_MarkdownView> createState() => _MarkdownViewState();
}

class _MarkdownViewState extends State<_MarkdownView> {
  late List<md.Node> _nodes = _parse(widget.data);
  final _recognizers = <TapGestureRecognizer>[];

  @override
  void didUpdateWidget(_MarkdownView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) {
      _nodes = _parse(widget.data);
    }
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  @override
  Widget build(BuildContext context) {
    _disposeRecognizers();

    final builder = _MarkdownBuilder(
      theme: Theme.of(context),
      onLinkTap: (element) => _resolveLink(context, element),
      createRecognizer: (onTap) {
        final recognizer = TapGestureRecognizer()..onTap = onTap;
        _recognizers.add(recognizer);
        return recognizer;
      },
    );

    return builder.buildColumn(_nodes);
  }

  /// Returns the callback for tapping the link [element], or `null` if the
  /// link cannot be followed, in which case it is not rendered as a link.
  VoidCallback? _resolveLink(BuildContext context, md.Element element) {
    final referenceName = element.attributes[_referenceAttribute];
    if (referenceName == null) {
      final uri = Uri.tryParse(element.attributes['href'] ?? '');
      if (uri == null || !uri.hasScheme) return null;
      return () => launchUrl(uri);
    }

    final reference = widget.references[referenceName];
    if (reference == null) return null;

    final state = WidgetbookState.maybeOf(context);
    final component = state?.config.components
        .where((component) => component.typeId == reference.id)
        .firstOrNull;

    if (state != null && component != null) {
      // References to the current component (e.g. to its own fields) would
      // navigate to the page that is already shown.
      if (identical(component, state.component)) return null;

      final path = _componentPath(state, component);
      if (path != null) return () => state.updatePath(path);
    }

    final url = reference.url;
    if (url == null) return null;
    return () => launchUrl(Uri.parse(url));
  }

  /// The path of the [component]'s docs, or of its first story if the
  /// component has no docs.
  String? _componentPath(WidgetbookState state, Component component) {
    if (state.root.findByPath(component.docsPath) != null) {
      return component.docsPath;
    }

    return component.stories.firstOrNull?.path;
  }
}

/// Converts Markdown nodes into widgets, styled after dartdoc.
class _MarkdownBuilder {
  _MarkdownBuilder({
    required this.theme,
    required this.onLinkTap,
    required this.createRecognizer,
  });

  final ThemeData theme;
  final VoidCallback? Function(md.Element element) onLinkTap;
  final GestureRecognizer Function(VoidCallback onTap) createRecognizer;

  static const _blockSpacing = 12.0;

  static const _blockTags = {
    'blockquote',
    'h1',
    'h2',
    'h3',
    'h4',
    'h5',
    'h6',
    'hr',
    'li',
    'ol',
    'p',
    'pre',
    'table',
    'ul',
  };

  TextStyle get _bodyStyle => theme.textTheme.bodyMedium ?? const TextStyle();

  TextStyle get _codeStyle => TextStyle(
    // The Roboto Mono font bundled with Widgetbook, see `Themes`.
    fontFamily: 'packages/widgetbook/RobotoMono',
    fontSize: (_bodyStyle.fontSize ?? 14) * 0.9,
  );

  Color get _codeBackground =>
      theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5);

  Widget buildColumn(List<md.Node> nodes) {
    final children = _buildBlocks(nodes);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) const SizedBox(height: _blockSpacing),
          child,
        ],
      ],
    );
  }

  /// Builds the block-level [nodes], wrapping consecutive inline nodes (e.g.
  /// in tight list items) into paragraphs.
  List<Widget> _buildBlocks(List<md.Node> nodes) {
    final blocks = <Widget>[];
    final inlines = <md.Node>[];

    void flushInlines() {
      if (inlines.isEmpty) return;
      blocks.add(_buildText(List.of(inlines), _bodyStyle));
      inlines.clear();
    }

    for (final node in nodes) {
      if (node is md.Element && _blockTags.contains(node.tag)) {
        flushInlines();
        blocks.add(_buildBlock(node));
      } else {
        inlines.add(node);
      }
    }

    flushInlines();
    return blocks;
  }

  Widget _buildBlock(md.Element element) {
    final textTheme = theme.textTheme;

    return switch (element.tag) {
      'h1' => _buildHeading(element, textTheme.titleLarge),
      'h2' => _buildHeading(element, textTheme.titleMedium),
      'h3' || 'h4' || 'h5' || 'h6' => _buildHeading(
        element,
        textTheme.titleSmall,
      ),
      'ul' || 'ol' => _buildList(element),
      'pre' => _buildCodeBlock(element),
      'blockquote' => _buildBlockquote(element),
      'hr' => const Divider(height: 1),
      'table' => _buildTable(element),
      _ => _buildText(element.children ?? const [], _bodyStyle),
    };
  }

  Widget _buildHeading(md.Element element, TextStyle? style) {
    return Padding(
      padding: const EdgeInsets.only(top: _blockSpacing / 2),
      child: _buildText(
        element.children ?? const [],
        style ?? _bodyStyle.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildList(md.Element element) {
    final ordered = element.tag == 'ol';
    final start = int.tryParse(element.attributes['start'] ?? '') ?? 1;
    final items = (element.children ?? const [])
        .whereType<md.Element>()
        .where((child) => child.tag == 'li')
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, item) in items.indexed)
          Padding(
            padding: EdgeInsets.only(top: index == 0 ? 0 : _blockSpacing / 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 24,
                  child: Text(
                    ordered ? '${start + index}.' : '•',
                    style: _bodyStyle,
                  ),
                ),
                Expanded(
                  child: buildColumn(item.children ?? const []),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildCodeBlock(md.Element element) {
    final code = element.textContent.replaceFirst(RegExp(r'\n$'), '');

    return DecoratedBox(
      decoration: BoxDecoration(
        color: _codeBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(12),
        child: Text(
          code,
          style: _bodyStyle.merge(_codeStyle).copyWith(height: 1.5),
        ),
      ),
    );
  }

  Widget _buildBlockquote(md.Element element) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: theme.colorScheme.outlineVariant,
            width: 4,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: buildColumn(element.children ?? const []),
      ),
    );
  }

  Widget _buildTable(md.Element element) {
    final rows = <md.Element>[];
    for (final section
        in (element.children ?? const []).whereType<md.Element>()) {
      rows.addAll(
        (section.children ?? const []).whereType<md.Element>().where(
          (row) => row.tag == 'tr',
        ),
      );
    }

    if (rows.isEmpty) return const SizedBox.shrink();

    final columns = rows
        .map((row) => row.children?.length ?? 0)
        .reduce((a, b) => a > b ? a : b);

    return Table(
      defaultColumnWidth: const IntrinsicColumnWidth(),
      border: TableBorder.all(color: theme.colorScheme.outlineVariant),
      children: [
        for (final row in rows)
          TableRow(
            children: [
              for (var index = 0; index < columns; index++)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: switch (row.children?.elementAtOrNull(index)) {
                    final md.Element cell => _buildText(
                      cell.children ?? const [],
                      cell.tag == 'th'
                          ? _bodyStyle.copyWith(fontWeight: FontWeight.bold)
                          : _bodyStyle,
                    ),
                    _ => const SizedBox.shrink(),
                  },
                ),
            ],
          ),
      ],
    );
  }

  Widget _buildText(List<md.Node> nodes, TextStyle style) {
    return Text.rich(
      TextSpan(children: _buildInlines(nodes, style, null)),
      style: style,
    );
  }

  List<InlineSpan> _buildInlines(
    List<md.Node> nodes,
    TextStyle style,
    GestureRecognizer? recognizer,
  ) {
    return [
      for (final node in nodes) ..._buildInline(node, style, recognizer),
    ];
  }

  List<InlineSpan> _buildInline(
    md.Node node,
    TextStyle style,
    GestureRecognizer? recognizer,
  ) {
    final cursor = recognizer == null
        ? MouseCursor.defer
        : SystemMouseCursors.click;

    if (node is md.Text) {
      return [
        TextSpan(
          // Soft line breaks are rendered as spaces, like in HTML.
          text: node.text.replaceAll('\n', ' '),
          style: style,
          recognizer: recognizer,
          mouseCursor: cursor,
        ),
      ];
    }

    if (node is! md.Element) return const [];

    final children = node.children ?? const <md.Node>[];

    switch (node.tag) {
      case 'em':
        return _buildInlines(
          children,
          style.copyWith(fontStyle: FontStyle.italic),
          recognizer,
        );
      case 'strong':
        return _buildInlines(
          children,
          style.copyWith(fontWeight: FontWeight.bold),
          recognizer,
        );
      case 'del':
        return _buildInlines(
          children,
          style.copyWith(decoration: TextDecoration.lineThrough),
          recognizer,
        );
      case 'code':
        return [
          TextSpan(
            text: node.textContent,
            style: style
                .merge(_codeStyle)
                .copyWith(backgroundColor: _codeBackground),
            recognizer: recognizer,
            mouseCursor: cursor,
          ),
        ];
      case 'br':
        return const [TextSpan(text: '\n')];
      case 'img':
        return [
          TextSpan(text: node.attributes['alt'] ?? '', style: style),
        ];
      case 'a':
        final onTap = onLinkTap(node);
        if (onTap == null) {
          return _buildInlines(children, style, recognizer);
        }

        return _buildInlines(
          children,
          style.copyWith(color: theme.colorScheme.primary),
          createRecognizer(onTap),
        );
      default:
        return _buildInlines(children, style, recognizer);
    }
  }
}
