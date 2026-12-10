import 'package:flutter/widgets.dart';
import 'package:path/path.dart' show posix;

import '../docs/docs.dart';
import 'story.dart';
import 'story_args.dart';

class Component<TWidget extends Widget, TArgs extends StoryArgs<TWidget>> {
  Component({
    required this.name,
    this.path = '',
    this.docsBuilder,
    this.typeId,
    this.docComment,
    this.docReferences = const {},
    required this.stories,
  }) {
    stories.forEach((story) {
      story.component = this;
    });
  }

  final String name;
  final String path;

  /// Identifies the widget type of this component as
  /// `<library uri>#<type name>`, used to link [DocReference]s of other
  /// components to this one.
  final String? typeId;

  /// The doc comment of the widget, in Markdown, as written for dartdoc.
  final String? docComment;

  /// The resolved references in the [docComment], keyed by their name (e.g.
  /// `Foo` for `[Foo]`, `[Foo()]` or `[text][Foo]`).
  final Map<String, DocReference> docReferences;

  final DocsBuilderFunction? docsBuilder;
  final List<Story<TWidget, TArgs>> stories;

  String get fullPath => posix.join(path, name);
  String get docsPath => posix.join(fullPath, 'Docs');
}
