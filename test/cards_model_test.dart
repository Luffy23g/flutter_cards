import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_cards/cards_model.dart';

void main() {
  test('freeze affects only the selected card', () {
    final m = CardsModel();
    m.toggleFreeze();
    expect(m.isFrozen, true);
    m.select(1);
    expect(m.isFrozen, false);
    expect(m.isFrozenAt(0), true);
    m.select(0);
    m.toggleFreeze();
    expect(m.isFrozen, false);
    m.dispose();
  });

  test('settings are locked while frozen', () {
    final m = CardsModel();
    m.toggleFreeze();
    m.setSetting('Contactless payments', false);
    expect(m.settings['Contactless payments'], true);
    m.toggleFreeze();
    m.setSetting('Contactless payments', false);
    expect(m.settings['Contactless payments'], false);
    m.dispose();
  });

  test('setLimit updates the card and shows a toast', () {
    final m = CardsModel();
    m.setLimit(12500);
    expect(m.card.limit, 12500);
    expect(m.toast, 'Limit set to \$12,500');
    m.dispose();
  });

  test('details flip resets when another card is selected', () {
    final m = CardsModel();
    m.toggleDetails();
    expect(m.detailsShown, true);
    m.select(1);
    expect(m.detailsShown, false);
    m.dispose();
  });

  test('money formatting and remaining', () {
    expect(money(3240.5, cents: true), '\$3,240.50');
    expect(money(5000), '\$5,000');
    expect(CardsModel().card.remaining, 1759.5);
  });
}