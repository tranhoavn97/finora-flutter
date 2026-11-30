import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:finora/core/services/bank_notification_parser.dart';
import 'package:finora/data/models/transaction.dart';
import 'package:finora/data/models/wallet.dart';
import 'package:finora/data/services/ai_3_service.dart';
import 'package:finora/data/services/wallet_repository.dart';

void main() {
  group('FINORA 3.0.1 Bank Notification Ad-Blocker & Auto-Detection', () {
    test('blocks Vietnamese bank ads, vouchers, loans, cashback campaigns & login alerts', () {
      const ads = [
        (
          'MB Bank',
          'Ưu đãi hoàn tiền lên đến 500.000đ khi mở thẻ tín dụng ngay hôm nay!'
        ),
        (
          'Vietcombank',
          'Vay tiêu dùng nhanh hạn mức 500.000.000 VND lãi suất chỉ từ 6.5%/năm'
        ),
        (
          'Techcombank',
          'Chúc mừng sinh nhật! Tặng ngay voucher 200.000đ, khám phá ngay!'
        ),
        (
          'VPBank NEO',
          'Quay số trúng thưởng 1.000.000.000đ - Tham gia ngay!'
        ),
        (
          'Ví MoMo',
          'Flash sale giảm ngay 50% tối đa 100.000đ khi thanh toán hóa đơn'
        ),
        (
          'BIDV SmartBanking',
          'Bạn vừa đăng nhập thành công trên thiết bị mới lúc 14:20'
        ),
        (
          'TPBank',
          "Gia tăng tài sản cùng trợ lý AI T'Fox! T'Fox AI giúp bạn phân tích & gợi ý nhanh hơn. 🎁 COMBO ƯU ĐÃI CHO KHÁCH HÀNG MỚI : ✨ Nhận 5.000 điểm Loyalty khi tải và sử dụng T'Fox AI 5 ngày liên tiếp ✨ Tặng 50.000 điểm Loyalty khi giao dịch chứng khoán từ 1 Triệu 👉 Tải TPS và trải nghiệm T'Fox AI ngay!"
        ),
      ];

      for (final (title, body) in ads) {
        expect(
          BankNotificationParser.isPromotionalOrIgnored(title, body),
          isTrue,
          reason: 'Should block ad: $title - $body',
        );
        expect(
          BankNotificationParser.parse(
            rawId: 'ad_test',
            packageName: 'com.mbmobile',
            title: title,
            text: body,
          ),
          isNull,
        );
      }
    });

    test('parses real bank balance fluctuation, package bankCode, balanceAfter & vnlogos merchant', () {
      final mb = BankNotificationParser.parse(
        rawId: 'mb_1',
        packageName: 'com.mbmobile',
        title: 'Thông báo biến động số dư',
        text:
            'TK 03xxx943|GD: -15,000VND 26/11/26 08:48 |SD: 4,631,347VND|ND: QAGOPM5212 HIGHLANDS COFFEE',
      );
      expect(mb, isNotNull);
      expect(mb!.bankCode, 'mbbank');
      expect(mb.type, 'expense');
      expect(mb.amount, 15000);
      expect(mb.balanceAfter, 4631347);
      expect(mb.suggestedMerchant, isNotNull);

      final momo = BankNotificationParser.parse(
        rawId: 'momo_1',
        packageName: 'com.mservice.momotransfer',
        title: 'Ví MoMo',
        text: 'Bạn vừa thanh toán -65.000đ tại Phúc Long. Số dư ví: 1.240.000đ',
      );
      expect(momo, isNotNull);
      expect(momo!.bankCode, 'momo');
      expect(momo.amount, 65000);
      expect(momo.balanceAfter, 1240000);

      // Exact Techcombank credit card format from user screenshot
      final tcb = BankNotificationParser.parse(
        rawId: 'tcb_cc_1',
        packageName: 'vn.com.techcombank.bb.app',
        title: 'Techcombank',
        text:
            '- VND 726,060 Thẻ 4 .... .... 4842 Chi tiêu: - VND 726,060 vào 30/11/2026 lúc 14:23:02 tại Shopee... Hạn mức khả dụng: VND 17,390,518',
      );
      expect(tcb, isNotNull);
      expect(tcb!.bankCode, 'techcombank');
      expect(tcb.type, 'expense');
      expect(tcb.amount, 726060);
      expect(tcb.balanceAfter, 17390518);
      expect(tcb.accountNumber, contains('4842'));
      expect(
        BankNotificationParser.isWalletAccountMatched('4842', tcb.accountNumber),
        isTrue,
      );

      // Verify credit card limit sync reconciles currentDebt = creditLimit - availableLimit
      const cc = Wallet(
        id: 'cc_tcb',
        name: 'TCB Visa',
        type: 'credit_card',
        accountNumber: '4842',
        creditLimit: 20000000,
        initialDebt: 1500000,
        hasInitialDebt: true,
        currentDebt: 1500000,
      );
      final ccPatch = WalletRepository.computeCreditCardLimitSyncPatch(
        wallet: cc,
        availableLimitAfter: 17390518,
        txType: 'expense',
        txAmount: 726060,
        existingTransactions: const [],
        allWallets: const [cc],
      );
      expect(ccPatch.currentDebt, 2609482);
      expect(ccPatch.initialDebt + 726060, 2609482);
    });
  });

  group('FINORA 3.0.1 Wallet Balance Ledger & Sync Accuracy', () {
    test('computeBalanceSyncPatch reconciles both modern and legacy wallets to exact ending balance', () {
      const legacyWallet = Wallet(
        id: 'w_legacy',
        name: 'MB Bank',
        type: 'bank',
        initialBalance: 0,
        hasInitialBalance: false,
        balance: 5000000,
      );
      final existingTxs = [
        TransactionModel(
          id: 't1',
          amount: 1000000,
          type: 'expense',
          walletId: 'w_legacy',
          date: DateTime.now().millisecondsSinceEpoch,
        ),
      ];

      final patch = WalletRepository.computeBalanceSyncPatch(
        wallet: legacyWallet,
        targetEndBalance: 4631347,
        txType: 'expense',
        txAmount: 15000,
        existingTransactions: existingTxs,
        allWallets: const [legacyWallet],
      );

      // Simulate after creating the new tx + reconciling wallet baseline
      final reconciledWallet = Wallet(
        id: 'w_legacy',
        name: 'MB Bank',
        type: 'bank',
        initialBalance: patch.initialBalance,
        hasInitialBalance: true,
        balance: patch.balance,
      );
      final afterTxs = [
        ...existingTxs,
        TransactionModel(
          id: 't2',
          amount: 15000,
          type: 'expense',
          walletId: 'w_legacy',
          date: DateTime.now().millisecondsSinceEpoch,
        ),
      ];
      final derived = WalletRepository.computeWalletsWithBalances(
        [reconciledWallet],
        afterTxs,
      );
      expect(derived.single.balance, 4631347);
    });

    test('transfer into credit card via creditCardId reduces credit card debt', () {
      const bank = Wallet(
        id: 'w_bank',
        name: 'VCB',
        type: 'bank',
        initialBalance: 10000000,
        hasInitialBalance: true,
        balance: 10000000,
      );
      const card = Wallet(
        id: 'w_card',
        name: 'TCB Visa',
        type: 'credit_card',
        creditLimit: 30000000,
        initialDebt: 5000000,
        hasInitialDebt: true,
        currentDebt: 5000000,
      );
      final tx = TransactionModel(
        id: 'tr_cc',
        amount: 2000000,
        type: 'transfer',
        fromWalletId: 'w_bank',
        creditCardId: 'w_card',
        date: DateTime.now().millisecondsSinceEpoch,
      );
      final computed =
          WalletRepository.computeWalletsWithBalances([bank, card], [tx]);
      expect(computed.firstWhere((w) => w.id == 'w_bank').balance, 8000000);
      expect(computed.firstWhere((w) => w.id == 'w_card').currentDebt, 3000000);
    });
  });

  group('FINORA 3.0.1 AI Live Data Question-Aware Fallback', () {
    test('answers wallet balance and today spending using real derived numbers', () async {
      final failingClient = MockClient((_) async => http.Response('error', 503));
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      const wallets = [
        Wallet(
          id: 'w1',
          name: 'MB Bank Chồng',
          type: 'bank',
          ownerName: 'Chồng',
          initialBalance: 10000000,
          hasInitialBalance: true,
          balance: 10000000,
        ),
      ];
      final txs = [
        TransactionModel(
          id: 'tx1',
          amount: 150000,
          type: 'expense',
          walletId: 'w1',
          walletName: 'MB Bank Chồng',
          categoryName: 'Ăn uống',
          note: 'Phở bò',
          date: nowMs,
        ),
      ];

      final walletReply = await Ai3Service.ask(
        message: 'Số dư các ví hiện tại?',
        wallets: wallets,
        transactions: txs,
        categories: const [],
        client: failingClient,
      );
      expect(walletReply.text, contains('MB Bank Chồng'));
      expect(walletReply.text, contains('9.850.000'));

      final todayReply = await Ai3Service.ask(
        message: 'Hôm nay tôi tiêu bao nhiêu?',
        wallets: wallets,
        transactions: txs,
        categories: const [],
        client: failingClient,
      );
      expect(todayReply.text, contains('150.000'));
      expect(todayReply.text, contains('Phở bò'));
    });
  });
}
