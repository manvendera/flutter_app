import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../cart/presentation/cart_controller.dart';
import 'catalog_providers.dart';

class ProductListPage extends ConsumerWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productListProvider);
    final query = ref.watch(catalogQueryProvider);
    final category = ref.watch(catalogCategoryProvider);

    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final horizontalPad = isWide ? 24.0 : 12.0;

    return Scaffold(
      body: SafeArea(
        child: products.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (items) {
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(horizontalPad, 12, horizontalPad, 12),
                    child: _TopBar(
                      query: query,
                      category: category,
                      isWide: isWide,
                      onQueryChanged: (v) => ref.read(catalogQueryProvider.notifier).state = v,
                      onCategoryChanged: (v) => ref.read(catalogCategoryProvider.notifier).state = v,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    child: _HeroCarousel(
                      onTapCta: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Hook CTA to a deals page')),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(horizontalPad, 18, horizontalPad, 0),
                    child: _SectionHeader(
                      title: 'Shop From Top Categories',
                      onViewAll: () => ref.read(catalogCategoryProvider.notifier).state = null,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    child: _CategoryRow(
                      selected: category,
                      onSelected: (c) => ref.read(catalogCategoryProvider.notifier).state = c,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(horizontalPad, 18, horizontalPad, 0),
                    child: _SectionHeader(
                      title: 'Grab the best deal on Smartphones',
                      onViewAll: () {},
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    child: _ProductRow(
                      products: items,
                      onOpen: (id) => context.go('/c/p/$id'),
                      onAdd: (id) => ref.read(cartControllerProvider.notifier).add(id),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(horizontalPad, 18, horizontalPad, 0),
                    child: _SectionHeader(
                      title: 'Top Electronics Brands',
                      onViewAll: () {},
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(horizontalPad, 0, horizontalPad, 12),
                    child: _BrandRow(),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(horizontalPad, 0, horizontalPad, 24),
                  sliver: _ProductGrid(
                    products: items,
                    emptyLabel: query.trim().isEmpty ? 'No products.' : 'No results for "$query"',
                    onOpen: (id) => context.go('/c/p/$id'),
                    onAdd: (id) => ref.read(cartControllerProvider.notifier).add(id),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.query,
    required this.category,
    required this.isWide,
    required this.onQueryChanged,
    required this.onCategoryChanged,
  });

  final String query;
  final String? category;
  final bool isWide;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String?> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    const categories = <String>[
      'Electronics',
      'Fashion',
      'Home',
      'Furniture',
      'Watches',
      'Decor',
      'Accessories',
      'Cosmetics',
    ];

    final logo = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.storefront, color: Theme.of(context).colorScheme.onPrimary),
        ),
        const SizedBox(width: 10),
        Text(
          'MegaMart',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );

    final effectiveCategory = (category != null && categories.contains(category)) ? category : null;

    final search = TextField(
      decoration: InputDecoration(
        hintText: 'Search essentials, groceries and more...',
        prefixIcon: const Icon(Icons.search),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        filled: true,
      ),
      onChanged: onQueryChanged,
    );

    final categoryPicker = DropdownButtonFormField<String?>(
      initialValue: effectiveCategory,
      onChanged: onCategoryChanged,
      items: [
        const DropdownMenuItem(value: null, child: Text('All')),
        ...categories.map((c) => DropdownMenuItem(value: c, child: Text(c))),
      ],
      decoration: const InputDecoration(border: OutlineInputBorder()),
    );

    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Hook notifications here')),
          ),
          icon: const Icon(Icons.notifications_none),
        ),
        IconButton(
          tooltip: 'Cart',
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Open Cart from the sidebar')),
          ),
          icon: const Icon(Icons.shopping_cart_outlined),
        ),
      ],
    );

    if (!isWide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [logo, const Spacer(), actions]),
          const SizedBox(height: 12),
          search,
          const SizedBox(height: 10),
          categoryPicker,
        ],
      );
    }

    return Row(
      children: [
        logo,
        const SizedBox(width: 16),
        Expanded(child: search),
        const SizedBox(width: 12),
        SizedBox(width: 140, child: categoryPicker),
        const SizedBox(width: 8),
        actions,
      ],
    );
  }
}

class _HeroCarousel extends StatefulWidget {
  const _HeroCarousel({required this.onTapCta});
  final VoidCallback onTapCta;

  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  final _controller = PageController();
  int _index = 0;

  final _slides = const [
    _HeroSlide(
      title: 'SMART WEARABLE.',
      subtitle: 'Up to 80% OFF',
      imageUrl: 'https://picsum.photos/seed/wearable/1200/600',
      accent: Color(0xFF0F172A),
    ),
    _HeroSlide(
      title: 'NEW ARRIVALS.',
      subtitle: 'Fresh picks for you',
      imageUrl: 'https://picsum.photos/seed/newarrivals/1200/600',
      accent: Color(0xFF111827),
    ),
    _HeroSlide(
      title: 'MEGA DEALS.',
      subtitle: 'Limited time offers',
      imageUrl: 'https://picsum.photos/seed/megendeals/1200/600',
      accent: Color(0xFF0B1220),
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          AspectRatio(
            aspectRatio: 16 / 5,
            child: PageView.builder(
              controller: _controller,
              onPageChanged: (i) => setState(() => _index = i),
              itemCount: _slides.length,
              itemBuilder: (context, i) {
                final s = _slides[i];
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [s.accent, s.accent.withOpacity(0.65)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Best Deal Online on smart watches',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                s.title,
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                s.subtitle,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white),
                              ),
                              const SizedBox(height: 14),
                              FilledButton(
                                onPressed: widget.onTapCta,
                                child: const Text('Shop now'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: CachedNetworkImage(imageUrl: s.imageUrl, fit: BoxFit.cover),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 10,
            child: Row(
              children: List.generate(
                _slides.length,
                (i) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: i == _index ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _index ? Colors.white : Colors.white54,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroSlide {
  final String title;
  final String subtitle;
  final String imageUrl;
  final Color accent;
  const _HeroSlide({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.accent,
  });
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.onViewAll});
  final String title;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        TextButton(onPressed: onViewAll, child: const Text('View all')),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.selected, required this.onSelected});
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final cats = const [
      ('Mobile', Icons.phone_android),
      ('Cosmetics', Icons.spa_outlined),
      ('Electronics', Icons.electrical_services_outlined),
      ('Furniture', Icons.chair_alt_outlined),
      ('Watches', Icons.watch_outlined),
      ('Decor', Icons.auto_awesome_outlined),
      ('Accessories', Icons.headphones_outlined),
    ];

    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cats.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final (label, icon) = cats[i];
          final isSelected = selected?.toLowerCase() == label.toLowerCase();
          return InkWell(
            onTap: () => onSelected(label == 'Mobile' ? 'Electronics' : label),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: 92,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: Icon(icon),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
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

class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.products, required this.onOpen, required this.onAdd});
  final List<dynamic> products;
  final ValueChanged<String> onOpen;
  final ValueChanged<String> onAdd;

  @override
  Widget build(BuildContext context) {
    final items = products.take(8).toList(growable: false);
    return SizedBox(
      height: 235,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final p = items[i];
          return SizedBox(
            width: 190,
            child: _ProductCard(
              title: p.title as String,
              category: p.category as String,
              price: p.price as double,
              rating: p.rating as double,
              imageUrl: (p.imageUrls as List<String>).first,
              onTap: () => onOpen(p.id as String),
              onAdd: () => onAdd(p.id as String),
            ),
          );
        },
      ),
    );
  }
}

class _BrandRow extends StatelessWidget {
  const _BrandRow();
  @override
  Widget build(BuildContext context) {
    final brands = const [
      ('Apple', Color(0xFFF1F5F9)),
      ('Realme', Color(0xFFFFF7ED)),
      ('Samsung', Color(0xFFFFF1F2)),
      ('Xiaomi', Color(0xFFECFEFF)),
    ];
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: brands.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final (name, bg) = brands[i];
          return Container(
            width: 240,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
            ),
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  child: Text(name.characters.first),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text('Up to 80% OFF', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProductGrid extends StatelessWidget {
  const _ProductGrid({
    required this.products,
    required this.emptyLabel,
    required this.onOpen,
    required this.onAdd,
  });

  final List<dynamic> products;
  final String emptyLabel;
  final ValueChanged<String> onOpen;
  final ValueChanged<String> onAdd;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return SliverToBoxAdapter(child: Center(child: Text(emptyLabel)));
    }

    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.crossAxisExtent;
        final crossAxisCount = w >= 1200
            ? 5
            : w >= 900
                ? 4
                : w >= 600
                    ? 3
                    : 2;
        return SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.74,
          ),
          itemCount: products.length,
          itemBuilder: (context, i) {
            final p = products[i];
            return _ProductCard(
              title: p.title as String,
              category: p.category as String,
              price: p.price as double,
              rating: p.rating as double,
              imageUrl: (p.imageUrls as List<String>).first,
              onTap: () => onOpen(p.id as String),
              onAdd: () => onAdd(p.id as String),
            );
          },
        );
      },
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.title,
    required this.category,
    required this.price,
    required this.rating,
    required this.imageUrl,
    required this.onTap,
    required this.onAdd,
  });

  final String title;
  final String category;
  final double price;
  final double rating;
  final String imageUrl;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (c, _) =>
                    Container(color: Theme.of(context).colorScheme.surfaceContainerHighest),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(category, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text('₹${price.toStringAsFixed(0)}',
                          style: Theme.of(context).textTheme.titleMedium),
                      const Spacer(),
                      Icon(Icons.star, size: 16, color: Colors.amber.shade700),
                      const SizedBox(width: 4),
                      Text('$rating'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonal(
                      onPressed: () {
                        onAdd();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Added "$title" to cart')),
                        );
                      },
                      child: const Text('Add to cart'),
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

