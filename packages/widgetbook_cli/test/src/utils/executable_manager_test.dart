@TestOn('vm')
library;

import 'dart:async';
import 'dart:io';

import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:widgetbook_cli/src/core/cli_exception.dart';
import 'package:widgetbook_cli/src/utils/executable_manager.dart';

import '../../helper/mocks.dart';

/// A process that runs until it is killed, then exits with [exitOnKill].
class _RunningProcess extends Fake implements Process {
  _RunningProcess(this.exitOnKill);

  final int exitOnKill;
  final _stdout = StreamController<List<int>>();
  final _exitCode = Completer<int>();
  ProcessSignal? killedWith;

  @override
  Stream<List<int>> get stdout => _stdout.stream;

  @override
  Stream<List<int>> get stderr => const Stream.empty();

  @override
  Future<int> get exitCode => _exitCode.future;

  @override
  bool kill([ProcessSignal signal = ProcessSignal.sigterm]) {
    killedWith = signal;
    _stdout.close();
    _exitCode.complete(exitOnKill);
    return true;
  }
}

void main() {
  group('stream', () {
    late MockProcessManager processManager;

    setUp(() {
      processManager = MockProcessManager();
    });

    void startReturns(Process process) {
      when(
        () => processManager.start(
          any(),
          workingDirectory: any(named: 'workingDirectory'),
          runInShell: any(named: 'runInShell'),
        ),
      ).thenAnswer((_) async => process);
    }

    test('returns the exit code of the executable', () async {
      final process = _RunningProcess(1);
      startReturns(process);

      final exitCode = processManager.stream('flutter', ['test']);
      process.kill();

      expect(await exitCode, 1);
    });

    for (final exitOnKill in [0, 1]) {
      test('throws 130 when interrupted, even if the executable exits with '
          '$exitOnKill', () async {
        final process = _RunningProcess(exitOnKill);
        startReturns(process);
        final interrupts = StreamController<ProcessSignal>();

        final result = processManager.stream(
          'flutter',
          ['test'],
          interrupts: interrupts.stream,
        );
        await Future<void>.delayed(Duration.zero);
        interrupts.add(ProcessSignal.sigint);

        await expectLater(
          result,
          throwsA(
            isA<CliException>().having(
              (e) => e.exitCode,
              'exitCode',
              interruptedExitCode,
            ),
          ),
        );
        expect(process.killedWith, ProcessSignal.sigint);
      });
    }
  });
}
