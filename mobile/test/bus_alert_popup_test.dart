import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:securecampus/features/student/widgets/bus_alert_popup.dart';
import 'package:securecampus/models/dashboard_models.dart';
import 'package:securecampus/providers/student_providers.dart';

final _now = DateTime(2026, 12, 1, 15, 0);

AppNotification _note(String id, {Duration age = Duration.zero, bool read = false, String type = 'BUS_10_MIN'}) =>
    AppNotification(
      id: id,
      title: 'Bus Arriving Soon',
      message: 'message $id',
      type: type,
      isRead: read,
      createdAt: _now.subtract(age),
    );

Future<StreamController<List<AppNotification>>> _open(WidgetTester tester) async {
  final stream = StreamController<List<AppNotification>>();
  addTearDown(stream.close);
  await tester.pumpWidget(ProviderScope(
    overrides: [studentNotificationsProvider.overrideWith((ref) => stream.stream)],
    child: MaterialApp(
      home: BusAlertPopup(clock: () => _now, onOpenAlerts: () {}, child: const Scaffold(body: Text('home'))),
    ),
  ));
  return stream;
}

void main() {
  testWidgets('a new bus alert pops up once; old, read and other notifications do not', (tester) async {
    final stream = await _open(tester);
    final old = _note('old', age: const Duration(days: 8));
    stream.add([old]);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);

    final list = [_note('new'), _note('lib', type: 'LIBRARY_OVERDUE'), _note('seen', read: true), old];
    stream.add(list);
    await tester.pumpAndSettle();
    expect(find.text('message new'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    stream.add(List.of(list));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('an alert from a moment ago still pops up when the portal opens', (tester) async {
    final stream = await _open(tester);
    stream.add([_note('just', age: const Duration(seconds: 40))]);
    await tester.pumpAndSettle();
    expect(find.text('message just'), findsOneWidget);
  });

  testWidgets('older alerts arriving after an empty first list stay quiet', (tester) async {
    final stream = await _open(tester);
    stream.add(const []);
    await tester.pumpAndSettle();
    stream.add([_note('yesterday', age: const Duration(days: 1))]);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
