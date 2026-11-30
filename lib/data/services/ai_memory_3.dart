import '../../core/constants/vnlogos_registry.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../models/wallet.dart';

/// FINORA 3.0 — AI Personal Memory & Instant Natural-Language Quick Parser (Flutter)
/// Mirrors `web/src/lib/aiMemory3.ts` 1:1.

class MemorySuggestion {
  final String? categoryId;
  final String? categoryName;
  final String? walletId;
  final String? walletName;
  final String? merchantName;
  final String? vnLogoBrandId;
  final double confidence;
  final int learnedCount;

  const MemorySuggestion({
    this.categoryId,
    this.categoryName,
    this.walletId,
    this.walletName,
    this.merchantName,
    this.vnLogoBrandId,
    required this.confidence,
    required this.learnedCount,
  });
}

class QuickDraftCommand {
  final String kind; // 'transaction' | 'question'
  final String? type; // 'expense' | 'income'
  final int? amount;
  final String note;
  final String? merchantName;
  final String? vnLogoBrandId;
  final String? categoryId;
  final String? categoryName;
  final String? walletId;
  final String? walletName;
  final String? memberTag;
  final double confidence;

  const QuickDraftCommand({
    required this.kind,
    this.type,
    this.amount,
    required this.note,
    this.merchantName,
    this.vnLogoBrandId,
    this.categoryId,
    this.categoryName,
    this.walletId,
    this.walletName,
    this.memberTag,
    this.confidence = 0.8,
  });
}

class _MemoryRuleBucket {
  final Map<String, ({String? id, String name, int count})> categories = {};
  final Map<String, ({String? id, String name, int count})> wallets = {};
  String? merchantName;
  int total = 0;
}

class AiMemory3 {
  final Map<String, _MemoryRuleBucket> _rules = {};

  AiMemory3([List<TransactionModel> history = const []]) {
    train(history);
  }

  void train(List<TransactionModel> transactions) {
    for (final tx in transactions) {
      final rawTitle = (tx.merchantName ?? tx.note ?? '').trim();
      if (rawTitle.isEmpty) continue;
      final brand = VnLogosRegistry.matchBrandInText(rawTitle);
      final keys = <String>{};
      if (brand != null) keys.add('brand:${brand.vnId}');
      final norm = VnLogosRegistry.normalizeSearch(rawTitle);
      final firstTwo = norm.split(' ').where((s) => s.isNotEmpty).take(2).join(' ');
      if (firstTwo.length >= 3) keys.add('kw:$firstTwo');

      for (final k in keys) {
        final b = _rules.putIfAbsent(k, () => _MemoryRuleBucket());
        b.total += 1;
        b.merchantName ??= brand?.name ?? tx.merchantName;
        if (tx.categoryName != null && tx.categoryName!.trim().isNotEmpty) {
          final ck = tx.categoryName!.trim().toLowerCase();
          final prev = b.categories[ck];
          b.categories[ck] = (
            id: tx.categoryId ?? prev?.id,
            name: tx.categoryName!.trim(),
            count: (prev?.count ?? 0) + 1,
          );
        }
        if ((tx.walletId ?? '').isNotEmpty || (tx.walletName ?? '').isNotEmpty) {
          final wk = (tx.walletId ?? tx.walletName ?? '').toLowerCase();
          final prev = b.wallets[wk];
          b.wallets[wk] = (
            id: tx.walletId ?? prev?.id,
            name: (tx.walletName ?? prev?.name ?? '').trim(),
            count: (prev?.count ?? 0) + 1,
          );
        }
      }
    }
  }

  MemorySuggestion? suggest(String text) {
    final brand = VnLogosRegistry.matchBrandInText(text);
    final norm = VnLogosRegistry.normalizeSearch(text);
    final words = norm.split(' ').where((w) => w.isNotEmpty).toList();
    final candidates = <String>[
      if (brand != null) 'brand:${brand.vnId}',
      for (var i = 0; i < words.length; i++) ...[
        if (i + 1 < words.length) 'kw:${words[i]} ${words[i + 1]}',
        'kw:${words[i]}',
      ],
    ];

    _MemoryRuleBucket? best;
    for (final k in candidates) {
      final hit = _rules[k];
      if (hit != null && (best == null || hit.total > best.total)) {
        best = hit;
      }
    }
    if (best == null && brand == null) return null;

    ({String? id, String name, int count})? topCat;
    ({String? id, String name, int count})? topWallet;
    if (best != null) {
      for (final c in best.categories.values) {
        if (topCat == null || c.count > topCat.count) topCat = c;
      }
      for (final w in best.wallets.values) {
        if (topWallet == null || w.count > topWallet.count) topWallet = w;
      }
    }

    final learned = best?.total ?? 0;
    final conf = best != null
        ? (0.72 + (learned.clamp(0, 8) * 0.03)).clamp(0.0, 0.98)
        : 0.78;

    return MemorySuggestion(
      categoryId: topCat?.id,
      categoryName: topCat?.name,
      walletId: topWallet?.id,
      walletName: topWallet?.name,
      merchantName: brand?.name ?? best?.merchantName,
      vnLogoBrandId: brand?.id,
      confidence: conf,
      learnedCount: learned,
    );
  }

  static int? parseVietnameseAmount(String text) {
    final lower = text.toLowerCase();
    final m = RegExp(
      r'(\d+(?:[.,]\d+)?)\s*(tỷ|ty|triệu|trieu|tr|củ|cu|nghìn|nghin|ngàn|ngan|k|đ|d|vnd)?(?=\s|$|[.,;!?])',
      caseSensitive: false,
    ).firstMatch(lower);
    if (m == null) return null;
    final rawNum = m.group(1)!;
    final unit = (m.group(2) ?? '').toLowerCase();

    final hasUnit = const {
      'tr', 'trieu', 'triệu', 'cu', 'củ', 'ty', 'tỷ', 'k', 'nghin', 'nghìn', 'ngan', 'ngàn'
    }.contains(unit);
    final numVal = hasUnit
        ? double.tryParse(rawNum.replaceAll(',', '.'))
        : double.tryParse(rawNum.replaceAll(RegExp(r'[.,]'), ''));
    if (numVal == null || numVal <= 0) return null;

    if (unit == 'ty' || unit == 'tỷ') return (numVal * 1000000000).round();
    if (const {'tr', 'trieu', 'triệu', 'cu', 'củ'}.contains(unit)) {
      return (numVal * 1000000).round();
    }
    if (const {'k', 'nghin', 'nghìn', 'ngan', 'ngàn'}.contains(unit)) {
      return (numVal * 1000).round();
    }
    if (numVal >= 1000) return numVal.round();
    return null;
  }

  static QuickDraftCommand parseQuickCommand(
    String input, {
    List<Wallet> wallets = const [],
    List<Category> categories = const [],
    AiMemory3? memory,
  }) {
    final trimmed = input.trim();
    final norm = VnLogosRegistry.normalizeSearch(trimmed);

    final isQuestion = trimmed.endsWith('?') ||
        RegExp(r'^(bao nhieu|tong|xem|so sanh|du bao|phan tich|hoi|nen|hom nay con|con bao nhieu|kiem tra)')
            .hasMatch(norm);

    final amount = isQuestion ? null : parseVietnameseAmount(trimmed);
    if (amount == null) {
      return QuickDraftCommand(kind: 'question', note: trimmed, confidence: 0.9);
    }

    final isIncome = RegExp(
      r'(nhan luong|luong ve|thu nhap|duoc thuong|thuong|hoan tien|ban do|thu no|lai tiet kiem)',
    ).hasMatch(norm);
    final type = isIncome ? 'income' : 'expense';

    final brand = VnLogosRegistry.matchBrandInText(trimmed);
    final memHit = memory?.suggest(trimmed);

    Wallet? matchedWallet;
    for (final w in wallets) {
      final wName = VnLogosRegistry.normalizeSearch(w.name);
      final wCode = VnLogosRegistry.normalizeSearch(w.bankCode ?? '');
      if ((wName.length >= 2 && norm.contains(wName)) ||
          (wCode.length >= 2 && norm.contains(wCode))) {
        matchedWallet = w;
        break;
      }
    }
    if (matchedWallet == null && memHit?.walletId != null) {
      for (final w in wallets) {
        if (w.id == memHit!.walletId) {
          matchedWallet = w;
          break;
        }
      }
    }

    Category? matchedCat;
    for (final c in categories) {
      final cNorm = VnLogosRegistry.normalizeSearch(c.name);
      if (cNorm.length >= 3 && norm.contains(cNorm)) {
        matchedCat = c;
        break;
      }
    }
    if (matchedCat == null && memHit?.categoryName != null) {
      final target = VnLogosRegistry.normalizeSearch(memHit!.categoryName!);
      for (final c in categories) {
        if (VnLogosRegistry.normalizeSearch(c.name) == target) {
          matchedCat = c;
          break;
        }
      }
    }

    String? memberTag;
    if (RegExp(r'\bvo\b').hasMatch(norm)) {
      memberTag = 'Vợ';
    } else if (RegExp(r'\bchong\b').hasMatch(norm)) {
      memberTag = 'Chồng';
    } else if (RegExp(r'\bchung\b|gia dinh').hasMatch(norm)) {
      memberTag = 'Chung';
    }

    return QuickDraftCommand(
      kind: 'transaction',
      type: type,
      amount: amount,
      note: trimmed,
      merchantName: brand?.name ?? memHit?.merchantName,
      vnLogoBrandId: brand?.id ?? memHit?.vnLogoBrandId,
      categoryId: matchedCat?.id ?? memHit?.categoryId,
      categoryName: matchedCat?.name ?? memHit?.categoryName,
      walletId: matchedWallet?.id ?? memHit?.walletId,
      walletName: matchedWallet?.name ?? memHit?.walletName,
      memberTag: memberTag,
      confidence: memHit?.confidence ?? (brand != null ? 0.88 : 0.78),
    );
  }
}
