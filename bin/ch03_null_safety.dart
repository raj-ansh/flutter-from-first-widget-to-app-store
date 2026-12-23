// Chapter 3: sound null safety.

// #docregion lengths
int lengthOrZero(String? text) {
  if (text == null) {
    return 0;
  }
  // Type promotion: inside this branch `text` is a non-nullable String.
  return text.length;
}
// #enddocregion lengths

/// Returns a nickname, or null when the person has none.
String? lookupNickname(String name) => name == 'Asha' ? 'Ash' : null;

// #docregion late
class ReportScreen {
  // Initialized later, but guaranteed to be set before it is read.
  late final String title;

  void load() {
    title = 'Monthly report';
  }
}
// #enddocregion late

void main() {
  // #docregion basics
  const String name = 'Ravi'; // can never be null
  String? nickname = lookupNickname(name); // may be null

  print(name.length);
  // print(nickname.length); // Error: nickname might be null

  print(nickname?.length); // null-aware access: prints null
  print(nickname ?? 'no nickname'); // if-null operator

  nickname ??= 'R'; // assign only if currently null
  print(nickname.length); // promoted to String after assignment
  // #enddocregion basics

  print(lengthOrZero(null));
  print(lengthOrZero('Flutter'));

  // #docregion bang
  final Map<String, int> stock = {'apples': 12};
  final int? maybeCount = stock['apples']; // map lookups return int?
  final int count = maybeCount!; // "I am sure it is not null"
  print(count);
  // stock['pears']! would throw at run time because the key is missing.
  // #enddocregion bang

  final report = ReportScreen()..load();
  print(report.title);
}
