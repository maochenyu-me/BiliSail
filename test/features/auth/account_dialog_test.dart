import '../../support/material_tooltip_finder.dart';

import 'package:bilisail/domain/user.dart';

import 'dart:async';

import 'package:bilisail/features/auth/application/auth_controller.dart';
import 'package:bilisail/features/auth/domain/auth_repository.dart';
// 二改开始：扫码登录-跳转登录测试
import 'package:bilisail/features/auth/presentation/official_app_login_launcher.dart';
// 二改结束
import 'package:bilisail/features/auth/presentation/account_button.dart';
import 'package:bilisail/features/auth/presentation/account_menu.dart';
import 'package:bilisail/features/auth/application/account_overview_controller.dart';
import 'package:bilisail/features/auth/domain/account_overview.dart';
// 二改开始：扫码登录-跳转登录测试
import 'package:flutter/foundation.dart';
// 二改结束
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('signed in account opens own profile and closes dialog', (
    tester,
  ) async {
    final repository = _FakeAuthRepository();
    addTearDown(repository.dispose);
    repository._current = const AuthState(
      status: AuthStatus.signedIn,
      userName: '本人',
      mid: '123',
    );
    final opened = <UserId>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          accountOverviewProvider.overrideWith(
            (ref) async => const AccountOverview(level: 6),
          ),
        ],
        child: MaterialApp(
          home: Scaffold(body: AccountButton(onOpenUser: opened.add)),
        ),
      ),
    );
    await tester.tap(findMaterialTooltip('我的账号'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('个人中心'));
    await tester.pumpAndSettle();
    expect(opened, [const UserId('123')]);
    expect(find.byType(AccountDialog), findsNothing);
    expect(find.byType(AccountMenu), findsNothing);
  });
  testWidgets(
    'guest can open settings from the avatar without starting QR login',
    (tester) async {
      final repository = _FakeAuthRepository();
      addTearDown(repository.dispose);
      final routes = <String>[];
      await tester.pumpWidget(_app(repository, onNavigate: routes.add));
      await tester.tap(findMaterialTooltip('登录'));
      await tester.pumpAndSettle();
      await tester.tap(findMaterialTooltip('设置'));
      await tester.pumpAndSettle();
      expect(routes, ['/settings']);
      expect(find.text('获取登录二维码'), findsNothing);
    },
  );

  testWidgets('closing an active QR dialog cancels sign in', (tester) async {
    final repository = _FakeAuthRepository();
    addTearDown(repository.dispose);
    await tester.pumpWidget(_app(repository));
    await tester.tap(findMaterialTooltip('登录'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('获取登录二维码'));
    await tester.pumpAndSettle();
    expect(find.text('使用哔哩哔哩手机客户端扫一扫'), findsOneWidget);

    await tester.tap(findMaterialTooltip('关闭'));
    await tester.pumpAndSettle();
    expect(find.byType(AccountDialog), findsNothing);
    expect(repository.cancelCalls, greaterThanOrEqualTo(1));
  });

  testWidgets('force-unmounting an active dialog cancels sign in', (
    tester,
  ) async {
    final repository = _FakeAuthRepository();
    addTearDown(repository.dispose);
    await tester.pumpWidget(_app(repository));
    await tester.tap(findMaterialTooltip('登录'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('获取登录二维码'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    await tester.pump();
    expect(repository.cancelCalls, greaterThanOrEqualTo(1));
  });

  testWidgets('QR dialog fits a narrow window at double text scale', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 600);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final repository = _FakeAuthRepository();
    addTearDown(repository.dispose);
    await tester.pumpWidget(_app(repository, textScale: 2));
    await tester.tap(findMaterialTooltip('登录'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('获取登录二维码'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  // 二改开始：扫码登录-跳转登录
  testWidgets('Android shows jump login button only for active QR states', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final repository = _FakeAuthRepository();
    addTearDown(repository.dispose);
    await _openQr(
      tester,
      repository,
      launchOfficialAppLogin: (_) async => true,
    );
    expect(find.text('跳转哔哩哔哩登录'), findsOneWidget);

    final qrUri = repository.current.qrUri;
    repository.emit(AuthState(status: AuthStatus.waitingConfirm, qrUri: qrUri));
    await tester.pumpAndSettle();
    expect(find.text('跳转哔哩哔哩登录'), findsOneWidget);

    repository.emit(
      AuthState(
        status: AuthStatus.expired,
        qrUri: Uri.parse('https://example.test/qr'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('跳转哔哩哔哩登录'), findsNothing);

    repository.emit(
      AuthState(
        status: AuthStatus.failed,
        qrUri: Uri.parse('https://example.test/qr'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('跳转哔哩哔哩登录'), findsNothing);
  });

  testWidgets('non-Android hides jump login button', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final repository = _FakeAuthRepository();
    addTearDown(repository.dispose);
    await _openQr(
      tester,
      repository,
      launchOfficialAppLogin: (_) async => true,
    );
    expect(find.text('跳转哔哩哔哩登录'), findsNothing);
  });

  testWidgets(
    'jump login opens official app scheme and keeps QR polling while away',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final repository = _FakeAuthRepository();
      addTearDown(repository.dispose);
      final launched = <Uri>[];
      await _openQr(
        tester,
        repository,
        launchOfficialAppLogin: (uri) async {
          launched.add(uri);
          return true;
        },
      );

      await tester.tap(find.text('跳转哔哩哔哩登录'));
      await tester.pump();
      expect(
        launched.single.toString(),
        'bilibili://browser?url=https%3A%2F%2Fexample.test%2Fqr',
      );
      expect(repository.cancelCalls, 0);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(repository.cancelCalls, 0);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(repository.cancelCalls, greaterThan(0));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
    },
  );

  testWidgets('jump login failure shows install hint and resets', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final repository = _FakeAuthRepository();
    addTearDown(repository.dispose);
    final launched = <Uri>[];
    await _openQr(
      tester,
      repository,
      launchOfficialAppLogin: (uri) async {
        launched.add(uri);
        return false;
      },
    );

    await tester.tap(find.text('跳转哔哩哔哩登录'));
    await tester.pumpAndSettle();
    expect(
      launched.single.toString(),
      'bilibili://browser?url=https%3A%2F%2Fexample.test%2Fqr',
    );
    expect(find.text('未找到哔哩哔哩 App，请先安装或使用二维码登录'), findsOneWidget);
    expect(repository.cancelCalls, 0);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(repository.cancelCalls, greaterThan(0));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
  });

  testWidgets('jump login launcher exceptions are treated as failure', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final repository = _FakeAuthRepository();
    addTearDown(repository.dispose);
    await _openQr(
      tester,
      repository,
      launchOfficialAppLogin: (_) async => throw StateError('no activity'),
    );
    await tester.tap(find.text('跳转哔哩哔哩登录'));
    await tester.pumpAndSettle();
    expect(find.text('未找到哔哩哔哩 App，请先安装或使用二维码登录'), findsOneWidget);
  });

  testWidgets('paused cancels a normal QR sign in', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final repository = _FakeAuthRepository();
    addTearDown(repository.dispose);
    await _openQr(
      tester,
      repository,
      launchOfficialAppLogin: (_) async => true,
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(repository.cancelCalls, greaterThan(0));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
  });
  // 二改结束
}

// 二改开始：扫码登录-跳转登录测试
Future<void> _openQr(
  WidgetTester tester,
  _FakeAuthRepository repository, {
  Future<bool> Function(Uri)? launchOfficialAppLogin,
}) async {
  await tester.pumpWidget(
    _app(repository, launchOfficialAppLogin: launchOfficialAppLogin),
  );
  await tester.tap(findMaterialTooltip('登录'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('获取登录二维码'));
  await tester.pumpAndSettle();
}
// 二改结束

Widget _app(
  _FakeAuthRepository repository, {
  double textScale = 1,
  ValueChanged<String>? onNavigate,
  // 二改开始：扫码登录-跳转登录测试
  Future<bool> Function(Uri)? launchOfficialAppLogin,
  // 二改结束
}) => ProviderScope(
  overrides: [
    authRepositoryProvider.overrideWithValue(repository),
    // 二改开始：扫码登录-跳转登录测试
    if (launchOfficialAppLogin != null)
      officialAppLoginLauncherProvider.overrideWithValue(
        launchOfficialAppLogin,
      ),
    // 二改结束
  ],
  child: MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child ?? const SizedBox(),
    ),
    home: Scaffold(
      body: Center(child: AccountButton(onNavigate: onNavigate)),
    ),
  ),
);

final class _FakeAuthRepository implements AuthRepository {
  final _changes = StreamController<AuthState>.broadcast(sync: true);
  AuthState _current = const AuthState();
  int cancelCalls = 0;

  @override
  AuthState get current => _current;

  @override
  Stream<AuthState> get changes => _changes.stream;

  @override
  Future<void> restore() async {}

  @override
  Future<void> signIn() async {
    emit(
      AuthState(
        status: AuthStatus.waitingScan,
        qrUri: Uri.parse('https://example.test/qr'),
      ),
    );
  }

  // 二改开始：扫码登录-跳转登录测试
  void emit(AuthState state) {
    _current = state;
    _changes.add(state);
  }
  // 二改结束

  @override
  void cancelSignIn() => cancelCalls++;

  @override
  Future<void> signOut() async {}

  Future<void> dispose() => _changes.close();
}
