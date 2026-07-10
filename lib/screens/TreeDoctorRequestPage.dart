import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:namu_diary/main.dart';
import 'package:namu_diary/constants.dart';
import 'package:namu_diary/utils.dart';
import 'package:namu_diary/arguments.dart';
import 'package:namu_diary/screens/Chatroom.dart';
import 'package:namu_diary/services/TreeDoctorPool.dart';

/// 나무의사 상담 진입 화면.
///
/// 사용자가 증상(나무 상태)을 적고 "상담 요청"을 누르면:
/// 1) [TreeDoctorPool.assignAndOpen] 으로 나무의사를 배정하고 채팅방 개설,
/// 2) 배정된 나무의사에게 `treedoctor` 알림 발송,
/// 3) 곧바로 상담 채팅방(`ChatRoom`)으로 진입한다.
class TreeDoctorRequestPage extends StatefulWidget {
  static const id = 'tree_doctor_request';

  @override
  _TreeDoctorRequestPageState createState() => _TreeDoctorRequestPageState();
}

class _TreeDoctorRequestPageState extends State<TreeDoctorRequestPage> {
  final TextEditingController _controller = TextEditingController();
  bool _submitting = false;

  Future _submit() async {
    final symptom = _controller.text.trim();
    if (symptom.isEmpty || _submitting) return;
    setState(() => _submitting = true);

    try {
      final requestId = getRandomString();
      final assignment = await TreeDoctorPool.assignAndOpen(
        requestId,
        userProvider.currentUser,
        symptom,
      );

      // 나무의사에게 알림. 계정 데이터(userList) 가 아직 없어도 상담 플로우는
      // 끊기지 않도록 알림 실패는 무시한다(데모 견고성).
      try {
        await notify(
          userProvider.currentUser,
          assignment.doctor,
          'treedoctor',
          DateTime.now(),
          symptom,
          path: assignment.chatDocPath,
          index: requestId,
          isPrivateChat: true,
        );
      } catch (_) {}

      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        ChatRoom.id,
        arguments: ChatRoomArgs(
          chatDocPath: assignment.chatDocPath,
          chatDocPathParticipants: '${assignment.chatDocPath}_participants',
          roomTitle: '나무의사 상담 🌳',
          store: FirebaseFirestore.instance,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('상담 요청에 실패했어요. 잠시 후 다시 시도해 주세요.')),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('나무의사 상담'),
        backgroundColor: Color(kMainColor),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 10.0),
              Text(
                '나무 상태를 알려주세요 🌳',
                style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8.0),
              Text(
                '잎 색, 시든 정도, 벌레 유무 등 보이는 증상을 적어주시면\n나무의사가 인앱 채팅으로 상담해 드려요.',
                style: TextStyle(fontSize: 13.0, color: Colors.black54),
              ),
              SizedBox(height: 16.0),
              Expanded(
                child: TextField(
                  controller: _controller,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: InputDecoration(
                    hintText: '예) 화분 단풍나무 잎 끝이 갈색으로 마르고 있어요.',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(height: 16.0),
              SizedBox(
                height: 52.0,
                child: Material(
                  borderRadius: BorderRadius.circular(8.0),
                  color: Color(kMainColor),
                  child: MaterialButton(
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? SizedBox(
                            width: 22.0,
                            height: 22.0,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.0,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            '나무의사에게 상담 요청',
                            style:
                                TextStyle(color: Colors.white, fontSize: 16.0),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
