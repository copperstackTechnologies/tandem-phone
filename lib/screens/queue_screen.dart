import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../app_state.dart';
import '../theme.dart';
import '../util.dart';
import '../widgets/bento.dart';
import 'home_screen.dart';

class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final b = Bento.of(context);
    final waiting = s.waiting;
    final today = s.sent.where((i) => isSameDay(i.sentAt!, DateTime.now())).toList();
    final muted = TextStyle(color: b.muted);

    final (String note, Color? bannerColor) = waiting.isEmpty
        ? ('Nothing is waiting to be sent.', null)
        : s.conn == Conn.unreachable
            ? ('PC not reachable. These send on their own when it is back.', Bento.butter)
            : s.conn == Conn.revoked
                ? ('This PC no longer accepts this phone. Pair again to send these.', Bento.rose)
                : ('Sending to your PC…', Bento.peri);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: RoundIconButton(
                icon: Icons.arrow_back_rounded,
                tooltip: 'Back',
                background: b.tile,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            const SizedBox(height: 12),
            ScreenHeader(title: 'Queue', eyebrow: '${waiting.length} waiting · ${today.length} sent today'),
            const SizedBox(height: 16),
            if (bannerColor == null)
              Text(note, style: muted)
            else
              BentoTile(
                color: bannerColor,
                padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(note, style: const TextStyle(color: Bento.onAccent, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Bento.knob,
                        foregroundColor: Bento.onKnob,
                        minimumSize: const Size(0, 44),
                      ),
                      onPressed: s.retryAll,
                      child: const Text('Retry now'),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            for (final i in waiting)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: BentoTile(
                  padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                  child: i.error?.startsWith('DUPLICATE:') == true
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ItemTile(item: i, trailing: const SizedBox.shrink()),
                            Text('Already on the PC', style: TextStyle(color: b.butterText, fontWeight: FontWeight.w700, fontSize: 12)),
                            const SizedBox(height: 8),
                            DuplicateButtons(onChoose: (action) => s.resolveDuplicate(i.id!, action)),
                            const SizedBox(height: 6),
                          ],
                        )
                      : ItemTile(
                          item: i,
                          trailing: i.resumeError != null
                              ? FilledButton(
                                  style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                                  onPressed: () => s.resumeTransfer(i.id!),
                                  child: const Text('Resume'),
                                )
                              : RoundIconButton(
                                  icon: Icons.close_rounded,
                                  tooltip: 'Remove ${i.name}',
                                  onPressed: () => s.removeItem(i.id!),
                                ),
                        ),
                ),
              ),
            const SizedBox(height: 14),
            const SectionTitle('Sent today'),
            const SizedBox(height: 6),
            if (today.isEmpty) Text('Nothing sent today.', style: muted) else for (final i in today) ItemTile(item: i),
          ],
        ),
      ),
    );
  }
}
