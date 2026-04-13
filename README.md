# HabitSnap

Ứng dụng theo dõi thói quen cá nhân, giúp xây dựng thói quen tốt mỗi ngày.

## Tính năng chính

### 📸 Khoảnh Khắc (Moments)
Chụp lại khoảnh khắc hoàn thành thói quen như một bộ sưu tập ảnh riêng, lưu giữ kỷ niệm đáng nhớ.

### ✨ Spark Character
Nhân vật Spark tự động phát triển theo thói quen hoàn thành. 5 giai đoạn phát triển: 🥚 Trứng → 🐣 Nở → 🐥 Con non → 🦅 Trưởng thành → 🌟 Huyền thoại.

### 🎯 Thuật Toán Tha Thứ
Hệ thống chấm điểm thông minh với thuật toán tha thứ — không phạt nặng khi bỏ lỡ, khuyến khích quay lại thay vì từ bỏ.

### 🎮 Gamification
- Hệ thống XP & Level với nhiều cấp bậc
- Huy hiệu (Badges) với nhiều thành tựu khác nhau
- Thử thách hàng tuần
- Confetti & Level Up celebration
- Bảo vệ Streak với Streak Freeze

### 📊 Theo dõi & Phân tích
- Biểu đồ tiến độ hàng ngày
- Lịch hoàn thành thói quen
- Streak tracking
- Tỷ lệ hoàn thành

### 🎨 Giao diện
- Thiết kế hiện đại, tối giản
- Hỗ trợ Dark Mode
- Animations mượt mà

## Công nghệ sử dụng

- **Flutter** - Cross-platform UI framework
- **GetX** - State management & navigation
- **Hive** - Local NoSQL database
- **flutter_animate** - Smooth animations
- **confetti** - Celebration effects
- **image_picker** - Camera & gallery access

## Cài đặt

### Yêu cầu
- Flutter SDK >= 3.0
- Dart SDK >= 3.0
- Android SDK / Xcode

### Các bước

1. Clone repository:
```bash
git clone <repo-url>
cd habit_snap
```

2. Cài đặt dependencies:
```bash
flutter pub get
```

3. Chạy ứng dụng:
```bash
flutter run
```

4. Build APK:
```bash
flutter build apk --debug
```

## Cấu trúc dự án

```
lib/
├── main.dart                    # Entry point
├── core/
│   ├── constants/               # App constants (colors, dimens, gamification)
│   ├── services/                # Core services (gamification)
│   ├── theme/                  # Theme & extensions
│   └── widgets/                # Shared widgets
├── data/
│   ├── models/                 # Hive data models
│   └── services/               # Data services (database, notification, spark, moments, habit score)
├── controllers/                # App controllers
├── modules/
│   ├── home/                   # Home screen
│   ├── onboarding/             # Onboarding flow
│   ├── moments/                # Moments capture & gallery
│   ├── spark/                  # Spark character
│   ├── gamification/           # Gamification dashboard
│   ├── stats/                  # Statistics
│   ├── calendar/               # Calendar view
│   └── settings/               # Settings
└── routes/                     # Navigation routes
```

## License

MIT License
