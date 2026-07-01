import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/api_service.dart';
import 'transaction_event.dart';
import 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final ApiService apiService;

  TransactionBloc({required this.apiService}) : super(TransactionInitial()) {
    on<LoadTransactions>(_onLoadTransactions);
    on<LoadSummary>(_onLoadSummary);
    on<AddTransaction>(_onAddTransaction);
    on<UpdateTransaction>(_onUpdateTransaction);
    on<DeleteTransaction>(_onDeleteTransaction);
  }

  Future<void> _onLoadTransactions(
      LoadTransactions event, Emitter<TransactionState> emit) async {
    emit(TransactionLoading());
    try {
      final transactions = await apiService.getTransactions();
      final summary = await apiService.getSummary();
      emit(TransactionLoaded(transactions: transactions, summary: summary));
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onLoadSummary(
      LoadSummary event, Emitter<TransactionState> emit) async {
    try {
      final transactions = await apiService.getTransactions();
      final summary = await apiService.getSummary();
      emit(TransactionLoaded(transactions: transactions, summary: summary));
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onAddTransaction(
      AddTransaction event, Emitter<TransactionState> emit) async {
    try {
      await apiService.createTransaction(event.transaction);
      add(LoadTransactions());
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onUpdateTransaction(
      UpdateTransaction event, Emitter<TransactionState> emit) async {
    try {
      await apiService.updateTransaction(event.id, event.transaction);
      add(LoadTransactions());
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onDeleteTransaction(
      DeleteTransaction event, Emitter<TransactionState> emit) async {
    try {
      await apiService.deleteTransaction(event.id);
      add(LoadTransactions());
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }
}
