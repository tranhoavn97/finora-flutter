import 'package:flutter_test/flutter_test.dart';
import 'package:finora/core/constants/vnlogos_registry.dart';
import 'package:finora/core/services/smart_category_classifier.dart';
import 'package:finora/data/models/category.dart';
import 'package:finora/data/models/transaction.dart';
import 'package:finora/data/models/wallet.dart';
import 'package:finora/data/services/wallet_repository.dart';

void main() {
  group('FINORA 3.1 Linked Refunds, Credit Limit & Smart Category', () {
    test('refund restores normal wallet balance and reduces credit card debt', () {
      const bank = Wallet(
        id: 'w_bank',
        name: 'MB Bank',
        type: 'bank',
        initialBalance: 5000000,
        hasInitialBalance: true,
        balance: 5000000,
      );
      const card = Wallet(
        id: 'w_tcb',
        name: 'Techcombank Visa',
        type: 'credit_card',
        creditLimit: 20000000,
        initialDebt: 0,
        hasInitialDebt: true,
        currentDebt: 0,
      );

      final txs = [
        const TransactionModel(
          id: 'e1',
          type: 'expense',
          amount: 500000,
          walletId: 'w_bank',
          note: 'Shopee',
        ),
        const TransactionModel(
          id: 'r1',
          type: 'refund',
          amount: 150000,
          walletId: 'w_bank',
          linkedTransactionId: 'e1',
          linkedTransactionAmount: 500000,
          note: 'Hoàn tiền: Shopee',
        ),
        const TransactionModel(
          id: 'e2',
          type: 'expense',
          amount: 726060,
          walletId: 'w_tcb',
          note: 'Shopee TCB',
        ),
        const TransactionModel(
          id: 'r2',
          type: 'refund',
          amount: 226060,
          walletId: 'w_tcb',
          linkedTransactionId: 'e2',
          linkedTransactionAmount: 726060,
          note: 'Hoàn 1 phần TCB',
        ),
      ];

      final computed =
          WalletRepository.computeWalletsWithBalances([bank, card], txs);
      final resBank = computed.firstWhere((w) => w.id == 'w_bank');
      final resCard = computed.firstWhere((w) => w.id == 'w_tcb');

      expect(resBank.balance, 4650000);
      expect(resCard.currentDebt, 500000);
      expect(resCard.balance, 19500000); // available credit limit

      final refundSummary = WalletRepository.computeExpenseRefundSummary(txs);
      expect(refundSummary['e1']?.refundedTotal, 150000);
      expect(refundSummary['e1']?.netAmount, 350000);
      expect(refundSummary['e2']?.refundedTotal, 226060);
      expect(refundSummary['e2']?.netAmount, 500000);
    });

    test('increasing credit card limit keeps currentDebt intact and raises available limit', () {
      const upgradedCard = Wallet(
        id: 'w_tcb',
        name: 'Techcombank Visa',
        type: 'credit_card',
        creditLimit: 35000000, // increased from 20tr -> 35tr
        initialDebt: 1000000,
        hasInitialDebt: true,
        currentDebt: 1000000,
      );
      final computed = WalletRepository.computeWalletsWithBalances(
        [upgradedCard],
        const [
          TransactionModel(
            id: 'e_card',
            type: 'expense',
            amount: 500000,
            walletId: 'w_tcb',
          ),
        ],
      );
      expect(computed.single.currentDebt, 1500000);
      expect(computed.single.balance, 33500000);
    });

    test('SmartCategoryClassifier detects Vietnamese brands and personal history', () {
      const cats = [
        Category(id: 'c_food', name: 'Ăn uống', categoryGroup: 'expense'),
        Category(id: 'c_shop', name: 'Mua sắm', categoryGroup: 'expense'),
        Category(id: 'c_move', name: 'Di chuyển', categoryGroup: 'expense'),
      ];

      final shopee = SmartCategoryClassifier.classify(
        rawText: 'Thanh toán đơn Shopee Mall',
        categories: cats,
      );
      expect(shopee?.category.id, 'c_shop');

      final highlands = SmartCategoryClassifier.classify(
        rawText: 'Highlands Coffee sáng',
        categories: cats,
      );
      expect(highlands?.category.id, 'c_food');

      final memoryHit = SmartCategoryClassifier.classify(
        rawText: 'Tiệm Chú Tư đầu hẻm',
        categories: cats,
        history: const [
          TransactionModel(
            id: 'h1',
            type: 'expense',
            categoryId: 'c_food',
            note: 'Tiệm Chú Tư đầu hẻm',
          ),
        ],
      );
      expect(memoryHit?.category.id, 'c_food');
    });

    test('VnLogosRegistry.matchDishInText detects Vietnamese dishes from notes', () {
      expect(VnLogosRegistry.matchDishInText('Phở bò tái sáng')?.vnId, 'pho-bo');
      expect(VnLogosRegistry.matchDishInText('Cà phê trứng Giảng')?.vnId, 'ca-phe-trung');
      expect(VnLogosRegistry.matchDishInText('Bánh mì pate trứng')?.vnId, 'banh-mi-hoi-an');
      expect(VnLogosRegistry.matchDishInText('Cơm tấm sườn bì')?.vnId, 'com-tam');
    });

    test('multi-select refund splits across linked expenses cleanly', () {
      final txs = [
        const TransactionModel(id: 'e1', type: 'expense', amount: 400000),
        const TransactionModel(id: 'e2', type: 'expense', amount: 200000),
        const TransactionModel(
          id: 'r_multi',
          type: 'refund',
          amount: 300000,
          linkedTransactionIds: ['e1', 'e2'],
        ),
      ];
      final map = WalletRepository.computeExpenseRefundSummary(txs);
      expect(map['e1']?.refundedTotal, 200000);
      expect(map['e1']?.netAmount, 200000);
      expect(map['e2']?.refundedTotal, 100000);
      expect(map['e2']?.netAmount, 100000);
    });
  });
}
