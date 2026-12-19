import 'package:bemestarcem/helpers/formatters.dart';
import 'package:bemestarcem/models/product.dart';
import 'package:bemestarcem/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Bloco de preço no padrão do varejo brasileiro: preço "de" riscado, preço
/// no Pix em destaque e parcelamento no cartão logo abaixo.
class PriceTag extends StatelessWidget {
  const PriceTag({super.key, required this.product, this.large = false});

  final Product product;

  /// Versão grande, usada na página do produto.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(
      fontSize: large ? 14 : 11,
      color: BrandColors.textMuted,
      height: 1.3,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (product.onSale)
          Text(
            formatPrice(product.oldPrice!),
            style: muted.copyWith(decoration: TextDecoration.lineThrough),
          ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                formatPrice(product.pixPrice),
                style: TextStyle(
                  fontSize: large ? 30 : 18,
                  fontWeight: FontWeight.w800,
                  color: BrandColors.text,
                  height: 1.15,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'no Pix',
                style: TextStyle(
                  fontSize: large ? 14 : 11,
                  fontWeight: FontWeight.w600,
                  color: BrandColors.pix,
                ),
              ),
            ],
          ),
        ),
        Text(
          product.installments > 1
              ? 'ou ${formatPrice(product.price)} em até '
                  '${product.installments}x de '
                  '${formatPrice(product.installmentValue)} sem juros'
              : 'ou ${formatPrice(product.price)} no cartão',
          maxLines: large ? 2 : 2,
          overflow: TextOverflow.ellipsis,
          style: muted,
        ),
      ],
    );
  }
}

/// Selo de desconto ("-25%").
class DiscountBadge extends StatelessWidget {
  const DiscountBadge({super.key, required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: BrandColors.accent,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        '-$percent%',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Selo de origem do estoque (RF-006).
class StockBadge extends StatelessWidget {
  const StockBadge({super.key, required this.source, this.dense = false});

  final StockSource source;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final local = source == StockSource.local;
    final color = local ? BrandColors.pix : BrandColors.textMuted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          local ? Icons.bolt : Icons.schedule,
          size: dense ? 14 : 18,
          color: color,
        ),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            local ? 'Pronta entrega' : 'Sob encomenda',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: dense ? 11 : 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
