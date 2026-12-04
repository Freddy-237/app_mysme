import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:motion_tab_bar/MotionTabBarController.dart';
import 'package:mysme/features/home/widgets/custom_bottom_nav.dart';

/// The three main tabs, in bottom-bar order.
const mainTabPaths = ['/home', '/discussions', '/settings'];

/// Wraps the three main pages with ONE bottom bar that stays in place.
///
/// Before, each page built its own bar and switching tabs pushed a whole new
/// page: the screen slid sideways and the bar was redrawn from scratch. Now
/// only the content above the bar changes, instantly, and the bar just moves
/// its highlight to the new tab.
class MainTabShell extends StatefulWidget {
  const MainTabShell({super.key, required this.child});

  final Widget child;

  @override
  State<MainTabShell> createState() => _MainTabShellState();
}

class _MainTabShellState extends State<MainTabShell>
    with SingleTickerProviderStateMixin {
  MotionTabBarController? _controller;

  int _indexFor(BuildContext context) {
    final path = GoRouterState.of(context).matchedLocation;
    final index = mainTabPaths.indexWhere(path.startsWith);
    return index < 0 ? 0 : index;
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final index = _indexFor(context);
    final controller = _controller ??= MotionTabBarController(
      initialIndex: index,
      length: mainTabPaths.length,
      vsync: this,
    );
    // The tab can also change without a tap (e.g. context.go('/home') after
    // closing a chat): move the highlight to match the page shown.
    if (controller.index != index) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && controller.index != index) controller.index = index;
      });
    }

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: buildMotionTabBar(
        controller: controller,
        initialIndex: index,
        onTap: (tapped) {
          if (tapped != _indexFor(context)) {
            context.go(mainTabPaths[tapped]);
          }
        },
      ),
    );
  }
}
