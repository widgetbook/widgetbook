import 'package:meta/meta.dart';

import '../framework/component.dart';

/// A reference in a doc comment (e.g. `[Foo]` or `[Foo.bar]`), resolved by
/// the generator using the analyzer, the same way dartdoc resolves it.
@immutable
class DocReference {
  /// Creates a [DocReference] to the element identified by [id].
  const DocReference(this.id, {this.url});

  /// Identifies the referenced element as `<library uri>#<name>`.
  ///
  /// References to members (e.g. `[Foo.bar]`) are identified by the type
  /// that declares them (i.e. `Foo`), which allows linking them to the
  /// [Component] of that type using its [Component.typeId].
  final String id;

  /// The URL of the element's API docs, if known (e.g. for elements of the
  /// Flutter SDK). Used when no [Component] matches the [id].
  final String? url;

  @override
  bool operator ==(Object other) =>
      other is DocReference && other.id == id && other.url == url;

  @override
  int get hashCode => Object.hash(id, url);

  @override
  String toString() => 'DocReference($id, url: $url)';
}
