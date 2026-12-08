// The unresolved `[Missing]` reference is intentional.
// ignore_for_file: comment_references

import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';

part 'doc_references.stories.g.dart';

const description =
    'resolves doc comment references and strips dartdoc directives';

/// A card that shows a [label] using a [DocReferencesBadge].
///
/// {@template doc_references.card}
/// Styled using a [TextStyle] with a custom [TextStyle.fontSize], padded by
/// [EdgeInsets.all] and colored with a [Color].
/// {@endtemplate}
///
/// Unknown references, such as [Missing], are kept as they are, and so are
/// references inside code, such as `[NotAReference]`.
///
/// {@macro some.other.template}
///
/// See also:
///
///  * [DocReferencesBadge.new], which creates the badge.
///  * [String], for the [label] type.
class DocReferencesWidget extends StatelessWidget {
  const DocReferencesWidget({
    super.key,
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) => DocReferencesBadge(label: label);
}

/// A badge.
class DocReferencesBadge extends StatelessWidget {
  const DocReferencesBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Text(label);
}

const meta = Meta(DocReferencesWidget.new);

final $Default = _Story();
