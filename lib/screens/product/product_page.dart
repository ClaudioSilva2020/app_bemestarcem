import 'package:bemestarcem/common/cart_actions.dart';
import 'package:bemestarcem/common/price_tag.dart';
import 'package:bemestarcem/common/product_image.dart';
import 'package:bemestarcem/common/shipping_calculator.dart';
import 'package:bemestarcem/config/store_config.dart';
import 'package:bemestarcem/models/product.dart';
import 'package:bemestarcem/screens/rating/rating_page.dart';
import 'package:bemestarcem/screens/search_page.dart';
import 'package:bemestarcem/screens/shop/check_out_page.dart';
import 'package:bemestarcem/theme/app_theme.dart';
import 'package:flutter/material.dart';

import 'components/more_products.dart';

/// Página de detalhe do produto: galeria, preço com Pix e parcelamento,
/// benefícios de entrega, descrição e ações de compra fixas no rodapé.
class ProductPage extends StatelessWidget {
  const ProductPage({super.key, required this.product, this.heroEnabled = true});

  final Product product;
  final bool heroEnabled;

  Future<void> _buyNow(BuildContext context) async {
    final navigator = Navigator.of(context);
    final added = await addProductToCart(context, product, showFeedback: false);
    if (added) {
      navigator.push(MaterialPageRoute(builder: (_) => CheckOutPage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BrandColors.background,
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            pinned: true,
            backgroundColor: Colors.white,
            title: Text(
              product.category.isEmpty ? 'Produto' : product.category,
            ),
            actions: <Widget>[
              IconButton(
                tooltip: 'Buscar',
                icon: const Icon(Icons.search),
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => SearchPage())),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: _Gallery(product: product, heroEnabled: heroEnabled),
          ),
          SliverToBoxAdapter(child: _InfoCard(product: product)),
          SliverToBoxAdapter(child: _DeliveryCard(product: product)),
          SliverToBoxAdapter(
            child: _Section(
              title: 'Descrição',
              child: Text(
                product.description.isEmpty
                    ? 'Descrição em breve.'
                    : product.description,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: BrandColors.text,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Material(
                color: Colors.white,
                child: ListTile(
                  leading: const Icon(Icons.star_rounded,
                      color: BrandColors.star),
                  title: const Text(
                    'Avaliações dos clientes',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: product.ratingCount > 0
                      ? Text(
                          '${product.rating!.toStringAsFixed(1).replaceAll('.', ',')}'
                          ' · ${product.ratingCount} avaliações')
                      : const Text('Seja o primeiro a avaliar'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => RatingPage())),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
          SliverToBoxAdapter(child: MoreProducts(currentProduct: product)),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: <BoxShadow>[
            BoxShadow(
                color: Colors.black12, offset: Offset(0, -2), blurRadius: 8),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 56,
                  child: OutlinedButton(
                    onPressed: () => addProductToCart(context, product),
                    style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                    child: const Icon(Icons.add_shopping_cart),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _buyNow(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: BrandColors.accent,
                    ),
                    child: const Text('Comprar agora'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({required this.product, required this.heroEnabled});

  final Product product;
  final bool heroEnabled;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final images = product.images.isEmpty ? [product.image] : product.images;

    return Container(
      color: Colors.white,
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          children: <Widget>[
            PageView.builder(
              controller: _controller,
              itemCount: images.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) {
                Widget image = ProductImage(
                  product,
                  url: images[i],
                  fit: BoxFit.contain,
                  width: double.infinity,
                );
                if (i == 0 && widget.heroEnabled) {
                  image = Hero(tag: product.heroTag, child: image);
                }
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: image,
                );
              },
            ),
            if (product.onSale)
              Positioned(
                top: 16,
                left: 16,
                child: DiscountBadge(percent: product.discountPercent),
              ),
            if (images.length > 1)
              Positioned(
                right: 16,
                bottom: 16,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: Text(
                    '${_page + 1}/${images.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          StockBadge(source: product.stockSource),
          const SizedBox(height: 8),
          Text(
            product.name,
            style: const TextStyle(
              fontSize: 20,
              height: 1.3,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (product.ratingCount > 0) ...[
            const SizedBox(height: 6),
            Row(
              children: <Widget>[
                const Icon(Icons.star_rounded,
                    size: 18, color: BrandColors.star),
                const SizedBox(width: 4),
                Text(
                  '${product.rating!.toStringAsFixed(1).replaceAll('.', ',')}'
                  ' (${product.ratingCount})',
                  style: const TextStyle(
                    fontSize: 13,
                    color: BrandColors.textMuted,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          PriceTag(product: product, large: true),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: BrandColors.pixSoft,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: <Widget>[
                const Icon(Icons.pix, color: BrandColors.pix, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${(StoreConfig.pixDiscount * 100).round()}% de desconto '
                    'pagando com Pix. Também aceitamos boleto.',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: BrandColors.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeliveryCard extends StatelessWidget {
  const _DeliveryCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final local = product.stockSource == StockSource.local;
    return _Section(
      title: 'Entrega',
      child: Column(
        children: <Widget>[
          ShippingCalculator(subtotal: product.price),
          const SizedBox(height: 16),
          const _BenefitRow(
            icon: Icons.local_shipping_outlined,
            title: 'Entrega com frota própria',
            subtitle: 'Nossa equipe leva e entrega na sua casa',
          ),
          const SizedBox(height: 12),
          _BenefitRow(
            icon: local ? Icons.bolt : Icons.schedule,
            title: local ? 'Pronta entrega' : 'Sob encomenda',
            subtitle: local
                ? 'Produto disponível no nosso estoque'
                : 'Enviado pelo fornecedor; prazo informado no pedido',
          ),
          const SizedBox(height: 12),
          const _BenefitRow(
            icon: Icons.verified_user_outlined,
            title: 'Compra segura',
            subtitle: 'Pagamento processado com criptografia',
          ),
        ],
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            color: BrandColors.primary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(icon, color: BrandColors.primary, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: BrandColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
