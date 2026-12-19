import 'package:bemestarcem/common/cart_actions.dart';
import 'package:bemestarcem/common/price_tag.dart';
import 'package:bemestarcem/common/product_image.dart';
import 'package:bemestarcem/models/product.dart';
import 'package:bemestarcem/screens/product/product_page.dart';
import 'package:bemestarcem/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Card de produto da vitrine: foto em fundo neutro, selo de desconto, nome,
/// preço no Pix, parcelamento, origem do estoque e botão rápido de carrinho.
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.heroEnabled = true});

  final Product product;

  /// Desligue quando o mesmo produto puder aparecer duas vezes na tela.
  final bool heroEnabled;

  @override
  Widget build(BuildContext context) {
    Widget image = ProductImage(product, fit: BoxFit.cover);
    if (heroEnabled) image = Hero(tag: product.heroTag, child: image);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) =>
                ProductPage(product: product, heroEnabled: heroEnabled))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  ColoredBox(color: BrandColors.background, child: image),
                  if (product.onSale)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: DiscountBadge(percent: product.discountPercent),
                    ),
                  Positioned(
                    right: 6,
                    bottom: 6,
                    child: _QuickAddButton(product: product),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.25,
                      fontWeight: FontWeight.w500,
                      color: BrandColors.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  PriceTag(product: product),
                  const SizedBox(height: 6),
                  StockBadge(source: product.stockSource, dense: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAddButton extends StatelessWidget {
  const _QuickAddButton({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BrandColors.primary,
      shape: const CircleBorder(),
      elevation: 2,
      child: IconButton(
        tooltip: 'Adicionar ao carrinho',
        icon: const Icon(Icons.add_shopping_cart, size: 20),
        color: Colors.white,
        constraints: const BoxConstraints.tightFor(width: 40, height: 40),
        padding: EdgeInsets.zero,
        onPressed: () => addProductToCart(context, product),
      ),
    );
  }
}

/// Grade de produtos em dois colunas, para uso dentro de um CustomScrollView.
class SliverProductGrid extends StatelessWidget {
  const SliverProductGrid({
    super.key,
    required this.products,
    this.heroEnabled = true,
  });

  final List<Product> products;
  final bool heroEnabled;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 900 ? 4 : (width >= 600 ? 3 : 2);
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: 340,
        ),
        delegate: SliverChildBuilderDelegate(
          (_, index) => ProductCard(
              product: products[index], heroEnabled: heroEnabled),
          childCount: products.length,
        ),
      ),
    );
  }
}
