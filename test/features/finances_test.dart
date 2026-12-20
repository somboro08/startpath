
import 'package:flutter_test/flutter_test.dart';
import 'package:pilotage/domain/entities/entities.dart';
import 'package:pilotage/domain/enums/enums.dart';
import 'package:pilotage/features/finances/finances_screen.dart';

void main() {
  test('balanceFrom sums correctly', () {
    final now = DateTime(2026, 1, 1);
    final txs = [
      Transaction(
        id: '1',
        kind: TransactionKind.contribution,
        amountMinor: 10000,
        currency: 'XOF',
        occurredAt: now,
      ),
      Transaction(
        id: '2',
        kind: TransactionKind.income,
        amountMinor: 5000,
        currency: 'XOF',
        occurredAt: now,
      ),
      Transaction(
        id: '3',
        kind: TransactionKind.expense,
        amountMinor: 3000,
        currency: 'XOF',
        occurredAt: now,
      ),
    ];
    expect(balanceFrom(txs), 120.0);
  });
}
