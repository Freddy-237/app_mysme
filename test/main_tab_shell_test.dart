import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:motion_tab_bar/MotionTabBar.dart';
import 'package:mysme/features/home/widgets/main_tab_shell.dart';

GoRouter _router() => GoRouter(
      initialLocation: '/home',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) =>
              MainTabShell(navigationShell: shell),
          branches: [
            for (final path in mainTabPaths)
              StatefulShellBranch(routes: [
                GoRoute(
                  path: path,
                  builder: (context, state) => _Counter(label: path),
                ),
              ]),
          ],
        ),
        GoRoute(
          path: '/chat',
          builder: (context, state) => const Text('chat'),
        ),
      ],
    );

/// A page with its own state, to check tabs are kept alive between visits.
class _Counter extends StatefulWidget {
  const _Counter({required this.label});
  final String label;
  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int count = 0;
  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: () => setState(() => count++),
        child: Text('${widget.label} $count'),
      );
}

void main() {
  testWidgets('switches tab instantly and keeps one bottom bar',
      (tester) async {
    final router = _router();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.text('/home 0'), findsOneWidget);
    expect(find.byType(MotionTabBar), findsOneWidget);
    final barBefore = tester.element(find.byType(MotionTabBar));

    await tester.tap(find.byIcon(Icons.chat_bubble_outline_rounded));
    // One frame is enough: no sliding page transition.
    await tester.pump();

    expect(find.text('/discussions 0'), findsOneWidget);
    expect(find.text('/home 0'), findsNothing);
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

    expect(find.text('/settings 0'), findsOneWidget);
    expect(find.byType(MotionTabBar), findsOneWidget);
  });

  testWidgets('keeps a tab as it was when coming back to it',
      (tester) async {
    final router = _router();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    router.go('/discussions');
    await tester.pumpAndSettle();
    await tester.tap(find.text('/discussions 0'));
    await tester.pump();
    expect(find.text('/discussions 1'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.home_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chat_bubble_outline_rounded));
    await tester.pumpAndSettle();

    // Same page, same state: it was not rebuilt from scratch.
    expect(find.text('/discussions 1'), findsOneWidget);
  });
}
