/// 健康数据类型枚举
enum HealthDataType {
  steps,
  water,
  sleep,
  heartRate,
  calories,
}

/// 每日健康数据模型
class DailyHealthData {
  final DateTime date;
  final int steps;
  final int stepsGoal;
  final int water; // 杯数
  final int waterGoal;
  final double sleepHours;
  final double sleepGoal;
  final int heartRate;
  final int calories;
  final int caloriesGoal;

  DailyHealthData({
    required this.date,
    this.steps = 0,
    this.stepsGoal = 10000,
    this.water = 0,
    this.waterGoal = 8,
    this.sleepHours = 0,
    this.sleepGoal = 8,
    this.heartRate = 0,  // 新用户初始为0
    this.calories = 0,
    this.caloriesGoal = 2000,
  });

  /// 步数完成百分比
  double get stepsProgress => steps / stepsGoal;

  /// 饮水完成百分比
  double get waterProgress => water / waterGoal;

  /// 睡眠完成百分比
  double get sleepProgress => sleepHours / sleepGoal;

  /// 热量完成百分比
  double get caloriesProgress => calories / caloriesGoal;

  /// 是否达标
  bool get stepsAchieved => steps >= stepsGoal;
  bool get waterAchieved => water >= waterGoal;
  bool get sleepAchieved => sleepHours >= sleepGoal;
  bool get caloriesAchieved => calories >= caloriesGoal;

  /// 转为Map存储
  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'steps': steps,
        'stepsGoal': stepsGoal,
        'water': water,
        'waterGoal': waterGoal,
        'sleepHours': sleepHours,
        'sleepGoal': sleepGoal,
        'heartRate': heartRate,
        'calories': calories,
        'caloriesGoal': caloriesGoal,
      };

  /// 从Map创建
  factory DailyHealthData.fromJson(Map<String, dynamic> json) {
    return DailyHealthData(
      date: DateTime.parse(json['date']),
      steps: json['steps'] ?? 0,
      stepsGoal: json['stepsGoal'] ?? 10000,
      water: json['water'] ?? 0,
      waterGoal: json['waterGoal'] ?? 8,
      sleepHours: (json['sleepHours'] ?? 0).toDouble(),
      sleepGoal: (json['sleepGoal'] ?? 8).toDouble(),
      heartRate: json['heartRate'] ?? 0,
      calories: json['calories'] ?? 0,
      caloriesGoal: json['caloriesGoal'] ?? 2000,
    );
  }

  /// 创建今日默认数据
  factory DailyHealthData.today() {
    return DailyHealthData(date: DateTime.now());
  }

  /// 复制并更新
  DailyHealthData copyWith({
    int? steps,
    int? stepsGoal,
    int? water,
    int? waterGoal,
    double? sleepHours,
    double? sleepGoal,
    int? heartRate,
    int? calories,
    int? caloriesGoal,
  }) {
    return DailyHealthData(
      date: date,
      steps: steps ?? this.steps,
      stepsGoal: stepsGoal ?? this.stepsGoal,
      water: water ?? this.water,
      waterGoal: waterGoal ?? this.waterGoal,
      sleepHours: sleepHours ?? this.sleepHours,
      sleepGoal: sleepGoal ?? this.sleepGoal,
      heartRate: heartRate ?? this.heartRate,
      calories: calories ?? this.calories,
      caloriesGoal: caloriesGoal ?? this.caloriesGoal,
    );
  }
}

/// 用户健康目标设置
class HealthGoals {
  final int stepsGoal;
  final int waterGoal;
  final double sleepGoal;
  final int caloriesGoal;

  HealthGoals({
    this.stepsGoal = 10000,
    this.waterGoal = 8,
    this.sleepGoal = 8.0,
    this.caloriesGoal = 2000,
  });

  Map<String, dynamic> toJson() => {
        'stepsGoal': stepsGoal,
        'waterGoal': waterGoal,
        'sleepGoal': sleepGoal,
        'caloriesGoal': caloriesGoal,
      };

  factory HealthGoals.fromJson(Map<String, dynamic> json) {
    return HealthGoals(
      stepsGoal: json['stepsGoal'] ?? 10000,
      waterGoal: json['waterGoal'] ?? 8,
      sleepGoal: (json['sleepGoal'] ?? 8).toDouble(),
      caloriesGoal: json['caloriesGoal'] ?? 2000,
    );
  }

  HealthGoals copyWith({
    int? stepsGoal,
    int? waterGoal,
    double? sleepGoal,
    int? caloriesGoal,
  }) {
    return HealthGoals(
      stepsGoal: stepsGoal ?? this.stepsGoal,
      waterGoal: waterGoal ?? this.waterGoal,
      sleepGoal: sleepGoal ?? this.sleepGoal,
      caloriesGoal: caloriesGoal ?? this.caloriesGoal,
    );
  }
}
