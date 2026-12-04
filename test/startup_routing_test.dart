import 'dart:io';

import 'package:done_today/main.dart';
import 'package:done_today/providers/auth/auth_notifier.dart';
import 'package:done_today/state/auth/auth_state.dart';
import 'package:done_today/storage/hive/hive_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('donetoday_hive_test_');
    Hive.init(tempDir.path);
    await Hive.openBox('settings');
    await Hive.openBox('logs');
    await Hive.openBox('challenges');
  });

  tearDown(() async {
    await Hive.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('Startup & Auth Session Restoration', () {
    testWidgets(
      'fresh launch without saved session exits splash to onboarding',
      (WidgetTester tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const DoneToday(),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(container.read(authNotifierProvider), isA<AuthLoggedOut>());
        expect(find.text('LOADING LOGS...'), findsNothing);
        expect(find.text('Let’s Get Started'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'launch with valid saved session exits splash to dashboard',
      (WidgetTester tester) async {
        await tester.runAsync(() async {
          await HiveService.setToken('local_session');
          await HiveService.setUserDetails({
            'id': 'user_123',
            'email': 'local@account',
            'name': 'Daily Explorer',
            'isLocal': true,
          });
        });

        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const DoneToday(),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(container.read(authNotifierProvider), isA<AuthLoggedIn>());
        expect(find.text('LOADING LOGS...'), findsNothing);
        expect(find.text('Let’s Get Started'), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'launch with malformed user details falls back to onboarding instead of hanging',
      (WidgetTester tester) async {
        await tester.runAsync(() async {
          await HiveService.setToken('local_session');
          await HiveService.setUserDetails({'name': 'Broken User'});
        });

        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const DoneToday(),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(container.read(authNotifierProvider), isA<AuthLoggedOut>());
        expect(find.text('LOADING LOGS...'), findsNothing);
        expect(find.text('Let’s Get Started'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  });
}
