import 'package:equatable/equatable.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';

abstract class BudgetState extends Equatable {
  @override
  List<Object?> get props => [];
}

class BudgetInitial extends BudgetState {}

class BudgetLoaded extends BudgetState {
  final BudgetModel budget;
  final DateTime selectedMonth;

  BudgetLoaded(this.budget, {DateTime? selectedMonth})
      : selectedMonth = selectedMonth != null
            ? DateTime(selectedMonth.year, selectedMonth.month)
            : DateTime(DateTime.now().year, DateTime.now().month);

  @override
  List<Object?> get props => [budget, selectedMonth];
}

class BudgetError extends BudgetState {
  final String message;

  BudgetError(this.message);

  @override
  List<Object?> get props => [message];
}
