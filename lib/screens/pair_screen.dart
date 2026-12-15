import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../app_scope.dart';
import '../models.dart';
import '../pc_client.dart';
import '../theme.dart';
import '../widgets/bento.dart';

/// Scans the QR code shown by the desktop app and pairs with that PC.
class PairScreen extends StatefulWidget {
  const PairScreen({super.key});

  @override
  State<PairScreen> createState() => _PairScreenState();
}

class _PairScreenState extends State<PairScreen> {
  final _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    detectionTimeoutMs: 800,
    formats: const [BarcodeFormat.qrCode],
  );
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_busy) return;
    final raw = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
    if (raw == null) return;
    final q = QrPayload.tryParse(raw);
    if (q == null) {
      setState(() => _error = 'That is not a Tandem pairing code.');
      return;
    }
    final state = AppScope.of(context);
    final nav = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await state.pairWith(q);
      if (mounted && nav.canPop()) nav.pop();
    } on PcException catch (e) {
      if (mounted) {
        setState(() => _error = e.kind == PcFailure.unreachable
            ? 'Could not reach your PC at ${q.host}:${q.port}. Make sure both are on the same Wi-Fi and Tandem is running on the PC.'
            : e.message);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = Bento.of(context);
    final t = Theme.of(context).textTheme;
    final canPop = Navigator.of(context).canPop();
    const steps = [
      (n: '1', text: 'Same Wi-Fi on both', color: Bento.peri),
      (n: '2', text: 'Open Tandem on PC', color: Bento.mint),
      (n: '3', text: 'Scan its QR code', color: Bento.butter),
    ];

    return Scaffold(
      appBar: canPop ? AppBar() : null,
      body: SafeArea(
        top: !canPop,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset('assets/logo.png', width: 28, height: 28),
                ),
                const SizedBox(width: 8),
                const Text('Tandem', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
              ],
            ),
            const SizedBox(height: 18),
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'Scan to\n'),
                  TextSpan(text: 'pair.', // A deeper coral on the light ground keeps the large text readable.
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.light ? const Color(0xFFD9481C) : Bento.coral,
                    ),
                  ),
                ],
              ),
              style: t.headlineLarge?.copyWith(fontSize: 48, height: 1, letterSpacing: -2),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 330,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(40),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const ColoredBox(color: Color(0xFF16161C)),
                    MobileScanner(
                      controller: _controller,
                      onDetect: _onDetect,
                      errorBuilder: (context, error) => const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Tandem needs camera access to scan the code. Allow it in your phone settings, then come back.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFFF2F2F5)),
                          ),
                        ),
                      ),
                    ),
                    IgnorePointer(
                      child: Center(
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(36),
                            border: Border.all(color: Bento.coral, width: 3),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 16,
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(color: b.tileAlt, borderRadius: BorderRadius.circular(22)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            StatusDot(_busy ? Bento.butter : Bento.mint),
                            const SizedBox(width: 8),
                            Text(
                              _busy ? 'Pairing…' : 'Looking for a Tandem code…',
                              style: TextStyle(color: b.text, fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_busy) const ColoredBox(color: Colors.black38, child: Center(child: CircularProgressIndicator())),
                  ],
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              BentoTile(
                color: b.dangerBg,
                child: Text(
                  _error!,
                  style: TextStyle(color: b.danger, fontWeight: FontWeight.w600),
                  semanticsLabel: 'Error: $_error',
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                for (final (i, step) in steps.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: BentoTile(
                      color: step.color,
                      radius: 24,
                      height: 104,
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(step.n, style: const TextStyle(color: Bento.onAccent, fontWeight: FontWeight.w800, fontSize: 22)),
                          Text(
                            step.text,
                            style: const TextStyle(color: Bento.onAccent, fontWeight: FontWeight.w700, fontSize: 12, height: 1.3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outline_rounded, size: 16, color: b.muted),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Direct and encrypted · no cloud, no account',
                    style: TextStyle(color: b.muted, fontSize: 13),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
