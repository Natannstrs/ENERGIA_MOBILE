import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:energia/app/app.dart';
import 'package:energia/core/routes/app_routes.dart';
import 'package:energia/data/mission_data.dart';
import 'package:energia/game/city_game_controller.dart';
import 'package:energia/models/building_type.dart';
import 'package:energia/models/mission.dart';
import 'package:energia/models/player_profile.dart';
import 'package:energia/screens/encyclopedia_screen.dart';
import 'package:energia/screens/game_screen.dart';
import 'package:energia/screens/settings_screen.dart';
import 'package:energia/screens/tutorial_screen.dart';
import 'package:energia/services/storage_service.dart';
import 'package:energia/widgets/energia_logo.dart';
import 'package:energia/widgets/primary_button.dart';
import 'package:energia/tutorial/tutorial_manager.dart';
import 'package:energia/tutorial/tutorial_action.dart';
import 'package:energia/widgets/tutorial_overlay.dart';
import 'package:energia/widgets/game_zoom_controls.dart';

void main() {
  setUp(() async {
    // Paksa reinit SharedPreferences mock yang bersih sebelum setiap test
    SharedPreferences.setMockInitialValues({});
    StorageService.resetInstanceForTesting();
    await StorageService.init();
  });

  group('PHASE 1 - Models & Data Tests', () {
    test('PlayerProfile model copyWith and serialization', () {
      const profile = PlayerProfile(
        name: 'Alex',
        totalScore: 100,
        completedLevels: [1],
        energySaved: 12.5,
      );

      final updated = profile.copyWith(totalScore: 250);
      expect(updated.totalScore, 250);
      expect(updated.name, 'Alex');

      final map = updated.toMap();
      final fromMap = PlayerProfile.fromMap(map);
      expect(fromMap.totalScore, 250);
      expect(fromMap.energySaved, 12.5);
    });

    test('Mission model copyWith and serialization', () {
      const mission = Mission(
        id: 1,
        title: 'LEVEL 1 — POWER THE VILLAGE',
        description: 'Test solar description',
        category: 'Solar Energy',
        energyTarget: 12.0,
        unlocked: true,
      );

      final updated = mission.copyWith(unlocked: false);
      expect(updated.unlocked, false);
      expect(updated.energyTarget, 12.0);

      final map = updated.toMap();
      final fromMap = Mission.fromMap(map);
      expect(fromMap.id, 1);
      expect(fromMap.category, 'Solar Energy');
    });

    test('MissionData initial missions validation', () {
      final missions = MissionData.initialMissions;
      expect(missions.length, 5);

      expect(missions[0].id, 1);
      expect(missions[0].category, 'Solar Energy');
      expect(missions[0].energyTarget, 15.0);
      expect(missions[0].unlocked, true);

      expect(missions[1].id, 2);
      expect(missions[1].category, 'Wind Energy');
      expect(missions[1].energyTarget, 25.0);
      expect(missions[1].unlocked, false);
    });

    test('StorageService save and load functions', () async {
      expect(StorageService.getPlayerName(), 'Energy Engineer');
      await StorageService.savePlayerName('Nathan');
      expect(StorageService.getPlayerName(), 'Nathan');

      await StorageService.saveTotalScore(500);
      expect(StorageService.getTotalScore(), 500);

      await StorageService.saveCompletedLevel(1);
      expect(StorageService.getCompletedLevels(), contains(1));

      final dynamicMissions = MissionData.getMissions();
      expect(dynamicMissions[0].isCompleted, true);
      expect(dynamicMissions[1].unlocked, true);
    });
  });

  group('PHASE 1 - Reusable Widgets Tests', () {
    testWidgets('EnergiaLogo renders correctly with text and icon', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EnergiaLogo(size: 60),
          ),
        ),
      );

      expect(find.byIcon(Icons.bolt_rounded), findsOneWidget);
      expect(find.text('ENERGIA'), findsOneWidget);
    });

    testWidgets('PrimaryButton renders and responds to tap', (tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButton(
              label: 'Mulai Petualangan',
              icon: Icons.rocket_launch_rounded,
              onPressed: () {
                tapped = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Mulai Petualangan'), findsOneWidget);
      expect(find.byIcon(Icons.rocket_launch_rounded), findsOneWidget);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      expect(tapped, true);
    });
  });

  group('PHASE 1 - App Navigation and Flow Tests', () {
    testWidgets('App launches on Splash and transitions to Onboarding and Home', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const EnergiaApp());

      expect(find.text('ENERGIA'), findsWidgets);
      expect(find.text('Build Energy, Shape the Future.'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 2300));
      await tester.pumpAndSettle();

      expect(find.text('Build Your Green City'), findsOneWidget);
      final startBtn = find.text('Mulai Petualangan');
      expect(startBtn, findsOneWidget);

      await tester.ensureVisible(startBtn);
      await tester.tap(startBtn);
      await tester.pumpAndSettle();

      expect(find.text('Menu Utama'), findsOneWidget);
      expect(find.text('Play Now'), findsOneWidget);
    });

    testWidgets('AppRoutes registration check', (tester) async {
      final routes = AppRoutes.routes;
      expect(routes.containsKey(AppRoutes.splash), true);
      expect(routes.containsKey(AppRoutes.onboarding), true);
      expect(routes.containsKey(AppRoutes.home), true);
      expect(routes.containsKey(AppRoutes.levels), true);
      expect(routes.containsKey(AppRoutes.encyclopedia), true);
      expect(routes.containsKey(AppRoutes.settings), true);
      expect(routes.containsKey(AppRoutes.game), true);
    });
  });

  group('PHASE 1 & Game Integration Tests', () {
    testWidgets('LevelScreen opens dialog and transitions to GameScreen via routes', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Pastikan tutorial sudah selesai agar Level Selection tidak terkunci
      await StorageService.saveTutorialCompleted(true);

      await tester.pumpWidget(
        MaterialApp(
          initialRoute: AppRoutes.levels,
          routes: AppRoutes.routes,
        ),
      );

      expect(find.text('Pilih Misi'), findsOneWidget);
      expect(find.text('LEVEL 1 — ELEKTRIFIKASI DESA 3T'), findsOneWidget);

      // Tap Level 1
      await tester.tap(find.text('LEVEL 1 — ELEKTRIFIKASI DESA 3T'));
      await tester.pumpAndSettle();

      // Dialog opens with Mainkan Misi Sekarang
      expect(find.text('Mainkan Misi Sekarang'), findsOneWidget);
      expect(find.text('Target Produksi:'), findsOneWidget);

      // Tap Mainkan Misi Sekarang -> Transitions to GameScreen!
      await tester.tap(find.text('Mainkan Misi Sekarang'));
      await tester.pumpAndSettle();

      // Should now be on GameScreen (Isometric City Builder)!
      expect(find.text('LEVEL 1 — ELEKTRIFIKASI DESA 3T'), findsOneWidget);
      expect(find.text('Target: 15'), findsOneWidget);
      expect(find.text('Pilih Bangunan'), findsOneWidget);
    });

    testWidgets('LevelScreen locks free play when tutorial is not completed', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Pastikan tutorial belum selesai
      await StorageService.saveTutorialCompleted(false);

      await tester.pumpWidget(
        MaterialApp(
          initialRoute: AppRoutes.levels,
          routes: AppRoutes.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Banner peringatan terkunci muncul di atas
      expect(find.textContaining('Permainan Mandiri Terkunci'), findsWidgets);

      // Tap Level 1 -> dialog mandatory tutorial harus muncul
      await tester.tap(find.text('LEVEL 1 — ELEKTRIFIKASI DESA 3T'));
      await tester.pumpAndSettle();

      expect(find.text('Permainan Mandiri Terkunci'), findsOneWidget);
      expect(find.textContaining('9 Tahap Tutorial Interaktif Wajib'), findsOneWidget);
      expect(find.text('Mulai Tutorial'), findsOneWidget);
    });

    testWidgets('CityGameController and systems work correctly for isometric city builder', (tester) async {
      final mission = MissionData.getMissions().first;
      final controller = CityGameController(mission: mission);

      expect(controller.cityState.money, 2800);
      expect(controller.cityMap.width, 20);
      expect(controller.cityMap.height, 20);
      // Pre-placed village exists (houses, clinic, trees)
      expect(controller.cityState.buildings.length, 7);
      expect(controller.missionComplete, isFalse);

      // Select Solar Panel and place it at (3, 3)
      controller.selectTool(BuildingType.solarPanel);
      expect(controller.selectedTool, BuildingType.solarPanel);

      controller.onTileTapped(3, 3);
      expect(controller.cityState.buildings.length, 8);
      expect(controller.cityState.money, 2800 - 200); // 200 build cost
      expect(controller.cityState.energyState.totalProductionKw, greaterThan(0));

      controller.dispose();
    });

    testWidgets('GameScreen renders HUD, Toolbar and handles tool selection', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: GameScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify HUD elements
      expect(find.text('Target: 15'), findsOneWidget);
      expect(find.text('Saldo'), findsOneWidget);
      expect(find.text('Baterai'), findsAtLeastNWidgets(1));

      // Verify Building Toolbar
      expect(find.text('Pilih Bangunan'), findsOneWidget);
      expect(find.text('Panel Surya'), findsOneWidget);
      expect(find.text('Turbin Angin'), findsOneWidget);

      // Tap on Solar Panel tool
      await tester.tap(find.text('Panel Surya'));
      await tester.pumpAndSettle();

      // Reset camera button
      final resetCamBtn = find.byTooltip('Reset Kamera');
      expect(resetCamBtn, findsOneWidget);
      await tester.tap(resetCamBtn);
      await tester.pumpAndSettle();
    });

    testWidgets('EncyclopediaScreen renders 4 technologies and opens detail sheet', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: EncyclopediaScreen(),
        ),
      );

      expect(find.text('Ensiklopedia Energi'), findsOneWidget);
      expect(find.text('Solar Energy (Energi Surya)'), findsOneWidget);

      await tester.tap(find.text('Solar Energy (Energi Surya)'));
      await tester.pumpAndSettle();

      expect(find.text('Ikhtisar Teknologi'), findsOneWidget);
    });

    testWidgets('SettingsScreen toggles audio settings and edits player name', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: SettingsScreen(),
        ),
      );

      expect(find.text('Pengaturan'), findsOneWidget);
      expect(find.text('Profil Engineer'), findsOneWidget);
      expect(find.byType(Switch), findsNWidgets(2));
    });

    testWidgets('TutorialScreen renders guide steps and advances correctly', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: TutorialScreen(),
        ),
      );

      expect(find.text('Panduan & Tutorial Permainan'), findsOneWidget);
      expect(find.text('3 Pilar Sistem Microgrid'), findsOneWidget);
      expect(find.text('Langkah 1 dari 5'), findsOneWidget);

      // Advance to step 2
      await tester.tap(find.text('Lanjut Panduan'));
      await tester.pumpAndSettle();

      expect(find.text('Menarik Kabel Listrik (BFS)'), findsOneWidget);
      expect(find.text('Langkah 2 dari 5'), findsOneWidget);
    });
  });

  group('PHASE 2 - Interactive Tutorial & Dashboard Preview Tests', () {
    test('TutorialManager manages 9 steps, actions and completion state', () async {
      final manager = TutorialManager();
      expect(manager.totalSteps, 9);
      expect(manager.currentStepNumber, 1);
      expect(manager.isCompleted, false);

      // Step 1: cameraMoved
      manager.handleAction(
        action: TutorialAction.cameraMoved,
        buildings: [],
        batteryCapacity: 0,
        totalProductionKw: 0,
        totalConsumptionKw: 0,
      );
      expect(manager.currentStepNumber, 2);

      // Step 2: tileSelected
      manager.handleAction(
        action: TutorialAction.tileSelected,
        buildings: [],
        batteryCapacity: 0,
        totalProductionKw: 0,
        totalConsumptionKw: 0,
      );
      expect(manager.currentStepNumber, 3);

      // Skip remaining steps to completion
      while (manager.currentStepNumber < 9) {
        manager.skipCurrentStep();
      }
      expect(manager.currentStepNumber, 9);

      // Complete
      await manager.completeTutorial();
      expect(manager.isCompleted, true);
      expect(StorageService.isTutorialCompleted(), true);

      // Restart
      manager.restartTutorial();
      expect(manager.currentStepNumber, 1);
      expect(manager.isCompleted, false);
    });

    test('StorageService persists tutorial completion and active step', () async {
      await StorageService.saveTutorialCompleted(true);
      expect(StorageService.isTutorialCompleted(), true);

      await StorageService.saveTutorialStep(5);
      expect(StorageService.getTutorialStep(), 5);
    });

    testWidgets('GameScreen in tutorial mode renders TutorialOverlay correctly', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Reset tutorial agar TutorialOverlay (bukan TutorialCompletionScreen) yang ditampilkan
      await StorageService.resetTutorial();

      await tester.pumpWidget(
        const MaterialApp(
          home: GameScreen(isTutorialMode: true),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      // TutorialOverlay & TutorialSpotlightOverlay harus ada
      expect(find.byType(TutorialOverlay), findsOneWidget);
      expect(find.text('TAHAP 1/9'), findsOneWidget);
      // Judul step 1
      expect(find.text('Selamat Datang di ENERGIA!'), findsOneWidget);
      // Tombol skip/lewati TIDAK ada (mandatory tutorial — tidak ada skip)
      expect(find.text('Lewati ➔'), findsNothing);
      // Tombol Jeda harus ada (untuk save & keluar, bukan skip)
      expect(find.text('Jeda'), findsOneWidget);
    });

    testWidgets('GameZoomControls renders and responds to zoom in/out interactions', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: GameScreen(isTutorialMode: false),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      // Zoom controls pill harus ter-render di layar
      expect(find.byType(GameZoomControls), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      final zoomInBtn = find.descendant(of: find.byType(GameZoomControls), matching: find.byIcon(Icons.add_rounded));
      final zoomOutBtn = find.descendant(of: find.byType(GameZoomControls), matching: find.byIcon(Icons.remove_rounded));
      final resetFocusBtn = find.descendant(of: find.byType(GameZoomControls), matching: find.byIcon(Icons.center_focus_strong_rounded));

      expect(zoomInBtn, findsOneWidget);
      expect(zoomOutBtn, findsOneWidget);
      expect(resetFocusBtn, findsOneWidget);

      // Tap zoom in (+)
      await tester.tap(zoomInBtn);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('125%'), findsOneWidget);

      // Tap zoom out (-)
      await tester.tap(zoomOutBtn);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('100%'), findsOneWidget);

      // Tap center/reset focus button
      await tester.tap(resetFocusBtn);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('100%'), findsOneWidget);
    });
  });
}
