import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/lost_item_model.dart';
import '../services/lost_and_found_service.dart';

final lostAndFoundServiceProvider = Provider<LostAndFoundService>((ref) {
  return LostAndFoundService();
});

class LF_FilterNotifier extends Notifier<String> {
  @override
  String build() => 'All';
  void updateFilter(String f) => state = f;
}

final lostAndFoundFilterProvider = NotifierProvider<LF_FilterNotifier, String>(LF_FilterNotifier.new);

final lostAndFoundStreamProvider = StreamProvider<List<LostItem>>((ref) {
  final service = ref.watch(lostAndFoundServiceProvider);
  return service.getItemsStream();
});

// A provider that acts as the filtered source of truth
final filteredLostAndFoundProvider = Provider<AsyncValue<List<LostItem>>>((ref) {
  final backendStream = ref.watch(lostAndFoundStreamProvider);
  final filterType = ref.watch(lostAndFoundFilterProvider);

  return backendStream.whenData((items) {
    return items.where((item) {
      return filterType == 'All' || item.type == filterType;
    }).toList();
  });
});
