class WeatherModel {
  final int temp;
  final String condition; // 'RAIN' | 'HOT' | 'CLOUDY' | 'CLEAR'
  final String description;
  final String icon;
  final bool isFallback;

  const WeatherModel({
    required this.temp,
    required this.condition,
    required this.description,
    required this.icon,
    required this.isFallback,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      temp: (json['temp'] as num?)?.toInt() ?? 29,
      condition: (json['condition'] ?? 'CLEAR').toString(),
      description: (json['description'] ?? 'Cerah').toString(),
      icon: (json['icon'] ?? '01d').toString(),
      isFallback: json['isFallback'] as bool? ?? false,
    );
  }
}

class ContextModel {
  final WeatherModel weather;
  final String mealTime; // 'sarapan' | 'siang' | 'malam' | 'camilan'
  final String greeting;
  final int hour;

  const ContextModel({
    required this.weather,
    required this.mealTime,
    required this.greeting,
    required this.hour,
  });

  factory ContextModel.fromJson(Map<String, dynamic> json) {
    return ContextModel(
      weather: WeatherModel.fromJson(
        json['weather'] as Map<String, dynamic>? ?? {},
      ),
      mealTime: (json['mealTime'] ?? 'siang').toString(),
      greeting: (json['greeting'] ?? 'Selamat Datang!').toString(),
      hour: (json['hour'] as num?)?.toInt() ?? 12,
    );
  }
}
