import 'package:buk_weer/main.dart' as app;
import 'package:buk_weer/presentation/widgets/song_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Performance test for scrolling and navigation',
      (WidgetTester tester) async {
    // 1. App Launch
    app.main();
    await tester.pumpAndSettle();

    // Wait for any initial animations or data loading
    await Future.delayed(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // ─── SCENARIO 1: HOME SCREEN SCROLLING ───────────────────────────────────
    await binding.watchPerformance(
      () async {
        final homeListFinder = find.byKey(const Key('home_scroll_view'));
        expect(homeListFinder, findsOneWidget);

        await tester.fling(
          homeListFinder,
          const Offset(0, -500),
          1000,
        );
        await tester.pumpAndSettle();

        await tester.fling(
          homeListFinder,
          const Offset(0, 500),
          1000,
        );
        await tester.pumpAndSettle();
      },
      reportKey: 'home_scrolling_summary',
    );

    // ─── SCENARIO 2: FAVORITES SCREEN SCROLLING ──────────────────────────────
    // Tap Favorites icon in navigation dock (Index 1)
    // Assuming the dock items are icon buttons or similar tap targets.
    // Based on GlassDock implementation: Icons.favorite_border_rounded
    final favoritesIconFinder = find.byIcon(Icons.favorite_border_rounded);
    // If selected it might be Icons.favorite_rounded, but initially it's border.
    // Safer to find by type and index if keys aren't on dock items,
    // but we can try finding by icon.
    await tester.tap(favoritesIconFinder);
    await tester.pumpAndSettle();

    await binding.watchPerformance(
      () async {
        final favoritesListFinder =
            find.byKey(const Key('favorites_scroll_view'));
        // Favorites might be empty, so scrolling might not do much, but we test for existence.
        if (favoritesListFinder.evaluate().isNotEmpty) {
          await tester.fling(
            favoritesListFinder,
            const Offset(0, -300),
            1000,
          );
          await tester.pumpAndSettle();
        }
      },
      reportKey: 'favorites_scrolling_summary',
    );

    // ─── SCENARIO 3: SETTINGS SCREEN SCROLLING ───────────────────────────────
    final settingsIconFinder = find.byIcon(Icons.settings_outlined);
    await tester.tap(settingsIconFinder);
    await tester.pumpAndSettle();

    await binding.watchPerformance(
      () async {
        final settingsListFinder =
            find.byKey(const Key('settings_scroll_view'));
        expect(settingsListFinder, findsOneWidget);

        await tester.fling(
          settingsListFinder,
          const Offset(0, -500),
          1000,
        );
        await tester.pumpAndSettle();
      },
      reportKey: 'settings_scrolling_summary',
    );

    // ─── SCENARIO 4: HYMN DETAIL SCROLLING ──────────────────────────────────
    // Go back to Home
    final homeIconFinder = find.byIcon(Icons.library_music_outlined);
    await tester.tap(homeIconFinder);
    await tester.pumpAndSettle();

    // Tap the first SongCard
    // We need to make sure there are items.
    final songCardFinder = find.byType(SongCard);
    expect(songCardFinder, findsWidgets);

    await tester.tap(songCardFinder.first);
    await tester.pumpAndSettle();

    await binding.watchPerformance(
      () async {
        final detailListFinder =
            find.byKey(const Key('hymn_detail_scroll_view'));
        expect(detailListFinder, findsOneWidget);

        await tester.fling(
          detailListFinder,
          const Offset(0, -1000), // Scroll down more to read lyrics
          500,
        );
        await tester.pumpAndSettle();

        await tester.fling(
          detailListFinder,
          const Offset(0, 1000),
          500,
        );
        await tester.pumpAndSettle();
      },
      reportKey: 'hymn_detail_scrolling_summary',
    );

    // ─── SCENARIO 5: PRESENTATION MODE PERFORMANCE ──────────────────────────
    // Tap 'Present' button. It has label 'Present' and icon Icons.play_circle_rounded
    final presentButtonFinder = find.widgetWithText(InkWell, 'Present');
    // Or find by icon if text is hard (it's inside a custom widget _modernControlButton)
    // find.byIcon(Icons.play_circle_rounded) might return multiple if used elsewhere,
    // but likely unique on this screen.

    await tester.tap(find.byIcon(Icons.play_circle_rounded));
    await tester.pumpAndSettle();

    await binding.watchPerformance(
      () async {
        final presentationPagerFinder =
            find.byKey(const Key('presentation_page_view'));
        expect(presentationPagerFinder, findsOneWidget);

        // Swipe left (next slide)
        await tester.fling(
          presentationPagerFinder,
          const Offset(-300, 0),
          1000,
        );
        await tester.pumpAndSettle();

        // Swipe left again
        await tester.fling(
          presentationPagerFinder,
          const Offset(-300, 0),
          1000,
        );
        await tester.pumpAndSettle();
      },
      reportKey: 'presentation_mode_summary',
    );
  });
}
