class RemoteEntry {
  const RemoteEntry({required this.name, required this.url, required this.webUrl, this.pending = false});

  final String name;
  final String url;
  final String webUrl;
  final bool pending;

  (String, String) get link => (url, webUrl);

  RemoteEntry copyWith({String? name, String? url, String? webUrl, bool? pending}) => RemoteEntry(
    name: name ?? this.name,
    url: url ?? this.url,
    webUrl: webUrl ?? this.webUrl,
    pending: pending ?? this.pending,
  );
}
