import 'package:material_ui/material_ui.dart';

/// Text input basics: a controller, decoration, keyboards, a password field
/// and a multi-line field with a character limit.
class TextFieldDemo extends StatefulWidget {
  const TextFieldDemo({super.key});

  @override
  State<TextFieldDemo> createState() => _TextFieldDemoState();
}

class _TextFieldDemoState extends State<TextFieldDemo> {
  // #docregion controller
  final _search = TextEditingController();
  final _searches = <String>[];

  @override
  void initState() {
    super.initState();
    // Rebuild whenever the text changes, so the clear button can appear.
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose(); // a controller holds resources: always dispose it
    super.dispose();
  }
  // #enddocregion controller

  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Text fields')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // #docregion decoration
          TextField(
            controller: _search,
            decoration: InputDecoration(
              labelText: 'Search products',
              hintText: 'for example, desk lamp',
              helperText: 'Press Enter to search',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.clear),
                      onPressed: _search.clear,
                    ),
              border: const OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.search,
            onSubmitted: (value) => setState(() => _searches.add(value)),
          ),
          // #enddocregion decoration
          const SizedBox(height: 8),
          Text('Searches: ${_searches.join(', ')}'),
          const SizedBox(height: 24),
          // #docregion keyboard
          const TextField(
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            autofillHints: [AutofillHints.email],
            decoration: InputDecoration(labelText: 'Email'),
          ),
          const TextField(
            keyboardType: TextInputType.phone,
            autofillHints: [AutofillHints.telephoneNumber],
            decoration: InputDecoration(labelText: 'Phone'),
          ),
          // #enddocregion keyboard
          // #docregion password
          TextField(
            obscureText: _obscure,
            enableSuggestions: false,
            autocorrect: false,
            autofillHints: const [AutofillHints.password],
            decoration: InputDecoration(
              labelText: 'Password',
              suffixIcon: IconButton(
                tooltip: _obscure ? 'Show password' : 'Hide password',
                icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          // #enddocregion password
          const SizedBox(height: 24),
          // #docregion multiline
          const TextField(
            minLines: 3,
            maxLines: 6,
            maxLength: 280,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Review',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          // #enddocregion multiline
        ],
      ),
    );
  }
}
