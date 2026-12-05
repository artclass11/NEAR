import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/location/device_location_service.dart';
import '../../project/presentation/project_contact_page.dart';
import '../data/listing_repository.dart';
import '../domain/listing.dart';
import 'listing_detail_page.dart';

class DiscoveryPage extends ConsumerStatefulWidget {
  const DiscoveryPage({super.key});

  @override
  ConsumerState<DiscoveryPage> createState() => _DiscoveryPageState();
}

class _DiscoveryPageState extends ConsumerState<DiscoveryPage> {
  final _query = TextEditingController();
  List<Listing> _listings = const [];
  ListingType? _type;
  double? _lat;
  double? _lng;
  bool _loading = false;
  bool _locating = false;
  bool _searched = false;
  bool _backendMissing = false;
  String? _error;
  String? _locationNote;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_search());
    });
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    setState(() {
      _loading = true;
      _error = null;
      _backendMissing = false;
    });
    try {
      final result = await ref.read(listingRepositoryProvider).search(
            ListingSearchRequest(
              query: _query.text,
              type: _type,
              latitude: _lat,
              longitude: _lng,
            ),
          );
      if (!mounted) return;
      setState(() {
        _listings = result;
        _searched = true;
      });
    } on BackendNotConfiguredException {
      if (!mounted) return;
      setState(() {
        _listings = const [];
        _backendMissing = true;
        _searched = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error =
            'Could not load listings. Check your connection and try again.';
        _searched = true;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _useLocation() async {
    setState(() {
      _locating = true;
      _locationNote = null;
    });
    try {
      final position =
          await ref.read(deviceLocationServiceProvider).getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _lat = position.latitude;
        _lng = position.longitude;
        _locationNote = 'Showing listings within 10 km of you.';
      });
      await _search();
    } on LocationUnavailableException catch (error) {
      if (!mounted) return;
      setState(() {
        _lat = null;
        _lng = null;
        _locationNote = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _locationNote = 'Location unavailable. You can search all areas.';
      });
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _setType(ListingType? value) {
    setState(() => _type = value);
    unawaited(_search());
  }

  void _openProjectContact() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ProjectContactPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Row(
          children: [
            Icon(Icons.near_me_rounded, color: Color(0xFF365B4A)),
            SizedBox(width: 8),
            Text('NEAR',
                style:
                    TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.4)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Project enquiries',
            onPressed: _openProjectContact,
            icon: const Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _search,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
          children: [
            Text(
              'Your local world,\nin one place.',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.08,
                    letterSpacing: -1,
                  ),
            ),
            const SizedBox(height: 10),
            Text(
              'Discover products and services nearby. No account needed.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFF66716B),
                    height: 1.4,
                  ),
            ),
            const SizedBox(height: 22),
            OutlinedButton.icon(
              onPressed: _locating ? null : _useLocation,
              icon: _locating
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location_rounded, size: 18),
              label: Text(_locating
                  ? 'Finding your location…'
                  : _lat == null
                      ? 'Use my location'
                      : 'Searching near you'),
              style: OutlinedButton.styleFrom(
                alignment: Alignment.centerLeft,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              ),
            ),
            if (_locationNote != null) ...[
              const SizedBox(height: 7),
              Text(_locationNote!,
                  style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: _query,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Search products, services or area',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: IconButton(
                  tooltip: 'Search',
                  onPressed: _search,
                  icon: const Icon(Icons.arrow_forward_rounded),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: [
                _TypeChip(
                    label: 'All',
                    selected: _type == null,
                    onTap: () => _setType(null)),
                _TypeChip(
                    label: 'Products',
                    selected: _type == ListingType.product,
                    onTap: () => _setType(ListingType.product)),
                _TypeChip(
                    label: 'Services',
                    selected: _type == ListingType.service,
                    onTap: () => _setType(ListingType.service)),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              _lat == null ? 'Explore listings' : 'Near you',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            if (_loading && !_searched)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_backendMissing)
              const _MessagePanel(
                icon: Icons.cloud_off_outlined,
                title: 'Discovery is not connected yet',
                message:
                    'Configure the Supabase project URL and public anon key, then apply the database migration.',
              )
            else if (_error != null)
              _MessagePanel(
                icon: Icons.wifi_off_rounded,
                title: 'Could not load listings',
                message: _error!,
                action: _search,
              )
            else if (_listings.isEmpty)
              const _MessagePanel(
                icon: Icons.storefront_outlined,
                title: 'Nothing here yet',
                message:
                    'Try another search or explore all areas. Published local listings will appear here.',
              )
            else
              ..._listings.map(
                (listing) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ListingTile(
                    listing: listing,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ListingDetailPage(listing: listing),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 26),
            const Divider(height: 1),
            const SizedBox(height: 16),
            Text('Have a project enquiry?',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            Text('NEAR is available for project purchase or licensing.',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: const Color(0xFF66716B))),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _openProjectContact,
                icon: const Icon(Icons.open_in_new_rounded, size: 17),
                label: const Text('Contact the project owner'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onTap(),
      );
}

class _ListingTile extends StatelessWidget {
  const _ListingTile({required this.listing, required this.onTap});
  final Listing listing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final product = listing.type == ListingType.product;
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE8ECE7)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFEDF2EE),
          foregroundColor: const Color(0xFF365B4A),
          child: Icon(
              product ? Icons.inventory_2_outlined : Icons.handyman_outlined),
        ),
        title:
            Text(listing.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text('${listing.category} · ${listing.distanceLabel}'),
        ),
        trailing: listing.priceLabel == null
            ? const Icon(Icons.chevron_right_rounded)
            : Text(listing.priceLabel!,
                style: const TextStyle(fontWeight: FontWeight.w700)),
        onTap: onTap,
      ),
    );
  }
}

class _MessagePanel extends StatelessWidget {
  const _MessagePanel({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });
  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? action;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE8ECE7)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: const Color(0xFF365B4A)),
            const SizedBox(height: 11),
            Text(title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 6),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF66716B), height: 1.4)),
            if (action != null) ...[
              const SizedBox(height: 12),
              TextButton(onPressed: action, child: const Text('Try again')),
            ],
          ],
        ),
      );
}
