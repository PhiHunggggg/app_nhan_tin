import 'package:flutter/material.dart';

class AppConstants {
  // URL Socket Server (dùng cho Android emulator thì dùng 10.0.2.2)
  static const String socketServerUrl = 'http://10.0.2.2:3000';

  // Tên bảng SQLite
  static const String messageTable = 'messages';

  // Màu chủ đạo của ứng dụng
  static const Color primaryColor = Color(0xFF0066CC);

  // ID giả lập cho người dùng hiện tại (tạm thời)
  static const String mockCurrentUserId = 'user123';

  // ID người nhận mặc định để test
  static const String mockReceiverId = 'user456';

  // Định dạng thời gian tin nhắn
  static const String timeFormat = 'HH:mm';

  // Kiểu tin nhắn
  static const String typeText = 'text';
  static const String typeImage = 'image';
}
