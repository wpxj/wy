/// 体重数据类型枚举
enum WeightDataType {
  weight,
  bmi,
  bodyFat,
}

/// 体重记录数据模型
class WeightRecord {
  final DateTime date;
  final double weight; // kg
  final double? height; // cm (用于BMI计算)
  final double? bodyFat; // 体脂率 %
  final String? note;

  WeightRecord({
    required this.date,
    required this.weight,
    this.height,
    this.bodyFat,
    this.note,
  });

  /// 计算BMI指数
  double? get bmi {
    if (height == null || height! <= 0) return null;
    final heightInMeter = height! / 100;
    return weight / (heightInMeter * heightInMeter);
  }

  /// BMI分类
  String get bmiCategory {
    final bmiValue = bmi;
    if (bmiValue == null) return '未知';
    if (bmiValue < 18.5) return '偏瘦';
    if (bmiValue < 24) return '正常';
    if (bmiValue < 28) return '偏胖';
    return '肥胖';
  }

  /// 获取BMI分类颜色
  String get bmiCategoryColor {
    final bmiValue = bmi;
    if (bmiValue == null) return 'grey';
    if (bmiValue < 18.5) return 'blue';
    if (bmiValue < 24) return 'green';
    if (bmiValue < 28) return 'orange';
    return 'red';
  }

  /// 转为Map存储
  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'weight': weight,
        'height': height,
        'bodyFat': bodyFat,
        'note': note,
      };

  /// 从Map创建
  factory WeightRecord.fromJson(Map<String, dynamic> json) {
    return WeightRecord(
      date: DateTime.parse(json['date']),
      weight: (json['weight'] ?? 0).toDouble(),
      height: json['height']?.toDouble(),
      bodyFat: json['bodyFat']?.toDouble(),
      note: json['note'],
    );
  }

  /// 复制并更新
  WeightRecord copyWith({
    DateTime? date,
    double? weight,
    double? height,
    double? bodyFat,
    String? note,
  }) {
    return WeightRecord(
      date: date ?? this.date,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      bodyFat: bodyFat ?? this.bodyFat,
      note: note ?? this.note,
    );
  }
}

/// 体重目标设置
class WeightGoal {
  final double targetWeight; // 目标体重 kg
  final double currentWeight; // 当前体重 kg
  final double? startWeight; // 起始体重 kg
  final DateTime? startDate;

  WeightGoal({
    required this.targetWeight,
    required this.currentWeight,
    this.startWeight,
    this.startDate,
  });

  /// 剩余体重
  double get remainingWeight {
    if (currentWeight > targetWeight) {
      return currentWeight - targetWeight; // 减重目标
    } else {
      return targetWeight - currentWeight; // 增重目标
    }
  }

  /// 进度百分比
  double get progress {
    if (startWeight == null) return 0;
    final totalChange = (startWeight! - targetWeight).abs();
    if (totalChange == 0) return 1;
    final currentChange = (startWeight! - currentWeight).abs();
    return (currentChange / totalChange).clamp(0.0, 1.0);
  }

  /// 是否达标
  bool get isAchieved {
    return (currentWeight - targetWeight).abs() < 0.5;
  }

  Map<String, dynamic> toJson() => {
        'targetWeight': targetWeight,
        'currentWeight': currentWeight,
        'startWeight': startWeight,
        'startDate': startDate?.toIso8601String(),
      };

  factory WeightGoal.fromJson(Map<String, dynamic> json) {
    return WeightGoal(
      targetWeight: (json['targetWeight'] ?? 60).toDouble(),
      currentWeight: (json['currentWeight'] ?? 60).toDouble(),
      startWeight: json['startWeight']?.toDouble(),
      startDate:
          json['startDate'] != null ? DateTime.parse(json['startDate']) : null,
    );
  }

  WeightGoal copyWith({
    double? targetWeight,
    double? currentWeight,
    double? startWeight,
    DateTime? startDate,
  }) {
    return WeightGoal(
      targetWeight: targetWeight ?? this.targetWeight,
      currentWeight: currentWeight ?? this.currentWeight,
      startWeight: startWeight ?? this.startWeight,
      startDate: startDate ?? this.startDate,
    );
  }
}
