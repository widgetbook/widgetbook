import 'package:analyzer/dart/ast/ast.dart' hide Expression;
import 'package:analyzer/dart/element/element.dart';
import 'package:build/build.dart';
import 'package:code_builder/code_builder.dart';

/// The Flutter libraries documented on https://api.flutter.dev, keyed by the
/// directory their sources live in (i.e. `package:flutter/src/<directory>`).
const _flutterLibraries = {
  'animation',
  'cupertino',
  'foundation',
  'gestures',
  'material',
  'painting',
  'physics',
  'rendering',
  'scheduler',
  'semantics',
  'services',
  'widgets',
};

/// Matches dartdoc directives, such as `{@template name}`, `{@macro name}`,
/// `{@tool snippet}` or `{@youtube 560 315 url}`.
final _directiveRegExp = RegExp(r'\{@[a-zA-Z-]+(?:\s[^}]*)?\}');

/// Converts a raw [documentationComment] (including its `///` or `/** */`
/// markers) into its Markdown content, the same way dartdoc does.
///
/// dartdoc directives (e.g. `{@template}` or `{@tool}`) are removed, as they
/// cannot be resolved outside of dartdoc.
String? cleanDocComment(String? documentationComment) {
  if (documentationComment == null) return null;

  final lines = <String>[];
  for (final rawLine in documentationComment.split(RegExp(r'\r?\n'))) {
    var line = rawLine.trimLeft();

    if (line.startsWith('///')) {
      line = _stripMarker(line, '///');
    } else {
      if (line.startsWith('/**')) line = _stripMarker(line, '/**');
      if (line.endsWith('*/')) {
        line = line.substring(0, line.length - 2).trimRight();
      }
      if (line.startsWith('*')) line = _stripMarker(line, '*');
    }

    final withoutDirectives = line.replaceAll(_directiveRegExp, '');
    // Drop lines that only consisted of directives, but keep empty lines that
    // separate paragraphs.
    if (withoutDirectives.trim().isEmpty && line.trim().isNotEmpty) continue;

    lines.add(withoutDirectives.trimRight());
  }

  final text = lines
      .join('\n')
      // Directive removal can leave runs of empty lines behind.
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();

  return text.isEmpty ? null : text;
}

/// Removes [marker] and the single space following it from [line].
String _stripMarker(String line, String marker) {
  final rest = line.substring(marker.length);
  return rest.startsWith(' ') ? rest.substring(1) : rest;
}

/// Creates a Dart string literal for [text].
///
/// A raw multi-line string is preferred as it keeps the generated code
/// readable, falling back to an escaped string when [text] cannot be
/// represented as one.
Expression docStringLiteral(String text) {
  if (!text.contains("'''") && !text.endsWith("'")) {
    return CodeExpression(Code("r'''$text'''"));
  }

  return escapedStringLiteral(text);
}

/// Creates a single-quoted Dart string literal for [text], escaping all
/// characters that would otherwise change its meaning.
Expression escapedStringLiteral(String text) {
  final escaped = text
      .replaceAll(r'\', r'\\')
      .replaceAll("'", r"\'")
      .replaceAll(r'$', r'\$')
      .replaceAll('\r', r'\r')
      .replaceAll('\n', r'\n');

  return CodeExpression(Code("'$escaped'"));
}

/// A doc comment reference (e.g. `[Foo]`) resolved by the analyzer.
typedef ResolvedDocReference = ({String id, String? url});

/// Resolves the references (e.g. `[Foo]`, `[Foo.bar]` or `[bar]`) in the doc
/// comment of [element], keyed by their source text.
///
/// The analyzer resolves the references against the scope of [element], the
/// same way dartdoc does.
Future<Map<String, ResolvedDocReference>> resolveDocReferences(
  Element element,
  Resolver resolver,
) async {
  if (element.documentationComment == null) return const {};

  final AstNode? node;
  try {
    node = await resolver.astNodeFor(element.firstFragment, resolve: true);
  } on Object {
    // References are a nice-to-have, so failing to resolve them must not
    // fail the generation.
    return const {};
  }

  final comment = node is AnnotatedNode ? node.documentationComment : null;
  if (comment == null) return const {};

  final references = <String, ResolvedDocReference>{};
  for (final reference in comment.references) {
    final expression = reference.expression;
    final referenced = _referencedElement(expression);
    if (referenced == null) continue;

    references[expression.toSource()] = (
      id: elementId(referenced),
      url: apiDocsUrl(referenced),
    );
  }

  return references;
}

Element? _referencedElement(CommentReferableExpression expression) {
  return switch (expression) {
    Identifier(:final element) => element,
    PropertyAccess(:final propertyName) => propertyName.element,
    ConstructorReference(:final constructorName) => constructorName.element,
    TypeLiteral(:final type) => type.element,
    _ => null,
  };
}

/// Identifies [element] as `<library uri>#<name>`. Members are identified by
/// the type that declares them, so that references to members (e.g.
/// `[Foo.bar]`) can be matched to the component of their type.
///
/// Matches the `typeId` of the generated components.
String elementId(Element element) {
  final declaration = _declaringElement(element);
  final library = declaration.library?.uri ?? '';
  return '$library#${declaration.name ?? ''}';
}

/// The top-level element that declares [element].
Element _declaringElement(Element element) {
  var current = element.nonSynthetic;
  while (true) {
    final parent = current.enclosingElement;
    if (parent == null || parent is LibraryElement) return current;
    current = parent.nonSynthetic;
  }
}

/// The URL of the API docs of [element], for elements of the Flutter and
/// Dart SDKs, following dartdoc's file naming. Returns `null` for elements
/// of other packages, as their docs location cannot be determined reliably.
String? apiDocsUrl(Element element) {
  element = element.nonSynthetic;

  final declaration = _declaringElement(element);
  final libraryUri = declaration.library?.uri;
  if (libraryUri == null) return null;

  final directory = _apiDocsDirectory(libraryUri);
  if (directory == null) return null;

  final base = 'https://api.flutter.dev/flutter/$directory';

  if (identical(declaration, element)) {
    final page = _topLevelPage(element);
    return page == null ? null : '$base/$page';
  }

  final enclosing = element.enclosingElement;
  final typeName = enclosing?.name;
  if (enclosing is! InstanceElement || typeName == null) return null;

  if (element is FieldElement && element.isEnumConstant) {
    return '$base/$typeName.html';
  }

  final page = _memberPage(element, typeName);
  return page == null ? null : '$base/$typeName/$page';
}

/// The dartdoc directory of the library at [uri] on api.flutter.dev.
String? _apiDocsDirectory(Uri uri) {
  if (uri.scheme == 'dart') {
    // e.g. `dart:ui` -> `dart-ui`
    return 'dart-${uri.pathSegments.first}';
  }

  final segments = uri.pathSegments;
  if (uri.scheme == 'package' &&
      segments.length > 2 &&
      segments[0] == 'flutter' &&
      segments[1] == 'src' &&
      _flutterLibraries.contains(segments[2])) {
    return segments[2];
  }

  return null;
}

String? _topLevelPage(Element element) {
  final name = element.name;
  if (name == null || name.isEmpty) return null;

  return switch (element) {
    ClassElement() => '$name-class.html',
    MixinElement() => '$name-mixin.html',
    ExtensionTypeElement() => '$name-extension-type.html',
    EnumElement() || ExtensionElement() || TypeAliasElement() => '$name.html',
    TopLevelFunctionElement() => '$name.html',
    TopLevelVariableElement(:final isConst) =>
      isConst ? '$name-constant.html' : '$name.html',
    _ => null,
  };
}

String? _memberPage(Element element, String typeName) {
  final name = element.name;

  return switch (element) {
    ConstructorElement() =>
      name == null || name.isEmpty || name == 'new'
          ? '$typeName.html'
          : '$typeName.$name.html',
    FieldElement(:final isConst) when name != null =>
      isConst ? '$name-constant.html' : '$name.html',
    MethodElement(:final isOperator) when name != null && !isOperator =>
      '$name.html',
    PropertyAccessorElement() when name != null => '$name.html',
    _ => null,
  };
}
