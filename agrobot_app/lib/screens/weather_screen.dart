import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';
import '../providers/language_provider.dart';
import '../theme/app_theme.dart';
import '../utils/app_localizations.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final _apiService = ApiService();
  final _locationService = LocationService();
  final _storageService = StorageService();

  bool _isLoading = true;
  String? _weatherInfo;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  Future<void> _loadWeather() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final languageProvider = Provider.of<LanguageProvider>(context, listen: false);

      // Check location permission first
      final hasPermission = await _locationService.requestPermission();
      if (!hasPermission) {
        setState(() {
          _error = 'Location permission denied. Please enable it in settings.';
          _isLoading = false;
        });
        return;
      }

      // Get location
      final position = await _locationService.getCurrentPosition();

      if (position == null) {
        setState(() {
          _error = 'Could not get your location. Please check GPS settings.';
          _isLoading = false;
        });
        return;
      }

      // Save location for future use
      await _storageService.saveLocation(position.latitude, position.longitude);

      // Get device ID
      final deviceId = _storageService.getDeviceId();
      if (deviceId == null) {
        setState(() {
          _error = 'Device ID not found. Please restart the app.';
          _isLoading = false;
        });
        return;
      }

      // Get weather from API
      final weatherData = await _apiService.getWeather(
        language: languageProvider.currentLanguage.englishName,
        deviceId: deviceId,
        latitude: position.latitude,
        longitude: position.longitude,
      );

      if (weatherData != null) {
        setState(() {
          _weatherInfo = weatherData.currentWeather;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Backend did not return weather data';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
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
              localizations.weatherTitle,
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
            decoration: const BoxDecoration(
              gradient: AppTheme.backgroundGradient,
            ),
            child: _isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(
                          color: AppTheme.primaryGreen,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Fetching weather data...',
                          style: AppTheme.bodyMedium,
                        ),
                      ],
                    ).animate().fadeIn(),
                  )
                : _error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 80,
                                color: Colors.red[300],
                              ).animate().scale(duration: 400.ms),
                              const SizedBox(height: 24),
                              Text(
                                'Oops!',
                                style: AppTheme.headingMedium.copyWith(
                                  color: Colors.red[700],
                                ),
                              ),
                              const SizedBox(height:12),
                              Text(
                                _error!,
                                style: AppTheme.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 32),
                              ElevatedButton.icon(
                                onPressed: _loadWeather,
                                icon: const Icon(Icons.refresh),
                                label: Text(localizations.retry),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 32,
                                    vertical: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadWeather,
                        color: AppTheme.primaryGreen,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header
                              Text(
                                localizations.currentWeather,
                                style: AppTheme.headingMedium,
                              ).animate().fadeIn().slideX(),
                              const SizedBox(height: 16),
                              // Weather Card
                              Container(
                                decoration: BoxDecoration(
                                  gradient: AppTheme.cardGradient,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [AppTheme.cardShadow],
                                ),
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            color: Colors.orange.shade100,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.wb_sunny,
                                            size: 48,
                                            color: Colors.orange,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Text(
                                            'Weather Report',
                                            style: AppTheme.headingSmall,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    Text(
                                      _weatherInfo ?? 'No data available',
                                      style: AppTheme.bodyLarge.copyWith(
                                        height: 1.6,
                                      ),
                                    ),
                                  ],
                                ),
                              ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),
                              const SizedBox(height: 24),
                              // Info Card
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      color: Colors.blue[700],
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Pull down to refresh weather data',
                                        style: AppTheme.bodyMedium,
                                      ),
                                    ),
                                  ],
                                ),
                              ).animate().fadeIn(delay: 400.ms),
                            ],
                          ),
                        ),
                      ),
          ),
        );
      },
    );
  }
}
