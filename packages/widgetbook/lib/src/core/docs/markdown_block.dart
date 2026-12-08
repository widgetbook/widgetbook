import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../framework/component.dart';
import '../state/state.dart';
import 'doc_markdown.dart';
import 'docs.dart';

/// A [DocBlock] that renders [data] as Markdown, styled after dartdoc.
///
/// References in square brackets (e.g. `[Foo]`, `[Foo.bar]` or
/// `[text][Foo]`) are looked up in [references]:
///
/// * If the referenced type has a [Component] in the Widgetbook, the
///   reference links to the docs of that component (or to its first story,
///   if it has no docs).
/// * Otherwise, if the reference has a [DocReference.url] (e.g. for elements
///   of the Flutter SDK), the reference links to its API docs.
/// * Otherwise, the reference is rendered as code.
///
/// References that are not in [references] are kept as they are written,
/// unless [unresolvedReferencesAsCode] is `true`, in which case they are
/// rendered as code, like dartdoc renders references it cannot resolve.
class MarkdownDocBlock extends DocBlock {
  const MarkdownDocBlock(
    this.data, {
    super.key,
    this.references = const {},
    this.unresolvedReferencesAsCode = false,
  });

  /// The Markdown content to render.
  final String data;

  /// The resolved references in [data], keyed by their name (e.g. `Foo` for
  /// `[Foo]`, `[Foo()]` or `[text][Foo]`).
  final Map<String, DocReference> references;

  /// Whether references that are not in [references] (e.g. `[Foo]`) are
  /// rendered as code, instead of as they are written.
  final bool unresolvedReferencesAsCode;

  @override
  Widget build(BuildContext context) {
    return _MarkdownView(
      data: data,
      references: references,
      unresolvedReferencesAsCode: unresolvedReferencesAsCode,
    );
  }
}

/// The attribute that marks an `a` element as a dartdoc-style reference,
/// holding the normalized reference name.
const _referenceAttribute = 'data-reference';

/// The URL schemes that links are allowed to open.
const _launchableSchemes = {'http', 'https', 'mailto'};

/// The inline elements, which are rendered as text spans. All other
/// elements are rendered as blocks.
const _inlineTags = {'a', 'br', 'code', 'del', 'em', 'img', 'span', 'strong'};

/// Parses [data] into Markdown nodes, turning dartdoc references into links
/// or code.
List<md.Node> _parse(
  String data,
  Map<String, DocReference> references, {
  required bool unresolvedReferencesAsCode,
}) {
  final linker = _ReferenceLinker(
    references,
    unresolvedReferencesAsCode: unresolvedReferencesAsCode,
  );

  return linker.transform(parseDocMarkdown(data));
}

/// Turns the dartdoc references parsed by [parseDocMarkdown] into links or
/// code.
class _ReferenceLinker {
  _ReferenceLinker(
    this.references, {
    required this.unresolvedReferencesAsCode,
  });

  final Map<String, DocReference> references;
  final bool unresolvedReferencesAsCode;

  List<md.Node> transform(List<md.Node> nodes) {
    return [
      for (final node in nodes)
        ...switch (node) {
          md.Element(tag: docReferenceTag) => _reference(node),
          md.Element(:final tag, :final children?)
              when tag != 'code' && tag != 'pre' =>
            [
              md.Element(tag, transform(children))
                ..attributes.addAll(node.attributes),
            ],
          _ => [node],
        },
    ];
  }

  List<md.Node> _reference(md.Element element) {
    final name = element.attributes[referenceNameAttribute]!;
    final source = element.attributes[referenceSourceAttribute]!;
    final children = transform(element.children ?? const []);

    if (references.containsKey(name)) {
      return [
        md.Element(
          'a',
          children.isEmpty ? [md.Element.text('code', name)] : children,
        )..attributes[_referenceAttribute] = name,
      ];
    }

    if (!unresolvedReferencesAsCode) return [md.Text(source)];
    if (children.isEmpty) return [md.Element.text('code', name)];

    // An unresolved full reference (e.g. `matrix[row][col]`) is read as two
    // shortcut references.
    final label = element.attributes[referenceLabelAttribute];
    return [
      if (label != null)
        ..._reference(
          md.Element(docReferenceTag, [])
            ..attributes[referenceNameAttribute] = label
            ..attributes[referenceSourceAttribute] = '[$label]',
        )
      else ...[
        md.Text('['),
        ...children,
        md.Text(']'),
      ],
      md.Element.text('code', name),
    ];
  }
}

class _MarkdownView extends StatefulWidget {
  const _MarkdownView({
    required this.data,
    required this.references,
    required this.unresolvedReferencesAsCode,
  });

  final String data;
  final Map<String, DocReference> references;
  final bool unresolvedReferencesAsCode;

  @override
  State<_MarkdownView> createState() => _MarkdownViewState();
}

class _MarkdownViewState extends State<_MarkdownView> {
  late List<md.Node> _nodes = _parseWidget();
  final _recognizers = <TapGestureRecognizer>[];

  /// The built widget and the inputs it was built from. It is only rebuilt
  /// when they change, as rebuilding disposes the gesture recognizers of the
  /// links, which would drop a tap that is in progress.
  Widget? _child;
  Object? _childInputs;

  List<md.Node> _parseWidget() {
    return _parse(
      widget.data,
      widget.references,
      unresolvedReferencesAsCode: widget.unresolvedReferencesAsCode,
    );
  }

  @override
  void didUpdateWidget(_MarkdownView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data ||
        oldWidget.references != widget.references ||
        oldWidget.unresolvedReferencesAsCode !=
            widget.unresolvedReferencesAsCode) {
      _nodes = _parseWidget();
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
    final theme = Theme.of(context);
    final state = WidgetbookState.maybeOf(context);
    // Links depend on the state and its current component.
    final inputs = (_nodes, theme, state, state?.component?.typeId);

    if (_child != null && _childInputs == inputs) return _child!;

    _disposeRecognizers();

    final builder = _MarkdownBuilder(
      theme: theme,
      onLinkTap: (element) => _resolveLink(state, element),
      createRecognizer: (onTap) {
        final recognizer = TapGestureRecognizer()..onTap = onTap;
        _recognizers.add(recognizer);
        return recognizer;
      },
    );

    _childInputs = inputs;
    return _child = builder.buildColumn(_nodes);
  }

  /// Returns the callback for tapping the link [element], or `null` if the
  /// link cannot be followed, in which case it is not rendered as a link.
  VoidCallback? _resolveLink(WidgetbookState? state, md.Element element) {
    final referenceName = element.attributes[_referenceAttribute];
    if (referenceName == null) {
      return _launchCallback(element.attributes['href']);
    }

    final reference = widget.references[referenceName];
    if (reference == null) return null;

    // References to the current component (e.g. to its own fields) would
    // navigate to the page that is already shown.
    final isCurrentComponent = state?.component?.typeId == reference.typeId;

    if (state != null && !isCurrentComponent) {
      final component = state.config.components
          .where((component) => component.typeId == reference.typeId)
          .firstOrNull;
      final path = component == null ? null : _componentPath(state, component);
      if (path != null) return () => state.updatePath(path);
    }

    return _launchCallback(reference.url);
  }

  /// Returns a callback that opens [url], or `null` if [url] is not a valid
  /// URL with one of the [_launchableSchemes].
  VoidCallback? _launchCallback(String? url) {
    final uri = Uri.tryParse(url ?? '');
    if (uri == null || !_launchableSchemes.contains(uri.scheme)) return null;

    return () => unawaited(
      launchUrl(uri).then<void>(
        (_) {},
        onError: (Object error) {
          debugPrint('Could not open $uri: $error');
        },
      ),
    );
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
  final TapGestureRecognizer Function(VoidCallback onTap) createRecognizer;

  static const _blockSpacing = 12.0;

  TextStyle get _bodyStyle => theme.textTheme.bodyMedium ?? const TextStyle();

  /// The style for code within text of the given [style].
  TextStyle _codeStyle(TextStyle style) {
    return style.copyWith(
      // The Roboto Mono font bundled with Widgetbook, see `Themes`.
      fontFamily: 'packages/widgetbook/RobotoMono',
      fontSize: (style.fontSize ?? 14) * 0.9,
    );
  }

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
      if (node is md.Element && !_inlineTags.contains(node.tag)) {
        flushInlines();
        // HTML blocks without text (e.g. comments) are not rendered.
        if (node.tag == htmlBlockTag && (node.children?.isEmpty ?? true)) {
          continue;
        }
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
    final children = element.children ?? const <md.Node>[];

    return switch (element.tag) {
      'p' => _buildText(children, _bodyStyle),
      'h1' => _buildHeading(children, textTheme.titleLarge),
      'h2' => _buildHeading(children, textTheme.titleMedium),
      'h3' || 'h4' || 'h5' || 'h6' => _buildHeading(
        children,
        textTheme.titleSmall,
      ),
      'ul' || 'ol' => _buildList(element),
      'pre' => _buildCodeBlock(element),
      'blockquote' => _buildBlockquote(children),
      'hr' => const Divider(height: 1),
      'table' => _buildTable(element),
      htmlBlockTag => _buildText(children, _bodyStyle),
      _ => buildColumn(children),
    };
  }

  Widget _buildHeading(List<md.Node> children, TextStyle? style) {
    return Padding(
      padding: const EdgeInsets.only(top: _blockSpacing / 2),
      child: _buildText(
        children,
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
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 24),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Text(
                      ordered ? '${start + index}.' : '•',
                      style: _bodyStyle,
                    ),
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
          style: _codeStyle(_bodyStyle).copyWith(height: 1.5),
        ),
      ),
    );
  }

  Widget _buildBlockquote(List<md.Node> children) {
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
        child: buildColumn(children),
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

    // Wide tables scroll horizontally instead of overflowing.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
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
                        textAlign: switch (cell.attributes['align']) {
                          'center' => TextAlign.center,
                          'right' => TextAlign.right,
                          _ => TextAlign.left,
                        },
                      ),
                      _ => const SizedBox.shrink(),
                    },
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildText(
    List<md.Node> nodes,
    TextStyle style, {
    TextAlign textAlign = TextAlign.start,
  }) {
    return Text.rich(
      TextSpan(children: _buildInlines(nodes, style, null)),
      style: style,
      textAlign: textAlign,
    );
  }

  List<InlineSpan> _buildInlines(
    List<md.Node> nodes,
    TextStyle style,
    TapGestureRecognizer? recognizer,
  ) {
    return [
      for (final node in nodes) ..._buildInline(node, style, recognizer),
    ];
  }

  List<InlineSpan> _buildInline(
    md.Node node,
    TextStyle style,
    TapGestureRecognizer? recognizer,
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
            style: _codeStyle(
              style,
            ).copyWith(backgroundColor: _codeBackground),
            recognizer: recognizer,
            mouseCursor: cursor,
          ),
        ];
      case 'br':
        return const [TextSpan(text: '\n')];
      case 'img':
        return [_buildImage(node, style, recognizer)];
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

  InlineSpan _buildImage(
    md.Element element,
    TextStyle style,
    TapGestureRecognizer? recognizer,
  ) {
    final alt = element.attributes['alt'] ?? '';
    final uri = Uri.tryParse(element.attributes['src'] ?? '');

    if (uri == null || !const {'http', 'https'}.contains(uri.scheme)) {
      return TextSpan(
        text: alt,
        style: style,
        recognizer: recognizer,
        mouseCursor: recognizer == null
            ? MouseCursor.defer
            : SystemMouseCursors.click,
      );
    }

    Widget image = Image.network(
      uri.toString(),
      semanticLabel: alt,
      errorBuilder: (context, error, stackTrace) => Text(alt, style: style),
    );

    final onTap = recognizer?.onTap;
    if (onTap != null) {
      image = MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(onTap: onTap, child: image),
      );
    }

    return WidgetSpan(child: image);
  }
}
