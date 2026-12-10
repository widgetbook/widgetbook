import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';

part 'doc_comment_escaping.stories.g.dart';

const description =
    'generates a valid docComment for block comments containing triple quotes';

/**
 * Shows a **bold** label, e.g. `'''quoted'''`.
 *
 * ```dart
 * /* inner */
 * /// not a doc comment marker
 * DocCommentEscapingWidget(label: r'C:\path $name')
 * ```
 */
class DocCommentEscapingWidget extends StatelessWidget {
  const DocCommentEscapingWidget({
    super.key,
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) => Text(label);
}

const meta = Meta(DocCommentEscapingWidget.new);

final $Default = _Story();
