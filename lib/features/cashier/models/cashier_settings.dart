import 'package:flutter/material.dart';

enum CashierThemeOption { light, dark }

enum CashierLocaleOption { id, en }

enum CashierMenuView { grid, list }

enum CashierMenuSize { small, medium, large }

class CashierSettings {
  final CashierThemeOption theme;
  final CashierLocaleOption locale;
  final CashierMenuView menuView;
  final CashierMenuSize menuSize;
  final int menuColumns;

  const CashierSettings({
    required this.theme,
    required this.locale,
    required this.menuView,
    required this.menuSize,
    required this.menuColumns,
  });

  factory CashierSettings.defaults() => const CashierSettings(
        theme: CashierThemeOption.light,
        locale: CashierLocaleOption.id,
        menuView: CashierMenuView.grid,
        menuSize: CashierMenuSize.medium,
        menuColumns: 3,
      );

  CashierSettings copyWith({
    CashierThemeOption? theme,
    CashierLocaleOption? locale,
    CashierMenuView? menuView,
    CashierMenuSize? menuSize,
    int? menuColumns,
  }) {
    return CashierSettings(
      theme: theme ?? this.theme,
      locale: locale ?? this.locale,
      menuView: menuView ?? this.menuView,
      menuSize: menuSize ?? this.menuSize,
      menuColumns: menuColumns ?? this.menuColumns,
    );
  }

  /// Rasio tinggi/lebar kartu menu pada tampilan Grid.
  double get gridAspectRatio => switch (menuSize) {
        CashierMenuSize.small => 1.05,
        CashierMenuSize.medium => 0.82,
        CashierMenuSize.large => 0.66,
      };

  /// Tinggi tile menu pada tampilan List.
  double get listTileHeight => switch (menuSize) {
        CashierMenuSize.small => 64,
        CashierMenuSize.medium => 78,
        CashierMenuSize.large => 92,
      };

  Locale get flutterLocale =>
      locale == CashierLocaleOption.en ? const Locale('en') : const Locale('id');

  Map<String, dynamic> toJson() => {
        'theme': theme.name,
        'locale': locale.name,
        'menuView': menuView.name,
        'menuSize': menuSize.name,
        'menuColumns': menuColumns,
      };

  factory CashierSettings.fromJson(Map<String, dynamic> json) {
    final defaults = CashierSettings.defaults();
    CashierThemeOption themeOf(String name) => CashierThemeOption.values
        .firstWhere((e) => e.name == name, orElse: () => defaults.theme);
    CashierLocaleOption localeOf(String name) => CashierLocaleOption.values
        .firstWhere((e) => e.name == name, orElse: () => defaults.locale);
    CashierMenuView viewOf(String name) => CashierMenuView.values
        .firstWhere((e) => e.name == name, orElse: () => defaults.menuView);
    CashierMenuSize sizeOf(String name) => CashierMenuSize.values
        .firstWhere((e) => e.name == name, orElse: () => defaults.menuSize);

    final columns = json['menuColumns'] as int? ?? defaults.menuColumns;
    return CashierSettings(
      theme: themeOf(json['theme'] as String? ?? ''),
      locale: localeOf(json['locale'] as String? ?? ''),
      menuView: viewOf(json['menuView'] as String? ?? ''),
      menuSize: sizeOf(json['menuSize'] as String? ?? ''),
      menuColumns: columns >= 2 && columns <= 4 ? columns : defaults.menuColumns,
    );
  }
}
