// lib/widgets/interaction/modals/safety_handle_modal.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/message.dart';
import '../../../providers/safety_handle_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/constants/app_theme.dart';

class SafetyHandleModal extends ConsumerStatefulWidget {
  final String conversationId;
  final String targetUserId;
  final String targetUsername;
  final VoidCallback? onSafetyHandleActivated;

  const SafetyHandleModal({
    super.key,
    required this.conversationId,
    required this.targetUserId,
    required this.targetUsername,
    this.onSafetyHandleActivated,
  });

  @override
  ConsumerState<SafetyHandleModal> createState() => _SafetyHandleModalState();
}

class _SafetyHandleModalState extends ConsumerState<SafetyHandleModal> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final TextEditingController _meetupLocationController = TextEditingController();
  final TextEditingController _meetupTimeController = TextEditingController();
  final TextEditingController _meetupDateController = TextEditingController();
  final TextEditingController _emergencyContactController = TextEditingController();
  final TextEditingController _additionalNotesController = TextEditingController();

  String _meetupType = 'coffee';
  bool _shareLiveLocation = true;
  bool _enableSosAlerts = true;
  bool _notifyEmergencyContact = true;
  bool _shareWithSafetyTeam = true;

  final List<String> _meetupTypes = [
    'coffee',
    'dinner',
    'lunch',
    'movie',
    'walk',
    'shopping',
    'drinks',
    'other'
  ];

  @override
  void dispose() {
    _meetupLocationController.dispose();
    _meetupTimeController.dispose();
    _meetupDateController.dispose();
    _emergencyContactController.dispose();
    _additionalNotesController.dispose();
    super.dispose();
  }

  Future<void> _activateSafetyHandle() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final meetupDetails = {
        'meetup_type': _meetupType,
        'location': _meetupLocationController.text,
        'scheduled_time': '${_meetupDateController.text} ${_meetupTimeController.text}',
        'emergency_contact': _emergencyContactController.text,
        'additional_notes': _additionalNotesController.text,
        'target_username': widget.targetUsername,
        'estimated_duration': 120,
        'public_place': _isPublicPlace(_meetupLocationController.text),
      };

      final settings = {
        'share_live_location': _shareLiveLocation,
        'enable_sos_alerts': _enableSosAlerts,
        'notify_emergency_contact': _notifyEmergencyContact,
        'share_with_safety_team': _shareWithSafetyTeam,
        'sos_trigger_enabled': true,
        'location_check_interval': 15,
        'auto_alert_on_no_movement': true,
      };

      await ref.read(safetyHandleProvider.notifier).activateSafetyHandle(
        conversationId: widget.conversationId,
        targetUserId: widget.targetUserId,
        targetUsername: widget.targetUsername,
        meetupDetails: meetupDetails,
        settings: settings,
      );

      if (mounted) {
        Navigator.of(context).pop();
        widget.onSafetyHandleActivated?.call();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.security, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text('Safety Handle Activated - You are now protected!'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 5),
          ),
        );
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to activate Safety Handle: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  bool _isPublicPlace(String location) {
    final publicKeywords = [
      'cafe', 'restaurant', 'mall', 'park', 'cinema', 'theater',
      'coffee shop', 'shopping center', 'public garden', 'museum'
    ];
    return publicKeywords.any((keyword) => location.toLowerCase().contains(keyword));
  }

  @override
  Widget build(BuildContext context) {
    final safetyHandleState = ref.watch(safetyHandleProvider);
    final themeNotifier = ref.watch(themeProvider);
    final isDarkMode = themeNotifier.isDarkMode;
    
    final dialogBackground = isDarkMode 
        ? AppTheme.dark.cardColor
        : AppTheme.light.colorScheme.background;
        
    final textColor = isDarkMode 
        ? Colors.white 
        : AppTheme.light.textTheme.bodyLarge!.color!;
        
    final secondaryTextColor = isDarkMode 
        ? Colors.white70 
        : AppTheme.light.textTheme.bodyLarge!.color!.withOpacity(0.7);
    
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: dialogBackground,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 700),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.security, color: Colors.orange, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Set Up Safety Handle',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                          Text(
                            'Meeting: ${widget.targetUsername}',
                            style: TextStyle(
                              fontSize: 14,
                              color: secondaryTextColor,
                            ),
                          ),
                        ],
                      ),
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
                      Text(
                        'Meetup Details',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 16),

                      DropdownButtonFormField<String>(
                        value: _meetupType,
                        decoration: InputDecoration(
                          labelText: 'Meetup Type',
                          labelStyle: TextStyle(color: textColor),
                          border: const OutlineInputBorder(),
                          prefixIcon: Icon(Icons.category, color: textColor.withOpacity(0.7)),
                        ),
                        dropdownColor: dialogBackground,
                        items: _meetupTypes.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(
                              _capitalize(type),
                              style: TextStyle(color: textColor),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _meetupType = value!;
                          });
                        },
                      ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _meetupLocationController,
                        style: TextStyle(color: textColor),
                        decoration: InputDecoration(
                          labelText: 'Meetup Location*',
                          labelStyle: TextStyle(color: textColor),
                          hintText: 'e.g., Starbucks Downtown, Central Park',
                          hintStyle: TextStyle(color: secondaryTextColor),
                          border: const OutlineInputBorder(),
                          prefixIcon: Icon(Icons.location_on, color: textColor.withOpacity(0.7)),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter the meetup location';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _meetupDateController,
                              style: TextStyle(color: textColor),
                              decoration: InputDecoration(
                                labelText: 'Date*',
                                labelStyle: TextStyle(color: textColor),
                                hintText: 'YYYY-MM-DD',
                                hintStyle: TextStyle(color: secondaryTextColor),
                                border: const OutlineInputBorder(),
                                prefixIcon: Icon(Icons.calendar_today, color: textColor.withOpacity(0.7)),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter the date';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _meetupTimeController,
                              style: TextStyle(color: textColor),
                              decoration: InputDecoration(
                                labelText: 'Time*',
                                labelStyle: TextStyle(color: textColor),
                                hintText: 'HH:MM',
                                hintStyle: TextStyle(color: secondaryTextColor),
                                border: const OutlineInputBorder(),
                                prefixIcon: Icon(Icons.access_time, color: textColor.withOpacity(0.7)),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter the time';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _emergencyContactController,
                        style: TextStyle(color: textColor),
                        decoration: InputDecoration(
                          labelText: 'Emergency Contact Number*',
                          labelStyle: TextStyle(color: textColor),
                          hintText: '+1234567890',
                          hintStyle: TextStyle(color: secondaryTextColor),
                          border: const OutlineInputBorder(),
                          prefixIcon: Icon(Icons.emergency, color: textColor.withOpacity(0.7)),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter emergency contact';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _additionalNotesController,
                        style: TextStyle(color: textColor),
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'Additional Notes',
                          labelStyle: TextStyle(color: textColor),
                          hintText: 'Any additional safety concerns or details...',
                          hintStyle: TextStyle(color: secondaryTextColor),
                          border: const OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                      ),

                      const SizedBox(height: 24),

                      Text(
                        'Safety Settings',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 16),

                      _buildSafetyOption(
                        icon: Icons.location_on,
                        title: 'Share Live Location',
                        subtitle: 'AfroDating safety team can see your location during meetup',
                        value: _shareLiveLocation,
                        onChanged: (value) {
                          setState(() {
                            _shareLiveLocation = value!;
                          });
                        },
                        textColor: textColor,
                        secondaryTextColor: secondaryTextColor,
                      ),

                      _buildSafetyOption(
                        icon: Icons.warning,
                        title: 'Enable SOS Alerts',
                        subtitle: 'Quick emergency alerts to safety team and contacts',
                        value: _enableSosAlerts,
                        onChanged: (value) {
                          setState(() {
                            _enableSosAlerts = value!;
                          });
                        },
                        textColor: textColor,
                        secondaryTextColor: secondaryTextColor,
                      ),

                      _buildSafetyOption(
                        icon: Icons.people,
                        title: 'Notify Emergency Contact',
                        subtitle: 'Send meetup details to your emergency contact',
                        value: _notifyEmergencyContact,
                        onChanged: (value) {
                          setState(() {
                            _notifyEmergencyContact = value!;
                          });
                        },
                        textColor: textColor,
                        secondaryTextColor: secondaryTextColor,
                      ),

                      _buildSafetyOption(
                        icon: Icons.security,
                        title: 'Share with Safety Team',
                        subtitle: 'AfroDating safety team will monitor your meetup',
                        value: _shareWithSafetyTeam,
                        onChanged: (value) {
                          setState(() {
                            _shareWithSafetyTeam = value!;
                          });
                        },
                        textColor: textColor,
                        secondaryTextColor: secondaryTextColor,
                      ),

                      const SizedBox(height: 24),

                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.orange),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.lightbulb, color: Colors.orange, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Safety Tips',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '• Always meet in public places\n'
                              '• Tell a friend about your plans\n'
                              '• Keep your phone charged\n'
                              '• Arrange your own transportation\n'
                              '• Trust your instincts',
                              style: TextStyle(color: textColor, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: textColor.withOpacity(0.1)),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                        child: Text('Cancel', style: TextStyle(color: textColor)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _activateSafetyHandle,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation(Colors.white),
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.security, size: 20),
                                  SizedBox(width: 8),
                                  Text('Activate Safety Handle'),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSafetyOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool?) onChanged,
    required Color textColor,
    required Color secondaryTextColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueGrey, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: textColor,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.orange,
          ),
        ],
      ),
    );
  }

  String _capitalize(String text) {
    return "${text[0].toUpperCase()}${text.substring(1).toLowerCase()}";
  }
}