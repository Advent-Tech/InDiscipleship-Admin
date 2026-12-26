import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship_admin/features/events/application/event_providers.dart';
import 'package:indiscipleship_admin/features/events/domain/event_model.dart';
import 'package:indiscipleship_admin/features/events/presentation/event_list_screen.dart';

void main() {
  testWidgets('renders empty event table without layout exceptions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          eventsStreamProvider.overrideWith(
            (ref) => Stream<List<EventModel>>.value(const []),
          ),
        ],
        child: const MaterialApp(home: EventListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Manage Events'), findsOneWidget);
    expect(find.text('No events found.'), findsOneWidget);
    final exception = tester.takeException();
    expect(exception, isNull);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
