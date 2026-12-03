part of 'account_bloc.dart';

abstract class AccountEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadAccounts extends AccountEvent {}

class AddAccount extends AccountEvent {
  AddAccount(this.account);

  final AccountModel account;

  @override
  List<Object?> get props => [account];
}

class UpdateAccount extends AccountEvent {
  UpdateAccount(this.account);

  final AccountModel account;

  @override
  List<Object?> get props => [account];
}

class DeleteAccount extends AccountEvent {
  DeleteAccount(this.accountId);

  final String accountId;

  @override
  List<Object?> get props => [accountId];
}

class SetDefaultAccount extends AccountEvent {
  SetDefaultAccount(this.accountId);

  final String accountId;

  @override
  List<Object?> get props => [accountId];
}
