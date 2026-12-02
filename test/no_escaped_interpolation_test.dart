import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards against `\$` inside a normal Dart string.
///
/// This has now shipped twice: once as a cache key that was identical for every
/// user, and once as a heading that read `Nothing matches "${query.trim()}"` on
/// screen. Both came from writing Dart through a shell heredoc, where `$` has
/// to be escaped for the shell and the escape then survives into the source.
///
/// The analyzer says nothing — `'\$'` is a perfectly legal string — so the only
/// way to catch it is to look.
void main() {
  test('no source file escapes a dollar outside a raw string', () {
    final offenders = <String>[];

    for (final file in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (!line.contains(r'\$')) continue;
        // Raw strings are the legitimate case: r'\$\$(.+?)\$\$' is a regex.
        if (line.contains("r'") || line.contains('r"')) continue;
        offenders.add('${file.path}:${i + 1}  ${line.trim()}');
      }
    }

    expect(
      offenders,
      isEmpty,
      reason: 'escaped interpolation ships the literal text to the UI:\n'
          '${offenders.join('\n')}',
    );
  });
}
