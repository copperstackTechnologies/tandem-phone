import 'package:flutter/material.dart';

import '../widgets/bento.dart';
import 'home_screen.dart';
import 'launcher_screen.dart';
import 'pc_files_screen.dart';
import 'remote_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Content scrolls under the floating nav bar.
      extendBody: true,
      body: IndexedStack(
        index: _tab,
        children: const [
          HomeScreen(),
          RemoteScreen(),
          LauncherScreen(),
          PcFilesScreen(),
        ],
      ),
      bottomNavigationBar: BentoNavBar(
        index: _tab,
        onSelect: (i) => setState(() => _tab = i),
        items: const [
          (icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, label: 'Home'),
          (icon: Icons.desktop_windows_outlined, selectedIcon: Icons.desktop_windows_rounded, label: 'Remote'),
          (icon: Icons.bolt_outlined, selectedIcon: Icons.bolt_rounded, label: 'Apps'),
          (icon: Icons.folder_outlined, selectedIcon: Icons.folder_rounded, label: 'PC files'),
        ],
      ),
    );
  }
}
