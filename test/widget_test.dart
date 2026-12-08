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
import 'package:mounjaro/features/shell/main_shell.dart';

class _FakeRepository extends MounjaroRepository {
  UserProfile? _profile;
  final List<WeightLog> _weights = [];

  _FakeRepository({UserProfile? initialProfile}) : _profile = initialProfile;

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
  }) async =>
      [];

  @override
  Future<List<WeightLog>> getWeights({
    DateTime? from,
    DateTime? to,
    bool descending = true,
  }) async =>
      _weights;

  @override
  Future<WeightLog> insertWeight(WeightLog log) async {
    final saved = log.copyWith(id: _weights.length + 1);
    _weights.insert(0, saved);
    return saved;
  }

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

Widget _wrapWithApp(Widget child) {
  return MaterialApp(
    theme: AppTheme.darkTheme,
    locale: const Locale('tr', 'TR'),
    supportedLocales: const [Locale('tr', 'TR')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: child,
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr_TR');
  });

  testWidgets('İlk açılışta profil yoksa Onboarding ekranı açılır', (
    WidgetTester tester,
  ) async {
    final controller = AppDataController(repository: _FakeRepository());
    await tester.pumpWidget(_wrapWithApp(MainShell(controller: controller)));
    await tester.pumpAndSettle();

    expect(find.text('Mounjaro Takip\'e Hoş Geldin'), findsOneWidget);
    expect(find.text('Kilo ve Boy Bilgilerin'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Kaydet ve Başla'), findsOneWidget);
  });

  testWidgets('Profil varsa 3 sekmeli Türkçe navigasyon kabuğu açılır', (
    WidgetTester tester,
  ) async {
    final now = DateTime.now();
    final controller = AppDataController(
      repository: _FakeRepository(
        initialProfile: UserProfile(
          startingWeightKg: 95,
          targetWeightKg: 70,
          createdAt: now,
          updatedAt: now,
        ),
      ),
    );
    await tester.pumpWidget(_wrapWithApp(MainShell(controller: controller)));
    await tester.pumpAndSettle();

    expect(find.text('Ana Sayfa'), findsOneWidget);
    expect(find.text('Enjeksiyon Takibi'), findsOneWidget);
    expect(find.text('Kilo ve Ölçü Takibi'), findsOneWidget);

    await tester.tap(find.text('Enjeksiyon Takibi'));
    await tester.pumpAndSettle();
    expect(find.text('Önerilen Bölge'), findsOneWidget);

    await tester.tap(find.text('Kilo ve Ölçü Takibi'));
    await tester.pumpAndSettle();
    expect(find.text('Kilo Değişim Grafiği'), findsOneWidget);
  });
}
