import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';
import '../providers/language_provider.dart';
import '../theme/app_theme.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _storageService = StorageService();
  final _locationService = LocationService();

  String? _locationText;
  bool _loadingLocation = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    // Load location
    final lat = _storageService.getLatitude();
    final lon = _storageService.getLongitude();
    if (lat != null && lon != null) {
      setState(() {
        _locationText = '${lat.toStringAsFixed(4)}, ${lon.toStringAsFixed(4)}';
      });
    }
  }

  Future<void> _updateLocation() async {
    setState(() {
      _loadingLocation = true;
    });

    final position = await _locationService.getCurrentPosition();
    if (position != null) {
      await _storageService.saveLocation(
        position.latitude,
        position.longitude,
      );
      setState(() {
        _locationText = '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
        _loadingLocation = false;
      });
    } else {
      setState(() {
        _loadingLocation = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to get location. Check permissions.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _changeLanguage() async {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);

    // Show language picker dialog
    final selected = await showDialog<SupportedLanguage>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Language', style: AppTheme.headingSmall),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: SupportedLanguage.values.map((language) {
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                title: Text(
                  language.nativeName,
                  style: AppTheme.bodyLarge,
                ),
                subtitle: Text(
                  language.englishName,
                  style: AppTheme.bodySmall,
                ),
                trailing: languageProvider.currentLanguage == language
                    ? const Icon(Icons.check_circle, color: AppTheme.primaryGreen)
                    : null,
                onTap: () {
                  Navigator.of(context).pop(language);
                },
              );
            }).toList(),
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );

    if (selected != null) {
      await languageProvider.changeLanguage(selected);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Language changed to ${selected.nativeName}'),
            backgroundColor: AppTheme.primaryGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        final localizations = AppLocalizations(languageProvider.currentLanguage);
        
        return Scaffold(
          appBar: AppBar(
            title: Text(
              localizations.profileTitle,
              style: AppTheme.headingMedium.copyWith(color: Colors.white),
            ),
            flexibleSpace: Container(
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          body: Container(
            decoration: BoxDecoration(
              gradient: AppTheme.backgroundGradient,
            ),
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(20.0),
                children: [
                  // Profile Header
                  Container(
                    padding: const EdgeInsets.all(32.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [AppTheme.cardShadow],
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primaryGreen.withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.person,
                            size: 56,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          localizations.chatTitle,
                          style: AppTheme.headingLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Agriculture Assistant',
                          style: AppTheme.subtitleMedium,
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2, end: 0),
                  const SizedBox(height: 24),
                  
                  // Settings Section Header
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 12),
                    child: Text(
                      'Settings',
                      style: AppTheme.headingSmall.copyWith(
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ),
                  
                  // Language Setting
                  _buildSettingCard(
                    icon: Icons.language,
                    title: localizations.languageLabel,
                    subtitle: languageProvider.currentLanguage.nativeName,
                    onTap: _changeLanguage,
                    showArrow: true,
                  ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideX(begin: -0.2, end: 0),
                  
                  const SizedBox(height: 12),
                  
                  // Location Setting
                  _buildSettingCard(
                    icon: Icons.location_on,
                    title: localizations.location,
                    subtitle: _locationText ?? 'Not available',
                    onTap: _loadingLocation ? null : _updateLocation,
                    trailing: _loadingLocation
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(AppTheme.primaryGreen),
                            ),
                          )
                        : const Icon(Icons.refresh, color: AppTheme.primaryGreen),
                  ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideX(begin: -0.2, end: 0),
                  
                  const SizedBox(height: 12),
                  
                  // Device ID
                  _buildSettingCard(
                    icon: Icons.smartphone,
                    title: 'Device ID',
                    subtitle: _storageService.getDeviceId() ?? 'Not available',
                    subtitleStyle: AppTheme.bodySmall.copyWith(fontSize: 11),
                  ).animate().fadeIn(delay: 300.ms, duration: 400.ms).slideX(begin: -0.2, end: 0),
                  
                  const SizedBox(height: 40),
                  
                  // App Info
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'AgroBot v2.0.0',
                            style: AppTheme.bodyMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Agriculture Assistant for Farmers',
                            style: AppTheme.bodySmall.copyWith(
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(delay: 400.ms, duration: 600.ms),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSettingCard({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Widget? trailing,
    bool showArrow = false,
    TextStyle? subtitleStyle,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [AppTheme.cardShadow],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: subtitleStyle ?? AppTheme.bodyMedium.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (trailing != null)
                  trailing
                else if (showArrow)
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 18,
                    color: AppTheme.textSecondary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
