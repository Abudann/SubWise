import 'dart:ffi';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/open.dart';
import 'package:subwise/core/database/app_database.dart';
import 'package:subwise/core/errors/failures.dart';
import 'package:subwise/features/category/data/repositories/category_repository_impl.dart';
import 'package:subwise/features/category/domain/entities/category.dart';

void main() {
  setUpAll(() {
    open.overrideFor(
      OperatingSystem.linux,
      () => DynamicLibrary.open('libsqlite3.so.0'),
    );
  });

  late AppDatabase db;
  late CategoryRepositoryImpl repository;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = CategoryRepositoryImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('getAll returns 8 seeded categories in order', () async {
    final result = await repository.getAll();
    expect(result.isRight(), isTrue);

    final categories = result.getOrElse((_) => []);
    expect(categories.length, 8);
    expect(categories[0].name, 'Streaming');
    expect(categories[1].name, 'Produktivitas');
    expect(categories[2].name, 'Rumah Tangga');
    expect(categories[3].name, 'Kesehatan');
    expect(categories[4].name, 'Gaming');
    expect(categories[5].name, 'Pendidikan');
    expect(categories[6].name, 'Cloud & Hosting');
    expect(categories[7].name, 'Lainnya');
  });

  test('watchAll emits seeded categories', () async {
    final stream = repository.watchAll();
    final firstList = await stream.first;
    expect(firstList.length, 8);
    expect(firstList.first.name, 'Streaming');
  });

  test('adds custom category with uploaded customIconPath', () async {
    const custom = Category(
      name: 'Gym & Kebugaran',
      iconName: 'more_horiz',
      colorHex: '#3B6E5C',
      customIconPath: '/tmp/category_icons/gym.png',
      isDefault: false,
    );

    final addResult = await repository.add(custom);
    expect(addResult.isRight(), isTrue);

    final all = (await repository.getAll()).getOrElse((_) => []);
    final saved = all.firstWhere((c) => c.name == 'Gym & Kebugaran');
    expect(saved.isDefault, isFalse);
    expect(saved.customIconPath, '/tmp/category_icons/gym.png');
    expect(saved.colorHex, '#3B6E5C');
  });

  test('adds custom category without uploaded icon using Lainnya icon default',
      () async {
    const custom = Category(
      name: 'Donasi Rutin',
      iconName: '',
      colorHex: '#525C6E',
      isDefault: false,
    );

    final addResult = await repository.add(custom);
    expect(addResult.isRight(), isTrue);

    final all = (await repository.getAll()).getOrElse((_) => []);
    final saved = all.firstWhere((c) => c.name == 'Donasi Rutin');
    expect(saved.customIconPath, isNull);
    expect(saved.iconName, 'more_horiz');
    expect(saved.isDefault, isFalse);
  });

  test('rejects duplicate category name case-insensitively', () async {
    const duplicate = Category(
      name: '  streaming ',
      iconName: 'more_horiz',
      colorHex: '#525C6E',
      isDefault: false,
    );

    final result = await repository.add(duplicate);
    expect(result.isLeft(), isTrue);
    result.fold(
      (failure) => expect(failure, isA<ValidationFailure>()),
      (_) => fail('Should reject duplicate category name'),
    );
  });

  test('updates custom category name, color, and icon', () async {
    final id = (await repository.add(
      const Category(
        name: 'Hobi Kopi',
        iconName: 'more_horiz',
        colorHex: '#525C6E',
        isDefault: false,
      ),
    ))
        .getOrElse((_) => -1);

    final updated = Category(
      id: id,
      name: 'Kopi Spesialti',
      iconName: 'more_horiz',
      colorHex: '#9A7440',
      customIconPath: '/tmp/category_icons/coffee.png',
      isDefault: false,
    );

    final res = await repository.update(updated);
    expect(res.isRight(), isTrue);

    final all = (await repository.getAll()).getOrElse((_) => []);
    final fetched = all.firstWhere((c) => c.id == id);
    expect(fetched.name, 'Kopi Spesialti');
    expect(fetched.colorHex, '#9A7440');
    expect(fetched.customIconPath, '/tmp/category_icons/coffee.png');
  });

  test('deletes custom category but blocks deleting default category',
      () async {
    final customId = (await repository.add(
      const Category(
        name: 'Sementara',
        iconName: 'more_horiz',
        colorHex: '#525C6E',
        isDefault: false,
      ),
    ))
        .getOrElse((_) => -1);

    final deleteCustomRes = await repository.delete(customId);
    expect(deleteCustomRes.isRight(), isTrue);

    final all = (await repository.getAll()).getOrElse((_) => []);
    expect(all.any((c) => c.id == customId), isFalse);

    final defaultCat = all.first;
    final deleteDefaultRes = await repository.delete(defaultCat.id!);
    expect(deleteDefaultRes.isLeft(), isTrue);
    deleteDefaultRes.fold(
      (failure) => expect(failure, isA<ValidationFailure>()),
      (_) => fail('Should block deleting default categories'),
    );
  });
}
