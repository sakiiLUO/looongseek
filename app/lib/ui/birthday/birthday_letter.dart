import 'dart:ui' show Locale;

/// The birthday letter, kept apart from the app's ARB strings on purpose.
///
/// The rest of the interface ships two locales (zh_CN, en). A letter is content,
/// not chrome: it is written by one person for one person, and a new language
/// must not mean translating 7,900 UI keys. Add an entry to [letters] and the
/// letter follows the system language; anything unsupported falls back to
/// English.
///
/// Keys are language codes; `zh` covers zh_CN / zh_TW until someone writes a
/// Traditional Chinese copy.
class BirthdayLetter {
  const BirthdayLetter({
    required this.to,
    required this.body,
    required this.closing,
    required this.signature,
  });

  /// The salutation, e.g. `to 冯长志：`.
  final String to;

  /// The letter itself; blank lines separate paragraphs.
  final String body;

  /// The line above the signature.
  final String closing;

  /// Who signed it.
  final String signature;
}

const letters = <String, BirthdayLetter>{
  'zh': BirthdayLetter(
    to: 'to 冯长志：',
    body: '转眼间你就 18 岁了，时间过得真的好快。\n\n'
        '回想跟你在团学里面慢慢熟络，到后面一起干活逃晚修（我现在还记得高二下期末大晚上跑路的时候在楼梯下面躲杨炎的事），'
        '一起去鼎湖山祈福（虽然两个地理生一起迷路了），谈个恋爱一起当难兄难弟……人生很漫长，继续耍起吧。\n\n'
        '我发现了一个猎奇的事实：要是让我说好朋友的优点，我可能真说不出来几个，过命的兄弟更是。'
        '优点还需要用言行来表述吗？这些早在现实里体现得淋漓尽致了。'
        '好多东西都是你带我入门的，感谢你给我打开了一扇新世界的大门，感谢你的义气帮了我很多。\n\n'
        '十八岁，是少年和成年人之间那道窄门。推开之前，世界是别人搭好的布景；'
        '推开之后，风是真的，路是真的，在路上受的痛也是真的。但是天宽地阔，也是真的。\n\n'
        '十八岁不狂，什么时候狂。青春就这么一段时间，勇敢地去闯出属于你自己的人生吧。祝你万事顺遂。',
    closing: '生日快乐。从今天开始，你就是你自己的作者。',
    signature: '罗子钧',
  ),
  'en': BirthdayLetter(
    to: 'to Changzhi Feng:',
    body: "You're 18 already, and the time really did go by fast.\n\n"
        'I still remember getting to know you in the student union, then skipping evening study to get work done '
        'together (and hiding under the stairs from Yang Yan that night at the end of the term — I remember it '
        'clearly), going up Dinghu Mountain to pray (two geography students, hopelessly lost), being lovelorn '
        'together and miserable together... Life is long. Keep playing.\n\n'
        "Here's an odd thing I found: if you ask me to list a good friend's virtues, I can barely name one — and "
        "for a brother who'd die for you, even less. Virtues don't need saying; they've been showing in everything "
        'you do. A lot of what I know, you were the one who opened the door to. Thank you for that, and for having '
        'my back.\n\n'
        'Eighteen is the narrow gate between being a boy and being a man. Before you push it open, the world is a '
        'set already built by someone else; after, the wind is real, the road is real, and so is the pain you meet '
        'on it. But the sky being wide and the ground being broad — that is real too.\n\n'
        "If you don't go wild at eighteen, then when? Youth lasts only so long. Go carve out a life that belongs "
        'to you. May everything go your way.',
    closing: 'Happy birthday. From today on, you are the author of your own story.',
    signature: 'Zijun Luo',
  ),
};

/// The letter for [locale], falling back to English.
BirthdayLetter letterFor(Locale locale) =>
    letters[locale.languageCode] ?? letters['en'] ?? letters.values.first;
