import 'dart:async';
import 'package:flutter/material.dart';
import 'package:light_sensor/light_sensor.dart';

class LightMeter extends StatefulWidget {
  const LightMeter({super.key});

  @override
  State<LightMeter> createState() => _LightMeterState();
}

class _LightMeterState extends State<LightMeter> {
  int _luxValue = 0;
  StreamSubscription? _subscription;

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() async {
    try {
      // Kiểm tra thiết bị có cảm biến không
      final hasSensor = await LightSensor.hasSensor();
      if (hasSensor) {
        // SỬA LỖI 2: Dùng luxStream() để tương thích tốt nhất
        _subscription = LightSensor.luxStream().listen((lux) {
          if (mounted) {
            setState(() => _luxValue = lux);
          }
        });
      }
    } catch (e) {
      debugPrint("Lỗi: $e");
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  String getLightStatus(int lux) {
    if (lux < 10) return "TỐI OM (Phòng kín)";
    if (lux < 500) return "SÁNG VỪA (Trong nhà)";
    return "RẤT SÁNG (Ngoài trời)";
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = _luxValue < 50;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
      appBar: AppBar(
        title: const Text("Light Meter Fix"),
        backgroundColor: isDark ? Colors.black : Colors.blue,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lightbulb,
              size: 120,
              color: isDark ? Colors.yellow.withOpacity(0.3) : Colors.orange,
            ),
            const SizedBox(height: 20),
            Text(
              "$_luxValue LUX",
              style: TextStyle(
                fontSize: 70,
                // SỬA LỖI 1: FontWeight.w900 thay cho .black
                fontWeight: FontWeight.w900, 
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              getLightStatus(_luxValue),
              style: TextStyle(
                fontSize: 22,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}