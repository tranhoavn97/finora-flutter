import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/services/finora_sound_service.dart';
import '../../state/theme_controller.dart';
import '../../state/theme_studio_controller.dart';

/// Curated 1-tap complete Studio Looks (zero purple, cohesive fintech aesthetics).
class FinoraStudioPreset {
  final String id;
  final String name;
  final String subtitle;
  final int paletteIndex;
  final ThemeMode? preferredMode;
  final Color swatchA;
  final Color swatchB;
  final double glassOpacity;

  const FinoraStudioPreset({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.paletteIndex,
    this.preferredMode,
    required this.swatchA,
    required this.swatchB,
    this.glassOpacity = 0.94,
  });
}

const List<FinoraStudioPreset> kFinoraStudioPresets = [
  FinoraStudioPreset(
    id: 'emerald_prestige',
    name: 'Ngọc Lục Bảo',
    subtitle: 'Chuẩn FINORA sang trọng',
    paletteIndex: 0,
    swatchA: Color(0xFF059669),
    swatchB: Color(0xFF10B981),
    glassOpacity: 0.94,
  ),
  FinoraStudioPreset(
    id: 'ocean_depth',
    name: 'Đại Dương Sâu',
    subtitle: 'Xanh biển hiện đại',
    paletteIndex: 1,
    swatchA: Color(0xFF0284C7),
    swatchB: Color(0xFF06B6D4),
    glassOpacity: 0.93,
  ),
  FinoraStudioPreset(
    id: 'champagne_gold',
    name: 'Vàng Hổ Phách',
    subtitle: 'Ấm áp chuẩn Private Bank',
    paletteIndex: 2,
    swatchA: Color(0xFFD97706),
    swatchB: Color(0xFFF59E0B),
    glassOpacity: 0.95,
  ),
  FinoraStudioPreset(
    id: 'teal_breeze',
    name: 'Xanh Ngọc Lam',
    subtitle: 'Tươi mát, dễ chịu mắt',
    paletteIndex: 3,
    swatchA: Color(0xFF0D9488),
    swatchB: Color(0xFF14B8A6),
    glassOpacity: 0.92,
  ),
  FinoraStudioPreset(
    id: 'ruby_coral',
    name: 'San Hô Đỏ',
    subtitle: 'Nổi bật & năng động',
    paletteIndex: 4,
    swatchA: Color(0xFFE11D48),
    swatchB: Color(0xFFFB7185),
    glassOpacity: 0.94,
  ),
  FinoraStudioPreset(
    id: 'obsidian_minimal',
    name: 'Bạch Kim Tối Giản',
    subtitle: 'Sắc nét, tập trung số liệu',
    paletteIndex: 5,
    swatchA: Color(0xFF334155),
    swatchB: Color(0xFF0F172A),
    glassOpacity: 0.96,
  ),
];

/// Interactive Live Mini-App Phone Preview:
/// Reflects Light/Dark mode, primary/secondary colors, font scale, 3D mascot,
/// Vietnamese dish icon preview, glass opacity, and bottom dock accent IN REAL TIME.
class FinoraStudioLivePreviewBanner extends StatefulWidget {
  final ThemeStudioController studio;
  final ThemeController theme;
  final bool isDark;

  const FinoraStudioLivePreviewBanner({
    super.key,
    required this.studio,
    required this.theme,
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

  void _applyPreset(FinoraStudioPreset preset) {
    HapticFeedback.selectionClick();
    final safeIdx = preset.paletteIndex.clamp(
      0,
      ThemeStudioController.palettes.length - 1,
    );
    widget.studio.setPalette(ThemeStudioController.palettes[safeIdx].palette);
    widget.studio.setGlassOpacity(preset.glassOpacity);
    unawaited(FinoraSoundService.instance.playPreview('tx_save'));
  }

  @override
  Widget build(BuildContext context) {
    final studio = widget.studio;
    final primary = studio.resolvedPrimary;
    final secondary = studio.resolvedSecondary;
    final isDark = widget.isDark;
    final scale = studio.fontScale.clamp(0.9, 1.2);
    final dockColor = isDark ? const Color(0xFF0F172A) : Colors.white;
    final dockPlusColor = studio.dockPlusColor ?? primary;

    return RepaintBoundary(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. LIVE MINI-APP PREVIEW STAGE
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [
                        const Color(0xFF071614),
                        primary.withValues(alpha: 0.24),
                        const Color(0xFF0A1624),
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
                color: primary.withValues(alpha: isDark ? 0.42 : 0.26),
                width: 1.1,
              ),
            ),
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
                        'XEM TRƯỚC TRỰC TIẾP',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${isDark ? 'Tối' : 'Sáng'} · Cỡ ${(scale * 100).round()}% · 120Hz',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Mini Hero Balance Card with Interactive 3D Mascot
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primary, secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: primary.withValues(alpha: 0.28),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tổng số dư khả dụng',
                              style: TextStyle(
                                fontSize: 10.5 * scale.clamp(0.92, 1.12),
                                fontWeight: FontWeight.w700,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '48.250.000 ₫',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 20 * scale.clamp(0.92, 1.12),
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                _miniChip('Thu +32,5tr'),
                                const SizedBox(width: 6),
                                _miniChip('Chi -14,2tr'),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (studio.mascotCharacter.name != 'hidden' &&
                          studio.mascotCharacter.name != 'none') ...[
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _onTapMascot,
                          child: AnimatedBuilder(
                            animation: _tiltCtrl,
                            builder: (_, child) {
                              final v = _tiltCtrl.value;
                              final angleY = math.sin(v * math.pi * 2) *
                                  0.26 *
                                  (1 - v * 0.4);
                              final s = 1.0 + math.sin(v * math.pi) * 0.1;
                              return Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()
                                  ..setEntry(3, 2, 0.0018)
                                  ..rotateY(angleY)
                                  ..scale(s, s, 1.0),
                                child: child,
                              );
                            },
                            child: Container(
                              width: 60,
                              height: 60,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.22),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.55),
                                  width: 1.2,
                                ),
                              ),
                              child: Image.asset(
                                _happyPose
                                    ? 'assets/mascot/mascot_happy.png'
                                    : 'assets/mascot/mascot_hero.png',
                                fit: BoxFit.contain,
                                cacheWidth: 180,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Mini Sample Transaction Card (shows Dish Icon + Glass Surface live)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: (isDark ? const Color(0xFF0F172A) : Colors.white)
                        .withValues(alpha: studio.glassOpacity.clamp(0.72, 1.0)),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.10)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFF59E0B)
                              .withValues(alpha: isDark ? 0.22 : 0.12),
                        ),
                        child: Image.asset(
                          'assets/vnlogos/dishes/pho-bo.png',
                          fit: BoxFit.contain,
                          cacheWidth: 72,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Phở bò tái sáng',
                              style: TextStyle(
                                fontSize: 12 * scale.clamp(0.92, 1.1),
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF0F172A),
                              ),
                            ),
                            Text(
                              'Tự nhận diện món Việt · Ăn uống',
                              style: TextStyle(
                                fontSize: 10,
                                color: isDark
                                    ? const Color(0xFF94A3B8)
                                    : const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Text(
                        '-55.000 ₫',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFE11D48),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Mini Live Bottom Dock Preview
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: dockColor.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.12)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(Icons.home_rounded, size: 17, color: primary),
                      Icon(Icons.account_balance_wallet_outlined,
                          size: 16,
                          color: isDark ? Colors.white54 : Colors.black45),
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: dockPlusColor,
                        ),
                        child: const Icon(Icons.add_rounded,
                            size: 16, color: Colors.white),
                      ),
                      Icon(Icons.pie_chart_outline_rounded,
                          size: 16,
                          color: isDark ? Colors.white54 : Colors.black45),
                      Icon(Icons.person_outline_rounded,
                          size: 16,
                          color: isDark ? Colors.white54 : Colors.black45),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // 2. ONE-TAP CURATED STUDIO LOOKS (6 ZERO-PURPLE PRESETS)
          Text(
            'Bộ giao diện tinh tuyển (1 chạm)',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 68,
            child: ListView.separated(
              padding: EdgeInsets.zero,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: kFinoraStudioPresets.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final preset = kFinoraStudioPresets[idx];
                final safeIdx = preset.paletteIndex.clamp(
                  0,
                  ThemeStudioController.palettes.length - 1,
                );
                final isSelected =
                    studio.palette == ThemeStudioController.palettes[safeIdx].palette;
                return InkWell(
                  onTap: () => _applyPreset(preset),
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 138,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? preset.swatchA
                              .withValues(alpha: isDark ? 0.24 : 0.12)
                          : (isDark ? const Color(0xFF121A17) : Colors.white),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? preset.swatchA
                            : (isDark
                                ? Colors.white.withValues(alpha: 0.10)
                                : const Color(0xFFE2E8F0)),
                        width: isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [preset.swatchA, preset.swatchB],
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                preset.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF0F172A),
                                ),
                              ),
                            ),
                            if (isSelected)
                              Icon(Icons.check_circle_rounded,
                                  size: 14, color: preset.swatchA),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          preset.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          color: Colors.white,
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
  static const _displayChannel =
      MethodChannel('com.finora.display/refresh_rate');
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
                  'Hiệu năng 120Hz & Âm thanh riêng',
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
