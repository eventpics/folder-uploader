import 'package:eventpics_folder_uploader/core/uploader/eventpics_models.dart';
import 'package:eventpics_folder_uploader/features/free_storage_text.dart';
import 'package:eventpics_folder_uploader/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> show(WidgetTester tester, int? bytes) => tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: FreeStorageText(bytes)),
    ),
  );

  testWidgets('warns below 500 MB and shows nothing when unknown', (tester) async {
    await show(tester, 1536 * 1024 * 1024);
    expect(find.text('Freier Speicher: 1,5 GB'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber), findsNothing);

    await show(tester, 499 * 1024 * 1024);
    expect(find.text('Nur noch 499 MB Speicher frei'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber), findsOneWidget);

    await show(tester, null);
    expect(find.byType(Text), findsNothing);
  });

  test('freeBytes may be null or missing', () {
    Map<String, dynamic> event(Map<String, dynamic> extra) => {'linkId': 'A', 'title': 'A', ...extra};
    expect(EventpicsEvent.fromJson(event({'freeBytes': 314572800})).freeBytes, 314572800);
    expect(EventpicsEvent.fromJson(event({'freeBytes': null})).freeBytes, isNull);
    expect(EventpicsEvent.fromJson(event({})).freeBytes, isNull);
    expect(UploadUrlResponse.fromJson({'uploadUrl': 'https://u.test/1'}).freeBytes, isNull);
  });
}
