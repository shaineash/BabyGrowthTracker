/// One item in the father's "Preparing for Our Baby" checklist.
class PrepItem {
  PrepItem({required this.id, required this.text});

  final String id;
  String text;

  Map<String, dynamic> toMap() => {'id': id, 'text': text};

  factory PrepItem.fromMap(Map<String, dynamic> m) =>
      PrepItem(id: (m['id'] ?? '').toString(), text: (m['text'] ?? '').toString());
}

/// A group of checklist items (e.g. "Hospital Preparation").
class PrepGroup {
  PrepGroup({required this.id, required this.title, required this.items});

  final String id;
  String title;
  final List<PrepItem> items;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'items': items.map((i) => i.toMap()).toList(),
      };

  factory PrepGroup.fromMap(Map<String, dynamic> m) => PrepGroup(
        id: (m['id'] ?? '').toString(),
        title: (m['title'] ?? '').toString(),
        items: ((m['items'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => PrepItem.fromMap(e.cast<String, dynamic>()))
            .toList(),
      );
}