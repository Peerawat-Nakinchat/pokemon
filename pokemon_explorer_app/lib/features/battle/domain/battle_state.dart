import '../../pokemon/domain/pokemon_model.dart'; // ปรับ path ให้ตรงกับของคุณ

// 1. คลาสสำหรับโปเกมอนที่กำลังสู้ (เอาไว้จำค่าเลือดที่ลดลง)
class BattlePokemon {
  final PokemonModel pokemon;
  final int maxHp;
  final int currentHp;

  BattlePokemon({
    required this.pokemon,
    required this.maxHp,
    required this.currentHp,
  });

  // ฟังก์ชันก๊อปปี้ตัวเองเพื่ออัปเดตเลือด (ลด HP)
  BattlePokemon copyWith({int? currentHp}) {
    return BattlePokemon(
      pokemon: pokemon,
      maxHp: maxHp,
      currentHp: currentHp ?? this.currentHp,
    );
  }
}

// 2. คลาสเก็บสถานะทั้งกระดานของการต่อสู้
class BattleState {
  final String battleId;
  final List<BattlePokemon> playerTeam;
  final List<BattlePokemon> enemyTeam;
  final int activePlayerIndex; // ตัวที่กำลังยืนสู้ฝั่งเรา (0, 1, 2)
  final int activeEnemyIndex;  // ตัวที่กำลังยืนสู้ฝั่งศัตรู (0, 1, 2)
  final bool isPlayerTurn;
  final String status; // 'LOADING', 'ONGOING', 'WON', 'LOST'
  final List<Map<String, dynamic>> logs; // เก็บประวัติการโจมตีเตรียมส่งให้ Backend
  final int turnNumber;

  BattleState({
    this.battleId = '',
    this.playerTeam = const [],
    this.enemyTeam = const [],
    this.activePlayerIndex = 0,
    this.activeEnemyIndex = 0,
    this.isPlayerTurn = true,
    this.status = 'LOADING',
    this.logs = const [],
    this.turnNumber = 1,
  });

  BattleState copyWith({
    String? battleId,
    List<BattlePokemon>? playerTeam,
    List<BattlePokemon>? enemyTeam,
    int? activePlayerIndex,
    int? activeEnemyIndex,
    bool? isPlayerTurn,
    String? status,
    List<Map<String, dynamic>>? logs,
    int? turnNumber,
  }) {
    return BattleState(
      battleId: battleId ?? this.battleId,
      playerTeam: playerTeam ?? this.playerTeam,
      enemyTeam: enemyTeam ?? this.enemyTeam,
      activePlayerIndex: activePlayerIndex ?? this.activePlayerIndex,
      activeEnemyIndex: activeEnemyIndex ?? this.activeEnemyIndex,
      isPlayerTurn: isPlayerTurn ?? this.isPlayerTurn,
      status: status ?? this.status,
      logs: logs ?? this.logs,
      turnNumber: turnNumber ?? this.turnNumber,
    );
  }
}