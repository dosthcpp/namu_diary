import 'package:cloud_firestore/cloud_firestore.dart';

/// 나무의사 상담 채널 — 요청 접수 / 나무의사 배정 / 채팅방 개설.
///
/// 채팅 자체는 기존 1:1 `privatechat` 인프라(`/privatechat_{user}_{doctor}`)를
/// 그대로 재사용한다. 별도 `treedoctor_chat` 라우트를 새로 만들지 않은 이유:
/// 그룹챗 전송 경로(`Chatroom.dart`)가 `chatDocPath.split('chat')[2]` 에 의존해
/// 단어 `chat` 이 두 번 들어가야만 하기 때문 — privatechat 경로는 이 제약이
/// 없고 1:1 상담 UX 와도 정확히 일치한다.
class TreeDoctorAssignment {
  final String doctor;
  final String chatDocPath;
  final String requestId;

  TreeDoctorAssignment(this.doctor, this.chatDocPath, this.requestId);
}

class TreeDoctorPool {
  static final FirebaseFirestore _store = FirebaseFirestore.instance;

  /// `/treedoctor_pool` 이 비어있을 때 쓰는 데모용 스텁 나무의사 계정.
  /// 실제 협력 나무의사 등록(TON-1575) 전까지 end-to-end 시연을 가능케 한다.
  static const String stubDoctor = 'namu_doctor_01';

  static String _chatPath(String user, String doctor) =>
      '/privatechat_${user}_$doctor';

  /// `/treedoctor_pool` 에서 가용(`available == true`) 나무의사를 단순
  /// 라운드로빈(`assignedCount` 최소)으로 고른다. 풀이 비면 [stubDoctor] 폴백.
  static Future<String> _pickDoctor() async {
    final pool = await _store
        .collection('/treedoctor_pool')
        .where('available', isEqualTo: true)
        .get();
    if (pool.docs.isEmpty) return stubDoctor;

    var chosen = pool.docs.first;
    for (final doc in pool.docs) {
      final cand = doc.data()['assignedCount'] ?? 0;
      final best = chosen.data()['assignedCount'] ?? 0;
      if (cand < best) chosen = doc;
    }
    final count = chosen.data()['assignedCount'] ?? 0;
    await chosen.reference.update({'assignedCount': count + 1});
    final username = chosen.data()['username'];
    return username != null ? username : stubDoctor;
  }

  /// 상담 요청을 접수하고 나무의사를 배정한 뒤 채팅방을 개설한다.
  /// 반환된 [TreeDoctorAssignment.chatDocPath] 로 곧바로 `ChatRoom` 진입 가능.
  static Future<TreeDoctorAssignment> assignAndOpen(
      String requestId, String fromUser, String symptom) async {
    final doctor = await _pickDoctor();
    final chatDocPath = _chatPath(fromUser, doctor);

    // 1) 요청 라이프사이클 문서: open -> assigned -> closed
    await _store.collection('/treedoctor_requests').doc(requestId).set({
      'requestId': requestId,
      'fromUser': fromUser,
      'doctor': doctor,
      'symptom': symptom,
      'status': 'assigned',
      'chatDocPath': chatDocPath,
      'createdAt': FieldValue.serverTimestamp(),
      'assignedAt': FieldValue.serverTimestamp(),
    });

    // 2) 첫 메시지(요청 요약) 시드 — 양측이 채팅 입장 즉시 맥락을 본다.
    await _store.collection(chatDocPath).add({
      'content': '🌳 나무의사 상담 요청\n\n$symptom',
      'sender': fromUser,
      'date': Timestamp.fromDate(DateTime.now()),
      'type': 'chat',
    });

    return TreeDoctorAssignment(doctor, chatDocPath, requestId);
  }

  /// 상담 종료 — 요청 문서를 `closed` 로 전환.
  static Future<void> close(String requestId) async {
    await _store.collection('/treedoctor_requests').doc(requestId).update({
      'status': 'closed',
      'closedAt': FieldValue.serverTimestamp(),
    });
  }
}
