import 'package:flutter/foundation.dart'; // 👈 เพิ่มบรรทัดนี้สำหรับ debugPrint
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/battle_repository.dart';
import '../domain/battle_state.dart';
import '../../pokemon/domain/pokemon_model.dart'; 

part 'battle_controller.g.dart';

@riverpod
class BattleController extends _$BattleController {
  @override
  BattleState build() {
    return BattleState(status: 'LOADING');
  }

  Future<void> initBattle(List<PokemonModel> mySelectedTeam) async {
    try {
      final repo = ref.read(battleRepositoryProvider);
      
      final playerTeamIds = mySelectedTeam.map((p) => p.id).toList();
      final responseData = await repo.startBattle(playerTeamIds);

      final enemyList = (responseData['enemyTeam'] as List)
          .map((json) => PokemonModel.fromJson(json))
          .toList();

      // 🛠 แก้ไขการเรียกใช้ .hp โดยใส่ ?. และ fallback value (เช่น 50)
      final playerFighters = mySelectedTeam.map((p) => BattlePokemon(
        pokemon: p, 
        maxHp: (p.stats?.hp ?? 50) * 3, 
        currentHp: (p.stats?.hp ?? 50) * 3,
      )).toList();

      final enemyFighters = enemyList.map((p) => BattlePokemon(
        pokemon: p, 
        maxHp: (p.stats?.hp ?? 50) * 3, 
        currentHp: (p.stats?.hp ?? 50) * 3,
      )).toList();

      state = state.copyWith(
        battleId: responseData['battleId'],
        playerTeam: playerFighters,
        enemyTeam: enemyFighters,
        status: 'ONGOING',
      );

    } catch (e) {
      state = state.copyWith(status: 'ERROR');
      // 🛠 เปลี่ยนจาก print เป็น debugPrint
      debugPrint('Error starting battle: $e');
    }
  }

  Future<void> attack() async {
    if (state.status != 'ONGOING' || !state.isPlayerTurn) return;

    // ล็อกปุ่มโจมตีก่อนเพื่อกันผู้เล่นกดรัวๆ
    state = state.copyWith(isPlayerTurn: false);

    // ดึงข้อมูลตัวที่กำลังสู้กันอยู่
    var playerTeam = List<BattlePokemon>.from(state.playerTeam);
    var enemyTeam = List<BattlePokemon>.from(state.enemyTeam);
    
    final activePlayer = playerTeam[state.activePlayerIndex];
    final activeEnemy = enemyTeam[state.activeEnemyIndex];

    // ⚔️ เทิร์นของผู้เล่น: คำนวณดาเมจพื้นฐานอย่างง่าย
    final pAtk = activePlayer.pokemon.stats?.attack ?? 40;
    final eDef = activeEnemy.pokemon.stats?.defense ?? 40;
    int dmgToEnemy = ((pAtk * 10) ~/ eDef) % 20 + 15; 

    final newEnemyHp = (activeEnemy.currentHp - dmgToEnemy).clamp(0, activeEnemy.maxHp);
    enemyTeam[state.activeEnemyIndex] = activeEnemy.copyWith(currentHp: newEnemyHp);

    // บันทึก Log เทิร์นของเรา
    final List<Map<String, dynamic>> updatedLogs = List.from(state.logs);
    updatedLogs.add({
      'turnNumber': state.turnNumber,
      'description': '${activePlayer.pokemon.name.toUpperCase()} dealt $dmgToEnemy damage to ${activeEnemy.pokemon.name.toUpperCase()}!',
      'damageDealt': dmgToEnemy,
    });

    state = state.copyWith(
      enemyTeam: enemyTeam,
      logs: updatedLogs,
    );

    // ตรวจสอบ: บอทตายหรือยัง?
    if (newEnemyHp <= 0) {
      updatedLogs.add({
        'turnNumber': state.turnNumber,
        'description': 'Enemy ${activeEnemy.pokemon.name.toUpperCase()} fainted!',
      });
      
      if (state.activeEnemyIndex < 2) {
        // ศัตรูตัวถัดไปลงสนาม!
        state = state.copyWith(
          activeEnemyIndex: state.activeEnemyIndex + 1,
          isPlayerTurn: true, // ตัวใหม่ลงมาให้เราอัดต่อได้เลย
          turnNumber: state.turnNumber + 1,
          logs: updatedLogs,
        );
        return;
      } else {
        // ตายครบ 3 ตัว = เราชนะ! สั่งอัปเดตและยิงจบเกมไปเซฟหลังบ้านทันที
        await _endBattle('WON', updatedLogs);
        return;
      }
    }

    // 🤖 เทิร์นของบอท (คิดแบบดีเลย์สั้นๆ 1 วินาทีให้สมจริง)
    await Future.delayed(const Duration(seconds: 1));
    _executeEnemyTurn(playerTeam, enemyTeam, updatedLogs);
  }

  void _executeEnemyTurn(List<BattlePokemon> playerTeam, List<BattlePokemon> enemyTeam, List<Map<String, dynamic>> currentLogs) async {
    final activePlayer = playerTeam[state.activePlayerIndex];
    final activeEnemy = enemyTeam[state.activeEnemyIndex];

    final eAtk = activeEnemy.pokemon.stats?.attack ?? 40;
    final pDef = activePlayer.pokemon.stats?.defense ?? 40;
    int dmgToPlayer = ((eAtk * 10) ~/ pDef) % 15 + 10;

    final newPlayerHp = (activePlayer.currentHp - dmgToPlayer).clamp(0, activePlayer.maxHp);
    playerTeam[state.activePlayerIndex] = activePlayer.copyWith(currentHp: newPlayerHp);

    currentLogs.add({
      'turnNumber': state.turnNumber,
      'description': 'Wild ${activeEnemy.pokemon.name.toUpperCase()} countered with $dmgToPlayer damage!',
      'damageDealt': dmgToPlayer,
    });

    state = state.copyWith(
      playerTeam: playerTeam,
      logs: currentLogs,
    );

    // ตรวจสอบ: เราตายหรือยัง?
    if (newPlayerHp <= 0) {
      currentLogs.add({
        'turnNumber': state.turnNumber,
        'description': 'Your ${activePlayer.pokemon.name.toUpperCase()} fainted!',
      });

      if (state.activePlayerIndex < 2) {
        // ส่งตัวถัดไปในทีมของเราลงมาสู้แทน
        state = state.copyWith(
          activePlayerIndex: state.activePlayerIndex + 1,
          isPlayerTurn: true, // ตัวใหม่ลงมาได้เริ่มก่อน
          turnNumber: state.turnNumber + 1,
          logs: currentLogs,
        );
      } else {
        // ตายเรียบครบ 3 ตัว = แพ้
        await _endBattle('LOST', currentLogs);
      }
    } else {
      // ไม่มีใครตาย ลุยรอบถัดไป คืนสิทธิ์ให้ผู้เล่นกด Fight ต่อ
      state = state.copyWith(
        isPlayerTurn: true,
        turnNumber: state.turnNumber + 1,
      );
    }
  }

  // ส่งข้อมูลสรุปแมตช์ทั้งหมดไป Bulk Insert บันทึกที่หลังบ้านรอบเดียวตอนจบเกม
  Future<void> _endBattle(String finalStatus, List<Map<String, dynamic>> finalLogs) async {
    try {
      await ref.read(battleRepositoryProvider).finishBattle(
        battleId: state.battleId,
        status: finalStatus,
        events: finalLogs,
      );
      state = state.copyWith(status: finalStatus);
    } catch (e) {
      state = state.copyWith(status: 'ERROR');
      debugPrint('Error finishing battle: $e');
    }
  }
}