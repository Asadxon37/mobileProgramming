import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/product_api.dart';
import '../models/product.dart';

sealed class ProductsState {
  const ProductsState();
}

final class ProductsLoading extends ProductsState {
  const ProductsLoading();
}

final class ProductsError extends ProductsState {
  const ProductsError(this.message);
  final String message;
}

final class ProductsLoaded extends ProductsState {
  const ProductsLoaded(
    this.products, {
    required this.total,
    this.isLoadingMore = false,
  });

  final List<Product> products;
  final int total;
  final bool isLoadingMore;

  bool get hasMore => products.length < total;

  ProductsLoaded copyWith({
    List<Product>? products,
    int? total,
    bool? isLoadingMore,
  }) {
    return ProductsLoaded(
      products ?? this.products,
      total: total ?? this.total,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit(this._api) : super(const ProductsLoading());

  final ProductApi _api;
  static const int _pageSize = 20;

  Future<void> load({int? delay}) async {
    emit(const ProductsLoading());
    try {
      final page = await _api.getProducts(limit: _pageSize, skip: 0, delay: delay);
      if (isClosed) return;
      emit(ProductsLoaded(page.products, total: page.total));
    } on ApiException catch (e) {
      if (!isClosed) emit(ProductsError(e.message));
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! ProductsLoaded) return;
    if (current.isLoadingMore || !current.hasMore) return;

    emit(current.copyWith(isLoadingMore: true));
    try {
      final page = await _api.getProducts(
        limit: _pageSize,
        skip: current.products.length,
      );
      if (isClosed) return;
      emit(
        ProductsLoaded(
          [...current.products, ...page.products],
          total: page.total,
          isLoadingMore: false,
        ),
      );
    } on ApiException catch (_) {
      if (!isClosed) {
        emit(current.copyWith(isLoadingMore: false));
      }
    }
  }
}
