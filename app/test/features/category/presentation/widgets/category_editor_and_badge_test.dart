import 'dart:ffi' show DynamicLibrary;
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/open.dart';
import 'package:subwise/core/database/app_database.dart';
import 'package:subwise/core/database/database_provider.dart';
import 'package:subwise/core/theme/app_theme.dart';
import 'package:subwise/features/category/data/services/category_icon_storage_service.dart';
import 'package:subwise/features/category/presentation/providers/category_providers.dart';
import 'package:subwise/features/category/presentation/widgets/category_editor_sheet.dart';
import 'package:subwise/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:subwise/features/subscription/presentation/screens/subscription_form_screen.dart';
import 'package:subwise/features/subscription/presentation/widgets/squircle_badge.dart';

const List<int> _kValid1x1Png = <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
  0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
  0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
];

class _FakeCategoryIconStorageService implements CategoryIconStorageService {
  _FakeCategoryIconStorageService({this.mockedPickPath});

  final String? mockedPickPath;
  final List<String> deletedPaths = <String>[];

  @override
  Future<String?> pickAndSaveCategoryIcon() async => mockedPickPath;

  @override
  Future<void> deleteIconFile(String? path) async {
    if (path != null) {
      deletedPaths.add(path);
    }
  }
}

void main() {
  setUpAll(() async {
    if (Platform.isLinux) {
      open.overrideFor(
        OperatingSystem.linux,
        () => DynamicLibrary.open('libsqlite3.so.0'),
      );
    }
    await initializeDateFormatting('en_US');
    await initializeDateFormatting('id_ID');
  });

  group('SquircleBadge icon fallback & uploaded image', () {
    testWidgets(
      'renders Lainnya fallback icon (LucideIcons.layoutGrid) when '
      'customIconPath is null or file does not exist',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(
              body: Column(
                children: <Widget>[
                  SquircleBadge(
                    categoryIcon: 'more_horiz',
                    categoryColor: '#525C6E',
                  ),
                  SquircleBadge(
                    categoryIcon: 'more_horiz',
                    categoryColor: '#525C6E',
                    customIconPath: '/nonexistent/category_icons/missing.png',
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.byIcon(LucideIcons.layoutGrid), findsNWidgets(2));
        expect(find.byType(Image), findsNothing);
      },
    );

    testWidgets(
      'renders Image.file when customIconPath points to an existing local '
      'image',
      (WidgetTester tester) async {
        final tempDir = Directory.systemTemp.createTempSync('subwise_badge_');
        addTearDown(() {
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
        });

        final iconFile = File(p.join(tempDir.path, 'custom.png'))
          ..writeAsBytesSync(_kValid1x1Png, flush: true);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: Scaffold(
              body: SquircleBadge(
                categoryIcon: 'more_horiz',
                categoryColor: '#3D5A80',
                customIconPath: iconFile.path,
              ),
            ),
          ),
        );

        expect(find.byType(Image), findsOneWidget);
        expect(find.byIcon(LucideIcons.layoutGrid), findsNothing);
      },
    );
  });

  group('CategoryEditorSheet', () {
    testWidgets(
      'saving a new category without uploading an icon defaults to Lainnya '
      'icon (more_horiz) and null customIconPath',
      (WidgetTester tester) async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(() async => tester.runAsync(db.close));

        int? savedId;
        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              appDatabaseProvider.overrideWithValue(db),
              categoryIconStorageServiceProvider.overrideWithValue(
                _FakeCategoryIconStorageService(),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: Builder(
                builder: (BuildContext context) {
                  return Scaffold(
                    body: Center(
                      child: ElevatedButton(
                        onPressed: () async {
                          savedId = await CategoryEditorSheet.show(context);
                        },
                        child: const Text('Buka Sheet'),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Buka Sheet'));
        await tester.pumpAndSettle();

        // Preview defaults to Other fallback icon
        expect(find.byIcon(LucideIcons.layoutGrid), findsOneWidget);
        expect(
          find.textContaining('default Other icon'),
          findsOneWidget,
        );

        await tester.enterText(
          find.byType(TextFormField),
          'Olahraga Padel',
        );
        await tester.tap(find.text('Save Category'));
        await tester.pumpAndSettle();

        expect(savedId, isNotNull);
        final rows = await tester.runAsync(
          () => db.select(db.categories).get(),
        );
        final created = rows!.firstWhere((c) => c.id == savedId);
        expect(created.name, 'Olahraga Padel');
        expect(created.iconName, 'more_horiz');
        expect(created.customIconPath, isNull);
        expect(created.isDefault, isFalse);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(Duration.zero);
      },
    );

    testWidgets(
      'uploading an icon image updates preview and persists customIconPath',
      (WidgetTester tester) async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(() async => tester.runAsync(db.close));

        final tempDir =
            Directory.systemTemp.createTempSync('subwise_cat_icon_');
        addTearDown(() {
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
        });
        final iconsDir = Directory(p.join(tempDir.path, 'category_icons'))
          ..createSync(recursive: true);
        final uploadedFile = File(p.join(iconsDir.path, 'cat_test.png'))
          ..writeAsBytesSync(_kValid1x1Png, flush: true);

        int? savedId;
        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              appDatabaseProvider.overrideWithValue(db),
              categoryIconStorageServiceProvider.overrideWithValue(
                _FakeCategoryIconStorageService(
                  mockedPickPath: uploadedFile.path,
                ),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: Builder(
                builder: (BuildContext context) {
                  return Scaffold(
                    body: Center(
                      child: ElevatedButton(
                        onPressed: () async {
                          savedId = await CategoryEditorSheet.show(context);
                        },
                        child: const Text('Buka Sheet'),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Buka Sheet'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Upload Icon'));
        await tester.pumpAndSettle();

        expect(find.byType(Image), findsOneWidget);
        expect(find.text('Change Icon'), findsOneWidget);
        expect(find.text('Remove Icon'), findsOneWidget);

        await tester.enterText(
          find.byType(TextFormField),
          'Koleksi Vinyl',
        );
        await tester.tap(find.text('Save Category'));
        await tester.pumpAndSettle();

        expect(savedId, isNotNull);
        final rows = await tester.runAsync(
          () => db.select(db.categories).get(),
        );
        final created = rows!.firstWhere((c) => c.id == savedId);
        expect(created.name, 'Koleksi Vinyl');
        expect(created.customIconPath, uploadedFile.path);
        expect(created.isDefault, isFalse);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(Duration.zero);
      },
    );
  });

  group('SubscriptionFormScreen Kategori Baru scaling', () {
    testWidgets(
      'Kategori Baru trigger renders cleanly with zero overflow at 360x800 '
      '1.3x text scaling',
      (WidgetTester tester) async {
        tester.view
          ..physicalSize = const Size(360, 800)
          ..devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view
            ..resetPhysicalSize()
            ..resetDevicePixelRatio();
        });

        final overflows = <FlutterErrorDetails>[];
        final prevOnError = FlutterError.onError;
        FlutterError.onError = (FlutterErrorDetails details) {
          if (details.toString().contains('overflowed') ||
              details.toString().contains('RenderFlex')) {
            overflows.add(details);
          } else {
            prevOnError?.call(details);
          }
        };
        addTearDown(() => FlutterError.onError = prevOnError);

        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(() async => tester.runAsync(db.close));

        SharedPreferences.setMockInitialValues(<String, Object>{});
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              appDatabaseProvider.overrideWithValue(db),
              sharedPreferencesProvider.overrideWithValue(prefs),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              builder: (BuildContext context, Widget? child) {
                final media = MediaQuery.of(context);
                return MediaQuery(
                  data: media.copyWith(
                    textScaler: const TextScaler.linear(1.3),
                  ),
                  child: child ?? const SizedBox.shrink(),
                );
              },
              home: const SubscriptionFormScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final newCategoryBtn = find.text('New Category');
        await tester.scrollUntilVisible(
          newCategoryBtn,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        expect(newCategoryBtn, findsOneWidget);
        expect(overflows, isEmpty);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(Duration.zero);
      },
    );
  });
}
