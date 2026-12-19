import 'package:cloud_firestore/cloud_firestore.dart';

/// Região de entrega da frota própria, definida por uma faixa de CEP.
///
/// Documento na coleção `shipping_zones`:
/// ```json
/// {
///   "name": "Fortaleza - Centro",
///   "cepStart": "60000000",
///   "cepEnd": "60199999",
///   "price": 49.9,
///   "freeAbove": 1500,
///   "deliveryDays": 2,
///   "priority": 0,
///   "active": true
/// }
/// ```
class ShippingZone {
  const ShippingZone({
    required this.id,
    required this.name,
    required this.cepStart,
    required this.cepEnd,
    required this.price,
    required this.deliveryDays,
    this.freeAbove,
    this.priority = 0,
    this.active = true,
  });

  factory ShippingZone.fromMap(String id, Map<String, dynamic> data) {
    return ShippingZone(
      id: id,
      name: data['name'] as String? ?? '',
      cepStart: parseCep(data['cepStart']?.toString()) ?? 0,
      cepEnd: parseCep(data['cepEnd']?.toString()) ?? 0,
      price: (data['price'] as num?)?.toDouble() ?? 0,
      deliveryDays: (data['deliveryDays'] as num?)?.toInt() ?? 0,
      freeAbove: (data['freeAbove'] as num?)?.toDouble(),
      priority: (data['priority'] as num?)?.toInt() ?? 0,
      active: data['active'] as bool? ?? true,
    );
  }

  factory ShippingZone.fromDocument(DocumentSnapshot doc) => ShippingZone.fromMap(
      doc.id, (doc.data() as Map<String, dynamic>?) ?? const {});

  final String id;
  final String name;

  /// CEP inicial e final da faixa, como inteiros de 8 dígitos.
  final int cepStart;
  final int cepEnd;

  /// Valor do frete para a região.
  final double price;

  /// Prazo em dias úteis após a separação do pedido.
  final int deliveryDays;

  /// Subtotal a partir do qual o frete é grátis. Nulo = nunca grátis.
  final double? freeAbove;

  /// Quando faixas se sobrepõem, vence a de maior prioridade. Permite
  /// cadastrar uma faixa larga (a cidade) e exceções (um bairro).
  final int priority;

  final bool active;

  bool contains(int cep) => active && cep >= cepStart && cep <= cepEnd;
}

/// Resultado do cálculo de frete para um CEP.
class ShippingQuote {
  const ShippingQuote({
    required this.zone,
    required this.cep,
    required this.price,
  });

  final ShippingZone zone;
  final int cep;
  final double price;

  bool get isFree => price == 0;
  int get deliveryDays => zone.deliveryDays;
}

/// Converte "60.150-160", "60150160" ou "60150-160" em 60150160. Retorna
/// nulo se não houver exatamente 8 dígitos.
int? parseCep(String? value) {
  if (value == null) return null;
  final digits = value.replaceAll(RegExp(r'\D'), '');
  if (digits.length != 8) return null;
  return int.parse(digits);
}

/// Formata 60150160 como "60150-160".
String formatCep(int cep) {
  final s = cep.toString().padLeft(8, '0');
  return '${s.substring(0, 5)}-${s.substring(5)}';
}

/// Escolhe a região que atende o CEP e calcula o valor do frete.
/// Retorna nulo quando a loja não entrega no CEP.
ShippingQuote? quoteShipping(
  List<ShippingZone> zones,
  int cep, {
  required double subtotal,
}) {
  final matches = zones.where((z) => z.contains(cep)).toList()
    ..sort((a, b) {
      final byPriority = b.priority.compareTo(a.priority);
      if (byPriority != 0) return byPriority;
      // Sem prioridade definida, vence a faixa mais estreita (mais específica).
      return (a.cepEnd - a.cepStart).compareTo(b.cepEnd - b.cepStart);
    });
  if (matches.isEmpty) return null;
  final zone = matches.first;
  final free = zone.freeAbove != null && subtotal >= zone.freeAbove!;
  return ShippingQuote(zone: zone, cep: cep, price: free ? 0 : zone.price);
}
