import 'package:bemestarcem/common/product_card.dart';
import 'package:bemestarcem/models/product_manager.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CategoryProductsPage extends StatelessWidget {
  const CategoryProductsPage({super.key, required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductManager>().byCategory(category);

    return Scaffold(
      appBar: AppBar(title: Text(category)),
      body: products.isEmpty
          ? const Center(child: Text('Nenhum produto nesta categoria.'))
          : CustomScrollView(
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Text(
                      '${products.length} '
                      '${products.length == 1 ? 'produto' : 'produtos'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
                SliverProductGrid(products: products),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
    );
  }
}
