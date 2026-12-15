import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_scope.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/bento.dart';

class LauncherScreen extends StatefulWidget {
  const LauncherScreen({super.key});

  @override
  State<LauncherScreen> createState() => _LauncherScreenState();
}

class _LauncherScreenState extends State<LauncherScreen> {
  List<LauncherItem> _launchers = [];
  List<MacroItem> _macros = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final state = AppScope.of(context);
      final res = await state.getLaunchers();
      if (mounted) {
        setState(() {
          _launchers = res.launchers;
          _macros = res.macros;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load launchers: $e';
          _loading = false;
        });
      }
    }
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      duration: const Duration(seconds: 2),
      behavior: SnackBarBehavior.floating,
    ));
  }

  Future<void> _runLauncher(LauncherItem item) async {
    HapticFeedback.lightImpact();
    final state = AppScope.of(context);
    try {
      final ok = await state.runLauncher(item.id);
      _toast(ok ? 'Launched "${item.name}" on PC' : 'Failed to launch');
    } catch (e) {
      _toast('Error launching: $e');
    }
  }

  Future<void> _runMacro(MacroItem macro) async {
    HapticFeedback.mediumImpact();
    final state = AppScope.of(context);
    try {
      final ok = await state.runMacro(macro.id);
      _toast(ok ? 'Triggered macro "${macro.name}"' : 'Failed to trigger macro');
    } catch (e) {
      _toast('Error: $e');
    }
  }

  IconData _iconFor(String icon, String type) {
    switch (icon.toLowerCase()) {
      case 'chrome':
      case 'browser':
      case 'web':
        return Icons.language;
      case 'code':
      case 'dev':
        return Icons.code;
      case 'work':
        return Icons.work_outline;
      case 'media':
      case 'music':
        return Icons.music_note;
      case 'terminal':
        return Icons.terminal;
      case 'folder':
        return Icons.folder;
      default:
        return type == 'folder' ? Icons.folder : Icons.apps;
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = Bento.of(context);
    final pc = AppScope.of(context).pairing?.pcName;
    const macroColors = [Bento.peri, Bento.mint, Bento.butter];
    const appColors = [Bento.peri, null, Bento.mint, null, null, Bento.butter, null, null];

    Widget macroTile(MacroItem m, Color color, {bool wide = false}) => BentoTile(
          color: color,
          radius: wide ? 32 : 28,
          height: wide ? 110 : 96,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          onTap: () => _runMacro(m),
          tooltip: m.items.isEmpty ? m.name : m.items.join(', '),
          child: wide
              ? Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(color: Bento.knob, shape: BoxShape.circle),
                      child: Icon(_iconFor(m.icon, 'macro'), color: color),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Bento.onAccent, fontWeight: FontWeight.w800, fontSize: 22)),
                          if (m.items.isNotEmpty)
                            Text(m.items.join(', '), maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Bento.onAccent, fontWeight: FontWeight.w700, fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(_iconFor(m.icon, 'macro'), color: Bento.onAccent),
                    Text(m.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Bento.onAccent, fontWeight: FontWeight.w800, fontSize: 15)),
                  ],
                ),
        );

    final rest = _macros.skip(1).toList();

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, kNavClearance),
          children: [
            ScreenHeader(
              eyebrow: pc == null ? 'Launch on your PC' : 'Launch on $pc',
              title: 'Apps',
              actions: [
                RoundIconButton(icon: Icons.refresh_rounded, tooltip: 'Refresh', background: b.tile, onPressed: _load),
              ],
            ),
            const SizedBox(height: 16),
            if (_loading)
              const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
            else ...[
              if (_error != null) ...[
                BentoTile(
                  color: b.dangerBg,
                  child: Text(_error!, style: TextStyle(color: b.danger, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 12),
              ],
              if (_macros.isNotEmpty) ...[
                macroTile(_macros.first, Bento.coral, wide: true),
                const SizedBox(height: 10),
                for (var i = 0; i < rest.length; i += 2) ...[
                  Row(
                    children: [
                      Expanded(child: macroTile(rest[i], macroColors[i % 3])),
                      const SizedBox(width: 10),
                      Expanded(
                        child: i + 1 < rest.length ? macroTile(rest[i + 1], macroColors[(i + 1) % 3]) : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 10),
              ],
              SectionTitle(
                'All apps',
                trailing: Text('${_launchers.length} approved', style: TextStyle(color: b.muted, fontSize: 13)),
              ),
              const SizedBox(height: 12),
              if (_launchers.isEmpty)
                BentoTile(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(Icons.apps_outage_outlined, size: 44, color: b.muted),
                      const SizedBox(height: 12),
                      const Text('No approved apps or files yet.', style: TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(
                        'On your PC, open Tandem Settings to add apps or folders your phone can launch.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: b.muted, fontSize: 13),
                      ),
                    ],
                  ),
                )
              else
                GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.78,
                  children: [
                    for (final (i, l) in _launchers.indexed)
                      Tooltip(
                        message: l.path,
                        child: Semantics(
                          button: true,
                          label: 'Launch ${l.name}',
                          excludeSemantics: true,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(22),
                            onTap: () => _runLauncher(l),
                            child: Column(
                              children: [
                                Container(
                                  width: 62,
                                  height: 62,
                                  decoration: BoxDecoration(
                                    color: appColors[i % appColors.length] ?? b.tile,
                                    borderRadius: BorderRadius.circular(22),
                                    boxShadow: appColors[i % appColors.length] == null ? b.shadows : const [],
                                  ),
                                  child: Icon(
                                    _iconFor(l.icon, l.type),
                                    color: appColors[i % appColors.length] == null ? b.text : Bento.onAccent,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(l.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}
