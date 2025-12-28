import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart'; // Để kiểm tra Web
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

  void _startListening() {
    // 1. NẾU LÀ WEB: Chạy chế độ giả lập (Fake Data)
    if (kIsWeb) {
      // Cứ 2 giây lại đổi độ sáng 1 lần
      _subscription =
          Stream.periodic(const Duration(seconds: 2), (_) {
            // Random từ 0 đến 800 (để có lúc tối, lúc sáng)
            return Random().nextInt(800);
          }).listen((fakeLux) {
            if (mounted) {
              setState(() => _luxValue = fakeLux);
            }
          });
      return; // Dừng hàm, không chạy đoạn code mobile bên dưới
    }

    // 2. NẾU LÀ MOBILE: Dùng cảm biến thật
    // Bọc try-catch để lỡ thư viện lỗi cũng không chết app
    try {
      LightSensor.hasSensor().then((hasSensor) {
        if (hasSensor) {
          _subscription = LightSensor.luxStream().listen((lux) {
            if (mounted) setState(() => _luxValue = lux);
          });
        }
      });
    } catch (e) {
      print("Lỗi cảm biến: $e");
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  String getLightStatus(int lux) {
    if (lux < 50) return "TỐI OM (Phòng kín)";
    if (lux < 400) return "SÁNG VỪA (Trong nhà)";
    return "RẤT SÁNG (Ngoài trời)";
  }

  @override
  Widget build(BuildContext context) {
    // Nếu Lux < 100 thì coi là tối (Dark Mode)
    final bool isDark = _luxValue < 100;

    return Scaffold(
      // Đổi màu nền: Đen nếu tối, Trắng nếu sáng
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(title: const Text("Bài 3: Light Meter")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Đổi màu Icon bóng đèn
            Icon(
              Icons.lightbulb,
              size: 100,
              color: isDark ? Colors.grey : Colors.orangeAccent,
            ),
            const SizedBox(height: 20),

            Text(
              "$_luxValue LUX",
              style: TextStyle(
                fontSize: 60,
                fontWeight: FontWeight.bold,
                // Đổi màu chữ tương phản với nền
                color: isDark ? Colors.white : Colors.black,
              ),
            ),

            Text(
              getLightStatus(_luxValue),
              style: TextStyle(
                fontSize: 24,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),

            const SizedBox(height: 50),
            if (kIsWeb)
              const Text(
                "(Đang giả lập ánh sáng thay đổi)",
                style: TextStyle(
                  color: Colors.blue,
                  fontStyle: FontStyle.italic,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
