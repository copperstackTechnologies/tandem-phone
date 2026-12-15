import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../theme.dart';
import '../widgets/bento.dart';
import 'pair_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    this.scrollController,
    this.isBottomSheet = false,
  });

  final ScrollController? scrollController;
  final bool isBottomSheet;

  static void showAsBottomSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.45,
        maxChildSize: 1.0,
        expand: false,
        builder: (ctx, scrollCtrl) => SettingsScreen(scrollController: scrollCtrl, isBottomSheet: true),
      ),
    );
  }

  Future<void> _confirmUnpair(BuildContext context) async {
    final s = AppScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Unpair ${s.pairing?.pcName ?? 'PC'}?'),
        content: Text(
          s.pairings.length > 1
              ? 'This PC will be removed. Your other paired PCs and queued items will remain available.'
              : 'You will need to scan a new QR code to pair again. Items still waiting in the queue stay there.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Unpair')),
        ],
      ),
    );
    if (ok == true) {
      if (context.mounted && isBottomSheet) {
        Navigator.pop(context);
      }
      await s.unpair();
    }
  }

  void _openPair(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PairScreen()));

  Widget _handle(Bento b) => Center(
        child: Container(
          width: 40,
          height: 4,
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(color: b.tileAlt, borderRadius: BorderRadius.circular(2)),
        ),
      );

  Widget _label(Bento b, String text) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
        child: Text(text.toUpperCase(),
            style: TextStyle(color: b.muted, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 0.4)),
      );

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final b = Bento.of(context);
    final p = s.pairing;
    final muted = TextStyle(color: b.muted, fontSize: 13);

    if (p == null) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isBottomSheet) _handle(b),
              const Text('No PC paired', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
              const SizedBox(height: 14),
              FilledButton(onPressed: () => _openPair(context), child: const Text('Pair a PC')),
            ],
          ),
        ),
      );
    }

    final updateTitle = s.hasPhoneAppUpdate
        ? 'Update available: ${s.phoneAppUpdateStatus?['latestVersion']}'
        : (s.phoneAppUpdateStatus?['checkFailed'] == true
            ? 'Could not check for phone updates'
            : (s.phoneAppUpdateStatus != null ? 'Phone app is up to date' : 'Check for phone updates'));

    return SafeArea(
      child: ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          if (isBottomSheet) _handle(b),
          ScreenHeader(
            title: 'Settings',
            actions: [
              if (isBottomSheet)
                RoundIconButton(
                  icon: Icons.close_rounded,
                  tooltip: 'Close',
                  background: b.tile,
                  onPressed: () => Navigator.pop(context),
                ),
            ],
          ),
          const SizedBox(height: 14),

          // Phone app updates
          BentoTile(
            color: s.hasPhoneAppUpdate ? Bento.mint : null,
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            child: Row(
              children: [
                Icon(Icons.phone_android_rounded, color: s.hasPhoneAppUpdate ? Bento.onAccent : b.text),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(updateTitle,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: s.hasPhoneAppUpdate ? Bento.onAccent : b.text,
                          )),
                      const SizedBox(height: 2),
                      Text(
                        s.phoneAppUpdateStatus?['message'] as String? ?? 'Checks the public Tandem phone release channel.',
                        style: muted.copyWith(color: s.hasPhoneAppUpdate ? Bento.onAccent : b.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: s.hasPhoneAppUpdate ? Bento.knob : b.inverse,
                    foregroundColor: s.hasPhoneAppUpdate ? Bento.onKnob : b.onInverse,
                    minimumSize: const Size(0, 44),
                  ),
                  onPressed: () async {
                    if (s.hasPhoneAppUpdate) {
                      final res = await s.installPhoneAppUpdate();
                      if (context.mounted && res['success'] != true) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(res['message'] as String? ??
                              res['error'] as String? ??
                              'Could not start the phone app update.'),
                        ));
                      }
                    } else {
                      final res = await s.checkPhoneAppUpdates();
                      if (context.mounted && res?['checkFailed'] == true) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(res?['message'] as String? ?? 'Could not check for phone updates.'),
                        ));
                      }
                    }
                  },
                  child: Text(s.hasPhoneAppUpdate ? 'Update' : 'Check'),
                ),
              ],
            ),
          ),

          _label(b, 'Paired PC'),
          BentoTile(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(color: Bento.peri, shape: BoxShape.circle),
                      child: const Icon(Icons.desktop_windows_rounded, color: Bento.onAccent, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.pcName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          Text('${p.host}:${p.port}', style: muted),
                        ],
                      ),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: b.dangerBg,
                        foregroundColor: b.danger,
                        minimumSize: const Size(0, 40),
                      ),
                      onPressed: () => _confirmUnpair(context),
                      child: const Text('Unpair'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: b.periText),
                  onPressed: () => _openPair(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Pair another PC'),
                ),
              ],
            ),
          ),

          _label(b, 'Sending'),
          BentoTile(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Send queue in the background', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('Retries about every 15 minutes when Wi-Fi is available (Android).', style: muted),
                  value: s.settings.backgroundSend,
                  onChanged: s.setBackgroundSend,
                ),
                Divider(height: 1, indent: 16, endIndent: 16, color: b.tileAlt),
                SwitchListTile(
                  title: const Text('Return to the previous app after sharing', style: TextStyle(fontWeight: FontWeight.w700)),
                  value: s.settings.closeAfterShare,
                  onChanged: s.setCloseAfterShare,
                ),
              ],
            ),
          ),

          _label(b, 'Security'),
          BentoTile(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Certificate fingerprint (SHA-256)', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                SelectableText(
                  p.fingerprint,
                  style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: b.muted, height: 1.5),
                ),
                const SizedBox(height: 8),
                Text('Only a PC with this exact certificate can receive your files.', style: muted),
              ],
            ),
          ),

          _label(b, 'About'),
          BentoTile(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset('assets/logo.png', width: 44, height: 44, fit: BoxFit.cover),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Tandem', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                          Text('Version 1.0.0 · Mobile Companion', style: muted),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Your private, direct local network companion between your Android phone and PC. Send files, sync clipboard history, control media playback and presentation slides, and remotely manage your PC without cloud services.',
                  style: muted,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (icon, label, color) in [
                      (Icons.lock_outline_rounded, 'TLS encrypted', Bento.mint),
                      (Icons.wifi_rounded, 'Local Wi-Fi only', Bento.peri),
                    ])
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(icon, size: 14, color: Bento.onAccent),
                            const SizedBox(width: 6),
                            Text(label, style: const TextStyle(color: Bento.onAccent, fontWeight: FontWeight.w800, fontSize: 12)),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
