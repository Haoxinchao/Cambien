import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
// Chúng ta vẫn import để dùng cho Mobile thật, nhưng Web sẽ dùng class riêng
import 'package:sensors_plus/sensors_plus.dart';

// --- TẠO CLASS GIẢ LẬP RIÊNG (Để tránh lỗi thư viện) ---
class FakeEvent {
  final double x;
  final double y;
  final double z;
  FakeEvent(this.x, this.y, this.z);
}

class MotionTracker extends StatefulWidget {
  const MotionTracker({super.key});

  @override
  State<MotionTracker> createState() => _MotionTrackerState();
}

class _MotionTrackerState extends State<MotionTracker> {
  int _shakeCount = 0;
  Color _bgColor = Colors.blueGrey;

  // Stream trả về kiểu dynamic (chấp nhận cả Thật và Giả)
  Stream<dynamic> getStream() {
    if (kIsWeb) {
      // WEB: Trả về FakeEvent (Class mình tự tạo, không bao giờ lỗi)
      return Stream.periodic(const Duration(milliseconds: 200), (_) {
        double val = Random().nextDouble() * 20.0;
        return FakeEvent(val, val, val);
      });
    }
    // MOBILE: Trả về dữ liệu thật từ cảm biến
    return userAccelerometerEventStream();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(title: const Text("Bài 1: Motion Tracker")),
      body: StreamBuilder<dynamic>(
        // Chấp nhận mọi kiểu dữ liệu
        stream: getStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: Text(
                "Đang khởi tạo...",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          double acceleration = 0.0;
          final data = snapshot.data;

          // Xử lý dữ liệu tùy theo Web hay Mobile
          if (data is FakeEvent) {
            // Nếu là Web (FakeEvent)
            acceleration = sqrt(
              data.x * data.x + data.y * data.y + data.z * data.z,
            );
          } else if (data is UserAccelerometerEvent) {
            // Nếu là Mobile (UserAccelerometerEvent)
            acceleration = sqrt(
              data.x * data.x + data.y * data.y + data.z * data.z,
            );
          }

          // Logic đếm số
          if (acceleration > 10.0) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _shakeCount++;
                  _bgColor = Colors
                      .primaries[Random().nextInt(Colors.primaries.length)];
                });
              }
            });
          }

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.vibration, size: 80, color: Colors.white),
                const SizedBox(height: 20),
                Text(
                  "SHAKE COUNT: $_shakeCount",
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "Gia tốc giả lập:\n${acceleration.toStringAsFixed(2)} m/s²",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 40),
                if (kIsWeb)
                  const Text(
                    "(Chế độ Giả lập an toàn)",
                    style: TextStyle(color: Colors.yellowAccent),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
