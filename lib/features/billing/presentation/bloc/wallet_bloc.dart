import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/socket_service.dart';
import '../../../../core/utils/use_case.dart';
import '../../domain/entities/wallet_entity.dart';
import '../../domain/usecases/get_transaction_history.dart';
import '../../domain/usecases/get_wallet_balance.dart';
import '../../domain/usecases/purchase_credits.dart';
import '../../domain/usecases/validate_minimum_balance.dart';

part 'wallet_event.dart';
part 'wallet_state.dart';

class WalletBloc extends Bloc<WalletEvent, WalletState> {
  final GetWalletBalance _getWalletBalance;
  final GetTransactionHistory _getTransactionHistory;
  final PurchaseCredits _purchaseCredits;
  final ValidateMinimumBalance _validateMinimumBalance;
  final SocketService _socketService;
  StreamSubscription? _balanceSubscription;

  WalletBloc({
    required GetWalletBalance getWalletBalance,
    required GetTransactionHistory getTransactionHistory,
    required PurchaseCredits purchaseCredits,
    required ValidateMinimumBalance validateMinimumBalance,
    required SocketService socketService,
  })  : _getWalletBalance = getWalletBalance,
        _getTransactionHistory = getTransactionHistory,
        _purchaseCredits = purchaseCredits,
        _validateMinimumBalance = validateMinimumBalance,
        _socketService = socketService,
        super(const WalletInitial()) {
    on<LoadWallet>(_onLoadWallet);
    on<RefreshWallet>(_onRefreshWallet);
    on<PurchaseCreditsRequested>(_onPurchaseCredits);
    on<ValidateBalanceRequested>(_onValidateBalance);
    on<BalanceUpdated>(_onBalanceUpdated);

    _balanceSubscription = _socketService.balanceStream.listen((balance) {
      add(BalanceUpdated(newBalance: balance));
    });
  }

  @override
  Future<void> close() {
    _balanceSubscription?.cancel();
    return super.close();
  }

  Future<void> _onLoadWallet(LoadWallet event, Emitter<WalletState> emit) async {
    emit(const WalletLoading());
    final result = await _getWalletBalance(const NoParams());
    final transactionsResult = await _getTransactionHistory(const NoParams());

    result.fold(
      (failure) => emit(WalletError(message: failure.message)),
      (wallet) {
        transactionsResult.fold(
          (failure) => emit(WalletLoaded(wallet: wallet, transactions: const [])),
          (transactions) => emit(WalletLoaded(wallet: wallet, transactions: transactions)),
        );
      },
    );
  }

  Future<void> _onRefreshWallet(RefreshWallet event, Emitter<WalletState> emit) async {
    final result = await _getWalletBalance(const NoParams());
    final transactionsResult = await _getTransactionHistory(const NoParams());

    result.fold(
      (failure) => emit(WalletError(message: failure.message)),
      (wallet) {
        transactionsResult.fold(
          (failure) => emit(WalletLoaded(wallet: wallet, transactions: const [])),
          (transactions) => emit(WalletLoaded(wallet: wallet, transactions: transactions)),
        );
      },
    );
  }

  Future<void> _onPurchaseCredits(
    PurchaseCreditsRequested event,
    Emitter<WalletState> emit,
  ) async {
    emit(const WalletLoading());
    final result = await _purchaseCredits(event.amount);
    result.fold(
      (failure) => emit(WalletError(message: failure.message)),
      (wallet) {
        emit(const PurchaseSuccess());
        add(const LoadWallet()); // Reload to get fresh balance and history
      },
    );
  }

  Future<void> _onValidateBalance(
    ValidateBalanceRequested event,
    Emitter<WalletState> emit,
  ) async {
    // We don't necessarily want a loading state here if it's a silent background guard,
    // but the objective says "show clear top-up prompt" if it fails.
    final result = await _validateMinimumBalance(event.hostId);
    result.fold(
      (failure) => emit(WalletError(message: failure.message)),
      (valResult) {
        if (!valResult.isAllowed) {
          emit(InsufficientBalance(
            requiredAmount: valResult.requiredAmount,
            currentBalance: valResult.currentBalance,
          ));
        } else {
          // You might emit a state like 'BalanceValidated' if needed,
          // but for now we just handle the failure case clearly.
        }
      },
    );
  }

  Future<void> _onBalanceUpdated(BalanceUpdated event, Emitter<WalletState> emit) async {
    final currentState = state;
    if (currentState is WalletLoaded) {
      emit(WalletLoaded(
        wallet: WalletEntity(
          userId: currentState.wallet.userId,
          balance: event.newBalance,
        ),
        transactions: currentState.transactions,
      ));
    } else {
      // If not loaded yet, just reload everything
      add(const LoadWallet());
    }
  }
}
