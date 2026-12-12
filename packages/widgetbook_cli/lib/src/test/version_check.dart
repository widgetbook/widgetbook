import 'package:file/file.dart';
import 'package:file/local.dart';
import 'package:path/path.dart' as p;
import 'package:pub_semver/pub_semver.dart';
import 'package:yaml/yaml.dart';

import '../api/models/versions_metadata.dart';
import '../core/cli_exception.dart';
import 'test_exit_codes.dart';

/// The first `widgetbook` version that reads the `WIDGETBOOK_SNAPSHOTS`
/// define in `testWidgetbook`.
final minSnapshotsDefineVersion = Version.parse('4.0.0-beta.16');

/// Throws if the `widgetbook` version resolved for the project at
/// [projectDir] is older than [minVersion], as the CLI is installed globally
/// and a newer flag would otherwise be silently ignored.
///
/// The `pubspec.lock` is looked up from [projectDir] upwards, as packages of
/// a pub workspace share the lock file of the workspace root. A lock file that
/// does not list `widgetbook`, e.g. a stale one of a workspace member, is
/// passed over. A `path`
/// dependency is not checked, as its version is not bumped before a release.
void checkWidgetbookVersion({
  required String projectDir,
  required String flag,
  required Version minVersion,
  FileSystem fileSystem = const LocalFileSystem(),
}) {
  final locked = resolveLockedWidgetbook(projectDir, fileSystem: fileSystem);
  if (locked == null) {
    throw CliException(
      'Could not find the widgetbook version in pubspec.lock; '
      'run flutter pub get first.',
      TestExitCodes.unsupportedVersion,
    );
  }

  final (:version, :source) = locked;
  if (source == 'path') return;

  if (version < minVersion) {
    throw CliException(
      '$flag requires widgetbook >= $minVersion (found $version)',
      TestExitCodes.unsupportedVersion,
    );
  }
}

/// The `widgetbook` version and source in the nearest `pubspec.lock` at or
/// above [projectDir] that lists `widgetbook`, or `null` if there is none.
({Version version, String? source})? resolveLockedWidgetbook(
  String projectDir, {
  FileSystem fileSystem = const LocalFileSystem(),
}) {
  var dir = p.normalize(p.absolute(projectDir));
  while (true) {
    final lockFile = fileSystem.file(p.join(dir, 'pubspec.lock'));
    if (lockFile.existsSync()) {
      final lock = loadYaml(lockFile.readAsStringSync());
      if (lock is YamlMap && lock['packages'] is YamlMap) {
        final version = lock.versionOf('widgetbook');
        if (version != null) {
          return (
            version: Version.parse(version),
            source: lock.sourceOf('widgetbook'),
          );
        }
      }
    }

    final parent = p.dirname(dir);
    if (parent == dir) return null;
    dir = parent;
  }
}
