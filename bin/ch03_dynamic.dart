// Chapter 3: dynamic versus Object?.
void main() {
  // #docregion dynamic
  dynamic anything = 'text';
  print(anything.length); // compiles: checks happen only at run time
  anything = 42;
  try {
    print(anything.length); // int has no length: fails at run time
  } on NoSuchMethodError {
    print('NoSuchMethodError: int has no getter "length"');
  }

  Object? something = 'text';
  // print(something.length); // Error at compile time: Object? has no length
  if (something is String) {
    print(something.length); // promoted to String
  }
  something = 42;
  print(something.runtimeType);
  // #enddocregion dynamic
}
