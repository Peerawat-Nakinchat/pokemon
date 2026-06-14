import 'dart:async';
import 'dart:math';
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

class _BattleScreenState extends ConsumerState<BattleScreen>
    with TickerProviderStateMixin {
  // ─── Animation Controllers ───────────────────────────────────────────────
  late AnimationController _playerAttackController;
  late AnimationController _enemyAttackController;
  late AnimationController _playerHitController;
  late AnimationController _enemyHitController;
  late AnimationController _playerFloatController;
  late AnimationController _enemyFloatController;
  late AnimationController _fightBtnController;

  late Animation<double> _playerAttackAnim;
  late Animation<double> _enemyAttackAnim;
  late Animation<double> _playerHitAnim;
  late Animation<double> _enemyHitAnim;
  late Animation<double> _playerFloatAnim;
  late Animation<double> _enemyFloatAnim;
  late Animation<double> _fightBtnAnim;

  // ─── Flash overlay state ─────────────────────────────────────────────────
  bool _showPlayerFlash = false;
  bool _showEnemyFlash = false;

  // ─── Auto Battle ─────────────────────────────────────────────────────────
  bool _isAuto = false;
  Timer? _autoTimer;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    Future.microtask(() {
      ref.read(battleControllerProvider.notifier).initBattle(widget.playerTeam);
    });
  }

  void _setupAnimations() {
    // Player lunges forward (dash toward enemy)
    _playerAttackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _playerAttackAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 60.0).chain(CurveTween(curve: Curves.easeOut)), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 60.0, end: 0.0).chain(CurveTween(curve: Curves.easeIn)), weight: 60),
    ]).animate(_playerAttackController);

    // Enemy lunges backward then forward
    _enemyAttackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _enemyAttackAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -60.0).chain(CurveTween(curve: Curves.easeOut)), weight: 40),
      TweenSequenceItem(tween: Tween(begin: -60.0, end: 0.0).chain(CurveTween(curve: Curves.easeIn)), weight: 60),
    ]).animate(_enemyAttackController);

    // Player shake when hit
    _playerHitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _playerHitAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -12.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -12.0, end: 12.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 12.0, end: -8.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 8.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: 0.0), weight: 20),
    ]).animate(_playerHitController);

    // Enemy shake when hit
    _enemyHitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _enemyHitAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 12.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 12.0, end: -12.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -12.0, end: 8.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: -8.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 0.0), weight: 20),
    ]).animate(_enemyHitController);

    // Idle floating animation for player
    _playerFloatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
    _playerFloatAnim = Tween(begin: 0.0, end: -10.0)
        .chain(CurveTween(curve: Curves.easeInOut))
        .animate(_playerFloatController);

    // Idle floating animation for enemy (offset phase)
    _enemyFloatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _enemyFloatAnim = Tween(begin: 0.0, end: -10.0)
        .chain(CurveTween(curve: Curves.easeInOut))
        .animate(_enemyFloatController);

    // Fight button pulse
    _fightBtnController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _fightBtnAnim = Tween(begin: 1.0, end: 1.04)
        .chain(CurveTween(curve: Curves.easeInOut))
        .animate(_fightBtnController);
  }

  @override
  void dispose() {
    _playerAttackController.dispose();
    _enemyAttackController.dispose();
    _playerHitController.dispose();
    _enemyHitController.dispose();
    _playerFloatController.dispose();
    _enemyFloatController.dispose();
    _fightBtnController.dispose();
    _autoTimer?.cancel();
    super.dispose();
  }

  // ─── Play attack sequence: player attacks → enemy hit flash ─────────────
  Future<void> _playPlayerAttack() async {
    _playerFloatController.stop();
    await _playerAttackController.forward(from: 0);
    setState(() => _showEnemyFlash = true);
    _enemyHitController.forward(from: 0);
    await Future.delayed(const Duration(milliseconds: 80));
    setState(() => _showEnemyFlash = false);
    await Future.delayed(const Duration(milliseconds: 270));
    _playerFloatController.repeat(reverse: true);
  }

  // ─── Play enemy attack sequence ──────────────────────────────────────────
  Future<void> _playEnemyAttack() async {
    _enemyFloatController.stop();
    await _enemyAttackController.forward(from: 0);
    setState(() => _showPlayerFlash = true);
    _playerHitController.forward(from: 0);
    await Future.delayed(const Duration(milliseconds: 80));
    setState(() => _showPlayerFlash = false);
    await Future.delayed(const Duration(milliseconds: 270));
    _enemyFloatController.repeat(reverse: true);
  }

  // ─── Trigger attack with animation, then call controller ─────────────────
  Future<void> _handleFight() async {
    final notifier = ref.read(battleControllerProvider.notifier);
    await _playPlayerAttack();
    notifier.attack();
    // After player attacks, enemy responds — play enemy anim after short delay
    await Future.delayed(const Duration(milliseconds: 600));
    final state = ref.read(battleControllerProvider);
    final isGameOver = state.status == 'WON' || state.status == 'LOST';
    if (!isGameOver) {
      await _playEnemyAttack();
    }
  }

  // ─── Auto Battle toggle ───────────────────────────────────────────────────
  void _toggleAuto() {
    setState(() => _isAuto = !_isAuto);
    if (_isAuto) {
      _scheduleAutoAttack();
    } else {
      _autoTimer?.cancel();
    }
  }

  void _scheduleAutoAttack() {
    _autoTimer?.cancel();
    _autoTimer = Timer(const Duration(milliseconds: 800), () async {
      final state = ref.read(battleControllerProvider);
      final isGameOver = state.status == 'WON' || state.status == 'LOST';
      if (!mounted || isGameOver) {
        setState(() => _isAuto = false);
        return;
      }
      if (state.isPlayerTurn) {
        await _handleFight();
      }
      if (_isAuto) _scheduleAutoAttack();
    });
  }

  @override
  Widget build(BuildContext context) {
    final battleState = ref.watch(battleControllerProvider);
    final battleNotifier = ref.read(battleControllerProvider.notifier);

    ref.listen(battleControllerProvider, (previous, next) {
      if (previous?.status != 'WON' && next.status == 'WON') {
        _autoTimer?.cancel();
        setState(() => _isAuto = false);
        showBattleResultOverlay(context, isVictory: true);
      } else if (previous?.status != 'LOST' && next.status == 'LOST') {
        _autoTimer?.cancel();
        setState(() => _isAuto = false);
        showBattleResultOverlay(context, isVictory: false);
      }
    });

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

    final activePlayer = battleState.playerTeam[battleState.activePlayerIndex];
    final activeEnemy = battleState.enemyTeam[battleState.activeEnemyIndex];
    final isGameOver = battleState.status == 'WON' || battleState.status == 'LOST';
    final canAttack = battleState.isPlayerTurn && !isGameOver;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: Column(
          children: [
            // ─── Header ─────────────────────────────────────────────────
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
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // ─── Arena ──────────────────────────────────────────────────
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Player fighter
                    _buildFighter(
                      fighter: activePlayer,
                      isPlayer: true,
                      attackAnim: _playerAttackAnim,
                      hitAnim: _playerHitAnim,
                      floatAnim: _playerFloatAnim,
                      showFlash: _showPlayerFlash,
                    ),

                    // VS divider
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'VS',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: Colors.black.withValues(alpha: 0.12),
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),

                    // Enemy fighter
                    _buildFighter(
                      fighter: activeEnemy,
                      isPlayer: false,
                      attackAnim: _enemyAttackAnim,
                      hitAnim: _enemyHitAnim,
                      floatAnim: _enemyFloatAnim,
                      showFlash: _showEnemyFlash,
                    ),
                  ],
                ),
              ),
            ),

            // ─── Battle Log + Controls ───────────────────────────────────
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
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Battle Logs',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Colors.black38,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: battleState.logs.isEmpty
                            ? const Center(
                                child: Text(
                                  'The battle has begun!',
                                  style: TextStyle(color: Colors.black26),
                                ),
                              )
                            : ListView.builder(
                                physics: const BouncingScrollPhysics(),
                                itemCount: battleState.logs.length,
                                itemBuilder: (context, index) {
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

                      // ─── Action Buttons ────────────────────────────────
                      _buildActionButtons(
                        state: battleState,
                        notifier: battleNotifier,
                        canAttack: canAttack,
                        isGameOver: isGameOver,
                      ),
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

  // ─── Fighter column: HP bar above sprite ─────────────────────────────────
  Widget _buildFighter({
    required BattlePokemon fighter,
    required bool isPlayer,
    required Animation<double> attackAnim,
    required Animation<double> hitAnim,
    required Animation<double> floatAnim,
    required bool showFlash,
  }) {
    final double hpPct = fighter.maxHp > 0 ? (fighter.currentHp / fighter.maxHp) : 0.0;

    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // HP Card above sprite
          _buildHpCard(fighter, hpPct, isPlayer),
          const SizedBox(height: 12),

          // Animated sprite
          AnimatedBuilder(
            animation: Listenable.merge([attackAnim, hitAnim, floatAnim]),
            builder: (context, child) {
              final attackOffset = attackAnim.value;
              final hitOffset = hitAnim.value;
              final floatOffset = floatAnim.value;

              return Transform.translate(
                offset: Offset(attackOffset + hitOffset, floatOffset),
                child: child,
              );
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Flash overlay on hit
                if (showFlash)
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.7),
                      shape: BoxShape.circle,
                    ),
                  ),
                // Pokemon image
                SizedBox(
                  width: 100,
                  height: 100,
                  child: fighter.pokemon.imageUrl.isNotEmpty
                      ? Image.network(
                          fighter.pokemon.imageUrl,
                          fit: BoxFit.contain,
                          // Mirror enemy to face left
                          frameBuilder: (context, child, frame, wasSyncLoaded) {
                            if (!isPlayer) {
                              return Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()..scale(-1.0, 1.0),
                                child: child,
                              );
                            }
                            return child;
                          },
                        )
                      : Icon(Icons.help_outline, size: 50, color: Colors.black26),
                ),
              ],
            ),
          ),

          // Ground shadow
          const SizedBox(height: 4),
          Container(
            width: 70,
            height: 10,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(50),
            ),
          ),
        ],
      ),
    );
  }

  // ─── HP card shown above the sprite ──────────────────────────────────────
  Widget _buildHpCard(BattlePokemon fighter, double hpPct, bool isPlayer) {
    final name = fighter.pokemon.name.isNotEmpty
        ? fighter.pokemon.name[0].toUpperCase() + fighter.pokemon.name.substring(1)
        : '???';

    final Color barColor = hpPct > 0.5
        ? const Color(0xFF52CC85)
        : hpPct > 0.2
            ? const Color(0xFFF5AC78)
            : const Color(0xFFFF5959);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black.withValues(alpha: 0.07), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            name,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.black87),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 5),
          // HP bar with animated fill
          TweenAnimationBuilder<double>(
            tween: Tween(begin: hpPct, end: hpPct),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            builder: (_, val, __) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: double.infinity,
                      height: 8,
                      color: Colors.black.withValues(alpha: 0.06),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: val.clamp(0.0, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${fighter.currentHp}/${fighter.maxHp}',
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: Colors.black38,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // ─── Fight + Auto buttons ─────────────────────────────────────────────────
  Widget _buildActionButtons({
    required BattleState state,
    required BattleController notifier,
    required bool canAttack,
    required bool isGameOver,
  }) {
    if (isGameOver) {
      return SizedBox(
        height: 56,
        child: ElevatedButton(
          onPressed: null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey.shade200,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 0,
          ),
          child: const Text(
            'Game Over',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.black26),
          ),
        ),
      );
    }

    return Row(
      children: [
        // ─── FIGHT button ───────────────────────────────────────────────
        Expanded(
          flex: 7,
          child: ScaleTransition(
            scale: canAttack ? _fightBtnAnim : const AlwaysStoppedAnimation(1.0),
            child: GestureDetector(
              onTap: canAttack && !_isAuto ? _handleFight : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 56,
                decoration: BoxDecoration(
                  color: canAttack ? const Color(0xFF1A1A2E) : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: canAttack
                      ? [
                          BoxShadow(
                            color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : [],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Diagonal stripe texture
                    if (canAttack)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: CustomPaint(
                          size: const Size(double.infinity, 56),
                          painter: _DiagonalStripePainter(),
                        ),
                      ),
                    // Shimmer overlay
                    if (canAttack)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: _ShimmerOverlay(),
                      ),
                    // Label
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (canAttack)
                          _SwingIcon(emoji: '⚔', swingLeft: true),
                        const SizedBox(width: 8),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              canAttack ? 'FIGHT' : state.isPlayerTurn ? 'FIGHT' : 'ENEMY TURN...',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: canAttack ? const Color(0xFFFFD700) : Colors.black26,
                                letterSpacing: 2,
                              ),
                            ),
                            if (canAttack)
                              Text(
                                'TAP TO ATTACK',
                                style: TextStyle(
                                  fontSize: 7,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFFFD700).withValues(alpha: 0.5),
                                  letterSpacing: 1.5,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 8),
                        if (canAttack)
                          _SwingIcon(emoji: '⚔', swingLeft: false),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // ─── AUTO button ────────────────────────────────────────────────
        Expanded(
          flex: 3,
          child: GestureDetector(
            onTap: isGameOver ? null : _toggleAuto,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 56,
              decoration: BoxDecoration(
                color: _isAuto ? const Color(0xFF0A4020) : const Color(0xFF0F3460),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: (_isAuto
                            ? const Color(0xFF6EFF9A)
                            : const Color(0xFF7ECFFF))
                        .withValues(alpha: 0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '🤖',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _isAuto ? 'AUTO ON' : 'AUTO',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      color: _isAuto ? const Color(0xFF6EFF9A) : const Color(0xFF7ECFFF),
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 3),
                  _AutoDot(isOn: _isAuto),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Diagonal stripe painter for Fight button ────────────────────────────────
class _DiagonalStripePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFD700).withValues(alpha: 0.04)
      ..strokeWidth = 8
      ..style = PaintingStyle.fill;

    for (double x = -size.height; x < size.width + size.height; x += 18) {
      final path = Path()
        ..moveTo(x, 0)
        ..lineTo(x + 10, 0)
        ..lineTo(x + 10 + size.height, size.height)
        ..lineTo(x + size.height, size.height)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_DiagonalStripePainter oldDelegate) => false;
}

// ─── Shimmer overlay for Fight button ───────────────────────────────────────
class _ShimmerOverlay extends StatefulWidget {
  @override
  State<_ShimmerOverlay> createState() => _ShimmerOverlayState();
}

class _ShimmerOverlayState extends State<_ShimmerOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2800))
      ..repeat();
    _anim = Tween(begin: -1.0, end: 2.0)
        .chain(CurveTween(curve: Curves.easeInOut))
        .animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) {
        return Container(
          height: 56,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(_anim.value - 0.4, 0),
              end: Alignment(_anim.value + 0.4, 0),
              colors: [
                Colors.transparent,
                const Color(0xFFFFD700).withValues(alpha: 0.12),
                Colors.transparent,
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── Swinging sword icon ─────────────────────────────────────────────────────
class _SwingIcon extends StatefulWidget {
  final String emoji;
  final bool swingLeft;
  const _SwingIcon({required this.emoji, required this.swingLeft});

  @override
  State<_SwingIcon> createState() => _SwingIconState();
}

class _SwingIconState extends State<_SwingIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);
    _anim = Tween(
      begin: widget.swingLeft ? -0.26 : 0.26,
      end: widget.swingLeft ? 0.26 : -0.26,
    )
        .chain(CurveTween(curve: Curves.easeInOut))
        .animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, child) => Transform.rotate(angle: _anim.value, child: child),
      child: Text(widget.emoji, style: const TextStyle(fontSize: 18)),
    );
  }
}

// ─── Pulsing dot indicator for AUTO button ───────────────────────────────────
class _AutoDot extends StatefulWidget {
  final bool isOn;
  const _AutoDot({required this.isOn});

  @override
  State<_AutoDot> createState() => _AutoDotState();
}

class _AutoDotState extends State<_AutoDot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))
      ..repeat(reverse: true);
    _anim = Tween(begin: 0.5, end: 1.0).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Opacity(
        opacity: widget.isOn ? _anim.value : 0.4,
        child: Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.isOn ? const Color(0xFF6EFF9A) : const Color(0xFF7ECFFF),
          ),
        ),
      ),
    );
  }
}