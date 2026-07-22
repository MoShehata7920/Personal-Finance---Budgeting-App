import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AppIcons {
  static const _iconlyPkg = 'flutter_iconly';
  static const _iconlyBroken = 'IconlyBroken';

  static const home = IconData(0xe035, fontFamily: _iconlyBroken, fontPackage: _iconlyPkg);
  static const transactions = Icons.list_alt;
  static const budget = IconData(0xe062, fontFamily: _iconlyBroken, fontPackage: _iconlyPkg);
  static const settings = IconData(0xe04f, fontFamily: _iconlyBroken, fontPackage: _iconlyPkg);
  static const person = Icons.person;
  static const shoppingCart = Icons.shopping_cart;
  static const filter = IconData(0xe02f, fontFamily: _iconlyBroken, fontPackage: _iconlyPkg);
  static const add = Icons.add;
  static const mode = Icons.dark_mode;
  static const info = Icons.info_outline;
  static const camera = IconData(0xe021, fontFamily: _iconlyBroken, fontPackage: _iconlyPkg);
  static const category = IconData(0xe022, fontFamily: _iconlyBroken, fontPackage: _iconlyPkg);

  static const List<IconData> categoriesIcons = [
    Icons.shopping_cart,
    Icons.fastfood,
    Icons.directions_car,
    Icons.home,
    Icons.local_gas_station,
    Icons.medical_services,
    Icons.movie,
    Icons.sports_soccer,
    Icons.music_note,
    Icons.games,
    Icons.flight,
    Icons.restaurant,
    Icons.nightlife,
    Icons.school,
    Icons.laptop_mac,
    Icons.work,
    Icons.menu_book,
    Icons.fitness_center,
    Icons.pets,
    Icons.coffee,
    Icons.shopping_bag,
    Icons.spa,
    Icons.volunteer_activism,
    Icons.attach_money,
    Icons.money_off,
    Icons.credit_card,
    Icons.account_balance,
  ];

  static const delete = IconData(0xe027, fontFamily: _iconlyBroken, fontPackage: _iconlyPkg);
  static const edit = IconData(0xe02d, fontFamily: _iconlyBroken, fontPackage: _iconlyPkg);
  static const logout = IconData(0xe03d, fontFamily: _iconlyBroken, fontPackage: _iconlyPkg);
  static const email = Icons.email_outlined;
  static const github = FontAwesomeIcons.github;
  static const instagram = FontAwesomeIcons.instagram;
  static const facebook = FontAwesomeIcons.facebook;
}
