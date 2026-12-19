import 'package:bemestarcem/helpers/formatters.dart';
import 'package:bemestarcem/models/shipping_manager.dart';
import 'package:bemestarcem/models/shipping_zone.dart';
import 'package:bemestarcem/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

/// Campo de CEP + resultado do frete da frota própria.
class ShippingCalculator extends StatefulWidget {
  const ShippingCalculator({super.key, required this.subtotal});

  /// Valor usado para checar frete grátis.
  final double subtotal;

  @override
  State<ShippingCalculator> createState() => _ShippingCalculatorState();
}

class _ShippingCalculatorState extends State<ShippingCalculator> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    final saved = context.read<ShippingManager>().cep;
    _controller =
        TextEditingController(text: saved == null ? '' : formatCep(saved));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _calculate() {
    final cep = parseCep(_controller.text);
    if (cep == null) {
      setState(() => _error = 'Digite um CEP com 8 números');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    context.read<ShippingManager>().cep = cep;
  }

  @override
  Widget build(BuildContext context) {
    final manager = context.watch<ShippingManager>();
    final quote = manager.quoteFor(widget.subtotal);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.postalCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(8),
                  _CepFormatter(),
                ],
                onSubmitted: (_) => _calculate(),
                decoration: InputDecoration(
                  hintText: '00000-000',
                  labelText: 'Seu CEP',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  errorText: _error,
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 48,
              child: FilledButton.tonal(
                onPressed: manager.loading ? null : _calculate,
                style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                child: const Text('Calcular'),
              ),
            ),
          ],
        ),
        if (manager.cep != null && !manager.loading) ...[
          const SizedBox(height: 12),
          if (manager.error != null)
            _Message(
              icon: Icons.error_outline,
              color: Theme.of(context).colorScheme.error,
              text: manager.error!,
            )
          else if (quote == null)
            const _Message(
              icon: Icons.info_outline,
              color: BrandColors.textMuted,
              text: 'Ainda não entregamos neste CEP. Fale com a loja para '
                  'combinar a entrega.',
            )
          else
            _QuoteTile(quote: quote),
        ],
      ],
    );
  }
}

class _QuoteTile extends StatelessWidget {
  const _QuoteTile({required this.quote});

  final ShippingQuote quote;

  @override
  Widget build(BuildContext context) {
    final days = quote.deliveryDays;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: BrandColors.background,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.local_shipping_outlined, color: BrandColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  quote.zone.name,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600),
                ),
                Text(
                  days <= 0
                      ? 'Entrega no mesmo dia'
                      : 'Até $days ${days == 1 ? 'dia útil' : 'dias úteis'}',
                  style: const TextStyle(
                      fontSize: 12, color: BrandColors.textMuted),
                ),
              ],
            ),
          ),
          Text(
            quote.isFree ? 'Grátis' : formatPrice(quote.price),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: quote.isFree ? BrandColors.pix : BrandColors.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: TextStyle(fontSize: 13, color: color)),
        ),
      ],
    );
  }
}

/// Insere o hífen do CEP enquanto o cliente digita (60150160 → 60150-160).
class _CepFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text;
    if (digits.length <= 5) return newValue;
    final text = '${digits.substring(0, 5)}-${digits.substring(5)}';
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
