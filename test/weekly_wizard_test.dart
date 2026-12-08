import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/data/models/body_measurement_log.dart';
import 'package:mounjaro/data/models/injection_log.dart';
import 'package:mounjaro/data/models/side_effect_log.dart';
import 'package:mounjaro/data/models/supplement_reminder.dart';
import 'package:mounjaro/data/models/user_profile.dart';
import 'package:mounjaro/data/models/weight_log.dart';
import 'package:mounjaro/data/repositories/mounjaro_repository.dart';
import 'package:mounjaro/features/backfill/quick_backfill_screen.dart';

class _WizardFakeRepo extends MounjaroRepository {
  UserProfile? _profile;
  final List<InjectionLog> _injections = [];
  int _seq = 1;

  _WizardFakeRepo({UserProfile? profile, List<InjectionLog>? initialInjections})
      : _profile = profile {
    if (initialInjections != null) {
      for (final inj in initialInjections) {
        _injections.add(inj.copyWith(id: _seq++));
      }
    }
  }

  @override
  Future<UserProfile?> getUserProfile() async => _profile;

  @override
  Future<UserProfile> saveUserProfile(UserProfile profile) async {
    _profile = profile;
    return profile;
  }

  @override
  Future<List<InjectionLog>> getInjections({
    DateTime? from,
    DateTime? to,
    bool descending = true,
  }) async {
    final list = [..._injections]..sort(
        (a, b) => descending
            ? b.timestamp.compareTo(a.timestamp)
            : a.timestamp.compareTo(b.timestamp),
      );
    return list;
  }

  @override
  Future<InjectionLog> insertInjection(InjectionLog log) async {
    final saved = log.copyWith(id: _seq++);
    _injections.add(saved);
    return saved;
  }

  @override
  Future<int> updateInjection(InjectionLog log) async {
    final idx = _injections.indexWhere((e) => e.id == log.id);
    if (idx == -1) return 0;
    _injections[idx] = log;
    return 1;
  }

  @override
  Future<int> deleteInjection(int id) async {
    _injections.removeWhere((e) => e.id == id);
    return 1;
  }

  @override
  Future<List<WeightLog>> getWeights({
    DateTime? from,
    DateTime? to,
    bool descending = true,
  }) async =>
      [];

  @override
  Future<List<BodyMeasurementLog>> getMeasurements({
    DateTime? from,
    DateTime? to,
    bool descending = true,
  }) async =>
      [];

  @override
  Future<List<SideEffectLog>> getSideEffects({
    DateTime? from,
    DateTime? to,
    bool descending = true,
  }) async =>
      [];

  @override
  Future<List<SupplementReminder>> getSupplements() async => [];
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr_TR');
  });

  testWidgets(
      'Haftalık Enjeksiyon Sihirbazı mevcut kayıttan bugüne 7 günlük haftaları listeler ve 0 mg ile siler',
      (WidgetTester tester) async {
    final now = DateTime.now();
    final threeWeeksAgo = DateTime(now.year, now.month, now.day, 20, 0)
        .subtract(const Duration(days: 21));
    final twoWeeksAgo = threeWeeksAgo.add(const Duration(days: 7));

    final repo = _WizardFakeRepo(
      profile: UserProfile(
        startingWeightKg: 90,
        targetWeightKg: 70,
        remainingMg: 10.0,
        createdAt: threeWeeksAgo,
        updatedAt: now,
      ),
      initialInjections: [
        InjectionLog(
          timestamp: threeWeeksAgo,
          doseMg: 2.5,
          site: InjectionSite.rightAbdomen,
          createdAt: threeWeeksAgo,
        ),
        InjectionLog(
          timestamp: twoWeeksAgo,
          doseMg: 5.0,
          site: InjectionSite.leftAbdomen,
          createdAt: twoWeeksAgo,
        ),
      ],
    );
    final controller = AppDataController(repository: repo);
    await controller.loadAll();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        locale: const Locale('tr', 'TR'),
        supportedLocales: const [Locale('tr', 'TR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: QuickBackfillScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    // 21 gün öncesinden bugüne 4 hafta (0, 7, 14, 21 gün) üretilmeli
    expect(find.text('4 hafta • 2 enjeksiyon'), findsOneWidget);
    expect(find.text('1. Hf'), findsOneWidget);
    expect(find.text('2. Hf'), findsOneWidget);
    expect(find.text('3. Hf'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -250));
    await tester.pumpAndSettle();
    expect(find.text('4. Hf'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, 250));
    await tester.pumpAndSettle();
    expect(find.text('Tüm Haftalar Güncel'), findsOneWidget);

    // 2. haftanın dropdown'ını (5 mg) 0 mg (Yapılmadı) olarak değiştirip kaydet
    await tester.tap(find.text('5 mg').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('0 mg (Yapılmadı)').last);
    await tester.pumpAndSettle();

    expect(find.text('Değişiklikleri Kaydet (1)'), findsOneWidget);
    await tester.tap(find.text('Değişiklikleri Kaydet (1)'));
    await tester.pumpAndSettle();

    // 2. haftadaki kayıt silinmeli, eldeki 10 mg stok değişmemeli
    expect(controller.injections.length, 1);
    expect(controller.injections.first.doseMg, 2.5);
    expect(controller.profile?.remainingMg, 10.0);
  });
}
