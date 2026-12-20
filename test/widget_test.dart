import 'package:flutter_test/flutter_test.dart';
import 'package:tune_vault/main.dart';

void main() {
  testWidgets('TuneVault loads library tracks and switches tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TuneVaultApp());

    expect(find.text('TuneVault'), findsOneWidget);
    expect(find.text('Someday in the Rain'), findsOneWidget);

    await tester.tap(find.text('Playlist'));
    await tester.pumpAndSettle();
    expect(find.text('Your Playlists'), findsOneWidget);

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Play a few songs from your Library'),
      findsOneWidget,
    );
  });
}
