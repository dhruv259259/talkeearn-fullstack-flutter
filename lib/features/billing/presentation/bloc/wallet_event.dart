part of 'wallet_bloc.dart';

abstract class WalletEvent extends Equatable {
  const WalletEvent();

  @override
  List<Object?> get props => [];
}

class LoadWallet extends WalletEvent {
  const LoadWallet();
}

class RefreshWallet extends WalletEvent {
  const RefreshWallet();
}

class PurchaseCreditsRequested extends WalletEvent {
  final double amount;

  const PurchaseCreditsRequested({required this.amount});

  @override
  List<Object?> get props => [amount];
}

class ValidateBalanceRequested extends WalletEvent {
  final String hostId;

  const ValidateBalanceRequested({required this.hostId});

  @override
  List<Object?> get props => [hostId];
}

class BalanceUpdated extends WalletEvent {
  final double newBalance;

  const BalanceUpdated({required this.newBalance});

  @override
  List<Object?> get props => [newBalance];
}
