/// Regras comerciais exibidas na vitrine. Ficam num só lugar para que a loja
/// ajuste desconto do Pix e parcelamento sem mexer nas telas.
///
/// TODO: carregar estes valores do Firestore (coleção `config`) quando o painel
/// administrativo existir.
class StoreConfig {
  StoreConfig._();

  static const String storeName = 'Bem Estar';
  static const String storeTagline = 'Colchões e Móveis';

  /// Desconto para pagamento via Pix (0.05 = 5%).
  static const double pixDiscount = 0.05;

  /// Número máximo de parcelas sem juros no cartão.
  static const int maxInstallments = 10;

  /// Valor mínimo de cada parcela.
  static const double minInstallmentValue = 50.0;

  /// Banners da home. Por enquanto fixos; depois virão do Firestore.
  static const List<HomeBanner> banners = [
    HomeBanner(
      title: 'Semana do Conforto',
      subtitle: 'Colchões com até 30% OFF',
      cta: 'Ver ofertas',
      category: 'Cama',
      image:
          'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?w=900&q=70&fm=jpg&fit=crop',
    ),
    HomeBanner(
      title: 'Sua sala nova',
      subtitle: 'Sofás e racks em até 10x sem juros',
      cta: 'Comprar agora',
      category: 'Sala',
      image:
          'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=900&q=70&fm=jpg&fit=crop',
    ),
    HomeBanner(
      title: 'Cozinha completa',
      subtitle: 'Eletros com entrega pela nossa frota',
      cta: 'Conferir',
      category: 'Eletrodomésticos',
      image:
          'https://images.unsplash.com/photo-1556909212-d5b604d0c90d?w=900&q=70&fm=jpg&fit=crop',
    ),
  ];
}

class HomeBanner {
  const HomeBanner({
    required this.title,
    required this.subtitle,
    required this.cta,
    required this.image,
    this.category,
  });

  final String title;
  final String subtitle;
  final String cta;
  final String image;

  /// Categoria aberta ao tocar no banner.
  final String? category;
}
