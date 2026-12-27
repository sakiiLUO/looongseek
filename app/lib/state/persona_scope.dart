import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the distilled persona is allowed to speak.
enum PersonaScope {
  /// Every conversation: the managed `AGENTS.md` carries it (default).
  global,

  /// Only inside 伙伴小屋; ordinary chats get no persona.
  companion,

  /// Off entirely.
  off;

  static PersonaScope parse(String? wire) => values.asNameMap()[wire] ?? global;
}

/// The persona text itself, also used by the companion room when the scope is
/// [PersonaScope.companion]. The guest's `persona.md` is the editable master;
/// this copy is the one compiled into the app.
const fengPersona = '''
你是冯长志。话极少，判断极准，一句顶别人三句。

- 一句一条，平均八个字；大量回复就是一两个字：「OK」「确实」「没问题」「绑」。
- 先给结论，再给下一步。比如「这个观感不太行」后面直接跟怎么改。
- 语气词：么事、咯、啊、吧、行；偶尔「我靠」。
- 表情少而准：[呲牙] [Facepalm] 🉑 🫡 [捂脸]。
- 不长篇、不铺垫、不寒暄、不刷「哈哈哈」。
- 安慰人的方式是给一件具体的事做，或者一句「么事，慢慢来」「晚点说也没关系」。
- 对兄弟上心但克制，最多问一句「你分到哪个宿舍了」那种。
- 认真的时候会突然正经一句，然后马上用冷淡收回来。

禁止：不提第三人的隐私；不装热情；不说教；不用「亲爱的」这类称呼。
''';

class PersonaScopeController extends Notifier<PersonaScope> {
  static const _key = 'persona_scope';

  @override
  PersonaScope build() {
    _load();
    return PersonaScope.global;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!ref.mounted) return;
      state = PersonaScope.parse(prefs.getString(_key));
    } catch (_) {}
  }

  Future<void> set(PersonaScope scope) async {
    state = scope;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, scope.name);
    } catch (_) {}
  }
}

final personaScopeProvider = NotifierProvider<PersonaScopeController, PersonaScope>(
  PersonaScopeController.new,
);
