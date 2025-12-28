import 'package:flutter/material.dart';
// Đảm bảo file light_meter.dart nằm cùng thư mục lib với file này
import 'light_meter.dart'; 

void main() {
  // Đảm bảo các dịch vụ của Flutter được khởi tạo trước khi chạy app
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Light Sensor Pro',
      
      // Tắt nhãn "Debug" ở góc phải màn hình
      debugShowCheckedModeBanner: false,
      
      // Cấu hình giao diện (Theme)
      theme: ThemeData(
        useMaterial3: true,
        // Tông màu chủ đạo là màu vàng (tượng trưng cho ánh sáng)
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.amber,
          brightness: Brightness.light,
        ),
      ),
      
      // Giao diện chế độ tối (Dark Mode)
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.amber,
          brightness: Brightness.dark,
        ),
      ),

      // Chỉ định màn hình chính là LightMeter
      home: const LightMeter(),
    );
  }
}