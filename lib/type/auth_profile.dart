import 'package:GitSync/type/git_provider.dart';

const Object _unset = Object();

class AuthProfile {
  const AuthProfile({
    required this.id,
    required this.provider,
    required this.account,
    this.username = '',
    this.email = '',
    this.token = '',
    this.scopedOauth = false,
    this.sshPrivateKey = '',
    this.sshPassphrase = '',
    this.name,
    this.host = '',
  });

  final String id;
  final GitProvider provider;
  final String account;
  final String username;
  final String email;
  final String token;
  final bool scopedOauth;
  final String sshPrivateKey;
  final String sshPassphrase;
  final String? name;
  final String host;

  String get method => switch (provider) {
    GitProvider.GITHUB => scopedOauth ? 'GitHub App' : 'GitHub OAuth',
    GitProvider.GITLAB => 'GitLab OAuth',
    GitProvider.GITEA => 'Gitea OAuth',
    GitProvider.CODEBERG => 'Codeberg OAuth',
    GitProvider.HTTPS => 'HTTPS',
    GitProvider.SSH => 'SSH key',
  };

  String get methodLabel => switch (provider) {
    GitProvider.GITHUB => 'GitHub',
    GitProvider.GITLAB => 'GitLab',
    GitProvider.GITEA => 'Gitea',
    GitProvider.CODEBERG => 'Codeberg',
    GitProvider.HTTPS => 'HTTPS',
    GitProvider.SSH => 'SSH',
  };

  String get defaultName => '$methodLabel · $account';

  String get label => (name != null && name!.trim().isNotEmpty) ? name!.trim() : defaultName;

  bool get isSignedIn => provider == GitProvider.SSH ? sshPrivateKey.trim().isNotEmpty : token.trim().isNotEmpty;

  bool get isOAuth => provider.isOAuthProvider;

  AuthProfile copyWith({
    String? id,
    GitProvider? provider,
    String? account,
    String? username,
    String? email,
    String? token,
    bool? scopedOauth,
    String? sshPrivateKey,
    String? sshPassphrase,
    Object? name = _unset,
    String? host,
  }) => AuthProfile(
    id: id ?? this.id,
    provider: provider ?? this.provider,
    account: account ?? this.account,
    username: username ?? this.username,
    email: email ?? this.email,
    token: token ?? this.token,
    scopedOauth: scopedOauth ?? this.scopedOauth,
    sshPrivateKey: sshPrivateKey ?? this.sshPrivateKey,
    sshPassphrase: sshPassphrase ?? this.sshPassphrase,
    name: identical(name, _unset) ? this.name : name as String?,
    host: host ?? this.host,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'provider': provider.name,
    'account': account,
    'username': username,
    'email': email,
    'token': token,
    'scopedOauth': scopedOauth,
    'sshPrivateKey': sshPrivateKey,
    'sshPassphrase': sshPassphrase,
    'name': name,
    'host': host,
  };

  static AuthProfile fromJson(Map<String, dynamic> json) => AuthProfile(
    id: '${json['id'] ?? ''}',
    provider: GitProvider.values.firstWhere((p) => p.name == json['provider'], orElse: () => GitProvider.GITHUB),
    account: '${json['account'] ?? ''}',
    username: '${json['username'] ?? ''}',
    email: '${json['email'] ?? ''}',
    token: '${json['token'] ?? ''}',
    scopedOauth: json['scopedOauth'] == true,
    sshPrivateKey: '${json['sshPrivateKey'] ?? ''}',
    sshPassphrase: '${json['sshPassphrase'] ?? ''}',
    name: json['name'] is String ? json['name'] as String : null,
    host: '${json['host'] ?? ''}',
  );
}
