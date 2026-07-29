import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../../addresses/domain/entities/saved_address.dart';
import '../../../addresses/domain/repositories/addresses_repository.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../domain/entities/active_order.dart';
import '../../domain/entities/home_banner.dart';
import '../../domain/entities/home_data.dart';
import '../../domain/entities/pickup_location.dart';
import '../../domain/entities/quick_reorder_item.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_datasource.dart';

/// [HomeRepository] backed by Supabase.
///
/// The user's name and pickup location aren't re-derived from raw tables
/// here — they're sourced from the already-built [ProfileRepository] and
/// [AddressesRepository] (same cross-feature reuse pattern as
/// `CreateOrderCubit` depending on `GetDefaultAddress`), so this repository
/// only owns the reads that are genuinely Home's own: the active order,
/// quick-reorder candidates, and the promo banner.
class SupabaseHomeRepository with SupabaseFailureMapper implements HomeRepository {
  SupabaseHomeRepository(
    this._datasource,
    this._profileRepository,
    this._addressesRepository,
    this._client,
  );

  final HomeDatasource _datasource;
  final ProfileRepository _profileRepository;
  final AddressesRepository _addressesRepository;
  final SupabaseClient _client;

  /// The DB's 8-value lifecycle, in order — used only to compute a rough
  /// completion fraction for the active-order progress bar. `cancelled`
  /// is excluded (an active order is never cancelled — filtered out by the
  /// datasource's query) and isn't a point on this line anyway.
  static const _statusSequence = [
    'pending',
    'confirmed',
    'pickup_scheduled',
    'picked_up',
    'in_progress',
    'out_for_delivery',
    'delivered',
  ];

  @override
  Future<Either<Failure, HomeData>> getHomeData() {
    return guard(() async {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return const Left(UnexpectedFailure('You are not signed in.'));

      final profileResult = await _profileRepository.getProfile();
      final String userName;
      switch (profileResult) {
        case Left(value: final failure):
          return Left(failure);
        case Right(value: final profile):
          userName = profile.name;
      }

      final addressResult = await _addressesRepository.getDefaultAddress();
      final SavedAddress? defaultAddress;
      switch (addressResult) {
        case Left(value: final failure):
          return Left(failure);
        case Right(value: final address):
          defaultAddress = address;
      }

      final activeOrderRow = await _datasource.getActiveOrder(userId);
      final deliveredOrders = await _datasource.getRecentDeliveredOrders(userId);
      final iconKeys = deliveredOrders.isEmpty
          ? const <String, String>{}
          : await _datasource.getServiceIconKeys();
      final bannerRow = await _datasource.getActiveBanner();

      return Right(
        HomeData(
          userName: userName,
          pickupLocation: PickupLocation(label: defaultAddress?.label ?? 'Select a location'),
          activeOrder: activeOrderRow == null ? null : _toActiveOrder(activeOrderRow),
          quickReorderItems: [
            for (final order in deliveredOrders) _toQuickReorderItem(order, iconKeys),
          ],
          banner: bannerRow == null
              ? null
              : HomeBanner(
                  title: bannerRow['title'] as String,
                  subtitle: bannerRow['subtitle'] as String?,
                ),
        ),
      );
    });
  }

  ActiveOrder _toActiveOrder(Map<String, dynamic> row) {
    final status = row['status'] as String;
    final pickupDate = DateTime.parse(row['pickup_date'] as String);
    final pickupPeriod = row['pickup_period'] as String;

    return ActiveOrder(
      orderNumber: row['order_number'] as String,
      pickupTimeLabel: _pickupTimeLabel(pickupDate, pickupPeriod),
      status: OrderStatus.inProgress,
      progress: _progressFor(status),
    );
  }

  double _progressFor(String status) {
    final rank = _statusSequence.indexOf(status);
    return (rank == -1 ? 0 : rank) / (_statusSequence.length - 1);
  }

  String _pickupTimeLabel(DateTime pickupDate, String period) {
    final now = DateTime.now();
    final daysUntil = DateTime(
      pickupDate.year,
      pickupDate.month,
      pickupDate.day,
    ).difference(DateTime(now.year, now.month, now.day)).inDays;
    final dayLabel = switch (daysUntil) {
      0 => 'Today',
      1 => 'Tomorrow',
      _ =>
        '${pickupDate.month.toString().padLeft(2, '0')}/${pickupDate.day.toString().padLeft(2, '0')}',
    };
    final time = period == 'morning' ? '09:00 AM' : '02:00 PM';
    return 'Pickup $dayLabel $time';
  }

  QuickReorderItem _toQuickReorderItem(Map<String, dynamic> order, Map<String, String> iconKeys) {
    final items = ((order['order_items'] as List?) ?? const [])
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList();

    final serviceRow = items.firstWhere((row) => row['kind'] == 'service', orElse: () => const {});
    final bagRow = items.firstWhere((row) => row['kind'] == 'bag', orElse: () => const {});
    final specialItemRows = items.where((row) => row['kind'] == 'special_item').toList();

    final serviceSlug = serviceRow['catalog_slug'] as String? ?? '';
    final bagLabel = bagRow['label'] as String? ?? '';
    // The `create_order` RPC snapshots the bag line's label as
    // "{bag title} — {service title}" — split off the bag title for the
    // Quick Reorder subtitle, falling back to the full label if the
    // separator isn't present (unexpected shape, but still renders safely).
    final bagTitle = bagLabel.contains(' — ') ? bagLabel.split(' — ').first : bagLabel;

    final specialItemQuantities = {
      for (final row in specialItemRows) row['catalog_slug'] as String: row['quantity'] as int,
    };
    final specialItemSummary = [
      for (final row in specialItemRows) '${row['quantity']}x ${row['label']}',
    ];

    final subtitle = specialItemSummary.isEmpty
        ? bagTitle
        : '$bagTitle & ${specialItemSummary.join(' & ')}';

    final price = items
        .where((row) => row['kind'] != 'service')
        .fold<double>(0, (sum, row) => sum + (row['line_total'] as num).toDouble());

    return QuickReorderItem(
      id: order['id'] as String,
      iconType: _iconTypeFor(iconKeys[serviceSlug]),
      title: serviceRow['label'] as String? ?? bagTitle,
      subtitle: subtitle,
      price: price,
      serviceId: serviceSlug,
      bagId: bagRow['catalog_slug'] as String? ?? '',
      specialItemQuantities: specialItemQuantities,
    );
  }

  /// Home's own, smaller icon set (no dry-clean/special-care illustrations
  /// on the Quick Reorder card) — anything outside wash-and-iron/iron-only
  /// falls back to the generic laundry-machine icon.
  ServiceIconType _iconTypeFor(String? iconKey) => switch (iconKey) {
    'iron_only' => ServiceIconType.ironOnly,
    'wash_and_iron' => ServiceIconType.washAndIron,
    _ => ServiceIconType.laundryMachine,
  };
}
