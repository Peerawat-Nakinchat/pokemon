import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/api_client.dart';

part 'battle_repository.g.dart';

class BattleRepository {
  final Dio _dio;
  
  BattleRepository(this._dio);

  // 1. ส่งทีมเรา 3 ตัวไปสร้างห้อง และรับข้อมูลทีมศัตรูที่ Backend สุ่มมาให้
  Future<Map<String, dynamic>> startBattle(List<int> playerTeam) async {
    final response = await _dio.post('/battles/start', data: {
      'playerTeam': playerTeam,
    });
    
    // รีเทิร์นข้อมูลห้องและทีมศัตรูออกมา เช่น { "battleId": "...", "enemyTeam": [1, 4, 7] }
    return response.data['data']; 
  }

  // 2. ส่งผลแพ้ชนะและประวัติการต่อสู้ทั้งหมดกลับไปเซฟที่ Backend ทีเดียวตอนสู้จบ
  Future<void> finishBattle({
    required String battleId,
    required String status, // 'WON', 'LOST', หรือ 'FLED'
    required List<Map<String, dynamic>> events, // ประวัติ log การโจมตี
  }) async {
    await _dio.post('/battles/$battleId/finish', data: {
      'status': status,
      'events': events,
    });
  }
}

@riverpod
BattleRepository battleRepository(BattleRepositoryRef ref) {
  return BattleRepository(ref.watch(dioProvider));
}