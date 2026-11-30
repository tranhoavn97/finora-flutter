import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/bank_icon.dart';
import '../../../core/widgets/finora_ai_omnibar_sheet.dart';
import '../../../data/models/family_models.dart';
import '../../../data/models/transaction.dart';
import '../../../data/models/wallet.dart';
import '../../../data/services/ai_memory_3.dart';
import '../../../domain/finance/finance_engine_3.dart';
import '../../../domain/finance/sharing_engine_3.dart';
import '../../../state/family_provider.dart';

/// FINORA 3.0 — Flagship Aurora Glass Intelligence & Family Hub Card (Flutter Dashboard)
class Finora3IntelligenceCard extends StatefulWidget {
  final List<Wallet> wallets;
  final List<TransactionModel> transactions;
  final void Function(QuickDraftCommand draft)? onQuickDraft;

  const Finora3IntelligenceCard({
    super.key,
    required this.wallets,
    required this.transactions,
    this.onQuickDraft,
  });

  @override
  State<Finora3IntelligenceCard> createState() =>
      _Finora3IntelligenceCardState();
}

class _Finora3IntelligenceCardState extends State<Finora3IntelligenceCard> {
  int _tab = 0; // 0 = AI 3.0 Intelligence, 1 = Gia đình & Chia tiền
  String _splitMode = 'equal';

  List<Wallet>? _cachedWallets;
  List<TransactionModel>? _cachedTxs;
  List<FamilyMemberModel>? _cachedMembers;
  String? _cachedSplitMode;
  FinancialEngine3Snapshot? _cachedSnapshot;
  FamilyFairSplitReport? _cachedFamilySplit;
  List<FamilyActivityItem>? _cachedActivityFeed;

  static const _memberColors = [
    Color(0xFF10B981),
    Color(0xFF0EA5E9),
    Color(0xFF0D9488),
    Color(0xFFF59E0B),
  ];

  void _ensureComputed(List<FamilyMemberModel> familyMembers) {
    final sameLedger = identical(_cachedWallets, widget.wallets) &&
        identical(_cachedTxs, widget.transactions);
    if (!sameLedger || _cachedSnapshot == null) {
      _cachedSnapshot = FinanceEngine3.buildSnapshot(
        wallets: widget.wallets,
        transactions: widget.transactions,
      );
    }
    final sameFamily = sameLedger &&
        identical(_cachedMembers, familyMembers) &&
        _cachedSplitMode == _splitMode;
    if (!sameFamily ||
        _cachedFamilySplit == null ||
        _cachedActivityFeed == null) {
      _cachedFamilySplit = SharingEngine3.computeFamilySplitFromLedger(
        transactions: widget.transactions,
        wallets: widget.wallets,
        familyMembers: familyMembers,
        mode: _splitMode,
      );
      _cachedActivityFeed = SharingEngine3.buildActivityFeed(
        transactions: widget.transactions,
        wallets: widget.wallets,
        familyMembers: familyMembers,
        limit: 4,
      );
      _cachedMembers = familyMembers;
      _cachedSplitMode = _splitMode;
    }
    _cachedWallets = widget.wallets;
    _cachedTxs = widget.transactions;
  }

  void _openOmnibar() {
    HapticFeedback.selectionClick();
    showFinoraAiOmnibarSheet(
      context,
      onConfirmDraft: widget.onQuickDraft,
      initialWallets: widget.wallets,
      initialTransactions: widget.transactions,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final familyMembers =
        Provider.of<FamilyProvider?>(context, listen: true)?.members ??
            const <FamilyMemberModel>[];

    _ensureComputed(familyMembers);
    final snapshot = _cachedSnapshot!;
    final familySplit = _cachedFamilySplit!;
    final activityFeed = _cachedActivityFeed!;

    final outerBg = isDark
        ? const [Color(0xFF0B1F1E), Color(0xFF0F172A)]
        : const [Color(0xFFFFFFFF), Color(0xFFF0FDF9)];
    final outerBorder = isDark
        ? const Color(0xFF10B981).withValues(alpha: 0.28)
        : const Color(0xFF10B981).withValues(alpha: 0.25);
    final tileBg = isDark
        ? const Color(0xFF132234).withValues(alpha: 0.9)
        : Colors.white.withValues(alpha: 0.92);
    final tileBorder = isDark
        ? Colors.white.withValues(alpha: 0.09)
        : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return RepaintBoundary(
      child: Container(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: outerBg,
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: outerBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF059669)
                .withValues(alpha: isDark ? 0.14 : 0.09),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF10B981),
                      Color(0xFF0D9488),
                      Color(0xFF0284C7),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF10B981).withValues(alpha: 0.32),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(Icons.auto_awesome_rounded,
                    color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'FINORA 3.0 AI',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.2,
                              color: textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981)
                                .withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(
                              color: const Color(0xFF10B981)
                                  .withValues(alpha: 0.30),
                            ),
                          ),
                          child: const Text(
                            'LIVE',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF059669),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Dự báo dòng tiền • Tối ưu thẻ • Gia đình',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Segmented Tab Bar
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.06)
                  : const Color(0xFFE2E8F0).withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                _buildTabButton(
                  label: 'Trợ lý 3.0',
                  icon: Icons.bolt_rounded,
                  selected: _tab == 0,
                  isDark: isDark,
                  activeColor: const Color(0xFF059669),
                  onTap: () => setState(() => _tab = 0),
                ),
                _buildTabButton(
                  label: 'Gia đình & Chia tiền',
                  icon: Icons.groups_2_rounded,
                  selected: _tab == 1,
                  isDark: isDark,
                  activeColor: const Color(0xFF0284C7),
                  onTap: () => setState(() => _tab = 1),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          if (_tab == 0)
            _buildIntelligenceTab(
              snapshot: snapshot,
              isDark: isDark,
              tileBg: tileBg,
              tileBorder: tileBorder,
              textPrimary: textPrimary,
              textMuted: textMuted,
            )
          else
            _buildFamilyTab(
              familySplit: familySplit,
              activityFeed: activityFeed,
              isDark: isDark,
              tileBg: tileBg,
              tileBorder: tileBorder,
              textPrimary: textPrimary,
              textMuted: textMuted,
            ),
        ],
      ),
    ),
    );
  }

  Widget _buildTabButton({
    required String label,
    required IconData icon,
    required bool selected,
    required bool isDark,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
          decoration: BoxDecoration(
            color: selected
                ? (isDark ? activeColor.withValues(alpha: 0.24) : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: selected && !isDark
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 13.5,
                color: selected
                    ? (isDark ? Colors.white : activeColor)
                    : (isDark
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B)),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: selected
                        ? (isDark ? Colors.white : activeColor)
                        : (isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIntelligenceTab({
    required FinancialEngine3Snapshot snapshot,
    required bool isDark,
    required Color tileBg,
    required Color tileBorder,
    required Color textPrimary,
    required Color textMuted,
  }) {
    final sts = snapshot.safeToSpend;
    final fc = snapshot.forecast30d;
    final bestCard = snapshot.creditIntelligence.bestCardToSwipeToday;

    final heroColors = sts.status == 'over_budget'
        ? const [Color(0xFFE11D48), Color(0xFFDB2777), Color(0xFFD97706)]
        : sts.status == 'tight'
            ? const [Color(0xFFD97706), Color(0xFFEA580C), Color(0xFF0F766E)]
            : const [Color(0xFF047857), Color(0xFF0D9488), Color(0xFF0369A1)];
    final statusLabel = sts.status == 'over_budget'
        ? 'Vượt tốc'
        : sts.status == 'tight'
            ? 'Cần chú ý'
            : 'Rất an toàn';
    final burnRatio = sts.safeToSpendToday > 0
        ? (sts.dailyBurnRate / sts.safeToSpendToday).clamp(0.08, 1.0)
        : (sts.dailyBurnRate > 0 ? 1.0 : 0.08);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Radiant Safe-to-Spend Hero Banner + Embedded AI Omnibar
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: heroColors,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: heroColors.first.withValues(alpha: 0.28),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.shield_rounded,
                      size: 14, color: Colors.white),
                  const SizedBox(width: 5),
                  const Expanded(
                    child: Text(
                      'CHI AN TOÀN HÔM NAY',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      statusLabel,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatVND(sts.safeToSpendToday),
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: -0.5,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    '/ngày',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: Container(
                  height: 6,
                  width: double.infinity,
                  color: Colors.black.withValues(alpha: 0.22),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: burnRatio,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFFD9F99D),
                            Colors.white,
                            Color(0xFFA5F3FC),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Đốt TB ${formatVND(sts.dailyBurnRate)}/ngày',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Text(
                    'Còn ${sts.remainingDaysInMonth} ngày',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Embedded AI 3.0 Quick Omnibar Pill
              Material(
                color: Colors.white.withValues(alpha: 0.17),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: _openOmnibar,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.auto_awesome_rounded,
                            size: 14,
                            color: Color(0xFF047857),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Hỏi AI 3.0 hoặc ghi nhanh...',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 15,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // 2. 30-Day Cashflow Forecast with Visual Sparkline
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: tileBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: fc.deficitRisk == 'high'
                  ? const Color(0xFFF43F5E).withValues(alpha: 0.35)
                  : const Color(0xFF0EA5E9).withValues(alpha: 0.28),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.trending_up_rounded,
                            size: 13.5, color: Color(0xFF0284C7)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Dự báo 30 ngày',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFF7DD3FC)
                                  : const Color(0xFF0369A1),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatVND(fc.projectedEndBalance),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Đáy ${formatVND(fc.lowestBalance)} • ${snapshot.recurringBills.length} định kỳ',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10.5, color: textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 92,
                height: 42,
                child: CustomPaint(
                  painter: _CashflowSparklinePainter(
                    values: fc.points
                        .map((p) => p.projectedBalance.toDouble())
                        .toList(),
                    color: fc.deficitRisk == 'high'
                        ? const Color(0xFFF43F5E)
                        : const Color(0xFF0EA5E9),
                  ),
                ),
              ),
            ],
          ),
        ),

        // 3. Smart Credit Card Advisor Strip
        if (bestCard != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [
                        const Color(0xFF0A2229).withValues(alpha: 0.45),
                        const Color(0xFF0A2229).withValues(alpha: 0.55),
                      ]
                    : [
                        const Color(0xFFECFDF5),
                        const Color(0xFFECFDF5),
                      ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFF0D9488).withValues(alpha: 0.28),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    BankIcon(
                      bankCode: bestCard.bankCode,
                      bankName: bestCard.walletName,
                      size: 34,
                      fullBleed: true,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Thẻ nên quẹt: ${bestCard.walletName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: textPrimary,
                            ),
                          ),
                          Text(
                            'Đã dùng ${bestCard.utilizationPercent}% • Còn ${formatVND(bestCard.availableCredit)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11, color: textMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D9488),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        '${bestCard.gracePeriodDaysIfSwipedToday} ngày',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: LinearProgressIndicator(
                    minHeight: 4.5,
                    value: (bestCard.utilizationPercent / 100.0).clamp(0.03, 1.0),
                    backgroundColor: const Color(0xFF0D9488)
                        .withValues(alpha: isDark ? 0.22 : 0.16),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      bestCard.utilizationPercent >= 70
                          ? const Color(0xFFE11D48)
                          : const Color(0xFF0D9488),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFamilyTab({
    required FamilyFairSplitReport familySplit,
    required List<FamilyActivityItem> activityFeed,
    required bool isDark,
    required Color tileBg,
    required Color tileBorder,
    required Color textPrimary,
    required Color textMuted,
  }) {
    final total = familySplit.totalSharedExpense;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: tileBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFF0EA5E9).withValues(alpha: 0.26),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tổng chi chung: ${formatVND(total)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                        color: textPrimary,
                      ),
                    ),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () {
                      setState(() {
                        _splitMode =
                            _splitMode == 'equal' ? 'proportional' : 'equal';
                      });
                    },
                    child: Text(
                      _splitMode == 'equal' ? 'Chia đều' : 'Theo thu nhập',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0284C7),
                      ),
                    ),
                  ),
                ],
              ),

              // Visual Stacked Contribution Bar
              if (total > 0 && familySplit.members.isNotEmpty) ...[
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: SizedBox(
                    height: 8,
                    child: Row(
                      children: [
                        for (var i = 0; i < familySplit.members.length; i++)
                          if (familySplit.members[i].sharedExpensePaid > 0)
                            Expanded(
                              flex: math.max(
                                  1,
                                  ((familySplit.members[i].sharedExpensePaid /
                                              total) *
                                          100)
                                      .round()),
                              child: Container(
                                color: _memberColors[i % _memberColors.length],
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 8),

              for (var i = 0; i < familySplit.members.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _memberColors[i % _memberColors.length],
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          familySplit.members[i].displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        '${formatVND(familySplit.members[i].sharedExpensePaid)} (${total > 0 ? ((familySplit.members[i].sharedExpensePaid / total) * 100).round() : 0}%)',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFF059669).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  familySplit.transfers.isNotEmpty
                      ? '💸 ${familySplit.transfers.first.fromName} chuyển ${familySplit.transfers.first.toName}: ${formatVND(familySplit.transfers.first.amount)}'
                      : '✅ Chi tiêu chung tháng này đã cân bằng',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF059669),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (activityFeed.isNotEmpty) ...[
          const SizedBox(height: 8),
          for (final item in activityFeed.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item.memberName} • ${item.title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${item.actionType == 'income' ? '+' : '-'}${formatVND(item.amount)}',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: item.actionType == 'income'
                          ? const Color(0xFF059669)
                          : const Color(0xFFE11D48),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _CashflowSparklinePainter extends CustomPainter {
  final List<double> values;
  final Color color;

  const _CashflowSparklinePainter({
    required this.values,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final minVal = values.reduce(math.min);
    final maxVal = values.reduce(math.max);
    final span = math.max(1.0, maxVal - minVal);
    const padY = 5.0;

    final path = Path();
    final fillPath = Path();
    Offset? lastPt;

    for (var i = 0; i < values.length; i++) {
      final x = (i / (values.length - 1)) * size.width;
      final y = size.height -
          padY -
          ((values[i] - minVal) / span) * (size.height - padY * 2);
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
      lastPt = Offset(x, y);
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.28),
          color.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, linePaint);

    if (lastPt != null) {
      canvas.drawCircle(lastPt, 5.5, Paint()..color = color.withValues(alpha: 0.22));
      canvas.drawCircle(lastPt, 3.0, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _CashflowSparklinePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.values != values;
}
