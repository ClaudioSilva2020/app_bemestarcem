import 'package:bemestarcem/models/shipping_zone.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Carrega as regiões de entrega e guarda o último CEP consultado, para que o
/// cliente não precise digitar de novo no produto e no carrinho.
class ShippingManager extends ChangeNotifier {
  ShippingManager() {
    loadZones();
  }

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<ShippingZone> zones = [];
  bool loading = false;
  String? error;

  int? _cep;
  int? get cep => _cep;

  Future<void> loadZones() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final snapshot = await _firestore
          .collection('shipping_zones')
          .where('active', isEqualTo: true)
          .get();
      zones = snapshot.docs.map(ShippingZone.fromDocument).toList();
    } catch (_) {
      error = 'Não foi possível carregar as regiões de entrega.';
    }
    loading = false;
    notifyListeners();
  }

  set cep(int? value) {
    _cep = value;
    notifyListeners();
  }

  /// Frete para o CEP salvo. Nulo se não há CEP ou a loja não entrega nele.
  ShippingQuote? quoteFor(double subtotal) {
    if (_cep == null) return null;
    return quoteShipping(zones, _cep!, subtotal: subtotal);
  }
}
