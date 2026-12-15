class TemgundrapDescriptionTemplates {
  const TemgundrapDescriptionTemplates(this.entries);

  final Map<String, List<String>> entries;

  static String typeKey(String value) => value
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase()
      .trim()
      .replaceAll(RegExp(r'\s+'), ' ');

  List<String> optionsFor(Iterable<String> types) {
    final keys = types.map(typeKey).toSet();
    if (keys.length != 1 || keys.single.isEmpty) return const [];
    return {
      for (final entry in entries.entries)
        if (typeKey(entry.key) == keys.single)
          for (final text in entry.value)
            if (text.trim().isNotEmpty) text.trim(),
    }.toList(growable: false);
  }
}
