import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../controllers/health_controller.dart';


class HealthSyncService {
  static final HealthSyncService instance = HealthSyncService._();
  final _client = Supabase.instance.client;

  HealthSyncService._();

  Future<bool> hasTodayRecord() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return false;
    try {
      final today = DateTime.now().toIso8601String().split('T').first;
      final response = await _client
          .from('daily_health_records')
          .select('id')
          .eq('user_id', userId)
          .eq('record_date', today)
          .maybeSingle();
      return response != null;
    } catch (e) {
      debugPrint('[HealthSyncService] hasTodayRecord error: $e');
      return false;
    }
  }

  Future<bool> syncTodayRecord({
    required int steps,
    required int stepsGoal,
    required int water,
    required int waterGoal,
    required double sleepHours,
    required double sleepGoal,
    required int heartRate,
    required int calories,
    required int caloriesGoal,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return false;
    try {
      final today = DateTime.now().toIso8601String().split('T').first;
      await _client.from('daily_health_records').upsert({
        'user_id': userId,
        'record_date': today,
        'steps': steps,
        'steps_goal': stepsGoal,
        'water': water,
        'water_goal': waterGoal,
        'sleep_hours': sleepHours,
        'sleep_goal': sleepGoal,
        'heart_rate': heartRate,
        'calories': calories,
        'calories_goal': caloriesGoal,
      });
      debugPrint('[HealthSyncService] sync success');
      return true;
    } catch (e) {
      debugPrint('[HealthSyncService] sync error: $e');
      return false;
    }
  }

  Future<bool> smartSync({bool force = false}) async {
    try {
      if (!Get.isRegistered<HealthController>()) {
        debugPrint('[HealthSyncService] HealthController not registered');
        return false;
      }
      final healthController = Get.find<HealthController>();
      

      final steps = healthController.steps;
      final water = healthController.water;
      final sleepHours = healthController.sleepHours;
      final heartRate = healthController.heartRate;
      final calories = healthController.calories;

      if (!force && steps == 0 && water == 0 && sleepHours == 0 && heartRate == 0 && calories == 0) {
        debugPrint('[HealthSyncService] all zeros, skip sync');
        return false;
      }

      return await syncTodayRecord(
        steps: steps,
        stepsGoal: healthController.stepsGoal,
        water: water,
        waterGoal: healthController.waterGoal,
        sleepHours: sleepHours,
        sleepGoal: healthController.sleepGoal,
        heartRate: heartRate,
        calories: calories,
        caloriesGoal: 2200,
      );
    } catch (e) {
      debugPrint('[HealthSyncService] smartSync error: $e');
      return false;
    }
  }
}