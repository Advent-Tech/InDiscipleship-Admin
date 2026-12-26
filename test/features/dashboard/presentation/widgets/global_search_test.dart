import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship_admin/features/dashboard/data/global_search_repository.dart';
import 'package:indiscipleship_admin/features/dashboard/presentation/widgets/top_app_bar.dart';

void main() {
  testWidgets('global search opens matching result destination', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => Scaffold(
            appBar: TopAppBar(onMenuPressed: () {}),
            body: const Text('Home'),
          ),
        ),
        GoRoute(
          path: '/users/:uid',
          builder: (context, state) =>
              Text('User ${state.pathParameters['uid']}'),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          globalSearchRepositoryProvider.overrideWith(
            (ref) => _FakeGlobalSearchRepository([
              const GlobalSearchResult(
                type: GlobalSearchResultType.user,
                title: 'Alice Smith',
                subtitle: 'alice@example.com',
                searchableText: 'alice smith alice@example.com',
                destination: '/users/user-1',
              ),
            ]),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.tap(find.byType(TextField).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'alice');
    await tester.pumpAndSettle();

    expect(find.text('Alice Smith'), findsOneWidget);
    await tester.tap(find.text('Alice Smith'));
    await tester.pumpAndSettle();

    expect(find.text('User user-1'), findsOneWidget);
  });
}

class _FakeGlobalSearchRepository implements GlobalSearchRepository {
  final List<GlobalSearchResult> results;

  _FakeGlobalSearchRepository(this.results);

  @override
  Future<List<GlobalSearchResult>> loadIndex() async => results;
}
