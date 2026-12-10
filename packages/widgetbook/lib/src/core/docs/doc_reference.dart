import 'package:meta/meta.dart';

import '../framework/component.dart';

/// A reference in a doc comment (e.g. `[Foo]` or `[Foo.bar]`), resolved by
/// the generator using the analyzer, the same way dartdoc resolves it.
@immutable
class DocReference {
  /// Creates a [DocReference] to the type identified by [typeId].
  const DocReference(this.typeId, {this.url});

  /// Identifies the referenced type as `<library uri>#<type name>`.
  ///
  /// References to members (e.g. `[Foo.bar]`) are identified by the type
  /// that declares them (i.e. `Foo`), which allows linking them to the
  /// [Component] with the same [Component.typeId].
  final String typeId;

  /// The URL of the element's API docs, if known (e.g. for elements of the
  /// Flutter SDK). Used when no [Component] matches the [typeId].
  final String? url;

  @override
  bool operator ==(Object other) =>
      other is DocReference && other.typeId == typeId && other.url == url;

  @override
  int get hashCode => Object.hash(typeId, url);

  @override
  String toString() => 'DocReference($typeId, url: $url)';
}
