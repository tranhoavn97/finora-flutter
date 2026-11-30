import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/formatters.dart';
import '../../domain/finance/finance_engine_3.dart';
import '../../domain/finance/sharing_engine_3.dart';
import '../models/category.dart';
import '../models/family_models.dart';
import '../models/finance_models.dart';
import '../models/transaction.dart';
import '../models/wallet.dart';
import 'ai_memory_3.dart';
import 'wallet_repository.dart';

/// FINORA 3.0 Multi-Model AI Client (Gemini 2.5 Flash -> OpenAI fallback -> Engine 3.0 local fallback)

class Ai3Reply {
  final String provider; // 'gemini' | 'openai' | 'local_engine'
  final String model;
  final String text;
  final List<QuickDraftCommand> drafts;
  final List<String> followUps;

  const Ai3Reply({
    required this.provider,
    required this.model,
    required this.text,
    this.drafts = const [],
    this.followUps = const [],
  });
}

class Ai3Service {
  static const _configuredBase = String.fromEnvironment(
    'FINORA_API_BASE',
    defaultValue: 'https://finora-web-nine.vercel.app',
  );

  static String get _apiBase => _configuredBase.trim().isNotEmpty
      ? _configuredBase.trim().replaceFirst(RegExp(r'/$'), '')
      : 'https://finora-web-nine.vercel.app';

  static Future<Ai3Reply> ask({
    required String message,
    required List<Wallet> wallets,
    required List<TransactionModel> transactions,
    required List<Category> categories,
    List<Budget> budgets = const [],
    List<FamilyMemberModel> familyMembers = const [],
    List<Map<String, String>> history = const [],
    String preferredProvider = 'auto',
    http.Client? client,
  }) async {
    final now = DateTime.now();
    final computedWallets =
        WalletRepository.computeWalletsWithBalances(wallets, transactions);
    final sortedTxs = List<TransactionModel>.of(transactions)
      ..sort((a, b) => b.date.compareTo(a.date));

    final snap = FinanceEngine3.buildSnapshot(
      wallets: computedWallets,
      transactions: sortedTxs,
      now: now,
    );
    final split = SharingEngine3.computeFamilySplitFromLedger(
      transactions: sortedTxs,
      wallets: computedWallets,
      familyMembers: familyMembers,
      month: now,
    );

    final liquid = computedWallets
        .where((w) => !w.isCreditCard)
        .fold<int>(0, (s, w) => s + w.balance);

    final dayStart = DateTime(now.year, now.month, now.day).millisecondsSinceEpoch;
    final dayEnd =
        DateTime(now.year, now.month, now.day, 23, 59, 59, 999).millisecondsSinceEpoch;
    final weekStartDate = now.subtract(Duration(days: now.weekday - 1));
    final weekStart = DateTime(
            weekStartDate.year, weekStartDate.month, weekStartDate.day)
        .millisecondsSinceEpoch;
    final monthStart = DateTime(now.year, now.month, 1).millisecondsSinceEpoch;

    final todayTxs =
        sortedTxs.where((t) => t.date >= dayStart && t.date <= dayEnd).toList();
    final weekTxs = sortedTxs.where((t) => t.date >= weekStart).toList();
    final monthTxs = sortedTxs.where((t) => t.date >= monthStart).toList();

    int sumByType(List<TransactionModel> list, String tp) => list
        .where((t) => WalletRepository.normalizeTransactionType(t.type) == tp)
        .fold<int>(0, (s, t) => s + t.amount);

    final todaySpend =
        (sumByType(todayTxs, 'expense') - sumByType(todayTxs, 'refund'))
            .clamp(0, 1 << 62);
    final todayIncome = sumByType(todayTxs, 'income');
    final weekSpend =
        (sumByType(weekTxs, 'expense') - sumByType(weekTxs, 'refund'))
            .clamp(0, 1 << 62);
    final weekIncome = sumByType(weekTxs, 'income');
    final monthExpense =
        (sumByType(monthTxs, 'expense') - sumByType(monthTxs, 'refund'))
            .clamp(0, 1 << 62);
    final monthIncome = sumByType(monthTxs, 'income');

    final catTotals = <String, int>{};
    for (final t in monthTxs) {
      final normT = WalletRepository.normalizeTransactionType(t.type);
      if (normT != 'expense' && normT != 'refund') {
        continue;
      }
      final cat = (t.categoryName?.trim().isNotEmpty == true)
          ? t.categoryName!.trim()
          : 'Khác';
      if (normT == 'expense') {
        catTotals[cat] = (catTotals[cat] ?? 0) + t.amount;
      } else {
        catTotals[cat] = ((catTotals[cat] ?? 0) - t.amount).clamp(0, 1 << 62);
      }
    }
    catTotals.removeWhere((_, v) => v <= 0);
    final topCats = catTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final monthCategoryBreakdown = topCats.take(12).map((e) => {
          'category': e.key,
          'amount': e.value,
          'percent':
              monthExpense > 0 ? ((e.value / monthExpense) * 100).round() : 0,
        }).toList();

    final curMonthKey = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final budgetItems = budgets
        .where((b) => b.monthKey.isEmpty || b.monthKey == curMonthKey)
        .map((b) {
      final spent = monthTxs
          .where((t) =>
              WalletRepository.normalizeTransactionType(t.type) == 'expense' &&
              (t.categoryId == b.categoryId ||
                  (t.categoryName ?? '').toLowerCase() ==
                      b.categoryName.toLowerCase()))
          .fold<int>(0, (s, t) => s + t.amount);
      final remaining = b.limitAmount - spent;
      final pct =
          b.limitAmount > 0 ? ((spent / b.limitAmount) * 100).round() : 0;
      return {
        'categoryName': b.categoryName,
        'limitAmount': b.limitAmount,
        'spent': spent,
        'remaining': remaining,
        'usagePercent': pct,
      };
    }).toList();

    final contextPayload = {
      'period': curMonthKey,
      'now': now.toIso8601String(),
      'income': snap.safeToSpend.monthlyIncome,
      'expense': snap.safeToSpend.monthlyExpense,
      'balance': liquid,
      'todaySpend': todaySpend,
      'todayIncome': todayIncome,
      'todayTransactions': todayTxs.take(20).map((t) => {
            'amount': t.amount,
            'type': t.type,
            'title': t.merchantName ?? t.note ?? t.categoryName ?? '',
            'category': t.categoryName ?? '',
            'wallet': t.walletName ?? '',
          }).toList(),
      'weekSpend': weekSpend,
      'weekIncome': weekIncome,
      'monthCategoryBreakdown': monthCategoryBreakdown,
      'budgets': budgetItems,
      'safeToSpend': {
        'safeToSpendToday': snap.safeToSpend.safeToSpendToday,
        'dailyBurnRate': snap.safeToSpend.dailyBurnRate,
        'remainingDaysInMonth': snap.safeToSpend.remainingDaysInMonth,
        'savingsTarget': snap.safeToSpend.savingsTarget,
        'status': snap.safeToSpend.status,
      },
      'forecast30d': {
        'startingLiquidBalance': snap.forecast30d.startingLiquidBalance,
        'dailyBurnRate': snap.forecast30d.dailyBurnRate,
        'projectedEndBalance': snap.forecast30d.projectedEndBalance,
        'lowestBalance': snap.forecast30d.lowestBalance,
        'deficitRisk': snap.forecast30d.deficitRisk,
      },
      'creditIntelligence': {
        'totalDebt': snap.creditIntelligence.totalDebt,
        'totalLimit': snap.creditIntelligence.totalLimit,
        'overallUtilizationPercent':
            snap.creditIntelligence.overallUtilizationPercent,
        'bestCardToSwipeToday':
            snap.creditIntelligence.bestCardToSwipeToday != null
                ? {
                    'walletName': snap
                        .creditIntelligence.bestCardToSwipeToday!.walletName,
                    'gracePeriodDaysIfSwipedToday': snap.creditIntelligence
                        .bestCardToSwipeToday!.gracePeriodDaysIfSwipedToday,
                  }
                : null,
      },
      'familySplit': {
        'totalSharedExpense': split.totalSharedExpense,
        'transfersCount': split.transfers.length,
        'members': split.members
            .map((m) => {
                  'displayName': m.displayName,
                  'paid': m.sharedExpensePaid,
                  'fairShare': m.fairShareTarget,
                })
            .toList(),
      },
      'wallets': computedWallets.take(40).map((w) => {
            'name': w.name,
            'type': w.type,
            'owner': w.ownerName,
            'visibility': w.visibility,
            'balance': w.balance,
            'currentDebt': w.currentDebt,
          }).toList(),
      'categories': categories.take(80).map((c) => {
            'name': c.name,
            'type': c.categoryGroup,
          }).toList(),
      'recentTransactions': sortedTxs.take(30).map((t) => {
            'date': t.date,
            'amount': t.amount,
            'type': t.type,
            'title': t.merchantName ?? t.note ?? t.categoryName ?? '',
            'category': t.categoryName ?? '',
            'wallet': t.walletName ?? '',
          }).toList(),
    };

    final transport = client ?? http.Client();
    try {
      String? token;
      try {
        token = await FirebaseAuth.instance.currentUser?.getIdToken();
      } catch (_) {}

      final resp = await transport
          .post(
            Uri.parse('$_apiBase/api/ai/v3'),
            headers: {
              'Content-Type': 'application/json',
              if (token != null && token.isNotEmpty)
                'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'message': message,
              'history': history,
              'context': contextPayload,
              'preferredProvider': preferredProvider,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (resp.statusCode == 200) {
        final data = jsonDecode(utf8.decode(resp.bodyBytes));
        if (data is Map && data['text'] is String) {
          final rawTxs = (data['transactions'] as List?) ?? const [];
          final drafts = rawTxs.whereType<Map>().map((t) {
            return QuickDraftCommand(
              kind: 'transaction',
              type: t['type']?.toString() ?? 'expense',
              amount: (t['amount'] as num?)?.round(),
              note: t['note']?.toString() ?? message,
              merchantName: t['merchantName']?.toString(),
              walletName: t['walletName']?.toString(),
              categoryName: t['categoryName']?.toString(),
              memberTag: t['memberTag']?.toString(),
              confidence: (t['confidence'] as num?)?.toDouble() ?? 0.9,
            );
          }).toList();
          final followUps = ((data['followUps'] as List?) ?? const [])
              .map((e) => e.toString())
              .toList();
          return Ai3Reply(
            provider: data['provider']?.toString() ?? 'local_engine',
            model: data['model']?.toString() ?? 'finora-engine-3',
            text: data['text'].toString(),
            drafts: drafts,
            followUps: followUps,
          );
        }
      }
    } catch (_) {
      // Fall through to deterministic Engine 3.0 local fallback
    } finally {
      if (client == null) transport.close();
    }

    return _buildLocalFallback(
      message: message,
      snap: snap,
      split: split,
      wallets: computedWallets,
      categories: categories,
      transactions: sortedTxs,
      monthTxs: monthTxs,
      todayTxs: todayTxs,
      todaySpend: todaySpend,
      todayIncome: todayIncome,
      weekSpend: weekSpend,
      weekIncome: weekIncome,
      monthIncome: monthIncome,
      monthExpense: monthExpense,
      monthCategoryBreakdown: monthCategoryBreakdown,
      budgetItems: budgetItems,
      liquidBalance: liquid,
    );
  }

  static String _fold(String s) {
    const src =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
    const dst =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
    final lower = s.toLowerCase();
    final sb = StringBuffer();
    for (var i = 0; i < lower.length; i++) {
      final idx = src.indexOf(lower[i]);
      sb.write(idx >= 0 ? dst[idx] : lower[i]);
    }
    return sb.toString();
  }

  static Ai3Reply _buildLocalFallback({
    required String message,
    required FinancialEngine3Snapshot snap,
    required FamilyFairSplitReport split,
    required List<Wallet> wallets,
    required List<Category> categories,
    required List<TransactionModel> transactions,
    required List<TransactionModel> monthTxs,
    required List<TransactionModel> todayTxs,
    required int todaySpend,
    required int todayIncome,
    required int weekSpend,
    required int weekIncome,
    required int monthIncome,
    required int monthExpense,
    required List<Map<String, Object>> monthCategoryBreakdown,
    required List<Map<String, Object>> budgetItems,
    required int liquidBalance,
  }) {
    final memory = AiMemory3(transactions);
    final parsed = AiMemory3.parseQuickCommand(
      message,
      wallets: wallets,
      categories: categories,
      memory: memory,
    );
    if (parsed.kind == 'transaction' &&
        parsed.amount != null &&
        !message.trim().endsWith('?')) {
      return Ai3Reply(
        provider: 'local_engine',
        model: 'finora-engine-3',
        text:
            'Đã nhận diện nhanh ${parsed.type == 'income' ? 'Thu nhập' : 'Chi tiêu'} ${formatVND(parsed.amount!)}${parsed.merchantName != null ? ' tại ${parsed.merchantName}' : ''}. Chạm xác nhận để ghi sổ.',
        drafts: [parsed],
        followUps: const [
          'Hôm nay còn chi an toàn bao nhiêu?',
          'Nên quẹt thẻ tín dụng nào hôm nay?',
        ],
      );
    }

    final norm = _fold(message);

    if (norm.contains('so du') ||
        norm.contains('cac vi') ||
        (norm.contains('vi') &&
            (norm.contains('bao nhieu') || norm.contains('tien')))) {
      final liquidLines = wallets
          .where((w) => !w.isCreditCard)
          .map((w) => '• ${w.name} (${w.ownerName}): ${formatVND(w.balance)}')
          .join('\n');
      final cardLines = wallets
          .where((w) => w.isCreditCard)
          .map((w) =>
              '• Thẻ ${w.name}: dư nợ ${formatVND(w.currentDebt)} / ${formatVND(w.creditLimit)}')
          .join('\n');
      return Ai3Reply(
        provider: 'local_engine',
        model: 'finora-engine-3',
        text:
            'Số dư các ví hiện tại (Tổng khả dụng: ${formatVND(liquidBalance)}):\n'
            '${liquidLines.isNotEmpty ? liquidLines : '• Chưa có ví thanh toán.'}'
            '${cardLines.isNotEmpty ? '\n\nThẻ tín dụng:\n$cardLines' : ''}',
        followUps: const [
          'Hôm nay tôi tiêu bao nhiêu?',
          'Nên quẹt thẻ tín dụng nào hôm nay?',
        ],
      );
    }

    if (norm.contains('hom nay') &&
        !norm.contains('an toan') &&
        !norm.contains('quet') &&
        !norm.contains('du bao')) {
      final txLines = todayTxs
          .take(8)
          .map((t) =>
              '• ${t.merchantName ?? t.note ?? t.categoryName ?? 'Giao dịch'}: ${t.type == 'income' ? '+' : '-'}${formatVND(t.amount)}')
          .join('\n');
      return Ai3Reply(
        provider: 'local_engine',
        model: 'finora-engine-3',
        text: 'Chi tiêu hôm nay:\n'
            '• Tổng chi: ${formatVND(todaySpend)} • Tổng thu: ${formatVND(todayIncome)}\n'
            '• Hạn mức an toàn hôm nay: ${formatVND(snap.safeToSpend.safeToSpendToday)}/ngày\n'
            '${txLines.isNotEmpty ? '\nChi tiết (${todayTxs.length} giao dịch):\n$txLines' : '• Chưa có giao dịch nào trong hôm nay.'}',
        followUps: const [
          'Phân tích chi tiêu tuần này',
          'Số dư các ví hiện tại',
        ],
      );
    }

    if (norm.contains('tuan nay')) {
      return Ai3Reply(
        provider: 'local_engine',
        model: 'finora-engine-3',
        text: 'Phân tích chi tiêu tuần này:\n'
            '• Tổng chi tuần này: ${formatVND(weekSpend)} • Tổng thu: ${formatVND(weekIncome)}\n'
            '• Luỹ kế chi tháng này: ${formatVND(monthExpense)} (tốc độ ${formatVND(snap.safeToSpend.dailyBurnRate)}/ngày)\n'
            '• Chi an toàn hôm nay: ${formatVND(snap.safeToSpend.safeToSpendToday)}/ngày.',
        followUps: const [
          'Cơ cấu chi tiêu tháng này',
          'Dự báo dòng tiền 30 ngày tới',
        ],
      );
    }

    if (norm.contains('ngan sach') || norm.contains('vuot muc')) {
      final lines = budgetItems
          .take(8)
          .map((b) =>
              '• ${b['categoryName']}: ${formatVND(b['spent'] as int)} / ${formatVND(b['limitAmount'] as int)} (${b['usagePercent']}%)')
          .join('\n');
      return Ai3Reply(
        provider: 'local_engine',
        model: 'finora-engine-3',
        text: budgetItems.isNotEmpty
            ? 'Tình hình ngân sách tháng này:\n$lines'
            : 'Chưa thiết lập ngân sách danh mục cho tháng này. Tổng chi tháng này là ${formatVND(monthExpense)}, hạn mức an toàn ${formatVND(snap.safeToSpend.safeToSpendToday)}/ngày.',
        followUps: const [
          'Cơ cấu chi tiêu tháng này',
          'Hôm nay còn chi an toàn bao nhiêu?',
        ],
      );
    }

    if (norm.contains('the') &&
        (norm.contains('quet') ||
            norm.contains('mien lai') ||
            norm.contains('han muc') ||
            norm.contains('no'))) {
      final ci = snap.creditIntelligence;
      final best = ci.bestCardToSwipeToday;
      return Ai3Reply(
        provider: 'local_engine',
        model: 'finora-engine-3',
        text: ci.cards.isNotEmpty
            ? 'Tư vấn thẻ tín dụng:\n'
                '${best != null ? '• Ưu tiên quẹt hôm nay: ${best.walletName} (miễn lãi ${best.gracePeriodDaysIfSwipedToday} ngày)\n' : ''}'
                '• Tổng dư nợ thẻ: ${formatVND(ci.totalDebt)} / ${formatVND(ci.totalLimit)} (${ci.overallUtilizationPercent}% hạn mức).'
            : 'Bạn chưa có thẻ tín dụng nào trong sổ.',
        followUps: const [
          'Hôm nay còn chi an toàn bao nhiêu?',
          'Dự báo dòng tiền 30 ngày tới',
        ],
      );
    }

    if (norm.contains('co cau') ||
        norm.contains('danh muc') ||
        norm.contains('an uong') ||
        norm.contains('nhieu nhat')) {
      final lines = monthCategoryBreakdown
          .take(6)
          .map((c) =>
              '• ${c['category']}: ${formatVND(c['amount'] as int)} (${c['percent']}%)')
          .join('\n');
      return Ai3Reply(
        provider: 'local_engine',
        model: 'finora-engine-3',
        text: monthCategoryBreakdown.isNotEmpty
            ? 'Cơ cấu chi tiêu tháng này (Tổng ${formatVND(monthExpense)}):\n$lines'
            : 'Tháng này chưa có giao dịch chi tiêu nào theo danh mục.',
        followUps: const [
          'Tình hình ngân sách tháng này',
          'Khoản chi nào đang tăng bất thường?',
        ],
      );
    }

    if (norm.contains('vo') ||
        norm.contains('chong') ||
        norm.contains('gia dinh') ||
        norm.contains('chia')) {
      final lines = split.members
          .map((m) =>
              '• ${m.displayName}: đã chi chung ${formatVND(m.sharedExpensePaid)} (phần chia: ${formatVND(m.fairShareTarget)})')
          .join('\n');
      final settle = split.transfers.isNotEmpty
          ? '\n• Đề xuất tất toán: ${split.transfers.first.fromName} chuyển ${split.transfers.first.toName} ${formatVND(split.transfers.first.amount)}.'
          : '\n• Chi tiêu chung hiện đang cân bằng.';
      return Ai3Reply(
        provider: 'local_engine',
        model: 'finora-engine-3',
        text:
            'Tình hình tài chính gia đình tháng này (Tổng chi chung ${formatVND(split.totalSharedExpense)}):\n$lines$settle',
        followUps: const [
          'Số dư các ví hiện tại',
          'Cơ cấu chi tiêu tháng này',
        ],
      );
    }

    if (norm.contains('an toan') || norm.contains('chi duoc')) {
      return Ai3Reply(
        provider: 'local_engine',
        model: 'finora-engine-3',
        text:
            'Hạn mức chi an toàn hôm nay: ${formatVND(snap.safeToSpend.safeToSpendToday)}/ngày '
            '(còn ${snap.safeToSpend.remainingDaysInMonth} ngày trong tháng, mục tiêu tiết kiệm ${formatVND(snap.safeToSpend.savingsTarget)}).\n'
            '• Tốc độ chi hiện tại: ${formatVND(snap.safeToSpend.dailyBurnRate)}/ngày • Chi tháng này: ${formatVND(monthExpense)}.',
        followUps: const [
          'Dự báo dòng tiền 30 ngày tới',
          'Số dư các ví hiện tại',
        ],
      );
    }

    if (norm.contains('du bao') ||
        norm.contains('30 ngay') ||
        norm.contains('dong tien')) {
      return Ai3Reply(
        provider: 'local_engine',
        model: 'finora-engine-3',
        text: 'Dự báo dòng tiền 30 ngày tới:\n'
            '• Số dư khả dụng hiện tại: ${formatVND(snap.forecast30d.startingLiquidBalance)}\n'
            '• Tốc độ chi trung bình: ${formatVND(snap.forecast30d.dailyBurnRate)}/ngày\n'
            '• Điểm đáy dự kiến: ${formatVND(snap.forecast30d.lowestBalance)} • Cuối 30 ngày: ${formatVND(snap.forecast30d.projectedEndBalance)}.',
        followUps: const [
          'Nên quẹt thẻ tín dụng nào hôm nay?',
          'Số dư các ví hiện tại',
        ],
      );
    }

    // Deep actionable cost-cutting & optimization plan (fixes generic fallback!)
    if (norm.contains('toi uu') ||
        norm.contains('cat giam') ||
        norm.contains('tiet kiem') ||
        norm.contains('boi chi') ||
        norm.contains('goi y')) {
      final netFlow = monthIncome - monthExpense;
      final isDeficit = netFlow < 0;
      final top4 = monthCategoryBreakdown.take(4).toList();
      final catLines = top4
          .map((c) =>
              '• **${c['category']}**: **${formatVND(c['amount'] as int)}** (${c['percent']}% tổng chi)')
          .join('\n');

      final biggestTxs = monthTxs
          .where((t) =>
              WalletRepository.normalizeTransactionType(t.type) == 'expense')
          .toList()
        ..sort((a, b) => b.amount.compareTo(a.amount));
      final bigLines = biggestTxs
          .take(3)
          .map((t) =>
              '• ${t.note?.trim().isNotEmpty == true ? t.note!.trim() : (t.categoryName ?? 'Khoản chi')}: **${formatVND(t.amount)}** (${t.categoryName ?? 'Khác'})')
          .join('\n');

      final cutActions = <String>[];
      int projectedSave = 0;
      for (var i = 0; i < top4.length && i < 3; i++) {
        final cName = top4[i]['category'] as String;
        final cAmt = top4[i]['amount'] as int;
        final pct = i == 0 ? 20 : 15;
        final save = (cAmt * pct / 100).round();
        projectedSave += save;
        cutActions.add(
            '• Giảm **$pct%** nhóm **$cName** → tiết kiệm ngay **${formatVND(save)}**');
      }

      final overBudgets = budgetItems
          .where((b) => (b['usagePercent'] as int? ?? 0) >= 90)
          .take(3)
          .map((b) =>
              '${b['categoryName']} (${b['usagePercent']}%)')
          .toList();

      return Ai3Reply(
        provider: 'local_engine',
        model: 'finora-advisor-3.1',
        text:
            '**Phân tích & Kế hoạch tối ưu chi tiêu tháng này**\n'
            '${isDeficit ? '⚠️ Đang bội chi **${formatVND(netFlow.abs())}** (Thu **${formatVND(monthIncome)}** vs Chi **${formatVND(monthExpense)}**) nên hạn mức chi an toàn hôm nay tạm về **0 ₫/ngày**.' : '✅ Dòng tiền dương **+${formatVND(netFlow)}** (Thu **${formatVND(monthIncome)}** · Chi **${formatVND(monthExpense)}**).'}\n\n'
            '**1. Top nhóm chi chiếm tỷ trọng lớn nhất:**\n'
            '${catLines.isNotEmpty ? catLines : '• Chưa có dữ liệu danh mục tháng này.'}\n\n'
            '${bigLines.isNotEmpty ? '**2. 3 khoản chi đơn lẻ lớn nhất:**\n$bigLines\n\n' : ''}'
            '**3. Gợi ý cắt giảm cụ thể (tiết kiệm dự kiến ~${formatVND(projectedSave)}/tháng):**\n'
            '${cutActions.isNotEmpty ? cutActions.join('\n') : '• Đặt ngân sách tối đa cho 3 nhóm chi chính.'}'
            '${overBudgets.isNotEmpty ? '\n• Ưu tiên hãm phanh các ngân sách sắp/đã vượt: **${overBudgets.join(', ')}**.' : ''}',
        followUps: const [
          'Liệt kê khoản chi lớn nhất',
          'So sánh với tháng trước',
          'Đánh giá sức khỏe tài chính',
        ],
      );
    }

    // List largest individual transactions this month
    if (norm.contains('liet ke') ||
        norm.contains('tung khoan') ||
        norm.contains('lon nhat')) {
      final biggestTxs = monthTxs
          .where((t) =>
              WalletRepository.normalizeTransactionType(t.type) == 'expense')
          .toList()
        ..sort((a, b) => b.amount.compareTo(a.amount));
      final lines = biggestTxs.take(8).map((t) {
        final d = DateTime.fromMillisecondsSinceEpoch(t.date);
        final dd = '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
        return '• [$dd] **${t.note?.trim().isNotEmpty == true ? t.note!.trim() : (t.categoryName ?? 'Chi tiêu')}**: **${formatVND(t.amount)}** (${t.categoryName ?? 'Khác'}${t.walletName != null ? ' · ${t.walletName}' : ''})';
      }).join('\n');
      return Ai3Reply(
        provider: 'local_engine',
        model: 'finora-advisor-3.1',
        text:
            '**Top ${biggestTxs.take(8).length} khoản chi lớn nhất tháng này** (Tổng chi ròng: **${formatVND(monthExpense)}**):\n'
            '${lines.isNotEmpty ? lines : '• Tháng này chưa phát sinh khoản chi nào.'}',
        followUps: const [
          'Gợi ý cắt giảm chi tiêu',
          'So sánh với tháng trước',
        ],
      );
    }

    // Compare with previous month
    if (norm.contains('thang truoc') || norm.contains('so sanh')) {
      final now = DateTime.now();
      final prevStart = DateTime(now.year, now.month - 1, 1).millisecondsSinceEpoch;
      final curStart = DateTime(now.year, now.month, 1).millisecondsSinceEpoch;
      final prevTxs = transactions
          .where((t) => t.date >= prevStart && t.date < curStart)
          .toList();
      final prevExp = (prevTxs
                  .where((t) =>
                      WalletRepository.normalizeTransactionType(t.type) ==
                      'expense')
                  .fold<int>(0, (s, t) => s + t.amount) -
              prevTxs
                  .where((t) =>
                      WalletRepository.normalizeTransactionType(t.type) ==
                      'refund')
                  .fold<int>(0, (s, t) => s + t.amount))
          .clamp(0, 1 << 62);
      final diff = monthExpense - prevExp;
      final pct = prevExp > 0 ? ((diff / prevExp) * 100).round() : 0;
      return Ai3Reply(
        provider: 'local_engine',
        model: 'finora-advisor-3.1',
        text: '**So sánh chi tiêu tháng này với tháng trước:**\n'
            '• Tháng này: **${formatVND(monthExpense)}** · Tháng trước: **${formatVND(prevExp)}**\n'
            '• Biến động: **${diff >= 0 ? '+${formatVND(diff)}' : '-${formatVND(diff.abs())}'}** (${prevExp > 0 ? '${diff >= 0 ? '+' : ''}$pct%' : 'chưa có mốc tháng trước'})\n'
            '• ${diff > 0 ? 'Chi tiêu đang tăng — nên rà soát 2 nhóm chi dẫn đầu để cắt giảm sớm.' : 'Bạn đang kiểm soát chi tiêu tốt hơn tháng trước!'}',
        followUps: const [
          'Gợi ý cắt giảm chi tiêu',
          'Liệt kê khoản chi lớn nhất',
        ],
      );
    }

    // Financial Health Score & Runway assessment
    if (norm.contains('suc khoe') || norm.contains('danh gia')) {
      final runway = monthExpense > 0
          ? (liquidBalance / monthExpense).clamp(0.0, 24.0)
          : 12.0;
      final saveRate = monthIncome > 0
          ? (((monthIncome - monthExpense) / monthIncome) * 100).round()
          : 0;
      final ci = snap.creditIntelligence;
      final verdict = runway >= 6 && saveRate >= 20
          ? 'Rất khoẻ mạnh'
          : (runway >= 3 && saveRate >= 0
              ? 'Ổn định — nên tăng quỹ tiết kiệm'
              : 'Cần cân đối lại dòng tiền ngay');
      return Ai3Reply(
        provider: 'local_engine',
        model: 'finora-advisor-3.1',
        text: '**Đánh giá sức khỏe tài chính: $verdict**\n'
            '• Quỹ dự phòng khả dụng: **${formatVND(liquidBalance)}** (~**${runway.toStringAsFixed(1)} tháng** chi tiêu)\n'
            '• Tỷ lệ tiết kiệm tháng này: **$saveRate%** (Thu **${formatVND(monthIncome)}** · Chi **${formatVND(monthExpense)}**)\n'
            '• Hạn mức thẻ tín dụng đang dùng: **${ci.overallUtilizationPercent}%** (Dư nợ **${formatVND(ci.totalDebt)}**)\n\n'
            '👉 **Khuyến nghị**: ${saveRate < 0 ? 'Cắt giảm ngay ${formatVND((monthExpense - monthIncome).abs())} ở các nhóm chi không thiết yếu để ngừng âm dòng tiền.' : 'Duy trì tối thiểu 6 tháng quỹ dự phòng và giữ tỷ lệ dùng thẻ dưới 30%.'}',
        followUps: const [
          'Gợi ý cắt giảm chi tiêu',
          'Số dư các ví hiện tại',
        ],
      );
    }

    final lines = snap.pulseInsights
        .take(3)
        .map((i) => '• ${i.title}: ${i.body}')
        .join('\n');

    return Ai3Reply(
      provider: 'local_engine',
      model: 'finora-engine-3',
      text:
          'Phân tích trực tiếp FINORA 3.0 (Khả dụng ${formatVND(liquidBalance)} • Chi tháng này ${formatVND(monthExpense)}):\n$lines',
      followUps: const [
        'Hôm nay tôi tiêu bao nhiêu?',
        'Số dư các ví hiện tại',
        'Nên quẹt thẻ tín dụng nào hôm nay?',
      ],
    );
  }
}
