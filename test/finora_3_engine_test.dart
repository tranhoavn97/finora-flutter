import 'package:flutter_test/flutter_test.dart';
import 'package:finora/data/models/category.dart';
import 'package:finora/data/models/transaction.dart';
import 'package:finora/data/models/wallet.dart';
import 'package:finora/data/services/ai_memory_3.dart';
import 'package:finora/domain/finance/finance_engine_3.dart';
import 'package:finora/domain/finance/sharing_engine_3.dart';

void main() {
  group('FINORA 3.0 Unified Financial Engine & Sharing Engine (Flutter)', () {
    final now = DateTime(2026, 11, 15, 10, 0, 0);

    final wallets = [
      const Wallet(id: 'w-vcb', name: 'VCB Chính', type: 'bank', bankCode: 'vcb', balance: 25000000, owner: 'husband', ownerUid: 'u1', visibility: 'shared_full'),
      const Wallet(id: 'w-priv', name: 'Ví Riêng Chồng', type: 'bank', bankCode: 'mbbank', balance: 10000000, owner: 'husband', ownerUid: 'u1', visibility: 'private'),
      const Wallet(id: 'w-sum', name: 'Tiết Kiệm Vợ', type: 'bank', bankCode: 'acb', balance: 50000000, owner: 'wife', ownerUid: 'u2', visibility: 'shared_summary'),
      const Wallet(id: 'c-tcb', name: 'TCB Platinum', type: 'credit_card', bankCode: 'tcb', currentDebt: 6000000, creditLimit: 30000000, statementDay: 20, paymentDueDay: 5, owner: 'husband', ownerUid: 'u1', visibility: 'shared_full'),
      const Wallet(id: 'c-vp', name: 'VPBank StepUp', type: 'credit_card', bankCode: 'vpb', currentDebt: 2000000, creditLimit: 20000000, statementDay: 14, paymentDueDay: 28, owner: 'wife', ownerUid: 'u2', visibility: 'shared_full'),
    ];

    final transactions = [
      TransactionModel(id: 't1', type: 'income', amount: 40000000, date: DateTime(2026, 11, 1).millisecondsSinceEpoch, walletId: 'w-vcb', owner: 'husband', categoryName: 'Lương'),
      TransactionModel(id: 't2', type: 'expense', amount: 4500000, date: DateTime(2026, 11, 5).millisecondsSinceEpoch, walletId: 'w-vcb', owner: 'husband', categoryName: 'Ăn uống', merchantName: 'Highlands Coffee'),
      TransactionModel(id: 't3', type: 'expense', amount: 1500000, date: DateTime(2026, 11, 10).millisecondsSinceEpoch, walletId: 'c-vp', owner: 'wife', categoryName: 'Mua sắm', merchantName: 'Shopee'),
      TransactionModel(id: 't4', type: 'expense', amount: 260000, date: DateTime(2026, 11, 12).millisecondsSinceEpoch, walletId: 'w-vcb', owner: 'husband', categoryName: 'Giải trí', merchantName: 'Netflix'),
      TransactionModel(id: 't5', type: 'expense', amount: 500000, date: DateTime(2026, 11, 11).millisecondsSinceEpoch, walletId: 'w-priv', owner: 'husband', categoryName: 'Cá nhân', note: 'Quà bí mật'),
      TransactionModel(id: 't6', type: 'expense', amount: 300000, date: DateTime(2026, 11, 13).millisecondsSinceEpoch, walletId: 'w-sum', owner: 'wife', categoryName: 'Cá nhân', note: 'Chi riêng'),
      TransactionModel(id: 'h1', type: 'expense', amount: 2000000, date: DateTime(2026, 10, 8).millisecondsSinceEpoch, walletId: 'w-vcb', owner: 'husband', categoryName: 'Ăn uống'),
      TransactionModel(id: 'h2', type: 'expense', amount: 2200000, date: DateTime(2026, 9, 8).millisecondsSinceEpoch, walletId: 'w-vcb', owner: 'husband', categoryName: 'Ăn uống'),
      TransactionModel(id: 'h3', type: 'expense', amount: 260000, date: DateTime(2026, 10, 12).millisecondsSinceEpoch, walletId: 'w-vcb', owner: 'husband', categoryName: 'Giải trí', merchantName: 'Netflix'),
      TransactionModel(id: 'h4', type: 'expense', amount: 260000, date: DateTime(2026, 9, 12).millisecondsSinceEpoch, walletId: 'w-vcb', owner: 'husband', categoryName: 'Giải trí', merchantName: 'Netflix'),
    ];

    test('matches Web calculations for Safe-to-Spend, Forecast, Credit Grace, Recurring & Anomalies', () {
      final snap = FinanceEngine3.buildSnapshot(
        wallets: wallets,
        transactions: transactions,
        now: now,
      );

      expect(snap.safeToSpend.monthlyIncome, 40000000);
      expect(snap.safeToSpend.monthlyExpense, 7060000);
      expect(snap.safeToSpend.remainingDaysInMonth, 16);
      expect(snap.safeToSpend.safeToSpendToday, greaterThan(1500000));

      expect(snap.creditIntelligence.totalDebt, 8000000);
      expect(snap.creditIntelligence.bestCardToSwipeToday?.walletId, 'c-vp');
      expect(snap.creditIntelligence.bestCardToSwipeToday?.gracePeriodDaysIfSwipedToday, 43);

      expect(snap.recurringBills.any((b) => b.title == 'Netflix' && b.occurrences == 3), isTrue);
      expect(snap.anomalies.any((a) => a.categoryName == 'Ăn uống' && a.deltaPercent >= 100), isTrue);
      expect(snap.forecast30d.points.length, greaterThanOrEqualTo(5));
      expect(snap.pulseInsights.length, greaterThanOrEqualTo(2));
    });

    test('enforces per-wallet granular visibility and computes Fair-Split identical to Web', () {
      final wifeWallets = SharingEngine3.filterWalletsForViewer(wallets, 'u2');
      expect(wifeWallets.map((w) => w.id), isNot(contains('w-priv')));
      expect(wifeWallets.map((w) => w.id), contains('w-vcb'));
      expect(wifeWallets.map((w) => w.id), contains('w-sum'));

      final husbandTxs = SharingEngine3.filterTransactionsForViewer(transactions, wallets, 'u1');
      expect(husbandTxs.map((t) => t.id), contains('t5'));
      expect(husbandTxs.map((t) => t.id), isNot(contains('t6')));

      final split = SharingEngine3.computeFamilySplitFromLedger(
        transactions: transactions,
        wallets: wallets,
        month: now,
        mode: 'equal',
      );
      expect(split.totalSharedExpense, 6560000);
      expect(split.transfers.length, 1);
      expect(split.transfers.first.fromKey, 'wife');
      expect(split.transfers.first.toKey, 'husband');

      final split3 = FinanceEngine3.computeFamilyFairSplit(
        const [
          MemberContributionInput(key: 'a', displayName: 'Chồng', income: 30000000, expense: 12000000, sharedExpensePaid: 9000000),
          MemberContributionInput(key: 'b', displayName: 'Vợ', income: 20000000, expense: 5000000, sharedExpensePaid: 3000000),
          MemberContributionInput(key: 'c', displayName: 'Con', income: 0, expense: 1000000, sharedExpensePaid: 0),
        ],
        mode: 'proportional',
      );
      expect(split3.transfers.first.fromName, 'Vợ');
      expect(split3.transfers.first.amount, 1800000);

      final feed = SharingEngine3.buildActivityFeed(
        transactions: transactions,
        wallets: wallets,
        limit: 5,
      );
      expect(feed.length, 5);
      expect(feed.first.id, 't6');
    });

    test('learns Personal Memory rules and parses Vietnamese Omnibar commands identical to Web', () {
      final memory = AiMemory3(transactions);
      const categories = [
        Category(id: 'cat-food', name: 'Ăn uống'),
        Category(id: 'cat-shop', name: 'Mua sắm'),
      ];
      final draft = AiMemory3.parseQuickCommand(
        'Highlands 65k VCB',
        wallets: wallets,
        categories: categories,
        memory: memory,
      );
      expect(draft.kind, 'transaction');
      expect(draft.type, 'expense');
      expect(draft.amount, 65000);
      expect(draft.merchantName, 'Highlands Coffee');
      expect(draft.vnLogoBrandId, 'brand-highlands');
      expect(draft.categoryName, 'Ăn uống');
      expect(draft.walletId, 'w-vcb');

      final q = AiMemory3.parseQuickCommand(
        'Hôm nay còn chi an toàn bao nhiêu?',
        wallets: wallets,
        categories: categories,
        memory: memory,
      );
      expect(q.kind, 'question');
    });
  });
}
