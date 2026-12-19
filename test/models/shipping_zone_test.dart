import 'package:bemestarcem/models/shipping_zone.dart';
import 'package:flutter_test/flutter_test.dart';

ShippingZone zone(String id, String start, String end, double price,
        {double? freeAbove, int priority = 0, bool active = true}) =>
    ShippingZone.fromMap(id, {
      'name': id,
      'cepStart': start,
      'cepEnd': end,
      'price': price,
      'deliveryDays': 2,
      'freeAbove': freeAbove,
      'priority': priority,
      'active': active,
    });

void main() {
  group('parseCep', () {
    test('aceita formatos comuns', () {
      expect(parseCep('60150-160'), 60150160);
      expect(parseCep('60.150-160'), 60150160);
      expect(parseCep('60150160'), 60150160);
    });

    test('rejeita CEP incompleto', () {
      expect(parseCep('6015016'), isNull);
      expect(parseCep(''), isNull);
      expect(parseCep(null), isNull);
    });

    test('formatCep mantém zeros à esquerda', () {
      expect(formatCep(1001000), '01001-000');
    });
  });

  group('quoteShipping', () {
    final zones = [
      zone('cidade', '60000-000', '61699-999', 59.9, freeAbove: 2000),
      zone('bairro', '60150-000', '60150-999', 29.9),
      zone('inativa', '62000-000', '62999-999', 10, active: false),
    ];

    test('usa a faixa mais específica quando há sobreposição', () {
      final q = quoteShipping(zones, 60150160, subtotal: 100)!;
      expect(q.zone.id, 'bairro');
      expect(q.price, 29.9);
    });

    test('usa a faixa da cidade fora do bairro', () {
      final q = quoteShipping(zones, 60800000, subtotal: 100)!;
      expect(q.zone.id, 'cidade');
      expect(q.price, 59.9);
    });

    test('frete grátis acima do valor mínimo', () {
      final q = quoteShipping(zones, 60800000, subtotal: 2500)!;
      expect(q.isFree, isTrue);
    });

    test('prioridade vence a faixa mais estreita', () {
      final withPriority = [
        ...zones,
        zone('promo', '60000-000', '61699-999', 0, priority: 10),
      ];
      expect(quoteShipping(withPriority, 60150160, subtotal: 1)!.zone.id,
          'promo');
    });

    test('ignora região inativa e retorna nulo fora da área', () {
      expect(quoteShipping(zones, 62500000, subtotal: 100), isNull);
      expect(quoteShipping(zones, 1001000, subtotal: 100), isNull);
    });
  });
}
