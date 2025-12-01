import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../API/weather_api.dart';
import 'city_selection_dialog.dart';
import 'date_selection_dialog.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final WeatherApi _weatherApi = WeatherApi();
  WeatherData? _currentWeather;
  List<HourlyWeather> _hourlyWeather = [];
  String _selectedCity = 'Москва';
  DateTime _selectedDate = DateTime.now();
  int _selectedHourIndex = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWeatherData();
  }

  Future<void> _loadWeatherData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final weatherData = await _weatherApi.getWeatherData(
        _selectedCity,
        _selectedDate,
      );

      setState(() {
        _currentWeather = weatherData.currentWeather;
        _hourlyWeather = weatherData.hourlyWeather;
        // Находим индекс текущего часа
        final now = DateTime.now();
        _selectedHourIndex = _hourlyWeather.indexWhere(
              (hour) => hour.hour == now.hour,
        );
        if (_selectedHourIndex == -1) _selectedHourIndex = 0;
      });
    } catch (e) {
      // Обработка ошибок
      print('Error loading weather data: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _selectCity() async {
    final selectedCity = await showDialog<String>(
      context: context,
      builder: (context) => CitySelectionDialog(
        currentCity: _selectedCity,
      ),
    );

    if (selectedCity != null && selectedCity != _selectedCity) {
      setState(() {
        _selectedCity = selectedCity;
      });
      _loadWeatherData();
    }
  }

  void _selectDate() async {
    final selectedDate = await showDialog<DateTime>(
      context: context,
      builder: (context) => DateSelectionDialog(
        currentDate: _selectedDate,
      ),
    );

    if (selectedDate != null) {
      setState(() {
        _selectedDate = selectedDate;
      });
      _loadWeatherData();
    }
  }

  void _onHourSelected(int index) {
    setState(() {
      _selectedHourIndex = index;
      // Обновляем текущую погоду на основе выбранного часа
      final selectedHour = _hourlyWeather[index];
      _currentWeather = WeatherData(
        city: _selectedCity,
        date: _selectedDate,
        temperature: selectedHour.temperature,
        windSpeed: selectedHour.windSpeed,
        humidity: selectedHour.humidity,
        weatherIcon: selectedHour.weatherIcon,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF646FD1),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : SingleChildScrollView(
        child: SizedBox(
          width: 412,
          height: 915,
          child: Stack(
            children: [
              // Основной контейнер с городом и датой
              Positioned(
                left: 34,
                top: 41,
                child: _buildCityDateContainer(),
              ),

              // Контейнер для иконки погоды
              Positioned(
                left: 88,
                top: 147,
                child: _buildWeatherIconContainer(),
              ),

              // Перечень данных (ветер, температура, влажность)
              Positioned(
                left: 34,
                top: 413,
                child: _buildWeatherDataContainer(),
              ),

              // Горизонтальный список с почасовой погодой
              Positioned(
                left: 23,
                top: 585,
                child: _buildHourlyWeatherList(),
              ),

              // Контейнер для кнопок
              Positioned(
                left: 100,
                top: 752,
                child: _buildButtonsContainer(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCityDateContainer() {
    return Container(
      width: 345,
      height: 120,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.white,
          width: 3,
        ),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _selectedCity,
            style: const TextStyle(
              fontSize: 36,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            _formatDate(_selectedDate),
            style: const TextStyle(
              fontSize: 24,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherIconContainer() {
    return Container(
      width: 236,
      height: 246,
      child: Center(
        child: SvgPicture.asset(
          _currentWeather?.weatherIcon ?? 'assets/weather_icons/sunny.svg',
          width: 194,
          height: 222.25,
        ),
      ),
    );
  }

  Widget _buildWeatherDataContainer() {
    return Container(
      width: 345,
      height: 138,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildWeatherDataItem(
            'assets/icons/wind.svg',
            '${_currentWeather?.windSpeed ?? 0} км/ч',
          ),
          _buildWeatherDataItem(
            'assets/icons/temperature.svg',
            '${_currentWeather?.temperature ?? 0}°C',
          ),
          _buildWeatherDataItem(
            'assets/icons/humidity.svg',
            '${_currentWeather?.humidity ?? 0}%',
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherDataItem(String iconPath, String value) {
    return Container(
      width: 105,
      height: 124,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            iconPath,
            width: 48,
            height: 48,
            color: Colors.white,
          ),
          const SizedBox(height: 18),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHourlyWeatherList() {
    return Container(
      width: 365,
      height: 155,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFA3C8FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _hourlyWeather.length,
        separatorBuilder: (context, index) => const SizedBox(width: 15),
        itemBuilder: (context, index) {
          return _buildHourlyWeatherItem(_hourlyWeather[index], index);
        },
      ),
    );
  }

  Widget _buildHourlyWeatherItem(HourlyWeather weather, int index) {
    final isSelected = index == _selectedHourIndex;
    return GestureDetector(
      onTap: () => _onHourSelected(index),
      child: Container(
        width: 72,
        padding: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFA3C8FF).withOpacity(0.3)
              : const Color(0xFFA3C8FF),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Container(
              height: 19,
              alignment: Alignment.center,
              child: Text(
                '${weather.hour}:00',
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF646FD1),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Container(
              height: 62,
              child: SvgPicture.asset(
                weather.weatherIcon,
                width: 40,
                height: 40,
                color: const Color(0xFF646FD1),
              ),
            ),
            Container(
              height: 20,
              alignment: Alignment.center,
              child: Text(
                '${weather.temperature}°',
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF646FD1),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButtonsContainer() {
    return Container(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          _buildButton('Выбрать город', _selectCity),
          const SizedBox(height: 10),
          _buildButton('Выбрать дату', _selectDate),
        ],
      ),
    );
  }

  Widget _buildButton(String text, VoidCallback onPressed) {
    return SizedBox(
      width: 192,
      height: 45,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFA3C8FF),
          foregroundColor: const Color(0xFF646FD1),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
        ),
        child: Text(text),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }
}