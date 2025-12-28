import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:geolocator/geolocator.dart';

class ExplorerTool extends StatefulWidget {
  const ExplorerTool({super.key});

  @override
  State<ExplorerTool> createState() => _ExplorerToolState();
}

class _ExplorerToolState extends State<ExplorerTool> {
  String _locationMessage = "Đang xác định vị trí...";
  
  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Kiểm tra dịch vụ định vị
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => _locationMessage = "Lỗi: GPS đang bị tắt!");
      return;
    }

    // Kiểm tra và xin quyền
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() => _locationMessage = "Lỗi: Quyền vị trí bị từ chối.");
        return;
      }
    }

    // Lấy tọa độ
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high
      );
      setState(() {
        _locationMessage = 
          "LAT: ${position.latitude.toStringAsFixed(4)}°\n"
          "LONG: ${position.longitude.toStringAsFixed(4)}°\n"
          "ALT: ${position.altitude.toStringAsFixed(1)}m";
      });
    } catch (e) {
      setState(() => _locationMessage = "Lỗi khi lấy vị trí: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        title: const Text("EXPLORER TOOL", style: TextStyle(letterSpacing: 2)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Hiển thị Tọa độ GPS
          _buildGPSCard(),
          
          // La bàn sử dụng Magnetometer
          Expanded(
            child: StreamBuilder<MagnetometerEvent>(
              stream: magnetometerEventStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text("Máy không có cảm biến La bàn", style: TextStyle(color: Colors.red)));
                }
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                final event = snapshot.data!;
                // Công thức tính góc hướng Bắc (Azimuth)
                // atan2 trả về radian, chúng ta đổi sang độ
                double heading = atan2(event.y, event.x); 
                double headingDegrees = heading * 180 / pi; 
                
                // Chuẩn hóa về dải 0 - 360 độ
                if (headingDegrees < 0) headingDegrees += 360;

                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "${headingDegrees.toStringAsFixed(0)}°", 
                        style: const TextStyle(color: Colors.greenAccent, fontSize: 60, fontWeight: FontWeight.bold, fontFamily: 'monospace')
                      ),
                      const SizedBox(height: 10),
                      const Text("MAGNETIC NORTH", style: TextStyle(color: Colors.white54, letterSpacing: 1.5)),
                      const SizedBox(height: 40),
                      // Kim la bàn
                      Transform.rotate(
                        angle: -heading - (pi / 2), // Điều chỉnh góc để mũi tên chỉ đúng hướng
                        child: const Icon(Icons.explore, size: 200, color: Colors.redAccent),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGPSCard() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border.all(color: Colors.greenAccent.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on, color: Colors.greenAccent),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              _locationMessage,
              style: const TextStyle(color: Colors.greenAccent, fontSize: 14, fontFamily: 'monospace'),
            ),
          ),
        ],
      ),
    );
  }
}