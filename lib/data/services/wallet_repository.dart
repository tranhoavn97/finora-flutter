import 'dart:async';
import '../models/wallet.dart';
import '../models/transaction.dart';
import '../models/coerce.dart';
import 'supabase_bridge.dart';

/// users/{userId}/wallets
class WalletRepository {
  Stream<List<Wallet>> watchWallets(String userId, {String? familyId}) {
    return SupabaseBridge.watchUserCollection(
      userId: userId,
      collection: 'wallets',
    ).map((rows) => rows
        .where((data) => data['deletedAt'] == null)
        .map((data) => Wallet.fromMap(data['id'].toString(), data))
        .toList());
  }

  Future<List<Wallet>> getWallets(String userId, {String? familyId}) async {
    final rows = await SupabaseBridge.loadUserCollection(
        userId: userId, collection: 'wallets');
    return rows
        .where((data) => data['deletedAt'] == null)
        .map((data) => Wallet.fromMap(data['id'].toString(), data))
        .toList();
  }

  Future<String> createWallet(String userId, Wallet wallet,
      {String? familyId}) async {
    final ts = DateTime.now().toUtc().toIso8601String();
    final Map<String, dynamic> data;
    if (wallet.isCreditCard) {
      data = {
        'userId': userId,
        'name': wallet.name,
        'type': wallet.type,
        'owner': wallet.owner,
        'ownerName': wallet.ownerName,
        'bankCode': wallet.bankCode,
        'bankName': wallet.bankName,
        'accountNumber': wallet.accountNumber,
        'themeColor': wallet.themeColor,
        'iconUrl': wallet.iconUrl,
        'logoUrl': wallet.iconUrl,
        'creditLimit': wallet.creditLimit,
        'initialDebt': wallet.initialDebt,
        'rawInitialDebt': wallet.initialDebt,
        'currentDebt': wallet.initialDebt,
        'statementDay': wallet.statementDay,
        'paymentDueDay': wallet.paymentDueDay,
        'minimumPaymentPercent': wallet.minimumPaymentPercent,
        'balance': 0,
        'initialBalance': 0,
        'createdAt': ts,
        'updatedAt': ts,
      };
    } else {
      data = {
        'userId': userId,
        'name': wallet.name,
        'type': wallet.type,
        'owner': wallet.owner,
        'ownerName': wallet.ownerName,
        'bankCode': wallet.bankCode,
        'bankName': wallet.bankName,
        'accountNumber': wallet.accountNumber,
        'themeColor': wallet.themeColor,
        'iconUrl': wallet.iconUrl,
        'logoUrl': wallet.iconUrl,
        'initialBalance': wallet.initialBalance,
        'rawInitialBalance': wallet.initialBalance,
        'balance': wallet.initialBalance,
        'createdAt': ts,
        'updatedAt': ts,
      };
    }
    final id = SupabaseBridge.newDocumentId();
    await SupabaseBridge.saveUserDocument(
      userId: userId,
      collection: 'wallets',
      documentId: id,
      data: removeNulls(data),
      replace: true,
    );
    return id;
  }

  Future<void> updateWallet(String userId, String walletId, Wallet wallet,
      {String? familyId}) async {
    final base = {
      'name': wallet.name,
      'type': wallet.type,
      'owner': wallet.owner,
      'ownerName': wallet.ownerName,
      'bankCode': wallet.bankCode,
      'bankName': wallet.bankName,
      'accountNumber': wallet.accountNumber,
      'themeColor': wallet.themeColor,
      'iconUrl': wallet.iconUrl,
      'logoUrl': wallet.iconUrl,
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
    };
    final rows = await SupabaseBridge.loadUserCollection(
        userId: userId, collection: 'wallets');
    final raw = rows.where((row) => row['id'] == walletId).firstOrNull;
    final old = raw == null ? null : Wallet.fromMap(walletId, raw);
    if (old == null) {
      throw StateError('Ví không còn tồn tại. Vui lòng tải lại.');
    }
    if (wallet.isCreditCard) {
      final prevHistory = raw!['creditLimitHistory'] is List
          ? List<dynamic>.from(raw['creditLimitHistory'] as List)
          : <dynamic>[];
      if (wallet.creditLimit != old.creditLimit) {
        prevHistory.add({
          'from': old.creditLimit,
          'to': wallet.creditLimit,
          'changedAt': DateTime.now().toUtc().toIso8601String(),
        });
      }
      await SupabaseBridge.saveUserDocument(
        userId: userId,
        collection: 'wallets',
        documentId: walletId,
        data: removeNulls({
          ...base,
          'creditLimit': wallet.creditLimit,
          if (prevHistory.isNotEmpty)
            'creditLimitHistory': prevHistory.length > 20
                ? prevHistory.sublist(prevHistory.length - 20)
                : prevHistory,
          'statementDay': wallet.statementDay,
          'paymentDueDay': wallet.paymentDueDay,
          'minimumPaymentPercent': wallet.minimumPaymentPercent,
          'themeColor': wallet.themeColor,
          ...creditDebtUpdate(old, wallet,
              hasRawInitialDebt: raw.containsKey('rawInitialDebt')),
        }),
      );
    } else {
      await SupabaseBridge.saveUserDocument(
        userId: userId,
        collection: 'wallets',
        documentId: walletId,
        data: removeNulls({
          ...base,
          ...cashBalanceUpdate(old, wallet,
              hasRawInitialBalance: raw!.containsKey('rawInitialBalance')),
        }),
      );
    }
  }

  Future<void> deleteWallet(String userId, String walletId,
      {String? familyId}) async {
    await SupabaseBridge.deleteUserDocument(
      userId: userId,
      collection: 'wallets',
      documentId: walletId,
    );
  }

  /// Explicitly reconciles a credit card wallet to a verified remaining
  /// available credit limit (`targetDebt = max(0, creditLimit - availableLimit)`),
  /// persisting `initialDebt`, `rawInitialDebt`, `currentDebt`, and `usedAmount`.
  Future<void> reconcileCreditCardDebt(
    String userId,
    String walletId, {
    required int initialDebt,
    required int currentDebt,
    String? familyId,
  }) async {
    await SupabaseBridge.saveUserDocument(
      userId: userId,
      collection: 'wallets',
      documentId: walletId,
      data: {
        'initialDebt': initialDebt,
        'rawInitialDebt': initialDebt,
        'currentDebt': currentDebt,
        'usedAmount': currentDebt,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      },
    );
  }

  /// Computes exact credit-card debt sync patch from remaining available credit
  /// limit reported by a bank notification ("Hạn mức khả dụng: VND 17,390,518").
  static ({int initialDebt, int currentDebt, int expectedDebtAfter, int diff})
      computeCreditCardLimitSyncPatch({
    required Wallet wallet,
    required int availableLimitAfter,
    required String txType,
    required int txAmount,
    required List<TransactionModel> existingTransactions,
    required List<Wallet> allWallets,
  }) {
    final normalizedType = normalizeTransactionType(txType);
    final int txDebtDelta;
    if (normalizedType == 'balance_only') {
      txDebtDelta = 0;
    } else if (normalizedType == 'income' ||
        normalizedType == 'refund' ||
        normalizedType == 'borrowing' ||
        normalizedType == 'loan_repayment_received') {
      txDebtDelta = -txAmount;
    } else {
      txDebtDelta = txAmount;
    }

    final targetDebt = (wallet.creditLimit - availableLimitAfter).clamp(0, 1 << 62);
    final pool = allWallets.any((w) => w.id == wallet.id)
        ? allWallets
        : [...allWallets, wallet];
    final computedPool = computeWalletsWithBalances(pool, existingTransactions);
    final liveWallet = computedPool.firstWhere(
      (w) => w.id == wallet.id,
      orElse: () => wallet,
    );
    final expectedDebtAfter =
        (liveWallet.currentDebt + txDebtDelta).clamp(0, 1 << 62);
    final diff = targetDebt - expectedDebtAfter;

    final zeroBaselinePool = pool
        .map((w) => w.id == wallet.id
            ? Wallet(
                id: w.id,
                name: w.name,
                type: w.type,
                owner: w.owner,
                ownerName: w.ownerName,
                hasExplicitOwner: w.hasExplicitOwner,
                hasExplicitOwnerName: w.hasExplicitOwnerName,
                creditLimit: w.creditLimit,
                initialDebt: 0,
                hasInitialDebt: true,
                currentDebt: 0,
              )
            : w)
        .toList();
    final zeroComputed =
        computeWalletsWithBalances(zeroBaselinePool, existingTransactions);
    final existingDebtDelta = zeroComputed
        .firstWhere((w) => w.id == wallet.id, orElse: () => zeroBaselinePool.first)
        .currentDebt;

    final newInitialDebt = targetDebt - (existingDebtDelta + txDebtDelta);
    return (
      initialDebt: newInitialDebt,
      currentDebt: targetDebt,
      expectedDebtAfter: expectedDebtAfter,
      diff: diff,
    );
  }

  /// Explicitly reconciles a cash/bank wallet to a verified real-world balance
  /// (e.g. from a bank notification `balanceAfter` or manual balance calibration),
  /// persisting `initialBalance`, `rawInitialBalance`, and `balance` atomically
  /// so Web and Flutter derive the exact same balance on every future read.
  Future<void> reconcileWalletBalance(
    String userId,
    String walletId, {
    required int initialBalance,
    required int balance,
    String? familyId,
  }) async {
    await SupabaseBridge.saveUserDocument(
      userId: userId,
      collection: 'wallets',
      documentId: walletId,
      data: {
        'initialBalance': initialBalance,
        'rawInitialBalance': initialBalance,
        'balance': balance,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      },
    );
  }

  /// Computes the exact `(initialBalance, balance, expectedAfter, diff)` patch
  /// required so that after recording a transaction (`txType`, `txAmount`), the
  /// wallet's derived balance equals `targetEndBalance` identically on Web & Flutter
  /// — including legacy wallets where `hasInitialBalance == false`.
  static ({int initialBalance, int balance, int expectedAfter, int diff})
      computeBalanceSyncPatch({
    required Wallet wallet,
    required int targetEndBalance,
    required String txType,
    required int txAmount,
    required List<TransactionModel> existingTransactions,
    required List<Wallet> allWallets,
  }) {
    final normalizedType = normalizeTransactionType(txType);
    final int txDelta;
    if (normalizedType == 'balance_only') {
      txDelta = 0;
    } else if (normalizedType == 'income' ||
        normalizedType == 'refund' ||
        normalizedType == 'borrowing' ||
        normalizedType == 'loan_repayment_received') {
      txDelta = txAmount;
    } else {
      txDelta = -txAmount;
    }

    // Compute live wallet balance from the current ledger before the new tx
    final pool = allWallets.any((w) => w.id == wallet.id)
        ? allWallets
        : [...allWallets, wallet];
    final computedPool = computeWalletsWithBalances(pool, existingTransactions);
    final liveWallet = computedPool.firstWhere(
      (w) => w.id == wallet.id,
      orElse: () => wallet,
    );

    final expectedAfter = liveWallet.balance + txDelta;
    final diff = targetEndBalance - expectedAfter;

    // Derive exact cumulative delta of existing transactions on this wallet
    // (works for BOTH derived wallets and legacy wallets where !hasInitialBalance).
    final zeroBaselinePool = pool
        .map((w) => w.id == wallet.id
            ? Wallet(
                id: w.id,
                name: w.name,
                type: w.type,
                owner: w.owner,
                ownerName: w.ownerName,
                hasExplicitOwner: w.hasExplicitOwner,
                hasExplicitOwnerName: w.hasExplicitOwnerName,
                initialBalance: 0,
                hasInitialBalance: true,
                balance: 0,
              )
            : w)
        .toList();
    final zeroComputed =
        computeWalletsWithBalances(zeroBaselinePool, existingTransactions);
    final existingLedgerDelta = zeroComputed
        .firstWhere((w) => w.id == wallet.id, orElse: () => zeroBaselinePool.first)
        .balance;

    final newInitialBalance =
        targetEndBalance - (existingLedgerDelta + txDelta);
    return (
      initialBalance: newInitialBalance,
      balance: targetEndBalance,
      expectedAfter: expectedAfter,
      diff: diff,
    );
  }

  /// Metadata edits must not turn an old stored current balance into an
  /// opening balance of zero and replay its entire history on the next read.
  static Map<String, dynamic> cashBalanceUpdate(Wallet old, Wallet edited,
      {bool hasRawInitialBalance = false}) {
    if (!old.hasInitialBalance && !edited.hasInitialBalance) {
      if (edited.balance != old.balance) {
        return {'balance': edited.balance};
      }
      return {};
    }
    if (!old.hasInitialBalance ||
        !edited.hasInitialBalance ||
        old.initialBalance == edited.initialBalance) {
      return {};
    }
    final difference = edited.initialBalance - old.initialBalance;
    return {
      'initialBalance': edited.initialBalance,
      if (hasRawInitialBalance) 'rawInitialBalance': edited.initialBalance,
      'balance': old.balance + difference,
    };
  }

  /// Syncs explicit credit-card debt adjustments with `initialDebt` and `rawInitialDebt`.
  static Map<String, dynamic> creditDebtUpdate(Wallet old, Wallet edited,
      {bool hasRawInitialDebt = false}) {
    if (!old.hasInitialDebt && !edited.hasInitialDebt) {
      if (edited.currentDebt != old.currentDebt) {
        return {'currentDebt': edited.currentDebt};
      }
      return {};
    }
    if (!old.hasInitialDebt ||
        !edited.hasInitialDebt ||
        old.initialDebt == edited.initialDebt) {
      return {};
    }
    final difference = edited.initialDebt - old.initialDebt;
    return {
      'initialDebt': edited.initialDebt,
      if (hasRawInitialDebt) 'rawInitialDebt': edited.initialDebt,
      'currentDebt': (old.currentDebt + difference).clamp(0, 1 << 62),
    };
  }

  static String normalizeTransactionType(String type) {
    final t = type.toLowerCase().trim();
    switch (t) {
      case 'income':
      case 'interest_income':
        return 'income';
      case 'expense':
      case 'interest_expense':
        return 'expense';
      case 'refund':
      case 'cashback':
        return 'refund';
      case 'transfer':
        return 'transfer';
      case 'saving':
        return 'saving';
      case 'borrowing':
      case 'borrow':
      case 'debt':
        return 'borrowing';
      case 'lending':
      case 'lend':
      case 'loan':
        return 'lending';
      case 'debt_repayment':
      case 'loan_repayment_sent':
        return 'debt_repayment';
      case 'loan_repayment_received':
        return 'loan_repayment_received';
      case 'credit_card_payment':
        return 'credit_card_payment';
      case 'investment':
        return 'investment';
      default:
        return t;
    }
  }

  /// Pure ledger computation — derives current balances/debts from transactions.
  /// Mirrors WalletRepositoryImpl.computeWalletsWithBalances.
  static List<Wallet> computeWalletsWithBalances(
      List<Wallet> wallets, List<TransactionModel> transactions) {
    final byId = {for (final w in wallets) w.id: w};
    final byName = <String, List<Wallet>>{};
    for (final wallet in wallets) {
      final name = wallet.name.trim().toLowerCase();
      if (name.isNotEmpty) (byName[name] ??= []).add(wallet);
    }
    String ownerKey(String? value) => switch (value?.trim().toLowerCase()) {
          'husband' || 'chồng' || 'chong' => 'husband',
          'wife' || 'vợ' || 'vo' => 'wife',
          final key => key ?? '',
        };
    Wallet? resolve(String? id, String? name, {String? owner}) {
      final cleanId = id?.trim();
      if (cleanId != null && cleanId.isNotEmpty) {
        final direct = byId[cleanId];
        if (direct != null) return direct;
        final lowerId = cleanId.toLowerCase();
        for (final w in wallets) {
          if (w.id.toLowerCase() == lowerId) return w;
        }
      }
      final cleanName = name?.trim().toLowerCase();
      if (cleanName == null || cleanName.isEmpty) return null;
      final candidates = byName[cleanName] ?? const <Wallet>[];
      if (candidates.length == 1) return candidates.single;
      final key = ownerKey(owner);
      if (key.isEmpty) return null;
      final matching = candidates
          .where((w) => w.hasExplicitOwner
              ? ownerKey(w.owner) == key
              : (w.hasExplicitOwnerName && ownerKey(w.ownerName) == key))
          .toList();
      return matching.length == 1 ? matching.single : null;
    }

    String? nonEmpty(String? value) =>
        value == null || value.trim().isEmpty ? null : value;
    final balanceDelta = <String, int>{};
    final debtDelta = <String, int>{};

    void addBalance(String id, int v) =>
        balanceDelta[id] = (balanceDelta[id] ?? 0) + v;
    void addDebt(String id, int v) => debtDelta[id] = (debtDelta[id] ?? 0) + v;

    const plusBalanceTypes = {
      'income',
      'refund',
      'borrowing',
      'loan_repayment_received'
    };
    const minusBalanceTypes = {
      'expense',
      'saving',
      'lending',
      'debt_repayment'
    };
    const plusDebtTypes = {'expense', 'lending', 'debt_repayment', 'saving'};
    const minusDebtTypes = {
      'income',
      'refund',
      'borrowing',
      'loan_repayment_received'
    };
    const investGain = {'sell', 'payout', 'interest'};

    for (final tx in transactions) {
      final amount = tx.amount;
      final type = normalizeTransactionType(tx.type);
      switch (type) {
        case 'transfer':
          final from = resolve(
              nonEmpty(tx.fromWalletId) ?? tx.walletId,
              nonEmpty(tx.fromWalletName) ?? tx.walletName,
              owner: tx.fromOwner ?? tx.owner);
          final to = resolve(
              nonEmpty(tx.toWalletId) ?? tx.creditCardId,
              nonEmpty(tx.toWalletName) ?? tx.creditCardName,
              owner: tx.toOwner);
          if (from != null) {
            from.isCreditCard
                ? addDebt(from.id, amount)
                : addBalance(from.id, -amount);
          }
          if (to != null) {
            to.isCreditCard
                ? addDebt(to.id, -amount)
                : addBalance(to.id, amount);
          }
          break;
        case 'credit_card_payment':
          final from = resolve(
              nonEmpty(tx.fromWalletId) ?? tx.walletId,
              nonEmpty(tx.fromWalletName) ?? tx.walletName,
              owner: tx.paidByOwner ?? tx.fromOwner ?? tx.owner);
          final card = resolve(nonEmpty(tx.creditCardId) ?? tx.toWalletId,
              nonEmpty(tx.creditCardName) ?? tx.toWalletName,
              owner: tx.cardOwner ?? tx.toOwner);
          if (from != null) {
            from.isCreditCard
                ? addDebt(from.id, amount)
                : addBalance(from.id, -amount);
          }
          if (card != null) addDebt(card.id, -amount);
          break;
        case 'investment':
          final w = resolve(nonEmpty(tx.walletId) ?? tx.fromWalletId,
              nonEmpty(tx.walletName) ?? tx.fromWalletName,
              owner: tx.owner ?? tx.fromOwner ?? tx.ownerName);
          if (w != null) {
            final action = tx.investmentAction;
            if (w.isCreditCard) {
              if (investGain.contains(action)) {
                addDebt(w.id, -amount);
              } else if (action == 'update_value') {
                // no effect
              } else {
                addDebt(w.id, amount);
              }
            } else {
              if (investGain.contains(action)) {
                addBalance(w.id, amount);
              } else if (action == 'update_value') {
                // no effect
              } else {
                addBalance(w.id, -amount);
              }
            }
          }
          break;
        default:
          // Legacy web records can keep the source wallet only in
          // `fromWalletId`. The web ledger deliberately falls back to it.
          final w = resolve(nonEmpty(tx.walletId) ?? tx.fromWalletId,
              nonEmpty(tx.walletName) ?? tx.fromWalletName,
              owner: tx.owner ?? tx.fromOwner ?? tx.ownerName);
          if (w != null) {
            if (w.isCreditCard) {
              if (plusDebtTypes.contains(type)) {
                addDebt(w.id, amount);
              } else if (minusDebtTypes.contains(type)) {
                addDebt(w.id, -amount);
              } else if (type == 'loan_adjustment') {
                if (tx.direction == 'out') {
                  addDebt(w.id, amount);
                } else if (tx.direction == 'in') {
                  addDebt(w.id, -amount);
                }
              }
            } else {
              if (plusBalanceTypes.contains(type)) {
                addBalance(w.id, amount);
              } else if (minusBalanceTypes.contains(type)) {
                addBalance(w.id, -amount);
              } else if (type == 'loan_adjustment') {
                if (tx.direction == 'in') {
                  addBalance(w.id, amount);
                } else if (tx.direction == 'out') {
                  addBalance(w.id, -amount);
                }
              }
            }
          }
      }
    }

    return wallets.map((w) {
      if (w.isCreditCard) {
        // Match the web migration rule: without a reliable baseline, the
        // persisted debt is already the current value and must not be replayed.
        if (!w.hasInitialDebt) {
          return w.copyWith(
            currentDebt: w.currentDebt,
            balance: 0,
          );
        }
        final newDebt =
            (w.initialDebt + (debtDelta[w.id] ?? 0)).clamp(0, 1 << 62);
        return w.copyWith(
          currentDebt: newDebt,
          balance: w.creditLimit - newDebt,
        );
      }
      // Old wallets created before the derived-balance model have only a
      // persisted `balance`. Web keeps that value until its migration writes
      // an initial baseline; Flutter must do the same to avoid double replay.
      if (!w.hasInitialBalance) return w.copyWith(balance: w.balance);
      final newBal = w.initialBalance + (balanceDelta[w.id] ?? 0);
      return w.copyWith(balance: newBal);
    }).toList();
  }

  /// Aggregates linked `refund` transactions against their original expense IDs.
  static Map<
          String,
          ({
            int refundedTotal,
            int refundCount,
            int netAmount,
            List<String> refundIds
          })>
      computeExpenseRefundSummary(List<TransactionModel> transactions) {
    final expenseAmounts = <String, int>{};
    for (final tx in transactions) {
      if (normalizeTransactionType(tx.type) == 'expense' && tx.id.isNotEmpty) {
        expenseAmounts[tx.id] = tx.amount;
      }
    }
    final result = <
        String,
        ({
          int refundedTotal,
          int refundCount,
          int netAmount,
          List<String> refundIds
        })>{};
    for (final tx in transactions) {
      if (normalizeTransactionType(tx.type) != 'refund') continue;
      final linkedList = tx.linkedTransactionIds.isNotEmpty
          ? tx.linkedTransactionIds
          : ((tx.linkedTransactionId ?? '').trim().isNotEmpty
              ? [tx.linkedTransactionId!.trim()]
              : const <String>[]);
      if (linkedList.isEmpty) continue;
      final totalLinkedOrig =
          linkedList.fold<int>(0, (s, id) => s + (expenseAmounts[id] ?? 0));
      for (final linkedId in linkedList) {
        final orig =
            expenseAmounts[linkedId] ?? tx.linkedTransactionAmount ?? 0;
        final allocated = linkedList.length == 1
            ? tx.amount
            : (totalLinkedOrig > 0
                ? (tx.amount * (orig / totalLinkedOrig)).round()
                : (tx.amount / linkedList.length).round());
        final prev = result[linkedId];
        final nextRefunded = (prev?.refundedTotal ?? 0) + allocated;
        result[linkedId] = (
          refundedTotal: nextRefunded,
          refundCount: (prev?.refundCount ?? 0) + 1,
          netAmount: (orig - nextRefunded).clamp(0, 1 << 62),
          refundIds: [
            ...?prev?.refundIds,
            if (tx.id.isNotEmpty) tx.id,
          ],
        );
      }
    }
    return result;
  }
}
