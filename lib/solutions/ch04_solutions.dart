/// Solutions to the starred exercises of Chapter 4 (Appendix E).
library;

// #docregion contact
class Contact {
  const Contact({required this.name, required this.email, this.phone});

  /// Parses 'Asha,asha@example.com,555-0101'. The phone is optional:
  /// 'Asha,asha@example.com' works too.
  factory Contact.fromCsv(String line) {
    final parts = line.split(',').map((part) => part.trim()).toList();
    return switch (parts) {
      [final name, final email] => Contact(name: name, email: email),
      [final name, final email, final phone] => Contact(
        name: name,
        email: email,
        phone: phone.isEmpty ? null : phone,
      ),
      _ => throw FormatException('Expected 2 or 3 fields', line),
    };
  }

  final String name;
  final String email;
  final String? phone;

  // #enddocregion contact
  // #docregion equality
  @override
  bool operator ==(Object other) =>
      other is Contact &&
      other.name == name &&
      other.email == email &&
      other.phone == phone;

  @override
  int get hashCode => Object.hash(name, email, phone);

  @override
  String toString() =>
      'Contact($name, $email${phone == null ? '' : ', $phone'})';
  // #enddocregion equality
  // #docregion contact
}
// #enddocregion contact

// #docregion load-state
sealed class LoadState<T> {
  const LoadState();
}

final class Loading<T> extends LoadState<T> {
  const Loading();
}

final class Loaded<T> extends LoadState<T> {
  const Loaded(this.data);
  final T data;
}

final class LoadError<T> extends LoadState<T> {
  const LoadError(this.message);
  final String message;
}

String render(LoadState<List<String>> state) => switch (state) {
  Loading() => 'Loading...',
  Loaded(data: []) => 'Nothing here yet.',
  Loaded(:final data) => data.join(', '),
  LoadError(:final message) => 'Error: $message',
};
// #enddocregion load-state
