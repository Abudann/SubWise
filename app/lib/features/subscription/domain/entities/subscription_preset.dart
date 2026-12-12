import 'package:equatable/equatable.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';

/// Predefined service preset for rapid quick-add (US-16).
class SubscriptionPreset extends Equatable {
  const SubscriptionPreset({
    required this.name,
    required this.brandKey,
    required this.monogram,
    required this.categoryName,
    required this.defaultPrice,
    this.currencyCode = 'IDR',
    this.billingCycle = BillingCycle.monthly,
  });

  final String name;
  final String brandKey;
  final String monogram;
  final String categoryName;
  final double defaultPrice;
  final String currencyCode;
  final BillingCycle billingCycle;

  /// Alias for [defaultPrice].
  double get defaultAmount => defaultPrice;

  /// Curated Indonesian & international presets.
  static const List<SubscriptionPreset> popular = [
    SubscriptionPreset(
      name: 'Netflix',
      brandKey: 'netflix',
      monogram: 'NF',
      categoryName: 'Streaming',
      defaultPrice: 186000,
    ),
    SubscriptionPreset(
      name: 'Spotify',
      brandKey: 'spotify',
      monogram: 'SP',
      categoryName: 'Streaming',
      defaultPrice: 54990,
    ),
    SubscriptionPreset(
      name: 'YouTube Premium',
      brandKey: 'youtube',
      monogram: 'YT',
      categoryName: 'Streaming',
      defaultPrice: 59000,
    ),
    SubscriptionPreset(
      name: 'IndiHome',
      brandKey: 'indihome',
      monogram: 'IH',
      categoryName: 'Rumah Tangga',
      defaultPrice: 350000,
    ),
    SubscriptionPreset(
      name: 'PLN',
      brandKey: 'pln',
      monogram: 'PL',
      categoryName: 'Rumah Tangga',
      defaultPrice: 200000,
    ),
    SubscriptionPreset(
      name: 'BPJS Kesehatan',
      brandKey: 'bpjs',
      monogram: 'BP',
      categoryName: 'Kesehatan',
      defaultPrice: 150000,
    ),
    SubscriptionPreset(
      name: 'GitHub Pro',
      brandKey: 'github',
      monogram: 'GH',
      categoryName: 'Produktivitas',
      currencyCode: 'USD',
      defaultPrice: 4,
    ),
    SubscriptionPreset(
      name: 'ChatGPT Plus',
      brandKey: 'chatgpt',
      monogram: 'AI',
      categoryName: 'Produktivitas',
      currencyCode: 'USD',
      defaultPrice: 20,
    ),
    SubscriptionPreset(
      name: 'Figma Professional',
      brandKey: 'figma',
      monogram: 'FG',
      categoryName: 'Produktivitas',
      currencyCode: 'USD',
      defaultPrice: 15,
    ),
  ];

  @override
  List<Object?> get props => [
        name,
        brandKey,
        monogram,
        categoryName,
        defaultPrice,
        currencyCode,
        billingCycle,
      ];
}
