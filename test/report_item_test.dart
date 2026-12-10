import 'package:flutter_test/flutter_test.dart';

import 'package:test2/models/report_item.dart';

void main() {
  group('ReportItem.fromMap', () {
    test('normalises a lost report', () {
      final item = ReportItem.fromMap('lost-1', {
        'type': 'lost',
        'status': 'open',
        'itemName': 'Navy backpack',
        'category': 'Bags',
        'color': 'Navy blue',
        'brand': 'Herschel',
        'uniqueIdentifiers': 'Tan straps',
        'lastSeenLocation': 'Central Library',
        'lastSeenDate': '8 Oct',
        'lastSeenTime': '10:20 AM',
        'offerReward': true,
      });

      expect(item.isLost, isTrue);
      expect(item.displayType, 'Lost');
      expect(item.displayStatus, 'Searching');
      expect(item.description, 'Tan straps');
      expect(item.subtitle, 'Central Library · 8 Oct · 10:20 AM');
      expect(item.offerReward, isTrue);
      expect(item.imageAsset, 'assets/images/backpack.png');
    });

    test('normalises a found report', () {
      final item = ReportItem.fromMap('found-1', {
        'type': 'found',
        'status': 'handover planned',
        'itemName': 'Black umbrella',
        'category': 'Others',
        'description': 'Wooden handle',
        'locationFound': 'Bus stop',
        'dateFound': '9 Oct',
        'timeFound': '4:00 PM',
        'secretDetail': 'Sticker on the handle',
        'handoverOption': 'Security office',
      });

      expect(item.isLost, isFalse);
      expect(item.displayType, 'Found');
      expect(item.displayStatus, 'Handover planned');
      expect(item.description, 'Wooden handle');
      expect(item.subtitle, 'Bus stop · 9 Oct · 4:00 PM');
      expect(item.secretDetail, 'Sticker on the handle');
      expect(item.isReturned, isFalse);
    });

    test(
      'treats a missing timestamp as the epoch and keeps returned status',
      () {
        final item = ReportItem.fromMap('found-2', {
          'type': 'found',
          'status': 'returned',
          'itemName': 'Bottle',
        });

        expect(item.isReturned, isTrue);
        expect(item.displayStatus, 'Returned');
        expect(item.createdAt.millisecondsSinceEpoch, 0);
        expect(item.location, 'Campus');
      },
    );
  });
}
