// The unresolved `[Missing]` and deprecated `[new Text]` references are
// intentional.
// ignore_for_file: comment_references, deprecated_new_in_comment_reference

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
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
/// Laid out along [Axis.horizontal] (one of [Axis.values]) depending on
/// [defaultTargetPlatform], and loaded with an [HttpClient].
/// Line with a hard break\
/// next line.
///
/// References the analyzer does not resolve: [build()], [Text] [Color] and
/// a [custom label][DocReferencesBadge].
///
/// ```dart
/// // {@tool snippet} is kept inside code.
/// DocReferencesWidget(label: 'x')
/// ```
///
/// Other kinds of references: the mixin [Diagnosticable], the typedef
/// [VoidCallback], the constant [kDebugMode], the prefixed [ui.Color], the
/// inherited [key] and [DocReferencesWidget.key], and [new Text].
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

  /// Not referenced, as [HttpClient] is only imported for the docs.
  static HttpClient? client;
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
