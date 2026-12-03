import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class ProjectContactPage extends StatelessWidget {
  const ProjectContactPage({super.key});

  static final _instagramUri =
      Uri.parse('https://www.instagram.com/amormagics/');

  Future<void> _openInstagram(BuildContext context) async {
    final opened = await launchUrl(
      _instagramUri,
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Instagram.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Project enquiries')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.handshake_outlined,
                  size: 48, color: Color(0xFF365B4A)),
              const SizedBox(height: 20),
              Text('Interested in NEAR?',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      )),
              const SizedBox(height: 10),
              Text(
                'For project purchase, licensing, or partnership enquiries, contact the project owner on Instagram.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      height: 1.5,
                      color: const Color(0xFF66716B),
                    ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _openInstagram(context),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('@amormagics · Instagram'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
              const Spacer(),
              const Text('NEAR · Local discovery without login',
                  style: TextStyle(color: Color(0xFF66716B))),
            ],
          ),
        ),
      );
}
