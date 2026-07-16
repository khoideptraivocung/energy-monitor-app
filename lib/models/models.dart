import 'dart:math';

class PzemData {
  final double voltage;
  final double current;
  final double power;
  final double frequency;
  final double energy;
  final double energyKwh;
  final double powerFactor;
  final DateTime lastUpdate;

  PzemData({
    required this.voltage,
    required this.current,
    required this.power,
    required this.frequency,
    required this.energy,
    required this.energyKwh,
    required this.powerFactor,
    required this.lastUpdate,
  });

  double get phaseAngle {
    // Góc lệch pha (phi) = acos(PF)
    // Chuyển đổi từ radian sang độ: radian * 180 / pi
    if (powerFactor < 0 || powerFactor > 1) return 0.0;
    return acos(powerFactor) * 180 / pi;
  }

  String get loadType {
    if (current < 0.05) return 'Không Tải';

    // 1. Tải thuần trở (Sinh nhiệt công suất lớn)
    if (powerFactor >= 0.97 && power > 100) {
      return 'Thiết Bị Sinh Nhiệt'; // Ấm siêu tốc, nồi cơm, bàn là...
    }

    // 2. Thiết bị điện tử công suất nhỏ (Nguồn xung không có PFC)
    if (powerFactor < 0.65 && power < 30) {
      return 'Đèn Học / Sạc ĐT'; // Đèn LED, sạc điện thoại, router...
    }

    // 3. Tải cảm động cơ
    if (powerFactor >= 0.70 && powerFactor <= 0.88 && power >= 30) {
      return 'Quạt Máy / Động Cơ';
    }

    // Mặc định nếu không rơi vào các trường hợp trên
    if (powerFactor >= 0.95) return 'Tải trở (Resistive)';
    return 'Tải cảm (Inductive)';
  }

  String get loadDescription {
    if (current < 0.05) return 'Thiết bị đang tắt hoặc ở chế độ chờ.';
    
    if (powerFactor >= 0.97 && power > 100) {
      return 'Các thiết bị tiêu thụ năng lượng lớn để tạo nhiệt như ấm siêu tốc, bàn là, nồi cơm.';
    }
    
    if (powerFactor < 0.65 && power < 30) {
      return 'Thiết bị công suất thấp sử dụng nguồn xung như đèn LED, sạc điện thoại, modem wifi.';
    }
    
    if (powerFactor >= 0.70 && powerFactor <= 0.88 && power >= 30) {
      return 'Thiết bị có động cơ quay như quạt máy, máy bơm công suất nhỏ.';
    }

    if (powerFactor >= 0.95) return 'Các thiết bị có đặc tính thuần trở.';
    return 'Các thiết bị có thành phần cuộn dây hoặc động cơ.';
  }

  factory PzemData.fromMap(Map<dynamic, dynamic> map) {
    return PzemData(
      voltage: (map['Voltage'] ?? 0.0).toDouble(),
      current: (map['Current'] ?? 0.0).toDouble(),
      power: (map['Power'] ?? 0.0).toDouble(),
      frequency: (map['Frequency'] ?? 0.0).toDouble(),
      energy: (map['Energy'] ?? 0.0).toDouble(),
      energyKwh: (map['EnergyKwh'] ?? 0.0).toDouble(),
      powerFactor: (map['PowerFactor'] ?? 0.0).toDouble(),
      lastUpdate: DateTime.now(),
    );
  }

  factory PzemData.empty() {
    return PzemData(
      voltage: 0.0,
      current: 0.0,
      power: 0.0,
      frequency: 0.0,
      energy: 0.0,
      energyKwh: 0.0,
      powerFactor: 0.0,
      lastUpdate: DateTime.now(),
    );
  }
}

class ControlData {
  final int relay;
  final int resetEnergy;

  ControlData({
    required this.relay,
    required this.resetEnergy,
  });

  factory ControlData.fromMap(Map<dynamic, dynamic> map) {
    return ControlData(
      relay: map['Relay'] ?? 0,
      resetEnergy: map['ResetEnergy'] ?? 0,
    );
  }

  factory ControlData.empty() {
    return ControlData(relay: 0, resetEnergy: 0);
  }
}
