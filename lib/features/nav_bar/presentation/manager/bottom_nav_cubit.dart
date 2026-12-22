import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:budget_master/features/nav_bar/presentation/manager/bottom_nav_state.dart';

class BottomNavCubit extends Cubit<BottomNavState> {
  BottomNavCubit() : super(const BottomNavState(0));

  void changeTab(int index) {
    emit(BottomNavState(index, wealthSubTab: state.wealthSubTab));
  }

  void openWealthSubTab(int subTab) {
    emit(BottomNavState(2, wealthSubTab: subTab));
  }

  void setWealthSubTab(int subTab) {
    emit(BottomNavState(state.selectedIndex, wealthSubTab: subTab));
  }
}
