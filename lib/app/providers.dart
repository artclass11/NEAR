import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/app_config.dart';
import '../core/location/device_location_service.dart';
import '../features/discovery/data/listing_repository.dart';

final deviceLocationServiceProvider = Provider<DeviceLocationService>(
  (ref) => DeviceLocationService(),
);

final listingRepositoryProvider = Provider<ListingRepository>((ref) {
  if (!AppConfig.isBackendConfigured) {
    return const UnconfiguredListingRepository();
  }
  return SupabaseListingRepository(Supabase.instance.client);
});
