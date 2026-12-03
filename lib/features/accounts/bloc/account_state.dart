part of 'account_bloc.dart';

abstract class AccountState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AccountInitial extends AccountState {}

class AccountLoading extends AccountState {}

class AccountLoaded extends AccountState {
  AccountLoaded({
    required this.accounts,
    required this.balances,
    this.defaultAccountId,
  });

  final List<AccountModel> accounts;
  final Map<String, double> balances;
  final String? defaultAccountId;

  double get totalBalance =>
      balances.values.fold<double>(0.0, (sum, value) => sum + value);

  AccountModel? get defaultAccount {
    for (final account in accounts) {
      if (account.id == defaultAccountId || account.isDefault) {
        return account;
      }
    }
    return accounts.isNotEmpty ? accounts.first : null;
  }

  double balanceFor(String accountId) => balances[accountId] ?? 0.0;

  @override
  List<Object?> get props => [accounts, balances, defaultAccountId];
}

class AccountSuccess extends AccountLoaded {
  AccountSuccess({
    required super.accounts,
    required super.balances,
    super.defaultAccountId,
    required this.message,
  });

  final String message;

  @override
  List<Object?> get props => [accounts, balances, defaultAccountId, message];
}

class AccountError extends AccountState {
  AccountError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
