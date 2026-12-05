import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/listing.dart';

class ListingDetailPage extends StatelessWidget {
  const ListingDetailPage({required this.listing, super.key});
  final Listing listing;

  Future<void> _contactSeller(BuildContext context) async {
    final phone = listing.contactPhone;
    final parsed =
        listing.contactUrl == null ? null : Uri.tryParse(listing.contactUrl!);
    final safeUrl =
        parsed != null && (parsed.scheme == 'https' || parsed.scheme == 'http')
            ? parsed
            : null;
    final uri = phone != null ? Uri(scheme: 'tel', path: phone) : safeUrl;

    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No contact method is available yet.')),
      );
      return;
    }
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the contact method.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = listing.type == ListingType.product;
    return Scaffold(
      appBar: AppBar(title: const Text('Listing details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 170,
            decoration: BoxDecoration(
              color: const Color(0xFFEDF2EE),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Icon(
              product ? Icons.inventory_2_outlined : Icons.handyman_outlined,
              size: 64,
              color: const Color(0xFF365B4A),
            ),
          ),
          const SizedBox(height: 22),
          Text(listing.type.label.toUpperCase(),
              style: const TextStyle(
                color: Color(0xFF365B4A),
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              )),
          const SizedBox(height: 7),
          Text(listing.title,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  )),
          if (listing.priceLabel != null) ...[
            const SizedBox(height: 8),
            Text(listing.priceLabel!,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: const Color(0xFF365B4A),
                      fontWeight: FontWeight.w700,
                    )),
          ],
          const SizedBox(height: 18),
          Text(
            listing.description.isEmpty
                ? 'The seller has not added a description.'
                : listing.description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 24),
          _DetailRow(icon: Icons.category_outlined, label: listing.category),
          _DetailRow(icon: Icons.store_outlined, label: listing.sellerName),
          _DetailRow(icon: Icons.place_outlined, label: listing.locality),
          _DetailRow(
              icon: Icons.near_me_outlined, label: listing.distanceLabel),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: () => _contactSeller(context),
            icon: const Icon(Icons.call_outlined),
            label: const Text('Contact seller'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'NEAR does not process payments. Confirm product details and seller information directly before purchase.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF66716B),
                ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 13),
        child: Row(
          children: [
            Icon(icon, size: 19, color: const Color(0xFF66716B)),
            const SizedBox(width: 10),
            Expanded(child: Text(label)),
          ],
        ),
      );
}
