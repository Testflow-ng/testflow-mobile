import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:testflow/core/providers/data_providers.dart';
import 'package:testflow/core/providers/auth_provider.dart';
import 'package:testflow/core/models/user.dart';

/// Cache keys have to include the user id, or two accounts on one phone read
/// each other's history. This is cheap to get wrong — an escaped `$` in a Dart
/// string turns the whole interpolation into a literal and every user silently
/// shares one entry — so it gets a test.
void main() {
  User user(String id) => User(
        id: id,
        fullName: 'A B',
        email: 'a@b.c',
        role: 'student',
        streakCount: 0,
        pinnedSubjects: const [],
        showOnLeaderboard: true,
        isEmailVerified: true,
      );

  String keyFor(ProviderContainer c, String id) {
    c.read(authProvider.notifier).state =
        AuthState(status: AuthStatus.authenticated, user: user(id));
    // Reading the notifier builds it, which is when `key` becomes meaningful.
    return c.read(sessionsProvider.notifier).key;
  }

  test('no key contains a literal dollar or brace', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final key = keyFor(container, 'user-1');
    expect(key.contains(r'$'), isFalse, reason: 'interpolation did not run: $key');
    expect(key.contains('{'), isFalse, reason: 'interpolation did not run: $key');
  });

  test('two users get two different keys', () {
    final a = ProviderContainer();
    final b = ProviderContainer();
    addTearDown(a.dispose);
    addTearDown(b.dispose);
    expect(keyFor(a, 'user-1'), isNot(keyFor(b, 'user-2')));
  });

  test('the key names the user', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(keyFor(container, 'user-42'), contains('user-42'));
  });
}
