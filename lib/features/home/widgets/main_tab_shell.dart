import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:motion_tab_bar/MotionTabBarController.dart';
import 'package:mysme/features/home/widgets/custom_bottom_nav.dart';

/// The three main tabs, in bottom-bar order.
const mainTabPaths = ['/home', '/discussions', '/settings'];

/// Wraps the three main pages with ONE bottom bar that stays in place.
///
/// The pages live in a StatefulShellRoute.indexedStack: each tab is built
/// once and kept alive while another tab is shown. Coming back to a tab shows
/// it exactly as it was (list, scroll position) instead of rebuilding and
/// reloading it; the WebSocket keeps its data up to date in the meantime.
class MainTabShell extends StatefulWidget {
  const MainTabShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<MainTabShell> createState() => _MainTabShellState();
}

class _MainTabShellState extends State<MainTabShell>
    with SingleTickerProviderStateMixin {
  late final MotionTabBarController _controller = MotionTabBarController(
    initialIndex: widget.navigationShell.currentIndex,
    length: mainTabPaths.length,
    vsync: this,
  );

  @override
  void didUpdateWidget(MainTabShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The tab can also change without a tap (e.g. context.go('/home') after
    // closing a chat): move the highlight to match the page shown.
    final index = widget.navigationShell.currentIndex;
    if (_controller.index != index) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.index != index) _controller.index = index;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.navigationShell;
    return Scaffold(
      body: shell,
      bottomNavigationBar: buildMotionTabBar(
        controller: _controller,
        initialIndex: shell.currentIndex,
        onTap: (tapped) {
          if (tapped != shell.currentIndex) shell.goBranch(tapped);
        },
      ),
    );
  }
}
