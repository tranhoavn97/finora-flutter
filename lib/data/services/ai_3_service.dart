import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import '../../domain/finance/finance_engine_3.dart';
import '../../domain/finance/sharing_engine_3.dart';
import '../models/category.dart';
import '../models/family_models.dart';
import '../models/transaction.dart';
import '../models/wallet.dart';
import 'ai_memory_3.dart';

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
    List<FamilyMemberModel> familyMembers = const [],
    List<Map<String, String>> history = const [],
    String preferredProvider = 'auto',
    http.Client? client,
  }) async {
    final now = DateTime.now();
    final snap = FinanceEngine3.buildSnapshot(
      wallets: wallets,
      transactions: transactions,
      now: now,
    );
    final split = SharingEngine3.computeFamilySplitFromLedger(
      transactions: transactions,
      wallets: wallets,
      familyMembers: familyMembers,
      month: now,
    );

    final liquid = wallets
        .where((w) => !w.isCreditCard)
        .fold<int>(0, (s, w) => s + w.balance);

    final contextPayload = {
      'period': '${now.year}-${now.month.toString().padLeft(2, '0')}',
      'now': now.toIso8601String(),
      'income': snap.safeToSpend.monthlyIncome,
      'expense': snap.safeToSpend.monthlyExpense,
      'balance': liquid,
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
      },
      'wallets': wallets.take(40).map((w) => {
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
      'recentTransactions': transactions.take(25).map((t) => {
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
          .timeout(const Duration(seconds: 25));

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
      wallets: wallets,
      categories: categories,
      transactions: transactions,
    );
  }

  static Ai3Reply _buildLocalFallback({
    required String message,
    required FinancialEngine3Snapshot snap,
    required List<Wallet> wallets,
    required List<Category> categories,
    required List<TransactionModel> transactions,
  }) {
    final memory = AiMemory3(transactions);
    final parsed = AiMemory3.parseQuickCommand(
      message,
      wallets: wallets,
      categories: categories,
      memory: memory,
    );
    if (parsed.kind == 'transaction' && parsed.amount != null) {
      return Ai3Reply(
        provider: 'local_engine',
        model: 'finora-engine-3',
        text:
            'Đã nhận diện nhanh ${parsed.type == 'income' ? 'Thu nhập' : 'Chi tiêu'} ${parsed.amount} ₫${parsed.merchantName != null ? ' tại ${parsed.merchantName}' : ''}. Chạm xác nhận để ghi sổ.',
        drafts: [parsed],
        followUps: const [
          'Hôm nay còn chi an toàn bao nhiêu?',
          'Nên quẹt thẻ tín dụng nào hôm nay?',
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
      text: 'Phân tích nhanh FINORA 3.0:\n$lines',
      followUps: const [
        'Hôm nay còn chi an toàn bao nhiêu?',
        'Nên quẹt thẻ tín dụng nào hôm nay?',
        'Dự báo dòng tiền 30 ngày tới',
      ],
    );
  }
}
