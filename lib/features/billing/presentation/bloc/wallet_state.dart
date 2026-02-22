part of 'wallet_bloc.dart';

abstract class WalletState extends Equatable {
  const WalletState();

  @override
  List<Object?> get props => [];
}

class WalletInitial extends WalletState {
  const WalletInitial();
}

class WalletLoading extends WalletState {
  const WalletLoading();
}

class WalletLoaded extends WalletState {
  final WalletEntity wallet;
  final List<TransactionEntity> transactions;

  const WalletLoaded({required this.wallet, required this.transactions});

  @override
  List<Object?> get props => [wallet, transactions];
}

class WalletError extends WalletState {
  final String message;

  const WalletError({required this.message});

  @override
  List<Object?> get props => [message];
}

class PurchaseSuccess extends WalletState {
  const PurchaseSuccess();
}

class InsufficientBalance extends WalletState {
  final double requiredAmount;
  final double currentBalance;

  const InsufficientBalance({
    required this.requiredAmount,
    required this.currentBalance,
  });

  @override
  List<Object?> get props => [requiredAmount, currentBalance];
}
