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

/// FINORA 3.0 — Luminous Precision Intelligence & Family Hub Card (Flutter Dashboard)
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final familyMembers =
        Provider.of<FamilyProvider?>(context, listen: true)?.members ??
            const <FamilyMemberModel>[];

    final snapshot = FinanceEngine3.buildSnapshot(
      wallets: widget.wallets,
      transactions: widget.transactions,
    );
    final familySplit = SharingEngine3.computeFamilySplitFromLedger(
      transactions: widget.transactions,
      wallets: widget.wallets,
      familyMembers: familyMembers,
      mode: _splitMode,
    );
    final activityFeed = SharingEngine3.buildActivityFeed(
      transactions: widget.transactions,
      wallets: widget.wallets,
      familyMembers: familyMembers,
      limit: 4,
    );

    final bg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final tileBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC);
    final border = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const emerald = Color(0xFF059669);

    return Container(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.05),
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
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF059669), Color(0xFF0284C7)],
                  ),
                ),
                child: const Icon(Icons.auto_awesome_rounded,
                    color: Colors.white, size: 17),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FINORA 3.0 AI',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                      ),
                    ),
                    Text(
                      'Tính toán thông minh • Chia sẻ gia đình',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor:
                      isDark ? emerald : const Color(0xFF0F172A),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  showFinoraAiOmnibarSheet(
                    context,
                    onConfirmDraft: widget.onQuickDraft,
                  );
                },
                child: const Text(
                  'AI 3.0',
                  maxLines: 1,
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Segmented Tab Bar
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: tileBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _tab = 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 7),
                      decoration: BoxDecoration(
                        color: _tab == 0 ? bg : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      alignment: Alignment.center,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Trợ lý & Dự báo 3.0',
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight:
                                _tab == 0 ? FontWeight.w800 : FontWeight.w600,
                            color: _tab == 0 ? emerald : textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _tab = 1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 7),
                      decoration: BoxDecoration(
                        color: _tab == 1 ? bg : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      alignment: Alignment.center,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Gia đình & Chia tiền',
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight:
                                _tab == 1 ? FontWeight.w800 : FontWeight.w600,
                            color: _tab == 1
                                ? const Color(0xFF0284C7)
                                : textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (_tab == 0) ...[
            Row(
              children: [
                Expanded(
                  child: _MetricBox(
                    tileBg: tileBg,
                    border: border,
                    label: 'Chi an toàn / ngày',
                    value: formatVND(snapshot.safeToSpend.safeToSpendToday),
                    sub: 'Còn ${snapshot.safeToSpend.remainingDaysInMonth} ngày',
                    accent: snapshot.safeToSpend.status == 'over_budget'
                        ? const Color(0xFFE11D48)
                        : emerald,
                    textPrimary: textPrimary,
                    textMuted: textMuted,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MetricBox(
                    tileBg: tileBg,
                    border: border,
                    label: 'Dự báo 30 ngày',
                    value: formatVND(snapshot.forecast30d.projectedEndBalance),
                    sub:
                        'Đáy ${formatVND(snapshot.forecast30d.lowestBalance)}',
                    accent: snapshot.forecast30d.deficitRisk == 'high'
                        ? const Color(0xFFE11D48)
                        : const Color(0xFF0284C7),
                    textPrimary: textPrimary,
                    textMuted: textMuted,
                  ),
                ),
              ],
            ),
            if (snapshot.creditIntelligence.bestCardToSwipeToday != null) ...[
              const SizedBox(height: 8),
              Builder(builder: (_) {
                final best = snapshot.creditIntelligence.bestCardToSwipeToday!;
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                  decoration: BoxDecoration(
                    color: tileBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: border),
                  ),
                  child: Row(
                    children: [
                      BankIcon(
                        bankCode: best.bankCode,
                        bankName: best.walletName,
                        size: 30,
                        fullBleed: true,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ưu tiên quẹt: ${best.walletName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: textPrimary,
                              ),
                            ),
                            Text(
                              'Miễn lãi ${best.gracePeriodDaysIfSwipedToday} ngày • Dùng ${best.utilizationPercent}% hạn mức',
                              style: TextStyle(fontSize: 11, color: textMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Chi chung: ${formatVND(familySplit.totalSharedExpense)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: textPrimary,
                  ),
                ),
                ChoiceChip(
                  label: Text(
                    _splitMode == 'equal' ? 'Chia đều' : 'Theo thu nhập',
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                  selected: true,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() {
                    _splitMode =
                        _splitMode == 'equal' ? 'proportional' : 'equal';
                  }),
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (final m in familySplit.members)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: tileBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      m.displayName,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    Text(
                      '${formatVND(m.sharedExpensePaid)} (${m.netBalance >= 0 ? '+' : ''}${formatVND(m.netBalance)})',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: m.netBalance >= 0
                            ? emerald
                            : const Color(0xFFE11D48),
                      ),
                    ),
                  ],
                ),
              ),
            if (familySplit.transfers.isNotEmpty)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: emerald.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Bù trừ: ${familySplit.transfers.map((t) => '${t.fromName} → ${t.toName}: ${formatVND(t.amount)}').join(' • ')}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: emerald,
                  ),
                ),
              ),
            if (activityFeed.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'HOẠT ĐỘNG GIA ĐÌNH GẦN ĐÂY',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: textMuted,
                ),
              ),
              const SizedBox(height: 4),
              for (final a in activityFeed.take(3))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${a.title} • ${a.subtitle}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11.5, color: textPrimary),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${a.actionType == 'income' ? '+' : '-'}${formatVND(a.amount)}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: a.actionType == 'income'
                              ? emerald
                              : const Color(0xFFE11D48),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ],
      ),
    );
  }
}

class _MetricBox extends StatelessWidget {
  final Color tileBg;
  final Color border;
  final String label;
  final String value;
  final String sub;
  final Color accent;
  final Color textPrimary;
  final Color textMuted;

  const _MetricBox({
    required this.tileBg,
    required this.border,
    required this.label,
    required this.value,
    required this.sub,
    required this.accent,
    required this.textPrimary,
    required this.textMuted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: tileBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: textMuted,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w900,
                color: accent,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10.5, color: textMuted),
          ),
        ],
      ),
    );
  }
}
