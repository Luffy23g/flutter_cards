import 'dart:async';
import 'package:flutter/material.dart';

String money(num v, {bool cents = false}) {
  final s = v.toStringAsFixed(cents ? 2 : 0);
  final parts = s.split('.');
  final whole = parts[0]
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
  return '\$$whole${cents ? '.${parts[1]}' : ''}';
}

class Spend {
  final String name;
  final IconData icon;
  final double amount;
  const Spend(this.name, this.icon, this.amount);
}

class BankCard {
  final String name, label, kind, last4, number, expiry, cvv, pin, tier;
  final double spent;
  final List<Color> colors;
  final List<Spend> spending;
  double limit;
  BankCard({
    required this.name,
    required this.label,
    required this.kind,
    required this.last4,
    required this.number,
    required this.expiry,
    required this.cvv,
    required this.pin,
    this.tier = 'Platinum',
    required this.spent,
    required this.limit,
    required this.colors,
    required this.spending,
  });
  double get remaining => limit - spent;
}

class CardsModel extends ChangeNotifier {
  final cards = <BankCard>[
    BankCard(
      name: 'Everyday', label: 'EVERYDAY', kind: 'Physical', last4: '4821',
      number: '4821 7730 1192 4821', expiry: '08/29', cvv: '382', pin: '4071',
      spent: 3240.50, limit: 5000,
      colors: const [Color(0xFFD2D2D5), Color(0xFF9C9CA1)],
      spending: const [
        Spend('Shopping', Icons.shopping_bag_outlined, 1360.20),
        Spend('Dining', Icons.restaurant_outlined, 842.30),
        Spend('Transport', Icons.directions_car_outlined, 583.40),
        Spend('Bills', Icons.receipt_long_outlined, 454.60),
      ],
    ),
    BankCard(
      name: 'Online', label: 'ONLINE · VIRTUAL', kind: 'Virtual', last4: '0937',
      number: '4021 5588 3301 0937', expiry: '11/28', cvv: '615', pin: '1234',
      tier: 'Silver', spent: 680.21, limit: 1500,
      colors: const [Color(0xFFDCDDE0), Color(0xFFABACB1)],
      spending: const [
        Spend('Shopping', Icons.shopping_bag_outlined, 316.80),
        Spend('Dining', Icons.restaurant_outlined, 175.60),
        Spend('Transport', Icons.directions_car_outlined, 120.41),
        Spend('Bills', Icons.receipt_long_outlined, 67.40),
      ],
    ),
    BankCard(
      name: 'Travel', label: 'TRAVEL', kind: 'Physical', last4: '6610',
      number: '4821 1904 7752 6610', expiry: '03/30', cvv: '204', pin: '2580',
      tier: 'Gold', spent: 1872.38, limit: 7500,
      colors: const [Color(0xFFDCC594), Color(0xFFB89B5C)],
      spending: const [
        Spend('Flights', Icons.flight_outlined, 973.15),
        Spend('Shopping', Icons.shopping_bag_outlined, 412.50),
        Spend('Dining', Icons.restaurant_outlined, 306.73),
        Spend('Transport', Icons.directions_car_outlined, 180.00),
      ],
    ),
  ];

  int selected = 0;
  bool detailsShown = false;
  String? toast;
  Timer? _timer;
  final Set<int> _frozen = {};
  final Map<String, bool> settings = {
    'Contactless payments': true,
    'Online purchases': true,
    'ATM withdrawals': true,
    'Spending abroad': false,
  };

  BankCard get card => cards[selected];
  bool get isFrozen => _frozen.contains(selected);
  bool isFrozenAt(int i) => _frozen.contains(i);

  void select(int i) {
    selected = i;
    detailsShown = false;
    notifyListeners();
  }

  void toggleFreeze() {
    isFrozen ? _frozen.remove(selected) : _frozen.add(selected);
    notifyListeners();
  }

  void toggleDetails() {
    detailsShown = !detailsShown;
    notifyListeners();
  }

  void setSetting(String key, bool value) {
    if (isFrozen) return;
    settings[key] = value;
    notifyListeners();
  }

  void setLimit(double v) {
    card.limit = v;
    toast = 'Limit set to ${money(v)}';
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 3), () {
      toast = null;
      notifyListeners();
    });
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}