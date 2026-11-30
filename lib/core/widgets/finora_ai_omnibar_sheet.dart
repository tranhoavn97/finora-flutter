import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../data/models/category.dart';
import '../../data/models/finance_models.dart';
import '../../data/models/transaction.dart';
import '../../data/models/wallet.dart';
import '../../data/services/ai_3_service.dart';
import '../../data/services/ai_memory_3.dart';
import '../../state/budget_provider.dart';
import '../../state/dashboard_provider.dart';
import '../../state/family_provider.dart';
import '../../state/more_provider.dart';
import '../../state/transaction_provider.dart';
import '../../state/wallet_provider.dart';
import '../utils/formatters.dart';
import 'bank_icon.dart';

/// FINORA 3.0 Global AI Omnibar Sheet (Flutter)
/// Live natural-language quick capture (vnlogos + Personal Memory) & Multi-model AI 3.0 Q&A.
Future<void> showFinoraAiOmnibarSheet(
  BuildContext context, {
  void Function(QuickDraftCommand draft)? onConfirmDraft,
  List<Wallet>? initialWallets,
  List<TransactionModel>? initialTransactions,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => FinoraAiOmnibarSheet(
      onConfirmDraft: onConfirmDraft,
      initialWallets: initialWallets,
      initialTransactions: initialTransactions,
    ),
  );
}

class FinoraAiOmnibarSheet extends StatefulWidget {
  final void Function(QuickDraftCommand draft)? onConfirmDraft;
  final List<Wallet>? initialWallets;
  final List<TransactionModel>? initialTransactions;

  const FinoraAiOmnibarSheet({
    super.key,
    this.onConfirmDraft,
    this.initialWallets,
    this.initialTransactions,
  });

  @override
  State<FinoraAiOmnibarSheet> createState() => _FinoraAiOmnibarSheetState();
}

class _FinoraAiOmnibarSheetState extends State<FinoraAiOmnibarSheet> {
  final _ctrl = TextEditingController();
  bool _loading = false;
  Ai3Reply? _reply;
  AiMemory3? _memory;

  static const _quickPrompts = [
    'Hôm nay còn chi an toàn bao nhiêu?',
    'Nên quẹt thẻ tín dụng nào hôm nay?',
    'Dự báo dòng tiền 30 ngày tới',
    'Khoản chi nào đang tăng bất thường?',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _askAi(
    String prompt, {
    required List<Wallet> wallets,
    required List<TransactionModel> transactions,
    required List<Category> categories,
    required List<Budget> budgets,
  }) async {
    final clean = prompt.trim();
    if (clean.isEmpty || _loading) return;
    HapticFeedback.selectionClick();
    setState(() => _loading = true);
    try {
      final familyMembers =
          Provider.of<FamilyProvider?>(context, listen: false)?.members ??
              const [];
      final res = await Ai3Service.ask(
        message: clean,
        wallets: wallets,
        transactions: transactions,
        categories: categories,
        budgets: budgets,
        familyMembers: familyMembers,
      );
      if (mounted) {
        setState(() => _reply = res);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Wallet> _resolveLiveWallets(BuildContext context) {
    final walletProv = Provider.of<WalletProvider?>(context, listen: false);
    if (walletProv != null && walletProv.wallets.isNotEmpty) {
      return walletProv.wallets;
    }
    final dashProv = Provider.of<DashboardProvider?>(context, listen: false);
    if (dashProv != null && dashProv.data.wallets.isNotEmpty) {
      return dashProv.data.wallets;
    }
    final txProv = Provider.of<TransactionProvider?>(context, listen: false);
    if (txProv != null && txProv.wallets.isNotEmpty) {
      return txProv.wallets;
    }
    return widget.initialWallets ?? const <Wallet>[];
  }

  List<TransactionModel> _resolveLiveTransactions(BuildContext context) {
    final txProv = Provider.of<TransactionProvider?>(context, listen: false);
    final dashProv = Provider.of<DashboardProvider?>(context, listen: false);
    final walletProv = Provider.of<WalletProvider?>(context, listen: false);
    final candidates = <List<TransactionModel>>[
      if (txProv != null) txProv.transactions,
      if (dashProv != null) dashProv.data.allTransactions,
      if (walletProv != null) walletProv.transactions,
      if (widget.initialTransactions != null) widget.initialTransactions!,
    ];
    candidates.sort((a, b) => b.length.compareTo(a.length));
    return candidates.isNotEmpty ? candidates.first : const <TransactionModel>[];
  }

  List<Category> _resolveLiveCategories(BuildContext context) {
    final moreProv = Provider.of<MoreProvider?>(context, listen: false);
    if (moreProv != null && moreProv.categories.isNotEmpty) {
      return moreProv.categories;
    }
    final txProv = Provider.of<TransactionProvider?>(context, listen: false);
    if (txProv != null && txProv.categories.isNotEmpty) {
      return txProv.categories;
    }
    return const <Category>[];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final wallets = _resolveLiveWallets(context);
    final transactions = _resolveLiveTransactions(context);
    final categories = _resolveLiveCategories(context);
    final budgets = Provider.of<BudgetProvider?>(context, listen: false)
            ?.budgetsWithSpent
            .map((b) => b.budget)
            .toList() ??
        const <Budget>[];

    _memory ??= AiMemory3(transactions);
    final query = _ctrl.text.trim();
    final liveDraft = query.length >= 3
        ? AiMemory3.parseQuickCommand(
            query,
            wallets: wallets,
            categories: categories,
            memory: _memory,
          )
        : null;

    final bg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final surface = isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC);
    final border = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const accent = Color(0xFF059669);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.82,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(top: BorderSide(color: border)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: border,
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFF059669), Color(0xFF0284C7)],
                        ),
                      ),
                      child: const Icon(Icons.auto_awesome_rounded,
                          size: 16, color: Colors.white),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'FINORA AI 3.0 Omnibar',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: textPrimary,
                            ),
                          ),
                          Text(
                            'Gõ tự nhiên để ghi nhanh hoặc hỏi AI (Gemini + OpenAI)',
                            style: TextStyle(fontSize: 11.5, color: textMuted),
                          ),
                        ],
                      ),
                    ),
                    if (_reply != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          _reply!.provider == 'gemini'
                              ? 'Gemini 2.5'
                              : _reply!.provider == 'openai'
                                  ? 'OpenAI'
                                  : 'Engine 3.0',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: accent,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _ctrl,
                  autofocus: true,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (val) => _askAi(
                    val,
                    wallets: wallets,
                    transactions: transactions,
                    categories: categories,
                    budgets: budgets,
                  ),
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'VD: Highlands 65k VCB, hoặc hỏi chi an toàn hôm nay...',
                    hintStyle: TextStyle(fontSize: 13.5, color: textMuted),
                    filled: true,
                    fillColor: surface,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 13),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: accent, width: 1.5),
                    ),
                    suffixIcon: IconButton(
                      icon: _loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: accent),
                            )
                          : const Icon(Icons.send_rounded, color: accent),
                      onPressed: () => _askAi(
                        _ctrl.text,
                        wallets: wallets,
                        transactions: transactions,
                        categories: categories,
                        budgets: budgets,
                      ),
                    ),
                  ),
                ),
                if (liveDraft != null &&
                    liveDraft.kind == 'transaction' &&
                    liveDraft.amount != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: isDark ? 0.14 : 0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.32),
                      ),
                    ),
                    child: Row(
                      children: [
                        if (liveDraft.vnLogoBrandId != null)
                          CategoryIconBadge(
                            icon: liveDraft.vnLogoBrandId,
                            categoryName: liveDraft.merchantName,
                            size: 40,
                            isDark: isDark,
                          )
                        else
                          Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: accent,
                            ),
                            child: const Icon(Icons.bolt_rounded,
                                color: Colors.white, size: 20),
                          ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${liveDraft.type == 'income' ? '+' : '-'}${formatVND(liveDraft.amount!)}'
                                '${liveDraft.merchantName != null ? ' • ${liveDraft.merchantName}' : ''}',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: liveDraft.type == 'income'
                                      ? accent
                                      : const Color(0xFFE11D48),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                [
                                  liveDraft.categoryName ?? 'Tự chọn danh mục',
                                  liveDraft.walletName ?? 'Chọn ví',
                                  if (liveDraft.memberTag != null)
                                    liveDraft.memberTag!,
                                  '${(liveDraft.confidence * 100).round()}% AI',
                                ].join(' • '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 11.5, color: textMuted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: accent,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            Navigator.of(context).pop();
                            widget.onConfirmDraft?.call(liveDraft);
                          },
                          child: const Text(
                            'Ghi ngay',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: (_reply?.followUps.isNotEmpty == true
                          ? _reply!.followUps
                          : _quickPrompts)
                      .map((p) => ActionChip(
                            label: Text(
                              p,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: textPrimary,
                              ),
                            ),
                            backgroundColor: surface,
                            side: BorderSide(color: border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(100),
                            ),
                            onPressed: () {
                              _ctrl.text = p;
                              _askAi(
                                p,
                                wallets: wallets,
                                transactions: transactions,
                                categories: categories,
                                budgets: budgets,
                              );
                            },
                          ))
                      .toList(),
                ),
                if (_reply != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(16),
                      border: BorderSide(color: border) == BorderSide.none
                          ? null
                          : Border.all(color: border),
                    ),
                    child: Text(
                      _reply!.text.replaceAll('**', ''),
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.48,
                        color: textPrimary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
