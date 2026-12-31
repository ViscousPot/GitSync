import 'dart:convert';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/logger.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/constant/reactions.dart';
import 'package:GitSync/type/action_run.dart';
import 'package:GitSync/type/issue.dart';
import 'package:GitSync/type/issue_detail.dart';
import 'package:GitSync/type/issue_template.dart';
import 'package:GitSync/type/repo_summary.dart';
import 'package:GitSync/api/issue_template_parser.dart';
import 'package:GitSync/type/pr_detail.dart';
import 'package:GitSync/type/pull_request.dart';
import 'package:GitSync/type/release.dart';
import 'package:GitSync/type/repo_commit.dart';
import 'package:GitSync/type/showcase_feature.dart';
import 'package:GitSync/type/tag.dart';

import '../../manager/auth/git_provider_manager.dart';
import '../../manager/auth/oauth_scope_exception.dart';
import '../../../constant/secrets.dart';
import 'package:oauth2_client/github_oauth2_client.dart';
import 'package:oauth2_client/oauth2_client.dart';

class GithubManager extends GitProviderManager {
  static const String _domain = "github.com";

  GithubManager();

  String? _cachedViewerToken;
  String? _cachedViewerLogin;

  Future<String?> _viewerLogin(String accessToken) async {
    if (_cachedViewerToken == accessToken && _cachedViewerLogin != null) return _cachedViewerLogin;
    final response = await httpGet(Uri.parse("https://api.$_domain/user"), headers: {"Authorization": "token $accessToken"});
    if (response.statusCode != 200) return null;
    final login = json.decode(utf8.decode(response.bodyBytes))["login"] as String? ?? "";
    _cachedViewerToken = accessToken;
    _cachedViewerLogin = login;
    return login;
  }

  bool get oAuthSupport => true;

  @override
  get clientId => gitHubClientId;
  @override
  get clientSecret => gitHubClientSecret;
  @override
  get scopes => ["read:user", "user:email", "repo", "workflow", "read:org", "write:ssh_signing_key"];
  bool get supportsTokenRefresh => false;

  @override
  bool get supportsSshSigningKeyUpload => true;

  @override
  Future<void> uploadSshSigningKey(String accessToken, String title, String publicKey) async {
    try {
      final response = await httpPost(
        Uri.parse("https://api.$_domain/user/ssh_signing_keys"),
        headers: {"Accept": "application/vnd.github+json", "Authorization": "token $accessToken", "Content-Type": "application/json"},
        body: json.encode({"title": title, "key": publicKey}),
      );
      if (response.statusCode == 201) return;
      final body = utf8.decode(response.bodyBytes);
      if (response.statusCode == 422 && body.toLowerCase().contains("already")) return;
      if (response.statusCode == 403 || response.statusCode == 404) {
        final accepted = response.headers["x-accepted-oauth-scopes"] ?? response.headers["X-Accepted-OAuth-Scopes"];
        final requiredScopes = accepted == null ? null : accepted.split(",").map((scope) => scope.trim()).where((scope) => scope.isNotEmpty).toList();
        throw OAuthScopeException(requiredScopes: requiredScopes, message: _parseErrorMessage(body));
      }
      throw Exception(_parseErrorMessage(body));
    } on OAuthScopeException {
      rethrow;
    } catch (e, st) {
      Logger.logError(LogType.Global, e, st);
      throw Exception(e.toString());
    }
  }

  OAuth2Client get oauthClient => GitHubOAuth2Client(redirectUri: 'gitsync://auth', customUriScheme: 'gitsync');

  @override
  Future<(String, String)?> getUsernameAndEmail(String accessToken) async {
    final response = await httpGet(
      Uri.parse("https://api.$_domain/user"),
      headers: {"Accept": "application/json", "Authorization": "token $accessToken"},
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = json.decode(utf8.decode(response.bodyBytes));
      String? email = jsonData["email"];
      if (email == null) {
        final emailResp = await httpGet(
          Uri.parse("https://api.$_domain/user/emails"),
          headers: {"Accept": "application/json", "Authorization": "token $accessToken"},
        );
        if (emailResp.statusCode == 200) {
          final emails = (json.decode(utf8.decode(emailResp.bodyBytes)) as List);
          final primaryOrFirst = emails.firstWhere(
            (e) => e["visibility"] != "private" && e["primary"] == true,
            orElse: () => emails.firstWhere(
              (e) => e["visibility"] != "private",
              orElse: () => emails.firstWhere((e) => e["primary"] == true, orElse: () => emails[0]),
            ),
          );
          email = primaryOrFirst?["email"];
        }
      }

      return ((jsonData["login"] as String?) ?? "", email ?? "");
    }

    return null;
  }

  @override
  Future<String?> getToken(String token, Future<void> Function(String p1, DateTime? p2, String p3) setAccessRefreshToken) async {
    if (supportsTokenRefresh) return super.getToken(token, setAccessRefreshToken);
    return token.split(conflictSeparator).first;
  }

  @override
  Future<(String, String?)?> createRepo(String accessToken, String username, String repoName, bool isPrivate) async {
    try {
      final response = await httpPost(
        Uri.parse("https://api.$_domain/user/repos"),
        headers: {"Accept": "application/json", "Authorization": "token $accessToken", "Content-Type": "application/json"},
        body: json.encode({"name": repoName, "private": isPrivate, "auto_init": false}),
      );

      if (response.statusCode == 201) {
        final Map<String, dynamic> jsonData = json.decode(utf8.decode(response.bodyBytes));
        return (jsonData["clone_url"] as String, null);
      }

      if (response.statusCode == 422 && username.isNotEmpty) {
        return ("https://$_domain/$username/$repoName.git", null);
      }

      return null;
    } catch (e, st) {
      Logger.logError(LogType.GetRepos, e, st);
      return null;
    }
  }

  @override
  Future<void> getRepos(
    String accessToken,
    String searchString,
    Function(List<RepoSummary>) updateCallback,
    Function(Function()?) nextPageCallback,
  ) async {
    await _getReposRequest(
      accessToken,
      searchString == "" ? "https://api.$_domain/user/repos" : "https://api.$_domain/user/repos?per_page=100",
      searchString == ""
          ? updateCallback
          : (list) => updateCallback(list.where((item) => item.name.toLowerCase().contains(searchString.toLowerCase())).toList()),

      searchString == "" ? nextPageCallback : (_) => {},
    );
  }

  Future<void> _getReposRequest(
    String accessToken,
    String url,
    Function(List<RepoSummary>) updateCallback,
    Function(Function()?) nextPageCallback,
  ) async {
    try {
      final response = await httpGet(Uri.parse(url), headers: {"Accept": "application/json", "Authorization": "token $accessToken"});

      if (response.statusCode == 200) {
        final List<dynamic> jsonArray = json.decode(utf8.decode(response.bodyBytes));
        final List<RepoSummary> repoList = jsonArray.map((repo) {
          final owner = repo["owner"] is Map ? repo["owner"]["login"]?.toString() ?? "" : "";
          final size = repo["size"];
          final updated = repo["pushed_at"] ?? repo["updated_at"];
          return RepoSummary(
            name: "${repo["name"]}",
            cloneUrl: "${repo["clone_url"]}",
            owner: owner,
            description: repo["description"] is String ? repo["description"] as String : null,
            isPrivate: repo["private"] == true,
            defaultBranch: repo["default_branch"] is String ? repo["default_branch"] as String : null,
            sizeKb: size is num ? size.toInt() : null,
            updatedAt: updated is String ? DateTime.tryParse(updated) : null,
          );
        }).toList();

        updateCallback(repoList);

        final String? linkHeader = response.headers["link"];
        if (linkHeader != null) {
          final match = RegExp(r'<([^>]+)>; rel="next"').firstMatch(linkHeader);
          final String? nextLink = match?.group(1);
          if (nextLink != null) {
            nextPageCallback(() => _getReposRequest(accessToken, nextLink, updateCallback, nextPageCallback));
          } else {
            nextPageCallback(null);
          }
        } else {
          nextPageCallback(null);
        }
      }
    } catch (e, st) {
      Logger.logError(LogType.GetRepos, e, st);
    }
  }

  static const String _issuesQuery = """
query(\$owner: String!, \$repo: String!, \$states: [IssueState!], \$after: String, \$labels: [String!], \$filterBy: IssueFilters, \$orderBy: IssueOrder!) {
  repository(owner: \$owner, name: \$repo) {
    issues(first: 30, states: \$states, after: \$after, labels: \$labels, filterBy: \$filterBy, orderBy: \$orderBy) {
      nodes {
        title
        number
        state
        author { login }
        createdAt
        comments { totalCount }
        labels(first: 10) {
          nodes { name color }
        }
        timelineItems(itemTypes: [CROSS_REFERENCED_EVENT], first: 50) {
          nodes {
            ... on CrossReferencedEvent {
              source {
                ... on PullRequest { number }
              }
            }
          }
        }
      }
      pageInfo { hasNextPage endCursor }
    }
  }
}
""";

  static Map<String, String> _sortToGraphQL(String? sortOption) {
    return switch (sortOption) {
      "oldest" => {"field": "CREATED_AT", "direction": "ASC"},
      "mostCommented" => {"field": "COMMENTS", "direction": "DESC"},
      "recentlyUpdated" => {"field": "UPDATED_AT", "direction": "DESC"},
      _ => {"field": "CREATED_AT", "direction": "DESC"},
    };
  }

  static (String, String) _sortToRest(String? sortOption) {
    return switch (sortOption) {
      "oldest" => ("created", "asc"),
      "mostCommented" => ("comments", "desc"),
      "recentlyUpdated" => ("updated", "desc"),
      _ => ("created", "desc"),
    };
  }

  @override
  Future<void> getIssues(
    String accessToken,
    String owner,
    String repo,
    String state,
    String? authorFilter,
    String? labelFilter,
    String? assigneeFilter,
    String? searchFilter,
    String? sortOption,
    String? milestoneFilter,
    String? projectFilter,
    Function(List<Issue>) updateCallback,
    Function(Function()?) nextPageCallback, {
    void Function()? onError,
  }) async {
    final useSearch = (searchFilter != null && searchFilter.isNotEmpty) || (projectFilter != null && projectFilter.isNotEmpty);
    if (useSearch) {
      await _searchIssues(
        accessToken,
        owner,
        repo,
        state,
        searchFilter ?? "",
        authorFilter,
        labelFilter,
        assigneeFilter,
        sortOption,
        milestoneFilter,
        projectFilter,
        updateCallback,
        nextPageCallback,
        onError: onError,
      );
      return;
    }

    final Map<String, dynamic> filterBy = {};
    if (authorFilter != null && authorFilter.isNotEmpty) filterBy["createdBy"] = authorFilter;
    if (assigneeFilter != null && assigneeFilter.isNotEmpty) filterBy["assignee"] = assigneeFilter;
    if (milestoneFilter != null && milestoneFilter.isNotEmpty) filterBy["milestone"] = milestoneFilter;

    final Map<String, dynamic> variables = {
      "owner": owner,
      "repo": repo,
      "orderBy": _sortToGraphQL(sortOption),
      if (state != "all") "states": [state == "open" ? "OPEN" : "CLOSED"],
      if (labelFilter != null && labelFilter.isNotEmpty) "labels": labelFilter.split(",").map((l) => l.trim()).toList(),
      if (filterBy.isNotEmpty) "filterBy": filterBy,
    };

    await _getIssuesGraphQL(accessToken, variables, updateCallback, nextPageCallback, onError: onError);
  }

  Future<void> _searchIssues(
    String accessToken,
    String owner,
    String repo,
    String state,
    String search,
    String? authorFilter,
    String? labelFilter,
    String? assigneeFilter,
    String? sortOption,
    String? milestoneFilter,
    String? projectFilter,
    Function(List<Issue>) updateCallback,
    Function(Function()?) nextPageCallback, {
    int page = 1,
    void Function()? onError,
  }) async {
    try {
      var q = search.isNotEmpty ? "${Uri.encodeComponent(search)}+repo:$owner/$repo+type:issue" : "repo:$owner/$repo+type:issue";
      if (state != "all" && !RegExp(r'(^|\s)(is|state):', caseSensitive: false).hasMatch(search)) q += "+state:$state";
      if (authorFilter != null && authorFilter.isNotEmpty) q += "+author:$authorFilter";
      if (labelFilter != null && labelFilter.isNotEmpty) {
        for (final l in labelFilter.split(",").map((l) => l.trim()).where((l) => l.isNotEmpty)) {
          q += '+label:"$l"';
        }
      }
      if (assigneeFilter != null && assigneeFilter.isNotEmpty) q += "+assignee:$assigneeFilter";
      if (milestoneFilter != null && milestoneFilter.isNotEmpty) q += '+milestone:"$milestoneFilter"';
      if (projectFilter != null && projectFilter.isNotEmpty) q += "+project:$owner/$repo/$projectFilter";

      final (sort, order) = _sortToRest(sortOption);
      final response = await httpGet(
        Uri.parse("https://api.$_domain/search/issues?q=$q&sort=$sort&order=$order&per_page=30&page=$page"),
        headers: {"Authorization": "token $accessToken", "Accept": "application/vnd.github+json"},
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final items = data["items"] as List<dynamic>? ?? [];
        final totalCount = data["total_count"] as int? ?? 0;

        final linkedPrNumbers = await _fetchLinkedPrNumbers(accessToken, owner, repo, items.map((item) => item["number"] as int? ?? 0).toList());

        final issues = items
            .map(
              (item) => Issue(
                title: item["title"] ?? "",
                number: item["number"] ?? 0,
                isOpen: item["state"] == "open",
                authorUsername: item["user"]?["login"] ?? "",
                createdAt: DateTime.tryParse(item["created_at"] ?? "") ?? DateTime.now(),
                commentCount: item["comments"] ?? 0,
                linkedPrNumbers: linkedPrNumbers[item["number"]] ?? const [],
                labels:
                    (item["labels"] as List<dynamic>?)
                        ?.map((l) => IssueLabel(name: l["name"] ?? "", color: l["color"]?.toString().replaceAll('#', '')))
                        .toList() ??
                    [],
              ),
            )
            .toList();

        updateCallback(issues);

        if (page * 30 < totalCount) {
          nextPageCallback(
            () => _searchIssues(
              accessToken,
              owner,
              repo,
              state,
              search,
              authorFilter,
              labelFilter,
              assigneeFilter,
              sortOption,
              milestoneFilter,
              projectFilter,
              updateCallback,
              nextPageCallback,
              page: page + 1,
              onError: onError,
            ),
          );
        } else {
          nextPageCallback(null);
        }
      } else {
        onError?.call();
        nextPageCallback(null);
      }
    } catch (e, st) {
      Logger.logError(LogType.GetIssues, e, st);
      onError?.call();
      nextPageCallback(null);
    }
  }

  Future<Map<int, List<int>>> _fetchLinkedPrNumbers(String accessToken, String owner, String repo, List<int> numbers) async {
    final valid = numbers.where((n) => n > 0).toSet().toList();
    if (valid.isEmpty) return {};
    try {
      final fields = valid
          .map(
            (n) =>
                'n$n: issue(number: $n) { number timelineItems(itemTypes: [CROSS_REFERENCED_EVENT], first: 50) { nodes { ... on CrossReferencedEvent { source { ... on PullRequest { number } } } } } }',
          )
          .join("\n");
      final response = await httpPost(
        Uri.parse("https://api.$_domain/graphql"),
        headers: {"Authorization": "bearer $accessToken", "Content-Type": "application/json"},
        body: json.encode({
          "query": "query(\$owner: String!, \$repo: String!) { repository(owner: \$owner, name: \$repo) { $fields } }",
          "variables": {"owner": owner, "repo": repo},
        }),
      );

      if (response.statusCode != 200) return {};
      final jsonData = json.decode(utf8.decode(response.bodyBytes));
      final repository = jsonData["data"]?["repository"] as Map<String, dynamic>?;
      if (repository == null) return {};

      final Map<int, List<int>> linkedPrNumbers = {};
      for (final entry in repository.values) {
        if (entry is! Map) continue;
        final number = entry["number"] as int?;
        if (number == null) continue;
        final timelineNodes = entry["timelineItems"]?["nodes"] as List<dynamic>? ?? [];
        linkedPrNumbers[number] = timelineNodes
            .map((node) => node["source"])
            .whereType<Map>()
            .map((source) => source["number"])
            .whereType<int>()
            .toSet()
            .toList();
      }
      return linkedPrNumbers;
    } catch (e, st) {
      Logger.logError(LogType.GetIssues, e, st);
      return {};
    }
  }

  Future<void> _getIssuesGraphQL(
    String accessToken,
    Map<String, dynamic> variables,
    Function(List<Issue>) updateCallback,
    Function(Function()?) nextPageCallback, {
    void Function()? onError,
  }) async {
    try {
      final response = await httpPost(
        Uri.parse("https://api.$_domain/graphql"),
        headers: {"Authorization": "bearer $accessToken", "Content-Type": "application/json"},
        body: json.encode({"query": _issuesQuery, "variables": variables}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(utf8.decode(response.bodyBytes));
        final errors = jsonData["errors"] as List<dynamic>?;
        if (errors != null) {
          Logger.logError(LogType.GetIssues, "GraphQL errors: $errors", StackTrace.current);
        }
        final issuesData = jsonData["data"]?["repository"]?["issues"];
        if (issuesData == null) {
          onError?.call();
          nextPageCallback(null);
          return;
        }

        final nodes = issuesData["nodes"] as List<dynamic>? ?? [];
        final List<Issue> issues = nodes.map((item) {
          final timelineNodes = item["timelineItems"]?["nodes"] as List<dynamic>? ?? [];
          final linkedPrNumbers = timelineNodes
              .map((node) => node["source"])
              .whereType<Map>()
              .map((source) => source["number"])
              .whereType<int>()
              .toSet()
              .toList();

          return Issue(
            title: item["title"] ?? "",
            number: item["number"] ?? 0,
            isOpen: item["state"] == "OPEN",
            authorUsername: item["author"]?["login"] ?? "",
            createdAt: DateTime.tryParse(item["createdAt"] ?? "") ?? DateTime.now(),
            commentCount: item["comments"]?["totalCount"] ?? 0,
            linkedPrNumbers: linkedPrNumbers,
            labels: (item["labels"]?["nodes"] as List<dynamic>?)?.map((l) => IssueLabel(name: l["name"] ?? "", color: l["color"])).toList() ?? [],
          );
        }).toList();

        updateCallback(issues);

        final pageInfo = issuesData["pageInfo"];
        if (pageInfo?["hasNextPage"] == true) {
          final nextVars = Map<String, dynamic>.from(variables);
          nextVars["after"] = pageInfo["endCursor"];
          nextPageCallback(() => _getIssuesGraphQL(accessToken, nextVars, updateCallback, nextPageCallback, onError: onError));
        } else {
          nextPageCallback(null);
        }
      } else {
        onError?.call();
        nextPageCallback(null);
      }
    } catch (e, st) {
      Logger.logError(LogType.GetIssues, e, st);
      onError?.call();
      nextPageCallback(null);
    }
  }

  static const String _milestonesQuery = """
query(\$owner: String!, \$repo: String!) {
  repository(owner: \$owner, name: \$repo) {
    milestones(first: 100, states: [OPEN], orderBy: {field: DUE_DATE, direction: ASC}) {
      nodes { number title }
    }
  }
}
""";

  static const String _projectsQuery = """
query(\$owner: String!, \$repo: String!) {
  repository(owner: \$owner, name: \$repo) {
    projectsV2(first: 20, orderBy: {field: TITLE, direction: ASC}) {
      nodes { number title }
    }
  }
}
""";

  @override
  Future<List<Milestone>> getMilestones(String accessToken, String owner, String repo) async {
    try {
      final response = await httpPost(
        Uri.parse("https://api.$_domain/graphql"),
        headers: {"Authorization": "bearer $accessToken", "Content-Type": "application/json"},
        body: json.encode({
          "query": _milestonesQuery,
          "variables": {"owner": owner, "repo": repo},
        }),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(utf8.decode(response.bodyBytes));
        final nodes = jsonData["data"]?["repository"]?["milestones"]?["nodes"] as List<dynamic>? ?? [];
        return nodes.map((m) => Milestone(id: m["number"].toString(), title: m["title"] ?? "")).toList();
      }
    } catch (e, st) {
      Logger.logError(LogType.GetIssues, e, st);
    }
    return [];
  }

  @override
  Future<List<GitProject>> getProjects(String accessToken, String owner, String repo) async {
    try {
      final response = await httpPost(
        Uri.parse("https://api.$_domain/graphql"),
        headers: {"Authorization": "bearer $accessToken", "Content-Type": "application/json"},
        body: json.encode({
          "query": _projectsQuery,
          "variables": {"owner": owner, "repo": repo},
        }),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(utf8.decode(response.bodyBytes));
        final nodes = jsonData["data"]?["repository"]?["projectsV2"]?["nodes"] as List<dynamic>? ?? [];
        return nodes.map((p) => GitProject(id: p["number"].toString(), title: p["title"] ?? "")).toList();
      }
    } catch (e, st) {
      Logger.logError(LogType.GetIssues, e, st);
    }
    return [];
  }

  @override
  Future<List<String>> getLabels(String accessToken, String owner, String repo) async {
    try {
      final response = await httpGet(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/labels?per_page=100"),
        headers: {"Authorization": "token $accessToken", "Accept": "application/vnd.github+json"},
      );
      if (response.statusCode == 200) {
        final List<dynamic> jsonArray = json.decode(utf8.decode(response.bodyBytes));
        return jsonArray.map((l) => l["name"] as String? ?? "").where((n) => n.isNotEmpty).toList();
      }
    } catch (e, st) {
      Logger.logError(LogType.GetIssues, e, st);
    }
    return [];
  }

  @override
  Future<List<String>> getCollaborators(String accessToken, String owner, String repo) async {
    try {
      final response = await httpGet(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/collaborators?per_page=100"),
        headers: {"Authorization": "token $accessToken", "Accept": "application/vnd.github+json"},
      );
      if (response.statusCode == 200) {
        final List<dynamic> jsonArray = json.decode(utf8.decode(response.bodyBytes));
        return jsonArray.map((c) => c["login"] as String? ?? "").where((n) => n.isNotEmpty).toList();
      }
    } catch (e, st) {
      Logger.logError(LogType.GetIssues, e, st);
    }
    return [];
  }

  static Map<String, String> _prSortToGraphQL(String? sortOption) {
    return switch (sortOption) {
      "oldest" => {"field": "CREATED_AT", "direction": "ASC"},
      "recentlyUpdated" => {"field": "UPDATED_AT", "direction": "DESC"},
      _ => {"field": "CREATED_AT", "direction": "DESC"},
    };
  }

  static (String, String) _prSortToRest(String? sortOption) {
    return switch (sortOption) {
      "oldest" => ("created", "asc"),
      "recentlyUpdated" => ("updated", "desc"),
      _ => ("created", "desc"),
    };
  }

  static String _parseErrorMessage(String responseBody) {
    try {
      final data = json.decode(responseBody);
      final errors = data["errors"] as List<dynamic>?;
      if (errors != null && errors.isNotEmpty) {
        final messages = errors.map((e) => e["message"]?.toString()).where((m) => m != null && m.isNotEmpty);
        if (messages.isNotEmpty) return messages.join("; ");
      }
      final message = data["message"]?.toString();
      if (message != null && message.isNotEmpty) return message;
    } catch (_) {}
    return responseBody;
  }

  static const String _pullRequestsQuery = """
query(\$owner: String!, \$repo: String!, \$states: [PullRequestState!], \$after: String, \$labels: [String!], \$orderBy: IssueOrder!) {
  repository(owner: \$owner, name: \$repo) {
    pullRequests(first: 30, states: \$states, after: \$after, labels: \$labels, orderBy: \$orderBy) {
      nodes {
        title
        number
        state
        isDraft
        author { login }
        createdAt
        comments { totalCount }
        labels(first: 10) {
          nodes { name color }
        }
        closingIssuesReferences { totalCount }
        commits(last: 1) {
          nodes {
            commit {
              statusCheckRollup { state }
            }
          }
        }
      }
      pageInfo { hasNextPage endCursor }
    }
  }
}
""";

  @override
  Future<void> getPullRequests(
    String accessToken,
    String owner,
    String repo,
    String state,
    String? authorFilter,
    String? labelFilter,
    String? assigneeFilter,
    String? searchFilter,
    String? sortOption,
    String? reviewerFilter,
    String? milestoneFilter,
    Function(List<PullRequest>) updateCallback,
    Function(Function()?) nextPageCallback, {
    void Function()? onError,
  }) async {
    final useSearch =
        (searchFilter != null && searchFilter.isNotEmpty) ||
        (authorFilter != null && authorFilter.isNotEmpty) ||
        (assigneeFilter != null && assigneeFilter.isNotEmpty) ||
        (reviewerFilter != null && reviewerFilter.isNotEmpty) ||
        (milestoneFilter != null && milestoneFilter.isNotEmpty);
    if (useSearch) {
      await _searchPullRequests(
        accessToken,
        owner,
        repo,
        state,
        searchFilter ?? "",
        authorFilter,
        labelFilter,
        assigneeFilter,
        sortOption,
        reviewerFilter,
        milestoneFilter,
        updateCallback,
        nextPageCallback,
        onError: onError,
      );
      return;
    }

    final Map<String, dynamic> variables = {
      "owner": owner,
      "repo": repo,
      "orderBy": _prSortToGraphQL(sortOption),
      if (state == "open") "states": ["OPEN"],
      if (state == "closed") "states": ["CLOSED", "MERGED"],
      if (labelFilter != null && labelFilter.isNotEmpty) "labels": labelFilter.split(",").map((l) => l.trim()).toList(),
    };

    await _getPullRequestsGraphQL(accessToken, variables, updateCallback, nextPageCallback, onError: onError);
  }

  Future<void> _searchPullRequests(
    String accessToken,
    String owner,
    String repo,
    String state,
    String search,
    String? authorFilter,
    String? labelFilter,
    String? assigneeFilter,
    String? sortOption,
    String? reviewerFilter,
    String? milestoneFilter,
    Function(List<PullRequest>) updateCallback,
    Function(Function()?) nextPageCallback, {
    int page = 1,
    void Function()? onError,
  }) async {
    try {
      var q = search.isNotEmpty ? "${Uri.encodeComponent(search)}+repo:$owner/$repo+type:pr" : "repo:$owner/$repo+type:pr";
      if (state != "all" && !RegExp(r'(^|\s)(is|state):', caseSensitive: false).hasMatch(search)) {
        if (state == "closed") {
          q += "+state:closed";
        } else {
          q += "+state:$state";
        }
      }
      if (authorFilter != null && authorFilter.isNotEmpty) q += "+author:$authorFilter";
      if (labelFilter != null && labelFilter.isNotEmpty) {
        for (final l in labelFilter.split(",").map((l) => l.trim()).where((l) => l.isNotEmpty)) {
          q += '+label:"$l"';
        }
      }
      if (assigneeFilter != null && assigneeFilter.isNotEmpty) q += "+assignee:$assigneeFilter";
      if (reviewerFilter != null && reviewerFilter.isNotEmpty) q += "+review-requested:$reviewerFilter";
      if (milestoneFilter != null && milestoneFilter.isNotEmpty) q += '+milestone:"$milestoneFilter"';

      final (sort, order) = _prSortToRest(sortOption);
      final response = await httpGet(
        Uri.parse("https://api.$_domain/search/issues?q=$q&sort=$sort&order=$order&per_page=30&page=$page"),
        headers: {"Authorization": "token $accessToken", "Accept": "application/vnd.github+json"},
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final items = data["items"] as List<dynamic>? ?? [];
        final totalCount = data["total_count"] as int? ?? 0;

        final rowDetails = await _fetchPrRowDetails(accessToken, owner, repo, items.map((item) => item["number"] as int? ?? 0).toList());

        final prs = items.map((item) {
          final stateStr = item["state"] ?? "";
          final merged = item["pull_request"]?["merged_at"] != null;
          final PrState prState = merged ? PrState.merged : (stateStr == "open" ? PrState.open : PrState.closed);
          final details = rowDetails[item["number"]];

          return PullRequest(
            title: item["title"] ?? "",
            number: item["number"] ?? 0,
            state: prState,
            authorUsername: item["user"]?["login"] ?? "",
            createdAt: DateTime.tryParse(item["created_at"] ?? "") ?? DateTime.now(),
            commentCount: item["comments"] ?? 0,
            linkedIssueCount: details?.linkedIssueCount ?? 0,
            checkStatus: details?.checkStatus ?? CheckStatus.none,
            labels:
                (item["labels"] as List<dynamic>?)
                    ?.map((l) => IssueLabel(name: l["name"] ?? "", color: l["color"]?.toString().replaceAll('#', '')))
                    .toList() ??
                [],
            isDraft: item["draft"] == true,
          );
        }).toList();

        updateCallback(prs);

        if (page * 30 < totalCount) {
          nextPageCallback(
            () => _searchPullRequests(
              accessToken,
              owner,
              repo,
              state,
              search,
              authorFilter,
              labelFilter,
              assigneeFilter,
              sortOption,
              reviewerFilter,
              milestoneFilter,
              updateCallback,
              nextPageCallback,
              page: page + 1,
              onError: onError,
            ),
          );
        } else {
          nextPageCallback(null);
        }
      } else {
        onError?.call();
        nextPageCallback(null);
      }
    } catch (e, st) {
      Logger.logError(LogType.GetPullRequests, e, st);
      onError?.call();
      nextPageCallback(null);
    }
  }

  Future<Map<int, ({int linkedIssueCount, CheckStatus checkStatus})>> _fetchPrRowDetails(
    String accessToken,
    String owner,
    String repo,
    List<int> numbers,
  ) async {
    final valid = numbers.where((n) => n > 0).toSet().toList();
    if (valid.isEmpty) return {};
    try {
      final fields = valid
          .map(
            (n) =>
                'n$n: pullRequest(number: $n) { number closingIssuesReferences { totalCount } commits(last: 1) { nodes { commit { statusCheckRollup { state } } } } }',
          )
          .join("\n");
      final response = await httpPost(
        Uri.parse("https://api.$_domain/graphql"),
        headers: {"Authorization": "bearer $accessToken", "Content-Type": "application/json"},
        body: json.encode({
          "query": "query(\$owner: String!, \$repo: String!) { repository(owner: \$owner, name: \$repo) { $fields } }",
          "variables": {"owner": owner, "repo": repo},
        }),
      );

      if (response.statusCode != 200) return {};
      final jsonData = json.decode(utf8.decode(response.bodyBytes));
      final repository = jsonData["data"]?["repository"] as Map<String, dynamic>?;
      if (repository == null) return {};

      final Map<int, ({int linkedIssueCount, CheckStatus checkStatus})> details = {};
      for (final entry in repository.values) {
        if (entry is! Map) continue;
        final number = entry["number"] as int?;
        if (number == null) continue;
        final rollupState = (entry["commits"]?["nodes"] as List<dynamic>?)?.firstOrNull?["commit"]?["statusCheckRollup"]?["state"] as String?;
        details[number] = (
          linkedIssueCount: entry["closingIssuesReferences"]?["totalCount"] as int? ?? 0,
          checkStatus: switch (rollupState) {
            "SUCCESS" => CheckStatus.success,
            "FAILURE" || "ERROR" => CheckStatus.failure,
            "PENDING" || "EXPECTED" => CheckStatus.pending,
            _ => CheckStatus.none,
          },
        );
      }
      return details;
    } catch (e, st) {
      Logger.logError(LogType.GetPullRequests, e, st);
      return {};
    }
  }

  Future<void> _getPullRequestsGraphQL(
    String accessToken,
    Map<String, dynamic> variables,
    Function(List<PullRequest>) updateCallback,
    Function(Function()?) nextPageCallback, {
    void Function()? onError,
  }) async {
    try {
      final response = await httpPost(
        Uri.parse("https://api.$_domain/graphql"),
        headers: {"Authorization": "bearer $accessToken", "Content-Type": "application/json"},
        body: json.encode({"query": _pullRequestsQuery, "variables": variables}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(utf8.decode(response.bodyBytes));
        final errors = jsonData["errors"] as List<dynamic>?;
        if (errors != null) {
          Logger.logError(LogType.GetPullRequests, "GraphQL errors: $errors", StackTrace.current);
        }
        final prsData = jsonData["data"]?["repository"]?["pullRequests"];
        if (prsData == null) {
          onError?.call();
          nextPageCallback(null);
          return;
        }

        final nodes = prsData["nodes"] as List<dynamic>? ?? [];
        final List<PullRequest> prs = nodes.map((item) {
          final stateStr = item["state"] ?? "";
          final PrState prState = switch (stateStr) {
            "OPEN" => PrState.open,
            "MERGED" => PrState.merged,
            _ => PrState.closed,
          };

          final rollupState = (item["commits"]?["nodes"] as List<dynamic>?)?.firstOrNull?["commit"]?["statusCheckRollup"]?["state"] as String?;
          final CheckStatus checkStatus = switch (rollupState) {
            "SUCCESS" => CheckStatus.success,
            "FAILURE" || "ERROR" => CheckStatus.failure,
            "PENDING" || "EXPECTED" => CheckStatus.pending,
            _ => CheckStatus.none,
          };

          return PullRequest(
            title: item["title"] ?? "",
            number: item["number"] ?? 0,
            state: prState,
            authorUsername: item["author"]?["login"] ?? "",
            createdAt: DateTime.tryParse(item["createdAt"] ?? "") ?? DateTime.now(),
            commentCount: item["comments"]?["totalCount"] ?? 0,
            linkedIssueCount: item["closingIssuesReferences"]?["totalCount"] ?? 0,
            checkStatus: checkStatus,
            labels: (item["labels"]?["nodes"] as List<dynamic>?)?.map((l) => IssueLabel(name: l["name"] ?? "", color: l["color"])).toList() ?? [],
            isDraft: item["isDraft"] == true,
          );
        }).toList();

        updateCallback(prs);

        final pageInfo = prsData["pageInfo"];
        if (pageInfo?["hasNextPage"] == true) {
          final nextVars = Map<String, dynamic>.from(variables);
          nextVars["after"] = pageInfo["endCursor"];
          nextPageCallback(() => _getPullRequestsGraphQL(accessToken, nextVars, updateCallback, nextPageCallback, onError: onError));
        } else {
          nextPageCallback(null);
        }
      } else {
        onError?.call();
        nextPageCallback(null);
      }
    } catch (e, st) {
      Logger.logError(LogType.GetPullRequests, e, st);
      onError?.call();
      nextPageCallback(null);
    }
  }

  static const String _tagsQuery = """
query(\$owner: String!, \$repo: String!, \$after: String) {
  repository(owner: \$owner, name: \$repo) {
    refs(refPrefix: "refs/tags/", first: 30, after: \$after, orderBy: {field: TAG_COMMIT_DATE, direction: DESC}) {
      nodes {
        name
        target {
          ... on Tag {
            message
            tagger { name date }
            target {
              ... on Commit { oid committedDate author { name user { login } } }
              ... on Tag { target { ... on Commit { oid committedDate } } }
            }
          }
          ... on Commit { oid committedDate author { name user { login } } }
        }
      }
      pageInfo { hasNextPage endCursor }
    }
  }
}
""";

  @override
  Future<void> getTags(
    String accessToken,
    String owner,
    String repo,
    Function(List<Tag>) updateCallback,
    Function(Function()?) nextPageCallback, {
    void Function()? onError,
  }) async {
    final Map<String, dynamic> variables = {"owner": owner, "repo": repo};
    await _getTagsGraphQL(accessToken, variables, updateCallback, nextPageCallback, onError: onError);
  }

  Future<void> _getTagsGraphQL(
    String accessToken,
    Map<String, dynamic> variables,
    Function(List<Tag>) updateCallback,
    Function(Function()?) nextPageCallback, {
    void Function()? onError,
  }) async {
    try {
      final response = await httpPost(
        Uri.parse("https://api.$_domain/graphql"),
        headers: {"Authorization": "bearer $accessToken", "Content-Type": "application/json"},
        body: json.encode({"query": _tagsQuery, "variables": variables}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(utf8.decode(response.bodyBytes));
        final refsData = jsonData["data"]?["repository"]?["refs"];
        if (refsData == null) {
          onError?.call();
          nextPageCallback(null);
          return;
        }

        final nodes = refsData["nodes"] as List<dynamic>? ?? [];
        final List<Tag> tags = nodes.map((item) {
          final target = item["target"] as Map<String, dynamic>? ?? {};
          final bool isAnnotated = target.containsKey("tagger");

          if (isAnnotated) {
            final innerTarget = target["target"] as Map<String, dynamic>? ?? {};
            final String sha = innerTarget["oid"] as String? ?? innerTarget["target"]?["oid"] as String? ?? "";
            final String dateStr = target["tagger"]?["date"] as String? ?? "";
            final String? message = (target["message"] as String?)?.isNotEmpty == true ? target["message"] as String : null;
            final author = innerTarget["author"] as Map<String, dynamic>?;
            return Tag(
              name: item["name"] ?? "",
              sha: sha,
              createdAt: DateTime.tryParse(dateStr) ?? DateTime.now(),
              message: message,
              authorUsername: author?["user"]?["login"] as String? ?? author?["name"] as String? ?? target["tagger"]?["name"] as String? ?? "",
            );
          } else {
            final author = target["author"] as Map<String, dynamic>?;
            return Tag(
              name: item["name"] ?? "",
              sha: target["oid"] as String? ?? "",
              createdAt: DateTime.tryParse(target["committedDate"] as String? ?? "") ?? DateTime.now(),
              authorUsername: author?["user"]?["login"] as String? ?? author?["name"] as String? ?? "",
            );
          }
        }).toList();

        updateCallback(tags);

        final pageInfo = refsData["pageInfo"];
        if (pageInfo?["hasNextPage"] == true) {
          final nextVars = Map<String, dynamic>.from(variables);
          nextVars["after"] = pageInfo["endCursor"];
          nextPageCallback(() => _getTagsGraphQL(accessToken, nextVars, updateCallback, nextPageCallback, onError: onError));
        } else {
          nextPageCallback(null);
        }
      } else {
        onError?.call();
        nextPageCallback(null);
      }
    } catch (e, st) {
      Logger.logError(LogType.GetTags, e, st);
      onError?.call();
      nextPageCallback(null);
    }
  }

  static const String _releasesQuery = """
query(\$owner: String!, \$repo: String!, \$after: String) {
  repository(owner: \$owner, name: \$repo) {
    releases(first: 20, after: \$after, orderBy: {field: CREATED_AT, direction: DESC}) {
      nodes {
        databaseId
        name tagName description isPrerelease isDraft isLatest createdAt
        author { login }
        tagCommit { oid }
        releaseAssets(first: 20) {
          nodes { name downloadUrl size downloadCount }
        }
      }
      pageInfo { hasNextPage endCursor }
    }
  }
}
""";

  @override
  Future<void> getReleases(
    String accessToken,
    String owner,
    String repo,
    Function(List<Release>) updateCallback,
    Function(Function()?) nextPageCallback, {
    void Function()? onError,
  }) async {
    final Map<String, dynamic> variables = {"owner": owner, "repo": repo};
    await _getReleasesGraphQL(accessToken, variables, updateCallback, nextPageCallback, onError: onError);
  }

  Future<void> _getReleasesGraphQL(
    String accessToken,
    Map<String, dynamic> variables,
    Function(List<Release>) updateCallback,
    Function(Function()?) nextPageCallback, {
    void Function()? onError,
  }) async {
    try {
      final response = await httpPost(
        Uri.parse("https://api.$_domain/graphql"),
        headers: {"Authorization": "bearer $accessToken", "Content-Type": "application/json"},
        body: json.encode({"query": _releasesQuery, "variables": variables}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(utf8.decode(response.bodyBytes));
        final releasesData = jsonData["data"]?["repository"]?["releases"];
        if (releasesData == null) {
          onError?.call();
          nextPageCallback(null);
          return;
        }

        final nodes = releasesData["nodes"] as List<dynamic>? ?? [];
        final List<Release> releases = nodes.map((item) {
          final assetNodes = item["releaseAssets"]?["nodes"] as List<dynamic>? ?? [];
          final assets = assetNodes
              .map(
                (a) => ReleaseAsset(
                  name: a["name"] ?? "",
                  downloadUrl: a["downloadUrl"] ?? "",
                  size: a["size"] as int?,
                  downloadCount: a["downloadCount"] as int?,
                ),
              )
              .toList();

          return Release(
            id: item["databaseId"] as int? ?? 0,
            name: item["name"] ?? "",
            tagName: item["tagName"] ?? "",
            description: item["description"] ?? "",
            authorUsername: item["author"]?["login"] ?? "",
            createdAt: DateTime.tryParse(item["createdAt"] ?? "") ?? DateTime.now(),
            commitSha: item["tagCommit"]?["oid"] as String?,
            isPrerelease: item["isPrerelease"] == true,
            isDraft: item["isDraft"] == true,
            isLatest: item["isLatest"] == true,
            assets: assets,
          );
        }).toList();

        updateCallback(releases);

        final pageInfo = releasesData["pageInfo"];
        if (pageInfo?["hasNextPage"] == true) {
          final nextVars = Map<String, dynamic>.from(variables);
          nextVars["after"] = pageInfo["endCursor"];
          nextPageCallback(() => _getReleasesGraphQL(accessToken, nextVars, updateCallback, nextPageCallback, onError: onError));
        } else {
          nextPageCallback(null);
        }
      } else {
        onError?.call();
        nextPageCallback(null);
      }
    } catch (e, st) {
      Logger.logError(LogType.GetReleases, e, st);
      onError?.call();
      nextPageCallback(null);
    }
  }

  @override
  Future<void> getActionRuns(
    String accessToken,
    String owner,
    String repo,
    String state,
    Function(List<ActionRun>) updateCallback,
    Function(Function()?) nextPageCallback, {
    void Function()? onError,
  }) async {
    var url = "https://api.$_domain/repos/$owner/$repo/actions/runs?per_page=30";
    if (state == "success") url += "&status=success";
    if (state == "failed") url += "&status=failure";
    if (state == "main") url += "&branch=main";
    await _getActionRunsRequest(accessToken, url, updateCallback, nextPageCallback, onError: onError);
  }

  Future<void> _getActionRunsRequest(
    String accessToken,
    String url,
    Function(List<ActionRun>) updateCallback,
    Function(Function()?) nextPageCallback, {
    void Function()? onError,
  }) async {
    try {
      final response = await httpGet(Uri.parse(url), headers: {"Accept": "application/json", "Authorization": "token $accessToken"});

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(utf8.decode(response.bodyBytes));
        final runs = jsonData["workflow_runs"] as List<dynamic>? ?? [];
        final List<ActionRun> actionRuns = runs.map((item) => _parseActionRun(item as Map<String, dynamic>)).toList();

        updateCallback(actionRuns);

        final String? linkHeader = response.headers["link"];
        if (linkHeader != null) {
          final match = RegExp(r'<([^>]+)>; rel="next"').firstMatch(linkHeader);
          final String? nextLink = match?.group(1);
          if (nextLink != null) {
            nextPageCallback(() => _getActionRunsRequest(accessToken, nextLink, updateCallback, nextPageCallback, onError: onError));
          } else {
            nextPageCallback(null);
          }
        } else {
          nextPageCallback(null);
        }
      } else {
        onError?.call();
        nextPageCallback(null);
      }
    } catch (e, st) {
      Logger.logError(LogType.GetActionRuns, e, st);
      onError?.call();
      nextPageCallback(null);
    }
  }

  static ActionRunStatus _actionStatus(String? conclusion, String? status) => switch (conclusion) {
    "success" => ActionRunStatus.success,
    "failure" => ActionRunStatus.failure,
    "cancelled" => ActionRunStatus.cancelled,
    "skipped" => ActionRunStatus.skipped,
    _ => status == "in_progress" ? ActionRunStatus.inProgress : ActionRunStatus.pending,
  };

  static ActionRun _parseActionRun(Map<String, dynamic> item) {
    final conclusion = item["conclusion"] as String?;
    final statusStr = item["status"] as String? ?? "";
    final startedAt = DateTime.tryParse(item["run_started_at"] ?? "");
    final updatedAt = DateTime.tryParse(item["updated_at"] ?? "");
    final duration = (startedAt != null && updatedAt != null && conclusion != null) ? updatedAt.difference(startedAt) : null;
    final prs = item["pull_requests"] as List<dynamic>? ?? [];
    final int? prNumber = prs.isNotEmpty ? prs[0]["number"] as int? : null;
    return ActionRun(
      id: item["id"] as int? ?? 0,
      name: item["name"] ?? "",
      number: item["run_number"] ?? 0,
      status: _actionStatus(conclusion, statusStr),
      event: item["event"] ?? "",
      prNumber: prNumber,
      authorUsername: item["actor"]?["login"] ?? "",
      createdAt: DateTime.tryParse(item["created_at"] ?? "") ?? DateTime.now(),
      duration: duration,
      branch: item["head_branch"] as String?,
      headSha: item["head_sha"] as String?,
      workflowPath: item["path"] as String?,
      url: item["html_url"] as String?,
    );
  }

  @override
  Future<ActionRunDetail?> getActionRunDetail(String accessToken, String owner, String repo, int runId) async {
    try {
      final headers = {"Accept": "application/json", "Authorization": "token $accessToken"};
      final results = await Future.wait([
        httpGet(Uri.parse("https://api.$_domain/repos/$owner/$repo/actions/runs/$runId"), headers: headers),
        httpGet(Uri.parse("https://api.$_domain/repos/$owner/$repo/actions/runs/$runId/jobs?per_page=100"), headers: headers),
      ]);
      if (results[0].statusCode != 200) return null;
      final runJson = json.decode(utf8.decode(results[0].bodyBytes)) as Map<String, dynamic>;
      final jobsJson = results[1].statusCode == 200
          ? json.decode(utf8.decode(results[1].bodyBytes)) as Map<String, dynamic>
          : <String, dynamic>{"jobs": []};
      final jobs = <ActionJob>[];
      for (final job in (jobsJson["jobs"] as List<dynamic>? ?? [])) {
        final j = job as Map<String, dynamic>;
        final steps = <ActionJobStep>[];
        for (final step in (j["steps"] as List<dynamic>? ?? [])) {
          final st = step as Map<String, dynamic>;
          steps.add(
            ActionJobStep(
              name: st["name"] ?? "",
              status: st["status"] ?? "",
              conclusion: st["conclusion"] as String?,
              number: st["number"] as int? ?? 0,
              startedAt: DateTime.tryParse(st["started_at"] ?? ""),
              completedAt: DateTime.tryParse(st["completed_at"] ?? ""),
            ),
          );
        }
        jobs.add(
          ActionJob(
            id: j["id"] as int? ?? 0,
            name: j["name"] ?? "",
            status: j["status"] ?? "",
            conclusion: j["conclusion"] as String?,
            startedAt: DateTime.tryParse(j["started_at"] ?? ""),
            completedAt: DateTime.tryParse(j["completed_at"] ?? ""),
            steps: steps,
          ),
        );
      }
      return ActionRunDetail(run: _parseActionRun(runJson), jobs: jobs);
    } catch (e, st) {
      Logger.logError(LogType.GetActionRuns, e, st);
      return null;
    }
  }

  @override
  Future<String?> getActionJobLogs(String accessToken, String owner, String repo, int jobId) async {
    try {
      final response = await httpGet(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/actions/jobs/$jobId/logs"),
        headers: {"Accept": "application/vnd.github+json", "Authorization": "token $accessToken"},
      );
      if (response.statusCode == 200) return utf8.decode(response.bodyBytes);
    } catch (e, st) {
      Logger.logError(LogType.GetActionRuns, e, st);
    }
    return null;
  }

  @override
  Future<(bool, String?)> cancelActionRun(String accessToken, String owner, String repo, int runId) async {
    try {
      final response = await httpPost(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/actions/runs/$runId/cancel"),
        headers: {"Authorization": "token $accessToken", "Accept": "application/vnd.github+json"},
      );
      if (response.statusCode == 202) return (true, null);
      final body = utf8.decode(response.bodyBytes);
      return (false, _parseErrorMessage(body));
    } catch (e, st) {
      Logger.logError(LogType.GetActionRuns, e, st);
      return (false, e.toString());
    }
  }

  @override
  Future<(bool, String?)> rerunActionRun(String accessToken, String owner, String repo, int runId, {bool failedOnly = false}) async {
    try {
      final endpoint = failedOnly ? "rerun-failed-jobs" : "rerun";
      final response = await httpPost(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/actions/runs/$runId/$endpoint"),
        headers: {"Authorization": "token $accessToken", "Accept": "application/vnd.github+json"},
      );
      if (response.statusCode == 201) return (true, null);
      final body = utf8.decode(response.bodyBytes);
      return (false, _parseErrorMessage(body));
    } catch (e, st) {
      Logger.logError(LogType.GetActionRuns, e, st);
      return (false, e.toString());
    }
  }

  static const String _issueDetailQuery = """
query(\$owner: String!, \$repo: String!, \$number: Int!) {
  repository(owner: \$owner, name: \$repo) {
    viewerPermission
    issue(number: \$number) {
      id
      title
      number
      state
      body
      createdAt
      author { login }
      assignees(first: 10) {
        nodes { login }
      }
      labels(first: 20) {
        nodes { name color }
      }
      timelineItems(first: 100, itemTypes: [CROSS_REFERENCED_EVENT, LABELED_EVENT, CLOSED_EVENT, REOPENED_EVENT]) {
        nodes {
          __typename
          ... on CrossReferencedEvent {
            actor { login }
            createdAt
            isCrossRepository
            source {
              __typename
              ... on PullRequest { number title repository { nameWithOwner } }
              ... on Issue { number title repository { nameWithOwner } }
            }
          }
          ... on LabeledEvent {
            actor { login }
            createdAt
            label { name color }
          }
          ... on ClosedEvent {
            actor { login }
            createdAt
          }
          ... on ReopenedEvent {
            actor { login }
            createdAt
          }
        }
      }
      reactions(first: 100) {
        nodes {
          content
          user { login }
        }
      }
      comments(first: 100) {
        nodes {
          id
          databaseId
          body
          createdAt
          author { login }
          reactions(first: 50) {
            nodes {
              content
              user { login }
            }
          }
        }
      }
    }
  }
}
""";

  List<IssueReaction> _aggregateReactions(List<dynamic> nodes, String viewerLogin) {
    final Map<String, (int, bool)> counts = {};
    for (final node in nodes) {
      final content = githubReactionNamesReverse[node["content"] as String? ?? ""] ?? (node["content"] as String? ?? "").toLowerCase();
      final isViewer = (node["user"]?["login"] as String? ?? "") == viewerLogin;
      final existing = counts[content];
      counts[content] = ((existing?.$1 ?? 0) + 1, (existing?.$2 ?? false) || isViewer);
    }
    return counts.entries.map((e) => IssueReaction(content: e.key, count: e.value.$1, viewerHasReacted: e.value.$2)).toList();
  }

  @override
  Future<Map<ShowcaseFeature, int?>> getFeatureCounts(String accessToken, String owner, String repo, [List<ShowcaseFeature>? features]) async {
    final counts = <ShowcaseFeature, int?>{};
    final requested = features ?? ShowcaseFeature.values;
    try {
      // Build GraphQL query with only the requested fields
      final fields = <String>[];
      if (requested.contains(ShowcaseFeature.issues)) fields.add("issues(states: OPEN) { totalCount }");
      if (requested.contains(ShowcaseFeature.pullRequests)) fields.add("pullRequests(states: OPEN) { totalCount }");
      if (requested.contains(ShowcaseFeature.releases)) fields.add("releases { totalCount }");
      if (requested.contains(ShowcaseFeature.tags)) fields.add('refs(refPrefix: "refs/tags/") { totalCount }');

      if (fields.isNotEmpty) {
        final query = 'query(\$owner: String!, \$repo: String!) { repository(owner: \$owner, name: \$repo) { ${fields.join(" ")} } }';
        final response = await httpPost(
          Uri.parse("https://api.$_domain/graphql"),
          headers: {"Authorization": "bearer $accessToken", "Content-Type": "application/json"},
          body: json.encode({
            "query": query,
            "variables": {"owner": owner, "repo": repo},
          }),
        );
        if (response.statusCode == 200) {
          final data = json.decode(utf8.decode(response.bodyBytes));
          final repoData = data["data"]?["repository"];
          if (repoData != null) {
            if (requested.contains(ShowcaseFeature.issues)) counts[ShowcaseFeature.issues] = repoData["issues"]?["totalCount"];
            if (requested.contains(ShowcaseFeature.pullRequests)) counts[ShowcaseFeature.pullRequests] = repoData["pullRequests"]?["totalCount"];
            if (requested.contains(ShowcaseFeature.releases)) counts[ShowcaseFeature.releases] = repoData["releases"]?["totalCount"];
            if (requested.contains(ShowcaseFeature.tags)) counts[ShowcaseFeature.tags] = repoData["refs"]?["totalCount"];
          }
        }
      }

      // Actions needs a separate REST call
      if (requested.contains(ShowcaseFeature.actions)) {
        final actionsResp = await httpGet(
          Uri.parse("https://api.$_domain/repos/$owner/$repo/actions/runs?per_page=1"),
          headers: {"Accept": "application/json", "Authorization": "token $accessToken"},
        );
        if (actionsResp.statusCode == 200) {
          counts[ShowcaseFeature.actions] = json.decode(utf8.decode(actionsResp.bodyBytes))["total_count"] as int?;
        }
      }
    } catch (e, st) {
      Logger.logError(LogType.GetFeatureCounts, e, st);
    }
    return counts;
  }

  @override
  Future<IssueDetail?> getIssueDetail(String accessToken, String owner, String repo, int issueNumber) async {
    try {
      final viewerLogin = await _viewerLogin(accessToken) ?? "";

      final response = await httpPost(
        Uri.parse("https://api.$_domain/graphql"),
        headers: {"Authorization": "bearer $accessToken", "Content-Type": "application/json"},
        body: json.encode({
          "query": _issueDetailQuery,
          "variables": {"owner": owner, "repo": repo, "number": issueNumber},
        }),
      );

      if (response.statusCode != 200) return null;

      final jsonData = json.decode(utf8.decode(response.bodyBytes));
      final repoData = jsonData["data"]?["repository"];
      final issue = repoData?["issue"];
      if (issue == null) return null;

      final permStr = repoData?["viewerPermission"] as String? ?? "READ";
      final permission = switch (permStr) {
        "ADMIN" => ViewerPermission.admin,
        "MAINTAIN" => ViewerPermission.maintain,
        "WRITE" => ViewerPermission.write,
        "TRIAGE" => ViewerPermission.triage,
        _ => ViewerPermission.read,
      };

      final reactionNodes = issue["reactions"]?["nodes"] as List<dynamic>? ?? [];
      final commentNodes = issue["comments"]?["nodes"] as List<dynamic>? ?? [];
      final assigneeNodes = issue["assignees"]?["nodes"] as List<dynamic>? ?? [];
      final timelineNodes = issue["timelineItems"]?["nodes"] as List<dynamic>? ?? [];
      final linkedPrNumbers = <int>[];
      final timelineEvents = <IssueEvent>[];
      for (final node in timelineNodes) {
        final typeName = node["__typename"] as String? ?? "";
        final createdAt = DateTime.tryParse(node["createdAt"] ?? "") ?? DateTime.now();
        final actor = node["actor"]?["login"] as String? ?? "";
        if (typeName == "CrossReferencedEvent") {
          final source = node["source"] as Map<String, dynamic>?;
          if (source == null) continue;
          final sourceType = source["__typename"] as String? ?? "";
          final number = source["number"] as int? ?? 0;
          if (sourceType == "PullRequest" && number > 0) linkedPrNumbers.add(number);
          timelineEvents.add(
            IssueEvent(
              type: IssueEventType.crossReference,
              actorUsername: actor,
              createdAt: createdAt,
              sourceType: sourceType,
              sourceNumber: number,
              sourceTitle: source["title"] as String? ?? "",
              isCrossRepository: node["isCrossRepository"] == true,
              sourceRepoName: node["isCrossRepository"] == true ? (source["repository"]?["nameWithOwner"] as String?) : null,
            ),
          );
        } else if (typeName == "LabeledEvent") {
          final label = node["label"] as Map<String, dynamic>?;
          if (label == null) continue;
          timelineEvents.add(
            IssueEvent(
              type: IssueEventType.labeled,
              actorUsername: actor,
              createdAt: createdAt,
              labelName: label["name"] as String? ?? "",
              labelColor: label["color"] as String?,
            ),
          );
        } else if (typeName == "ClosedEvent") {
          timelineEvents.add(IssueEvent(type: IssueEventType.closed, actorUsername: actor, createdAt: createdAt));
        } else if (typeName == "ReopenedEvent") {
          timelineEvents.add(IssueEvent(type: IssueEventType.reopened, actorUsername: actor, createdAt: createdAt));
        }
      }

      final comments = commentNodes.map((c) {
        final commentReactionNodes = c["reactions"]?["nodes"] as List<dynamic>? ?? [];
        return IssueComment(
          id: "${c["databaseId"] ?? c["id"] ?? ""}",
          authorUsername: c["author"]?["login"] ?? "",
          body: c["body"] ?? "",
          createdAt: DateTime.tryParse(c["createdAt"] ?? "") ?? DateTime.now(),
          reactions: _aggregateReactions(commentReactionNodes, viewerLogin),
        );
      }).toList();

      return IssueDetail(
        id: issue["id"] ?? "",
        title: issue["title"] ?? "",
        number: issue["number"] ?? 0,
        isOpen: issue["state"] == "OPEN",
        authorUsername: issue["author"]?["login"] ?? "",
        createdAt: DateTime.tryParse(issue["createdAt"] ?? "") ?? DateTime.now(),
        body: issue["body"] ?? "",
        labels: (issue["labels"]?["nodes"] as List<dynamic>?)?.map((l) => IssueLabel(name: l["name"] ?? "", color: l["color"])).toList() ?? [],
        reactions: _aggregateReactions(reactionNodes, viewerLogin),
        comments: comments,
        viewerPermission: permission,
        assignees: assigneeNodes.map((a) => a["login"] as String? ?? "").where((a) => a.isNotEmpty).toList(),
        linkedPrNumbers: linkedPrNumbers.toSet().toList(),
        timelineEvents: timelineEvents,
      );
    } catch (e, st) {
      Logger.logError(LogType.GetIssueDetail, e, st);
      return null;
    }
  }

  static const String _prDetailQuery = """
query(\$owner: String!, \$repo: String!, \$number: Int!) {
  repository(owner: \$owner, name: \$repo) {
    viewerPermission
    mergeCommitAllowed
    squashMergeAllowed
    rebaseMergeAllowed
    pullRequest(number: \$number) {
      id
      title
      number
      state
      isDraft
      mergeable
      mergeStateStatus
      reviewDecision
      body
      createdAt
      additions
      deletions
      changedFiles
      baseRefName
      headRefName
      headRepositoryOwner { login }
      author { login }
      labels(first: 20) {
        nodes { name color }
      }
      reactions(first: 100) {
        nodes {
          content
          user { login }
        }
      }
      timelineItems(first: 100, itemTypes: [ISSUE_COMMENT, PULL_REQUEST_COMMIT, CROSS_REFERENCED_EVENT, HEAD_REF_FORCE_PUSHED_EVENT, PULL_REQUEST_REVIEW, LABELED_EVENT]) {
        nodes {
          __typename
          ... on IssueComment {
            id
            databaseId
            body
            createdAt
            author { login }
            reactions(first: 50) {
              nodes {
                content
                user { login }
              }
            }
          }
          ... on PullRequestCommit {
            commit {
              oid
              abbreviatedOid
              message
              additions
              deletions
              author { name email user { login } }
              committedDate
              signature { isValid }
              parents(first: 1) { nodes { oid } }
            }
          }
          ... on CrossReferencedEvent {
            actor { login }
            createdAt
            isCrossRepository
            source {
              __typename
              ... on PullRequest { number title repository { nameWithOwner } }
              ... on Issue { number title repository { nameWithOwner } }
            }
          }
          ... on HeadRefForcePushedEvent {
            actor { login }
            createdAt
            beforeCommit { abbreviatedOid }
            afterCommit { abbreviatedOid }
          }
          ... on PullRequestReview {
            author { login }
            state
            body
            createdAt
          }
          ... on LabeledEvent {
            actor { login }
            createdAt
            label { name color }
          }
        }
      }
      commits(last: 1) {
        nodes {
          commit {
            statusCheckRollup {
              state
              contexts(first: 100) {
                nodes {
                  __typename
                  ... on CheckRun {
                    name
                    status
                    conclusion
                    startedAt
                    completedAt
                  }
                  ... on StatusContext {
                    context
                    state
                    createdAt
                  }
                }
              }
            }
          }
        }
      }
      reviews(first: 50) {
        nodes {
          author { login }
          state
          body
          createdAt
        }
      }
    }
  }
}
""";

  @override
  Future<PrDetail?> getPrDetail(String accessToken, String owner, String repo, int prNumber) async {
    try {
      final viewerLogin = await _viewerLogin(accessToken) ?? "";

      final response = await httpPost(
        Uri.parse("https://api.$_domain/graphql"),
        headers: {"Authorization": "bearer $accessToken", "Content-Type": "application/json"},
        body: json.encode({
          "query": _prDetailQuery,
          "variables": {"owner": owner, "repo": repo, "number": prNumber},
        }),
      );

      if (response.statusCode != 200) return null;

      final jsonData = json.decode(utf8.decode(response.bodyBytes));
      final repoData = jsonData["data"]?["repository"];
      final pr = repoData?["pullRequest"];
      if (pr == null) return null;

      final permStr = repoData?["viewerPermission"] as String? ?? "READ";
      final permission = switch (permStr) {
        "ADMIN" => ViewerPermission.admin,
        "MAINTAIN" => ViewerPermission.maintain,
        "WRITE" => ViewerPermission.write,
        "TRIAGE" => ViewerPermission.triage,
        _ => ViewerPermission.read,
      };

      final prStateStr = pr["state"] ?? "";
      final prState = switch (prStateStr) {
        "OPEN" => PrState.open,
        "MERGED" => PrState.merged,
        _ => PrState.closed,
      };

      // Reactions
      final reactionNodes = pr["reactions"]?["nodes"] as List<dynamic>? ?? [];

      // Timeline items
      final timelineNodes = pr["timelineItems"]?["nodes"] as List<dynamic>? ?? [];
      final List<PrTimelineItem> timelineItems = [];
      final List<PrCommit> allCommits = [];

      for (final node in timelineNodes) {
        final typeName = node["__typename"] as String? ?? "";
        if (typeName == "IssueComment") {
          final commentReactionNodes = node["reactions"]?["nodes"] as List<dynamic>? ?? [];
          final comment = IssueComment(
            id: "${node["databaseId"] ?? node["id"] ?? ""}",
            authorUsername: node["author"]?["login"] ?? "",
            body: node["body"] ?? "",
            createdAt: DateTime.tryParse(node["createdAt"] ?? "") ?? DateTime.now(),
            reactions: _aggregateReactions(commentReactionNodes, viewerLogin),
          );
          timelineItems.add(PrTimelineItem(type: PrTimelineItemType.comment, comment: comment, createdAt: comment.createdAt));
        } else if (typeName == "PullRequestCommit") {
          final c = node["commit"];
          if (c == null) continue;
          final commit = PrCommit(
            sha: c["oid"] ?? "",
            shortSha: c["abbreviatedOid"] ?? (c["oid"] as String? ?? "").substring(0, (c["oid"] as String? ?? "").length.clamp(0, 7)),
            message: c["message"] ?? "",
            authorUsername: c["author"]?["user"]?["login"] ?? c["author"]?["name"] ?? "",
            authorEmail: c["author"]?["email"] ?? "",
            additions: c["additions"] as int? ?? 0,
            deletions: c["deletions"] as int? ?? 0,
            signed: c["signature"] != null,
            parentSha: (c["parents"]?["nodes"] as List<dynamic>?)?.firstOrNull?["oid"] as String?,
            createdAt: DateTime.tryParse(c["committedDate"] ?? "") ?? DateTime.now(),
          );
          allCommits.add(commit);
          timelineItems.add(PrTimelineItem(type: PrTimelineItemType.commit, commit: commit, createdAt: commit.createdAt));
        } else if (typeName == "CrossReferencedEvent") {
          final source = node["source"] as Map<String, dynamic>?;
          if (source == null) continue;
          final sourceType = source["__typename"] as String? ?? "";
          final createdAt = DateTime.tryParse(node["createdAt"] ?? "") ?? DateTime.now();
          final crossRef = PrCrossReference(
            sourceType: sourceType,
            sourceNumber: source["number"] as int? ?? 0,
            sourceTitle: source["title"] as String? ?? "",
            isCrossRepository: node["isCrossRepository"] == true,
            sourceRepoName: node["isCrossRepository"] == true ? (source["repository"]?["nameWithOwner"] as String?) : null,
            actorUsername: node["actor"]?["login"] ?? "",
            createdAt: createdAt,
          );
          timelineItems.add(PrTimelineItem(type: PrTimelineItemType.crossReference, crossReference: crossRef, createdAt: createdAt));
        } else if (typeName == "HeadRefForcePushedEvent") {
          final createdAt = DateTime.tryParse(node["createdAt"] ?? "") ?? DateTime.now();
          final forcePush = PrForcePush(
            beforeSha: node["beforeCommit"]?["abbreviatedOid"] ?? "",
            afterSha: node["afterCommit"]?["abbreviatedOid"] ?? "",
            actorUsername: node["actor"]?["login"] ?? "",
            createdAt: createdAt,
          );
          timelineItems.add(PrTimelineItem(type: PrTimelineItemType.forcePush, forcePush: forcePush, createdAt: createdAt));
        } else if (typeName == "PullRequestReview") {
          final createdAt = DateTime.tryParse(node["createdAt"] ?? "") ?? DateTime.now();
          final stateStr = node["state"] as String? ?? "";
          final state = switch (stateStr) {
            "APPROVED" => PrReviewState.approved,
            "CHANGES_REQUESTED" => PrReviewState.changesRequested,
            "COMMENTED" => PrReviewState.commented,
            "DISMISSED" => PrReviewState.dismissed,
            _ => PrReviewState.pending,
          };
          final review = PrReview(
            authorUsername: node["author"]?["login"] ?? "",
            state: state,
            createdAt: createdAt,
            body: node["body"] ?? "",
          );
          timelineItems.add(PrTimelineItem(type: PrTimelineItemType.review, review: review, createdAt: createdAt));
        } else if (typeName == "LabeledEvent") {
          final createdAt = DateTime.tryParse(node["createdAt"] ?? "") ?? DateTime.now();
          final label = node["label"] as Map<String, dynamic>?;
          if (label == null) continue;
          final labelEvent = PrLabelEvent(
            actorUsername: node["actor"]?["login"] ?? "",
            labelName: label["name"] ?? "",
            labelColor: label["color"],
            createdAt: createdAt,
          );
          timelineItems.add(PrTimelineItem(type: PrTimelineItemType.label, labelEvent: labelEvent, createdAt: createdAt));
        }
      }

      // Check runs
      final List<PrCheckRun> checkRuns = [];
      final rollupNode = (pr["commits"]?["nodes"] as List<dynamic>?)?.firstOrNull;
      final rollup = rollupNode?["commit"]?["statusCheckRollup"];
      final rollupState = rollup?["state"] as String?;
      final CheckStatus overallCheckStatus = switch (rollupState) {
        "SUCCESS" => CheckStatus.success,
        "FAILURE" || "ERROR" => CheckStatus.failure,
        "PENDING" || "EXPECTED" => CheckStatus.pending,
        _ => CheckStatus.none,
      };

      final contextNodes = rollup?["contexts"]?["nodes"] as List<dynamic>? ?? [];
      for (final ctx in contextNodes) {
        final ctxType = ctx["__typename"] as String? ?? "";
        if (ctxType == "CheckRun") {
          final statusStr = ctx["status"] as String? ?? "";
          final CheckRunStatus status = switch (statusStr) {
            "COMPLETED" => CheckRunStatus.completed,
            "IN_PROGRESS" => CheckRunStatus.inProgress,
            _ => CheckRunStatus.queued,
          };
          checkRuns.add(
            PrCheckRun(
              name: ctx["name"] ?? "",
              status: status,
              conclusion: (ctx["conclusion"] as String?)?.toLowerCase(),
              startedAt: DateTime.tryParse(ctx["startedAt"] ?? ""),
              completedAt: DateTime.tryParse(ctx["completedAt"] ?? ""),
            ),
          );
        } else if (ctxType == "StatusContext") {
          final stateStr = ctx["state"] as String? ?? "";
          final CheckRunStatus status = switch (stateStr) {
            "SUCCESS" || "FAILURE" || "ERROR" => CheckRunStatus.completed,
            "PENDING" || "EXPECTED" => CheckRunStatus.queued,
            _ => CheckRunStatus.queued,
          };
          final String? conclusion = switch (stateStr) {
            "SUCCESS" => "success",
            "FAILURE" => "failure",
            "ERROR" => "failure",
            _ => null,
          };
          checkRuns.add(
            PrCheckRun(name: ctx["context"] ?? "", status: status, conclusion: conclusion, startedAt: DateTime.tryParse(ctx["createdAt"] ?? "")),
          );
        }
      }

      // Changed files (REST API to get patch content)
      final List<PrChangedFile> changedFiles = [];
      try {
        final filesResp = await httpGet(
          Uri.parse("https://api.$_domain/repos/$owner/$repo/pulls/$prNumber/files?per_page=100"),
          headers: {"Authorization": "token $accessToken", "Accept": "application/json"},
        );
        if (filesResp.statusCode == 200) {
          final files = json.decode(utf8.decode(filesResp.bodyBytes)) as List<dynamic>;
          for (final f in files) {
            changedFiles.add(
              PrChangedFile(
                filename: f["filename"] ?? "",
                additions: f["additions"] as int? ?? 0,
                deletions: f["deletions"] as int? ?? 0,
                status: f["status"] ?? "modified",
                patch: f["patch"] as String?,
              ),
            );
          }
        }
      } catch (_) {}

      // Reviews
      final reviewNodes = pr["reviews"]?["nodes"] as List<dynamic>? ?? [];
      final reviews = reviewNodes.map((r) {
        final stateStr = r["state"] as String? ?? "";
        final state = switch (stateStr) {
          "APPROVED" => PrReviewState.approved,
          "CHANGES_REQUESTED" => PrReviewState.changesRequested,
          "COMMENTED" => PrReviewState.commented,
          "DISMISSED" => PrReviewState.dismissed,
          _ => PrReviewState.pending,
        };
        return PrReview(
          authorUsername: r["author"]?["login"] ?? "",
          state: state,
          createdAt: DateTime.tryParse(r["createdAt"] ?? "") ?? DateTime.now(),
          body: r["body"] ?? "",
        );
      }).toList();

      return PrDetail(
        id: pr["id"] ?? "",
        title: pr["title"] ?? "",
        body: pr["body"] ?? "",
        authorUsername: pr["author"]?["login"] ?? "",
        baseBranch: pr["baseRefName"] ?? "",
        headBranch: pr["headRefName"] ?? "",
        headRepoOwner: pr["headRepositoryOwner"]?["login"] ?? pr["author"]?["login"] ?? "",
        number: pr["number"] ?? 0,
        additions: pr["additions"] as int? ?? 0,
        deletions: pr["deletions"] as int? ?? 0,
        changedFileCount: pr["changedFiles"] as int? ?? 0,
        state: prState,
        createdAt: DateTime.tryParse(pr["createdAt"] ?? "") ?? DateTime.now(),
        labels: (pr["labels"]?["nodes"] as List<dynamic>?)?.map((l) => IssueLabel(name: l["name"] ?? "", color: l["color"])).toList() ?? [],
        reactions: _aggregateReactions(reactionNodes, viewerLogin),
        timelineItems: timelineItems,
        commits: allCommits,
        checkRuns: checkRuns,
        changedFiles: changedFiles,
        reviews: reviews,
        overallCheckStatus: overallCheckStatus,
        viewerPermission: permission,
        isDraft: pr["isDraft"] == true,
        mergeable: switch (pr["mergeable"] as String? ?? "") {
          "MERGEABLE" => PrMergeable.mergeable,
          "CONFLICTING" => PrMergeable.conflicting,
          _ => PrMergeable.unknown,
        },
        reviewDecision: switch (pr["reviewDecision"] as String? ?? "") {
          "APPROVED" => PrReviewDecision.approved,
          "CHANGES_REQUESTED" => PrReviewDecision.changesRequested,
          "REVIEW_REQUIRED" => PrReviewDecision.reviewRequired,
          _ => PrReviewDecision.none,
        },
        mergeCommitAllowed: repoData?["mergeCommitAllowed"] as bool? ?? true,
        squashMergeAllowed: repoData?["squashMergeAllowed"] as bool? ?? true,
        rebaseMergeAllowed: repoData?["rebaseMergeAllowed"] as bool? ?? true,
      );
    } catch (e, st) {
      Logger.logError(LogType.GetPrDetail, e, st);
      return null;
    }
  }

  @override
  Future<IssueComment?> addIssueComment(String accessToken, String owner, String repo, int issueNumber, String body) async {
    try {
      final response = await httpPost(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/issues/$issueNumber/comments"),
        headers: {"Authorization": "token $accessToken", "Content-Type": "application/json", "Accept": "application/json"},
        body: json.encode({"body": body}),
      );

      if (response.statusCode == 201) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return IssueComment(
          id: "${data["id"]}",
          authorUsername: data["user"]?["login"] ?? "",
          body: data["body"] ?? "",
          createdAt: DateTime.tryParse(data["created_at"] ?? "") ?? DateTime.now(),
        );
      }
      return null;
    } catch (e, st) {
      Logger.logError(LogType.AddIssueComment, e, st);
      return null;
    }
  }

  @override
  Future<bool> updateIssueState(String accessToken, String owner, String repo, int issueNumber, String issueId, bool close) async {
    try {
      final mutation = close
          ? 'mutation { closeIssue(input: {issueId: "$issueId"}) { issue { state } } }'
          : 'mutation { reopenIssue(input: {issueId: "$issueId"}) { issue { state } } }';

      final response = await httpPost(
        Uri.parse("https://api.$_domain/graphql"),
        headers: {"Authorization": "bearer $accessToken", "Content-Type": "application/json"},
        body: json.encode({"query": mutation}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return data["errors"] == null;
      }
      return false;
    } catch (e, st) {
      Logger.logError(LogType.UpdateIssueState, e, st);
      return false;
    }
  }

  @override
  Future<bool> addReaction(String accessToken, String owner, String repo, int issueNumber, String targetId, String reaction, bool isComment) async {
    try {
      final url = isComment
          ? "https://api.$_domain/repos/$owner/$repo/issues/comments/$targetId/reactions"
          : "https://api.$_domain/repos/$owner/$repo/issues/$issueNumber/reactions";

      final response = await httpPost(
        Uri.parse(url),
        headers: {"Authorization": "token $accessToken", "Content-Type": "application/json", "Accept": "application/vnd.github+json"},
        body: json.encode({"content": reaction}),
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e, st) {
      Logger.logError(LogType.AddReaction, e, st);
      return false;
    }
  }

  @override
  Future<bool> removeReaction(
    String accessToken,
    String owner,
    String repo,
    int issueNumber,
    String targetId,
    String reaction,
    bool isComment,
  ) async {
    try {
      final viewerLogin = await _viewerLogin(accessToken);
      if (viewerLogin == null) return false;

      // List reactions filtered by content
      final listUrl = isComment
          ? "https://api.$_domain/repos/$owner/$repo/issues/comments/$targetId/reactions?content=${Uri.encodeComponent(reaction)}&per_page=100"
          : "https://api.$_domain/repos/$owner/$repo/issues/$issueNumber/reactions?content=${Uri.encodeComponent(reaction)}&per_page=100";

      final listResp = await httpGet(Uri.parse(listUrl), headers: {"Authorization": "token $accessToken", "Accept": "application/vnd.github+json"});
      if (listResp.statusCode != 200) return false;

      final reactions = json.decode(utf8.decode(listResp.bodyBytes)) as List<dynamic>;
      final viewerReaction = reactions.firstWhere((r) => (r["user"]?["login"] as String? ?? "") == viewerLogin, orElse: () => null);
      if (viewerReaction == null) return false;

      // Delete the reaction
      final deleteUrl = isComment
          ? "https://api.$_domain/repos/$owner/$repo/issues/comments/$targetId/reactions/${viewerReaction["id"]}"
          : "https://api.$_domain/repos/$owner/$repo/issues/$issueNumber/reactions/${viewerReaction["id"]}";

      final deleteResp = await httpDelete(
        Uri.parse(deleteUrl),
        headers: {"Authorization": "token $accessToken", "Accept": "application/vnd.github+json"},
      );

      return deleteResp.statusCode == 204;
    } catch (e, st) {
      Logger.logError(LogType.RemoveReaction, e, st);
      return false;
    }
  }

  @override
  Future<CreateIssueResult?> createIssue(
    String accessToken,
    String owner,
    String repo,
    String title,
    String body, {
    List<String>? labels,
    List<String>? assignees,
  }) async {
    try {
      final payload = <String, dynamic>{"title": title, "body": body};
      if (labels != null && labels.isNotEmpty) payload["labels"] = labels;
      if (assignees != null && assignees.isNotEmpty) payload["assignees"] = assignees;

      final response = await httpPost(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/issues"),
        headers: {"Authorization": "token $accessToken", "Content-Type": "application/json", "Accept": "application/vnd.github+json"},
        body: json.encode(payload),
      );

      if (response.statusCode == 201) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return CreateIssueResult(number: data["number"] as int, htmlUrl: data["html_url"]?.toString());
      }
      final responseBody = utf8.decode(response.bodyBytes);
      Logger.logError(LogType.CreateIssue, "HTTP ${response.statusCode}: $responseBody", StackTrace.current);
      return CreateIssueResult.failure(_parseErrorMessage(responseBody));
    } catch (e, st) {
      Logger.logError(LogType.CreateIssue, e, st);
      return CreateIssueResult.failure(e.toString());
    }
  }

  @override
  Future<List<IssueTemplate>> getIssueTemplates(String accessToken, String owner, String repo) async {
    try {
      final dirResponse = await httpGet(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/contents/.github/ISSUE_TEMPLATE"),
        headers: {"Authorization": "token $accessToken", "Accept": "application/vnd.github+json"},
      );

      if (dirResponse.statusCode != 200) {
        print("getIssueTemplates: directory listing returned ${dirResponse.statusCode}: ${utf8.decode(dirResponse.bodyBytes)}");
        return [];
      }

      final listing = json.decode(utf8.decode(dirResponse.bodyBytes));
      if (listing is! List) return [];

      final templates = <IssueTemplate>[];
      final files = listing.take(10).toList();

      for (final file in files) {
        if (file is! Map) continue;
        final name = file["name"]?.toString() ?? '';
        final downloadUrl = file["download_url"]?.toString();
        if (downloadUrl == null) continue;

        final isYaml = name.endsWith('.yml') || name.endsWith('.yaml');
        final isMd = name.endsWith('.md') || name.endsWith('.markdown');
        if (!isYaml && !isMd) continue;

        try {
          final contentResponse = await httpGet(Uri.parse(downloadUrl), headers: {"Authorization": "token $accessToken"});
          if (contentResponse.statusCode != 200) continue;

          final content = utf8.decode(contentResponse.bodyBytes);
          final template = isYaml ? parseYamlTemplate(content, name) : parseMarkdownTemplate(content, name);
          templates.add(template);
        } catch (_) {}
      }

      return templates;
    } catch (e, st) {
      Logger.logError(LogType.GetIssueTemplates, e, st);
      return [];
    }
  }

  @override
  Future<bool> updateIssue(String accessToken, String owner, String repo, int issueNumber, {String? title, String? body}) async {
    try {
      final payload = <String, dynamic>{};
      if (title != null) payload["title"] = title;
      if (body != null) payload["body"] = body;

      final response = await httpPatch(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/issues/$issueNumber"),
        headers: {"Authorization": "token $accessToken", "Content-Type": "application/json", "Accept": "application/vnd.github+json"},
        body: json.encode(payload),
      );

      if (response.statusCode != 200) {
        Logger.logError(LogType.UpdateIssue, "HTTP ${response.statusCode}: ${utf8.decode(response.bodyBytes)}", StackTrace.current);
      }
      return response.statusCode == 200;
    } catch (e, st) {
      Logger.logError(LogType.UpdateIssue, e, st);
      return false;
    }
  }

  @override
  Future<CreateIssueResult?> createPullRequest(
    String accessToken,
    String owner,
    String repo,
    String title,
    String body,
    String head,
    String base, {
    bool draft = false,
  }) async {
    try {
      final response = await httpPost(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/pulls"),
        headers: {"Authorization": "token $accessToken", "Content-Type": "application/json", "Accept": "application/vnd.github+json"},
        body: json.encode({"title": title, "body": body, "head": head, "base": base, if (draft) "draft": true}),
      );

      if (response.statusCode == 201) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return CreateIssueResult(number: data["number"] as int, htmlUrl: data["html_url"]?.toString());
      }
      final responseBody = utf8.decode(response.bodyBytes);
      Logger.logError(LogType.CreatePullRequest, "HTTP ${response.statusCode}: $responseBody", StackTrace.current);
      return CreateIssueResult.failure(_parseErrorMessage(responseBody));
    } catch (e, st) {
      Logger.logError(LogType.CreatePullRequest, e, st);
      return CreateIssueResult.failure(e.toString());
    }
  }

  @override
  Future<bool> updatePullRequest(String accessToken, String owner, String repo, int prNumber, {String? title, String? body}) async {
    try {
      final payload = <String, dynamic>{};
      if (title != null) payload["title"] = title;
      if (body != null) payload["body"] = body;

      final response = await httpPatch(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/pulls/$prNumber"),
        headers: {"Authorization": "token $accessToken", "Content-Type": "application/json", "Accept": "application/vnd.github+json"},
        body: json.encode(payload),
      );

      if (response.statusCode != 200) {
        Logger.logError(LogType.UpdateIssue, "HTTP ${response.statusCode}: ${utf8.decode(response.bodyBytes)}", StackTrace.current);
      }
      return response.statusCode == 200;
    } catch (e, st) {
      Logger.logError(LogType.UpdateIssue, e, st);
      return false;
    }
  }

  @override
  Future<bool> updatePrState(String accessToken, String owner, String repo, int prNumber, String prId, bool close) async {
    try {
      final mutation = close
          ? 'mutation { closePullRequest(input: {pullRequestId: "$prId"}) { pullRequest { state } } }'
          : 'mutation { reopenPullRequest(input: {pullRequestId: "$prId"}) { pullRequest { state } } }';

      final response = await httpPost(
        Uri.parse("https://api.$_domain/graphql"),
        headers: {"Authorization": "bearer $accessToken", "Content-Type": "application/json"},
        body: json.encode({"query": mutation}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return data["errors"] == null;
      }
      return false;
    } catch (e, st) {
      Logger.logError(LogType.UpdateIssueState, e, st);
      return false;
    }
  }

  @override
  Future<bool> updatePrDraftState(String accessToken, String owner, String repo, String prId, bool draft) async {
    try {
      final mutation = draft
          ? 'mutation { convertPullRequestToDraft(input: {pullRequestId: "$prId"}) { pullRequest { id isDraft } } }'
          : 'mutation { markPullRequestReadyForReview(input: {pullRequestId: "$prId"}) { pullRequest { id isDraft } } }';

      final response = await httpPost(
        Uri.parse("https://api.$_domain/graphql"),
        headers: {"Authorization": "bearer $accessToken", "Content-Type": "application/json"},
        body: json.encode({"query": mutation}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return data["errors"] == null;
      }
      return false;
    } catch (e, st) {
      Logger.logError(LogType.UpdateIssueState, e, st);
      return false;
    }
  }

  @override
  Future<(bool, String?)> mergePullRequest(
    String accessToken,
    String owner,
    String repo,
    int prNumber, {
    String method = "merge",
    String? title,
    String? message,
  }) async {
    try {
      final payload = <String, dynamic>{"merge_method": method};
      if (title != null && title.isNotEmpty) payload["commit_title"] = title;
      if (message != null && message.isNotEmpty) payload["commit_message"] = message;

      final response = await httpPut(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/pulls/$prNumber/merge"),
        headers: {"Authorization": "token $accessToken", "Content-Type": "application/json", "Accept": "application/vnd.github+json"},
        body: json.encode(payload),
      );

      if (response.statusCode == 200) return (true, null);
      final responseBody = utf8.decode(response.bodyBytes);
      Logger.logError(LogType.CreatePullRequest, "Merge HTTP ${response.statusCode}: $responseBody", StackTrace.current);
      return (false, _parseErrorMessage(responseBody));
    } catch (e, st) {
      Logger.logError(LogType.CreatePullRequest, e, st);
      return (false, e.toString());
    }
  }

  @override
  Future<(bool, String?)> submitPrReview(String accessToken, String owner, String repo, int prNumber, String event, {String? body}) async {
    try {
      final response = await httpPost(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/pulls/$prNumber/reviews"),
        headers: {"Authorization": "token $accessToken", "Content-Type": "application/json", "Accept": "application/vnd.github+json"},
        body: json.encode({"event": event, "body": body ?? ""}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) return (true, null);
      final responseBody = utf8.decode(response.bodyBytes);
      Logger.logError(LogType.UpdateIssueState, "Review HTTP ${response.statusCode}: $responseBody", StackTrace.current);
      return (false, _parseErrorMessage(responseBody));
    } catch (e, st) {
      Logger.logError(LogType.UpdateIssueState, e, st);
      return (false, e.toString());
    }
  }

  @override
  Future<(List<String>, String?)> getRepoBranches(String accessToken, String owner, String repo) async {
    try {
      final results = await Future.wait([
        httpGet(
          Uri.parse("https://api.$_domain/repos/$owner/$repo/branches?per_page=100"),
          headers: {"Authorization": "token $accessToken", "Accept": "application/vnd.github+json"},
        ),
        httpGet(
          Uri.parse("https://api.$_domain/repos/$owner/$repo"),
          headers: {"Authorization": "token $accessToken", "Accept": "application/vnd.github+json"},
        ),
      ]);

      final branchesResp = results[0];
      final repoResp = results[1];

      final branches = <String>[];
      if (branchesResp.statusCode == 200) {
        final list = json.decode(utf8.decode(branchesResp.bodyBytes)) as List;
        for (final b in list) {
          branches.add(b["name"]?.toString() ?? '');
        }
      }

      String? defaultBranch;
      if (repoResp.statusCode == 200) {
        final data = json.decode(utf8.decode(repoResp.bodyBytes));
        defaultBranch = data["default_branch"]?.toString();
      }

      return (branches, defaultBranch);
    } catch (e, st) {
      Logger.logError(LogType.GetRepoBranches, e, st);
      return (<String>[], null);
    }
  }

  @override
  Future<List<RepoCommit>> getRepoCommits(String accessToken, String owner, String repo, {String? branch, int perPage = 50}) async {
    try {
      final query = 'per_page=$perPage${branch != null && branch.isNotEmpty ? '&sha=${Uri.encodeComponent(branch)}' : ''}';
      final response = await httpGet(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/commits?$query"),
        headers: {"Authorization": "token $accessToken", "Accept": "application/vnd.github+json"},
      );
      if (response.statusCode != 200) return [];
      final list = json.decode(utf8.decode(response.bodyBytes));
      if (list is! List) return [];
      return list
          .whereType<Map>()
          .map((item) {
            final commit = item['commit'] is Map ? item['commit'] as Map : const <dynamic, dynamic>{};
            final message = (commit['message']?.toString() ?? '').split('\n').first.trim();
            final authorMap = commit['author'] is Map ? commit['author'] as Map : const <dynamic, dynamic>{};
            final author = item['author'] is Map ? (item['author'] as Map)['login']?.toString() : null;
            return RepoCommit(
              sha: item['sha']?.toString() ?? '',
              message: message,
              authorUsername: author ?? authorMap['name']?.toString() ?? '',
              authoredAt: DateTime.tryParse(authorMap['date']?.toString() ?? ''),
            );
          })
          .where((commit) => commit.sha.isNotEmpty)
          .toList();
    } catch (e, st) {
      Logger.logError(LogType.GetRepoBranches, e, st);
      return [];
    }
  }

  @override
  Future<List<IssueTemplate>> getPrTemplates(String accessToken, String owner, String repo) async {
    try {
      final templates = <IssueTemplate>[];

      // Check for single default template
      final singleResp = await httpGet(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/contents/.github/pull_request_template.md"),
        headers: {"Authorization": "token $accessToken", "Accept": "application/vnd.github+json"},
      );

      if (singleResp.statusCode == 200) {
        final data = json.decode(utf8.decode(singleResp.bodyBytes));
        final downloadUrl = data["download_url"]?.toString();
        if (downloadUrl != null) {
          final contentResp = await httpGet(Uri.parse(downloadUrl), headers: {"Authorization": "token $accessToken"});
          if (contentResp.statusCode == 200) {
            templates.add(IssueTemplate(name: "Default", description: "", body: utf8.decode(contentResp.bodyBytes)));
          }
        }
      }

      // Check for multiple templates directory
      final dirResp = await httpGet(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/contents/.github/PULL_REQUEST_TEMPLATE"),
        headers: {"Authorization": "token $accessToken", "Accept": "application/vnd.github+json"},
      );

      if (dirResp.statusCode == 200) {
        final listing = json.decode(utf8.decode(dirResp.bodyBytes));
        if (listing is List) {
          for (final file in listing.take(10)) {
            if (file is! Map) continue;
            final name = file["name"]?.toString() ?? '';
            final downloadUrl = file["download_url"]?.toString();
            if (downloadUrl == null) continue;
            if (!name.endsWith('.md') && !name.endsWith('.markdown')) continue;

            try {
              final contentResp = await httpGet(Uri.parse(downloadUrl), headers: {"Authorization": "token $accessToken"});
              if (contentResp.statusCode != 200) continue;
              final content = utf8.decode(contentResp.bodyBytes);
              final displayName = name.replaceAll(RegExp(r'\.(md|markdown)$', caseSensitive: false), '').replaceAll(RegExp(r'[_-]'), ' ');
              templates.add(IssueTemplate(name: displayName, description: "", body: content));
            } catch (_) {}
          }
        }
      }

      return templates;
    } catch (e, st) {
      Logger.logError(LogType.GetIssueTemplates, e, st);
      return [];
    }
  }
  @override
  Future<CreateIssueResult?> createRelease(
    String accessToken,
    String owner,
    String repo,
    String tagName,
    String name,
    String body, {
    bool draft = false,
    bool prerelease = false,
    String? targetCommitish,
  }) async {
    try {
      final payload = <String, dynamic>{
        "tag_name": tagName,
        "name": name,
        "body": body,
        "draft": draft,
        "prerelease": prerelease,
        if (targetCommitish != null && targetCommitish.isNotEmpty) "target_commitish": targetCommitish,
      };
      final response = await httpPost(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/releases"),
        headers: {"Authorization": "token $accessToken", "Content-Type": "application/json", "Accept": "application/vnd.github+json"},
        body: json.encode(payload),
      );
      if (response.statusCode == 201) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return CreateIssueResult(number: data["id"] as int? ?? 0, htmlUrl: data["html_url"]?.toString());
      }
      final responseBody = utf8.decode(response.bodyBytes);
      Logger.logError(LogType.CreateIssue, "HTTP ${response.statusCode}: $responseBody", StackTrace.current);
      return CreateIssueResult.failure(_parseErrorMessage(responseBody));
    } catch (e, st) {
      Logger.logError(LogType.CreateIssue, e, st);
      return CreateIssueResult.failure(e.toString());
    }
  }

  @override
  Future<(bool, String?)> updateRelease(
    String accessToken,
    String owner,
    String repo,
    int releaseId, {
    String? tagName,
    String? name,
    String? body,
    bool? draft,
    bool? prerelease,
  }) async {
    try {
      final payload = <String, dynamic>{};
      if (tagName != null) payload["tag_name"] = tagName;
      if (name != null) payload["name"] = name;
      if (body != null) payload["body"] = body;
      if (draft != null) payload["draft"] = draft;
      if (prerelease != null) payload["prerelease"] = prerelease;
      final response = await httpPatch(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/releases/$releaseId"),
        headers: {"Authorization": "token $accessToken", "Content-Type": "application/json", "Accept": "application/vnd.github+json"},
        body: json.encode(payload),
      );
      if (response.statusCode == 200) return (true, null);
      return (false, _parseErrorMessage(utf8.decode(response.bodyBytes)));
    } catch (e, st) {
      Logger.logError(LogType.UpdateIssue, e, st);
      return (false, e.toString());
    }
  }

  @override
  Future<(bool, String?)> deleteRelease(String accessToken, String owner, String repo, int releaseId) async {
    try {
      final response = await httpDelete(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/releases/$releaseId"),
        headers: {"Authorization": "token $accessToken", "Accept": "application/vnd.github+json"},
      );
      if (response.statusCode == 204) return (true, null);
      return (false, _parseErrorMessage(utf8.decode(response.bodyBytes)));
    } catch (e, st) {
      Logger.logError(LogType.UpdateIssue, e, st);
      return (false, e.toString());
    }
  }

  @override
  Future<(bool, String?)> createTagRef(String accessToken, String owner, String repo, String tagName, String sha) async {
    try {
      final response = await httpPost(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/git/refs"),
        headers: {"Authorization": "token $accessToken", "Content-Type": "application/json", "Accept": "application/vnd.github+json"},
        body: json.encode({"ref": "refs/tags/$tagName", "sha": sha}),
      );
      if (response.statusCode == 201 || response.statusCode == 200) return (true, null);
      final body = utf8.decode(response.bodyBytes);
      return (false, _parseErrorMessage(body));
    } catch (e, st) {
      Logger.logError(LogType.CreateTag, e, st);
      return (false, e.toString());
    }
  }

  @override
  Future<String?> resolveCommitSha(String accessToken, String owner, String repo, String ref) async {
    try {
      final response = await httpGet(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/commits/${Uri.encodeComponent(ref)}"),
        headers: {"Authorization": "token $accessToken", "Accept": "application/vnd.github+json"},
      );
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return data["sha"]?.toString();
      }
    } catch (e, st) {
      Logger.logError(LogType.GetTags, e, st);
    }
    return null;
  }

  @override
  Future<(bool, String?)> deleteTagRef(String accessToken, String owner, String repo, String tagName) async {
    try {
      final response = await httpDelete(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/git/refs/tags/${Uri.encodeComponent(tagName)}"),
        headers: {"Authorization": "token $accessToken", "Accept": "application/vnd.github+json"},
      );
      if (response.statusCode == 204 || response.statusCode == 422) return (true, null);
      return (false, _parseErrorMessage(utf8.decode(response.bodyBytes)));
    } catch (e, st) {
      Logger.logError(LogType.CreateTag, e, st);
      return (false, e.toString());
    }
  }

  @override
  Future<String?> getBranchHeadSha(String accessToken, String owner, String repo, String branch) async {
    try {
      final response = await httpGet(
        Uri.parse("https://api.$_domain/repos/$owner/$repo/branches/${Uri.encodeComponent(branch)}"),
        headers: {"Authorization": "token $accessToken", "Accept": "application/json"},
      );
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return data["commit"]?["sha"] as String?;
      }
    } catch (e, st) {
      Logger.logError(LogType.GetTags, e, st);
    }
    return null;
  }

}
