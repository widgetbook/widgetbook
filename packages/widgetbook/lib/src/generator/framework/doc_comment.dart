import 'package:analyzer/dart/ast/ast.dart' hide Expression;
import 'package:analyzer/dart/element/element.dart';
import 'package:build/build.dart';
import 'package:code_builder/code_builder.dart';

import '../../core/docs/doc_markdown.dart';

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

/// The public Dart libraries that export private ones, as far as their
/// elements are commonly referenced.
const _privateDartLibraries = {'_http': 'io'};

/// Matches dartdoc directives, such as `{@template name}`, `{@macro name}`,
/// `{@tool snippet}` or `{@youtube 560 315 url}`.
final _directiveRegExp = RegExp(r'\{@[a-zA-Z-]+(?:\s[^}]*)?\}');

/// Matches the opening line of a fenced code block. Following CommonMark,
/// the info string of a backtick fence cannot contain backticks.
final _openingFenceRegExp = RegExp(r'^ {0,3}(?:(`{3,})[^`]*|(~{3,}).*)$');

/// Matches the closing line of a fenced code block, which cannot have an
/// info string.
final _closingFenceRegExp = RegExp(r'^ {0,3}(`{3,}|~{3,})\s*$');

/// Matches inline code spans.
final _codeSpanRegExp = RegExp(r'(`+)[^`]*?\1');

/// Matches the `*` border of a line in a `/** */` comment, but not the
/// start of Markdown emphasis (e.g. `**bold**`).
final _borderRegExp = RegExp(r'^\*(?:\s|$)');

final _newlineRegExp = RegExp(r'\r?\n');

/// Converts a raw [documentationComment] (including its `///` or `/** */`
/// markers) into its Markdown content, like dartdoc does.
///
/// dartdoc directives (e.g. `{@template}` or `{@tool}`) are removed outside
/// of code blocks, as they cannot be resolved outside of dartdoc.
String? cleanDocComment(String? documentationComment) {
  if (documentationComment == null) return null;

  final comment = documentationComment.trim();
  final List<String> lines;

  if (comment.startsWith('///')) {
    lines = [
      for (final line in comment.split(_newlineRegExp))
        _stripMarker(line.trimLeft(), '///'),
    ];
  } else if (comment.startsWith('/**')) {
    lines = _stripBlockComment(comment);
  } else {
    lines = comment.split(_newlineRegExp);
  }

  final result = <String>[];
  String? openFence;

  for (final line in lines) {
    // Code blocks are kept verbatim.
    if (openFence != null) {
      final fence = _closingFenceRegExp.firstMatch(line)?[1];
      if (fence != null &&
          fence[0] == openFence[0] &&
          fence.length >= openFence.length) {
        openFence = null;
      }
      result.add(line);
      continue;
    }

    final opening = _openingFenceRegExp.firstMatch(line);
    if (opening != null) {
      openFence = opening[1] ?? opening[2];
      result.add(line);
      continue;
    }

    // Directives are kept in code spans, too.
    final withoutDirectives = line.splitMapJoin(
      _codeSpanRegExp,
      onMatch: (match) => match[0]!,
      onNonMatch: (text) => text.replaceAll(_directiveRegExp, ''),
    );
    if (withoutDirectives.trim().isEmpty) {
      // Drop lines that only consisted of directives, and runs of empty lines
      // that removing them leaves behind.
      if (line.trim().isNotEmpty || (result.lastOrNull?.isEmpty ?? true)) {
        continue;
      }
      result.add('');
    } else {
      // Trailing whitespace is kept, as two trailing spaces are a Markdown
      // hard line break.
      result.add(withoutDirectives);
    }
  }

  while (result.isNotEmpty && result.last.trim().isEmpty) {
    result.removeLast();
  }

  return result.isEmpty ? null : result.join('\n');
}

/// Strips the markers of a `/** */` [comment], including the optional `*`
/// border at the start of each line.
List<String> _stripBlockComment(String comment) {
  var body = comment.substring('/**'.length);
  if (body.endsWith('*/')) body = body.substring(0, body.length - 2);

  final lines = body.split(_newlineRegExp);
  final first = lines.first.trim();
  final rest = lines.skip(1).toList();

  final nonEmpty = rest.where((line) => line.trim().isNotEmpty);
  final hasBorder =
      nonEmpty.isNotEmpty &&
      nonEmpty.every((line) => _borderRegExp.hasMatch(line.trimLeft()));

  if (hasBorder) {
    return [
      first,
      for (final line in rest)
        line.trim().isEmpty ? '' : _stripMarker(line.trimLeft(), '*'),
    ];
  }

  // Without a border, the common indentation is removed, keeping the
  // relative indentation of e.g. code blocks.
  final indentation = nonEmpty
      .map((line) => line.length - line.trimLeft().length)
      .fold<int?>(
        null,
        (min, value) => min == null || value < min ? value : min,
      );

  return [
    first,
    for (final line in rest)
      line.trim().isEmpty ? '' : line.substring(indentation ?? 0),
  ];
}

/// Removes [marker] and the single space following it from [line].
String _stripMarker(String line, String marker) {
  if (!line.startsWith(marker)) return line;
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
typedef ResolvedDocReference = ({String typeId, String? url});

/// Resolves the references (e.g. `[Foo]`, `[Foo.bar]` or `[bar]`) in the
/// [docComment] of [element], keyed by their normalized name (see
/// [normalizeReference]).
///
/// References are resolved by the analyzer against the scope of [element],
/// the same way dartdoc resolves them. References that the analyzer does not
/// resolve (e.g. `[foo()]`, or `[A]` in `[A] [B]`, which the analyzer reads
/// as a link to `B` with the text `A`) are looked up in the same scope.
Future<Map<String, ResolvedDocReference>> resolveDocReferences(
  Element element,
  String docComment,
  Resolver resolver,
) async {
  final names = collectReferenceNames(docComment);
  if (names.isEmpty) return const {};

  final elements = <String, Element>{};

  try {
    final node = await resolver.astNodeFor(
      element.firstFragment,
      resolve: true,
    );
    final comment = node is AnnotatedNode ? node.documentationComment : null;

    for (final reference in comment?.references ?? const <CommentReference>[]) {
      // The deprecated `[new Foo]` has the same name as `[Foo]`, so it is
      // looked up in scope like `[Foo]`, which references the type. Analyzer
      // 14.5 and later no longer report it as a reference either.
      // `newKeyword` is deprecated, so the keyword is read from the tokens.
      if (reference.beginToken.lexeme == 'new') continue;

      final expression = reference.expression;
      final name = normalizeReference(expression.toSource());
      final referenced = _referencedElement(expression);
      if (name != null && referenced != null) elements[name] = referenced;
    }
  } on Object catch (error) {
    // References are a nice-to-have, so failing to resolve them must not
    // fail the generation. The scope lookup below still resolves most.
    log.fine('Could not resolve the doc comment of ${element.name}: $error');
  }

  return {
    for (final name in names)
      if (elements[name] ?? _lookUp(element, name) case final referenced?)
        name: (
          typeId: _referencedTypeId(element, name, referenced),
          url: apiDocsUrl(referenced),
        ),
  };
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

/// Looks up the reference [name] (e.g. `Foo`, `Foo.bar` or `prefix.Foo`) from
/// the doc comment of [element]: first among the members of [element], then
/// in the scope of its library.
Element? _lookUp(Element element, String name) {
  final parts = name.split('.');

  var current = element is InstanceElement
      ? _member(element, parts.first)
      : null;
  // The scope of the file declaring the element, which includes the imports
  // of part files.
  final scope =
      element.firstFragment.libraryFragment?.scope ??
      element.library?.firstFragment.scope;
  current ??= scope?.lookup(parts.first).getter;

  for (final part in parts.skip(1)) {
    current = switch (current) {
      PrefixElement(:final scope) => scope.lookup(part).getter,
      InstanceElement() => _member(current, part),
      _ => null,
    };
  }

  return current;
}

/// The member [name] of [type], including inherited members.
Element? _member(InstanceElement type, String name) {
  final member = _declaredMember(type, name);
  if (member != null || type is! InterfaceElement) return member;

  for (final supertype in type.allSupertypes) {
    final inherited = _declaredMember(supertype.element, name);
    // Constructors are not inherited.
    if (inherited != null && inherited is! ConstructorElement) {
      return inherited;
    }
  }

  return null;
}

Element? _declaredMember(InstanceElement type, String name) {
  if (type is InterfaceElement && name == 'new') return type.unnamedConstructor;

  return type.getField(name) ??
      type.getGetter(name) ??
      type.getMethod(name) ??
      (type is InterfaceElement ? type.getNamedConstructor(name) : null);
}

/// The type id of the reference [name] to [referenced] from the doc comment
/// of [element]: the type a member is referenced through (e.g. `Foo` for
/// `[Foo.key]`, even if `key` is inherited from `Widget`), or the element
/// itself for its own (inherited) members.
String _referencedTypeId(Element element, String name, Element referenced) {
  final separator = name.lastIndexOf('.');
  if (separator != -1) {
    final container = _lookUp(element, name.substring(0, separator));
    if (container is InterfaceElement) return elementId(container);
  } else if (element is InterfaceElement &&
      _member(element, name) != null &&
      _declaredMember(element, name) == null) {
    return elementId(element);
  }

  return elementId(referenced);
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

/// The URL of the API docs of [element], for public elements of the Flutter
/// and Dart SDKs, following dartdoc's file naming. Returns `null` for
/// elements of other packages, as their docs location cannot be determined
/// reliably.
String? apiDocsUrl(Element element) {
  // The non-synthetic element of a synthetic accessor is its variable, but
  // for some (e.g. an enum's `values`) it is the type itself.
  final nonSynthetic = element.nonSynthetic;
  if (nonSynthetic is! InstanceElement || element is InstanceElement) {
    element = nonSynthetic;
  }

  final declaration = _declaringElement(element);
  if (element.isPrivate || declaration.isPrivate) return null;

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
    return '$base/$typeName.html#${element.name}';
  }

  final page = _memberPage(element, enclosing, typeName);
  return page == null ? null : '$base/$typeName/$page';
}

/// The dartdoc directory of the library at [uri] on api.flutter.dev.
String? _apiDocsDirectory(Uri uri) {
  final segments = uri.pathSegments;

  if (uri.scheme == 'dart') {
    final library = segments.firstOrNull;
    if (library == null) return null;

    // Private libraries (e.g. `dart:_http`) are documented under the public
    // libraries that export them.
    if (library.startsWith('_')) {
      final exporting = _privateDartLibraries[library];
      return exporting == null ? null : 'dart-$exporting';
    }

    // e.g. `dart:ui` -> `dart-ui`
    return 'dart-$library';
  }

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
    TopLevelFunctionElement() || PropertyAccessorElement() => '$name.html',
    TopLevelVariableElement(:final isConst) =>
      isConst ? '$name-constant.html' : '$name.html',
    _ => null,
  };
}

String? _memberPage(Element element, InstanceElement type, String typeName) {
  final name = element.name;
  if (name == null) return null;

  return switch (element) {
    ConstructorElement() =>
      name.isEmpty || name == 'new' ? '$typeName.html' : '$typeName.$name.html',
    FieldElement(:final isConst) =>
      isConst ? '$name-constant.html' : '$name.html',
    // A synthetic accessor of a constant, e.g. an enum's `values`.
    PropertyAccessorElement() =>
      type.getField(name)?.isConst ?? false
          ? '$name-constant.html'
          : '$name.html',
    MethodElement(:final isOperator) => isOperator ? null : '$name.html',
    _ => null,
  };
}
