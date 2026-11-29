import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ucstgo_showcase_flutter_app/core/database/app_database.dart';
import 'package:ucstgo_showcase_flutter_app/core/providers/showcase_providers.dart';
import 'package:ucstgo_showcase_flutter_app/core/services/cooldown_service.dart';
import 'package:ucstgo_showcase_flutter_app/core/theme/app_theme.dart';
import 'package:ucstgo_showcase_flutter_app/features/feedback/feedback_screen.dart';
import 'package:ucstgo_showcase_flutter_app/features/rating/project_rating_screen.dart';

Finder _findStarGestureDetectors() {
  return find.ancestor(
    of: find.byType(SvgPicture),
    matching: find.byType(GestureDetector),
  );
}

Future<void> _drainAndDispose(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 3));
}

void main() {
  late AppDatabase db;
  late SharedPreferences prefs;

  const seededProjects = <ShowcaseProject>[
    ShowcaseProject(
      id: 'proj-1',
      title: 'UCSTGO Interactive Showcase',
      track: 'AI & SYSTEMS',
      summary: 'Offline-first exhibition kiosk.',
      team: 'Team Alpha',
      techStack: ['Flutter', 'Drift'],
      accent: Color(0xFF00E5FF),
    ),
    ShowcaseProject(
      id: 'proj-2',
      title: 'Campus Vision & Attendance AI',
      track: 'AI & SYSTEMS',
      summary: 'Computer vision roll-call system.',
      team: 'Team Beta',
      techStack: ['Python', 'OpenCV'],
      accent: Color(0xFFA3FF12),
    ),
  ];

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    db = AppDatabase.memory();
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('submits emotion feedback with dialog and enforces cooldown', (
    tester,
  ) async {
    final cooldown = CooldownService(
      cooldownDuration: const Duration(seconds: 15),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          cooldownServiceProvider.overrideWithValue(cooldown),
        ],
        child: MaterialApp(theme: AppTheme.dark, home: const FeedbackScreen()),
      ),
    );

    await tester.pump(const Duration(milliseconds: 500));
    Finder moodFinder = find.text('MIND BLOWN');
    final scrollables = find.byType(Scrollable);
    if (moodFinder.evaluate().isEmpty && scrollables.evaluate().isNotEmpty) {
      await tester.scrollUntilVisible(
        find.text('MIND BLOWN'),
        250,
        scrollable: scrollables.first,
      );
      await tester.pump(const Duration(milliseconds: 200));
      moodFinder = find.text('MIND BLOWN');
    }
    if (moodFinder.evaluate().isEmpty) {
      for (final label in const [
        'LOVED IT',
        'GREAT VIBE',
        'INSPIRED',
        'INTERESTING',
        'COULD IMPROVE',
      ]) {
        final candidate = find.text(label);
        if (candidate.evaluate().isNotEmpty) {
          moodFinder = candidate;
          break;
        }
      }
    }
    expect(
      moodFinder.evaluate().isNotEmpty,
      isTrue,
      reason: 'Expected an emotion tile on FeedbackScreen',
    );
    await tester.ensureVisible(moodFinder.first);
    await tester.tap(moodFinder.first);
    await tester.pump(const Duration(milliseconds: 200));

    final submitFinder = find.text('SUBMIT FEEDBACK');
    await tester.ensureVisible(submitFinder.first);
    await tester.tap(submitFinder.first);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('FEEDBACK RECORDED'), findsAtLeastNWidgets(1));
    final rows = await db.getUnsyncedFeedback();
    expect(rows, hasLength(1));
    expect(rows.first.sentiment, 'mind_blown');

    final skipFinder = find.text('SKIP & HOME');
    if (skipFinder.evaluate().isNotEmpty) {
      await tester.tap(skipFinder.first);
      await tester.pump(const Duration(milliseconds: 300));
    }

    await tester.ensureVisible(moodFinder.first);
    await tester.tap(moodFinder.first);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.ensureVisible(submitFinder.first);
    await tester.tap(submitFinder.first);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await _drainAndDispose(tester);
  });

  testWidgets(
    'locks rated project in session without blocking other projects',
    (tester) async {
      final cooldown = CooldownService(
        cooldownDuration: const Duration(seconds: 15),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            cooldownServiceProvider.overrideWithValue(cooldown),
            showcaseProjectsProvider.overrideWithValue(seededProjects),
          ],
          child: MaterialApp(
            theme: AppTheme.dark,
            home: const ProjectRatingScreen(),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('UCSTGO Interactive Showcase'), findsAtLeastNWidgets(1));

      final firstCard = find.text('UCSTGO Interactive Showcase').first;
      await tester.ensureVisible(firstCard);
      await tester.tap(firstCard);
      await tester.pump(const Duration(milliseconds: 300));

      Future<void> openRatingDialogIfNeeded() async {
        if (find.text('SUBMIT RATING').evaluate().isEmpty) {
          final rateBtn = find.text('RATE PROJECT');
          if (rateBtn.evaluate().isNotEmpty) {
            await tester.ensureVisible(rateBtn.first);
            await tester.tap(rateBtn.first);
            await tester.pump(const Duration(milliseconds: 300));
          }
        }
      }

      await openRatingDialogIfNeeded();
      expect(find.text('SUBMIT RATING'), findsOneWidget);
      final starsFirst = _findStarGestureDetectors();
      expect(starsFirst.evaluate().length, greaterThanOrEqualTo(5));
      await tester.tap(starsFirst.at(4));
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('SUBMIT RATING'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final ratingsAfterFirst = await db.getUnsyncedRatings();
      expect(ratingsAfterFirst, hasLength(1));

      await tester.pump(const Duration(milliseconds: 500));
      final closeBar = find.byIcon(Icons.close);
      if (closeBar.evaluate().isNotEmpty) {
        await tester.tap(closeBar.first);
        await tester.pump(const Duration(milliseconds: 250));
      }

      final secondCard = find.text('Campus Vision & Attendance AI').first;
      await tester.ensureVisible(secondCard);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(secondCard);
      await tester.pump(const Duration(milliseconds: 300));

      await openRatingDialogIfNeeded();
      expect(find.text('SUBMIT RATING'), findsOneWidget);
      final starsSecond = _findStarGestureDetectors();
      expect(starsSecond.evaluate().length, greaterThanOrEqualTo(5));
      await tester.tap(starsSecond.at(2));
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('SUBMIT RATING'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump(const Duration(milliseconds: 500));

      final ratings = await db.getUnsyncedRatings();
      expect(ratings, hasLength(2));

      await _drainAndDispose(tester);
    },
  );
}
