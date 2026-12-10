// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'generic.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<GenericWidget, StoryArgs<GenericWidget>>;
typedef _Scenario<T extends num> = GenericWidgetScenario<T>;
typedef _Defaults = GenericWidgetDefaults;
typedef _Story<T extends num> = GenericWidgetStory<T>;
typedef _Args<T extends num> = GenericWidgetArgs<T>;
final GenericWidgetComponent =
    Component<GenericWidget, StoryArgs<GenericWidget>>(
      name: 'GenericWidget',
      path: '',
      typeId: 'package:_test_pkg/generic.stories.dart#GenericWidget',
      stories: [$Default..$generatedName = 'Default'],
    );
typedef GenericWidgetScenario<T extends num> =
    Scenario<GenericWidget<T>, GenericWidgetArgs<T>>;
typedef GenericWidgetDefaults = Defaults<GenericWidget, GenericWidgetArgs>;

class GenericWidgetStory<T extends num>
    extends Story<GenericWidget<T>, GenericWidgetArgs<T>> {
  GenericWidgetStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    required super.args,
    StoryWidgetBuilder<GenericWidget<T>, GenericWidgetArgs<T>>? builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         builder:
             builder ??
             (context, args) =>
                 GenericWidget<T>(key: args.key, value: args.value),
       );
}

class GenericWidgetArgs<T extends num> extends StoryArgs<GenericWidget<T>> {
  GenericWidgetArgs({Arg<Key?>? key, required Arg<T> value})
    : this.keyArg = $initArg('key', key, null),
      this.valueArg = $initArg('value', value, null)!;

  GenericWidgetArgs.fixed({Key? key, required T value})
    : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null),
      this.valueArg = $initArg('value', Arg.fixed(value), null)!;

  final Arg<Key?>? keyArg;

  final Arg<T> valueArg;

  Key? get key => keyArg?.value;

  T get value => valueArg.value;

  @override
  List<Arg?> get list => [keyArg, valueArg];
}
