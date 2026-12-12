import 'package:drift/drift.dart';

/// Categories table for grouping recurring subscriptions.
@DataClassName('CategoryEntry')
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 50).unique()();
  TextColumn get iconName => text().withDefault(const Constant('more_horiz'))();
  TextColumn get colorHex => text().withDefault(const Constant('#525C6E'))();
  TextColumn get customIconPath => text().nullable()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}

/// Core subscriptions and recurring bills table.
@DataClassName('SubscriptionEntry')
@TableIndex(
  name: 'idx_subscriptions_next_billing',
  columns: {#nextBillingDate},
)
@TableIndex(
  name: 'idx_subscriptions_category',
  columns: {#categoryId},
)
@TableIndex(
  name: 'idx_subscriptions_active',
  columns: {#isActive},
)
class Subscriptions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get brandKey => text().nullable()();
  RealColumn get amount => real()();
  TextColumn get currencyCode =>
      text().withLength(min: 3, max: 3).withDefault(const Constant('IDR'))();
  TextColumn get billingCycle => text()();
  IntColumn get billingAnchor => integer()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get nextBillingDate => dateTime()();
  IntColumn get categoryId => integer()
      .nullable()
      .references(Categories, #id, onDelete: KeyAction.setNull)();
  BoolColumn get notifyEnabled =>
      boolean().withDefault(const Constant(true))();
  IntColumn get notifyDaysBefore =>
      integer().withDefault(const Constant(3))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();
}

/// Cached exchange rates fetched from Frankfurter v2 API.
@DataClassName('ExchangeRateEntry')
class ExchangeRates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get baseCurrency => text().withLength(min: 3, max: 3)();
  TextColumn get targetCurrency => text().withLength(min: 3, max: 3)();
  RealColumn get rate => real()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {baseCurrency, targetCurrency},
      ];
}

/// Scheduled and dispatched notification logs to avoid duplicates.
@DataClassName('NotificationLogEntry')
class NotificationLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get subscriptionId => integer().references(
        Subscriptions,
        #id,
        onDelete: KeyAction.cascade,
      )();
  DateTimeColumn get scheduledDate => dateTime()();
  DateTimeColumn get sentAt => dateTime().nullable()();
  BoolColumn get wasSent => boolean().withDefault(const Constant(false))();
}
