import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets/bento.dart';
import 'queue_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _pickFiles(BuildContext context, AppState s) async {
    final files = await FilePicker.pickFiles();
    if (files.isEmpty) return;
    if (!context.mounted) return;
    final options = await _transferOptions(context, s);
    if (options == null) return;
    await s.addPicked(files, targetFingerprints: options.targets, temporary: options.temporary);
  }

  Future<void> _pickFolder(BuildContext context, AppState s) async {
    final folder = await FilePicker.getDirectoryPath();
    if (folder == null) return;
    if (!context.mounted) return;
    final options = await _transferOptions(context, s);
    if (options == null) return;
    await s.addFolder(folder, targetFingerprints: options.targets, temporary: options.temporary);
  }

  Future<({List<String> targets, bool temporary})?> _transferOptions(BuildContext context, AppState s) {
    if (s.pairings.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pair a PC in Settings before sending files.')));
      return Future.value(null);
    }
    final selected = <String>{s.pairing?.fingerprint ?? s.pairings.first.fingerprint};
    var temporary = false;
    return showDialog<({List<String> targets, bool temporary})>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final b = Bento.of(dialogContext);
          return AlertDialog(
            title: const Text('Send to'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final pc in s.pairings)
                        PillChip(
                          label: pc.pcName,
                          icon: selected.contains(pc.fingerprint) ? Icons.check_rounded : null,
                          selected: selected.contains(pc.fingerprint),
                          onTap: () => setDialogState(() {
                            if (!selected.remove(pc.fingerprint)) selected.add(pc.fingerprint);
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  BentoTile(
                    padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Review copy', style: TextStyle(fontWeight: FontWeight.w800)),
                              Text('Into the PC’s temporary Review folder', style: TextStyle(color: b.muted, fontSize: 12)),
                            ],
                          ),
                        ),
                        Switch(value: temporary, onChanged: (v) => setDialogState(() => temporary = v)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
              FilledButton(
                onPressed: selected.isEmpty
                    ? null
                    : () => Navigator.pop(dialogContext, (targets: selected.toList(), temporary: temporary)),
                child: const Text('Send'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openQueue(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const QueueScreen()));

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final b = Bento.of(context);
    final t = Theme.of(context).textTheme;
    final recent = s.sent.take(10).toList();
    final waiting = s.waiting.length;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, kNavClearance),
        children: [
          Row(
            children: [
              Expanded(child: Align(alignment: Alignment.centerLeft, child: _PcChip(state: s))),
              RoundIconButton(
                icon: Icons.tune_rounded,
                tooltip: 'Settings',
                background: b.tile,
                onPressed: () => SettingsScreen.showAsBottomSheet(context),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _Headline(state: s),
          if (s.hasUpdate) ...[
            const SizedBox(height: 14),
            BentoTile(
              color: Bento.mint,
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              onTap: () => SettingsScreen.showAsBottomSheet(context),
              child: Row(
                children: [
                  const Icon(Icons.system_update_alt_rounded, color: Bento.onAccent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Update available: ${s.updateStatus?['latestCommit'] ?? 'latest'}',
                      style: const TextStyle(color: Bento.onAccent, fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                  ),
                  const Text('View', style: TextStyle(color: Bento.onAccent, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),

          // Bento grid: tall Send tile beside Folder and Queue.
          SizedBox(
            height: 230,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: BentoTile(
                    color: Bento.coral,
                    radius: 32,
                    padding: const EdgeInsets.all(18),
                    onTap: () => _pickFiles(context, s),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: const BoxDecoration(color: Bento.knob, shape: BoxShape.circle),
                          child: const Icon(Icons.add_rounded, color: Bento.coral, size: 28),
                        ),
                        Text(
                          'Send\nfiles',
                          style: t.headlineSmall?.copyWith(color: Bento.onAccent, fontSize: 28, height: 1.05),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: BentoTile(
                          color: Bento.peri,
                          onTap: () => _pickFolder(context, s),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(Icons.folder_rounded, color: Bento.onAccent),
                              Text('Folder', style: TextStyle(color: Bento.onAccent, fontWeight: FontWeight.w800, fontSize: 16)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: BentoTile(
                          color: Bento.butter,
                          onTap: () => _openQueue(context),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '$waiting',
                                style: const TextStyle(color: Bento.onAccent, fontWeight: FontWeight.w800, fontSize: 30, height: 1),
                              ),
                              Text(
                                waiting == 0 ? 'queue is clear' : 'waiting in queue',
                                style: const TextStyle(color: Bento.onAccent, fontWeight: FontWeight.w700, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (s.receivedFromPc.isNotEmpty || s.waitingFromPc.isNotEmpty) ...[
            const SizedBox(height: 10),
            BentoTile(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FROM ${(s.pairing?.pcName ?? 'your PC').toUpperCase()}',
                    style: TextStyle(color: b.mintText, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 0.4),
                  ),
                  for (final file in s.receivedFromPc)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(color: b.tileAlt, shape: BoxShape.circle),
                            child: Icon(Icons.download_done_rounded, color: b.mintText),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              file.uri.pathSegments.last,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: b.inverse,
                              foregroundColor: b.onInverse,
                              minimumSize: const Size(64, 40),
                            ),
                            onPressed: () async {
                              try {
                                await s.openReceivedFile(file);
                              } catch (error) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
                              }
                            },
                            child: const Text('Open'),
                          ),
                        ],
                      ),
                    ),
                  for (final item in s.waitingFromPc)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: _DuplicateChoice(
                        message: '“${item['name']}” is already on this phone',
                        onChoose: (action) => s.resolvePcInboxDuplicate(item['id'] as String, action),
                      ),
                    ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 22),
          SectionTitle(
            'Recent',
            trailing: TextButton(
              onPressed: () => _openQueue(context),
              style: TextButton.styleFrom(foregroundColor: b.periText),
              child: const Text('See all'),
            ),
          ),
          const SizedBox(height: 4),
          if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Nothing sent yet. Tap Send files, or share something from any app and choose Tandem.',
                style: t.bodyMedium?.copyWith(color: b.muted),
              ),
            )
          else
            for (final i in recent) ItemTile(item: i),
        ],
      ),
    );
  }
}

/// The PC selector chip at the top of Home.
class _PcChip extends StatelessWidget {
  const _PcChip({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final b = Bento.of(context);
    final p = state.pairing;
    final dot = switch (state.conn) {
      Conn.connected => Bento.mint,
      Conn.unreachable => Bento.butter,
      Conn.revoked => b.danger,
      _ => b.muted,
    };
    final chip = Container(
      height: 44,
      padding: const EdgeInsets.fromLTRB(7, 0, 12, 0),
      decoration: BoxDecoration(color: b.tile, borderRadius: BorderRadius.circular(22), boxShadow: b.shadows),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            child: const Icon(Icons.desktop_windows_rounded, size: 16, color: Bento.onAccent),
          ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: Text(
              p?.pcName ?? 'No PC paired',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            ),
          ),
          if (state.pairings.length > 1) ...[
            const SizedBox(width: 2),
            const Icon(Icons.expand_more_rounded, size: 20),
          ],
        ],
      ),
    );

    if (state.pairings.length <= 1) return chip;
    return PopupMenuButton<Pairing>(
      tooltip: 'Select paired PC',
      onSelected: state.selectPairing,
      itemBuilder: (context) => [
        for (final pairing in state.pairings)
          PopupMenuItem<Pairing>(
            value: pairing,
            child: Row(
              children: [
                Icon(
                  pairing.fingerprint == p?.fingerprint ? Icons.radio_button_checked : Icons.desktop_windows_outlined,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Text(pairing.pcName),
              ],
            ),
          ),
      ],
      child: chip,
    );
  }
}

/// The big connection headline; tapping it re-checks the connection.
class _Headline extends StatelessWidget {
  const _Headline({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final b = Bento.of(context);
    final t = Theme.of(context).textTheme;
    final p = state.pairing;
    final (String title, String sub, Color dot) = p == null
        ? ('No PC\npaired yet', 'Open Settings to pair a PC.', b.muted)
        : switch (state.conn) {
            Conn.connected => ('Linked and\nready to send', '${p.host}:${p.port} · encrypted', Bento.mint),
            Conn.checking || Conn.unknown => ('Looking for\nyour PC…', 'Checking ${p.pcName}', b.muted),
            Conn.unreachable => (
                'Can’t reach\n${p.pcName}',
                'Same Wi-Fi? Is Tandem running on the PC? Tap to retry.',
                Bento.butter,
              ),
            Conn.revoked => ('This PC\nremoved you', 'Pair again from Settings.', b.danger),
          };
    return Semantics(
      button: p != null,
      label: '${title.replaceAll('\n', ' ')}. $sub',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: p == null ? null : state.checkConnection,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: t.headlineLarge?.copyWith(fontSize: 38, height: 1.05)),
            const SizedBox(height: 10),
            Row(
              children: [
                StatusDot(dot),
                const SizedBox(width: 8),
                Expanded(child: Text(sub, style: t.bodyMedium?.copyWith(color: b.muted, fontWeight: FontWeight.w600))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Replace / Keep both / Skip, for a file that already exists at the destination.
class _DuplicateChoice extends StatelessWidget {
  const _DuplicateChoice({required this.message, required this.onChoose});
  final String message;
  final ValueChanged<String> onChoose;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        DuplicateButtons(onChoose: onChoose),
      ],
    );
  }
}

/// Three pill buttons shared by Home and Queue.
class DuplicateButtons extends StatelessWidget {
  const DuplicateButtons({super.key, required this.onChoose});
  final ValueChanged<String> onChoose;

  @override
  Widget build(BuildContext context) {
    final b = Bento.of(context);
    final small = const Size(0, 40);
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(backgroundColor: b.tileAlt, minimumSize: small),
            onPressed: () => onChoose('replace'),
            child: const Text('Replace'),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: FilledButton(
            style: FilledButton.styleFrom(minimumSize: small),
            onPressed: () => onChoose('rename'),
            child: const Text('Keep both'),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: TextButton(
            style: TextButton.styleFrom(foregroundColor: b.muted, minimumSize: small),
            onPressed: () => onChoose('skip'),
            child: const Text('Skip'),
          ),
        ),
      ],
    );
  }
}

/// One row in a list of items (shared by Home and Queue).
class ItemTile extends StatelessWidget {
  const ItemTile({super.key, required this.item, this.trailing});
  final QueueItem item;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final b = Bento.of(context);
    final s = AppScope.of(context);
    final isLink = item.kind == ItemKind.link;
    final meta = [
      if (isLink) Uri.tryParse(item.url ?? '')?.host ?? 'Link' else fmtSize(item.size),
      fmtTime(item.sentAt ?? item.createdAt),
    ].where((x) => x.isNotEmpty).join(' · ');

    final (String label, Color color) = switch (item.status) {
      ItemStatus.sent => ('Saved', b.mintText),
      ItemStatus.queued => ('Waiting', b.butterText),
      ItemStatus.failed => ('Failed', b.danger),
      ItemStatus.sending => ('${((s.progress[item.id] ?? 0) * 100).round()}%', b.periText),
    };
    final tint = isLink ? Bento.mint : (item.status == ItemStatus.failed ? Bento.rose : Bento.peri);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(14)),
            child: Icon(isLink ? Icons.link_rounded : Icons.insert_drive_file_outlined, color: Bento.onAccent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(
                  item.status == ItemStatus.failed && item.error != null ? '$meta · ${item.error}' : meta,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: b.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing ?? Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)),
        ],
      ),
    );
  }
}
