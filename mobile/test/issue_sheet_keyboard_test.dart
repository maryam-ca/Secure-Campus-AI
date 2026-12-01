import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:securecampus/features/librarian/librarian_scan_screen.dart';
import 'package:securecampus/models/admin_models.dart';
import 'package:securecampus/models/student_model.dart';
import 'package:securecampus/providers/librarian_providers.dart';
import 'package:securecampus/repositories/librarian_repository.dart';

class _FakeRepo implements LibrarianRepository {
  @override
  Future<List<StudentModel>> fetchAllStudents() async => [
        for (var i = 1; i <= 16; i++)
          StudentModel(
            uid: 's$i',
            registrationNumber: 'FA23-BSE-${'$i'.padLeft(3, '0')}',
            name: 'Student $i',
            program: 'BSE',
            semester: 5,
            email: 's$i@x.edu',
            courseIds: const [],
          ),
      ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('issue book sheet does not overflow with the keyboard open', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400); // 360 x 800
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final books = [
      BookModel(id: 'BOOK-001', title: 'Introduction to Algorithms', author: 'Cormen', category: 'CS', available: true),
    ];
    await tester.pumpWidget(ProviderScope(
      overrides: [
        librarianBooksProvider.overrideWith((ref) => Stream.value(books)),
        librarianRepositoryProvider.overrideWithValue(_FakeRepo()),
      ],
      child: const MaterialApp(home: Scaffold(body: LibrarianScanScreen())),
    ));
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'algor');
    await tester.pump();
    await tester.tap(find.text('Introduction to Algorithms'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // The keyboard comes up, then the librarian types and the list fills.
    tester.view.viewInsets = const FakeViewPadding(bottom: 1200); // 400 logical px
    await tester.enterText(find.widgetWithText(TextField, 'Student ID or name'), 'fa');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.textContaining('16 students found'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // The button below the list can still be reached by scrolling.
    await tester.ensureVisible(find.text('Issue Book'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
