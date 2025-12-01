import 'package:flutter/material.dart';

class CitySelectionDialog extends StatefulWidget {
  final String currentCity;

  const CitySelectionDialog({
    super.key,
    required this.currentCity,
  });

  @override
  State<CitySelectionDialog> createState() => _CitySelectionDialogState();
}

class _CitySelectionDialogState extends State<CitySelectionDialog> {
  final List<String> _cities = [
    'Москва',
    'Санкт-Петербург',
    'Новосибирск',
    'Екатеринбург',
    'Казань',
    'Нижний Новгород',
    'Челябинск',
    'Самара',
    'Омск',
    'Ростов-на-Дону',
    'Ханты-Мансийск',
  ];

  String _selectedCity = '';

  @override
  void initState() {
    super.initState();
    _selectedCity = widget.currentCity;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF646FD1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        width: 300,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Выберите город',
              style: TextStyle(
                fontSize: 24,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              height: 300,
              child: ListView.builder(
                itemCount: _cities.length,
                itemBuilder: (context, index) {
                  final city = _cities[index];
                  return _buildCityItem(city);
                },
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDialogButton('Отмена', () {
                  Navigator.of(context).pop();
                }, false),
                _buildDialogButton('Выбрать', () {
                  Navigator.of(context).pop(_selectedCity);
                }, true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCityItem(String city) {
    final isSelected = city == _selectedCity;
    return Card(
      color: isSelected ? const Color(0xFFA3C8FF) : Colors.white,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        title: Text(
          city,
          style: TextStyle(
            color: isSelected ? const Color(0xFF646FD1) : Colors.black87,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onTap: () {
          setState(() {
            _selectedCity = city;
          });
        },
      ),
    );
  }

  Widget _buildDialogButton(String text, VoidCallback onPressed, bool isPrimary) {
    return SizedBox(
      width: 120,
      height: 45,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary
              ? const Color(0xFFA3C8FF)
              : Colors.white,
          foregroundColor: isPrimary
              ? const Color(0xFF646FD1)
              : const Color(0xFF646FD1),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Text(text),
      ),
    );
  }
}