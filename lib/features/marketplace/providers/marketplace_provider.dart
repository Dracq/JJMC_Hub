import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/marketplace_model.dart';
import '../services/marketplace_service.dart';

final marketplaceServiceProvider = Provider<MarketplaceService>((ref) {
  return MarketplaceService();
});

class MP_SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void updateQuery(String q) => state = q;
}

class MP_CategoryNotifier extends Notifier<String> {
  @override
  String build() => 'All';
  void updateFilter(String f) => state = f;
}

class MP_TypeNotifier extends Notifier<String> {
  @override
  String build() => 'All';
  void updateFilter(String f) => state = f;
}

class MP_MaxPriceNotifier extends Notifier<double> {
  @override
  double build() => 10000000.0;
  void updatePrice(double p) => state = p;
}

final mplaceSearchProvider = NotifierProvider<MP_SearchQueryNotifier, String>(MP_SearchQueryNotifier.new);
final mplaceCategoryProvider = NotifierProvider<MP_CategoryNotifier, String>(MP_CategoryNotifier.new);
final mplaceTypeProvider = NotifierProvider<MP_TypeNotifier, String>(MP_TypeNotifier.new);
final mplaceMaxPriceProvider = NotifierProvider<MP_MaxPriceNotifier, double>(MP_MaxPriceNotifier.new);

final mplaceStreamProvider = StreamProvider<List<MarketplaceItem>>((ref) {
  final service = ref.watch(marketplaceServiceProvider);
  return service.getItemsStream();
});

final filteredMarketplaceProvider = Provider<AsyncValue<List<MarketplaceItem>>>((ref) {
  final backendStream = ref.watch(mplaceStreamProvider);
  final searchQuery = ref.watch(mplaceSearchProvider).toLowerCase();
  final categoryFilter = ref.watch(mplaceCategoryProvider);
  final typeFilter = ref.watch(mplaceTypeProvider);
  final maxPrice = ref.watch(mplaceMaxPriceProvider);

  return backendStream.whenData((items) {
    return items.where((item) {
      final matchesSearch = item.title.toLowerCase().contains(searchQuery) ||
                            item.description.toLowerCase().contains(searchQuery);
      final matchesCategory = categoryFilter == 'All' || item.category == categoryFilter;
      final matchesType = typeFilter == 'All' || item.type == typeFilter;
      final matchesPrice = item.price <= maxPrice;

      return matchesSearch && matchesCategory && matchesType && matchesPrice;
    }).toList();
  });
});
