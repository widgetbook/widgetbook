// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'doc_references.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<DocReferencesWidget, StoryArgs<DocReferencesWidget>>;
typedef _Scenario = DocReferencesWidgetScenario;
typedef _Defaults = DocReferencesWidgetDefaults;
typedef _Story = DocReferencesWidgetStory;
typedef _Args = DocReferencesWidgetArgs;
final DocReferencesWidgetComponent =
    Component<DocReferencesWidget, StoryArgs<DocReferencesWidget>>(
      name: 'DocReferencesWidget',
      path: '',
      typeId:
          'package:_test_pkg/doc_references.stories.dart#DocReferencesWidget',
      docComment: r'''A card that shows a [label] using a [DocReferencesBadge].

Styled using a [TextStyle] with a custom [TextStyle.fontSize], padded by
[EdgeInsets.all] and colored with a [Color].

Unknown references, such as [Missing], are kept as they are, and so are
references inside code, such as `[NotAReference]`.

Laid out along [Axis.horizontal] (one of [Axis.values]) depending on
[defaultTargetPlatform], and loaded with an [HttpClient].
Line with a hard break\
next line.

References the analyzer does not resolve: [build()], [Text] [Color] and
a [custom label][DocReferencesBadge].

```dart
// {@tool snippet} is kept inside code.
DocReferencesWidget(label: 'x')
```

Other kinds of references: the mixin [Diagnosticable], the typedef
[VoidCallback], the constant [kDebugMode], the prefixed [ui.Color], the
inherited [key] and [DocReferencesWidget.key], and [new Text].

See also:

 * [DocReferencesBadge.new], which creates the badge.
 * [String], for the [label] type.''',
      docReferences: const {
        'label': DocReference(
          'package:_test_pkg/doc_references.stories.dart#DocReferencesWidget',
        ),
        'DocReferencesBadge': DocReference(
          'package:_test_pkg/doc_references.stories.dart#DocReferencesBadge',
        ),
        'TextStyle': DocReference(
          'package:flutter/src/painting/text_style.dart#TextStyle',
          url: 'https://api.flutter.dev/flutter/painting/TextStyle-class.html',
        ),
        'TextStyle.fontSize': DocReference(
          'package:flutter/src/painting/text_style.dart#TextStyle',
          url: 'https://api.flutter.dev/flutter/painting/TextStyle/fontSize.html',
        ),
        'EdgeInsets.all': DocReference(
          'package:flutter/src/painting/edge_insets.dart#EdgeInsets',
          url: 'https://api.flutter.dev/flutter/painting/EdgeInsets/EdgeInsets.all.html',
        ),
        'Color': DocReference(
          'dart:ui#Color',
          url: 'https://api.flutter.dev/flutter/dart-ui/Color-class.html',
        ),
        'Axis.horizontal': DocReference(
          'package:flutter/src/painting/basic_types.dart#Axis',
          url: 'https://api.flutter.dev/flutter/painting/Axis.html#horizontal',
        ),
        'Axis.values': DocReference(
          'package:flutter/src/painting/basic_types.dart#Axis',
          url: 'https://api.flutter.dev/flutter/painting/Axis/values-constant.html',
        ),
        'defaultTargetPlatform': DocReference(
          'package:flutter/src/foundation/platform.dart#defaultTargetPlatform',
          url: 'https://api.flutter.dev/flutter/foundation/defaultTargetPlatform.html',
        ),
        'HttpClient': DocReference(
          'dart:_http#HttpClient',
          url: 'https://api.flutter.dev/flutter/dart-io/HttpClient-class.html',
        ),
        'build': DocReference(
          'package:_test_pkg/doc_references.stories.dart#DocReferencesWidget',
        ),
        'Text': DocReference(
          'package:flutter/src/widgets/text.dart#Text',
          url: 'https://api.flutter.dev/flutter/widgets/Text-class.html',
        ),
        'Diagnosticable': DocReference(
          'package:flutter/src/foundation/diagnostics.dart#Diagnosticable',
          url: 'https://api.flutter.dev/flutter/foundation/Diagnosticable-mixin.html',
        ),
        'VoidCallback': DocReference(
          'dart:ui#VoidCallback',
          url: 'https://api.flutter.dev/flutter/dart-ui/VoidCallback.html',
        ),
        'kDebugMode': DocReference(
          'package:flutter/src/foundation/constants.dart#kDebugMode',
          url: 'https://api.flutter.dev/flutter/foundation/kDebugMode-constant.html',
        ),
        'ui.Color': DocReference(
          'dart:ui#Color',
          url: 'https://api.flutter.dev/flutter/dart-ui/Color-class.html',
        ),
        'key': DocReference(
          'package:_test_pkg/doc_references.stories.dart#DocReferencesWidget',
          url: 'https://api.flutter.dev/flutter/widgets/Widget/key.html',
        ),
        'DocReferencesWidget.key': DocReference(
          'package:_test_pkg/doc_references.stories.dart#DocReferencesWidget',
          url: 'https://api.flutter.dev/flutter/widgets/Widget/key.html',
        ),
        'DocReferencesBadge.new': DocReference(
          'package:_test_pkg/doc_references.stories.dart#DocReferencesBadge',
        ),
        'String': DocReference(
          'dart:core#String',
          url: 'https://api.flutter.dev/flutter/dart-core/String-class.html',
        ),
      },
      stories: [$Default..$generatedName = 'Default'],
    );
typedef DocReferencesWidgetScenario =
    Scenario<DocReferencesWidget, DocReferencesWidgetArgs>;
typedef DocReferencesWidgetDefaults =
    Defaults<DocReferencesWidget, DocReferencesWidgetArgs>;

class DocReferencesWidgetStory
    extends Story<DocReferencesWidget, DocReferencesWidgetArgs> {
  DocReferencesWidgetStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    DocReferencesWidgetArgs? args,
    StoryWidgetBuilder<DocReferencesWidget, DocReferencesWidgetArgs>? builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? DocReferencesWidgetArgs(),
         builder:
             builder ??
             (context, args) =>
                 DocReferencesWidget(key: args.key, label: args.label),
       );
}

class DocReferencesWidgetArgs extends StoryArgs<DocReferencesWidget> {
  DocReferencesWidgetArgs({Arg<Key?>? key, Arg<String>? label})
    : this.keyArg = $initArg('key', key, null),
      this.labelArg = $initArg('label', label, StringArg(''))!;

  DocReferencesWidgetArgs.fixed({Key? key, String label = ''})
    : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null),
      this.labelArg = $initArg('label', Arg.fixed(label), null)!;

  final Arg<Key?>? keyArg;

  final Arg<String> labelArg;

  Key? get key => keyArg?.value;

  String get label => labelArg.value;

  @override
  List<Arg?> get list => [keyArg, labelArg];
}
