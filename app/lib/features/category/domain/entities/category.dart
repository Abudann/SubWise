import 'package:equatable/equatable.dart';

/// Pure domain entity representing a subscription category.
class Category extends Equatable {
  const Category({
    required this.name,
    required this.iconName,
    required this.colorHex,
    this.id,
    this.customIconPath,
    this.isDefault = true,
  });

  final int? id;
  final String name;
  final String iconName;
  final String colorHex;
  final String? customIconPath;
  final bool isDefault;

  /// Returns a modified copy of this [Category].
  Category copyWith({
    int? id,
    String? name,
    String? iconName,
    String? colorHex,
    String? customIconPath,
    bool clearCustomIconPath = false,
    bool? isDefault,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      customIconPath:
          clearCustomIconPath ? null : (customIconPath ?? this.customIconPath),
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        iconName,
        colorHex,
        customIconPath,
        isDefault,
      ];
}
