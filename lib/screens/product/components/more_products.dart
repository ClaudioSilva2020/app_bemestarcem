import 'package:bemestarcem/common/product_card.dart';
import 'package:bemestarcem/models/product.dart';
import 'package:bemestarcem/models/product_manager.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// "Você também pode gostar": primeiro produtos da mesma categoria, depois o
/// restante do catálogo.
class MoreProducts extends StatelessWidget {
  const MoreProducts({super.key, this.currentProduct});

  final Product? currentProduct;

  @override
  Widget build(BuildContext context) {
    final current = currentProduct;
    final others = context
        .watch<ProductManager>()
        .allProducts
        .where((p) => p.id == null || p.id != current?.id)
        .toList();
    if (current != null) {
      others.sort((a, b) {
        final aSame = a.category == current.category ? 0 : 1;
        final bSame = b.category == current.category ? 0 : 1;
        return aSame.compareTo(bSame);
      });
    }
    final products = others.take(10).toList();

    if (products.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Text(
            'Você também pode gostar',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ),
        SizedBox(
          height: 340,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, index) => SizedBox(
              width: 170,
              child: ProductCard(product: products[index], heroEnabled: false),
            ),
          ),
        ),
      ],
    );
  }
}
