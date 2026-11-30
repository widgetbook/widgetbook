@TestOn('vm')
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file/memory.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:widgetbook_cli/src/commands/test.dart';
import 'package:widgetbook_cli/src/core/cli_exception.dart';
import 'package:widgetbook_cli/src/test/test_exit_codes.dart';
import 'package:widgetbook_cli/src/utils/executable_manager.dart';

import '../../helper/mocks.dart';

class FakeProcess extends Fake implements Process {
  FakeProcess({this.exit = 0, String output = '', this.report = const []})
    : stdout = Stream.value(utf8.encode(output));

  final int exit;

  /// The events written to the JSON file reporter, if one is passed.
  final List<Map<String, Object?>> report;

  @override
  final Stream<List<int>> stdout;

  @override
  Stream<List<int>> get stderr => const Stream.empty();

  @override
  Future<int> get exitCode async => exit;

  @override
  bool kill([ProcessSignal signal = ProcessSignal.sigterm]) => true;
}

void main() {
  group('widgetbook test', () {
    const root = '/project';
    late MemoryFileSystem fileSystem;
    late MockProcessManager processManager;

    /// The exit code and output of each executable, by its first argument.
    late Map<String, FakeProcess> processes;

    late bool buildRunnerRunning;

    void write(String path, String content) {
      fileSystem.file(p.join(root, path))
        ..createSync(recursive: true)
        ..writeAsStringSync(content);
    }

    setUpAll(() => registerFallbackValue(<String>[]));

    setUp(() {
      fileSystem = MemoryFileSystem();
      write('test/widgetbook_test.dart', '');
      write('lib/counter.stories.dart', 'const meta = Meta(Counter.new);');
      write('lib/avatar.stories.dart', 'const meta = Meta(Avatar.new);');
      write('pubspec.lock', '''
packages:
  widgetbook:
    dependency: "direct main"
    source: hosted
    version: "4.0.0-beta.16"
''');

      processes = {};
      buildRunnerRunning = false;
      processManager = MockProcessManager();
      when(
        () => processManager.start(
          any(),
          workingDirectory: any(named: 'workingDirectory'),
          runInShell: any(named: 'runInShell'),
        ),
      ).thenAnswer((invocation) async {
        final command = invocation.positionalArguments.first as List<Object>;
        final process = processes[command.first] ?? FakeProcess();

        final reporter = command.indexOf('--file-reporter');
        if (reporter != -1) {
          final path = (command[reporter + 1] as String).substring(
            'json:'.length,
          );
          fileSystem
              .file(path)
              .writeAsStringSync(process.report.map(jsonEncode).join('\n'));
        }

        return process;
      });
    });

    /// Runs the command with [args] and returns its exit code.
    Future<int> run(List<String> args) async {
      final command = TestCommand(
        context: MockContext(),
        logger: MockLogger(),
        processManager: processManager,
        buildRunnerRunning: (packageDir) {
          expect(packageDir, root);
          return buildRunnerRunning;
        },
        fileSystem: fileSystem,
        workingDirectory: root,
      );

      final results = command.argParser.parse(args);
      final testArgs = await command.parseResults(MockContext(), results);
      return command.runWith(MockContext(), testArgs);
    }

    /// The commands started, in order, without the JSON file reporter the
    /// command adds to read the results.
    List<List<Object>> startedCommands() {
      final commands = verify(
        () => processManager.start(
          captureAny(),
          workingDirectory: root,
          runInShell: any(named: 'runInShell'),
        ),
      ).captured.cast<List<Object>>();

      final tempDir = fileSystem.systemTempDirectory.path;
      List<Object> withoutReport(List<Object> command) {
        final index = command.indexOf('--file-reporter');
        if (index == -1 ||
            !'${command[index + 1]}'.startsWith('json:$tempDir')) {
          return command;
        }

        return [...command.sublist(0, index), ...command.sublist(index + 2)];
      }

      return commands.map(withoutReport).toList();
    }

    /// A `testDone` event of the JSON reporter.
    Map<String, Object?> testDone({bool skipped = false, bool hidden = false}) {
      return {
        'type': 'testDone',
        'result': 'success',
        'skipped': skipped,
        'hidden': hidden,
      };
    }

    Matcher throwsCliException(int exitCode, String message) {
      return throwsA(
        isA<CliException>()
            .having((e) => e.exitCode, 'exitCode', exitCode)
            .having((e) => e.message, 'message', contains(message)),
      );
    }

    test('runs build_runner, then every scenario', () async {
      expect(await run([]), 0);

      expect(startedCommands(), [
        ['dart', 'run', 'build_runner', 'build'],
        ['flutter', 'test', 'test/widgetbook_test.dart'],
      ]);
    });

    test('skips build_runner while another one is running', () async {
      buildRunnerRunning = true;

      expect(await run([]), 0);

      expect(startedCommands(), [
        ['flutter', 'test', 'test/widgetbook_test.dart'],
      ]);
    });

    test('selects the components of --path and --filter', () async {
      await run([
        '--path',
        'lib/counter.stories.dart',
        '--filter',
        'Avatar/Default',
      ]);

      expect(startedCommands().last, [
        'flutter',
        'test',
        'test/widgetbook_test.dart',
        '--name',
        '^(?:Counter |Avatar Default )',
      ]);
    });

    test('passes --no-snapshots, --target and the rest', () async {
      write('test/catalog_test.dart', '');

      await run([
        '--no-build-runner',
        '--no-snapshots',
        '--target',
        'test/catalog_test.dart',
        '--filter',
        'Counter',
        '--',
        '--reporter',
        'expanded',
      ]);

      expect(startedCommands(), [
        [
          'flutter',
          'test',
          'test/catalog_test.dart',
          '--name',
          '^Counter ',
          '--dart-define=WIDGETBOOK_SNAPSHOTS=false',
          '--reporter',
          'expanded',
        ],
      ]);
    });

    test('returns the exit code of flutter test', () async {
      processes['flutter'] = FakeProcess(exit: 1);

      expect(await run(['--filter', 'Counter']), 1);
    });

    test('stops when build_runner fails', () async {
      processes['dart'] = FakeProcess(exit: 1);

      await expectLater(
        run([]),
        throwsCliException(
          TestExitCodes.buildRunnerFailed,
          'build_runner failed with exit code 1',
        ),
      );
      expect(startedCommands(), hasLength(1));
    });

    test('names the selection that ran no scenarios', () async {
      processes['flutter'] = FakeProcess(exit: 79);

      await expectLater(
        run(['--no-build-runner', '--path', 'lib/counter.stories.dart']),
        throwsCliException(
          TestExitCodes.noTestsRan,
          'Component "Counter" (lib/counter.stories.dart) ran no scenarios; '
          'its generated code may be stale. Run without --no-build-runner.',
        ),
      );
    });

    test('does not blame stale code when build_runner ran', () async {
      processes['flutter'] = FakeProcess(exit: 79);

      await expectLater(
        run(['--filter', 'Countr']),
        throwsCliException(
          TestExitCodes.noTestsRan,
          '"Countr" ran no scenarios; check that the names match',
        ),
      );
    });

    test('fails when every matched scenario is skipped', () async {
      processes['flutter'] = FakeProcess(
        report: [
          testDone(hidden: true),
          testDone(skipped: true),
          testDone(skipped: true),
        ],
      );

      await expectLater(
        run(['--filter', 'Counter', '--', '--reporter', 'json']),
        throwsCliException(
          TestExitCodes.allSkipped,
          'All scenarios of "Counter" are excluded via excludeFromTests',
        ),
      );
    });

    test('passes when a scenario ran besides the skipped ones', () async {
      processes['flutter'] = FakeProcess(
        output: 'All tests skipped.\n',
        report: [testDone(skipped: true), testDone()],
      );

      expect(await run(['--filter', 'Counter']), 0);
    });

    test('reads the results from a temporary JSON file reporter', () async {
      await run([]);

      final command =
          verify(
                () => processManager.start(
                  captureAny(that: contains('flutter')),
                  workingDirectory: root,
                  runInShell: any(named: 'runInShell'),
                ),
              ).captured.single
              as List<Object>;
      final reporter = command[command.indexOf('--file-reporter') + 1];

      expect(
        reporter,
        startsWith('json:${fileSystem.systemTempDirectory.path}'),
      );
      expect(fileSystem.systemTempDirectory.listSync(), isEmpty);
    });

    test('keeps a --file-reporter passed to flutter test', () async {
      processes['flutter'] = FakeProcess(output: 'All tests skipped.\n');

      expect(
        await run(['--', '--file-reporter', 'json:out.json']),
        0,
      );
      expect(startedCommands().last, [
        'flutter',
        'test',
        'test/widgetbook_test.dart',
        '--file-reporter',
        'json:out.json',
      ]);
    });

    test('exits with 130 when build_runner is interrupted', () async {
      processes['dart'] = FakeProcess(exit: interruptedExitCode);

      expect(await run([]), interruptedExitCode);
      expect(startedCommands(), hasLength(1));
    });

    test('exits with 130 when flutter test is interrupted', () async {
      processes['flutter'] = FakeProcess(
        exit: interruptedExitCode,
        report: [testDone(skipped: true)],
      );

      expect(await run([]), interruptedExitCode);
    });

    test('rejects a missing target before running anything', () async {
      await expectLater(
        run(['--target', 'test/missing_test.dart']),
        throwsCliException(
          TestExitCodes.pathNotFound,
          'test/missing_test.dart not found',
        ),
      );
      verifyNever(
        () => processManager.start(
          any(),
          workingDirectory: any(named: 'workingDirectory'),
          runInShell: any(named: 'runInShell'),
        ),
      );
    });

    test('rejects a missing path before running anything', () async {
      await expectLater(
        run(['--path', 'lib/missing.stories.dart']),
        throwsCliException(TestExitCodes.pathNotFound, 'not found'),
      );
    });

    test('rejects --no-snapshots on an older widgetbook', () async {
      write('pubspec.lock', '''
packages:
  widgetbook:
    source: hosted
    version: "4.0.0-beta.15"
''');

      await expectLater(
        run(['--no-snapshots']),
        throwsCliException(
          TestExitCodes.unsupportedVersion,
          '--no-snapshots requires widgetbook >= 4.0.0-beta.16',
        ),
      );
    });

    test('does not check the version without --no-snapshots', () async {
      fileSystem.file(p.join(root, 'pubspec.lock')).deleteSync();

      expect(await run([]), 0);
    });
  });
}
