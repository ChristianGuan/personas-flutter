// Host microbenchmark of progress membership only; no image/model/UI timing.
import 'dart:convert';

void main() {
  for (final count in [100, 500, 1000, 5000, 10000, 20000]) {
    final ids = List.generate(count, (i) => 'photo$i');
    final before = <int>[], after = <int>[];
    for (var sample = 0; sample < 5; sample++) {
      final reviewed = <String>[];
      var accepted = 0;
      final clock = Stopwatch()..start();
      for (final id in ids) {
        if (ids.contains(id) && !reviewed.any((previous) => previous == id)) {
          reviewed.add(id);
          accepted++;
        }
      }
      clock.stop();
      if (sample > 0) before.add(clock.elapsedMicroseconds);
      final selected = ids.toSet(), seen = <String>{};
      var indexed = 0;
      clock.reset();
      clock.start();
      for (final id in ids) {
        if (selected.contains(id) && seen.add(id)) indexed++;
      }
      clock.stop();
      if (sample > 0) after.add(clock.elapsedMicroseconds);
      if (accepted != count || indexed != count)
        throw StateError('Invalid run');
    }
    before.sort();
    after.sort();
    print(
      jsonEncode({
        'photos': count,
        'listMedianUs': (before[1] + before[2]) / 2,
        'setMedianUs': (after[1] + after[2]) / 2,
        'scope': 'host_membership_only',
        'samples': 4,
      }),
    );
  }
}
