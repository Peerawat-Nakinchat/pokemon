import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'type_filter_provider.g.dart';

@riverpod
class TypeFilter extends _$TypeFilter {
  @override
  String build() {
    // ค่าเริ่มต้นคือ 'All' (แสดงโปเกมอนทุกธาตุ)
    return 'All';
  }

  void setType(String type) {
    state = type;
  }
}