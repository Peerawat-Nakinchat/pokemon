import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/auth_repository.dart';

part 'auth_controller.g.dart';

// 📍 แปะ @riverpod และใช้ _$ นำหน้าชื่อคลาส (Code Gen จะสร้างคลาสนี้ให้)
@riverpod
class AuthController extends _$AuthController {
  @override
  FutureOr<void> build() {
    // สถานะเริ่มต้น ว่างเปล่า
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    
    state = await AsyncValue.guard(() async {
      // เรียกใช้งานผ่านตัวแปร authRepositoryProvider ที่ถูก Generate ขึ้นมา
      await ref.read(authRepositoryProvider).login(email, password);
    });
  }
  
  Future<void> register(String email, String username, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).register(email, username, password);
    });
  }
}