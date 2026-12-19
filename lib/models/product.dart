import 'package:bemestarcem/config/store_config.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Origem do estoque (RF-006): pronta entrega na loja ou sob encomenda com o
/// fornecedor.
enum StockSource { local, supplier }

class Product {
  Product(
    this.image,
    this.name,
    this.description,
    this.price, {
    this.id,
    this.category = '',
    this.oldPrice,
    List<String>? images,
    this.stockSource = StockSource.local,
    this.rating,
    this.ratingCount = 0,
  }) : images = images ?? (image.isEmpty ? const [] : [image]);

  factory Product.fromDocument(DocumentSnapshot document) {
    final data = (document.data() as Map<String, dynamic>?) ?? {};
    final images = <String>[
      if (data['images'] is List)
        ...(data['images'] as List).whereType<String>(),
      if (data['images'] is! List && data['image'] is String)
        data['image'] as String,
    ];
    final oldPrice = _toDouble(data['oldPrice']);
    return Product(
      images.isEmpty ? '' : images.first,
      data['name'] as String? ?? '',
      data['description'] as String? ?? '',
      _toDouble(data['price']),
      id: document.id,
      category: data['category'] as String? ?? '',
      oldPrice: oldPrice > 0 ? oldPrice : null,
      images: images,
      stockSource: data['stockSource'] == 'supplier'
          ? StockSource.supplier
          : StockSource.local,
      rating: data['rating'] == null ? null : _toDouble(data['rating']),
      ratingCount: (data['ratingCount'] as num?)?.toInt() ?? 0,
    );
  }

  final String? id;
  final String image;
  final List<String> images;
  final String name;
  final String description;
  final String category;

  /// Preço cheio no cartão.
  final double price;

  /// Preço "de" (antes da promoção). Só é exibido se for maior que [price].
  final double? oldPrice;

  final StockSource stockSource;
  final double? rating;
  final int ratingCount;

  bool get onSale => oldPrice != null && oldPrice! > price;

  /// Percentual de desconto arredondado (ex.: 25 para 25% OFF).
  int get discountPercent =>
      onSale ? (((oldPrice! - price) / oldPrice!) * 100).round() : 0;

  double get pixPrice => price * (1 - StoreConfig.pixDiscount);

  /// Quantidade de parcelas sem juros respeitando a parcela mínima.
  int get installments {
    final byMin = (price / StoreConfig.minInstallmentValue).floor();
    return byMin.clamp(1, StoreConfig.maxInstallments);
  }

  double get installmentValue => price / installments;

  /// Produtos vindos do Firestore têm imagem hospedada; os de exemplo do
  /// template vêm de `assets/`, e cada caso exige um widget de imagem diferente.
  bool get hasRemoteImage => image.startsWith('http');

  /// Tag do Hero na transição card → detalhe.
  String get heroTag => 'produto-${id ?? image}';

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}
