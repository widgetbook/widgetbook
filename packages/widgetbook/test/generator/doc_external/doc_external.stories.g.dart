// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'doc_external.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<DocExternalWidget, StoryArgs<DocExternalWidget>>;
typedef _Scenario = DocExternalWidgetScenario;
typedef _Defaults = DocExternalWidgetDefaults;
typedef _Story = DocExternalWidgetStory;
typedef _Args = DocExternalWidgetArgs;
final DocExternalWidgetComponent =
    Component<DocExternalWidget, StoryArgs<DocExternalWidget>>(
      name: 'DocExternalWidget',
      path: '',
      typeId: 'package:_test_pkg/doc_external_widget.dart#DocExternalWidget',
      docComment: r'''A widget declared outside of its stories file, using a [Text] to show
its [label] (see [DocExternalWidget.new]).''',
      docReferences: const {
        'Text': DocReference(
          'package:flutter/src/widgets/text.dart#Text',
          url: 'https://api.flutter.dev/flutter/widgets/Text-class.html',
        ),
        'label': DocReference(
          'package:_test_pkg/doc_external_widget.dart#DocExternalWidget',
        ),
        'DocExternalWidget.new': DocReference(
          'package:_test_pkg/doc_external_widget.dart#DocExternalWidget',
        ),
      },
      stories: [$Default..$generatedName = 'Default'],
    );
typedef DocExternalWidgetScenario =
    Scenario<DocExternalWidget, DocExternalWidgetArgs>;
typedef DocExternalWidgetDefaults =
    Defaults<DocExternalWidget, DocExternalWidgetArgs>;

class DocExternalWidgetStory
    extends Story<DocExternalWidget, DocExternalWidgetArgs> {
  DocExternalWidgetStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    DocExternalWidgetArgs? args,
    StoryWidgetBuilder<DocExternalWidget, DocExternalWidgetArgs>? builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? DocExternalWidgetArgs(),
         builder:
             builder ??
             (context, args) =>
                 DocExternalWidget(key: args.key, label: args.label),
       );
}

class DocExternalWidgetArgs extends StoryArgs<DocExternalWidget> {
  DocExternalWidgetArgs({Arg<Key?>? key, Arg<String>? label})
    : this.keyArg = $initArg('key', key, null),
      this.labelArg = $initArg('label', label, StringArg(''))!;

  DocExternalWidgetArgs.fixed({Key? key, String label = ''})
    : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null),
      this.labelArg = $initArg('label', Arg.fixed(label), null)!;

  final Arg<Key?>? keyArg;

  final Arg<String> labelArg;

  Key? get key => keyArg?.value;

  String get label => labelArg.value;

  @override
  List<Arg?> get list => [keyArg, labelArg];
}
