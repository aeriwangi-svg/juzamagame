import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:juz_amma_kids/main.dart';
import 'package:juz_amma_kids/state/app_state.dart';
import 'package:juz_amma_kids/data/surah_data.dart';
import 'package:juz_amma_kids/screens/parent_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App boots and shows splash screen', (WidgetTester tester) async {
    final state = AppState();
    await state.load();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(value: state, child: const JuzAmmaApp()),
    );
    await tester.pump();
    expect(find.text('HAFALAN'), findsOneWidget);
    expect(find.text('JUZ AMMA'), findsOneWidget);
  });

  testWidgets('Onboarding flag persists after completeOnboarding',
      (WidgetTester tester) async {
    final state = AppState();
    await state.load();
    expect(state.onboarded, isFalse);
    await state.completeOnboarding(name: 'Aisyah', age: 7);
    expect(state.onboarded, isTrue);
    expect(state.name, 'Aisyah');
    expect(state.age, 7);
  });

  test('grantReward levels up correctly when xp exceeds threshold', () async {
    final state = AppState();
    await state.load();
    final startingLevel = state.level;
    await state.grantReward(xpDelta: state.xpNext + 50, coinsDelta: 10);
    expect(state.level, startingLevel + 1);
    expect(state.xp, 50);
    expect(state.coins, 10);
  });

  test('default state values for a fresh install are zeroed', () async {
    final state = AppState();
    await state.load();
    expect(state.streak, 0);
    expect(state.coins, 0);
    expect(state.xp, 0);
    expect(state.level, 1);
  });

  test('fullSurahByNo returns Al-Falaq and null for missing surahs', () {
    expect(fullSurahByNo(113), isNotNull);
    expect(fullSurahByNo(113)!.name, 'Al-Falaq');
    expect(fullSurahByNo(78), isNull);
  });

  test('Mission progress never divides by zero', () {
    for (final m in kMissions) {
      expect(m.target, greaterThan(0),
          reason: 'Mission ${m.id} has target=0 which would cause div/0');
    }
  });

  testWidgets('Parent screen is gated by lock until unlocked',
      (WidgetTester tester) async {
    final state = AppState();
    await state.load();
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider<AppState>.value(
          value: state,
          child: const ParentScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Lock gate is visible.
    expect(find.text('Mode Orang Tua'), findsOneWidget);
    expect(find.text('17 + 25 = ?'), findsOneWidget);
    // Unlocked content (the activity chart heading) is not visible yet.
    expect(find.text('Aktivitas Minggu Ini'), findsNothing);
  });

  testWidgets('Parent screen unlocks with the default PIN',
      (WidgetTester tester) async {
    final state = AppState();
    await state.load();
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider<AppState>.value(
          value: state,
          child: const ParentScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '1234');
    await tester.tap(find.text('BUKA'));
    await tester.pumpAndSettle();

    expect(find.text('Aktivitas Minggu Ini'), findsOneWidget);
  });

  test('surahOrigin returns MADANIYAH for An-Nasr, MAKKIYAH for Al-Falaq', () {
    expect(surahOrigin(110), 'MADANIYAH');
    expect(surahOrigin(98), 'MADANIYAH');
    expect(surahOrigin(99), 'MADANIYAH');
    expect(surahOrigin(113), 'MAKKIYAH');
    expect(surahOrigin(78), 'MAKKIYAH');
  });

  test('completeOnboarding stores name and age', () async {
    final state = AppState();
    await state.load();
    await state.completeOnboarding(name: 'Fatimah', age: 8);

    final reloaded = AppState();
    await reloaded.load();
    expect(reloaded.name, 'Fatimah');
    expect(reloaded.age, 8);
    expect(reloaded.onboarded, isTrue);
  });

  test('setParentPin persists the new PIN', () async {
    final state = AppState();
    await state.load();
    expect(state.parentPin, '1234');
    await state.setParentPin('9876');

    final reloaded = AppState();
    await reloaded.load();
    expect(reloaded.parentPin, '9876');
  });

  test('setLastPosition persists surah & ayat index', () async {
    final state = AppState();
    await state.load();
    await state.setLastPosition(103, 2);

    final reloaded = AppState();
    await reloaded.load();
    expect(reloaded.lastSurahNo, 103);
    expect(reloaded.lastAyatIdx, 2);
  });
}
