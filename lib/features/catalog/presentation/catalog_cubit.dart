import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/brand_settings.dart';
import '../../../core/models/product.dart';
import '../../../core/models/reel.dart';
import '../../../core/models/store_marketplace_link.dart';
import '../../../core/services/supabase_service.dart';

class CatalogState extends Equatable {
  const CatalogState({
    this.isLoading = false,
    this.brand = const BrandSettings(),
    this.products = const [],
    this.reels = const [],
    this.marketplaceLinks = const [],
    this.selectedType,
    this.searchQuery = '',
    this.vegOnly = false,
    this.spicyOnly = false,
    this.errorMessage,
  });

  final bool isLoading;
  final BrandSettings brand;
  final List<Product> products;
  final List<ReelModel> reels;
  final List<StoreMarketplaceLink> marketplaceLinks;
  final ProductType? selectedType;
  final String searchQuery;
  final bool vegOnly;
  final bool spicyOnly;
  final String? errorMessage;

  List<Product> get filteredProducts {
    final q = searchQuery.trim().toLowerCase();
    return products.where((p) {
      if (selectedType != null && p.productType != selectedType) return false;
      if (vegOnly && !p.isVeg) return false;
      if (spicyOnly && !p.isSpicy) return false;
      if (q.isNotEmpty) {
        final haystack =
            '${p.name} ${p.subtitle ?? ''} ${p.description ?? ''}'.toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  CatalogState copyWith({
    bool? isLoading,
    BrandSettings? brand,
    List<Product>? products,
    List<ReelModel>? reels,
    List<StoreMarketplaceLink>? marketplaceLinks,
    ProductType? Function()? selectedType,
    String? searchQuery,
    bool? vegOnly,
    bool? spicyOnly,
    String? Function()? errorMessage,
  }) {
    return CatalogState(
      isLoading: isLoading ?? this.isLoading,
      brand: brand ?? this.brand,
      products: products ?? this.products,
      reels: reels ?? this.reels,
      marketplaceLinks: marketplaceLinks ?? this.marketplaceLinks,
      selectedType: selectedType != null ? selectedType() : this.selectedType,
      searchQuery: searchQuery ?? this.searchQuery,
      vegOnly: vegOnly ?? this.vegOnly,
      spicyOnly: spicyOnly ?? this.spicyOnly,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        brand,
        products,
        reels,
        marketplaceLinks,
        selectedType,
        searchQuery,
        vegOnly,
        spicyOnly,
        errorMessage,
      ];
}

class CatalogCubit extends Cubit<CatalogState> {
  CatalogCubit() : super(const CatalogState());

  Future<void> loadCatalog() async {
    emit(state.copyWith(isLoading: true, errorMessage: () => null));
    try {
      final results = await Future.wait([
        SupabaseService.instance.fetchBrandSettings(),
        SupabaseService.instance.fetchActiveProducts(),
        SupabaseService.instance.fetchStoreMarketplaceLinks(),
        SupabaseService.instance.fetchActiveReels(),
      ]);
      emit(
        state.copyWith(
          isLoading: false,
          brand: results[0] as BrandSettings,
          products: results[1] as List<Product>,
          marketplaceLinks: results[2] as List<StoreMarketplaceLink>,
          reels: results[3] as List<ReelModel>,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: () => 'Failed to load CremenKart menu: $e',
        ),
      );
    }
  }

  void setCategory(ProductType? type) {
    emit(state.copyWith(selectedType: () => type));
  }

  void setSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  void toggleVegOnly() {
    emit(state.copyWith(vegOnly: !state.vegOnly));
  }

  void toggleSpicyOnly() {
    emit(state.copyWith(spicyOnly: !state.spicyOnly));
  }
}
