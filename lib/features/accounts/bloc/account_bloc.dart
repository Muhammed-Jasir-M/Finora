import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:finora/data/models/account/account_model.dart';
import 'package:finora/data/repositories/account_repository.dart';
import 'package:finora/data/repositories/transaction_repository.dart';

part 'account_event.dart';
part 'account_state.dart';

class AccountBloc extends Bloc<AccountEvent, AccountState> {
  AccountBloc({
    required AccountRepository repository,
    required TransactionRepository transactionRepository,
  })  : _repository = repository,
        _transactionRepository = transactionRepository,
        super(AccountInitial()) {
    on<LoadAccounts>(_onLoadAccounts);
    on<AddAccount>(_onAddAccount);
    on<UpdateAccount>(_onUpdateAccount);
    on<DeleteAccount>(_onDeleteAccount);
    on<SetDefaultAccount>(_onSetDefaultAccount);

    add(LoadAccounts());
  }

  final AccountRepository _repository;
  final TransactionRepository _transactionRepository;

  AccountRepository get repository => _repository;

  Future<({
    List<AccountModel> accounts,
    Map<String, double> balances,
    String? defaultAccountId,
  })> _loadSnapshot() async {
    final accounts = _repository.getAll()
      ..sort((a, b) => (b.isDefault ? 1 : 0).compareTo(a.isDefault ? 1 : 0));
    final transactions = await _transactionRepository.getAll();
    final balances = _repository.calculateAllBalances(accounts, transactions);
    final defaultId = _repository.getDefaultAccount(accounts)?.id;
    return (
      accounts: accounts,
      balances: balances,
      defaultAccountId: defaultId,
    );
  }

  Future<void> _onLoadAccounts(
    LoadAccounts event,
    Emitter<AccountState> emit,
  ) async {
    if (state is AccountInitial) {
      emit(AccountLoading());
    }
    try {
      final snapshot = await _loadSnapshot();
      emit(AccountLoaded(
        accounts: snapshot.accounts,
        balances: snapshot.balances,
        defaultAccountId: snapshot.defaultAccountId,
      ));
    } catch (_) {
      emit(AccountError('Unable to load accounts. Please try again.'));
    }
  }

  Future<void> _onAddAccount(
    AddAccount event,
    Emitter<AccountState> emit,
  ) async {
    try {
      if (event.account.isDefault) {
        for (final existing in _repository.getAll()) {
          if (existing.isDefault) {
            await _repository.update(existing.copyWith(isDefault: false));
          }
        }
      }
      await _repository.add(event.account);
      final snapshot = await _loadSnapshot();
      emit(AccountSuccess(
        accounts: snapshot.accounts,
        balances: snapshot.balances,
        defaultAccountId: snapshot.defaultAccountId,
        message: 'Account "${event.account.name}" added.',
      ));
    } catch (_) {
      emit(AccountError('Unable to add account. Please try again.'));
    }
  }

  Future<void> _onUpdateAccount(
    UpdateAccount event,
    Emitter<AccountState> emit,
  ) async {
    try {
      if (event.account.isDefault) {
        for (final existing in _repository.getAll()) {
          if (existing.id != event.account.id && existing.isDefault) {
            await _repository.update(existing.copyWith(isDefault: false));
          }
        }
      }
      await _repository.update(event.account);
      final snapshot = await _loadSnapshot();
      emit(AccountSuccess(
        accounts: snapshot.accounts,
        balances: snapshot.balances,
        defaultAccountId: snapshot.defaultAccountId,
        message: 'Account "${event.account.name}" updated.',
      ));
    } catch (_) {
      emit(AccountError('Unable to update account. Please try again.'));
    }
  }

  Future<void> _onDeleteAccount(
    DeleteAccount event,
    Emitter<AccountState> emit,
  ) async {
    try {
      final existing = _repository.getAll();
      if (existing.length <= 1) {
        emit(AccountError('At least one account is required.'));
        final snapshot = await _loadSnapshot();
        emit(AccountLoaded(
          accounts: snapshot.accounts,
          balances: snapshot.balances,
          defaultAccountId: snapshot.defaultAccountId,
        ));
        return;
      }

      final target = existing.where((a) => a.id == event.accountId).firstOrNull;
      if (target != null && target.isDefault) {
        final replacement = existing.firstWhere((a) => a.id != event.accountId);
        await _repository.setDefault(replacement.id);
      }

      await _repository.delete(event.accountId);
      final snapshot = await _loadSnapshot();
      emit(AccountSuccess(
        accounts: snapshot.accounts,
        balances: snapshot.balances,
        defaultAccountId: snapshot.defaultAccountId,
        message: 'Account removed.',
      ));
    } catch (_) {
      emit(AccountError('Unable to delete account. Please try again.'));
    }
  }

  Future<void> _onSetDefaultAccount(
    SetDefaultAccount event,
    Emitter<AccountState> emit,
  ) async {
    try {
      await _repository.setDefault(event.accountId);
      final snapshot = await _loadSnapshot();
      emit(AccountSuccess(
        accounts: snapshot.accounts,
        balances: snapshot.balances,
        defaultAccountId: snapshot.defaultAccountId,
        message: 'Default account updated.',
      ));
    } catch (_) {
      emit(AccountError('Unable to update default account.'));
    }
  }
}
