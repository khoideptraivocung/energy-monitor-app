# Giám Sát Năng Lượng Điện 1 Pha (Energy Monitor App)

Ứng dụng Flutter giám sát các thông số điện năng thời gian thực từ cảm biến PZEM-004T qua Firebase.

## Tính năng chính
- **Giám sát thời gian thực:** Điện áp (V), Dòng điện (A), Công suất (W), Tần số (Hz), Hệ số công suất (PF), Góc pha.
- **Tính toán năng lượng:** Theo dõi điện năng tiêu thụ (Wh/kWh) và dự toán tiền điện theo giá cấu hình.
- **Nhận diện loại tải:** Tự động phân loại tải (Tải trở, Tải cảm, Thiết bị sinh nhiệt, Đèn học/Sạc ĐT) dựa trên đặc tính PF và Công suất.
- **Điều khiển:** Bật/tắt tải từ xa và reset bộ đếm năng lượng.
- **Biểu đồ:** Hiển thị biểu đồ biến thiên các chỉ số theo thời gian thực.
- **Phân tích:** Dự đoán tiêu thụ hàng ngày, hàng tháng, hàng năm.
- **Giao diện:** Hỗ trợ Tiếng Việt và Chế độ tối (Dark Mode).

## Hướng dẫn cài đặt và chạy dự án

### 1. Yêu cầu hệ thống
- Đã cài đặt **Flutter SDK** (phiên bản mới nhất khuyên dùng).
- Đã cài đặt **Android Studio** hoặc **VS Code**.
- Đã cấu hình máy ảo Android hoặc thiết bị thật.

### 2. Tải mã nguồn
```bash
git clone https://github.com/khoideptraivocung/energy-monitor-app.git
cd energy-monitor-app
```

### 3. Cài đặt thư viện
Chạy lệnh sau trong thư mục gốc của dự án:
```bash
flutter pub get
```

### 4. Cấu hình Firebase (Nếu chạy bản clone riêng)
Dự án đã bao gồm file cấu hình Firebase mẫu. Nếu bạn muốn sử dụng Firebase của riêng mình:
- Tạo project trên [Firebase Console](https://console.firebase.google.com/).
- Thêm ứng dụng Android/iOS.
- Tải file `google-services.json` (cho Android) vào thư mục `android/app/`.
- Tải file `GoogleService-Info.plist` (cho iOS) vào thư mục `ios/Runner/`.
- Bật **Realtime Database** và cấu hình các node: `PZEM` (chứa các key: `Voltage`, `Current`, `Power`, `Frequency`, `Energy`, `EnergyKwh`, `PowerFactor`) và `Control` (chứa: `Relay`, `ResetEnergy`).

### 5. Chạy ứng dụng
Mở terminal và chạy:
```bash
flutter run
```
Hoặc nhấn **F5** (trong VS Code) / nút **Run** (trong Android Studio).

## Cấu trúc thư mục chính
- `lib/models/`: Định nghĩa các lớp dữ liệu và logic nhận diện tải.
- `lib/services/`: Các dịch vụ kết nối Firebase, Auth và Xuất dữ liệu.
- `lib/providers/`: Quản lý trạng thái ứng dụng bằng Riverpod.
- `lib/screens/`: Giao diện các màn hình (Dashboard, Analytics, Charts, Settings, Auth).
- `lib/theme/`: Cấu hình màu sắc và chủ đề ứng dụng.

## Liên hệ
- Tác giả: khoideptraivocung
- Email: khoihai123456@gmail.com
- Dự án: Giám Sát Năng Lượng Điện 1 Pha - University Engineering Project
