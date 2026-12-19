import 'package:bemestarcem/models/cart_manager.dart';
import 'package:bemestarcem/models/product.dart';
import 'package:bemestarcem/models/user_manager.dart';
import 'package:bemestarcem/screens/auth/welcome_back_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Adiciona o produto ao carrinho. Retorna `false` (e oferece o login) quando
/// não há usuário logado, já que o carrinho fica salvo na conta.
Future<bool> addProductToCart(BuildContext context, Product product,
    {bool showFeedback = true}) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);

  if (!context.read<UserManager>().isLoggedIn) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: const Text('Entre na sua conta para comprar'),
        action: SnackBarAction(
          label: 'Entrar',
          onPressed: () => navigator.push(
              MaterialPageRoute(builder: (_) => WelcomeBackPage())),
        ),
      ));
    return false;
  }

  await context.read<CartManager>().addToCart(product);
  if (showFeedback) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(
        content: Text('Produto adicionado ao carrinho'),
        duration: Duration(seconds: 2),
      ));
  }
  return true;
}
