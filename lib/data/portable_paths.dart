import 'dart:io';
import 'package:path/path.dart' as p;

/// Resolve the portable user-data directory next to the running executable.
///
/// Layout (portable zip distribution):
///   Windows: `<exe_dir>/userdata/`          (exe sibling)
///   macOS:   `<folder containing jiragantt.app>/userdata/`
///
/// Name is deliberately `userdata/` and NOT `data/`, because on Windows the
/// Flutter runtime owns `<exe_dir>/data/` (asset bundle, icudtl.dat, etc.).
/// Never uses `path_provider.AppSupport` — portable zip distribution requires
/// writes beside the binary only.
Directory appDataDir() {
  final exe = File(Platform.resolvedExecutable);
  Directory base;
  if (Platform.isMacOS && exe.path.contains('.app/Contents/MacOS/')) {
    // exe: .../jiragantt.app/Contents/MacOS/jiragantt
    // parent chain: MacOS -> Contents -> jiragantt.app -> (sibling dir)
    base = exe.parent.parent.parent.parent;
  } else {
    base = exe.parent;
  }
  final d = Directory(p.join(base.path, 'userdata'));
  if (!d.existsSync()) {
    d.createSync(recursive: true);
  }
  return d;
}

/// `userdata/config.json`
File configFile() => File(p.join(appDataDir().path, 'config.json'));

/// `userdata/cache.sqlite`
File cacheDbFile() => File(p.join(appDataDir().path, 'cache.sqlite'));

/// `userdata/logs/`
Directory logsDir() {
  final d = Directory(p.join(appDataDir().path, 'logs'));
  if (!d.existsSync()) d.createSync(recursive: true);
  return d;
}

/// `userdata/exports/`
Directory exportsDir() {
  final d = Directory(p.join(appDataDir().path, 'exports'));
  if (!d.existsSync()) d.createSync(recursive: true);
  return d;
}
