import 'package:equatable/equatable.dart';

class WalletEntity extends Equatable {
  final String userId;
  final double balance;

  const WalletEntity({
    required this.userId,
    required this.balance,
  });

  @override
  List<Object?> get props => [userId, balance];
}

enum TransactionType { credit, debit }

class TransactionEntity extends Equatable {
  final String id;
  final TransactionType type;
  final double amount;
  final String description;
  final DateTime timestamp;
  final String? relatedHostId;

  const TransactionEntity({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.timestamp,
    this.relatedHostId,
  });

  @override
  List<Object?> get props => [
        id,
        type,
        amount,
        description,
        timestamp,
        relatedHostId,
      ];
}

class ValidationResult extends Equatable {
  final bool isAllowed;
  final double requiredAmount;
  final double currentBalance;

  const ValidationResult({
    required this.isAllowed,
    required this.requiredAmount,
    required this.currentBalance,
  });

  @override
  List<Object?> get props => [isAllowed, requiredAmount, currentBalance];
}
