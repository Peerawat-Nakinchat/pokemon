import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../pokemon/domain/pokemon_model.dart';
import '../domain/battle_state.dart';
import 'battle_controller.dart';
import './widgets/battle_result_overlay.dart';

class BattleScreen extends ConsumerStatefulWidget {
  final List<PokemonModel> playerTeam;

  const BattleScreen({
    super.key,
    required this.playerTeam,
  });

  @override
  ConsumerState<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends ConsumerState<BattleScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(battleControllerProvider.notifier).initBattle(widget.playerTeam);
    });
  }

  @override
  Widget build(BuildContext context) {
    final battleState = ref.watch(battleControllerProvider);
    final battleNotifier = ref.read(battleControllerProvider.notifier);

    // ─── ควบคุมลอจิกจบเกมด้วย ref.listen ────────────────────────────────
    // ดักฟังการเปลี่ยนแปลงของ State ถ้าสถานะเปลี่ยนเป็น WON หรือ LOST ให้เด้ง Overlay ทันที
    ref.listen(battleControllerProvider, (previous, next) {
      if (previous?.status != 'WON' && next.status == 'WON') {
        showBattleResultOverlay(context, isVictory: true);
      } else if (previous?.status != 'LOST' && next.status == 'LOST') {
        showBattleResultOverlay(context, isVictory: false);
      }
    });

    // ─── หน้าจอ Loading ระหว่างรอ Backend สุ่มคู่ต่อสู้ ────────────────────────
    if (battleState.status == 'LOADING') {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Colors.black87),
              SizedBox(height: 16),
              Text('Matching Arena...', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );
    }

    // ─── หน้าจอแสดง Error กรณีระบบมีปัญหา ─────────────────────────────
    if (battleState.status == 'ERROR') {
      return Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Something went wrong. Leave Arena'),
          ),
        ),
      );
    }

    // ดึงตัวละครที่กำลังยืนสู้อยู่ในสนาม ณ ปัจจุบันตาม Index ของทีม 3v3
    final activePlayer = battleState.playerTeam[battleState.activePlayerIndex];
    final activeEnemy = battleState.enemyTeam[battleState.activeEnemyIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC), // 💡 ถ้าอยากเปลี่ยนพื้นหลังเป็นรูปภาพ ให้ลบบรรทัดนี้แล้วใช้ Container > BoxDecoration แทน
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.black54, size: 28),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'ROUND ${battleState.turnNumber}',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.5),
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // ─── 1. โซนสนามต่อสู้ (3v3 Arena Showcase) ───────────────────────
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // ฝั่งศัตรู
                    _buildFighterRow(activeEnemy, isPlayer: false),
                    
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32.0),
                      child: Divider(color: Colors.black.withValues(alpha: 0.04), thickness: 2),
                    ),
                    
                    // ฝั่งผู้เล่น
                    _buildFighterRow(activePlayer, isPlayer: true),
                  ],
                ),
              ),
            ),

            // ─── 2. โซนควบคุมและ Combat Logs ──────────────────────────────
            Expanded(
              flex: 4,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 20,
                      offset: const Offset(0, -10),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Battle Logs',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.black38, letterSpacing: 0.5),
                      ),
                      const SizedBox(height: 12),

                      // แสดงรายการ Logs จากก้อน Object Map
                      Expanded(
                        child: battleState.logs.isEmpty
                            ? const Center(child: Text('The battle has begun!', style: TextStyle(color: Colors.black26)))
                            : ListView.builder(
                                physics: const BouncingScrollPhysics(),
                                itemCount: battleState.logs.length,
                                itemBuilder: (context, index) {
                                  // ให้เอา Log ล่าสุดขึ้นมาแสดงบนสุด
                                  final reversedIndex = battleState.logs.length - 1 - index;
                                  final log = battleState.logs[reversedIndex];
                                  final isLatest = index == 0;
                                  
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 8.0),
                                    child: Text(
                                      log['description'] ?? '',
                                      style: TextStyle(
                                        fontSize: isLatest ? 15 : 13,
                                        fontWeight: isLatest ? FontWeight.w700 : FontWeight.w500,
                                        color: isLatest ? Colors.black87 : Colors.black38,
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                      const SizedBox(height: 16),

                      // ปุ่มแอ็กชัน
                      _buildActionButton(battleState, battleNotifier, context),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Widget ย่อย: วาดโปรไฟล์และหลอดเลือดโปเกมอน ─────────────────────────
  Widget _buildFighterRow(BattlePokemon fighter, {required bool isPlayer}) {
    final double hpPercentage = fighter.maxHp > 0 ? (fighter.currentHp / fighter.maxHp) : 0.0;

    final infoColumn = Column(
      crossAxisAlignment: isPlayer ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          fighter.pokemon.name[0].toUpperCase() + fighter.pokemon.name.substring(1),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.black87),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isPlayer) Text('${fighter.currentHp}/${fighter.maxHp} ', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.black38)),
            _buildHpBar(hpPercentage),
            if (isPlayer) Text(' ${fighter.currentHp}/${fighter.maxHp}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.black38)),
          ],
        ),
      ],
    );

    final avatar = SizedBox(
      width: 100,
      height: 100,
      child: fighter.pokemon.imageUrl.isNotEmpty
          ? Image.network(fighter.pokemon.imageUrl, fit: BoxFit.contain)
          : const Icon(Icons.help_outline, size: 50),
    );

    return Row(
      mainAxisAlignment: isPlayer ? MainAxisAlignment.start : MainAxisAlignment.end,
      children: [
        if (isPlayer) ...[avatar, const SizedBox(width: 16), infoColumn],
        if (!isPlayer) ...[infoColumn, const SizedBox(width: 16), avatar],
      ],
    );
  }

  Widget _buildHpBar(double percentage) {
    final Color barColor = percentage > 0.5
        ? const Color(0xFF52CC85)
        : percentage > 0.2
            ? const Color(0xFFF5AC78)
            : const Color(0xFFFF5959);

    return Container(
      width: 130,
      height: 8,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(10),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: percentage, end: percentage),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          builder: (_, val, __) => FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: val.clamp(0.0, 1.0),
            child: Container(color: barColor),
          ),
        ),
      ),
    );
  }

  // ─── Widget ย่อย: ปรับปุ่มกดตามเกมสเตตัส 3v3 ────────────────────────────
  Widget _buildActionButton(BattleState state, BattleController notifier, BuildContext context) {
    final bool isGameOver = state.status == 'WON' || state.status == 'LOST';
    
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: isGameOver 
            ? null // ปิดปุ่มกดตอนเกมจบแล้ว (เพราะมี Overlay ขึ้นมาบังแทน)
            : state.isPlayerTurn ? () => notifier.attack() : null, // ปิดปุ่มตอนตาบอทคิด
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black87,
          disabledBackgroundColor: Colors.grey.shade200,
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.black26,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Text(
          isGameOver
              ? 'Game Over'
              : state.isPlayerTurn
                  ? 'Fight!'
                  : 'Enemy Turn...',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 0.5),
        ),
      ),
    );
  }
}