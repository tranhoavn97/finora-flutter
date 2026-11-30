import '../../data/models/family_models.dart';
import '../../data/models/transaction.dart';
import '../../data/models/wallet.dart';
import 'finance_engine_3.dart';
import 'transaction_member.dart';

/// FINORA 3.0 — Identity Graph & Granular Per-Wallet Sharing Engine (Flutter)
/// Mirrors `web/src/lib/sharingEngine3.ts` 1:1.

class MemberProfile3 {
  final String key;
  final String? uid;
  final String displayName;
  final String relationLabel;
  final int accentColorValue;
  final String? avatar;
  final FamilyRole role;

  const MemberProfile3({
    required this.key,
    this.uid,
    required this.displayName,
    required this.relationLabel,
    required this.accentColorValue,
    this.avatar,
    this.role = FamilyRole.member,
  });
}

class FamilyActivityItem {
  final String id;
  final int timestampMs;
  final String memberKey;
  final String memberName;
  final int memberAccentValue;
  final String actionType;
  final String title;
  final String subtitle;
  final int amount;
  final String? iconHint;
  final String? walletName;

  const FamilyActivityItem({
    required this.id,
    required this.timestampMs,
    required this.memberKey,
    required this.memberName,
    required this.memberAccentValue,
    required this.actionType,
    required this.title,
    required this.subtitle,
    required this.amount,
    this.iconHint,
    this.walletName,
  });
}

class SharingEngine3 {
  static const List<int> _palette = [
    0xFF0284C7,
    0xFFE11D48,
    0xFF059669,
    0xFF0D9488,
    0xFFD97706,
    0xFF0891B2,
    0xFFDB2777,
    0xFF0284C7,
    0xFF16A34A,
    0xFFEA580C,
  ];

  static List<MemberProfile3> buildMemberProfiles({
    List<FamilyMemberModel> familyMembers = const [],
    List<Wallet> wallets = const [],
  }) {
    final map = <String, MemberProfile3>{};

    for (var i = 0; i < familyMembers.length; i++) {
      final m = familyMembers[i];
      final tag = (m.memberTag?.trim().isNotEmpty == true
              ? m.memberTag!
              : m.displayName)
          .trim();
      final lower = tag.toLowerCase();
      final accent = lower.contains('chồng') || lower == 'husband'
          ? 0xFF0284C7
          : (lower.contains('vợ') || lower == 'wife'
              ? 0xFFE11D48
              : _palette[i % _palette.length]);
      map[m.uid] = MemberProfile3(
        key: m.uid,
        uid: m.uid,
        displayName: m.displayName.isEmpty ? tag : m.displayName,
        relationLabel: tag.isEmpty ? 'Thành viên' : tag,
        accentColorValue: accent,
        avatar: m.photoURL,
        role: m.role,
      );
    }

    if (map.isEmpty) {
      map['husband'] = const MemberProfile3(
        key: 'husband',
        displayName: 'Chồng',
        relationLabel: 'Chồng',
        accentColorValue: 0xFF0284C7,
        role: FamilyRole.owner,
      );
      map['wife'] = const MemberProfile3(
        key: 'wife',
        displayName: 'Vợ',
        relationLabel: 'Vợ',
        accentColorValue: 0xFFE11D48,
        role: FamilyRole.admin,
      );
    }

    if (familyMembers.isNotEmpty) {
      for (final w in wallets) {
        final uid = w.ownerUid?.trim();
        if (uid != null && uid.isNotEmpty && !map.containsKey(uid)) {
          final idx = map.length;
          map[uid] = MemberProfile3(
            key: uid,
            uid: uid,
            displayName: w.ownerName.isEmpty ? 'Thành viên' : w.ownerName,
            relationLabel: w.ownerName.isEmpty ? 'Thành viên' : w.ownerName,
            accentColorValue: _palette[idx % _palette.length],
            role: FamilyRole.member,
          );
        }
      }
    }

    return map.values.toList();
  }

  static bool isWalletOwner(Wallet wallet, String? viewerUid) {
    if (viewerUid == null || viewerUid.trim().isEmpty) return true;
    final ownerUid = wallet.ownerUid?.trim();
    if (ownerUid == null || ownerUid.isEmpty) return true;
    return ownerUid == viewerUid.trim();
  }

  static List<Wallet> filterWalletsForViewer(
    List<Wallet> wallets,
    String? viewerUid,
  ) {
    if (viewerUid == null || viewerUid.trim().isEmpty) return wallets;
    return wallets.where((w) {
      final vis = WalletVisibility.fromRaw(w.visibility);
      if (vis == WalletVisibility.privateOnly) {
        return isWalletOwner(w, viewerUid);
      }
      return true;
    }).toList();
  }

  static List<TransactionModel> filterTransactionsForViewer(
    List<TransactionModel> transactions,
    List<Wallet> wallets,
    String? viewerUid,
  ) {
    if (viewerUid == null || viewerUid.trim().isEmpty) return transactions;
    final walletMap = {for (final w in wallets) w.id: w};
    return transactions.where((tx) {
      final wid = tx.walletId ?? tx.fromWalletId ?? tx.creditCardId ?? '';
      final w = walletMap[wid];
      if (w == null) return true;
      final vis = WalletVisibility.fromRaw(w.visibility);
      if (vis == WalletVisibility.sharedFull) return true;
      return isWalletOwner(w, viewerUid);
    }).toList();
  }

  static List<FamilyActivityItem> buildActivityFeed({
    required List<TransactionModel> transactions,
    required List<Wallet> wallets,
    List<FamilyMemberModel> familyMembers = const [],
    int limit = 20,
  }) {
    final memberByUid = {for (final m in familyMembers) m.uid: m};
    final walletMap = {for (final w in wallets) w.id: w};

    final sorted = [...transactions]
      ..sort((a, b) => b.date.compareTo(a.date));

    return sorted.take(limit).map((tx) {
      final uid = (tx.createdBy ?? tx.userId).trim();
      final linked = uid.isNotEmpty ? memberByUid[uid] : null;
      final fallback = resolveTransactionMember(tx, walletMap: walletMap);
      final memberKey = linked?.uid ?? fallback.value;
      final memberName =
          linked?.memberTag ?? linked?.displayName ?? fallback.label;
      final accent = fallback == TransactionMember.husband
          ? 0xFF0284C7
          : (fallback == TransactionMember.wife ? 0xFFE11D48 : 0xFF059669);

      final w = walletMap[tx.walletId ?? tx.fromWalletId ?? ''];
      final title = (tx.merchantName?.trim().isNotEmpty == true
              ? tx.merchantName!
              : (tx.categoryName?.trim().isNotEmpty == true
                  ? tx.categoryName!
                  : (tx.note?.trim().isNotEmpty == true
                      ? tx.note!
                      : 'Giao dịch')))
          .trim();
      final wName = w?.name ?? tx.walletName;
      final subtitle = [memberName, if (wName != null && wName.isNotEmpty) wName]
          .join(' • ');

      return FamilyActivityItem(
        id: tx.id.isNotEmpty ? tx.id : '${tx.date}-$title',
        timestampMs: tx.date,
        memberKey: memberKey,
        memberName: memberName,
        memberAccentValue: accent,
        actionType: tx.type.trim().toLowerCase(),
        title: title,
        subtitle: subtitle,
        amount: tx.amount,
        iconHint: tx.merchantName ?? tx.categoryIcon ?? w?.bankCode,
        walletName: wName,
      );
    }).toList();
  }

  static FamilyFairSplitReport computeFamilySplitFromLedger({
    required List<TransactionModel> transactions,
    required List<Wallet> wallets,
    List<FamilyMemberModel> familyMembers = const [],
    DateTime? month,
    String mode = 'equal',
  }) {
    final ref = month ?? DateTime.now();
    final profiles = buildMemberProfiles(
      familyMembers: familyMembers,
      wallets: wallets,
    );
    final walletMap = {for (final w in wallets) w.id: w};

    final incomeMap = <String, int>{for (final p in profiles) p.key: 0};
    final expenseMap = <String, int>{for (final p in profiles) p.key: 0};
    final sharedMap = <String, int>{for (final p in profiles) p.key: 0};

    for (final tx in transactions) {
      if (tx.date <= 0) continue;
      final d = DateTime.fromMillisecondsSinceEpoch(tx.date);
      if (d.year != ref.year || d.month != ref.month) continue;

      final uid = (tx.createdBy ?? '').trim();
      final resolved = resolveTransactionMember(tx, walletMap: walletMap);
      final key = (uid.isNotEmpty && incomeMap.containsKey(uid))
          ? uid
          : (incomeMap.containsKey(resolved.value) ? resolved.value : null);
      if (key == null) continue;

      final t = tx.type.trim().toLowerCase();
      if (t == 'income' || t == 'interest_income') {
        incomeMap[key] = (incomeMap[key] ?? 0) + tx.amount;
      } else if (t == 'expense' || t == 'interest_expense') {
        expenseMap[key] = (expenseMap[key] ?? 0) + tx.amount;
        final w = walletMap[tx.walletId ?? tx.fromWalletId ?? ''];
        final vis = WalletVisibility.fromRaw(w?.visibility);
        if (vis != WalletVisibility.privateOnly) {
          sharedMap[key] = (sharedMap[key] ?? 0) + tx.amount;
        }
      }
    }

    final inputs = profiles
        .map((p) => MemberContributionInput(
              key: p.key,
              displayName: p.relationLabel,
              income: incomeMap[p.key] ?? 0,
              expense: expenseMap[p.key] ?? 0,
              sharedExpensePaid: sharedMap[p.key] ?? 0,
            ))
        .toList();

    return FinanceEngine3.computeFamilyFairSplit(inputs, mode: mode);
  }
}
