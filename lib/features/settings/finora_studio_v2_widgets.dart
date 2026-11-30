import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/services/finora_sound_service.dart';
import '../../state/theme_studio_controller.dart';

/// Interactive 3D Mascot & Live Studio Preview Banner (120Hz lightweight tilt).
class FinoraStudioLivePreviewBanner extends StatefulWidget {
  final ThemeStudioController studio;
  final bool isDark;

  const FinoraStudioLivePreviewBanner({
    super.key,
    required this.studio,
    required this.isDark,
  });

  @override
  State<FinoraStudioLivePreviewBanner> createState() =>
      _FinoraStudioLivePreviewBannerState();
}

class _FinoraStudioLivePreviewBannerState
    extends State<FinoraStudioLivePreviewBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tiltCtrl;
  bool _happyPose = false;

  @override
  void initState() {
    super.initState();
    _tiltCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void dispose() {
    _tiltCtrl.dispose();
    super.dispose();
  }

  void _onTapMascot() {
    setState(() => _happyPose = !_happyPose);
    _tiltCtrl.forward(from: 0);
    unawaited(FinoraSoundService.instance.playPreview('coin_refund'));
  }

  @override
  Widget build(BuildContext context) {
    final primary = widget.studio.resolvedPrimary;
    final secondary = widget.studio.resolvedSecondary;
    final isDark = widget.isDark;

    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [
                    const Color(0xFF0A1F1C),
                    primary.withValues(alpha: 0.24),
                    const Color(0xFF0B1C2C),
                  ]
                : [
                    const Color(0xFFECFDF5),
                    primary.withValues(alpha: 0.12),
                    const Color(0xFFF0F9FF),
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: primary.withValues(alpha: isDark ? 0.42 : 0.28),
            width: 1.1,
          ),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: _onTapMascot,
              child: AnimatedBuilder(
                animation: _tiltCtrl,
                builder: (_, child) {
                  final v = _tiltCtrl.value;
                  final angleY = math.sin(v * math.pi * 2) * 0.24 * (1 - v * 0.4);
                  final scale = 1.0 + math.sin(v * math.pi) * 0.08;
                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.0018)
                      ..rotateY(angleY)
                      ..scale(scale, scale, 1.0),
                    child: child,
                  );
                },
                child: Container(
                  width: 78,
                  height: 78,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        primary.withValues(alpha: isDark ? 0.36 : 0.24),
                        secondary.withValues(alpha: isDark ? 0.12 : 0.08),
                      ],
                    ),
                    border: Border.all(
                      color: primary.withValues(alpha: 0.45),
                      width: 1.3,
                    ),
                  ),
                  child: Image.asset(
                    _happyPose
                        ? 'assets/mascot/mascot_happy.png'
                        : 'assets/mascot/mascot_hero.png',
                    fit: BoxFit.contain,
                    cacheWidth: 220,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'FINORA STUDIO 2.0',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0284C7)
                              .withValues(alpha: isDark ? 0.25 : 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '120Hz · 3D',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? const Color(0xFF7DD3FC)
                                : const Color(0xFF0369A1),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Linh thú 3D & Bảng màu tinh gọn',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Chạm vào bé mèo 3D để thử tương tác & âm thanh xu FINORA',
                    style: TextStyle(
                      fontSize: 11.2,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? const Color(0xFFCBD5E1)
                          : const Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 120Hz Display Engine + Distinct FINORA Notification & In-App Sound Studio.
class FinoraPerformanceAndSoundCard extends StatefulWidget {
  final ThemeStudioController studio;
  final bool isDark;
  final Color cardBg;
  final Color borderColor;
  final Color primaryTextColor;
  final Color secondaryTextColor;

  const FinoraPerformanceAndSoundCard({
    super.key,
    required this.studio,
    required this.isDark,
    required this.cardBg,
    required this.borderColor,
    required this.primaryTextColor,
    required this.secondaryTextColor,
  });

  @override
  State<FinoraPerformanceAndSoundCard> createState() =>
      _FinoraPerformanceAndSoundCardState();
}

class _FinoraPerformanceAndSoundCardState
    extends State<FinoraPerformanceAndSoundCard> {
  static const _displayChannel = MethodChannel('com.finora.display/refresh_rate');
  static const _prefRefreshMode = 'finora_display_refresh_mode_v1';

  String _refreshMode = '120'; // '120' | 'auto' | '60'
  double? _activeHz;
  bool _soundEnabled = FinoraSoundService.instance.soundEnabled;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    await FinoraSoundService.instance.init();
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedMode = prefs.getString(_prefRefreshMode) ?? '120';
      double? hz;
      try {
        final res = await _displayChannel.invokeMethod('getRefreshRate');
        if (res is num) hz = res.toDouble();
      } catch (_) {}
      if (mounted) {
        setState(() {
          _refreshMode = savedMode;
          _activeHz = hz;
          _soundEnabled = FinoraSoundService.instance.soundEnabled;
        });
      }
    } catch (_) {}
  }

  Future<void> _selectRefreshMode(String mode) async {
    HapticFeedback.selectionClick();
    setState(() => _refreshMode = mode);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefRefreshMode, mode);
      final applied =
          await _displayChannel.invokeMethod('setRefreshMode', {'mode': mode});
      if (applied is num && mounted) {
        setState(() => _activeHz = applied.toDouble());
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.studio.resolvedPrimary;
    final isDark = widget.isDark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: widget.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: widget.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.speed_rounded, size: 18, color: accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Hiệu năng 120Hz & Âm thanh riêng FINORA',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: widget.primaryTextColor,
                  ),
                ),
              ),
              if (_activeHz != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: isDark ? 0.22 : 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${_activeHz!.round()} Hz',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final opt in const [
                ('120', '120Hz Mượt'),
                ('auto', 'Tự động'),
                ('60', '60Hz Tiết kiệm'),
              ])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: InkWell(
                      onTap: () => _selectRefreshMode(opt.$1),
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: _refreshMode == opt.$1
                              ? accent
                              : (isDark
                                  ? const Color(0xFF1E293B)
                                  : const Color(0xFFF1F5F9)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          opt.$2,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: _refreshMode == opt.$1
                                ? Colors.white
                                : widget.secondaryTextColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const Divider(height: 18),
          Material(
            color: Colors.transparent,
            child: SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                'Âm thanh giao dịch & thông báo FINORA',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: widget.primaryTextColor,
                ),
              ),
              subtitle: Text(
                'Nhạc chuông biến động ngân hàng riêng & âm xu khi lưu / hoàn tiền',
                style: TextStyle(
                  fontSize: 11,
                  color: widget.secondaryTextColor,
                ),
              ),
              value: _soundEnabled,
              onChanged: (v) async {
                setState(() => _soundEnabled = v);
                await FinoraSoundService.instance.setSoundEnabled(v);
                if (v) {
                  await FinoraSoundService.instance.playPreview('tx_save');
                }
              },
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Nghe thử bộ âm thanh riêng FINORA:',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: widget.secondaryTextColor,
            ),
          ),
          const SizedBox(height: 7),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final snd in const [
                ('bank_chime', '🔔 Chuông ngân hàng'),
                ('coin_refund', '🪙 Hoàn tiền / Thu'),
                ('tx_save', '✅ Lưu chi tiêu'),
                ('budget_ping', '⚠️ Cảnh báo'),
              ])
                InkWell(
                  onTap: () => FinoraSoundService.instance.playPreview(snd.$1),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: isDark ? 0.16 : 0.08),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Text(
                      snd.$2,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: widget.primaryTextColor,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
