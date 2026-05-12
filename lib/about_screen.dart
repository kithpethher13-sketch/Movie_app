import 'package:flutter/material.dart';
import 'package:movie_app/theme_provider.dart';
import 'package:provider/provider.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(title: const Text('About Us')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Hero ──────────────────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFE50914), Color(0xFFB20710)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 86,
                    height: 86,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.25),
                            blurRadius: 20,
                            offset: const Offset(0, 8))
                      ],
                    ),
                    child: const Icon(Icons.movie_filter_rounded,
                        size: 52, color: Color(0xFFE50914)),
                  ),
                  const SizedBox(height: 16),
                  const Text('CineScope',
                      style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontFamily: 'Georgia',
                          letterSpacing: 1.5)),
                  const SizedBox(height: 6),
                  const Text('Version 1.0.0',
                      style: TextStyle(color: Colors.white60, fontSize: 13)),
                  const SizedBox(height: 4),
                  const Text('Your ultimate movie companion',
                      style: TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── Theme Toggle Card ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.amber.withOpacity(0.15)
                              : Colors.indigo.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                          color: isDark ? Colors.amber : Colors.indigo,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('App Theme',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 15)),
                            Text(isDark ? 'Dark Mode is ON' : 'Light Mode is ON',
                                style: TextStyle(
                                    color: Colors.grey[500], fontSize: 12)),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: isDark,
                        activeColor: const Color(0xFFE50914),
                        onChanged: (_) => themeProvider.toggleTheme(),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ── Stats ─────────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _StatCard(value: '1M+', label: 'Movies', icon: Icons.movie),
                  const SizedBox(width: 10),
                  _StatCard(value: '4.8★', label: 'Rating', icon: Icons.star),
                  const SizedBox(width: 10),
                  _StatCard(value: '50K+', label: 'Users', icon: Icons.people),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── App Info ──────────────────────────────────────────────────────
            _InfoSection(
              title: 'App Info',
              tiles: [
                _InfoTile(icon: Icons.info_outline, label: 'Version', value: '1.0.0'),
                _InfoTile(icon: Icons.code, label: 'Built With', value: 'Flutter & Dart'),
                _InfoTile(icon: Icons.language, label: 'Data Source', value: 'TMDB API'),
                _InfoTile(icon: Icons.update, label: 'Last Updated', value: 'May 2026'),
              ],
            ),

            const SizedBox(height: 12),

            // ── Team ─────────────────────────────────────────────────────────
            _InfoSection(
              title: 'Our Team',
              tiles: [
                _InfoTile(icon: Icons.person, label: 'Lead Dev', value: 'CineScope Team'),
                _InfoTile(icon: Icons.design_services, label: 'Design', value: 'UI/UX Team'),
                _InfoTile(icon: Icons.support_agent, label: 'Support', value: 'help@cinescope.app'),
              ],
            ),

            const SizedBox(height: 12),

            // ── Legal ─────────────────────────────────────────────────────────
            _InfoSection(
              title: 'Legal',
              tiles: [
                _LinkTile(icon: Icons.privacy_tip_outlined, label: 'Privacy Policy'),
                _LinkTile(icon: Icons.description_outlined, label: 'Terms of Service'),
                _LinkTile(icon: Icons.mail_outline, label: 'Contact Us'),
              ],
            ),

            const SizedBox(height: 28),

            Text('© 2026 CineScope. All rights reserved.',
                style: TextStyle(fontSize: 12, color: Colors.grey[500])),
            const SizedBox(height: 8),
            Text('Powered by TMDB API',
                style: TextStyle(fontSize: 11, color: Colors.grey[400])),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value, label;
  final IconData icon;
  const _StatCard({required this.value, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFE50914).withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE50914).withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFFE50914), size: 20),
            const SizedBox(height: 6),
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFFE50914))),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
          ],
        ),
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final List<Widget> tiles;
  const _InfoSection({required this.title, required this.tiles});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(title,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[500],
                    letterSpacing: 0.5)),
          ),
          Card(
            child: Column(
              children: tiles
                  .asMap()
                  .entries
                  .map((e) => Column(children: [
                        e.value,
                        if (e.key < tiles.length - 1)
                          const Divider(height: 1, indent: 52),
                      ]))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFE50914), size: 20),
      title: Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
      trailing: Text(value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
    );
  }
}

class _LinkTile extends StatelessWidget {
  final IconData icon;
  final String label;
  const _LinkTile({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFE50914), size: 20),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
      onTap: () {}, // TODO: add navigation
    );
  }
}