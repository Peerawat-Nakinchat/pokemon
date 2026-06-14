import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'widgets/pokemon_evolution_chain.dart';
import '../domain/pokemon_model.dart';
import 'providers/favorite_provider.dart';
import 'pokemon_detail_controller.dart';
import 'providers/bag_provider.dart'; // 📍 เพิ่ม Import สำหรับกระเป๋า

// ─── Type color system ────────────────────────────────────────────────────────

Color _typeColor(String type) {
  switch (type.toLowerCase()) {
    case 'fire':
      return const Color(0xFFFF6B35);
    case 'water':
      return const Color(0xFF4EA8DE);
    case 'grass':
      return const Color(0xFF52CC85);
    case 'electric':
      return const Color(0xFFFFBD00);
    case 'poison':
      return const Color(0xFFAB5ACA);
    case 'bug':
      return const Color(0xFF8DC63F);
    case 'normal':
      return const Color(0xFF9FA19F);
    case 'flying':
      return const Color(0xFF748FC9);
    case 'ground':
      return const Color(0xFFCC9944);
    case 'psychic':
      return const Color(0xFFF85888);
    case 'rock':
      return const Color(0xFFB8A038);
    case 'ghost':
      return const Color(0xFF705898);
    case 'ice':
      return const Color(0xFF98D8D8);
    case 'dragon':
      return const Color(0xFF7038F8);
    case 'dark':
      return const Color(0xFF705848);
    case 'steel':
      return const Color(0xFFB8B8D0);
    case 'fairy':
      return const Color(0xFFEE99AC);
    case 'fighting':
      return const Color(0xFFC03028);
    default:
      return const Color(0xFF6C79DB);
  }
}

Color _typeBadgeBg(String type) => _typeColor(type).withValues(alpha: 0.13);

const int _kMaxStat = 255;

Color _statColor(String stat) {
  switch (stat.toLowerCase()) {
    case 'hp':
      return const Color(0xFFFF5959);
    case 'attack':
      return const Color(0xFFF5AC78);
    case 'defense':
      return const Color(0xFFFAE078);
    case 'speed':
      return const Color(0xFF48D0A0);
    default:
      return const Color(0xFF9DB7F5);
  }
}

String _capitalize(String text) {
  if (text.isEmpty) return text;
  return text[0].toUpperCase() + text.substring(1).toLowerCase();
}

// ─── Screen ──────────────────────────────────────────────────────────────────

class PokemonDetailScreen extends ConsumerStatefulWidget {
  final PokemonModel pokemon;

  const PokemonDetailScreen({super.key, required this.pokemon});

  @override
  ConsumerState<PokemonDetailScreen> createState() =>
      _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends ConsumerState<PokemonDetailScreen>
    with TickerProviderStateMixin {
  late final AnimationController _floatController;
  late final AnimationController _heartController;
  late final Animation<double> _floatAnimation;
  late final Animation<double> _heartScale;
  late final Animation<double> _heartPulse;

  @override
  void initState() {
    super.initState();

    // sprite floating
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);
    _floatAnimation = Tween<double>(begin: 0, end: -8).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    // heart beat + pulse
    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _heartScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.22), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 1.22, end: 1.0), weight: 10),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 80),
    ]).animate(_heartController);
    _heartPulse = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _heartController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _floatController.dispose();
    _heartController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final favoritesState = ref.watch(favoritePokemonProvider);
    final favoriteList = favoritesState.value ?? [];
    final isFavorite = favoriteList.any((p) => p.id == widget.pokemon.id);

    // 📍 ดึงสถานะกระเป๋ามาเพื่อเช็คว่าจับไปแล้วหรือยัง
    final bagState = ref.watch(myBagProvider);
    final isCaught = (bagState.value ?? []).any(
      (p) => p.id == widget.pokemon.id,
    );

    final detailState = ref.watch(pokemonDetailProvider(widget.pokemon.id));
    final primaryType = widget.pokemon.types.isNotEmpty
        ? widget.pokemon.types.first
        : '';
    final typeColor = _typeColor(primaryType);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  _CircleButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 16,
                      color: Color(0xFF555555),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Pokédex',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade400,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 38), // balance
                ],
              ),
            ),

            // ── Sprite + glow ─────────────────────────────────────────────
            AnimatedBuilder(
              animation: _floatAnimation,
              builder: (_, child) => Transform.translate(
                offset: Offset(0, _floatAnimation.value),
                child: child,
              ),
              child: _SpriteGlow(
                imageUrl: widget.pokemon.imageUrl,
                pokemonId: widget.pokemon.id,
                glowColor: typeColor,
              ),
            ),

            const SizedBox(height: 12),

            // ── ID + Name row + Heart ─────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NO. ${widget.pokemon.id.toString().padLeft(3, '0')}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFC0B8B0),
                          letterSpacing: 2.5,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        _capitalize(widget.pokemon.name),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1A1A1A),
                          letterSpacing: -0.8,
                          height: 1.05,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // ── Heart button ─────────────────────────────────────────
                  GestureDetector(
                    onTap: () => ref
                        .read(favoritePokemonProvider.notifier)
                        .toggle(widget.pokemon),
                    child: AnimatedBuilder(
                      animation: _heartController,
                      builder: (_, __) {
                        final pulseSize = 44 + (_heartPulse.value * 18);
                        return SizedBox(
                          width: 62,
                          height: 62,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // pulse ring
                              if (!isFavorite)
                                Opacity(
                                  opacity: (1 - _heartPulse.value).clamp(
                                    0,
                                    0.5,
                                  ),
                                  child: Container(
                                    width: pulseSize,
                                    height: pulseSize,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFFFF6B6B),
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              // button
                              Transform.scale(
                                scale: _heartScale.value,
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isFavorite
                                        ? const Color(0xFFFF6B6B)
                                        : Colors.white,
                                    border: Border.all(
                                      color: const Color(0xFFFFD0D0),
                                      width: 1,
                                    ),
                                  ),
                                  child: Icon(
                                    isFavorite
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 20,
                                    color: isFavorite
                                        ? Colors.white
                                        : const Color(0xFFFF6B6B),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ── Swipe dots indicator ──────────────────────────────────────
            const _SwipeDots(current: 3, total: 5),

            const SizedBox(height: 14),

            // ── White card ────────────────────────────────────────────────
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  border: Border(
                    top: BorderSide(color: Color(0xFFF0EDE8), width: 0.5),
                  ),
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                  // 📍 ส่ง isCaught ไปด้วยเพื่อสร้างปุ่ม Catch
                  child: _buildCardContent(detailState, typeColor, isCaught),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardContent(
    AsyncValue<PokemonModel> detailState,
    Color typeColor,
    bool isCaught,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Type badges + gen tag ─────────────────────────────────────────
        Row(
          children: [
            Wrap(
              spacing: 8,
              children: widget.pokemon.types.map((type) {
                final tColor = _typeColor(type);
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _typeBadgeBg(type),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: tColor.withValues(alpha: 0.25),
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    _capitalize(type),
                    style: TextStyle(
                      color: tColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      letterSpacing: 0.4,
                    ),
                  ),
                );
              }).toList(),
            ),
            const Spacer(),
            Text(
              'Gen I',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade400,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // ── Detail from API ───────────────────────────────────────────────
        detailState.when(
          loading: () => const SizedBox(
            height: 180,
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                color: Color(0xFFDDD8D0),
              ),
            ),
          ),
          error: (err, _) => Center(
            child: Text(
              'Error: $err',
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          ),
          data: (fullPokemon) {
            final stats = fullPokemon.stats;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Weight / Height ────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: _MetaCard(
                        iconData: Icons.monitor_weight_outlined,
                        iconBg: typeColor.withValues(alpha: 0.1),
                        iconColor: typeColor,
                        value: '${(fullPokemon.weight ?? 0) / 10}',
                        unit: 'kg',
                        label: 'Weight',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetaCard(
                        iconData: Icons.straighten_rounded,
                        iconBg: const Color(0xFFEDF4FF),
                        iconColor: const Color(0xFF4080D0),
                        value: '${(fullPokemon.height ?? 0) / 10}',
                        unit: 'm',
                        label: 'Height',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // ── Base stats ─────────────────────────────────────────
                const Text(
                  'Base stats',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A1A),
                  ),
                ),

                const SizedBox(height: 12),

                if (stats != null) ...[
                  _StatBar(
                    label: 'HP',
                    abbr: 'HP',
                    value: stats.hp,
                    maxValue: _kMaxStat,
                  ),
                  _StatBar(
                    label: 'Attack',
                    abbr: 'ATK',
                    value: stats.attack,
                    maxValue: _kMaxStat,
                  ),
                  _StatBar(
                    label: 'Defense',
                    abbr: 'DEF',
                    value: stats.defense,
                    maxValue: _kMaxStat,
                  ),
                  _StatBar(
                    label: 'Speed',
                    abbr: 'SPD',
                    value: stats.speed,
                    maxValue: _kMaxStat,
                  ),
                ],

                if (stats != null) ...[
                  const SizedBox(height: 4),
                  const Divider(color: Color(0xFFF0EDE8), thickness: 0.5),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFC0B8B0),
                        ),
                      ),
                      Text(
                        '${stats.hp + stats.attack + stats.defense + stats.speed}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                  PokemonEvolutionChain(
                    pokemonId: widget.pokemon.id,
                    themeColor: typeColor,
                  ),

                  const SizedBox(height: 20),

                  // 📍 ── Catch Button ───────────────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: isCaught
                          ? null // ถ้าจับแล้ว ปิดปุ่ม
                          : () async {
                              // Loading Dialog เล็กๆ
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (_) => const Center(
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                  ),
                                ),
                              );

                              // สั่งจับ
                              final success = await ref
                                  .read(myBagProvider.notifier)
                                  .catchPokemon(widget.pokemon);

                              // ปิด Dialog
                              if (context.mounted) Navigator.pop(context);

                              // แสดงผล
                              if (success && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Gotcha! ${widget.pokemon.name} was caught! 🎉',
                                    ),
                                    backgroundColor: const Color(
                                      0xFF52CC85,
                                    ), // สีเดียวกับธาตุพืชของคุณ
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(
                          255,
                          179,
                          138,
                          7,
                        ), // ดำเข้มเข้ากับธีมตัวหนังสือ
                        disabledBackgroundColor: const Color(
                          0xFFF0EDE8,
                        ), // สีเทาเดียวกับ Divider
                        foregroundColor: Colors.white,
                        disabledForegroundColor: const Color(
                          0xFFC0B8B0,
                        ), // สีเทาเดียวกับ Label
                        elevation: isCaught ? 0 : 8,
                        shadowColor: typeColor.withValues(alpha: 0.3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isCaught
                                ? Icons.check_circle_rounded
                                : Icons.catching_pokemon,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            isCaught ? 'Already in Bag' : 'Catch Pokémon',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

// ─── Sub-widgets ──────────────────────────────────────────────────────────────

class _CircleButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Widget child;

  const _CircleButton({required this.onPressed, required this.child});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFEBEBEB), width: 0.5),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// Sprite + radial glow
class _SpriteGlow extends StatelessWidget {
  final String imageUrl;
  final int pokemonId;
  final Color glowColor;

  const _SpriteGlow({
    required this.imageUrl,
    required this.pokemonId,
    required this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // radial glow circle
          Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  glowColor.withValues(alpha: 0.18),
                  glowColor.withValues(alpha: 0.06),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),
          // sprite
          Hero(
            tag: 'pokemon_image_$pokemonId',
            child: Image.network(imageUrl, height: 160, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }
}

/// Swipe page dots
class _SwipeDots extends StatelessWidget {
  final int current;
  final int total;

  const _SwipeDots({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final isActive = i == current - 1;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: isActive ? 16 : 5,
          height: 5,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFFFF6B35) : const Color(0xFFE0DDD8),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}

/// Meta card — weight / height
class _MetaCard extends StatelessWidget {
  final IconData iconData;
  final Color iconBg;
  final Color iconColor;
  final String value;
  final String unit;
  final String label;

  const _MetaCard({
    required this.iconData,
    required this.iconBg,
    required this.iconColor,
    required this.value,
    required this.unit,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 13),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(iconData, size: 16, color: iconColor),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: value,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1A1A1A),
                        height: 1,
                      ),
                    ),
                    TextSpan(
                      text: ' $unit',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFB8B2A8),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFC0B8B0),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Stat bar — animated + tier dot
class _StatBar extends StatelessWidget {
  final String label;
  final String abbr;
  final int value;
  final int maxValue;

  const _StatBar({
    required this.label,
    required this.abbr,
    required this.value,
    required this.maxValue,
  });

  @override
  Widget build(BuildContext context) {
    final double pct = (value / maxValue).clamp(0.0, 1.0);
    final Color barColor = _statColor(label);
    final Color numColor = value >= 90
        ? const Color(0xFF207840)
        : value >= 50
        ? const Color(0xFF1A1A1A)
        : const Color(0xFFD63030);
    final Color dotColor = barColor.withValues(alpha: 0.4);

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: Text(
              abbr,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Color(0xFFC0B8B0),
                letterSpacing: 0.3,
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 26,
            child: Text(
              '$value',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: numColor,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0EDE8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: pct),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (_, val, __) => FractionallySizedBox(
                    widthFactor: val,
                    child: Container(
                      height: 5,
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(shape: BoxShape.circle, color: dotColor),
          ),
        ],
      ),
    );
  }
}
