import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/products_cubit.dart';
import '../widgets/product_tile.dart';
import 'details_screen.dart';
import 'search_screen.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, state) => switch (state) {
          ProductsLoading() => const Center(child: CircularProgressIndicator()),
          ProductsError(:final message) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(message, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.read<ProductsCubit>().load(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ProductsLoaded(:final products, :final total, :final hasMore, :final isLoadingMore) =>
            RefreshIndicator(
              onRefresh: () => context.read<ProductsCubit>().load(),
              child: ListView.separated(
                itemCount: products.length + (hasMore ? 1 : 0),
                separatorBuilder: (context, index) {
                  if (index >= products.length) return const SizedBox.shrink();
                  return const Divider(height: 1);
                },
                itemBuilder: (context, index) {
                  if (index == products.length) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: isLoadingMore
                            ? const CircularProgressIndicator()
                            : OutlinedButton(
                                onPressed: () => context.read<ProductsCubit>().loadMore(),
                                child: Text('Load more (\${products.length} of \$total)'),
                              ),
                      ),
                    );
                  }

                  final product = products[index];
                  return ProductTile(
                    product: product,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => DetailsScreen(productId: product.id),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
        },
      ),
    );
  }
}
