import '../models/campus_item.dart';
import '../services/campus_feed_repository.dart';

/// ViewModel for the Around Campus screen.
class AroundCampusViewModel {
  AroundCampusViewModel({CampusFeedRepository? feedRepository})
      : _feedRepository = feedRepository ?? FirestoreCampusFeedRepository();

  final CampusFeedRepository _feedRepository;

  static const List<String> filters = ['All', 'Found', 'Lost'];

  Stream<List<CampusItem>> watchItems(String filter) {
    switch (filter) {
      case 'Found':
        return _feedRepository.watchRecentFoundItems(limit: 50);
      case 'Lost':
        return _feedRepository.watchRecentLostItems(limit: 50);
      default:
        return _feedRepository.watchAllRecentItems(limit: 50);
    }
  }
}
