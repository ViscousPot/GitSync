import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/auth/github_app_manager.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/type/issue.dart';
import 'package:GitSync/type/issue_detail.dart';
import 'package:GitSync/type/issue_template.dart';
import 'package:GitSync/type/pr_detail.dart';
import 'package:GitSync/type/pull_request.dart';
import 'package:GitSync/type/action_run.dart';
import 'package:GitSync/type/repo_commit.dart';
import 'package:GitSync/type/repo_summary.dart';
import 'package:GitSync/type/release.dart';
import 'package:GitSync/type/showcase_feature.dart';
import 'package:GitSync/type/tag.dart';
import 'package:GitSync/ui/component/provider_icons.dart';
import 'package:flutter/widgets.dart';
import 'package:GitSync/api/manager/auth/gitlab_manager.dart';
import 'package:oauth2_client/github_oauth2_client.dart';
import 'package:oauth2_client/oauth2_client.dart';
import '../../manager/auth/codeberg_manager.dart';
import '../../manager/auth/gitea_manager.dart';
import '../../manager/auth/github_manager.dart';
import '../../../type/git_provider.dart';

class GitProviderManager {
  // ignore: non_constant_identifier_names
  static Map<GitProvider, Widget> GitProviderIconsMap(BuildContext context) => {
    for (final provider in GitProvider.values) provider: gitProviderIcon(context, provider),
  };

  static GitProviderManager? getGitProviderManager(GitProvider provider, bool githubAppOauth) {
    return switch (provider) {
      GitProvider.GITHUB => githubAppOauth ? GithubAppManager() : GithubManager(),
      GitProvider.GITEA => GiteaManager(),
      GitProvider.CODEBERG => CodebergManager(),
      GitProvider.GITLAB => GitlabManager(),
      GitProvider.HTTPS => null,
      GitProvider.SSH => null,
    };
  }

  bool get supportsMostCommentedIssueSort => true;
  bool get supportsReviewerFilter => true;
  bool get supportsPrLabelFilter => true;
  bool get supportsPrAssigneeFilter => true;
  bool get supportsPrMilestoneFilter => true;

  String get clientId => "";
  String? get clientSecret => null;
  List<String>? get scopes => null;

  bool get supportsSshSigningKeyUpload => false;

  Future<void> uploadSshSigningKey(String accessToken, String title, String publicKey) async {
    throw UnsupportedError("SSH signing key upload is not supported for this provider");
  }

  OAuth2Client get oauthClient => GitHubOAuth2Client(redirectUri: 'gitsync://auth', customUriScheme: 'gitsync');

  Future<String?> getToken(String token, Future<void> Function(String p1, DateTime? p2, String p3) setAccessRefreshToken) async {
    final tokenParts = token.split(conflictSeparator);
    final accessToken = tokenParts.first;
    final expirationDate = tokenParts.length >= 2 && int.tryParse(tokenParts[1]) != null
        ? DateTime.fromMillisecondsSinceEpoch(int.parse(tokenParts[1]))
        : null;
    final refreshToken = tokenParts.last;

    if (!token.contains(conflictSeparator) || refreshToken.isEmpty || expirationDate == null || expirationDate.isAfter(DateTime.now())) {
      return accessToken;
    }

    if (accessToken.isEmpty) return null;

    final client = oauthClient;
    try {
      final refreshed = await client.refreshToken(refreshToken, clientId: clientId, clientSecret: clientSecret);

      if (refreshed.accessToken != null) {
        if (refreshed.accessToken == null || refreshed.refreshToken == null) return null;
        await setAccessRefreshToken(refreshed.accessToken!, refreshed.expirationDate, refreshed.refreshToken!);
        return refreshed.accessToken;
      }
    } on FormatException {
      return accessToken;
    }
    return null;
  }

  Future<(String, String, String)?> launchOAuthFlow([List<String>? scopeOverride]) async {
    final response = await oauthClient.getTokenWithAuthCodeFlow(clientId: clientId, clientSecret: clientSecret, scopes: scopeOverride ?? scopes);

    if (response.accessToken == null) return null;

    final usernameAndEmail = await getUsernameAndEmail(response.accessToken!);
    if (usernameAndEmail == null) return null;

    return (
      usernameAndEmail.$1,
      usernameAndEmail.$2,
      buildAccessRefreshToken(response.accessToken ?? "", response.expirationDate, response.refreshToken),
    );
  }

  Future<(String, String)?> getUsernameAndEmail(String accessToken) async {
    return null;
  }

  Future<(String, String?)?> createRepo(String accessToken, String username, String repoName, bool isPrivate) async {
    return null;
  }

  Future<void> getRepos(
    String accessToken,
    String searchString,
    Function(List<RepoSummary>) updateCallback,
    Function(Function()?) nextPageCallback,
  ) async {}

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
  }) async {}

  Future<List<Milestone>> getMilestones(String accessToken, String owner, String repo) async {
    return [];
  }

  Future<List<GitProject>> getProjects(String accessToken, String owner, String repo) async {
    return [];
  }

  Future<List<String>> getLabels(String accessToken, String owner, String repo) async {
    return [];
  }

  Future<List<String>> getCollaborators(String accessToken, String owner, String repo) async {
    return [];
  }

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
  }) async {}

  Future<void> getTags(
    String accessToken,
    String owner,
    String repo,
    Function(List<Tag>) updateCallback,
    Function(Function()?) nextPageCallback, {
    void Function()? onError,
  }) async {}

  Future<void> getReleases(
    String accessToken,
    String owner,
    String repo,
    Function(List<Release>) updateCallback,
    Function(Function()?) nextPageCallback, {
    void Function()? onError,
  }) async {}

  Future<void> getActionRuns(
    String accessToken,
    String owner,
    String repo,
    String state,
    Function(List<ActionRun>) updateCallback,
    Function(Function()?) nextPageCallback, {
    void Function()? onError,
  }) async {}

  Future<ActionRunDetail?> getActionRunDetail(String accessToken, String owner, String repo, int runId) async {
    return null;
  }

  Future<String?> getActionJobLogs(String accessToken, String owner, String repo, int jobId) async {
    return null;
  }

  Future<(bool, String?)> cancelActionRun(String accessToken, String owner, String repo, int runId) async {
    return (false, null);
  }

  Future<(bool, String?)> rerunActionRun(String accessToken, String owner, String repo, int runId, {bool failedOnly = false}) async {
    return (false, null);
  }

  Future<IssueDetail?> getIssueDetail(String accessToken, String owner, String repo, int issueNumber) async {
    return null;
  }

  Future<PrDetail?> getPrDetail(String accessToken, String owner, String repo, int prNumber) async {
    return null;
  }

  Future<IssueComment?> addIssueComment(String accessToken, String owner, String repo, int issueNumber, String body) async {
    return null;
  }

  Future<bool> updateIssueState(String accessToken, String owner, String repo, int issueNumber, String issueId, bool close) async {
    return false;
  }

  Future<bool> addReaction(String accessToken, String owner, String repo, int issueNumber, String targetId, String reaction, bool isComment) async {
    return false;
  }

  Future<bool> removeReaction(
    String accessToken,
    String owner,
    String repo,
    int issueNumber,
    String targetId,
    String reaction,
    bool isComment,
  ) async {
    return false;
  }

  Future<CreateIssueResult?> createIssue(
    String accessToken,
    String owner,
    String repo,
    String title,
    String body, {
    List<String>? labels,
    List<String>? assignees,
  }) async {
    return null;
  }

  Future<List<IssueTemplate>> getIssueTemplates(String accessToken, String owner, String repo) async {
    return [];
  }

  Future<bool> updateIssue(String accessToken, String owner, String repo, int issueNumber, {String? title, String? body}) async {
    return false;
  }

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
    return null;
  }

  Future<bool> updatePullRequest(String accessToken, String owner, String repo, int prNumber, {String? title, String? body}) async {
    return false;
  }

  Future<bool> updatePrState(String accessToken, String owner, String repo, int prNumber, String prId, bool close) async {
    return false;
  }

  Future<bool> updatePrDraftState(String accessToken, String owner, String repo, String prId, bool draft) async {
    return false;
  }

  Future<(bool, String?)> mergePullRequest(
    String accessToken,
    String owner,
    String repo,
    int prNumber, {
    String method = "merge",
    String? title,
    String? message,
  }) async {
    return (false, null);
  }

  Future<(bool, String?)> submitPrReview(String accessToken, String owner, String repo, int prNumber, String event, {String? body}) async {
    return (false, null);
  }

  Future<Map<ShowcaseFeature, int?>> getFeatureCounts(String accessToken, String owner, String repo, [List<ShowcaseFeature>? features]) async {
    return {};
  }

  Future<(List<String>, String?)> getRepoBranches(String accessToken, String owner, String repo) async {
    return (<String>[], null);
  }

  Future<List<RepoCommit>> getRepoCommits(String accessToken, String owner, String repo, {String? branch, int perPage = 50}) async {
    return [];
  }

  Future<List<IssueTemplate>> getPrTemplates(String accessToken, String owner, String repo) async {
    return [];
  }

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
    return null;
  }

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
    return (false, null);
  }

  Future<(bool, String?)> deleteRelease(String accessToken, String owner, String repo, int releaseId) async {
    return (false, null);
  }

  Future<(bool, String?)> createTagRef(String accessToken, String owner, String repo, String tagName, String sha) async {
    return (false, null);
  }

  Future<(bool, String?)> deleteTagRef(String accessToken, String owner, String repo, String tagName) async {
    return (false, null);
  }

  Future<String?> getBranchHeadSha(String accessToken, String owner, String repo, String branch) async {
    return null;
  }

  Future<String?> resolveCommitSha(String accessToken, String owner, String repo, String ref) async {
    return null;
  }
}
