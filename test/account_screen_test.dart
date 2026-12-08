import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monseeva/core/backend/auth_service.dart';
import 'package:monseeva/core/providers.dart';
import 'package:monseeva/core/theme/app_theme.dart';
import 'package:monseeva/features/account/account_screen.dart';

class _FakeAuthService implements AuthService {
  _FakeAuthService({AppUser? initialUser}) : _user = initialUser {
    _controller.add(_user);
  }

  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast();
  AppUser? _user;
  int signInCalls = 0;
  int signOutCalls = 0;

  @override
  bool get isConfigured => true;

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> get authStateChanges async* {
    yield _user;
    yield* _controller.stream;
  }

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    _user = AppUser(id: 'u1', email: email);
    _controller.add(_user);
  }

  @override
  Future<bool> signUp({
    required String email,
    required String password,
  }) async {
    _user = AppUser(id: 'u1', email: email);
    _controller.add(_user);
    return true;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    _user = null;
    _controller.add(null);
  }

  @override
  Future<void> deleteAccount() async {
    _user = null;
    _controller.add(null);
  }

  @override
  Future<void> sendPasswordReset(String email) async {}
}

void main() {
  Future<void> pumpAccount(
    WidgetTester tester,
    _FakeAuthService auth,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const AccountScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan form masuk saat belum login', (
    WidgetTester tester,
  ) async {
    await pumpAccount(tester, _FakeAuthService());

    expect(find.text('Masuk'), findsWidgets);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });

  testWidgets('menampilkan email dan tombol keluar saat sudah login', (
    WidgetTester tester,
  ) async {
    await pumpAccount(
      tester,
      _FakeAuthService(
        initialUser: const AppUser(id: 'u1', email: 'kiral@example.com'),
      ),
    );

    expect(find.text('kiral@example.com'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk'), findsWidgets);
  });

  testWidgets('tombol masuk memanggil service auth', (
    WidgetTester tester,
  ) async {
    final _FakeAuthService auth = _FakeAuthService();
    await pumpAccount(tester, auth);

    await tester.enterText(
      find.byKey(const Key('account_email')),
      'kiral@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('account_password')),
      'rahasia123',
    );
    await tester.tap(find.byKey(const Key('account_submit')));
    await tester.pumpAndSettle();

    expect(auth.signInCalls, 1);
    expect(find.text('kiral@example.com'), findsOneWidget);
  });
}
