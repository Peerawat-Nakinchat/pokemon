import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../pokemon/domain/pokemon_model.dart';

part 'draft_team_provider.g.dart';

@riverpod
class DraftTeam extends _$DraftTeam {
  @override
  List<PokemonModel> build() {
    // สถานะเริ่มต้นคือ "ทีมว่างเปล่า" (ยังไม่ได้เลือกใครเลย)
    return [];
  }

  // ฟังก์ชันสลับสถานะ (เข้า/ออก ทีม)
  void togglePokemon(PokemonModel pokemon) {
    final currentTeam = state;
    final isAlreadySelected = currentTeam.any((p) => p.id == pokemon.id);

    if (isAlreadySelected) {
      // ถ้ามีอยู่ในทีมแล้ว -> ถอดออก
      state = currentTeam.where((p) => p.id != pokemon.id).toList();
    } else {
      // ถ้ายังไม่มีในทีม -> เช็คก่อนว่าทีมเต็ม 3 ตัวหรือยัง
      if (currentTeam.length < 3) {
        state = [...currentTeam, pokemon];
      }
    }
  }

  // ฟังก์ชันเคลียร์ทีมทิ้งทั้งหมด (เอาไว้ใช้ตอนสู้เสร็จ หรืออยากจัดทีมใหม่หมด)
  void clearTeam() {
    state = [];
  }

  // ตัวเช็คว่าทีมพร้อมลุยหรือยัง
  bool get isTeamReady => state.length == 3;
}