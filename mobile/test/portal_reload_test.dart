import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:securecampus/core/widgets/portal_nav.dart';
import 'package:securecampus/core/widgets/portal_shell.dart';
import 'package:securecampus/models/admin_models.dart';
import 'package:securecampus/providers/auth_provider.dart';
import 'package:securecampus/providers/librarian_providers.dart';

final _page = StateProvider<String>((ref) => 'list');

class _List extends ConsumerWidget {
  const _List();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books = ref.watch(librarianBooksProvider).valueOrNull ?? const <BookModel>[];
    return ListView(children: [Text('books: ${books.length}')]);
  }
}

void main() {
  testWidgets('the Reload button and pulling down both fetch the data again', (tester) async {
    var loads = 0;
    await tester.pumpWidget(ProviderScope(
      overrides: [
        currentAppUserProvider.overrideWith((ref) => Stream.value(null)),
        librarianBooksProvider.overrideWith((ref) {
          loads++;
          return Stream.value(const <BookModel>[]);
        }),
      ],
      child: MaterialApp(
        home: PortalShell(
          roleLabel: 'Librarian',
          selection: _page,
          nav: const PortalNav(
            home: PortalItem(id: 'list', label: 'List', description: 'd', icon: Icons.list, screen: _List()),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(loads, 1);

    await tester.tap(find.byKey(const ValueKey('reload-button')));
    await tester.pumpAndSettle();
    expect(loads, 2);

    // A list shorter than the screen can still be pulled down.
    await tester.fling(find.text('books: 0'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(loads, 3);
  });
}
