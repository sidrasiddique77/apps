import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:focusflow/features/statistics/presentation/providers/stats_provider.dart';
import 'package:focusflow/core/services/storage_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  bool _isEditingName = false;

  final List<Map<String, dynamic>> _avatars = const [
    {'icon': Icons.menu_book, 'color': Color(0xFF8B5CF6), 'name': 'Scholar'},
    {'icon': Icons.psychology, 'color': Color(0xFF10B981), 'name': 'Brain'},
    {'icon': Icons.rocket_launch, 'color': Color(0xFFF59E0B), 'name': 'Rocket'},
    {'icon': Icons.laptop_chromebook, 'color': Color(0xFF3B82F6), 'name': 'Coder'},
    {'icon': Icons.coffee, 'color': Color(0xFFEC4899), 'name': 'Cafe'},
    {'icon': Icons.star, 'color': Color(0xFFEF4444), 'name': 'Star'},
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    // Providers
    final storage = Provider.of<StorageService>(context);
    final stats = Provider.of<StatsProvider>(context);

    // Initial setup for name controller
    if (!_isEditingName) {
      _nameController.text = storage.profileName;
    }

    final int avatarIndex = storage.profileAvatarIndex.clamp(0, _avatars.length - 1);
    final activeAvatar = _avatars[avatarIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Profile'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 15),

              // 1. Avatar Display with dynamic glow
              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: (activeAvatar['color'] as Color).withOpacity(0.15),
                        border: Border.all(color: activeAvatar['color'] as Color, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: (activeAvatar['color'] as Color).withOpacity(0.2),
                            blurRadius: 20,
                            spreadRadius: 2,
                          )
                        ],
                      ),
                      child: Icon(
                        activeAvatar['icon'] as IconData,
                        size: 55,
                        color: activeAvatar['color'] as Color,
                      ),
                    ),
                    // Edit avatar button
                    GestureDetector(
                      onTap: () => _showAvatarPicker(context, storage),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: theme.scaffoldBackgroundColor, width: 2),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 2. Name Display and Editor
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_isEditingName)
                      SizedBox(
                        width: 200,
                        child: TextField(
                          controller: _nameController,
                          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                          maxLength: 15,
                          decoration: const InputDecoration(
                            counterText: '',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 6),
                          ),
                          onSubmitted: (value) {
                            if (value.trim().isNotEmpty) {
                              storage.profileName = value.trim();
                              setState(() {
                                _isEditingName = false;
                              });
                            }
                          },
                        ),
                      )
                    else
                      Text(
                        storage.profileName,
                        style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: Icon(_isEditingName ? Icons.check : Icons.edit, size: 20),
                      color: theme.colorScheme.primary,
                      onPressed: () {
                        if (_isEditingName) {
                          if (_nameController.text.trim().isNotEmpty) {
                            storage.profileName = _nameController.text.trim();
                          }
                          setState(() {
                            _isEditingName = false;
                          });
                        } else {
                          setState(() {
                            _isEditingName = true;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              // 3. Lifetime stats row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildProfileStatCard(
                    context,
                    title: 'Current Streak',
                    value: '${stats.streakCount} Days',
                    icon: Icons.local_fire_department,
                    color: Colors.orange,
                  ),
                  _buildProfileStatCard(
                    context,
                    title: 'Join Date',
                    value: storage.joinDate,
                    icon: Icons.calendar_today,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // 4. Statistics Breakdown List
              Card(
                elevation: 0,
                color: isDark ? const Color(0xFF17132B) : const Color(0xFFEDF2F7),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.av_timer, color: Colors.blue),
                        title: const Text('Total Focused Hours'),
                        trailing: Text(
                          stats.totalFocusHoursFormatted,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const Divider(indent: 16, endIndent: 16, height: 1),
                      ListTile(
                        leading: const Icon(Icons.check_circle_outline, color: Colors.green),
                        title: const Text('Total Sessions Completed'),
                        trailing: Text(
                          '${stats.totalSessionsCount} sessions',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: MediaQuery.of(context).size.width * 0.4,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF17132B) : const Color(0xFFEDF2F7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 10),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showAvatarPicker(BuildContext context, StorageService storage) {
    final theme = Theme.of(context);
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      backgroundColor: theme.brightness == Brightness.dark ? const Color(0xFF17132B) : Colors.white,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose Your Avatar',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _avatars.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.0,
                ),
                itemBuilder: (context, index) {
                  final avatar = _avatars[index];
                  final isSelected = storage.profileAvatarIndex == index;
                  return GestureDetector(
                    onTap: () {
                      storage.profileAvatarIndex = index;
                      Navigator.pop(context);
                      setState(() {});
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: (avatar['color'] as Color).withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? avatar['color'] as Color : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            avatar['icon'] as IconData,
                            color: avatar['color'] as Color,
                            size: 30,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            avatar['name'] as String,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: avatar['color'] as Color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}
