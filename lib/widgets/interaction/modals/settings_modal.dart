// lib/widgets/interaction/modals/settings_modal.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../providers/theme_provider.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/constants/colors.dart';

class SettingsModal extends StatefulWidget {
  final Map<String, dynamic> currentSettings;
  final Function(Map<String, dynamic>) onSettingsUpdated;
  final ThemeProvider theme;
  final VoidCallback onClose;

  const SettingsModal({
    super.key,
    required this.currentSettings,
    required this.onSettingsUpdated,
    required this.theme,
    required this.onClose,
  });

  @override
  State<SettingsModal> createState() => _SettingsModalState();
}

class _SettingsModalState extends State<SettingsModal> with SingleTickerProviderStateMixin {
  late Map<String, dynamic> _settings;
  final List<String> _availableCountries = [
    'Nigeria', 'Ghana', 'South Africa', 'Kenya', 'Ethiopia',
    'United Kingdom', 'United States', 'Canada', 'Zimbabwe'
  ];
  
  final Map<String, List<String>> _citiesByCountry = {
    'Nigeria': ['Lagos', 'Abuja', 'Port Harcourt', 'Kano', 'Ibadan'],
    'Ghana': ['Accra', 'Kumasi', 'Takoradi', 'Tamale'],
    'South Africa': ['Johannesburg', 'Cape Town', 'Durban', 'Pretoria'],
    'Kenya': ['Nairobi', 'Mombasa', 'Kisumu', 'Nakuru'],
    'Ethiopia': ['Addis Ababa', 'Dire Dawa', 'Mekelle', 'Gondar'],
    'United Kingdom': ['London', 'Manchester', 'Birmingham', 'Liverpool'],
    'United States': ['New York', 'Los Angeles', 'Chicago', 'Atlanta'],
    'Canada': ['Toronto', 'Vancouver', 'Montreal', 'Calgary'],
    'Zimbabwe': ['Harare', 'Bulawayo', 'Mutare', 'Gweru'],
  };

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _settings = Map<String, dynamic>.from(widget.currentSettings);
    
    // Initialize animation controller for red carpet effect
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    // Start the red carpet animation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _updateSetting(String key, dynamic value) {
    setState(() {
      _settings[key] = value;
    });
    widget.onSettingsUpdated(_settings);
  }

  void _toggleCountry(String country) {
    setState(() {
      final List<String> selectedCountries = List<String>.from(_settings['selectedCountries'] ?? []);
      if (selectedCountries.contains(country)) {
        selectedCountries.remove(country);
        
        // Remove cities from that country when country is deselected
        final List<String> selectedCities = List<String>.from(_settings['selectedCities'] ?? []);
        final citiesToRemove = _citiesByCountry[country] ?? [];
        selectedCities.removeWhere((city) => citiesToRemove.contains(city));
        _settings['selectedCities'] = selectedCities;
      } else {
        selectedCountries.add(country);
      }
      _settings['selectedCountries'] = selectedCountries;
    });
    widget.onSettingsUpdated(_settings);
  }

  void _toggleCity(String city) {
    setState(() {
      final List<String> selectedCities = List<String>.from(_settings['selectedCities'] ?? []);
      if (selectedCities.contains(city)) {
        selectedCities.remove(city);
      } else {
        selectedCities.add(city);
      }
      _settings['selectedCities'] = selectedCities;
    });
    widget.onSettingsUpdated(_settings);
  }

  @override
  Widget build(BuildContext context) {
    // UPDATED: Use AppTheme and AppColors for consistent theming
    final isDarkMode = widget.theme.isDarkMode;
    final textColor = isDarkMode ? Colors.white : AppTheme.light.textTheme.bodyLarge!.color!;
    final cardColor = isDarkMode ? AppTheme.dark.cardColor!.withOpacity(0.4) : AppTheme.light.cardColor!.withOpacity(0.4);
    final primaryColor = AppColors.primary;

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(
            0,
            (1 - _animationController.value) * MediaQuery.of(context).size.height,
          ),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.35, // REDUCED: 35% width instead of 65%
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(30),
                bottomLeft: Radius.circular(30),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(30),
                bottomLeft: Radius.circular(30),
              ),
              child: BackdropFilter(
                filter: ColorFilter.mode(
                  Colors.black.withOpacity(0.1),
                  BlendMode.darken,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: isDarkMode
                        ? LinearGradient(
                            colors: [
                              const Color(0xFF2C003E).withOpacity(0.4), // 40% transparent
                              const Color(0xFF1A0026).withOpacity(0.4),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          )
                        : LinearGradient(
                            colors: [
                              AppTheme.light.colorScheme.background.withOpacity(0.4),
                              AppTheme.light.colorScheme.primary.withOpacity(0.4),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                  ),
                  child: Column(
                    children: [
                      // Header with red carpet gradient
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primary.withOpacity(0.9),
                              AppColors.secondary.withOpacity(0.7),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(30),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.settings, color: Colors.white, size: 28),
                                const SizedBox(width: 12),
                                Text(
                                  'Settings',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                            // FIXED: Close button now uses onClose callback
                            IconButton(
                              icon: Icon(Icons.close, color: Colors.white, size: 24),
                              onPressed: widget.onClose,
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Geolocation Settings Section
                              _buildSectionHeader(
                                icon: Icons.location_on,
                                title: 'Geolocation Filters',
                                subtitle: 'Filter members by country and city',
                                color: primaryColor,
                                textColor: textColor,
                              ),

                              // Enable Geolocation Toggle
                              _buildSettingCard(
                                child: SwitchListTile(
                                  title: Text(
                                    'Enable Geolocation Filters',
                                    style: TextStyle(
                                      color: textColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Show only members from selected locations',
                                    style: TextStyle(
                                      color: textColor.withOpacity(0.7),
                                    ),
                                  ),
                                  value: _settings['enabled'] ?? false,
                                  onChanged: (value) => _updateSetting('enabled', value),
                                  activeColor: primaryColor,
                                ),
                                cardColor: cardColor,
                              ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.1, end: 0),

                              if (_settings['enabled'] == true) ...[
                                const SizedBox(height: 16),

                                // Multiple Selection Toggle
                                _buildSettingCard(
                                  child: SwitchListTile(
                                    title: Text(
                                      'Multiple Selection',
                                      style: TextStyle(
                                        color: textColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'Allow selecting multiple countries and cities',
                                      style: TextStyle(
                                        color: textColor.withOpacity(0.7),
                                      ),
                                    ),
                                    value: _settings['multipleSelection'] ?? true,
                                    onChanged: (value) => _updateSetting('multipleSelection', value),
                                    activeColor: primaryColor,
                                  ),
                                  cardColor: cardColor,
                                ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.1, end: 0),

                                const SizedBox(height: 20),

                                // Countries Selection
                                Text(
                                  'Select Countries:',
                                  style: TextStyle(
                                    color: textColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ).animate(delay: 300.ms).fadeIn(),
                                const SizedBox(height: 12),

                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: _availableCountries.map((country) {
                                    final isSelected = (_settings['selectedCountries'] ?? []).contains(country);
                                    return FilterChip(
                                      label: Text(country),
                                      selected: isSelected,
                                      onSelected: (_settings['multipleSelection'] ?? true) 
                                          ? (selected) => _toggleCountry(country)
                                          : null,
                                      selectedColor: primaryColor,
                                      checkmarkColor: Colors.white,
                                      backgroundColor: cardColor,
                                      labelStyle: TextStyle(
                                        color: isSelected ? Colors.white : textColor,
                                      ),
                                    );
                                  }).toList(),
                                ).animate(delay: 400.ms).fadeIn(),

                                const SizedBox(height: 20),

                                // Cities Selection (only if countries are selected)
                                if ((_settings['selectedCountries'] ?? []).isNotEmpty) ...[
                                  Text(
                                    'Select Cities:',
                                    style: TextStyle(
                                      color: textColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ).animate(delay: 500.ms).fadeIn(),
                                  const SizedBox(height: 12),

                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: _getAvailableCities().map((city) {
                                      final isSelected = (_settings['selectedCities'] ?? []).contains(city);
                                      return FilterChip(
                                        label: Text(city),
                                        selected: isSelected,
                                        onSelected: (_settings['multipleSelection'] ?? true)
                                            ? (selected) => _toggleCity(city)
                                            : null,
                                        selectedColor: primaryColor,
                                        checkmarkColor: Colors.white,
                                        backgroundColor: cardColor,
                                        labelStyle: TextStyle(
                                          color: isSelected ? Colors.white : textColor,
                                        ),
                                      );
                                    }).toList(),
                                  ).animate(delay: 600.ms).fadeIn(),
                                ],

                                const SizedBox(height: 20),

                                // Selected Filters Summary
                                if ((_settings['selectedCountries'] ?? []).isNotEmpty || (_settings['selectedCities'] ?? []).isNotEmpty) ...[
                                  _buildSettingCard(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Active Filters:',
                                          style: TextStyle(
                                            color: textColor,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        if ((_settings['selectedCountries'] ?? []).isNotEmpty)
                                          Text(
                                            'Countries: ${(_settings['selectedCountries'] ?? []).join(', ')}',
                                            style: TextStyle(
                                              color: textColor.withOpacity(0.8),
                                            ),
                                          ),
                                        if ((_settings['selectedCities'] ?? []).isNotEmpty)
                                          Text(
                                            'Cities: ${(_settings['selectedCities'] ?? []).join(', ')}',
                                            style: TextStyle(
                                              color: textColor.withOpacity(0.8),
                                            ),
                                          ),
                                      ],
                                    ),
                                    cardColor: primaryColor.withOpacity(0.2),
                                  ).animate(delay: 700.ms).fadeIn(),
                                ],
                              ],

                              const SizedBox(height: 30),

                              // Other Settings Section
                              _buildSectionHeader(
                                icon: Icons.tune,
                                title: 'App Settings',
                                subtitle: 'General application preferences',
                                color: primaryColor,
                                textColor: textColor,
                              ),

                              // Notification Settings
                              _buildSettingCard(
                                child: SwitchListTile(
                                  title: Text(
                                    'Push Notifications',
                                    style: TextStyle(
                                      color: textColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Receive notifications for new matches and messages',
                                    style: TextStyle(
                                      color: textColor.withOpacity(0.7),
                                    ),
                                  ),
                                  value: _settings['notifications'] ?? true,
                                  onChanged: (value) => _updateSetting('notifications', value),
                                  activeColor: primaryColor,
                                ),
                                cardColor: cardColor,
                              ).animate(delay: 800.ms).fadeIn().slideY(begin: 0.1, end: 0),

                              const SizedBox(height: 12),

                              // Sound Settings
                              _buildSettingCard(
                                child: SwitchListTile(
                                  title: Text(
                                    'Sound Effects',
                                    style: TextStyle(
                                      color: textColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Play sounds for interactions and notifications',
                                    style: TextStyle(
                                      color: textColor.withOpacity(0.7),
                                    ),
                                  ),
                                  value: _settings['sounds'] ?? true,
                                  onChanged: (value) => _updateSetting('sounds', value),
                                  activeColor: primaryColor,
                                ),
                                cardColor: cardColor,
                              ).animate(delay: 900.ms).fadeIn().slideY(begin: 0.1, end: 0),

                              const SizedBox(height: 12),

                              // Privacy Settings
                              _buildSettingCard(
                                child: SwitchListTile(
                                  title: Text(
                                    'Private Profile',
                                    style: TextStyle(
                                      color: textColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Only show profile to matched members',
                                    style: TextStyle(
                                      color: textColor.withOpacity(0.7),
                                    ),
                                  ),
                                  value: _settings['privateProfile'] ?? false,
                                  onChanged: (value) => _updateSetting('privateProfile', value),
                                  activeColor: primaryColor,
                                ),
                                cardColor: cardColor,
                              ).animate(delay: 1000.ms).fadeIn().slideY(begin: 0.1, end: 0),

                              const SizedBox(height: 30),

                              // Reset Button
                              Center(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      _settings = {
                                        'enabled': false,
                                        'selectedCountries': [],
                                        'selectedCities': [],
                                        'multipleSelection': true,
                                        'notifications': true,
                                        'sounds': true,
                                        'privateProfile': false,
                                      };
                                    });
                                    widget.onSettingsUpdated(_settings);
                                  },
                                  icon: Icon(Icons.restore, color: Colors.white),
                                  label: Text(
                                    'Reset to Defaults',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryColor,
                                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                  ),
                                ),
                              ).animate(delay: 1100.ms).fadeIn(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<String> _getAvailableCities() {
    final selectedCountries = _settings['selectedCountries'] ?? [];
    final allCities = <String>[];
    for (final country in selectedCountries) {
      final cities = _citiesByCountry[country] ?? [];
      allCities.addAll(cities);
    }
    return allCities;
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Color textColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: TextStyle(
            color: textColor.withOpacity(0.7),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildSettingCard({required Widget child, required Color cardColor}) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}