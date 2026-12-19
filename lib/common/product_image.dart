import 'package:bemestarcem/models/product.dart';
import 'package:bemestarcem/theme/app_theme.dart';
import 'package:flutter/material.dart';

class ProductImage extends StatelessWidget {
  const ProductImage(
    this.product, {
    super.key,
    this.height,
    this.width,
    this.fit,
    this.url,
  });

  final Product product;
  final double? height;
  final double? width;
  final BoxFit? fit;

  /// Imagem específica da galeria; quando nula usa a imagem principal.
  final String? url;

  @override
  Widget build(BuildContext context) {
    final source = url ?? product.image;
    final placeholder = Container(
      height: height,
      width: width,
      color: BrandColors.background,
      alignment: Alignment.center,
      child: const Icon(
        Icons.chair_outlined,
        size: 40,
        color: BrandColors.border,
      ),
    );

    if (source.isEmpty) return placeholder;
    if (source.startsWith('http')) {
      return Image.network(
        source,
        height: height,
        width: width,
        fit: fit,
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : placeholder,
        errorBuilder: (_, __, ___) => placeholder,
      );
    }
    return Image.asset(source, height: height, width: width, fit: fit);
  }
}
