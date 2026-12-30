import 'package:material_ui/material_ui.dart';

import '../models/student_profile.dart';
import '../widgets/contact_tile.dart';
import '../widgets/info_chip.dart';
import '../widgets/profile_header.dart';

class ProfileScreen extends StatelessWidget {
  final StudentProfile profile;
  final ValueChanged<bool> onThemeChanged;

  const ProfileScreen({
    super.key,
    required this.profile,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Digital ID'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
            onPressed: () => onThemeChanged(!isDark),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfileHeader(profile: profile),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      InfoChip(
                        icon: Icons.school_outlined,
                        label: 'Department',
                        value: profile.department,
                      ),
                      InfoChip(
                        icon: Icons.layers_outlined,
                        label: 'Level',
                        value: profile.level,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('About', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(profile.bio),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Contact', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: [
                        ContactTile(
                          icon: Icons.email_outlined,
                          label: 'Email',
                          value: profile.email,
                        ),
                        const Divider(height: 1),
                        ContactTile(
                          icon: Icons.phone_outlined,
                          label: 'Phone',
                          value: profile.phone,
                        ),
                        const Divider(height: 1),
                        ContactTile(
                          icon: Icons.code,
                          label: 'GitHub',
                          value: profile.github,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
