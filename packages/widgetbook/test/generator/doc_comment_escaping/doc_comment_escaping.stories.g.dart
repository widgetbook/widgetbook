// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'doc_comment_escaping.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<DocCommentEscapingWidget, StoryArgs<DocCommentEscapingWidget>>;
typedef _Scenario = DocCommentEscapingWidgetScenario;
typedef _Defaults = DocCommentEscapingWidgetDefaults;
typedef _Story = DocCommentEscapingWidgetStory;
typedef _Args = DocCommentEscapingWidgetArgs;
final DocCommentEscapingWidgetComponent =
    Component<DocCommentEscapingWidget, StoryArgs<DocCommentEscapingWidget>>(
      name: 'DocCommentEscapingWidget',
      path: '',
      typeId: 'package:_test_pkg/doc_comment_escaping.stories.dart#DocCommentEscapingWidget',
      docComment: 'Shows a **bold** label, e.g. `\'\'\'quoted\'\'\'`.\n\n```dart\n/* inner */\n/// not a doc comment marker\nDocCommentEscapingWidget(label: r\'C:\\path \$name\')\n```',
      stories: [$Default..$generatedName = 'Default'],
    );
typedef DocCommentEscapingWidgetScenario =
    Scenario<DocCommentEscapingWidget, DocCommentEscapingWidgetArgs>;
typedef DocCommentEscapingWidgetDefaults =
    Defaults<DocCommentEscapingWidget, DocCommentEscapingWidgetArgs>;

class DocCommentEscapingWidgetStory
    extends Story<DocCommentEscapingWidget, DocCommentEscapingWidgetArgs> {
  DocCommentEscapingWidgetStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    DocCommentEscapingWidgetArgs? args,
    StoryWidgetBuilder<DocCommentEscapingWidget, DocCommentEscapingWidgetArgs>?
    builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? DocCommentEscapingWidgetArgs(),
         builder:
             builder ??
             (context, args) =>
                 DocCommentEscapingWidget(key: args.key, label: args.label),
       );
}

class DocCommentEscapingWidgetArgs extends StoryArgs<DocCommentEscapingWidget> {
  DocCommentEscapingWidgetArgs({Arg<Key?>? key, Arg<String>? label})
    : this.keyArg = $initArg('key', key, null),
      this.labelArg = $initArg('label', label, StringArg(''))!;

  DocCommentEscapingWidgetArgs.fixed({Key? key, String label = ''})
    : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null),
      this.labelArg = $initArg('label', Arg.fixed(label), null)!;

  final Arg<Key?>? keyArg;

  final Arg<String> labelArg;

  Key? get key => keyArg?.value;

  String get label => labelArg.value;

  @override
  List<Arg?> get list => [keyArg, labelArg];
}
