import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mysme/core/providers/providers.dart';
import 'package:mysme/core/theme/app_colors.dart';
import 'package:mysme/features/home/widgets/link_card.dart';
import 'package:mysme/features/home/widgets/share_card.dart';
import 'package:mysme/features/home/widgets/share_with.dart';
import 'package:mysme/shared/widgets/seed_avatar.dart';

part 'home_screen_sections.dart';

/// Home screen with gradient header, share/link cards & animated bottom nav.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          _buildHeader(),
          _buildContent(),
        ],
      ),
    );
  }
}
