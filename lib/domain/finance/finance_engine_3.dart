import 'dart:math' as math;
import '../../data/models/transaction.dart';
import '../../data/models/wallet.dart';

/// FINORA 3.0 — Unified Financial Intelligence Engine (Flutter)
/// Exact mathematical parity with `web/src/lib/financeEngine3.ts`.

enum WalletVisibility {
  privateOnly('private'),
  sharedSummary('shared_summary'),
  sharedFull('shared_full');

  final String value;
  const WalletVisibility(this.value);

  static WalletVisibility fromRaw(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'private':
        return WalletVisibility.privateOnly;
      case 'shared_summary':
        return WalletVisibility.sharedSummary;
      default:
        return WalletVisibility.sharedFull;
    }
  }

  String get displayLabel {
    switch (this) {
      case WalletVisibility.privateOnly:
        return 'Riêng tư';
      case WalletVisibility.sharedSummary:
        return 'Chia sẻ tóm tắt';
      case WalletVisibility.sharedFull:
        return 'Chia sẻ đầy đủ';
    }
  }
}

class SafeToSpendReport {
  final int monthlyIncome;
  final int monthlyExpense;
  final int fixedObligations;
  final int savingsTarget;
  final int remainingBudget;
  final int remainingDaysInMonth;
  final int safeToSpendToday;
  final int dailyBurnRate;
  final int projectedMonthEndNet;
  final String status; // 'comfortable' | 'on_track' | 'tight' | 'over_budget'

  const SafeToSpendReport({
    required this.monthlyIncome,
    required this.monthlyExpense,
    required this.fixedObligations,
    required this.savingsTarget,
    required this.remainingBudget,
    required this.remainingDaysInMonth,
    required this.safeToSpendToday,
    required this.dailyBurnRate,
    required this.projectedMonthEndNet,
    required this.status,
  });
}

class ForecastPoint {
  final int dayOffset;
  final int dateMs;
  final int projectedBalance;
  final String? eventLabel;

  const ForecastPoint({
    required this.dayOffset,
    required this.dateMs,
    required this.projectedBalance,
    this.eventLabel,
  });
}

class CashflowForecast30d {
  final int startingLiquidBalance;
  final int dailyBurnRate;
  final int projectedEndBalance;
  final int lowestBalance;
  final int lowestBalanceDateMs;
  final String deficitRisk; // 'none' | 'watch' | 'high'
  final List<ForecastPoint> points;

  const CashflowForecast30d({
    required this.startingLiquidBalance,
    required this.dailyBurnRate,
    required this.projectedEndBalance,
    required this.lowestBalance,
    required this.lowestBalanceDateMs,
    required this.deficitRisk,
    required this.points,
  });
}

class CreditCardInsight {
  final String walletId;
  final String walletName;
  final String? bankCode;
  final int currentDebt;
  final int creditLimit;
  final int availableCredit;
  final double utilizationPercent;
  final int statementDay;
  final int paymentDueDay;
  final int daysUntilDue;
  final int gracePeriodDaysIfSwipedToday;
  final String healthTier; // 'optimal' | 'moderate' | 'high' | 'critical'

  const CreditCardInsight({
    required this.walletId,
    required this.walletName,
    this.bankCode,
    required this.currentDebt,
    required this.creditLimit,
    required this.availableCredit,
    required this.utilizationPercent,
    required this.statementDay,
    required this.paymentDueDay,
    required this.daysUntilDue,
    required this.gracePeriodDaysIfSwipedToday,
    required this.healthTier,
  });
}

class CreditCardIntelligence {
  final int totalDebt;
  final int totalLimit;
  final double overallUtilizationPercent;
  final List<CreditCardInsight> cards;
  final CreditCardInsight? bestCardToSwipeToday;

  const CreditCardIntelligence({
    required this.totalDebt,
    required this.totalLimit,
    required this.overallUtilizationPercent,
    required this.cards,
    this.bestCardToSwipeToday,
  });
}

class RecurringBillItem {
  final String key;
  final String title;
  final String? categoryName;
  final String? merchantName;
  final int estimatedAmount;
  final int occurrences;
  final int lastDateMs;
  final int nextExpectedDateMs;
  final int annualizedCost;

  const RecurringBillItem({
    required this.key,
    required this.title,
    this.categoryName,
    this.merchantName,
    required this.estimatedAmount,
    required this.occurrences,
    required this.lastDateMs,
    required this.nextExpectedDateMs,
    required this.annualizedCost,
  });
}

class SpendingAnomaly {
  final String categoryKey;
  final String categoryName;
  final int currentMonthAmount;
  final int baselineAmount;
  final int deltaAmount;
  final int deltaPercent;
  final String severity; // 'watch' | 'alert'

  const SpendingAnomaly({
    required this.categoryKey,
    required this.categoryName,
    required this.currentMonthAmount,
    required this.baselineAmount,
    required this.deltaAmount,
    required this.deltaPercent,
    required this.severity,
  });
}

class MemberContributionInput {
  final String key;
  final String displayName;
  final int income;
  final int expense;
  final int sharedExpensePaid;

  const MemberContributionInput({
    required this.key,
    required this.displayName,
    required this.income,
    required this.expense,
    required this.sharedExpensePaid,
  });
}

class MemberContributionRow {
  final String memberKey;
  final String displayName;
  final int income;
  final int expense;
  final int sharedExpensePaid;
  final int fairShareTarget;
  final int netBalance;

  const MemberContributionRow({
    required this.memberKey,
    required this.displayName,
    required this.income,
    required this.expense,
    required this.sharedExpensePaid,
    required this.fairShareTarget,
    required this.netBalance,
  });
}

class MemberSettlementTransfer {
  final String fromKey;
  final String fromName;
  final String toKey;
  final String toName;
  final int amount;

  const MemberSettlementTransfer({
    required this.fromKey,
    required this.fromName,
    required this.toKey,
    required this.toName,
    required this.amount,
  });
}

class FamilyFairSplitReport {
  final String mode;
  final int totalSharedExpense;
  final List<MemberContributionRow> members;
  final List<MemberSettlementTransfer> transfers;

  const FamilyFairSplitReport({
    required this.mode,
    required this.totalSharedExpense,
    required this.members,
    required this.transfers,
  });
}

class AiPulseInsight {
  final String id;
  final String kind;
  final String severity; // 'positive' | 'info' | 'warning' | 'critical'
  final String title;
  final String body;
  final String? actionLabel;
  final String? actionRoute;

  const AiPulseInsight({
    required this.id,
    required this.kind,
    required this.severity,
    required this.title,
    required this.body,
    this.actionLabel,
    this.actionRoute,
  });
}

class FinancialEngine3Snapshot {
  final int computedAt;
  final SafeToSpendReport safeToSpend;
  final CashflowForecast30d forecast30d;
  final CreditCardIntelligence creditIntelligence;
  final List<RecurringBillItem> recurringBills;
  final List<SpendingAnomaly> anomalies;
  final List<AiPulseInsight> pulseInsights;

  const FinancialEngine3Snapshot({
    required this.computedAt,
    required this.safeToSpend,
    required this.forecast30d,
    required this.creditIntelligence,
    required this.recurringBills,
    required this.anomalies,
    required this.pulseInsights,
  });
}

class FinanceEngine3 {
  static bool _isExpense(TransactionModel tx) {
    final t = tx.type.trim().toLowerCase();
    return t == 'expense' || t == 'interest_expense';
  }

  static bool _isIncome(TransactionModel tx) {
    final t = tx.type.trim().toLowerCase();
    return t == 'income' || t == 'interest_income';
  }

  static int _clampDay(int year, int month, int day) {
    final lastDay = DateTime(year, month + 1, 0).day;
    return day.clamp(1, lastDay);
  }

  static int _daysBetween(DateTime from, DateTime to) {
    final a = DateTime.utc(from.year, from.month, from.day);
    final b = DateTime.utc(to.year, to.month, to.day);
    return b.difference(a).inDays;
  }

  static String _normalizeKey(String raw) {
    const diacritics =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ'
        'ÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴÈÉẸẺẼÊỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠÙÚỤỦŨƯỪỨỰỬỮỲÝỴỶỸĐ';
    const repl =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd'
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
    final buf = StringBuffer();
    for (final rune in raw.runes) {
      final ch = String.fromCharCode(rune);
      final i = diacritics.indexOf(ch);
      buf.write(i >= 0 ? repl[i] : ch.toLowerCase());
    }
    return buf
        .toString()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .trim()
        .split(' ')
        .where((s) => s.isNotEmpty)
        .take(3)
        .join('-');
  }

  static CreditCardIntelligence computeCreditCardIntelligence(
    List<Wallet> wallets, {
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final cards = <CreditCardInsight>[];

    for (final w in wallets.where((w) => w.isCreditCard)) {
      final debt = math.max(0, w.currentDebt);
      final limit = math.max(0, w.creditLimit);
      final available = math.max(0, limit - debt);
      final util = limit > 0 ? ((debt / limit) * 1000).round() / 10.0 : 0.0;
      final stmtDay = w.statementDay.clamp(1, 28);
      final dueDay = w.paymentDueDay.clamp(1, 28);

      var dueDate = DateTime(
        ref.year,
        ref.month,
        _clampDay(ref.year, ref.month, dueDay),
      );
      if (_daysBetween(ref, dueDate) < 0) {
        final nextMonth = DateTime(ref.year, ref.month + 1, 1);
        dueDate = DateTime(
          nextMonth.year,
          nextMonth.month,
          _clampDay(nextMonth.year, nextMonth.month, dueDay),
        );
      }
      final daysUntilDue = math.max(0, _daysBetween(ref, dueDate));

      var nextStmt = DateTime(
        ref.year,
        ref.month,
        _clampDay(ref.year, ref.month, stmtDay),
      );
      if (_daysBetween(ref, nextStmt) <= 0) {
        final nm = DateTime(ref.year, ref.month + 1, 1);
        nextStmt = DateTime(
          nm.year,
          nm.month,
          _clampDay(nm.year, nm.month, stmtDay),
        );
      }
      final swipeDueMonthDate = dueDay <= stmtDay
          ? DateTime(nextStmt.year, nextStmt.month + 1, 1)
          : DateTime(nextStmt.year, nextStmt.month, 1);
      final swipeDueDate = DateTime(
        swipeDueMonthDate.year,
        swipeDueMonthDate.month,
        _clampDay(swipeDueMonthDate.year, swipeDueMonthDate.month, dueDay),
      );
      final graceDays = _daysBetween(ref, swipeDueDate).clamp(15, 60);

      final tier = util >= 80
          ? 'critical'
          : util >= 50
              ? 'high'
              : util >= 30
                  ? 'moderate'
                  : 'optimal';

      cards.add(CreditCardInsight(
        walletId: w.id,
        walletName: w.name.isEmpty ? 'Thẻ tín dụng' : w.name,
        bankCode: w.bankCode,
        currentDebt: debt,
        creditLimit: limit,
        availableCredit: available,
        utilizationPercent: util,
        statementDay: stmtDay,
        paymentDueDay: dueDay,
        daysUntilDue: daysUntilDue,
        gracePeriodDaysIfSwipedToday: graceDays,
        healthTier: tier,
      ));
    }

    final totalDebt = cards.fold<int>(0, (s, c) => s + c.currentDebt);
    final totalLimit = cards.fold<int>(0, (s, c) => s + c.creditLimit);
    final overallUtil = totalLimit > 0
        ? ((totalDebt / totalLimit) * 1000).round() / 10.0
        : 0.0;

    final eligible = cards
        .where((c) => c.creditLimit > 0 && c.utilizationPercent < 75)
        .toList()
      ..sort((a, b) {
        final cmp = b.gracePeriodDaysIfSwipedToday
            .compareTo(a.gracePeriodDaysIfSwipedToday);
        if (cmp != 0) return cmp;
        return a.utilizationPercent.compareTo(b.utilizationPercent);
      });

    return CreditCardIntelligence(
      totalDebt: totalDebt,
      totalLimit: totalLimit,
      overallUtilizationPercent: overallUtil,
      cards: cards,
      bestCardToSwipeToday: eligible.isNotEmpty ? eligible.first : null,
    );
  }

  static List<RecurringBillItem> detectRecurringBills(
    List<TransactionModel> transactions, {
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final cutoffMs = ref.millisecondsSinceEpoch - 190 * 86400000;
    final groups = <String, List<TransactionModel>>{};

    for (final tx in transactions) {
      if (!_isExpense(tx)) continue;
      if (tx.amount < 20000 || tx.date < cutoffMs) continue;
      final rawTitle =
          (tx.merchantName ?? tx.note ?? tx.categoryName ?? '').trim();
      if (rawTitle.isEmpty) continue;
      final key = _normalizeKey(rawTitle);
      if (key.length < 3) continue;
      groups.putIfAbsent(key, () => []).add(tx);
    }

    final results = <RecurringBillItem>[];
    for (final entry in groups.entries) {
      final items = entry.value;
      final months = <String>{};
      for (final tx in items) {
        final d = DateTime.fromMillisecondsSinceEpoch(tx.date);
        months.add('${d.year}-${d.month}');
      }
      if (months.length < 2) continue;

      final sorted = [...items]..sort((a, b) => a.date.compareTo(b.date));
      final avg =
          sorted.fold<int>(0, (s, x) => s + x.amount) / sorted.length;
      final consistent = sorted.every(
        (x) => (x.amount - avg).abs() / math.max(1, avg) <= 0.18,
      );
      if (!consistent) continue;

      final latest = sorted.last;
      final est = avg.round();
      results.add(RecurringBillItem(
        key: entry.key,
        title: (latest.merchantName?.trim().isNotEmpty == true
                ? latest.merchantName!
                : (latest.note?.trim().isNotEmpty == true
                    ? latest.note!
                    : (latest.categoryName ?? 'Định kỳ')))
            .trim(),
        categoryName: latest.categoryName,
        merchantName: latest.merchantName,
        estimatedAmount: est,
        occurrences: months.length,
        lastDateMs: latest.date,
        nextExpectedDateMs: latest.date + 30 * 86400000,
        annualizedCost: est * 12,
      ));
    }

    results.sort((a, b) => b.estimatedAmount.compareTo(a.estimatedAmount));
    return results.take(12).toList();
  }

  static List<SpendingAnomaly> detectSpendingAnomalies(
    List<TransactionModel> transactions, {
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final curTotal = <String, int>{};
    final catNames = <String, String>{};
    final histByCatMonth = <String, Map<String, int>>{};

    for (final tx in transactions) {
      if (!_isExpense(tx) || tx.amount <= 0 || tx.date <= 0) continue;
      final d = DateTime.fromMillisecondsSinceEpoch(tx.date);
      final monthsDiff = (ref.year - d.year) * 12 + (ref.month - d.month);
      if (monthsDiff < 0 || monthsDiff > 3) continue;

      final name = (tx.categoryName?.trim().isNotEmpty == true
              ? tx.categoryName!
              : (tx.categoryId?.trim().isNotEmpty == true
                  ? tx.categoryId!
                  : 'Khác'))
          .trim();
      final key = name.toLowerCase();
      catNames[key] = name;

      if (monthsDiff == 0) {
        curTotal[key] = (curTotal[key] ?? 0) + tx.amount;
      } else {
        final mKey = '${d.year}-${d.month}';
        final mMap = histByCatMonth.putIfAbsent(key, () => <String, int>{});
        mMap[mKey] = (mMap[mKey] ?? 0) + tx.amount;
      }
    }

    final anomalies = <SpendingAnomaly>[];
    for (final entry in curTotal.entries) {
      final hist = histByCatMonth[entry.key];
      if (hist == null || hist.isEmpty) continue;
      final vals = hist.values.toList()..sort();
      final baseline = vals[vals.length ~/ 2];
      if (baseline <= 0) continue;
      final delta = entry.value - baseline;
      final pct = ((delta / baseline) * 100).round();
      if (pct >= 35 && delta >= 300000) {
        anomalies.add(SpendingAnomaly(
          categoryKey: entry.key,
          categoryName: catNames[entry.key] ?? entry.key,
          currentMonthAmount: entry.value,
          baselineAmount: baseline,
          deltaAmount: delta,
          deltaPercent: pct,
          severity: (pct >= 70 || delta >= 2000000) ? 'alert' : 'watch',
        ));
      }
    }

    anomalies.sort((a, b) => b.deltaAmount.compareTo(a.deltaAmount));
    return anomalies.take(6).toList();
  }

  static SafeToSpendReport computeSafeToSpend(
    List<TransactionModel> transactions,
    CreditCardIntelligence creditIntel,
    List<RecurringBillItem> recurringBills, {
    DateTime? now,
    double savingsTargetRate = 0.2,
  }) {
    final ref = now ?? DateTime.now();
    final daysInMonth = DateTime(ref.year, ref.month + 1, 0).day;
    final currentDay = math.max(1, ref.day);
    final remainingDays = math.max(1, daysInMonth - currentDay + 1);

    var monthlyIncome = 0;
    var monthlyExpense = 0;
    for (final tx in transactions) {
      if (tx.date <= 0) continue;
      final d = DateTime.fromMillisecondsSinceEpoch(tx.date);
      if (d.year != ref.year || d.month != ref.month) continue;
      if (_isIncome(tx)) monthlyIncome += tx.amount;
      if (_isExpense(tx)) monthlyExpense += tx.amount;
    }

    final upcomingBills = recurringBills.where((b) {
      final d = DateTime.fromMillisecondsSinceEpoch(b.nextExpectedDateMs);
      return d.year == ref.year &&
          d.month == ref.month &&
          b.nextExpectedDateMs >= ref.millisecondsSinceEpoch;
    }).fold<int>(0, (s, b) => s + b.estimatedAmount);

    final upcomingCardDue = creditIntel.cards
        .where((c) => c.currentDebt > 0 && c.daysUntilDue <= remainingDays)
        .fold<int>(0, (s, c) => s + c.currentDebt);

    final fixedObligations = upcomingBills + (upcomingCardDue * 0.2).round();
    final savingsTarget =
        (monthlyIncome * savingsTargetRate.clamp(0.0, 0.6)).round();
    final spendablePool = monthlyIncome - savingsTarget - upcomingBills;
    final remainingBudget = spendablePool - monthlyExpense;
    final safeToSpendToday = math.max(0, (remainingBudget / remainingDays).round());
    final dailyBurnRate = (monthlyExpense / currentDay).round();
    final projectedMonthEndNet = monthlyIncome - dailyBurnRate * daysInMonth;

    String status = 'on_track';
    if (monthlyIncome <= 0 && monthlyExpense > 0) {
      status = 'tight';
    } else if (remainingBudget < 0) {
      status = 'over_budget';
    } else if (safeToSpendToday >= (dailyBurnRate * 1.15).round()) {
      status = 'comfortable';
    } else if (safeToSpendToday < (dailyBurnRate * 0.8).round()) {
      status = 'tight';
    }

    return SafeToSpendReport(
      monthlyIncome: monthlyIncome,
      monthlyExpense: monthlyExpense,
      fixedObligations: fixedObligations,
      savingsTarget: savingsTarget,
      remainingBudget: remainingBudget,
      remainingDaysInMonth: remainingDays,
      safeToSpendToday: safeToSpendToday,
      dailyBurnRate: dailyBurnRate,
      projectedMonthEndNet: projectedMonthEndNet,
      status: status,
    );
  }

  static CashflowForecast30d computeCashflowForecast30d(
    List<Wallet> wallets,
    List<TransactionModel> transactions,
    CreditCardIntelligence creditIntel,
    List<RecurringBillItem> recurringBills, {
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final startLiquid = wallets
        .where((w) => !w.isCreditCard)
        .fold<int>(0, (s, w) => s + w.balance);

    final thirtyAgo = ref.millisecondsSinceEpoch - 30 * 86400000;
    var last30Exp = 0;
    for (final tx in transactions) {
      if (!_isExpense(tx)) continue;
      if (tx.date >= thirtyAgo && tx.date <= ref.millisecondsSinceEpoch) {
        last30Exp += tx.amount;
      }
    }
    final dailyBurn = (last30Exp / 30).round();

    final points = <ForecastPoint>[];
    var running = startLiquid;
    var lowest = running;
    var lowestMs = ref.millisecondsSinceEpoch;

    for (var day = 0; day <= 30; day++) {
      final dMs = ref.millisecondsSinceEpoch + day * 86400000;
      String? eventLabel;
      if (day > 0) {
        running -= dailyBurn;
        for (final c in creditIntel.cards) {
          if (c.currentDebt > 0 && c.daysUntilDue == day) {
            running -= c.currentDebt;
            eventLabel = 'Đáo hạn ${c.walletName}';
          }
        }
        for (final b in recurringBills) {
          final diffDays =
              ((b.nextExpectedDateMs - ref.millisecondsSinceEpoch) / 86400000)
                  .round();
          if (diffDays == day) {
            running -= b.estimatedAmount;
            eventLabel = eventLabel != null
                ? '$eventLabel • ${b.title}'
                : 'Định kỳ ${b.title}';
          }
        }
      }
      if (running < lowest) {
        lowest = running;
        lowestMs = dMs;
      }
      if (day == 0 ||
          day == 7 ||
          day == 14 ||
          day == 21 ||
          day == 30 ||
          eventLabel != null) {
        points.add(ForecastPoint(
          dayOffset: day,
          dateMs: dMs,
          projectedBalance: running,
          eventLabel: eventLabel,
        ));
      }
    }

    final risk = lowest < 0
        ? 'high'
        : lowest < dailyBurn * 7
            ? 'watch'
            : 'none';

    return CashflowForecast30d(
      startingLiquidBalance: startLiquid,
      dailyBurnRate: dailyBurn,
      projectedEndBalance: running,
      lowestBalance: lowest,
      lowestBalanceDateMs: lowestMs,
      deficitRisk: risk,
      points: points,
    );
  }

  static FamilyFairSplitReport computeFamilyFairSplit(
    List<MemberContributionInput> members, {
    String mode = 'equal',
  }) {
    if (members.isEmpty) {
      return FamilyFairSplitReport(
        mode: mode,
        totalSharedExpense: 0,
        members: const [],
        transfers: const [],
      );
    }
    final totalShared =
        members.fold<int>(0, (s, m) => s + math.max(0, m.sharedExpensePaid));
    final totalIncome =
        members.fold<int>(0, (s, m) => s + math.max(0, m.income));
    final useProp = mode == 'proportional' && totalIncome > 0;

    final rows = members.map((m) {
      final ratio = useProp
          ? math.max(0, m.income) / totalIncome
          : 1.0 / members.length;
      final target = (totalShared * ratio).round();
      return MemberContributionRow(
        memberKey: m.key,
        displayName: m.displayName,
        income: m.income,
        expense: m.expense,
        sharedExpensePaid: m.sharedExpensePaid,
        fairShareTarget: target,
        netBalance: m.sharedExpensePaid - target,
      );
    }).toList();

    final debtors = rows
        .where((r) => r.netBalance < -1000)
        .map((r) => _MutableNode(r.memberKey, r.displayName, -r.netBalance))
        .toList()
      ..sort((a, b) => b.rem.compareTo(a.rem));
    final creditors = rows
        .where((r) => r.netBalance > 1000)
        .map((r) => _MutableNode(r.memberKey, r.displayName, r.netBalance))
        .toList()
      ..sort((a, b) => b.rem.compareTo(a.rem));

    final transfers = <MemberSettlementTransfer>[];
    var i = 0;
    var j = 0;
    while (i < debtors.length && j < creditors.length) {
      final pay = math.min(debtors[i].rem, creditors[j].rem);
      if (pay >= 1000) {
        transfers.add(MemberSettlementTransfer(
          fromKey: debtors[i].key,
          fromName: debtors[i].name,
          toKey: creditors[j].key,
          toName: creditors[j].name,
          amount: pay,
        ));
      }
      debtors[i].rem -= pay;
      creditors[j].rem -= pay;
      if (debtors[i].rem < 1000) i++;
      if (creditors[j].rem < 1000) j++;
    }

    return FamilyFairSplitReport(
      mode: useProp ? 'proportional' : 'equal',
      totalSharedExpense: totalShared,
      members: rows,
      transfers: transfers,
    );
  }

  static String _fmtShort(int n) {
    final abs = n.abs();
    if (abs >= 1000000000) return '${(n / 1000000000).toStringAsFixed(1)} tỷ';
    if (abs >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}tr';
    if (abs >= 1000) return '${(n / 1000).round()}k';
    return '$nđ';
  }

  static FinancialEngine3Snapshot buildSnapshot({
    required List<Wallet> wallets,
    required List<TransactionModel> transactions,
    DateTime? now,
    double savingsTargetRate = 0.2,
  }) {
    final ref = now ?? DateTime.now();
    final creditIntel = computeCreditCardIntelligence(wallets, now: ref);
    final recurring = detectRecurringBills(transactions, now: ref);
    final anomalies = detectSpendingAnomalies(transactions, now: ref);
    final safeToSpend = computeSafeToSpend(
      transactions,
      creditIntel,
      recurring,
      now: ref,
      savingsTargetRate: savingsTargetRate,
    );
    final forecast = computeCashflowForecast30d(
      wallets,
      transactions,
      creditIntel,
      recurring,
      now: ref,
    );

    final insights = <AiPulseInsight>[
      AiPulseInsight(
        id: 'safe-to-spend',
        kind: 'safe_to_spend',
        severity: safeToSpend.status == 'over_budget'
            ? 'critical'
            : safeToSpend.status == 'tight'
                ? 'warning'
                : 'positive',
        title: safeToSpend.status == 'over_budget'
            ? 'Đã vượt hạn mức chi an toàn tháng này'
            : 'Chi an toàn hôm nay: ${_fmtShort(safeToSpend.safeToSpendToday)}/ngày',
        body: safeToSpend.status == 'over_budget'
            ? 'Còn ${safeToSpend.remainingDaysInMonth} ngày hết tháng. Tốc độ chi hiện tại ${_fmtShort(safeToSpend.dailyBurnRate)}/ngày.'
            : 'Còn ${safeToSpend.remainingDaysInMonth} ngày để giữ mục tiêu tiết kiệm ${_fmtShort(safeToSpend.savingsTarget)}.',
        actionLabel: 'Xem ngân sách',
        actionRoute: '/budgets',
      ),
    ];

    final urgentCard = creditIntel.cards.cast<CreditCardInsight?>().firstWhere(
          (c) => c != null && c.currentDebt > 0 && c.daysUntilDue <= 7,
          orElse: () => null,
        );
    if (urgentCard != null) {
      insights.add(AiPulseInsight(
        id: 'credit-due-${urgentCard.walletId}',
        kind: 'credit_due',
        severity: urgentCard.daysUntilDue <= 3 ? 'critical' : 'warning',
        title:
            'Thẻ ${urgentCard.walletName} đến hạn sau ${urgentCard.daysUntilDue} ngày',
        body:
            'Cần giữ sẵn ${_fmtShort(urgentCard.currentDebt)} (đang dùng ${urgentCard.utilizationPercent}% hạn mức).',
        actionLabel: 'Trả nợ thẻ',
        actionRoute: '/wallets',
      ));
    } else if (creditIntel.bestCardToSwipeToday != null) {
      final best = creditIntel.bestCardToSwipeToday!;
      insights.add(AiPulseInsight(
        id: 'credit-best-${best.walletId}',
        kind: 'credit_due',
        severity: 'info',
        title: 'Gợi ý quẹt thẻ: ${best.walletName}',
        body:
            'Thanh toán hôm nay bằng ${best.walletName} được miễn lãi tới ${best.gracePeriodDaysIfSwipedToday} ngày.',
        actionLabel: 'Xem thẻ',
        actionRoute: '/wallets',
      ));
    }

    if (anomalies.isNotEmpty) {
      final top = anomalies.first;
      insights.add(AiPulseInsight(
        id: 'anomaly-${top.categoryKey}',
        kind: 'anomaly',
        severity: top.severity == 'alert' ? 'warning' : 'info',
        title:
            '${top.categoryName} tăng +${top.deltaPercent}% so với 3 tháng qua',
        body:
            'Tháng này đã chi ${_fmtShort(top.currentMonthAmount)} (trung bình ${_fmtShort(top.baselineAmount)}).',
        actionLabel: 'Phân tích chi tiết',
        actionRoute: '/reports',
      ));
    }

    if (forecast.deficitRisk != 'none') {
      insights.add(AiPulseInsight(
        id: 'forecast-risk',
        kind: 'forecast',
        severity: forecast.deficitRisk == 'high' ? 'critical' : 'warning',
        title: forecast.deficitRisk == 'high'
            ? 'Cảnh báo dòng tiền 30 ngày tới có thể âm'
            : 'Dòng tiền 30 ngày tới ở mức mỏng',
        body:
            'Điểm đáy dự báo ${_fmtShort(forecast.lowestBalance)} theo tốc độ chi ${_fmtShort(forecast.dailyBurnRate)}/ngày.',
        actionLabel: 'Xem dự báo',
        actionRoute: '/reports',
      ));
    }

    return FinancialEngine3Snapshot(
      computedAt: ref.millisecondsSinceEpoch,
      safeToSpend: safeToSpend,
      forecast30d: forecast,
      creditIntelligence: creditIntel,
      recurringBills: recurring,
      anomalies: anomalies,
      pulseInsights: insights,
    );
  }
}

class _MutableNode {
  final String key;
  final String name;
  int rem;
  _MutableNode(this.key, this.name, this.rem);
}
