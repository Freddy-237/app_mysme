import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:motion_tab_bar/MotionTabBar.dart';
import 'package:mysme/features/home/widgets/main_tab_shell.dart';

GoRouter _router() => GoRouter(
      initialLocation: '/home',
      routes: [
        ShellRoute(
          builder: (context, state, child) => MainTabShell(child: child),
          routes: [
            for (final path in mainTabPaths)
              GoRoute(
                path: path,
                pageBuilder: (context, state) =>
                    NoTransitionPage(child: Text('page $path')),
              ),
          ],
        ),
        GoRoute(
          path: '/chat',
          builder: (context, state) => const Text('chat'),
        ),
      ],
    );

void main() {
  testWidgets('switches tab instantly and keeps one bottom bar',
      (tester) async {
    final router = _router();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.text('page /home'), findsOneWidget);
    expect(find.byType(MotionTabBar), findsOneWidget);
    final barBefore = tester.element(find.byType(MotionTabBar));

    await tester.tap(find.byIcon(Icons.chat_bubble_outline_rounded));
    // One frame is enough: no sliding page transition.
    await tester.pump();

    expect(find.text('page /discussions'), findsOneWidget);
    expect(find.text('page /home'), findsNothing);
    expect(find.byType(MotionTabBar), findsOneWidget);
    // The very same bar is reused instead of a new one being built.
    expect(tester.element(find.byType(MotionTabBar)), same(barBefore));
    await tester.pumpAndSettle();
  });

  testWidgets('follows navigation that does not come from the bar',
      (tester) async {
    final router = _router();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    router.go('/settings');
    await tester.pumpAndSettle();

    expect(find.text('page /settings'), findsOneWidget);
    expect(find.byType(MotionTabBar), findsOneWidget);
  });
}
