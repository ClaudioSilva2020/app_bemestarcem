import 'dart:async';

import 'package:bemestarcem/common/product_card.dart';
import 'package:bemestarcem/config/store_config.dart';
import 'package:bemestarcem/models/category.dart';
import 'package:bemestarcem/models/product.dart';
import 'package:bemestarcem/models/product_manager.dart';
import 'package:bemestarcem/screens/category/category_products_page.dart';
import 'package:bemestarcem/screens/notifications_page.dart';
import 'package:bemestarcem/screens/search_page.dart';
import 'package:bemestarcem/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Home da loja: busca sempre visível, banners de campanha, benefícios,
/// categorias, ofertas do dia e vitrine filtrável.
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  String? _selectedCategory;

  void _openCategory(String category) {
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => CategoryProductsPage(category: category)));
  }

  @override
  Widget build(BuildContext context) {
    final manager = context.watch<ProductManager>();

    final List<Widget> content;
    if (manager.loading && manager.allProducts.isEmpty) {
      content = const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    } else if (manager.error != null || manager.allProducts.isEmpty) {
      content = [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _CatalogMessage(
            message: manager.error ?? 'Nenhum produto cadastrado ainda.',
            onRetry: manager.loadProducts,
          ),
        ),
      ];
    } else {
      final offers = manager.allProducts.where((p) => p.onSale).toList()
        ..sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
      final showcase = _selectedCategory == null
          ? manager.allProducts
          : manager.byCategory(_selectedCategory!);

      content = [
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        SliverToBoxAdapter(
          child: _BannerCarousel(
            banners: StoreConfig.banners,
            onTap: (b) {
              if (b.category != null) _openCategory(b.category!);
            },
          ),
        ),
        const SliverToBoxAdapter(child: _BenefitsStrip()),
        const SliverToBoxAdapter(child: _SectionTitle(title: 'Categorias')),
        SliverToBoxAdapter(
          child: _CategoryStrip(onTap: _openCategory),
        ),
        if (offers.isNotEmpty) ...[
          const SliverToBoxAdapter(
            child: _SectionTitle(
              title: 'Ofertas do dia',
              icon: Icons.local_fire_department,
              iconColor: BrandColors.accent,
            ),
          ),
          SliverToBoxAdapter(child: _HorizontalProducts(products: offers)),
        ],
        const SliverToBoxAdapter(
          child: _SectionTitle(title: 'Para sua casa'),
        ),
        SliverToBoxAdapter(
          child: _CategoryFilter(
            selected: _selectedCategory,
            onSelected: (c) => setState(() => _selectedCategory = c),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        if (showcase.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('Nenhum produto nesta categoria.')),
            ),
          )
        else
          SliverProductGrid(products: showcase),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ];
    }

    return RefreshIndicator(
      onRefresh: manager.loadProducts,
      child: CustomScrollView(
        slivers: <Widget>[
          _HomeAppBar(),
          ...content,
        ],
      ),
    );
  }
}

class _HomeAppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      floating: true,
      backgroundColor: BrandColors.primary,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: 60,
      titleSpacing: 16,
      title: const _Logo(),
      actions: <Widget>[
        IconButton(
          tooltip: 'Notificações',
          icon: const Icon(Icons.notifications_none),
          onPressed: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => NotificationsPage())),
        ),
        const SizedBox(width: 4),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.md),
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => SearchPage())),
              child: const SizedBox(
                height: 48,
                child: Row(
                  children: <Widget>[
                    SizedBox(width: 14),
                    Icon(Icons.search, color: BrandColors.textMuted),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'O que você procura hoje?',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: BrandColors.textMuted,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(Icons.weekend_rounded, color: BrandColors.accent, size: 28),
        SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              StoreConfig.storeName,
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                height: 1.0,
              ),
            ),
            Text(
              StoreConfig.storeTagline,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BannerCarousel extends StatefulWidget {
  const _BannerCarousel({required this.banners, required this.onTap});

  final List<HomeBanner> banners;
  final ValueChanged<HomeBanner> onTap;

  @override
  State<_BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<_BannerCarousel> {
  final PageController _controller = PageController(viewportFraction: 0.92);
  Timer? _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_controller.hasClients || widget.banners.length < 2) return;
      final next = (_page + 1) % widget.banners.length;
      _controller.animateToPage(next,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        AspectRatio(
          aspectRatio: 16 / 8,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.banners.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _BannerCard(
                banner: widget.banners[i],
                onTap: () => widget.onTap(widget.banners[i]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.banners.length, (i) {
            final active = i == _page;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 6,
              width: active ? 20 : 6,
              decoration: BoxDecoration(
                color: active ? BrandColors.primary : BrandColors.border,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.banner, required this.onTap});

  final HomeBanner banner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      color: BrandColors.primaryDark,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Image.network(
              banner.image,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox(),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: <Color>[
                    BrandColors.primaryDark.withOpacity(0.92),
                    BrandColors.primaryDark.withOpacity(0.0),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    banner.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: 200,
                    child: Text(
                      banner.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: BrandColors.accent,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(
                      banner.cta,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BenefitsStrip extends StatelessWidget {
  const _BenefitsStrip();

  @override
  Widget build(BuildContext context) {
    final pixPercent = (StoreConfig.pixDiscount * 100).round();
    final items = <(IconData, String, String)>[
      (Icons.local_shipping_outlined, 'Entrega própria', 'na sua região'),
      (Icons.pix, '$pixPercent% OFF', 'pagando no Pix'),
      (
        Icons.credit_card,
        'Até ${StoreConfig.maxInstallments}x',
        'sem juros no cartão'
      ),
      (Icons.verified_user_outlined, 'Compra segura', 'dados protegidos'),
    ];

    return SizedBox(
      height: 76,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final (icon, title, subtitle) = items[i];
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: BrandColors.border),
            ),
            child: Row(
              children: <Widget>[
                Icon(icon, color: BrandColors.primary, size: 24),
                const SizedBox(width: 10),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: BrandColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.icon, this.iconColor});

  final String title;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        children: <Widget>[
          if (icon != null) ...[
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: 6),
          ],
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip({required this.onTap});

  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    const categories = Category.all;
    return SizedBox(
      height: 104,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (_, i) {
          final c = categories[i];
          return InkWell(
            borderRadius: BorderRadius.circular(AppRadius.md),
            onTap: () => onTap(c.category),
            child: SizedBox(
              width: 80,
              child: Column(
                children: <Widget>[
                  Container(
                    height: 72,
                    width: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: BrandColors.border, width: 2),
                    ),
                    padding: const EdgeInsets.all(3),
                    child: ClipOval(
                      child: Image.network(
                        c.image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.chair_outlined,
                          color: BrandColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    c.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HorizontalProducts extends StatelessWidget {
  const _HorizontalProducts({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 340,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: products.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) => SizedBox(
          width: 170,
          // O mesmo produto também aparece na vitrine abaixo; sem Hero aqui
          // para não haver duas tags iguais na tela.
          child: ProductCard(product: products[i], heroEnabled: false),
        ),
      ),
    );
  }
}

class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter({required this.selected, required this.onSelected});

  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final options = <String?>[null, ...Category.all.map((c) => c.category)];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final value = options[i];
          final isSelected = value == selected;
          return ChoiceChip(
            label: Text(value ?? 'Todos'),
            selected: isSelected,
            showCheckmark: false,
            onSelected: (_) => onSelected(value),
            selectedColor: BrandColors.primary,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: isSelected ? BrandColors.primary : BrandColors.border,
            ),
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : BrandColors.text,
              fontWeight: FontWeight.w600,
            ),
          );
        },
      ),
    );
  }
}

class _CatalogMessage extends StatelessWidget {
  const _CatalogMessage({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.storefront_outlined,
                size: 56, color: BrandColors.textMuted),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: onRetry,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
