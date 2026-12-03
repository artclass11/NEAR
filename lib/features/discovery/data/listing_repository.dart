import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/listing.dart';

class ListingSearchRequest {
  const ListingSearchRequest({
    this.query = '',
    this.type,
    this.latitude,
    this.longitude,
    this.radiusMeters = 10000,
    this.limit = 50,
  }) : assert((latitude == null) == (longitude == null));

  final String query;
  final ListingType? type;
  final double? latitude;
  final double? longitude;
  final int radiusMeters;
  final int limit;
}

abstract interface class ListingRepository {
  Future<List<Listing>> search(ListingSearchRequest request);
}

class BackendNotConfiguredException implements Exception {
  const BackendNotConfiguredException();
}

class SupabaseListingRepository implements ListingRepository {
  const SupabaseListingRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Listing>> search(ListingSearchRequest request) async {
    final response = await _client.rpc(
      'search_listings',
      params: {
        'p_lat': request.latitude,
        'p_lng': request.longitude,
        'p_radius_meters': request.radiusMeters,
        'p_search_text':
            request.query.trim().isEmpty ? null : request.query.trim(),
        'p_listing_type': request.type?.name,
        'p_limit': request.limit,
      },
    );

    if (response is! List) {
      throw const FormatException('Unexpected search response.');
    }

    return response
        .whereType<Map<String, dynamic>>()
        .map(Listing.fromMap)
        .toList(growable: false);
  }
}

class UnconfiguredListingRepository implements ListingRepository {
  const UnconfiguredListingRepository();

  @override
  Future<List<Listing>> search(ListingSearchRequest request) {
    throw const BackendNotConfiguredException();
  }
}
