import 'dart:convert';
import 'package:http/http.dart' as http;

/// 豆包AI服务 - 通过火山引擎API调用豆包模型
/// 日常化健康分析助手
/// API Key 配置在服务端，请联系开发者配置
class DoubaoService {
  static DoubaoService get instance => _instance ??= DoubaoService._();
  static DoubaoService? _instance;

  DoubaoService._();

  static const String _baseUrl = 'https://ark.cn-beijing.volces.com/api/v3';

  // ========== 开发者配置区 ==========
  // 请填写你的火山引擎 API 密钥和端点 ID
  // 
  // 获取方式：
  // 1. 登录 https://console.volcengine.com/ark
  // 2. 创建 Endpoint，获取 ARK_API_KEY
  // 3. 部署豆包模型，获得 Endpoint ID（如 ep-20260512132923-7n7kp）
  // =================================
  
  String get _apiKey => 'ark-95ba3d5f-676b-4240-af8d-39acfbeeb0cf-67856';
  String get _endpointId => 'ep-20260512132923-7n7kp';

  /// 检查是否已配置
  bool get isConfigured => _apiKey.isNotEmpty && !_apiKey.contains('替换为你的');

  /// 检查API余额是否充足
  Future<bool> checkBalance() async {
    if (!isConfigured) return false;
    
    try {
      final url = Uri.parse('$_baseUrl/chat/completions');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': _endpointId,
          'messages': [
            {'role': 'user', 'content': 'ping'}
          ],
          'max_tokens': 1,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// 每日健康分析（日常化风格）
  Future<String> analyzeDailyHealth({
    required int steps,
    required int stepsGoal,
    required int water,
    required int waterGoal,
    required double sleepHours,
    required double sleepGoal,
    int? calories,
    int? heartRate,
    String? date,
  }) async {
    if (!isConfigured) {
      return _generateLocalAnalysis(
        steps: steps,
        stepsGoal: stepsGoal,
        water: water,
        waterGoal: waterGoal,
        sleepHours: sleepHours,
        sleepGoal: sleepGoal,
        calories: calories,
        heartRate: heartRate,
        isDaily: true,
      );
    }

    try {
      final prompt = _buildDailyPrompt(
        steps: steps,
        stepsGoal: stepsGoal,
        water: water,
        waterGoal: waterGoal,
        sleepHours: sleepHours,
        sleepGoal: sleepGoal,
        calories: calories,
        heartRate: heartRate,
        date: date,
      );

      return await _callAPI(prompt);
    } catch (e) {
      // API调用失败时返回本地分析
      return _generateLocalAnalysis(
        steps: steps,
        stepsGoal: stepsGoal,
        water: water,
        waterGoal: waterGoal,
        sleepHours: sleepHours,
        sleepGoal: sleepGoal,
        calories: calories,
        heartRate: heartRate,
        isDaily: true,
      );
    }
  }

  /// 每周健康分析（日常化风格）
  Future<String> analyzeWeeklyHealth({
    required List<Map<String, dynamic>> dailyData,
    required Map<String, dynamic> weeklyStats,
  }) async {
    if (!isConfigured) {
      return _generateLocalAnalysis(
        steps: weeklyStats['avgSteps'] ?? 0,
        stepsGoal: 10000,
        water: weeklyStats['avgWater'] ?? 0,
        waterGoal: 8,
        sleepHours: (weeklyStats['avgSleep'] ?? 0).toDouble(),
        sleepGoal: 8,
        isDaily: false,
      );
    }

    try {
      final prompt = _buildWeeklyPrompt(dailyData: dailyData, weeklyStats: weeklyStats);
      return await _callAPI(prompt);
    } catch (e) {
      return _generateLocalAnalysis(
        steps: weeklyStats['avgSteps'] ?? 0,
        stepsGoal: 10000,
        water: weeklyStats['avgWater'] ?? 0,
        waterGoal: 8,
        sleepHours: (weeklyStats['avgSleep'] ?? 0).toDouble(),
        sleepGoal: 8,
        isDaily: false,
      );
    }
  }

  String _buildDailyPrompt({
    required int steps,
    required int stepsGoal,
    required int water,
    required int waterGoal,
    required double sleepHours,
    required double sleepGoal,
    int? calories,
    int? heartRate,
    String? date,
  }) {
    return '''
# 角色
你是一个温暖友好的健康小助手，名叫"豆包"。你会用轻松愉快的语言和用户聊天，给出健康建议。

# 风格要求
- 使用可爱的emoji（😊🌸💪🌿💧等）
- 语言温暖亲切，像朋友聊天
- 鼓励为主，积极正面
- 适当使用感叹号和波浪号
- 段落间有空行，易于阅读

# 今日健康数据
- 日期：${date ?? '今天'}
- 步数：$steps / $stepsGoal (${(steps / stepsGoal * 100).clamp(0, 100).toInt()}%)
- 饮水：$water / $waterGoal 杯
- 睡眠：${sleepHours.toStringAsFixed(1)} / ${sleepGoal.toStringAsFixed(1)} 小时
${calories != null ? '- 卡路里：$calories kcal' : ''}
${heartRate != null ? '- 心率：$heartRate bpm' : ''}

# 分析要求
1. 根据数据给出鼓励和肯定
2. 用轻松的方式指出可以改进的地方
3. 给出简单可行的健康小建议
4. 结尾表达关心和支持

请用温暖友好的风格回复：
''';
  }

  String _buildWeeklyPrompt({
    required List<Map<String, dynamic>> dailyData,
    required Map<String, dynamic> weeklyStats,
  }) {
    final avgSteps = weeklyStats['avgSteps'] ?? 0;
    final avgWater = weeklyStats['avgWater'] ?? 0;
    final avgSleep = weeklyStats['avgSleep'] ?? 0.0;
    final daysAchieved = weeklyStats['daysAchievedSteps'] ?? 0;

    return '''
# 角色
你是一个温暖友好的健康小助手，名叫"豆包"。你会用轻松愉快的语言和用户聊天，给出健康建议。

# 风格要求
- 使用可爱的emoji（🌈🎉💪✨🏃等）
- 语言温暖亲切，像朋友聊天
- 回顾一周表现，展望下周
- 鼓励为主，积极正面
- 适当使用感叹号和波浪号

# 本周健康数据
- 达标天数：$daysAchieved / 7 天
- 平均步数：$avgSteps 步
- 平均饮水量：$avgWater 杯
- 平均睡眠：${avgSleep.toStringAsFixed(1)} 小时

# 分析要求
1. 回顾本周表现，给予肯定
2. 分析数据变化趋势
3. 给出下周的小目标建议
4. 表达对用户的支持和鼓励

请用温暖友好的风格回复：
''';
  }

  Future<String> _callAPI(String prompt) async {
    if (!isConfigured) throw Exception('API未配置');

    final url = Uri.parse('$_baseUrl/chat/completions');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      },
      body: jsonEncode({
        'model': _endpointId,
        'messages': [
          {'role': 'user', 'content': prompt}
        ],
        'max_tokens': 500,
        'temperature': 0.8,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return data['choices'][0]['message']['content'] ?? '';
    } else if (response.statusCode == 402) {
      throw Exception('API余额不足');
    } else {
      throw Exception('API错误: ${response.statusCode}');
    }
  }

  /// 本地模拟分析（备用方案）
  String _generateLocalAnalysis({
    required int steps,
    required int stepsGoal,
    required int water,
    required int waterGoal,
    required double sleepHours,
    required double sleepGoal,
    int? calories,
    int? heartRate,
    bool isDaily = true,
  }) {
    final stepsPercent = (steps / stepsGoal * 100).clamp(0, 100).toInt();
    final waterPercent = (water / waterGoal * 100).clamp(0, 100).toInt();
    final sleepPercent = (sleepHours / sleepGoal * 100).clamp(0, 100).toInt();

    StringBuffer sb = StringBuffer();

    if (isDaily) {
      sb.writeln('🌸 今日健康小贴士 🌸');
      sb.writeln('');

      if (stepsPercent >= 100) {
        sb.writeln('💪 步数太棒啦！今天的运动量完美达标，继续保持哦～');
      } else if (stepsPercent >= 70) {
        sb.writeln('🚶 还差一点点就能达标啦，再走几步就能完成目标啦！');
      } else if (stepsPercent >= 50) {
        sb.writeln('🌿 今天也要加油呀！起来动一动，身体会更舒服的～');
      } else {
        sb.writeln('☀️ 今天的步数有点少呢，抽空站起来活动一下吧～');
      }

      if (waterPercent >= 100) {
        sb.writeln('💧 饮水任务完成！皮肤水当当的，感觉棒棒哒～');
      } else if (waterPercent >= 50) {
        sb.writeln('🥤 喝了一半的水啦，再补几杯会更健康哦～');
      } else {
        sb.writeln('🫗 记得多喝水呀，水是生命之源呢～');
      }

      if (sleepPercent >= 100) {
        sb.writeln('😴 睡眠满分！第二天一定精神满满～');
      } else if (sleepPercent >= 70) {
        sb.writeln('🌙 睡得还不错，明天继续保持好作息哦～');
      } else {
        sb.writeln('💤 早点休息吧，美容觉对皮肤可好了～');
      }

      if (heartRate != null && heartRate > 0) {
        if (heartRate >= 60 && heartRate <= 100) {
          sb.writeln('❤️ 心率正常，身体状态不错呢～');
        } else if (heartRate > 100) {
          sb.writeln('🏃 心率有点快，是不是刚运动完？休息一下会更好的～');
        } else {
          sb.writeln('😌 心率偏低，建议适当运动增强体质哦～');
        }
      }

      sb.writeln('');
      sb.writeln('✨ 保持好心情，每天都是美好的一天！');
    } else {
      // 周分析
      final achievedDays = steps >= stepsGoal ? 4 : 2; // 模拟值
      sb.writeln('🌈 本周健康回顾 🌈');
      sb.writeln('');

      if (achievedDays >= 5) {
        sb.writeln('🎉 太厉害啦！这周有好多天都达标了呢！');
      } else if (achievedDays >= 3) {
        sb.writeln('👍 还不错哦，这周表现还可以～');
      } else {
        sb.writeln('💪 下周要加油呀，这周还有进步空间的～');
      }

      if (steps >= 8000) {
        sb.writeln('🏃 步数很棒！继续保持哦～');
      } else if (steps >= 5000) {
        sb.writeln('🚶 还不错，再多走几步会更好～');
      }

      if (water >= 6) {
        sb.writeln('💧 喝水很积极，表扬一下～');
      } else {
        sb.writeln('🫗 下周记得多喝水哦～');
      }

      sb.writeln('');
      sb.writeln('💝 坚持就是胜利，下周一定会更好的！');
    }

    return sb.toString();
  }
}
