class OAuthScopeException implements Exception {
  const OAuthScopeException({this.requiredScopes, this.message});

  final List<String>? requiredScopes;
  final String? message;

  @override
  String toString() => message ?? "Additional permissions required";
}
