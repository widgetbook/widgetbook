import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:file/file.dart';
import 'package:file/local.dart';
import 'package:glob/glob.dart';
import 'package:mason_logger/mason_logger.dart';
import 'package:path/path.dart' as p;

import '../analyzer/collectors/component_collector.dart';
import '../core/cli_exception.dart';
import 'test_exit_codes.dart';

/// Resolves `--path` values to the names of the components their stories
/// files declare.
class StoriesResolver {
  const StoriesResolver(
    this.rootPath, {
    this.fileSystem = const LocalFileSystem(),
    this.logger,
  });

  /// The directory relative paths and globs are resolved against.
  final String rootPath;

  final FileSystem fileSystem;

  /// Warns about the stories files of a folder or glob that are skipped.
  final Logger? logger;

  static const storiesExtension = '.stories.dart';

  /// Resolves each of the [paths] (a file, a folder or a glob) to its stories
  /// files, and each file to the names of the components it declares.
  ///
  /// A file passed explicitly must declare a component. The files of a folder
  /// or glob that declare none, e.g. a helper named `*.stories.dart`, are
  /// skipped with a warning, as long as one of them declares a component.
  Map<String, Set<String>> resolve(Iterable<String> paths) {
    final names = <String, Set<String>>{};
    final skipped = <String>{};

    for (final path in paths) {
      final files = findFiles(path);
      for (final file in files) {
        names[file] ??= componentNames(file);
      }

      final empty = files.where((file) => names[file]!.isEmpty).toList();
      if (empty.length == files.length) {
        final isFile = fileSystem.file(p.join(rootPath, path)).existsSync();
        throw CliException(
          isFile
              ? '$path declares no Widgetbook component '
                    '(expected a $storiesExtension file with '
                    'const meta = Meta(...))'
              : '$path has no $storiesExtension file that declares a '
                    'Widgetbook component',
          TestExitCodes.noComponent,
        );
      }

      skipped.addAll(empty);
    }

    for (final file in skipped) {
      logger?.warn('Skipped $file, as it declares no Widgetbook component.');
    }

    return {
      for (final MapEntry(key: file, value: fileNames) in names.entries)
        if (fileNames.isNotEmpty) file: fileNames,
    };
  }

  /// The stories files at [path], relative to [rootPath].
  ///
  /// An existing path is never treated as a glob, as folder names such as
  /// `[shared]` would otherwise be read as glob syntax.
  List<String> findFiles(String path) {
    final absolute = p.normalize(p.join(rootPath, path));

    final List<String> files;
    if (fileSystem.file(absolute).existsSync()) {
      // An explicit file is kept as is, so a file that is not a stories file
      // is reported instead of silently matching nothing.
      files = [absolute];
    } else if (fileSystem.directory(absolute).existsSync()) {
      files = fileSystem
          .directory(absolute)
          .listSync(recursive: true)
          .whereType<File>()
          .map((file) => file.path)
          .where((file) => file.endsWith(storiesExtension))
          .toList();
    } else {
      final Glob glob;
      try {
        glob = Glob(path);
      } on FormatException catch (error) {
        throw CliException(
          '$path not found, and it is not a valid glob: ${error.message}',
          TestExitCodes.pathNotFound,
        );
      }

      files = glob
          .listFileSystemSync(fileSystem, root: rootPath)
          .whereType<File>()
          .map((file) => p.normalize(file.path))
          .where((file) => file.endsWith(storiesExtension))
          .toList();
    }

    if (files.isEmpty) {
      throw CliException('$path not found', TestExitCodes.pathNotFound);
    }

    return (files.map((file) => p.relative(file, from: rootPath)).toList())
      ..sort();
  }

  /// The names of the components declared in [file], relative to [rootPath],
  /// or an empty set if it declares none.
  ///
  /// The name of a component is the `name` of the file's `ComponentMeta`, or
  /// the widget of its `Meta` constructor tear-offs, as in the generated code.
  Set<String> componentNames(String file) {
    final path = p.normalize(p.absolute(rootPath, file));
    final unit = parseString(
      content: fileSystem.file(path).readAsStringSync(),
      path: path,
      featureSet: FeatureSet.latestLanguageVersion(),
    ).unit;

    final widgets = ComponentCollector();
    try {
      unit.visitChildren(widgets);
    } on Exception catch (error) {
      // The collector throws when a `Meta` has no constructor tear-off, e.g.
      // `Meta(buildCounter)`, which the generator cannot read either.
      final message = error.toString().replaceFirst('Exception: ', '');
      throw CliException(
        'The Meta in $file has no constructor tear-off ($message), '
        'so its component cannot be resolved. Pass one, e.g. '
        'Meta(MyWidget.new), or use --filter instead.',
        TestExitCodes.noComponent,
      );
    }

    if (widgets.data.isEmpty) return const {};

    final componentMeta = _ComponentMetaNameVisitor();
    unit.visitChildren(componentMeta);

    if (componentMeta.hasName) {
      final name = componentMeta.name;
      if (name == null) {
        throw CliException(
          'The ComponentMeta name in $file is not a string literal, '
          'so its component cannot be resolved. Use --filter instead.',
          TestExitCodes.noComponent,
        );
      }

      return {name};
    }

    return widgets.data;
  }
}

/// Finds the `name` argument of a `ComponentMeta(...)` variable.
class _ComponentMetaNameVisitor extends RecursiveAstVisitor<void> {
  /// Whether a `ComponentMeta` sets a `name`.
  bool hasName = false;

  /// The `name` of the `ComponentMeta`, or `null` if it is not a literal.
  String? name;

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    final arguments = switch (node.initializer) {
      MethodInvocation(:final methodName, :final argumentList)
          when methodName.name == 'ComponentMeta' =>
        argumentList,
      InstanceCreationExpression(:final constructorName, :final argumentList)
          when constructorName.type.name.lexeme == 'ComponentMeta' =>
        argumentList,
      _ => null,
    };

    final nameArgument = arguments?.arguments
        .whereType<NamedArgument>()
        .where((argument) => argument.name.lexeme == 'name')
        .firstOrNull;

    if (nameArgument != null) {
      final expression = nameArgument.argumentExpression;
      hasName = expression is! NullLiteral;
      name = expression is SimpleStringLiteral ? expression.value : null;
    }

    super.visitVariableDeclaration(node);
  }
}
