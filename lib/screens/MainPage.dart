import 'package:namu_diary/main.dart';
import 'package:namu_diary/components/CustomBottomNavigationBar.dart';
import 'package:namu_diary/components/Logo.dart';
import 'package:namu_diary/constants.dart';
import 'package:namu_diary/mainstages/Alarm.dart';
import 'package:namu_diary/mainstages/Feed.dart';
import 'package:namu_diary/mainstages/Profile.dart';
import 'package:namu_diary/mainstages/Chat.dart';
import 'package:namu_diary/providers/NavigationProvider.dart';
import 'package:namu_diary/screens/WriteDiaryPage.dart';
import 'package:namu_diary/screens/WriteFeedPage.dart';
import 'package:namu_diary/screens/TreeDoctorRequestPage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

final _fireStore = FirebaseFirestore.instance;

class MainPage extends StatefulWidget {
  static const id = 'main_page';
  const MainPage({super.key});

  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final int feed = 0, alarm = 1, chat = 2, profile = 3;
  static Color mainColor = Color(kMainColor);

  GlobalKey writeFeedButton = GlobalKey();
  GlobalKey deleteAllNotiButton = GlobalKey();
  GlobalKey addChatButton = GlobalKey();
  GlobalKey writeDiaryButton = GlobalKey();
  GlobalKey logoutButton = GlobalKey();

  List<TargetFocus> targetsOnFeedPage = [];
  List<TargetFocus> targetsOnAlarmPage = [];
  List<TargetFocus> targetsOnChatPage = [];
  List<TargetFocus> targetsOnProfilePage = [];

  Widget renderTitle(int idx) {
    switch (idx) {
      case 0: return TreeiumLogo(fontSize: 20, color: mainColor);
      case 1: return Text("알림", style: TextStyle(color: mainColor, fontSize: 20));
      case 2: return Text("채팅", style: TextStyle(color: mainColor, fontSize: 20));
      case 3: return Text("내 프로필", style: TextStyle(color: mainColor, fontSize: 20));
      default: return const SizedBox.shrink();
    }
  }

  AppBar renderAppbar(int idx) {
    List<Widget> actions = [];
    Widget? leading;

    if (idx == feed) {
      actions = [
        IconButton(
          icon: const Icon(Icons.park),
          tooltip: '나무의사 상담',
          onPressed: () => Navigator.pushNamed(context, TreeDoctorRequestPage.id),
        ),
        IconButton(icon: const Icon(Icons.edit), onPressed: () => Navigator.pushNamed(context, WriteFeedPage.id)),
      ];
    } else if (idx == chat) {
      actions = [
        IconButton(
          key: addChatButton,
          icon: const Icon(Icons.add),
          onPressed: _showCreateChatRoomDialog,
        ),
      ];
    } else if (idx == profile) {
      leading = IconButton(icon: const Icon(Icons.logout), onPressed: () => authProvider.logout());
      actions = [
        IconButton(icon: const Icon(Icons.note_add), onPressed: () => Navigator.pushNamed(context, WriteDiaryPage.id)),
      ];
    }

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      title: renderTitle(idx),
      actions: actions,
      leading: leading,
    );
  }

  @override
  void initState() {
    super.initState();
    SystemChannels.textInput.invokeMethod('TextInput.hide');
    _initUserProvider();
  }

  Future<void> _showCreateChatRoomDialog() async {
    final TextEditingController titleController = TextEditingController();
    final garden = userProvider.currentGarden;
    if (garden == null) return;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('채팅방 만들기'),
        content: TextField(
          controller: titleController,
          decoration: const InputDecoration(hintText: '채팅방 이름'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            child: const Text('취소'),
            onPressed: () => Navigator.pop(ctx),
          ),
          TextButton(
            child: const Text('만들기'),
            onPressed: () async {
              final title = titleController.text.trim();
              if (title.isEmpty) return;
              final col = _fireStore.collection('/groupchat_${garden}_chatTitle');
              final count = (await col.get()).docs.length;
              await col.add({'chat': title, 'order': count + 1});
              Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }

  void _initUserProvider() {
    final nickname = authProvider.currentUser;
    if (nickname == null || nickname.isEmpty) return;
    if (userProvider.currentUser != null) return;
    userProvider.setCurrentUser(nickname).then((_) async {
      final garden = await userProvider.lookupGarden(nickname);
      userProvider.setCurrentGarden(garden ?? '');
      _backfillPrivateChatIndex(nickname);
    });
  }

  Future<void> _backfillPrivateChatIndex(String me) async {
    final allUsers = await _fireStore.collection('/userList').get();
    for (final doc in allUsers.docs) {
      final them = doc.data()['username'] as String? ?? '';
      if (them.isEmpty || them == me) continue;

      String? foundPath;
      final snap1 = await _fireStore
          .collection('/privatechat_${me}_$them')
          .limit(1)
          .get();
      if (snap1.docs.isNotEmpty) {
        foundPath = '/privatechat_${me}_$them';
      } else {
        final snap2 = await _fireStore
            .collection('/privatechat_${them}_$me')
            .limit(1)
            .get();
        if (snap2.docs.isNotEmpty) {
          foundPath = '/privatechat_${them}_$me';
        }
      }

      if (foundPath != null) {
        final indexDocId = foundPath.replaceAll('/', '_');
        await _fireStore
            .collection('/privatechat_$me')
            .doc(indexDocId)
            .set({'chatDocPath': foundPath, 'otherUser': them}, SetOptions(merge: true));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NavigationProvider>(
      builder: (_, provider, __) => PopScope(
        canPop: false,
        child: Scaffold(
          backgroundColor: const Color(0xfffefefe),
          appBar: renderAppbar(provider.mainPageIdx),
          body: IndexedStack(
            index: provider.mainPageIdx,
            children: [
              Feed(callback: (targets) => targetsOnFeedPage = targets),
              Alarm(callback: (targets) => targetsOnAlarmPage = targets),
              Chat(callback: (targets) => targetsOnChatPage = targets),
              Profile(callback: (targets) => targetsOnProfilePage = targets),
            ],
          ),
          bottomNavigationBar: CustomBottomNavigationBar(
            selectedIdx: provider.mainPageIdx,
            onTap: (idx) => provider.setMainPageIdx(idx),
          ),
        ),
      ),
    );
  }
}
