class BottomNavState {
  final int selectedIndex;
  final int wealthSubTab; // 0 = Budget, 1 = Goals, 2 = Assets, 3 = Debts

  const BottomNavState(this.selectedIndex, {this.wealthSubTab = 0});
}
