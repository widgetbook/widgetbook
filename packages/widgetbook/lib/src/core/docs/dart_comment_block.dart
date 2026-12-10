import 'package:flutter/widgets.dart';

import '../framework/component.dart';
import '../state/state.dart';
import 'docs.dart';

/// A [DocBlock] that displays the documentation comment of the current
/// [Component]'s widget.
///
/// Documentation comments are extracted from the source code when running the
/// build_runner, and are rendered as Markdown, styled after dartdoc.
/// References to other widgets (e.g. `[MyButton]`) link to their components
/// in the Widgetbook. See [MarkdownDocBlock] for more details.
class DartCommentDocBlock extends DocBlock {
  const DartCommentDocBlock({super.key});

  @override
  Widget build(BuildContext context) {
    final state = WidgetbookState.of(context);
    final component = state.component!;
    final docComment = component.docComment;

    if (docComment == null) {
      return const TextDocBlock('No documentation available.');
    }

    return MarkdownDocBlock(
      docComment,
      references: component.docReferences,
      // Like dartdoc, which renders references it cannot resolve as code.
      unresolvedReferencesAsCode: true,
    );
  }
}
