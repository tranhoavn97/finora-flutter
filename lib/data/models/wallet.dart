import 'coerce.dart';

class Wallet {
  final String id;
  final String name;
  final String type;
  final String owner;
  final String ownerName;
  // Preserve whether legacy records actually supplied attribution. Display
  // defaults must not silently become evidence for transaction reports.
  final bool hasExplicitOwner;
  final bool hasExplicitOwnerName;
  final String? bankCode;
  final String? bankName;
  final String? accountNumber;
  final String? themeColor;
  final String? iconUrl;
  final int initialBalance;
  final bool hasInitialBalance;
  final int balance;
  final int creditLimit;
  final int initialDebt;
  final bool hasInitialDebt;
  final int currentDebt;
  final int statementDay;
  final int paymentDueDay;
  final int minimumPaymentPercent;
  final String visibility; // 'private' | 'shared_summary' | 'shared_full'
  final String? ownerUid;
  final int createdAt;
  final int updatedAt;

  const Wallet({
    this.id = '',
    this.name = '',
    this.type = 'cash',
    this.owner = 'husband',
    this.ownerName = 'Chồng',
    this.hasExplicitOwner = true,
    this.hasExplicitOwnerName = true,
    this.bankCode,
    this.bankName,
    this.accountNumber,
    this.themeColor,
    this.iconUrl,
    this.initialBalance = 0,
    this.hasInitialBalance = true,
    this.balance = 0,
    this.creditLimit = 0,
    this.initialDebt = 0,
    this.hasInitialDebt = true,
    this.currentDebt = 0,
    this.statementDay = 1,
    this.paymentDueDay = 15,
    this.minimumPaymentPercent = 5,
    this.visibility = 'shared_full',
    this.ownerUid,
    this.createdAt = 0,
    this.updatedAt = 0,
  });

  bool get isCreditCard => type == 'credit_card';

  factory Wallet.fromMap(String id, Map<String, dynamic>? data) {
    final d = data ?? const {};
    final type = toStringValue(d['type']);
    final owner = toStringValue(d['owner']);
    final ownerName = toStringValue(d['ownerName']);
    final openingBalance = tryMoneyValue(d['rawInitialBalance']) ??
        tryMoneyValue(d['initialBalance']);
    final openingDebt =
        tryMoneyValue(d['rawInitialDebt']) ?? tryMoneyValue(d['initialDebt']);
    return Wallet(
      id: id,
      name: toStringValue(d['name']),
      type: type.isEmpty ? 'cash' : type,
      owner: owner.isEmpty ? 'husband' : owner,
      ownerName: ownerName.isEmpty ? 'Chồng' : ownerName,
      hasExplicitOwner: owner.trim().isNotEmpty,
      hasExplicitOwnerName: ownerName.trim().isNotEmpty,
      bankCode: toStringOrNull(d['bankCode']),
      bankName: toStringOrNull(d['bankName']),
      accountNumber: toStringOrNull(d['accountNumber']),
      themeColor: toStringOrNull(d['themeColor']),
      iconUrl: toStringOrNull(d['iconUrl'] ?? d['logoUrl'] ?? d['customLogo']),
      initialBalance: openingBalance ?? 0,
      hasInitialBalance: openingBalance != null,
      balance: toMoneyValue(d['balance']),
      creditLimit: toMoneyValue(d['creditLimit']),
      initialDebt: openingDebt ?? 0,
      // `initialBalance` belongs to cash/bank wallets. Some legacy credit-card
      // documents contain `initialBalance: 0`; treating that as a debt
      // baseline replays the whole ledger from zero and discards the stored
      // currentDebt.
      hasInitialDebt: openingDebt != null,
      currentDebt: toMoneyValue(d['currentDebt'] ?? d['usedAmount']),
      statementDay: maxInt(toLongValue(d['statementDay']), 1),
      paymentDueDay: maxInt(toLongValue(d['paymentDueDay']), 1),
      minimumPaymentPercent: maxInt(toLongValue(d['minimumPaymentPercent']), 5),
      visibility: toStringValue(d['visibility']).isEmpty
          ? 'shared_full'
          : toStringValue(d['visibility']),
      ownerUid: toStringOrNull(d['ownerUid'] ?? d['userId']),
      createdAt: toLongValue(d['createdAt']),
      updatedAt: toLongValue(d['updatedAt']),
    );
  }

  Wallet copyWith({
    int? balance,
    int? currentDebt,
    String? iconUrl,
    String? visibility,
    String? ownerUid,
  }) =>
      Wallet(
        id: id,
        name: name,
        type: type,
        owner: owner,
        ownerName: ownerName,
        hasExplicitOwner: hasExplicitOwner,
        hasExplicitOwnerName: hasExplicitOwnerName,
        bankCode: bankCode,
        bankName: bankName,
        accountNumber: accountNumber,
        themeColor: themeColor,
        iconUrl: iconUrl ?? this.iconUrl,
        initialBalance: initialBalance,
        hasInitialBalance: hasInitialBalance,
        balance: balance ?? this.balance,
        creditLimit: creditLimit,
        initialDebt: initialDebt,
        hasInitialDebt: hasInitialDebt,
        currentDebt: currentDebt ?? this.currentDebt,
        statementDay: statementDay,
        paymentDueDay: paymentDueDay,
        minimumPaymentPercent: minimumPaymentPercent,
        visibility: visibility ?? this.visibility,
        ownerUid: ownerUid ?? this.ownerUid,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}
