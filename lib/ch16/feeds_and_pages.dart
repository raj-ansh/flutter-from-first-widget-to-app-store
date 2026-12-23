import 'package:html/parser.dart' as html;
import 'package:xml/xml.dart';

// #docregion rss
/// One entry of an RSS feed, such as the shop's "new products" feed.
class FeedItem {
  const FeedItem({required this.title, required this.link, this.published});

  final String title;
  final Uri link;
  final DateTime? published;
}

/// Reads the items of an RSS 2.0 document. Items without a title or a
/// link are skipped; a document that is not XML throws an
/// [XmlParserException], which is a [FormatException].
List<FeedItem> parseRss(String source) {
  final document = XmlDocument.parse(source);
  return [
    for (final item in document.findAllElements('item'))
      if (item.getElement('title')?.innerText.trim() case final title?
          when title.isNotEmpty)
        if (item.getElement('link')?.innerText.trim() case final link?)
          FeedItem(
            title: title,
            link: Uri.parse(link),
            published: _rfc822(item.getElement('pubDate')?.innerText),
          ),
  ];
}
// #enddocregion rss

/// Parses RSS dates such as 'Tue, 03 Nov 2026 09:30:00 GMT' (UTC only).
DateTime? _rfc822(String? text) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final parts = text?.trim().split(RegExp(r'\s+'));
  if (parts == null || parts.length < 5) return null;
  final [_, day, month, year, time, ...] = parts;
  final hms = time.split(':').map(int.tryParse).toList();
  final m = months.indexOf(month) + 1;
  final d = int.tryParse(day);
  final y = int.tryParse(year);
  if (m == 0 || d == null || y == null || hms.length != 3) return null;
  if (hms.contains(null)) return null;
  return DateTime.utc(y, m, d, hms[0]!, hms[1]!, hms[2]!);
}

// #docregion build
/// Writes orders as XML, for a partner system that does not speak JSON.
String ordersToXml(List<Map<String, Object?>> orders) {
  final builder = XmlBuilder()..processing('xml', 'version="1.0"');
  builder.element(
    'orders',
    nest: () {
      for (final order in orders) {
        builder.element(
          'order',
          attributes: {'id': '${order['id']}'},
          nest: () {
            // Text is escaped for us: "A & B" becomes "A &amp; B".
            builder.element('customer', nest: '${order['customer']}');
            builder.element('total', nest: '${order['total']}');
          },
        );
      }
    },
  );
  return builder.buildDocument().toXmlString(pretty: true);
}
// #enddocregion build

// #docregion html
/// What a link preview needs from a web page.
class PageSummary {
  const PageSummary({
    required this.title,
    this.description,
    this.links = const [],
  });

  final String title;
  final String? description;
  final List<Uri> links;
}

/// Reads a page's title, description and links. The HTML parser never
/// throws: like a browser, it repairs broken markup as best it can.
PageSummary summarizePage(String source, Uri pageUrl) {
  final document = html.parse(source);
  final description = document
      .querySelector('meta[name="description"]')
      ?.attributes['content'];
  return PageSummary(
    title: document.querySelector('title')?.text.trim() ?? pageUrl.host,
    description: description,
    links: [
      for (final a in document.querySelectorAll('a[href]'))
        // Relative links ("/sale") are resolved against the page's URL.
        if (Uri.tryParse(a.attributes['href']!) case final href?)
          pageUrl.resolveUri(href),
    ],
  );
}
// #enddocregion html
