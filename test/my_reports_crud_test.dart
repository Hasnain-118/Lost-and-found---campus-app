import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:test2/models/report_item.dart';
import 'package:test2/screens/my_reports/edit_report_screen.dart';
import 'package:test2/screens/my_reports/my_reports_screen.dart';
import 'package:test2/services/reports_repository.dart';

/// In-memory [ReportsRepository] used to exercise the CRUD UI without a live
/// Firebase project.
class FakeReportsRepository implements ReportsRepository {
  FakeReportsRepository(List<ReportItem> initial) : _reports = [...initial];

  final List<ReportItem> _reports;
  final StreamController<List<ReportItem>> _updates =
      StreamController<List<ReportItem>>.broadcast();

  List<ReportItem> get reports => List.unmodifiable(_reports);

  @override
  Stream<List<ReportItem>> watchReports() async* {
    yield List<ReportItem>.unmodifiable(_reports);
    yield* _updates.stream;
  }

  @override
  Stream<List<ReportItem>> watchAllReports() async* {
    yield List<ReportItem>.unmodifiable(_reports);
    yield* _updates.stream;
  }

  @override
  Future<void> createReport({
    required String type,
    required Map<String, dynamic> data,
  }) async {
    _reports.add(
      ReportItem(
        id: 'created-${_reports.length + 1}',
        type: type,
        itemName: (data['itemName'] ?? 'Untitled').toString(),
        category: (data['category'] ?? '').toString(),
        color: (data['color'] ?? '').toString(),
        brand: (data['brand'] ?? '').toString(),
        description: (data['description'] ?? '').toString(),
        location: (data['location'] ?? '').toString(),
        date: (data['date'] ?? '').toString(),
        time: (data['time'] ?? '').toString(),
        status: (data['status'] ?? 'open').toString(),
        offerReward: data['offerReward'] == true,
        secretDetail: (data['secretDetail'] ?? '').toString(),
        handoverOption: (data['handoverOption'] ?? '').toString(),
        createdAt: DateTime.now(),
        imageAsset: ReportItem.imageForCategory(
          (data['category'] ?? '').toString(),
        ),
        imageUrl: (data['imageUrl'] ?? '').toString(),
      ),
    );
    _updates.add(List.unmodifiable(_reports));
  }

  @override
  Future<void> updateReport(ReportItem report) async {
    final index = _reports.indexWhere((item) => item.id == report.id);
    if (index == -1) {
      throw StateError('Report ${report.id} not found');
    }
    _reports[index] = report;
    _updates.add(List.unmodifiable(_reports));
  }

  @override
  Future<void> deleteReport(ReportItem report) async {
    _reports.removeWhere((item) => item.id == report.id);
    _updates.add(List.unmodifiable(_reports));
  }

  Future<void> dispose() => _updates.close();
}

ReportItem _lostReport({
  String id = 'lost-1',
  String name = 'Navy backpack',
  String status = 'open',
}) {
  return ReportItem(
    id: id,
    type: 'lost',
    itemName: name,
    category: 'Bags',
    color: 'Navy blue',
    brand: 'Herschel',
    description: 'Blue zipper pull',
    location: 'Central Library',
    date: '8 Oct',
    time: '10:20 AM',
    status: status,
    offerReward: false,
    secretDetail: '',
    handoverOption: '',
    createdAt: DateTime(2026, 10, 8),
    imageAsset: ReportItem.imageForCategory('Bags'),
  );
}

ReportItem _foundReport({
  String id = 'found-1',
  String name = 'Black umbrella',
  String status = 'reported',
}) {
  return ReportItem(
    id: id,
    type: 'found',
    itemName: name,
    category: 'Others',
    color: 'Black',
    brand: 'Totes',
    description: 'Wooden handle',
    location: 'Bus stop',
    date: '9 Oct',
    time: '4:00 PM',
    status: status,
    offerReward: false,
    secretDetail: 'Sticker on the handle',
    handoverOption: 'Security office',
    createdAt: DateTime(2026, 10, 9),
    imageAsset: ReportItem.imageForCategory('Others'),
  );
}

Widget _app(ReportsRepository repository) {
  return MaterialApp(home: MyReportsScreen(repository: repository));
}

void main() {
  testWidgets('reads saved lost and found reports and filters them', (
    tester,
  ) async {
    final repository = FakeReportsRepository([_lostReport(), _foundReport()]);
    addTearDown(repository.dispose);

    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    // Default filter is "My Lost".
    expect(find.text('My Lost · 1'), findsOneWidget);
    expect(find.text('My Found · 1'), findsOneWidget);
    expect(find.text('Navy backpack'), findsOneWidget);
    expect(find.text('Black umbrella'), findsNothing);

    await tester.tap(find.text('My Found · 1'));
    await tester.pumpAndSettle();

    expect(find.text('Black umbrella'), findsOneWidget);
    expect(find.text('Navy backpack'), findsNothing);

    await tester.tap(find.text('Returned · 0'));
    await tester.pumpAndSettle();

    expect(find.text('Nothing here yet'), findsOneWidget);
  });

  testWidgets('edits a report through the pre-filled form and keeps it saved', (
    tester,
  ) async {
    final repository = FakeReportsRepository([_lostReport()]);
    addTearDown(repository.dispose);

    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('report_menu_lost-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.byType(EditReportScreen), findsOneWidget);

    final nameField = find.byKey(const ValueKey('edit_item_name'));
    expect(
      tester.widget<TextFormField>(nameField).controller?.text,
      'Navy backpack',
    );

    await tester.enterText(nameField, 'Updated backpack');
    await tester.enterText(
      find.byKey(const ValueKey('edit_description')),
      'Updated identifiers',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('save_report_button')),
    );
    await tester.tap(find.byKey(const ValueKey('save_report_button')));
    await tester.pumpAndSettle();

    expect(repository.reports, hasLength(1));
    expect(repository.reports.single.itemName, 'Updated backpack');
    expect(repository.reports.single.description, 'Updated identifiers');
    expect(find.text('Updated backpack'), findsOneWidget);
    expect(find.text('Navy backpack'), findsNothing);

    // Rebuilding the screen reads the saved record again, like a refresh.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.text('Updated backpack'), findsOneWidget);
  });

  testWidgets('edits a found report without losing found-only fields', (
    tester,
  ) async {
    final repository = FakeReportsRepository([_foundReport()]);
    addTearDown(repository.dispose);

    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('My Found · 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('report_menu_found-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.byType(EditReportScreen), findsOneWidget);
    expect(find.text('Editing a found item report'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('edit_item_name')),
      'Updated umbrella',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('save_report_button')),
    );
    await tester.tap(find.byKey(const ValueKey('save_report_button')));
    await tester.pumpAndSettle();

    final saved = repository.reports.single;
    expect(saved.isLost, isFalse);
    expect(saved.itemName, 'Updated umbrella');
    expect(saved.secretDetail, 'Sticker on the handle');
    expect(saved.handoverOption, 'Security office');
    expect(find.text('Updated umbrella'), findsOneWidget);
  });

  testWidgets('deletes only after confirmation', (tester) async {
    final repository = FakeReportsRepository([_lostReport()]);
    addTearDown(repository.dispose);

    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('report_menu_lost-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete report?'), findsOneWidget);

    // Cancel keeps the report.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repository.reports, hasLength(1));

    await tester.tap(find.byKey(const ValueKey('report_menu_lost-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm_delete_report')));
    await tester.pumpAndSettle();

    expect(repository.reports, isEmpty);
    expect(find.text('Navy backpack'), findsNothing);
  });

  testWidgets('shows empty state when no reports exist', (tester) async {
    final repository = FakeReportsRepository([]);
    addTearDown(repository.dispose);

    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.text('Nothing here yet'), findsOneWidget);
  });
}
