import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

class MotionTracker extends StatefulWidget {
  const MotionTracker({super.key});

  @override
  State<MotionTracker> createState() => _MotionTrackerState();
}

class _MotionTrackerState extends State<MotionTracker> {
  // --- Các biến trạng thái ---
  int _shakeCount = 0;
  Color _bgColor = const Color(0xFF2C3E50);
  DateTime _lastShakeTime = DateTime.now();
  
  // --- Cấu hình ngưỡng (Có thể điều chỉnh để nhạy hơn hoặc bớt nhạy) ---
  static const double _shakeThreshold = 15.0; // Độ mạnh tối thiểu để tính 1 lần lắc
  static const int _debounceTimeMs = 500;    // Khoảng chờ giữa 2 lần lắc (ms)

  // Hàm đặt lại số đếm
  void _resetCounter() {
    setState(() {
      _shakeCount = 0;
      _bgColor = const Color(0xFF2C3E50);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      // Dùng ExtendBodyBehindAppBar để màu nền tràn lên cả thanh trạng thái
      extendBodyBehindAppBar: true, 
      appBar: AppBar(
        title: const Text("Máy Đo Chuyển Động", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<UserAccelerometerEvent>(
        stream: userAccelerometerEventStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text("Lỗi cảm biến"));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final event = snapshot.data!;
          
          // Tính độ lớn gia tốc tổng hợp (Vector Magnitude)
          // a = sqrt(x^2 + y^2 + z^2)
          double acceleration = sqrt(pow(event.x, 2) + pow(event.y, 2) + pow(event.z, 2));

          // Logic phát hiện cú lắc
          if (acceleration > _shakeThreshold) {
            final now = DateTime.now();
            if (now.difference(_lastShakeTime).inMilliseconds > _debounceTimeMs) {
              _lastShakeTime = now;
              
              // Cập nhật giao diện sau khi frame hiện tại đã vẽ xong
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    _shakeCount++;
                    // Chọn một màu ngẫu nhiên từ danh sách màu sắc của Flutter
                    _bgColor = Colors.primaries[Random().nextInt(Colors.primaries.length)];
                  });
                }
              });
            }
          }

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [_bgColor, _bgColor.withOpacity(0.7)],
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Biểu tượng sẽ to lên một chút khi số lần lắc thay đổi
                  AnimatedScale(
                    scale: 1.0 + (min(_shakeCount % 5, 5) * 0.05),
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.vibration, size: 100, color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "SỐ LẦN LẮC / NHẢY",
                    style: TextStyle(color: Colors.white70, fontSize: 16, letterSpacing: 1.5),
                  ),
                  Text(
                    "$_shakeCount",
                    style: const TextStyle(
                      fontSize: 100, 
                      fontWeight: FontWeight.w900, 
                      color: Colors.white,
                      shadows: [Shadow(color: Colors.black26, offset: Offset(2, 4), blurRadius: 10)]
                    ),
                  ),
                  const SizedBox(height: 40),
                  // Hiển thị thông số kỹ thuật
                  _buildStatCard("Gia tốc tức thời", "${acceleration.toStringAsFixed(2)} m/s²"),
                  const SizedBox(height: 60),
                  // Nút Reset
                  ElevatedButton.icon(
                    onPressed: _resetCounter,
                    icon: const Icon(Icons.refresh),
                    label: const Text("LÀM MỚI"),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: _bgColor,
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Widget phụ trợ để hiển thị chỉ số
  Widget _buildStatCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}