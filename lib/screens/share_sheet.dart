import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../app_scope.dart';
import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../util.dart';

/// The "Save to PC" sheet shown when another app shares something to Tandem.
class ShareSheetScreen extends StatefulWidget {
  const ShareSheetScreen({super.key, required this.media});
  final List<SharedMediaFile> media;

  @override
  State<ShareSheetScreen> createState() => _ShareSheetScreenState();
}

class _ShareSheetScreenState extends State<ShareSheetScreen> {
  List<int> _ids = const [];
  int _skipped = 0;
  bool _started = false;
  bool _ready = false;
  Timer? _closeTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _start(AppScope.of(context));
    }
  }

  @override
  void dispose() {
    _closeTimer?.cancel();
    super.dispose();
  }

  Future<void> _start(AppState s) async {
    final r = await s.enqueueShared(widget.media);
    if (!mounted) return;
    setState(() {
      _ids = r.ids;
      _skipped = r.skipped;
      _ready = true;
    });
    await s.sync();
    if (!mounted) return;
    final mine = s.items.where((i) => _ids.contains(i.id)).toList();
    if (mine.isNotEmpty && mine.every((i) => i.status == ItemStatus.sent) && s.settings.closeAfterShare) {
      _closeTimer = Timer(const Duration(milliseconds: 900), _finish);
    }
  }

  void _finish() {
    if (!mounted) return;
    if (AppScope.of(context).settings.closeAfterShare) {
      SystemNavigator.pop(); // back to the app that shared
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _cancel(AppState s, List<QueueItem> mine) async {
    _closeTimer?.cancel();
    for (final i in mine.where((i) => i.status != ItemStatus.sent)) {
      await s.removeItem(i.id!);
    }
    _finish();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final mine = s.items.where((i) => _ids.contains(i.id)).toList();
    final allSent = mine.isNotEmpty && mine.every((i) => i.status == ItemStatus.sent);
    final anyFailed = mine.any((i) => i.status == ItemStatus.failed);
    final pc = s.pairing?.pcName;

    String message;
    var deferred = false;
    if (!_ready) {
      message = 'Preparing…';
    } else if (mine.isEmpty) {
      message = 'Nothing could be read from what was shared.';
      deferred = true;
    } else if (s.pairing == null) {
      message = 'Not paired yet. Saved to the queue; it will send once you pair with your PC.';
      deferred = true;
    } else if (allSent) {
      message = 'Saved to $pc';
    } else if (anyFailed) {
      message = 'Could not send: ${mine.firstWhere((i) => i.status == ItemStatus.failed).error ?? 'unknown error'}';
      deferred = true;
    } else if (s.conn == Conn.unreachable) {
      message = 'PC not reachable. Saved to the queue; it will send when your PC is back.';
      deferred = true;
    } else if (s.conn == Conn.revoked) {
      message = 'This PC no longer accepts this phone. Pair again to send.';
      deferred = true;
    } else {
      final avg = mine.isEmpty
          ? 0.0
          : mine.map((i) => i.status == ItemStatus.sent ? 1.0 : (s.progress[i.id] ?? 0.0)).reduce((a, b) => a + b) / mine.length;
      message = 'Sending to $pc · ${(avg * 100).round()}%';
    }
    if (_skipped > 0) message += '\n$_skipped item${_skipped == 1 ? '' : 's'} could not be read.';

    final progress = allSent
        ? 1.0
        : (_ready && !deferred && mine.isNotEmpty
            ? mine.map((i) => i.status == ItemStatus.sent ? 1.0 : (s.progress[i.id] ?? 0.0)).reduce((a, b) => a + b) / mine.length
            : null);

    final b = Bento.of(context);
    final t = Theme.of(context).textTheme;
    final pct = progress == null ? null : (progress * 100).round();
    final colors = [Bento.peri, Bento.mint, Bento.butter];

    return Material(
      type: MaterialType.transparency,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.all(8),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(color: b.bg, borderRadius: BorderRadius.circular(40)),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: b.tileAlt, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    SizedBox(
                      width: 112,
                      height: 112,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: deferred ? 0.0 : progress,
                            strokeWidth: 12,
                            strokeCap: StrokeCap.round,
                            backgroundColor: b.tileAlt,
                            color: allSent ? Bento.mint : Bento.coral,
                          ),
                          Center(
                            child: allSent
                                ? Icon(Icons.check_rounded, size: 40, color: b.mintText)
                                : Text(
                                    deferred ? '—' : (pct == null ? '…' : '$pct%'),
                                    style: t.headlineSmall?.copyWith(fontSize: 26),
                                  ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            allSent ? 'Saved to\n${pc ?? 'your PC'}' : 'Send to\n${pc ?? 'your PC'}',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: t.headlineSmall?.copyWith(fontSize: 24, height: 1.1),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${mine.length} item${mine.length == 1 ? '' : 's'} · ${fmtSize(mine.fold<int>(0, (sum, i) => sum + (i.size ?? 0)))}',
                            style: TextStyle(color: b.muted, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                for (final (n, i) in mine.take(3).indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(color: colors[n % 3], borderRadius: BorderRadius.circular(12)),
                          child: Icon(
                            i.kind == ItemKind.link ? Icons.link_rounded : Icons.insert_drive_file_outlined,
                            size: 18,
                            color: Bento.onAccent,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(i.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                        Text(fmtSize(i.size), style: TextStyle(color: b.muted, fontSize: 12)),
                      ],
                    ),
                  ),
                if (mine.length > 3) Text('+ ${mine.length - 3} more', style: TextStyle(color: b.muted, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(message, style: TextStyle(color: b.muted)),
                const SizedBox(height: 18),
                Row(
                  children: [
                    if (!allSent && _ready)
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
                          onPressed: () => _cancel(s, mine),
                          child: Text(deferred ? 'Discard' : 'Cancel'),
                        ),
                      ),
                    if (!allSent && _ready && (allSent || deferred)) const SizedBox(width: 10),
                    if (allSent || deferred)
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
                          onPressed: _finish,
                          child: Text(allSent ? 'Done' : 'OK'),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
