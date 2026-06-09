import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/bottom_nav.dart';
import 'home_screen.dart';
import 'surah_list_screen.dart';
import 'games/games_hub_screen.dart';
import 'profile_screen.dart';
import 'parent_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  NavTab _tab = NavTab.home;
  // Bumped each time the user enters the parent tab so ParentScreen rebuilds
  // from scratch — preventing the lock gate from staying open after the user
  // navigates away and comes back.
  int _parentEntries = 0;

  void _changeTab(NavTab t) {
    setState(() {
      if (t == NavTab.parent && _tab != NavTab.parent) {
        _parentEntries++;
      }
      _tab = t;
    });
  }

  @override
  Widget build(BuildContext context) {
    final body = IndexedStack(
      index: NavTab.values.indexOf(_tab),
      children: [
        HomeScreen(
          onOpenSurahList: () => _changeTab(NavTab.surah),
          onOpenGames: () => _changeTab(NavTab.games),
          onOpenProfile: () => _changeTab(NavTab.profile),
        ),
        const SurahListScreen(),
        const GamesHubScreen(),
        const ProfileScreen(),
        ParentScreen(key: ValueKey('parent-$_parentEntries')),
      ],
    );
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: body,
      bottomNavigationBar: AppBottomNav(
        active: _tab,
        onChange: _changeTab,
      ),
    );
  }
}
