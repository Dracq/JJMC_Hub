import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/rental_model.dart';
import '../services/rentals_service.dart';

final rentalsServiceProvider = Provider<RentalsService>((ref) {
  return RentalsService();
});

class RT_SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void updateQuery(String q) => state = q;
}

class RT_MaxRentNotifier extends Notifier<double> {
  @override
  double build() => 500000.0;
  void updatePrice(double p) => state = p;
}

final rentalsSearchProvider = NotifierProvider<RT_SearchQueryNotifier, String>(RT_SearchQueryNotifier.new);
final rentalsMaxRentProvider = NotifierProvider<RT_MaxRentNotifier, double>(RT_MaxRentNotifier.new);

final rentalsStreamProvider = StreamProvider<List<RentalItem>>((ref) {
  final service = ref.watch(rentalsServiceProvider);
  return service.getItemsStream();
});

final filteredRentalsProvider = Provider<AsyncValue<List<RentalItem>>>((ref) {
  final backendStream = ref.watch(rentalsStreamProvider);
  final searchQuery = ref.watch(rentalsSearchProvider).toLowerCase();
  final maxRent = ref.watch(rentalsMaxRentProvider);

  return backendStream.whenData((items) {
    return items.where((item) {
      final matchesSearch = item.title.toLowerCase().contains(searchQuery) ||
                            item.location.toLowerCase().contains(searchQuery);
      final matchesRent = item.rent <= maxRent;

      return matchesSearch && matchesRent;
    }).toList();
  });
});
