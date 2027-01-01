import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('ar'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ja'),
    Locale('pt'),
    Locale('ru'),
    Locale('vi'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @dontShowAgain.
  ///
  /// In en, this message translates to:
  /// **'Don\'t Show Again'**
  String get dontShowAgain;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @learnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn More'**
  String get learnMore;

  /// No description provided for @loadingElipsis.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loadingElipsis;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @renameDescription.
  ///
  /// In en, this message translates to:
  /// **'Rename the selected file or folder'**
  String get renameDescription;

  /// No description provided for @selectAllDescription.
  ///
  /// In en, this message translates to:
  /// **'Select all visible files and folders'**
  String get selectAllDescription;

  /// No description provided for @deselectAllDescription.
  ///
  /// In en, this message translates to:
  /// **'Deselect all selected files and folders'**
  String get deselectAllDescription;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @optionalLabel.
  ///
  /// In en, this message translates to:
  /// **'(optional)'**
  String get optionalLabel;

  /// No description provided for @ios.
  ///
  /// In en, this message translates to:
  /// **'iOS'**
  String get ios;

  /// No description provided for @android.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get android;

  /// No description provided for @syncStartPull.
  ///
  /// In en, this message translates to:
  /// **'Syncing changes…'**
  String get syncStartPull;

  /// No description provided for @syncStartPush.
  ///
  /// In en, this message translates to:
  /// **'Syncing local changes…'**
  String get syncStartPush;

  /// No description provided for @syncNotRequired.
  ///
  /// In en, this message translates to:
  /// **'Sync not required!'**
  String get syncNotRequired;

  /// No description provided for @syncComplete.
  ///
  /// In en, this message translates to:
  /// **'Repository synced!'**
  String get syncComplete;

  /// No description provided for @syncInProgress.
  ///
  /// In en, this message translates to:
  /// **'Sync In Progress'**
  String get syncInProgress;

  /// No description provided for @syncScheduled.
  ///
  /// In en, this message translates to:
  /// **'Sync Scheduled'**
  String get syncScheduled;

  /// No description provided for @detectingChanges.
  ///
  /// In en, this message translates to:
  /// **'Detecting Changes…'**
  String get detectingChanges;

  /// No description provided for @thisActionCannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get thisActionCannotBeUndone;

  /// No description provided for @forcePushProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'force push progress'**
  String get forcePushProgressLabel;

  /// No description provided for @forcePullProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'force pull progress'**
  String get forcePullProgressLabel;

  /// No description provided for @moreSyncOptionsLabel.
  ///
  /// In en, this message translates to:
  /// **'more sync options'**
  String get moreSyncOptionsLabel;

  /// No description provided for @repositorySettingsLabel.
  ///
  /// In en, this message translates to:
  /// **'repository settings'**
  String get repositorySettingsLabel;

  /// No description provided for @selectDirLabel.
  ///
  /// In en, this message translates to:
  /// **'select directory'**
  String get selectDirLabel;

  /// No description provided for @backLabel.
  ///
  /// In en, this message translates to:
  /// **'back'**
  String get backLabel;

  /// No description provided for @premiumDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock Premium'**
  String get premiumDialogTitle;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumTitle;

  /// No description provided for @premiumOnboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'More than one repo?'**
  String get premiumOnboardingTitle;

  /// No description provided for @premiumOnboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Premium is a one-time upgrade for multiple repositories, filters and LFS. Skip if one repo is all you need.'**
  String get premiumOnboardingSubtitle;

  /// No description provided for @restorePurchase.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchase'**
  String get restorePurchase;

  /// No description provided for @premiumPurchaseNow.
  ///
  /// In en, this message translates to:
  /// **'Purchase now · %s'**
  String get premiumPurchaseNow;

  /// No description provided for @premiumEnterprise.
  ///
  /// In en, this message translates to:
  /// **'Enterprise'**
  String get premiumEnterprise;

  /// No description provided for @premiumNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get premiumNotNow;

  /// No description provided for @premiumFootnote.
  ///
  /// In en, this message translates to:
  /// **'Purchased via GitHub Sponsors · may take up to 1 day to activate\nRestore Purchase · sign in with GitHub to verify sponsor status\nEnterprise · volume licensing and custom billing for teams'**
  String get premiumFootnote;

  /// No description provided for @premiumAiBadge.
  ///
  /// In en, this message translates to:
  /// **'AI Credits'**
  String get premiumAiBadge;

  /// No description provided for @premiumAiTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Credits Included'**
  String get premiumAiTitle;

  /// No description provided for @premiumAiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A one-time bonus, automatically credited with Premium.'**
  String get premiumAiSubtitle;

  /// No description provided for @premiumAiCreditsFeature.
  ///
  /// In en, this message translates to:
  /// **'37,000 AI credits (~105 chats), on the house'**
  String get premiumAiCreditsFeature;

  /// No description provided for @premiumAiPoweredFeature.
  ///
  /// In en, this message translates to:
  /// **'Powered by Claude, no API key needed'**
  String get premiumAiPoweredFeature;

  /// No description provided for @premiumAiHostedFeature.
  ///
  /// In en, this message translates to:
  /// **'Hosted by GitSync, ready to use in-app'**
  String get premiumAiHostedFeature;

  /// No description provided for @premiumAiKeepFeature.
  ///
  /// In en, this message translates to:
  /// **'Keep what you don\'t spend'**
  String get premiumAiKeepFeature;

  /// No description provided for @premiumIosOnlyTag.
  ///
  /// In en, this message translates to:
  /// **'iOS only'**
  String get premiumIosOnlyTag;

  /// No description provided for @premiumLargeFilesBadge.
  ///
  /// In en, this message translates to:
  /// **'Large files'**
  String get premiumLargeFilesBadge;

  /// No description provided for @premiumFiltersBadge.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get premiumFiltersBadge;

  /// No description provided for @premiumStoreOnly.
  ///
  /// In en, this message translates to:
  /// **'Store only'**
  String get premiumStoreOnly;

  /// No description provided for @premiumAvailableOnPlayStore.
  ///
  /// In en, this message translates to:
  /// **'Available on the Play Store'**
  String get premiumAvailableOnPlayStore;

  /// No description provided for @premiumMultiRepoTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Multiple Repos'**
  String get premiumMultiRepoTitle;

  /// No description provided for @premiumMultiRepoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'One app. All your repositories.\nEach with its own credentials and settings.'**
  String get premiumMultiRepoSubtitle;

  /// No description provided for @premiumUnlimitedContainers.
  ///
  /// In en, this message translates to:
  /// **'Unlimited containers'**
  String get premiumUnlimitedContainers;

  /// No description provided for @premiumIndependentAuth.
  ///
  /// In en, this message translates to:
  /// **'Independent auth per repo'**
  String get premiumIndependentAuth;

  /// No description provided for @premiumAutoAddSubmodules.
  ///
  /// In en, this message translates to:
  /// **'Auto-add submodules'**
  String get premiumAutoAddSubmodules;

  /// No description provided for @premiumEnhancedSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automated background sync on iOS.\nAs low as once per minute.'**
  String get premiumEnhancedSyncSubtitle;

  /// No description provided for @premiumSyncPerMinute.
  ///
  /// In en, this message translates to:
  /// **'Sync as often as every minute'**
  String get premiumSyncPerMinute;

  /// No description provided for @premiumServerTriggered.
  ///
  /// In en, this message translates to:
  /// **'Server push notifications'**
  String get premiumServerTriggered;

  /// No description provided for @premiumWorksAppClosed.
  ///
  /// In en, this message translates to:
  /// **'Works even when app is closed'**
  String get premiumWorksAppClosed;

  /// No description provided for @premiumReliableDelivery.
  ///
  /// In en, this message translates to:
  /// **'Reliable, on-schedule delivery'**
  String get premiumReliableDelivery;

  /// No description provided for @premiumGitLfsTitle.
  ///
  /// In en, this message translates to:
  /// **'Git LFS'**
  String get premiumGitLfsTitle;

  /// No description provided for @premiumGitLfsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Full support for Git Large File Storage.\nSync repos with large binary files effortlessly.'**
  String get premiumGitLfsSubtitle;

  /// No description provided for @premiumFullLfsSupport.
  ///
  /// In en, this message translates to:
  /// **'Full Git LFS support'**
  String get premiumFullLfsSupport;

  /// No description provided for @premiumTrackLargeFiles.
  ///
  /// In en, this message translates to:
  /// **'Track large binary files'**
  String get premiumTrackLargeFiles;

  /// No description provided for @premiumAutoLfsPullPush.
  ///
  /// In en, this message translates to:
  /// **'Automatic LFS pull/push'**
  String get premiumAutoLfsPullPush;

  /// No description provided for @premiumGitFiltersTitle.
  ///
  /// In en, this message translates to:
  /// **'Git Filters'**
  String get premiumGitFiltersTitle;

  /// No description provided for @premiumGitFiltersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Support for git filters including git-lfs,\ngit-crypt, and more coming soon.'**
  String get premiumGitFiltersSubtitle;

  /// No description provided for @premiumGitLfsFilter.
  ///
  /// In en, this message translates to:
  /// **'git-lfs filter'**
  String get premiumGitLfsFilter;

  /// No description provided for @premiumGitCryptFilter.
  ///
  /// In en, this message translates to:
  /// **'git-crypt filter'**
  String get premiumGitCryptFilter;

  /// No description provided for @premiumMoreFiltersSoon.
  ///
  /// In en, this message translates to:
  /// **'More filters coming soon'**
  String get premiumMoreFiltersSoon;

  /// No description provided for @premiumIndieDevTitle.
  ///
  /// In en, this message translates to:
  /// **'Built by one developer'**
  String get premiumIndieDevTitle;

  /// No description provided for @premiumIndieDevSubtitle.
  ///
  /// In en, this message translates to:
  /// **'GitSync is an independent project, not a company. Buying Premium pays for the time that goes into it.'**
  String get premiumIndieDevSubtitle;

  /// No description provided for @switchToClientMode.
  ///
  /// In en, this message translates to:
  /// **'Switch to Client Mode…'**
  String get switchToClientMode;

  /// No description provided for @switchToSyncMode.
  ///
  /// In en, this message translates to:
  /// **'Switch to Sync Mode…'**
  String get switchToSyncMode;

  /// No description provided for @defaultTo.
  ///
  /// In en, this message translates to:
  /// **'Default to'**
  String get defaultTo;

  /// No description provided for @clientMode.
  ///
  /// In en, this message translates to:
  /// **'Client Mode'**
  String get clientMode;

  /// No description provided for @clientModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Expanded Git UI\n(Advanced)'**
  String get clientModeDescription;

  /// No description provided for @syncMode.
  ///
  /// In en, this message translates to:
  /// **'Sync Mode'**
  String get syncMode;

  /// No description provided for @syncModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Automated syncing\n(Beginner-friendly)'**
  String get syncModeDescription;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync Changes'**
  String get syncNow;

  /// No description provided for @syncAllChanges.
  ///
  /// In en, this message translates to:
  /// **'Sync All Changes'**
  String get syncAllChanges;

  /// No description provided for @stageAndCommit.
  ///
  /// In en, this message translates to:
  /// **'Stage & Commit'**
  String get stageAndCommit;

  /// No description provided for @downloadChanges.
  ///
  /// In en, this message translates to:
  /// **'Download Changes'**
  String get downloadChanges;

  /// No description provided for @uploadChanges.
  ///
  /// In en, this message translates to:
  /// **'Upload Changes'**
  String get uploadChanges;

  /// No description provided for @downloadAndOverwrite.
  ///
  /// In en, this message translates to:
  /// **'Download + Overwrite'**
  String get downloadAndOverwrite;

  /// No description provided for @uploadAndOverwrite.
  ///
  /// In en, this message translates to:
  /// **'Upload + Overwrite'**
  String get uploadAndOverwrite;

  /// No description provided for @fetchRemote.
  ///
  /// In en, this message translates to:
  /// **'Fetch %s'**
  String get fetchRemote;

  /// No description provided for @pullChanges.
  ///
  /// In en, this message translates to:
  /// **'Pull Changes'**
  String get pullChanges;

  /// No description provided for @pushChanges.
  ///
  /// In en, this message translates to:
  /// **'Push Changes'**
  String get pushChanges;

  /// No description provided for @updateSubmodules.
  ///
  /// In en, this message translates to:
  /// **'Update Submodules'**
  String get updateSubmodules;

  /// No description provided for @forcePush.
  ///
  /// In en, this message translates to:
  /// **'Force Push'**
  String get forcePush;

  /// No description provided for @forcePushing.
  ///
  /// In en, this message translates to:
  /// **'Force pushing…'**
  String get forcePushing;

  /// No description provided for @confirmForcePush.
  ///
  /// In en, this message translates to:
  /// **'Confirm Force Push'**
  String get confirmForcePush;

  /// No description provided for @confirmForcePushMsg.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to force push these changes? Any ongoing merge conflicts will be aborted.'**
  String get confirmForcePushMsg;

  /// No description provided for @forcePull.
  ///
  /// In en, this message translates to:
  /// **'Force Pull'**
  String get forcePull;

  /// No description provided for @forcePulling.
  ///
  /// In en, this message translates to:
  /// **'Force pulling…'**
  String get forcePulling;

  /// No description provided for @confirmForcePull.
  ///
  /// In en, this message translates to:
  /// **'Confirm Force Pull'**
  String get confirmForcePull;

  /// No description provided for @confirmForcePullMsg.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to force pull these changes? Any ongoing merge conflicts will be ignored.'**
  String get confirmForcePullMsg;

  /// No description provided for @localHistoryOverwriteWarning.
  ///
  /// In en, this message translates to:
  /// **'This action will overwrite the local history and cannot be undone.'**
  String get localHistoryOverwriteWarning;

  /// No description provided for @forcePushPullMessage.
  ///
  /// In en, this message translates to:
  /// **'Please do not close or exit the app until the process is complete.'**
  String get forcePushPullMessage;

  /// No description provided for @manualSync.
  ///
  /// In en, this message translates to:
  /// **'Manual Sync'**
  String get manualSync;

  /// No description provided for @manualSyncMsg.
  ///
  /// In en, this message translates to:
  /// **'Select the files you would like to sync'**
  String get manualSyncMsg;

  /// No description provided for @commit.
  ///
  /// In en, this message translates to:
  /// **'Commit'**
  String get commit;

  /// No description provided for @unstage.
  ///
  /// In en, this message translates to:
  /// **'Unstage'**
  String get unstage;

  /// No description provided for @stage.
  ///
  /// In en, this message translates to:
  /// **'Stage'**
  String get stage;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get selectAll;

  /// No description provided for @deselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect All'**
  String get deselectAll;

  /// No description provided for @noUncommittedChanges.
  ///
  /// In en, this message translates to:
  /// **'No uncommitted changes'**
  String get noUncommittedChanges;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard Changes'**
  String get discardChanges;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard Changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesMsg.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to discard all changes to \"%s\"?'**
  String get discardChangesMsg;

  /// No description provided for @mergeConflictItemMessage.
  ///
  /// In en, this message translates to:
  /// **'There is a merge conflict! Tap to resolve'**
  String get mergeConflictItemMessage;

  /// No description provided for @conflictingFiles.
  ///
  /// In en, this message translates to:
  /// **'Conflicting files'**
  String get conflictingFiles;

  /// No description provided for @mergeConflict.
  ///
  /// In en, this message translates to:
  /// **'Merge Conflict'**
  String get mergeConflict;

  /// No description provided for @mergeDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Use the editor to resolve the merge conflicts'**
  String get mergeDialogMessage;

  /// No description provided for @commitMessage.
  ///
  /// In en, this message translates to:
  /// **'Commit Message'**
  String get commitMessage;

  /// No description provided for @abortMerge.
  ///
  /// In en, this message translates to:
  /// **'Abort Merge'**
  String get abortMerge;

  /// No description provided for @resolveLater.
  ///
  /// In en, this message translates to:
  /// **'Resolve Later'**
  String get resolveLater;

  /// No description provided for @keepChanges.
  ///
  /// In en, this message translates to:
  /// **'Keep Changes'**
  String get keepChanges;

  /// No description provided for @current.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get current;

  /// No description provided for @both.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get both;

  /// No description provided for @remote.
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get remote;

  /// No description provided for @incoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get incoming;

  /// No description provided for @merge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get merge;

  /// No description provided for @resolve.
  ///
  /// In en, this message translates to:
  /// **'Resolve'**
  String get resolve;

  /// No description provided for @merging.
  ///
  /// In en, this message translates to:
  /// **'Merging…'**
  String get merging;

  /// No description provided for @resolving.
  ///
  /// In en, this message translates to:
  /// **'Resolving…'**
  String get resolving;

  /// No description provided for @clearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear Selection'**
  String get clearSelection;

  /// No description provided for @keepSelected.
  ///
  /// In en, this message translates to:
  /// **'Keep Selected'**
  String get keepSelected;

  /// No description provided for @resolveAll.
  ///
  /// In en, this message translates to:
  /// **'Resolve All'**
  String get resolveAll;

  /// No description provided for @allCurrent.
  ///
  /// In en, this message translates to:
  /// **'All Current'**
  String get allCurrent;

  /// No description provided for @allIncoming.
  ///
  /// In en, this message translates to:
  /// **'All Incoming'**
  String get allIncoming;

  /// No description provided for @iosClearDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Is this a fresh install?'**
  String get iosClearDataTitle;

  /// No description provided for @iosClearDataMsg.
  ///
  /// In en, this message translates to:
  /// **'We detected that this might be a reinstallation, but it could also be a false alarm. On iOS, your Keychain isn’t cleared when you delete and reinstall the app, so some data may still be stored securely.\n\nIf this isn’t a fresh install, or you don’t want to reset, you can safely skip this step.'**
  String get iosClearDataMsg;

  /// No description provided for @clearDataConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm App Data Reset'**
  String get clearDataConfirmTitle;

  /// No description provided for @clearDataConfirmMsg.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete all app data, including Keychain entries. Are you sure you want to proceed?'**
  String get clearDataConfirmMsg;

  /// No description provided for @iosClearDataAction.
  ///
  /// In en, this message translates to:
  /// **'Clear All Data'**
  String get iosClearDataAction;

  /// No description provided for @legacyAppUserDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the New Version!'**
  String get legacyAppUserDialogTitle;

  /// No description provided for @legacyAppUserDialogMessagePart1.
  ///
  /// In en, this message translates to:
  /// **'We\'ve rebuilt the app from the ground up for better performance and future growth.'**
  String get legacyAppUserDialogMessagePart1;

  /// No description provided for @legacyAppUserDialogMessagePart2.
  ///
  /// In en, this message translates to:
  /// **'Regrettably, your old settings can\'t be carried over, so you\'ll need to set things up again.\n\nAll your favorite features are still here. Multi-repo support is now part of a small one-time upgrade that helps support ongoing development.'**
  String get legacyAppUserDialogMessagePart2;

  /// No description provided for @legacyAppUserDialogMessagePart3.
  ///
  /// In en, this message translates to:
  /// **'Thanks for sticking with us :)'**
  String get legacyAppUserDialogMessagePart3;

  /// No description provided for @setUp.
  ///
  /// In en, this message translates to:
  /// **'Set Up'**
  String get setUp;

  /// No description provided for @welcomeSetupPrompt.
  ///
  /// In en, this message translates to:
  /// **'Would you like to go through a quick setup to get started?'**
  String get welcomeSetupPrompt;

  /// No description provided for @welcomePositive.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go'**
  String get welcomePositive;

  /// No description provided for @welcomeNegative.
  ///
  /// In en, this message translates to:
  /// **'I\'m familiar'**
  String get welcomeNegative;

  /// No description provided for @notificationDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get notificationDialogTitle;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose which system notifications GitSync can send'**
  String get notificationsSubtitle;

  /// No description provided for @notificationsRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'System alerts for sync, conflicts, errors and retries'**
  String get notificationsRowSubtitle;

  /// No description provided for @notificationsOnCount.
  ///
  /// In en, this message translates to:
  /// **'%s on'**
  String get notificationsOnCount;

  /// No description provided for @notificationsSyncStatus.
  ///
  /// In en, this message translates to:
  /// **'Sync status'**
  String get notificationsSyncStatus;

  /// No description provided for @notificationsNetworkRetries.
  ///
  /// In en, this message translates to:
  /// **'Network retries'**
  String get notificationsNetworkRetries;

  /// No description provided for @notificationsActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity & progress'**
  String get notificationsActivityTitle;

  /// No description provided for @notificationsActivitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sync scheduled, in progress, detecting changes, syncing, resolving merge'**
  String get notificationsActivitySubtitle;

  /// No description provided for @notificationsCompletionTitle.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get notificationsCompletionTitle;

  /// No description provided for @notificationsCompletionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Repository synced, sync not required'**
  String get notificationsCompletionSubtitle;

  /// No description provided for @notificationsRetryWarningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Retry warnings'**
  String get notificationsRetryWarningsTitle;

  /// No description provided for @notificationsRetryWarningsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Poor network or unavailable, will retry'**
  String get notificationsRetryWarningsSubtitle;

  /// No description provided for @notificationsManualRetryTitle.
  ///
  /// In en, this message translates to:
  /// **'Manual retry errors'**
  String get notificationsManualRetryTitle;

  /// No description provided for @notificationsManualRetrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Poor network or unavailable, please try again'**
  String get notificationsManualRetrySubtitle;

  /// No description provided for @notificationsRetryCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Retry completed'**
  String get notificationsRetryCompletedTitle;

  /// No description provided for @notificationsRetryCompletedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Queued operation completed'**
  String get notificationsRetryCompletedSubtitle;

  /// No description provided for @notificationsEssential.
  ///
  /// In en, this message translates to:
  /// **'Essential'**
  String get notificationsEssential;

  /// No description provided for @notificationsEssentialSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Important alerts. Turning these off requires confirmation'**
  String get notificationsEssentialSubtitle;

  /// No description provided for @notificationsEssentialDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Essential notifications are strongly recommended, but you can still turn them off.'**
  String get notificationsEssentialDisclaimer;

  /// No description provided for @notificationsSyncBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync blocked'**
  String get notificationsSyncBlockedTitle;

  /// No description provided for @notificationsSyncBlockedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sync can\'t start because of credentials, repo, or conflict'**
  String get notificationsSyncBlockedSubtitle;

  /// No description provided for @notificationsMergeConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Conflict alert'**
  String get notificationsMergeConflictTitle;

  /// No description provided for @notificationsMergeConflictSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap to fix notification when a background pull or push hits a merge conflict'**
  String get notificationsMergeConflictSubtitle;

  /// No description provided for @notificationsBugReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Bug report notification'**
  String get notificationsBugReportTitle;

  /// No description provided for @notificationsBugReportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Alert for unexpected errors with a shortcut to send a bug report'**
  String get notificationsBugReportSubtitle;

  /// No description provided for @notificationsDisableSyncBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off sync blocked alerts?'**
  String get notificationsDisableSyncBlockedTitle;

  /// No description provided for @notificationsDisableSyncBlockedMessage.
  ///
  /// In en, this message translates to:
  /// **'You may miss alerts when sync can\'t start.'**
  String get notificationsDisableSyncBlockedMessage;

  /// No description provided for @notificationsDisableMergeConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off merge conflict alerts?'**
  String get notificationsDisableMergeConflictTitle;

  /// No description provided for @notificationsDisableMergeConflictMessage.
  ///
  /// In en, this message translates to:
  /// **'You may miss the tap to fix alert when a background sync hits a merge conflict.'**
  String get notificationsDisableMergeConflictMessage;

  /// No description provided for @notificationsDisableBugReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off bug report notifications?'**
  String get notificationsDisableBugReportTitle;

  /// No description provided for @notificationsDisableBugReportMessage.
  ///
  /// In en, this message translates to:
  /// **'You may miss alerts for unexpected errors and prompts to send a bug report.'**
  String get notificationsDisableBugReportMessage;

  /// No description provided for @notificationsTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get notificationsTurnOff;

  /// No description provided for @allFilesAccessDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable \"All Files Access\"'**
  String get allFilesAccessDialogTitle;

  /// No description provided for @authorDetailsPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Author Details Required'**
  String get authorDetailsPromptTitle;

  /// No description provided for @authorDetailsPromptMessage.
  ///
  /// In en, this message translates to:
  /// **'Your author name or email are missing. Please update them in the repository settings before syncing.'**
  String get authorDetailsPromptMessage;

  /// No description provided for @authorDetailsShowcasePrompt.
  ///
  /// In en, this message translates to:
  /// **'Fill out your author details'**
  String get authorDetailsShowcasePrompt;

  /// No description provided for @goToSettings.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings'**
  String get goToSettings;

  /// No description provided for @onboardingSyncSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync Settings'**
  String get onboardingSyncSettingsTitle;

  /// No description provided for @onboardingSyncSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how to keep your repos in sync.'**
  String get onboardingSyncSettingsSubtitle;

  /// No description provided for @onboardingAppSyncFeatureOpen.
  ///
  /// In en, this message translates to:
  /// **'Trigger sync on app open'**
  String get onboardingAppSyncFeatureOpen;

  /// No description provided for @onboardingAppSyncFeatureClose.
  ///
  /// In en, this message translates to:
  /// **'Trigger sync on app close'**
  String get onboardingAppSyncFeatureClose;

  /// No description provided for @onboardingAppSyncFeatureSelect.
  ///
  /// In en, this message translates to:
  /// **'Select which apps to monitor'**
  String get onboardingAppSyncFeatureSelect;

  /// No description provided for @onboardingScheduledSyncFeatureFreq.
  ///
  /// In en, this message translates to:
  /// **'Set your preferred sync frequency'**
  String get onboardingScheduledSyncFeatureFreq;

  /// No description provided for @onboardingScheduledSyncFeatureCustom.
  ///
  /// In en, this message translates to:
  /// **'Choose custom intervals on Android'**
  String get onboardingScheduledSyncFeatureCustom;

  /// No description provided for @onboardingScheduledSyncFeatureBg.
  ///
  /// In en, this message translates to:
  /// **'Works in the background'**
  String get onboardingScheduledSyncFeatureBg;

  /// No description provided for @onboardingQuickSyncFeatureTile.
  ///
  /// In en, this message translates to:
  /// **'Sync via Quick Settings tile'**
  String get onboardingQuickSyncFeatureTile;

  /// No description provided for @onboardingQuickSyncFeatureShortcut.
  ///
  /// In en, this message translates to:
  /// **'Sync via app shortcuts'**
  String get onboardingQuickSyncFeatureShortcut;

  /// No description provided for @onboardingQuickSyncFeatureWidget.
  ///
  /// In en, this message translates to:
  /// **'Sync via home screen widget'**
  String get onboardingQuickSyncFeatureWidget;

  /// No description provided for @onboardingOtherSyncFeatureAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android intents'**
  String get onboardingOtherSyncFeatureAndroid;

  /// No description provided for @onboardingOtherSyncFeatureIos.
  ///
  /// In en, this message translates to:
  /// **'iOS intents'**
  String get onboardingOtherSyncFeatureIos;

  /// No description provided for @onboardingOtherSyncDescription.
  ///
  /// In en, this message translates to:
  /// **'Explore additional sync methods for your platform'**
  String get onboardingOtherSyncDescription;

  /// No description provided for @onboardingTapToConfigure.
  ///
  /// In en, this message translates to:
  /// **'Tap to configure'**
  String get onboardingTapToConfigure;

  /// No description provided for @showcaseGlobalSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Global Settings'**
  String get showcaseGlobalSettingsTitle;

  /// No description provided for @showcaseGlobalSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your app-wide preferences and tools.'**
  String get showcaseGlobalSettingsSubtitle;

  /// No description provided for @showcaseGlobalSettingsFeatureTheme.
  ///
  /// In en, this message translates to:
  /// **'Adjust theme, language, and display options'**
  String get showcaseGlobalSettingsFeatureTheme;

  /// No description provided for @showcaseGlobalSettingsFeatureBackup.
  ///
  /// In en, this message translates to:
  /// **'Back up or restore your configuration'**
  String get showcaseGlobalSettingsFeatureBackup;

  /// No description provided for @showcaseGlobalSettingsFeatureSetup.
  ///
  /// In en, this message translates to:
  /// **'Restart the guided setup or UI tour'**
  String get showcaseGlobalSettingsFeatureSetup;

  /// No description provided for @showcaseSyncProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync Status'**
  String get showcaseSyncProgressTitle;

  /// No description provided for @showcaseSyncProgressSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See what\'s happening at a glance.'**
  String get showcaseSyncProgressSubtitle;

  /// No description provided for @showcaseSyncProgressFeatureWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch active sync operations in real time'**
  String get showcaseSyncProgressFeatureWatch;

  /// No description provided for @showcaseSyncProgressFeatureConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirms when a sync completes successfully'**
  String get showcaseSyncProgressFeatureConfirm;

  /// No description provided for @showcaseSyncProgressFeatureErrors.
  ///
  /// In en, this message translates to:
  /// **'Tap to view errors or open the log viewer'**
  String get showcaseSyncProgressFeatureErrors;

  /// No description provided for @showcaseAddMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Containers'**
  String get showcaseAddMoreTitle;

  /// No description provided for @showcaseAddMoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage multiple repositories in one place.'**
  String get showcaseAddMoreSubtitle;

  /// No description provided for @showcaseAddMoreFeatureSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch between repo containers instantly'**
  String get showcaseAddMoreFeatureSwitch;

  /// No description provided for @showcaseAddMoreFeatureManage.
  ///
  /// In en, this message translates to:
  /// **'Rename or delete containers as needed'**
  String get showcaseAddMoreFeatureManage;

  /// No description provided for @showcaseAddMoreFeaturePremium.
  ///
  /// In en, this message translates to:
  /// **'Add more containers with Premium'**
  String get showcaseAddMoreFeaturePremium;

  /// No description provided for @showcaseControlTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync Controls'**
  String get showcaseControlTitle;

  /// No description provided for @showcaseControlSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your hands-on sync and commit tools.'**
  String get showcaseControlSubtitle;

  /// No description provided for @showcaseControlFeatureSync.
  ///
  /// In en, this message translates to:
  /// **'Trigger a manual sync with one tap'**
  String get showcaseControlFeatureSync;

  /// No description provided for @showcaseControlFeatureHistory.
  ///
  /// In en, this message translates to:
  /// **'View your recent commit history'**
  String get showcaseControlFeatureHistory;

  /// No description provided for @showcaseControlFeatureConflicts.
  ///
  /// In en, this message translates to:
  /// **'Resolve merge conflicts when they arise'**
  String get showcaseControlFeatureConflicts;

  /// No description provided for @showcaseControlFeatureMore.
  ///
  /// In en, this message translates to:
  /// **'Access force push, force pull, and more'**
  String get showcaseControlFeatureMore;

  /// No description provided for @showcaseSetupGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Setup & Guide'**
  String get showcaseSetupGuideTitle;

  /// No description provided for @showcaseSetupGuideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Revisit the walkthrough anytime.'**
  String get showcaseSetupGuideSubtitle;

  /// No description provided for @showcaseSetupGuideFeatureSetup.
  ///
  /// In en, this message translates to:
  /// **'Re-run the guided setup from scratch'**
  String get showcaseSetupGuideFeatureSetup;

  /// No description provided for @showcaseSetupGuideFeatureTour.
  ///
  /// In en, this message translates to:
  /// **'Take a quick tour of the UI highlights'**
  String get showcaseSetupGuideFeatureTour;

  /// No description provided for @showcaseRepoTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Repository'**
  String get showcaseRepoTitle;

  /// No description provided for @showcaseRepoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your command center for managing this repository.'**
  String get showcaseRepoSubtitle;

  /// No description provided for @showcaseRepoFeatureAuth.
  ///
  /// In en, this message translates to:
  /// **'Authenticate with your git provider'**
  String get showcaseRepoFeatureAuth;

  /// No description provided for @showcaseRepoFeatureDir.
  ///
  /// In en, this message translates to:
  /// **'Switch or select your local directory'**
  String get showcaseRepoFeatureDir;

  /// No description provided for @showcaseRepoFeatureBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse and edit files directly'**
  String get showcaseRepoFeatureBrowse;

  /// No description provided for @showcaseRepoFeatureRemote.
  ///
  /// In en, this message translates to:
  /// **'View or change the remote URL'**
  String get showcaseRepoFeatureRemote;

  /// No description provided for @onboardingClientMode.
  ///
  /// In en, this message translates to:
  /// **'Client Mode'**
  String get onboardingClientMode;

  /// No description provided for @onboardingClientModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Everything you would expect from a git client'**
  String get onboardingClientModeDescription;

  /// No description provided for @onboardingClientFeatureBranch.
  ///
  /// In en, this message translates to:
  /// **'Branch management'**
  String get onboardingClientFeatureBranch;

  /// No description provided for @onboardingClientFeatureCommit.
  ///
  /// In en, this message translates to:
  /// **'Manual commit & push'**
  String get onboardingClientFeatureCommit;

  /// No description provided for @onboardingClientFeatureDiff.
  ///
  /// In en, this message translates to:
  /// **'Diff viewer'**
  String get onboardingClientFeatureDiff;

  /// No description provided for @onboardingSyncMode.
  ///
  /// In en, this message translates to:
  /// **'Sync Mode'**
  String get onboardingSyncMode;

  /// No description provided for @onboardingSyncModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Automated file syncing in the background'**
  String get onboardingSyncModeDescription;

  /// No description provided for @onboardingSyncFeatureAutoCommit.
  ///
  /// In en, this message translates to:
  /// **'Auto commit & push'**
  String get onboardingSyncFeatureAutoCommit;

  /// No description provided for @onboardingSyncFeatureBackground.
  ///
  /// In en, this message translates to:
  /// **'Background operation'**
  String get onboardingSyncFeatureBackground;

  /// No description provided for @onboardingSyncFeatureConflict.
  ///
  /// In en, this message translates to:
  /// **'Easy conflict resolution'**
  String get onboardingSyncFeatureConflict;

  /// No description provided for @onboardingFileExplorer.
  ///
  /// In en, this message translates to:
  /// **'File Explorer'**
  String get onboardingFileExplorer;

  /// No description provided for @onboardingBrowseFeatureHidden.
  ///
  /// In en, this message translates to:
  /// **'View hidden files'**
  String get onboardingBrowseFeatureHidden;

  /// No description provided for @onboardingBrowseFeatureLog.
  ///
  /// In en, this message translates to:
  /// **'View git log'**
  String get onboardingBrowseFeatureLog;

  /// No description provided for @onboardingBrowseFeatureIgnore.
  ///
  /// In en, this message translates to:
  /// **'Untrack and ignore files'**
  String get onboardingBrowseFeatureIgnore;

  /// No description provided for @onboardingCodeEditor.
  ///
  /// In en, this message translates to:
  /// **'Code Editor'**
  String get onboardingCodeEditor;

  /// No description provided for @onboardingEditFeatureSyntax.
  ///
  /// In en, this message translates to:
  /// **'Syntax highlighting'**
  String get onboardingEditFeatureSyntax;

  /// No description provided for @onboardingEditFeatureAutosave.
  ///
  /// In en, this message translates to:
  /// **'Auto-saving'**
  String get onboardingEditFeatureAutosave;

  /// No description provided for @onboardingEditFeatureExperimental.
  ///
  /// In en, this message translates to:
  /// **'Experimental feature'**
  String get onboardingEditFeatureExperimental;

  /// No description provided for @onboardingNotificationDescription.
  ///
  /// In en, this message translates to:
  /// **'Notifications keep you informed about:'**
  String get onboardingNotificationDescription;

  /// No description provided for @onboardingNotificationFeatureSync.
  ///
  /// In en, this message translates to:
  /// **'Sync status updates'**
  String get onboardingNotificationFeatureSync;

  /// No description provided for @onboardingNotificationFeatureConflict.
  ///
  /// In en, this message translates to:
  /// **'Merge conflict alerts'**
  String get onboardingNotificationFeatureConflict;

  /// No description provided for @onboardingNotificationFeatureBug.
  ///
  /// In en, this message translates to:
  /// **'Bug report notifications'**
  String get onboardingNotificationFeatureBug;

  /// No description provided for @onboardingNotificationDefault.
  ///
  /// In en, this message translates to:
  /// **'All notifications are off by default.'**
  String get onboardingNotificationDefault;

  /// No description provided for @onboardingFileAccessDescription.
  ///
  /// In en, this message translates to:
  /// **'File access is required for:'**
  String get onboardingFileAccessDescription;

  /// No description provided for @onboardingFileAccessFeatureSync.
  ///
  /// In en, this message translates to:
  /// **'Syncing your repository'**
  String get onboardingFileAccessFeatureSync;

  /// No description provided for @onboardingFileAccessFeatureReadWrite.
  ///
  /// In en, this message translates to:
  /// **'Reading and writing files'**
  String get onboardingFileAccessFeatureReadWrite;

  /// No description provided for @onboardingFileAccessFeatureDirectory.
  ///
  /// In en, this message translates to:
  /// **'Accessing your selected directory'**
  String get onboardingFileAccessFeatureDirectory;

  /// No description provided for @onboardingPremiumFeatures.
  ///
  /// In en, this message translates to:
  /// **'Premium Features'**
  String get onboardingPremiumFeatures;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Effortless File Syncing'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeDescWorks.
  ///
  /// In en, this message translates to:
  /// **'Works\n'**
  String get onboardingWelcomeDescWorks;

  /// No description provided for @onboardingWelcomeDescBackground.
  ///
  /// In en, this message translates to:
  /// **'in the background,\n'**
  String get onboardingWelcomeDescBackground;

  /// No description provided for @onboardingWelcomeDescYourWork.
  ///
  /// In en, this message translates to:
  /// **'your work\n'**
  String get onboardingWelcomeDescYourWork;

  /// No description provided for @onboardingWelcomeDescFocus.
  ///
  /// In en, this message translates to:
  /// **'always in focus'**
  String get onboardingWelcomeDescFocus;

  /// No description provided for @onboardingChooseYourFocus.
  ///
  /// In en, this message translates to:
  /// **'Choose your focus'**
  String get onboardingChooseYourFocus;

  /// No description provided for @onboardingChangeLaterInSettings.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in settings'**
  String get onboardingChangeLaterInSettings;

  /// No description provided for @onboardingBrowseEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse & Edit'**
  String get onboardingBrowseEditTitle;

  /// No description provided for @onboardingBrowseEditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Built-in tools for your files'**
  String get onboardingBrowseEditSubtitle;

  /// No description provided for @onboardingAlmostThereTitle.
  ///
  /// In en, this message translates to:
  /// **'Almost there!'**
  String get onboardingAlmostThereTitle;

  /// No description provided for @onboardingAlmostThereSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Here\'s what\'s next:'**
  String get onboardingAlmostThereSubtitle;

  /// No description provided for @onboardingStepAuthenticate.
  ///
  /// In en, this message translates to:
  /// **'Authenticate with your Git provider'**
  String get onboardingStepAuthenticate;

  /// No description provided for @onboardingStepClone.
  ///
  /// In en, this message translates to:
  /// **'Clone a repository to your device'**
  String get onboardingStepClone;

  /// No description provided for @onboardingStepSyncSettings.
  ///
  /// In en, this message translates to:
  /// **'Configure your sync settings'**
  String get onboardingStepSyncSettings;

  /// No description provided for @onboardingStepWiki.
  ///
  /// In en, this message translates to:
  /// **'Check the wiki if you need help'**
  String get onboardingStepWiki;

  /// No description provided for @onboardingStepAllSet.
  ///
  /// In en, this message translates to:
  /// **'Then you\'ll be all set!'**
  String get onboardingStepAllSet;

  /// No description provided for @onboardingAuthTitle.
  ///
  /// In en, this message translates to:
  /// **'Authenticate'**
  String get onboardingAuthTitle;

  /// No description provided for @onboardingAuthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Authenticate with your preferred git provider'**
  String get onboardingAuthSubtitle;

  /// No description provided for @onboardingLaunchWiki.
  ///
  /// In en, this message translates to:
  /// **'Launch the wiki'**
  String get onboardingLaunchWiki;

  /// No description provided for @onboardingHowYouFoundUsTitle.
  ///
  /// In en, this message translates to:
  /// **'How did you discover GitSync?'**
  String get onboardingHowYouFoundUsTitle;

  /// No description provided for @onboardingHowYouFoundUsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Help us understand where our users come from (select all that apply)'**
  String get onboardingHowYouFoundUsSubtitle;

  /// No description provided for @sourceReddit.
  ///
  /// In en, this message translates to:
  /// **'Reddit'**
  String get sourceReddit;

  /// No description provided for @sourceYoutube.
  ///
  /// In en, this message translates to:
  /// **'YouTube'**
  String get sourceYoutube;

  /// No description provided for @sourceDiscord.
  ///
  /// In en, this message translates to:
  /// **'Discord'**
  String get sourceDiscord;

  /// No description provided for @sourceMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get sourceMedium;

  /// No description provided for @sourceGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google Search'**
  String get sourceGoogle;

  /// No description provided for @sourceGithubFdroid.
  ///
  /// In en, this message translates to:
  /// **'GitHub / F-Droid'**
  String get sourceGithubFdroid;

  /// No description provided for @sourceStore.
  ///
  /// In en, this message translates to:
  /// **'Play Store / App Store'**
  String get sourceStore;

  /// No description provided for @sourceWordOfMouth.
  ///
  /// In en, this message translates to:
  /// **'Word of mouth'**
  String get sourceWordOfMouth;

  /// No description provided for @sourceAdvertisements.
  ///
  /// In en, this message translates to:
  /// **'Advertisements'**
  String get sourceAdvertisements;

  /// No description provided for @sourceObsidian.
  ///
  /// In en, this message translates to:
  /// **'Obsidian Git Plugin'**
  String get sourceObsidian;

  /// No description provided for @sourceAiSearch.
  ///
  /// In en, this message translates to:
  /// **'AI Search (ChatGPT, Claude, Grok)'**
  String get sourceAiSearch;

  /// No description provided for @sourceOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get sourceOther;

  /// No description provided for @sourceOtherHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us where'**
  String get sourceOtherHint;

  /// No description provided for @currentBranch.
  ///
  /// In en, this message translates to:
  /// **'Current Branch'**
  String get currentBranch;

  /// No description provided for @detachedHead.
  ///
  /// In en, this message translates to:
  /// **'Detached Head'**
  String get detachedHead;

  /// No description provided for @unbornBranch.
  ///
  /// In en, this message translates to:
  /// **'Unborn Branch'**
  String get unbornBranch;

  /// No description provided for @commitsNotFound.
  ///
  /// In en, this message translates to:
  /// **'No commits found…'**
  String get commitsNotFound;

  /// No description provided for @filesNotFound.
  ///
  /// In en, this message translates to:
  /// **'No files found…'**
  String get filesNotFound;

  /// No description provided for @repoNotFound.
  ///
  /// In en, this message translates to:
  /// **'No repo found…'**
  String get repoNotFound;

  /// No description provided for @committed.
  ///
  /// In en, this message translates to:
  /// **'committed'**
  String get committed;

  /// No description provided for @additions.
  ///
  /// In en, this message translates to:
  /// **'%s ++'**
  String get additions;

  /// No description provided for @deletions.
  ///
  /// In en, this message translates to:
  /// **'%s --'**
  String get deletions;

  /// No description provided for @remoteUrl.
  ///
  /// In en, this message translates to:
  /// **'Remote URL'**
  String get remoteUrl;

  /// No description provided for @setRemoteUrl.
  ///
  /// In en, this message translates to:
  /// **'Set Remote URL'**
  String get setRemoteUrl;

  /// No description provided for @launchInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Launch in Browser'**
  String get launchInBrowser;

  /// No description provided for @auth.
  ///
  /// In en, this message translates to:
  /// **'AUTH'**
  String get auth;

  /// No description provided for @syncSettings.
  ///
  /// In en, this message translates to:
  /// **'Sync Settings'**
  String get syncSettings;

  /// No description provided for @enableApplicationObserver.
  ///
  /// In en, this message translates to:
  /// **'App Sync Settings'**
  String get enableApplicationObserver;

  /// No description provided for @appSyncDescription.
  ///
  /// In en, this message translates to:
  /// **'Automatically syncs when your selected app is opened or closed'**
  String get appSyncDescription;

  /// No description provided for @appSyncIosDescription.
  ///
  /// In en, this message translates to:
  /// **'Automatically syncs when GitSync is opened or closed'**
  String get appSyncIosDescription;

  /// No description provided for @iosAppSyncDocsLinkText.
  ///
  /// In en, this message translates to:
  /// **'Sync when other apps are opened/closed'**
  String get iosAppSyncDocsLinkText;

  /// No description provided for @accessibilityServiceDisclosureTitle.
  ///
  /// In en, this message translates to:
  /// **'Accessibility Service Disclosure'**
  String get accessibilityServiceDisclosureTitle;

  /// No description provided for @accessibilityServiceDisclosureMessage.
  ///
  /// In en, this message translates to:
  /// **'To enhance your experience,\nGitSync uses Android\'s Accessibility Service to detect when apps are opened or closed.\n\nThis helps us provide tailored features without storing or sharing any data.\n\nPlease enable GitSync on the next screen'**
  String get accessibilityServiceDisclosureMessage;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Search…'**
  String get searchEllipsis;

  /// No description provided for @applicationNotSet.
  ///
  /// In en, this message translates to:
  /// **'Select App(s)'**
  String get applicationNotSet;

  /// No description provided for @selectApplication.
  ///
  /// In en, this message translates to:
  /// **'Select application(s)'**
  String get selectApplication;

  /// No description provided for @multipleApplicationSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected (%s)'**
  String get multipleApplicationSelected;

  /// No description provided for @saveApplication.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveApplication;

  /// No description provided for @syncOnAppClosed.
  ///
  /// In en, this message translates to:
  /// **'Sync on app(s) closed'**
  String get syncOnAppClosed;

  /// No description provided for @syncOnAppOpened.
  ///
  /// In en, this message translates to:
  /// **'Sync on app(s) opened'**
  String get syncOnAppOpened;

  /// No description provided for @iosSyncOnAppClosed.
  ///
  /// In en, this message translates to:
  /// **'Sync on GitSync closed'**
  String get iosSyncOnAppClosed;

  /// No description provided for @iosSyncOnAppOpened.
  ///
  /// In en, this message translates to:
  /// **'Sync on GitSync opened'**
  String get iosSyncOnAppOpened;

  /// No description provided for @scheduledSyncSettings.
  ///
  /// In en, this message translates to:
  /// **'Scheduled Sync Settings'**
  String get scheduledSyncSettings;

  /// No description provided for @scheduledSyncDescription.
  ///
  /// In en, this message translates to:
  /// **'Automatically syncs periodically in the background'**
  String get scheduledSyncDescription;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @iosDefaultSyncRate.
  ///
  /// In en, this message translates to:
  /// **'when iOS allows'**
  String get iosDefaultSyncRate;

  /// No description provided for @every.
  ///
  /// In en, this message translates to:
  /// **'every'**
  String get every;

  /// No description provided for @scheduledSync.
  ///
  /// In en, this message translates to:
  /// **'Scheduled Sync'**
  String get scheduledSync;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @interval15min.
  ///
  /// In en, this message translates to:
  /// **'15 min'**
  String get interval15min;

  /// No description provided for @interval30min.
  ///
  /// In en, this message translates to:
  /// **'30 min'**
  String get interval30min;

  /// No description provided for @interval1hour.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get interval1hour;

  /// No description provided for @interval6hours.
  ///
  /// In en, this message translates to:
  /// **'6 hours'**
  String get interval6hours;

  /// No description provided for @interval12hours.
  ///
  /// In en, this message translates to:
  /// **'12 hours'**
  String get interval12hours;

  /// No description provided for @interval1day.
  ///
  /// In en, this message translates to:
  /// **'1 day'**
  String get interval1day;

  /// No description provided for @interval1week.
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get interval1week;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'minute(s)'**
  String get minutes;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'hour(s)'**
  String get hours;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'day(s)'**
  String get days;

  /// No description provided for @weeks.
  ///
  /// In en, this message translates to:
  /// **'week(s)'**
  String get weeks;

  /// No description provided for @enhancedScheduledSync.
  ///
  /// In en, this message translates to:
  /// **'Enhanced Scheduled Sync'**
  String get enhancedScheduledSync;

  /// No description provided for @quickSyncSettings.
  ///
  /// In en, this message translates to:
  /// **'Quick Sync Settings'**
  String get quickSyncSettings;

  /// No description provided for @quickSyncDescription.
  ///
  /// In en, this message translates to:
  /// **'Sync using customizable quick tiles, shortcuts, or widgets'**
  String get quickSyncDescription;

  /// No description provided for @otherSyncSettings.
  ///
  /// In en, this message translates to:
  /// **'Other Sync Settings'**
  String get otherSyncSettings;

  /// No description provided for @useForTileSync.
  ///
  /// In en, this message translates to:
  /// **'Use for Sync Tile'**
  String get useForTileSync;

  /// No description provided for @useForTileManualSync.
  ///
  /// In en, this message translates to:
  /// **'Use for Manual Sync Tile'**
  String get useForTileManualSync;

  /// No description provided for @useForShortcutSync.
  ///
  /// In en, this message translates to:
  /// **'Use for Sync Shortcut'**
  String get useForShortcutSync;

  /// No description provided for @useForShortcutManualSync.
  ///
  /// In en, this message translates to:
  /// **'Use for Manual Sync Shortcut'**
  String get useForShortcutManualSync;

  /// No description provided for @useForWidgetSync.
  ///
  /// In en, this message translates to:
  /// **'Use for Sync Widget'**
  String get useForWidgetSync;

  /// No description provided for @useForWidgetManualSync.
  ///
  /// In en, this message translates to:
  /// **'Use for Manual Sync Widget'**
  String get useForWidgetManualSync;

  /// No description provided for @syncSection.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncSection;

  /// No description provided for @appSync.
  ///
  /// In en, this message translates to:
  /// **'App sync'**
  String get appSync;

  /// No description provided for @appSyncSummaryOpen.
  ///
  /// In en, this message translates to:
  /// **'On app open'**
  String get appSyncSummaryOpen;

  /// No description provided for @appSyncSummaryClose.
  ///
  /// In en, this message translates to:
  /// **'On app close'**
  String get appSyncSummaryClose;

  /// No description provided for @appSyncSummaryOpenClose.
  ///
  /// In en, this message translates to:
  /// **'On app open and close'**
  String get appSyncSummaryOpenClose;

  /// No description provided for @appSyncDebounceSection.
  ///
  /// In en, this message translates to:
  /// **'Debounce'**
  String get appSyncDebounceSection;

  /// No description provided for @appSyncDebounceLabel.
  ///
  /// In en, this message translates to:
  /// **'At most one sync per'**
  String get appSyncDebounceLabel;

  /// No description provided for @appSyncDebounceDescriptionOff.
  ///
  /// In en, this message translates to:
  /// **'Syncs every time an app opens or closes.'**
  String get appSyncDebounceDescriptionOff;

  /// No description provided for @appSyncDebounceDescription.
  ///
  /// In en, this message translates to:
  /// **'Switching apps quickly won\'t trigger repeated syncs. GitSync syncs at most once every %s.'**
  String get appSyncDebounceDescription;

  /// No description provided for @setupFinishTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish setup'**
  String get setupFinishTitle;

  /// No description provided for @setupRequiredCount.
  ///
  /// In en, this message translates to:
  /// **'%s required'**
  String get setupRequiredCount;

  /// No description provided for @setupOptionalCount.
  ///
  /// In en, this message translates to:
  /// **'%s optional'**
  String get setupOptionalCount;

  /// No description provided for @setupHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get setupHide;

  /// No description provided for @setupSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get setupSignIn;

  /// No description provided for @setupAutoSync.
  ///
  /// In en, this message translates to:
  /// **'Auto sync'**
  String get setupAutoSync;

  /// No description provided for @setupRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get setupRequired;

  /// No description provided for @setupOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get setupOptional;

  /// No description provided for @setupNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get setupNotNow;

  /// No description provided for @setupUsingOffline.
  ///
  /// In en, this message translates to:
  /// **'Using offline'**
  String get setupUsingOffline;

  /// No description provided for @setupManualSyncOnly.
  ///
  /// In en, this message translates to:
  /// **'Manual sync only'**
  String get setupManualSyncOnly;

  /// No description provided for @setupSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get setupSetUp;

  /// No description provided for @setupNotSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Not signed in'**
  String get setupNotSignedIn;

  /// No description provided for @setupAuthCaption.
  ///
  /// In en, this message translates to:
  /// **'Needed to clone private repos, push to a remote, and use issues and PRs.'**
  String get setupAuthCaption;

  /// No description provided for @setupLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'None · local only'**
  String get setupLocalOnly;

  /// No description provided for @setupAddRemote.
  ///
  /// In en, this message translates to:
  /// **'Add remote'**
  String get setupAddRemote;

  /// No description provided for @setupRepoCaptionSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Clone from your account or a URL, or pick any folder. GitSync can create a repo there.'**
  String get setupRepoCaptionSignedIn;

  /// No description provided for @setupRepoCaptionOffline.
  ///
  /// In en, this message translates to:
  /// **'Clone a public repo by URL, or pick any folder. GitSync can create a repo there.'**
  String get setupRepoCaptionOffline;

  /// No description provided for @setupLocalRepo.
  ///
  /// In en, this message translates to:
  /// **'Local repo'**
  String get setupLocalRepo;

  /// No description provided for @setupAppSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sync when apps open or close'**
  String get setupAppSyncSubtitle;

  /// No description provided for @setupScheduledSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sync in the background on a timer'**
  String get setupScheduledSyncSubtitle;

  /// No description provided for @setupSyncCaption.
  ///
  /// In en, this message translates to:
  /// **'Without auto sync you can still sync any time with the Sync button or Quick Sync.'**
  String get setupSyncCaption;

  /// No description provided for @permissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Permission required'**
  String get permissionRequired;

  /// No description provided for @accessibilityService.
  ///
  /// In en, this message translates to:
  /// **'Accessibility service'**
  String get accessibilityService;

  /// No description provided for @accessibilityServiceRequired.
  ///
  /// In en, this message translates to:
  /// **'Accessibility service required'**
  String get accessibilityServiceRequired;

  /// No description provided for @accessibilityServiceDescription.
  ///
  /// In en, this message translates to:
  /// **'GitSync uses Android\'s Accessibility Service to detect when your selected apps are opened or closed.'**
  String get accessibilityServiceDescription;

  /// No description provided for @enableAccessibilityService.
  ///
  /// In en, this message translates to:
  /// **'Enable accessibility service'**
  String get enableAccessibilityService;

  /// No description provided for @appsLabel.
  ///
  /// In en, this message translates to:
  /// **'Apps'**
  String get appsLabel;

  /// No description provided for @noApplicationsFound.
  ///
  /// In en, this message translates to:
  /// **'No applications found'**
  String get noApplicationsFound;

  /// No description provided for @quickSync.
  ///
  /// In en, this message translates to:
  /// **'Quick sync'**
  String get quickSync;

  /// No description provided for @quickSyncOnCount.
  ///
  /// In en, this message translates to:
  /// **'%s on'**
  String get quickSyncOnCount;

  /// No description provided for @otherSyncSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore additional sync methods for your platform'**
  String get otherSyncSettingsSubtitle;

  /// No description provided for @syncMinute.
  ///
  /// In en, this message translates to:
  /// **'minute'**
  String get syncMinute;

  /// No description provided for @syncMinutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get syncMinutes;

  /// No description provided for @syncHour.
  ///
  /// In en, this message translates to:
  /// **'hour'**
  String get syncHour;

  /// No description provided for @syncHours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get syncHours;

  /// No description provided for @syncDay.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get syncDay;

  /// No description provided for @syncDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get syncDays;

  /// No description provided for @syncWeek.
  ///
  /// In en, this message translates to:
  /// **'week'**
  String get syncWeek;

  /// No description provided for @syncWeeks.
  ///
  /// In en, this message translates to:
  /// **'weeks'**
  String get syncWeeks;

  /// No description provided for @remoteAuthMismatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Auth won\'t work with this remote'**
  String get remoteAuthMismatchTitle;

  /// No description provided for @remoteAuthMismatchUsesSsh.
  ///
  /// In en, this message translates to:
  /// **'This remote uses SSH. Tap to switch'**
  String get remoteAuthMismatchUsesSsh;

  /// No description provided for @remoteAuthMismatchUsesHttps.
  ///
  /// In en, this message translates to:
  /// **'This remote uses HTTPS or OAuth. Tap to switch'**
  String get remoteAuthMismatchUsesHttps;

  /// No description provided for @selectYourGitProviderAndAuthenticate.
  ///
  /// In en, this message translates to:
  /// **'Select your git provider and authenticate'**
  String get selectYourGitProviderAndAuthenticate;

  /// No description provided for @oauthProviders.
  ///
  /// In en, this message translates to:
  /// **'oAuth Providers'**
  String get oauthProviders;

  /// No description provided for @gitProtocols.
  ///
  /// In en, this message translates to:
  /// **'Git Protocols'**
  String get gitProtocols;

  /// No description provided for @oauthNoAffiliation.
  ///
  /// In en, this message translates to:
  /// **'Authentication via third parties;\nno affiliation or endorsement implied.'**
  String get oauthNoAffiliation;

  /// No description provided for @oauth.
  ///
  /// In en, this message translates to:
  /// **'OAuth'**
  String get oauth;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @oauthAllRepos.
  ///
  /// In en, this message translates to:
  /// **'OAuth (All Repos)'**
  String get oauthAllRepos;

  /// No description provided for @oauthScoped.
  ///
  /// In en, this message translates to:
  /// **'OAuth (Scoped)'**
  String get oauthScoped;

  /// No description provided for @ensureTokenScope.
  ///
  /// In en, this message translates to:
  /// **'Ensure your token includes the \"repo\" scope for full functionality.'**
  String get ensureTokenScope;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'user'**
  String get user;

  /// No description provided for @exampleUser.
  ///
  /// In en, this message translates to:
  /// **'JohnSmith12'**
  String get exampleUser;

  /// No description provided for @token.
  ///
  /// In en, this message translates to:
  /// **'token'**
  String get token;

  /// No description provided for @exampleToken.
  ///
  /// In en, this message translates to:
  /// **'ghp_1234abcd5678efgh'**
  String get exampleToken;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'login'**
  String get login;

  /// No description provided for @pubKey.
  ///
  /// In en, this message translates to:
  /// **'pub key'**
  String get pubKey;

  /// No description provided for @privKey.
  ///
  /// In en, this message translates to:
  /// **'priv key'**
  String get privKey;

  /// No description provided for @passphrase.
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get passphrase;

  /// No description provided for @privateKey.
  ///
  /// In en, this message translates to:
  /// **'Private Key'**
  String get privateKey;

  /// No description provided for @sshPubKeyExample.
  ///
  /// In en, this message translates to:
  /// **'ssh-ed25519 AABBCCDDEEFF112233445566'**
  String get sshPubKeyExample;

  /// No description provided for @sshPrivKeyExample.
  ///
  /// In en, this message translates to:
  /// **'-----BEGIN OPENSSH PRIVATE KEY----- AABBCCDDEEFF112233445566'**
  String get sshPrivKeyExample;

  /// No description provided for @generateKeys.
  ///
  /// In en, this message translates to:
  /// **'generate keys'**
  String get generateKeys;

  /// No description provided for @confirmKeySaved.
  ///
  /// In en, this message translates to:
  /// **'confirm pub key saved'**
  String get confirmKeySaved;

  /// No description provided for @confirmPrivKeyCopy.
  ///
  /// In en, this message translates to:
  /// **'Confirm Private Key Copy'**
  String get confirmPrivKeyCopy;

  /// No description provided for @confirmPrivKeyCopyMsg.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to copy your private key to the clipboard? \n\nAnyone with access to this key can control your account. Ensure you paste it only in secure locations and clear your clipboard afterward.'**
  String get confirmPrivKeyCopyMsg;

  /// No description provided for @understood.
  ///
  /// In en, this message translates to:
  /// **'Understood'**
  String get understood;

  /// No description provided for @importPrivateKeyMsg.
  ///
  /// In en, this message translates to:
  /// **'Paste your private key below to use an existing account.'**
  String get importPrivateKeyMsg;

  /// No description provided for @sshAuthKeyTypes.
  ///
  /// In en, this message translates to:
  /// **'Supports OpenSSH Ed25519, ECDSA, and RSA keys. PEM RSA and ECDSA keys also work. Passphrase is optional. DSA and FIDO security keys are not supported.'**
  String get sshAuthKeyTypes;

  /// No description provided for @importKey.
  ///
  /// In en, this message translates to:
  /// **'import'**
  String get importKey;

  /// No description provided for @clone.
  ///
  /// In en, this message translates to:
  /// **'clone'**
  String get clone;

  /// No description provided for @gitRepoUrlHint.
  ///
  /// In en, this message translates to:
  /// **'https://git.abc/xyz.git'**
  String get gitRepoUrlHint;

  /// No description provided for @confirmCloneOverwriteTitle.
  ///
  /// In en, this message translates to:
  /// **'Folder Not Empty'**
  String get confirmCloneOverwriteTitle;

  /// No description provided for @confirmCloneOverwriteMsg.
  ///
  /// In en, this message translates to:
  /// **'The folder you selected already contains files. Cloning into it will overwrite its contents.'**
  String get confirmCloneOverwriteMsg;

  /// No description provided for @confirmCloneOverwriteWarning.
  ///
  /// In en, this message translates to:
  /// **'This action is irreversible.'**
  String get confirmCloneOverwriteWarning;

  /// No description provided for @confirmCloneOverwriteAction.
  ///
  /// In en, this message translates to:
  /// **'Overwrite'**
  String get confirmCloneOverwriteAction;

  /// No description provided for @repoSearchLimits.
  ///
  /// In en, this message translates to:
  /// **'Repository Search Limits'**
  String get repoSearchLimits;

  /// No description provided for @repoSearchLimitsDescription.
  ///
  /// In en, this message translates to:
  /// **'Repository search only examines the first 100 repositories returned by the API, so it may sometimes omit the repository you expect. \n\nIf the repository you want does not appear in search results, please clone it directly using its HTTPS or SSH URL.'**
  String get repoSearchLimitsDescription;

  /// No description provided for @bareClone.
  ///
  /// In en, this message translates to:
  /// **'Bare Clone'**
  String get bareClone;

  /// No description provided for @addRepositorySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Add repository'**
  String get addRepositorySheetTitle;

  /// No description provided for @setUpRepositorySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up repository'**
  String get setUpRepositorySheetTitle;

  /// No description provided for @addRepositorySheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adds a new repository to the sidebar, named after the repo. Your other repositories aren\'t changed.'**
  String get addRepositorySheetSubtitle;

  /// No description provided for @changeRepositorySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Change repository'**
  String get changeRepositorySheetTitle;

  /// No description provided for @changeRepositorySheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Points %s at a different repo or folder. Auth and sync settings stay the same, and nothing on disk is deleted.'**
  String get changeRepositorySheetSubtitle;

  /// No description provided for @setUpRepositorySheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clone a repo or pick a folder on this device. You can change it later in repository settings.'**
  String get setUpRepositorySheetSubtitle;

  /// No description provided for @repoSheetNoAuth.
  ///
  /// In en, this message translates to:
  /// **'None · public repos and local folders only'**
  String get repoSheetNoAuth;

  /// No description provided for @repoSheetUrlTab.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get repoSheetUrlTab;

  /// No description provided for @repoSheetLocalTab.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get repoSheetLocalTab;

  /// No description provided for @repoSheetSearchRepos.
  ///
  /// In en, this message translates to:
  /// **'Search your repos…'**
  String get repoSheetSearchRepos;

  /// No description provided for @repoSheetRepositoriesCount.
  ///
  /// In en, this message translates to:
  /// **'%s repositories'**
  String get repoSheetRepositoriesCount;

  /// No description provided for @repoSheetSignInToBrowseTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to browse your repos'**
  String get repoSheetSignInToBrowseTitle;

  /// No description provided for @repoSheetSignInToBrowseBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in with GitHub, GitLab, Gitea or Codeberg to pick from a list, or copy auth from another repository. You can still clone public repos by URL.'**
  String get repoSheetSignInToBrowseBody;

  /// No description provided for @repoSheetUseUrl.
  ///
  /// In en, this message translates to:
  /// **'Use URL'**
  String get repoSheetUseUrl;

  /// No description provided for @repoSheetSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get repoSheetSignIn;

  /// No description provided for @repoSheetUrlEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'HTTPS or SSH. Paste from your git host.'**
  String get repoSheetUrlEmptyHint;

  /// No description provided for @repoSheetUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look like a git URL'**
  String get repoSheetUrlInvalid;

  /// No description provided for @repoSheetUrlKind.
  ///
  /// In en, this message translates to:
  /// **'%s URL'**
  String get repoSheetUrlKind;

  /// No description provided for @repoSheetUrlSshMismatch.
  ///
  /// In en, this message translates to:
  /// **'SSH URL, but this repo is set up for OAuth. Use the HTTPS URL, or switch auth to SSH.'**
  String get repoSheetUrlSshMismatch;

  /// No description provided for @repoSheetContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get repoSheetContinue;

  /// No description provided for @repoSheetLocalSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with a folder on this phone'**
  String get repoSheetLocalSetupTitle;

  /// No description provided for @repoSheetLocalOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Open a folder on this device'**
  String get repoSheetLocalOpenTitle;

  /// No description provided for @repoSheetLocalSetupBodySignedIn.
  ///
  /// In en, this message translates to:
  /// **'Pick your vault or notes folder. We\'ll create a private repo for it and set up sync.'**
  String get repoSheetLocalSetupBodySignedIn;

  /// No description provided for @repoSheetLocalSetupBody.
  ///
  /// In en, this message translates to:
  /// **'Pick your vault or notes folder. GitSync will keep your history here, and you can add a server later.'**
  String get repoSheetLocalSetupBody;

  /// No description provided for @repoSheetLocalOpenBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a folder that\'s already a git repo. If it isn\'t one yet, GitSync can set it up and you can add a remote later.'**
  String get repoSheetLocalOpenBody;

  /// No description provided for @repoSheetChooseFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get repoSheetChooseFolder;

  /// No description provided for @repoSheetLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get repoSheetLocation;

  /// No description provided for @repoSheetLocalFolder.
  ///
  /// In en, this message translates to:
  /// **'Local folder'**
  String get repoSheetLocalFolder;

  /// No description provided for @repoSheetCreateFolder.
  ///
  /// In en, this message translates to:
  /// **'Create \"%s\" folder'**
  String get repoSheetCreateFolder;

  /// No description provided for @repoSheetCreateFolderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clone into a new folder inside the one you picked'**
  String get repoSheetCreateFolderSubtitle;

  /// No description provided for @repoSheetDirectFolderWarning.
  ///
  /// In en, this message translates to:
  /// **'Contents of the selected folder will be replaced by the repository.'**
  String get repoSheetDirectFolderWarning;

  /// No description provided for @repoSheetHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get repoSheetHistory;

  /// No description provided for @repoSheetFullHistory.
  ///
  /// In en, this message translates to:
  /// **'Full history'**
  String get repoSheetFullHistory;

  /// No description provided for @repoSheetRecentOnly.
  ///
  /// In en, this message translates to:
  /// **'Recent only'**
  String get repoSheetRecentOnly;

  /// No description provided for @repoSheetLatestCommitOnly.
  ///
  /// In en, this message translates to:
  /// **'Latest commit only'**
  String get repoSheetLatestCommitOnly;

  /// No description provided for @repoSheetLastCommits.
  ///
  /// In en, this message translates to:
  /// **'Last %s commits'**
  String get repoSheetLastCommits;

  /// No description provided for @repoSheetShallowHelper.
  ///
  /// In en, this message translates to:
  /// **'Faster and smaller. Older commits won\'t be in the history view, but syncing works as normal.'**
  String get repoSheetShallowHelper;

  /// No description provided for @repoSheetFullHistoryHelper.
  ///
  /// In en, this message translates to:
  /// **'Downloads every commit. Needed to browse the full history offline.'**
  String get repoSheetFullHistoryHelper;

  /// No description provided for @repoSheetBareCloneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Git data only, no working files. You won\'t be able to edit files.'**
  String get repoSheetBareCloneSubtitle;

  /// No description provided for @repoSheetBranch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get repoSheetBranch;

  /// No description provided for @repoSheetCheckOut.
  ///
  /// In en, this message translates to:
  /// **'Check out'**
  String get repoSheetCheckOut;

  /// No description provided for @repoSheetGitRepoFound.
  ///
  /// In en, this message translates to:
  /// **'Git repository found'**
  String get repoSheetGitRepoFound;

  /// No description provided for @repoSheetLocalNotGit.
  ///
  /// In en, this message translates to:
  /// **'This folder isn\'t a git repository yet. GitSync will set it up here and create a private repo if you\'re signed in.'**
  String get repoSheetLocalNotGit;

  /// No description provided for @repoSheetUseThisFolder.
  ///
  /// In en, this message translates to:
  /// **'Use this folder'**
  String get repoSheetUseThisFolder;

  /// No description provided for @repoSheetSetUpRepoHere.
  ///
  /// In en, this message translates to:
  /// **'Set up repo here'**
  String get repoSheetSetUpRepoHere;

  /// No description provided for @repoSheetAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add repository'**
  String get repoSheetAddButton;

  /// No description provided for @repoSheetSetUpAndAdd.
  ///
  /// In en, this message translates to:
  /// **'Set up & add'**
  String get repoSheetSetUpAndAdd;

  /// No description provided for @repoSheetNoReposFound.
  ///
  /// In en, this message translates to:
  /// **'No repositories found'**
  String get repoSheetNoReposFound;

  /// No description provided for @repoSheetCloning.
  ///
  /// In en, this message translates to:
  /// **'Cloning…'**
  String get repoSheetCloning;

  /// No description provided for @repoSheetKeepOpen.
  ///
  /// In en, this message translates to:
  /// **'Keep GitSync open until the clone finishes.'**
  String get repoSheetKeepOpen;

  /// No description provided for @repoSheetReplaceRepo.
  ///
  /// In en, this message translates to:
  /// **'%s will switch to this repo.'**
  String get repoSheetReplaceRepo;

  /// No description provided for @repoSheetReplaceRepoRename.
  ///
  /// In en, this message translates to:
  /// **'%s will switch to this repo and show as %s in the sidebar.'**
  String get repoSheetReplaceRepoRename;

  /// No description provided for @repoSheetReplaceFolder.
  ///
  /// In en, this message translates to:
  /// **'%s will switch to this folder.'**
  String get repoSheetReplaceFolder;

  /// No description provided for @repoSheetReplaceFolderRename.
  ///
  /// In en, this message translates to:
  /// **'%s will switch to this folder and show as %s in the sidebar.'**
  String get repoSheetReplaceFolderRename;

  /// No description provided for @cloneStageReceivingObjects.
  ///
  /// In en, this message translates to:
  /// **'Receiving objects'**
  String get cloneStageReceivingObjects;

  /// No description provided for @cloneStageResolvingDeltas.
  ///
  /// In en, this message translates to:
  /// **'Resolving deltas'**
  String get cloneStageResolvingDeltas;

  /// No description provided for @cloneStageCheckingOutFiles.
  ///
  /// In en, this message translates to:
  /// **'Checking out files'**
  String get cloneStageCheckingOutFiles;

  /// No description provided for @repoSheetCloneAndSwitch.
  ///
  /// In en, this message translates to:
  /// **'Clone & switch'**
  String get repoSheetCloneAndSwitch;

  /// No description provided for @repoSheetSwitchToThisFolder.
  ///
  /// In en, this message translates to:
  /// **'Switch to this folder'**
  String get repoSheetSwitchToThisFolder;

  /// No description provided for @repoSheetSetUpAndSwitch.
  ///
  /// In en, this message translates to:
  /// **'Set up & switch'**
  String get repoSheetSetUpAndSwitch;

  /// No description provided for @sidebarRepositoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Repositories'**
  String get sidebarRepositoriesTitle;

  /// No description provided for @sidebarRepositoryCount.
  ///
  /// In en, this message translates to:
  /// **'%s repositories'**
  String get sidebarRepositoryCount;

  /// No description provided for @sidebarSingleRepositoryCount.
  ///
  /// In en, this message translates to:
  /// **'1 of 1 repository'**
  String get sidebarSingleRepositoryCount;

  /// No description provided for @sidebarPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get sidebarPremium;

  /// No description provided for @sidebarFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get sidebarFree;

  /// No description provided for @sidebarCloneOrOpenFolder.
  ///
  /// In en, this message translates to:
  /// **'Clone or open a folder'**
  String get sidebarCloneOrOpenFolder;

  /// No description provided for @sidebarUnlockMultipleRepos.
  ///
  /// In en, this message translates to:
  /// **'Unlock multiple repositories with Premium'**
  String get sidebarUnlockMultipleRepos;

  /// No description provided for @sidebarGetPremium.
  ///
  /// In en, this message translates to:
  /// **'Get Premium'**
  String get sidebarGetPremium;

  /// No description provided for @sidebarPremiumFeatures.
  ///
  /// In en, this message translates to:
  /// **'Multiple repos · Filters · LFS'**
  String get sidebarPremiumFeatures;

  /// No description provided for @sidebarAppSettings.
  ///
  /// In en, this message translates to:
  /// **'App settings'**
  String get sidebarAppSettings;

  /// No description provided for @sidebarHelpDocs.
  ///
  /// In en, this message translates to:
  /// **'Help & docs'**
  String get sidebarHelpDocs;

  /// No description provided for @sidebarToPull.
  ///
  /// In en, this message translates to:
  /// **'To pull'**
  String get sidebarToPull;

  /// No description provided for @sidebarToPullCount.
  ///
  /// In en, this message translates to:
  /// **'%s to pull'**
  String get sidebarToPullCount;

  /// No description provided for @sidebarToPush.
  ///
  /// In en, this message translates to:
  /// **'To push'**
  String get sidebarToPush;

  /// No description provided for @sidebarToPushCount.
  ///
  /// In en, this message translates to:
  /// **'%s to push'**
  String get sidebarToPushCount;

  /// No description provided for @sidebarUncommitted.
  ///
  /// In en, this message translates to:
  /// **'Uncommitted'**
  String get sidebarUncommitted;

  /// No description provided for @repoNotSynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced'**
  String get repoNotSynced;

  /// No description provided for @newRepository.
  ///
  /// In en, this message translates to:
  /// **'New repository'**
  String get newRepository;

  /// No description provided for @choosingWhatToAdd.
  ///
  /// In en, this message translates to:
  /// **'Choosing what to add'**
  String get choosingWhatToAdd;

  /// No description provided for @dangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger Zone'**
  String get dangerZone;

  /// No description provided for @removeFromGitSync.
  ///
  /// In en, this message translates to:
  /// **'Remove from GitSync'**
  String get removeFromGitSync;

  /// No description provided for @removeFromGitSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keeps files on disk unless you choose otherwise'**
  String get removeFromGitSyncSubtitle;

  /// No description provided for @repositorySettings.
  ///
  /// In en, this message translates to:
  /// **'Repository Settings'**
  String get repositorySettings;

  /// No description provided for @repositoryCard.
  ///
  /// In en, this message translates to:
  /// **'Repository'**
  String get repositoryCard;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @importCommitKey.
  ///
  /// In en, this message translates to:
  /// **'Import Key'**
  String get importCommitKey;

  /// No description provided for @commitKeyImported.
  ///
  /// In en, this message translates to:
  /// **'Key Imported'**
  String get commitKeyImported;

  /// No description provided for @useSshKey.
  ///
  /// In en, this message translates to:
  /// **'Use AUTH Key for Commit Signing'**
  String get useSshKey;

  /// No description provided for @syncMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Sync Message'**
  String get syncMessageLabel;

  /// No description provided for @defaultSyncMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Default Sync Message'**
  String get defaultSyncMessageLabel;

  /// No description provided for @syncMessageTimeFormatLabel.
  ///
  /// In en, this message translates to:
  /// **'Sync Message Time Format'**
  String get syncMessageTimeFormatLabel;

  /// No description provided for @defaultSyncMessageTimeFormatLabel.
  ///
  /// In en, this message translates to:
  /// **'Default Sync Message Time Format'**
  String get defaultSyncMessageTimeFormatLabel;

  /// No description provided for @remoteLabel.
  ///
  /// In en, this message translates to:
  /// **'default remote'**
  String get remoteLabel;

  /// No description provided for @defaultRemote.
  ///
  /// In en, this message translates to:
  /// **'origin'**
  String get defaultRemote;

  /// No description provided for @authorNameLabel.
  ///
  /// In en, this message translates to:
  /// **'author name'**
  String get authorNameLabel;

  /// No description provided for @defaultAuthorNameLabel.
  ///
  /// In en, this message translates to:
  /// **'default author name'**
  String get defaultAuthorNameLabel;

  /// No description provided for @authorName.
  ///
  /// In en, this message translates to:
  /// **'JohnSmith12'**
  String get authorName;

  /// No description provided for @authorEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'author email'**
  String get authorEmailLabel;

  /// No description provided for @defaultAuthorEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'default author email'**
  String get defaultAuthorEmailLabel;

  /// No description provided for @authorEmail.
  ///
  /// In en, this message translates to:
  /// **'john12@smith.com'**
  String get authorEmail;

  /// No description provided for @postFooterLabel.
  ///
  /// In en, this message translates to:
  /// **'post footer'**
  String get postFooterLabel;

  /// No description provided for @postFooterDialogInfo.
  ///
  /// In en, this message translates to:
  /// **'This text is automatically appended to the end of issues, comments, and pull requests you create. You can change or remove it in your repository settings.\n\nThe default for new repositories can be set in Global Settings under Repository Defaults.'**
  String get postFooterDialogInfo;

  /// No description provided for @gitIgnore.
  ///
  /// In en, this message translates to:
  /// **'.gitignore'**
  String get gitIgnore;

  /// No description provided for @gitIgnoreHint.
  ///
  /// In en, this message translates to:
  /// **'.trash/\n./…'**
  String get gitIgnoreHint;

  /// No description provided for @gitInfoExclude.
  ///
  /// In en, this message translates to:
  /// **'.git/info/exclude'**
  String get gitInfoExclude;

  /// No description provided for @gitInfoExcludeHint.
  ///
  /// In en, this message translates to:
  /// **'.trash/\n./…'**
  String get gitInfoExcludeHint;

  /// No description provided for @disableSsl.
  ///
  /// In en, this message translates to:
  /// **'Disable SSL'**
  String get disableSsl;

  /// No description provided for @disableSslDescription.
  ///
  /// In en, this message translates to:
  /// **'Disable secure connection for HTTP repositories'**
  String get disableSslDescription;

  /// No description provided for @disableSslPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Disable SSL?'**
  String get disableSslPromptTitle;

  /// No description provided for @disableSslPromptMsg.
  ///
  /// In en, this message translates to:
  /// **'The address you cloned starts with \"http\" (not secure). Disabling SSL will match the URL but reduce security.'**
  String get disableSslPromptMsg;

  /// No description provided for @proceedAnyway.
  ///
  /// In en, this message translates to:
  /// **'Proceed anyway?'**
  String get proceedAnyway;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More Options'**
  String get moreOptions;

  /// No description provided for @untrackAll.
  ///
  /// In en, this message translates to:
  /// **'Untrack All'**
  String get untrackAll;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark\nMode'**
  String get darkMode;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light\nMode'**
  String get lightMode;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @signIns.
  ///
  /// In en, this message translates to:
  /// **'Sign-ins'**
  String get signIns;

  /// No description provided for @signInsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Saved sign-ins your repositories share'**
  String get signInsSubtitle;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageDescription.
  ///
  /// In en, this message translates to:
  /// **'Change the app display language'**
  String get languageDescription;

  /// No description provided for @languageSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the app display language'**
  String get languageSheetSubtitle;

  /// No description provided for @browseEditDir.
  ///
  /// In en, this message translates to:
  /// **'Browse & Edit Directory'**
  String get browseEditDir;

  /// No description provided for @browseEditDirDescription.
  ///
  /// In en, this message translates to:
  /// **'Open and edit files in a local directory'**
  String get browseEditDirDescription;

  /// No description provided for @enableLineWrap.
  ///
  /// In en, this message translates to:
  /// **'Enable Line Wrap in Editors'**
  String get enableLineWrap;

  /// No description provided for @enableLineWrapDescription.
  ///
  /// In en, this message translates to:
  /// **'Wrap long lines in editors instead of scrolling sideways'**
  String get enableLineWrapDescription;

  /// No description provided for @enableAiFeaturesDescription.
  ///
  /// In en, this message translates to:
  /// **'Show the AI chat tab and AI actions'**
  String get enableAiFeaturesDescription;

  /// No description provided for @excludeFromRecentsDescription.
  ///
  /// In en, this message translates to:
  /// **'Hide GitSync previews from the recent apps list'**
  String get excludeFromRecentsDescription;

  /// No description provided for @disableMmap.
  ///
  /// In en, this message translates to:
  /// **'Disable Memory Mapped Files'**
  String get disableMmap;

  /// No description provided for @disableMmapDescription.
  ///
  /// In en, this message translates to:
  /// **'Work around clone/sync failures on shared storage. Uses more memory and may be slower.'**
  String get disableMmapDescription;

  /// No description provided for @excludeFromRecents.
  ///
  /// In en, this message translates to:
  /// **'Exclude From Recents'**
  String get excludeFromRecents;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted Configuration Recovery'**
  String get backupRestoreTitle;

  /// No description provided for @encryptedBackup.
  ///
  /// In en, this message translates to:
  /// **'Encrypted Backup'**
  String get encryptedBackup;

  /// No description provided for @encryptedRestore.
  ///
  /// In en, this message translates to:
  /// **'Encrypted Restore'**
  String get encryptedRestore;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @selectBackupLocation.
  ///
  /// In en, this message translates to:
  /// **'Select location to save backup'**
  String get selectBackupLocation;

  /// No description provided for @backupFileTemplate.
  ///
  /// In en, this message translates to:
  /// **'backup_%s.gsbak'**
  String get backupFileTemplate;

  /// No description provided for @invalidPassword.
  ///
  /// In en, this message translates to:
  /// **'Invalid Password'**
  String get invalidPassword;

  /// No description provided for @encryptedBackupDescription.
  ///
  /// In en, this message translates to:
  /// **'Save app and repository settings to an encrypted file'**
  String get encryptedBackupDescription;

  /// No description provided for @encryptedRestoreDescription.
  ///
  /// In en, this message translates to:
  /// **'Restore app and repository settings from an encrypted file'**
  String get encryptedRestoreDescription;

  /// No description provided for @backupSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save a copy of your GitSync setup to a password-protected file.'**
  String get backupSheetSubtitle;

  /// No description provided for @whatGetsBackedUp.
  ///
  /// In en, this message translates to:
  /// **'What gets backed up'**
  String get whatGetsBackedUp;

  /// No description provided for @backupAppSettings.
  ///
  /// In en, this message translates to:
  /// **'App settings'**
  String get backupAppSettings;

  /// No description provided for @backupAppSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Theme, language, AI, sync defaults'**
  String get backupAppSettingsDescription;

  /// No description provided for @backupRepositorySettings.
  ///
  /// In en, this message translates to:
  /// **'Repository settings'**
  String get backupRepositorySettings;

  /// No description provided for @backupRepositorySettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Remotes, auth, sync, filters, hooks'**
  String get backupRepositorySettingsDescription;

  /// No description provided for @backupContainerList.
  ///
  /// In en, this message translates to:
  /// **'Container list and layout'**
  String get backupContainerList;

  /// No description provided for @backupContainerListDescription.
  ///
  /// In en, this message translates to:
  /// **'Containers, names and arrangement'**
  String get backupContainerListDescription;

  /// No description provided for @backupExcludesFiles.
  ///
  /// In en, this message translates to:
  /// **'Repository files and Git history are not included.'**
  String get backupExcludesFiles;

  /// No description provided for @backupPasswordWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Password cannot be recovered'**
  String get backupPasswordWarningTitle;

  /// No description provided for @backupPasswordWarningDescription.
  ///
  /// In en, this message translates to:
  /// **'GitSync does not store this password. You will need it to restore this backup.'**
  String get backupPasswordWarningDescription;

  /// No description provided for @backupPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get backupPasswordLabel;

  /// No description provided for @backupPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'Choose a password for this backup'**
  String get backupPasswordHelper;

  /// No description provided for @backupPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a password'**
  String get backupPasswordHint;

  /// No description provided for @confirmBackupPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmBackupPasswordLabel;

  /// No description provided for @confirmBackupPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'Re-enter the same password'**
  String get confirmBackupPasswordHelper;

  /// No description provided for @confirmBackupPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter password'**
  String get confirmBackupPasswordHint;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @createBackup.
  ///
  /// In en, this message translates to:
  /// **'Create Backup'**
  String get createBackup;

  /// No description provided for @encryptingBackup.
  ///
  /// In en, this message translates to:
  /// **'Encrypting Backup…'**
  String get encryptingBackup;

  /// No description provided for @backupCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup Created'**
  String get backupCreatedTitle;

  /// No description provided for @backupCreatedDescription.
  ///
  /// In en, this message translates to:
  /// **'Keep this file and your password somewhere safe.'**
  String get backupCreatedDescription;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create backup'**
  String get backupFailed;

  /// No description provided for @restoreSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore app and repository settings from a GitSync backup.'**
  String get restoreSheetSubtitle;

  /// No description provided for @backupFileLabel.
  ///
  /// In en, this message translates to:
  /// **'Backup file'**
  String get backupFileLabel;

  /// No description provided for @selectBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Select backup file'**
  String get selectBackupFile;

  /// No description provided for @encryptedBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup file'**
  String get encryptedBackupFile;

  /// No description provided for @browse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get browse;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @restorePasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get restorePasswordLabel;

  /// No description provided for @restorePasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'The password used when this backup was created'**
  String get restorePasswordHelper;

  /// No description provided for @restorePasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter backup password'**
  String get restorePasswordHint;

  /// No description provided for @unlockBackup.
  ///
  /// In en, this message translates to:
  /// **'Unlock Backup'**
  String get unlockBackup;

  /// No description provided for @unlockingBackup.
  ///
  /// In en, this message translates to:
  /// **'Unlocking…'**
  String get unlockingBackup;

  /// No description provided for @reviewRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Review Restore'**
  String get reviewRestoreTitle;

  /// No description provided for @reviewRestoreDescription.
  ///
  /// In en, this message translates to:
  /// **'Check what will be restored before continuing.'**
  String get reviewRestoreDescription;

  /// No description provided for @backupUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Backup unlocked'**
  String get backupUnlocked;

  /// No description provided for @whatWillBeRestored.
  ///
  /// In en, this message translates to:
  /// **'What will be restored'**
  String get whatWillBeRestored;

  /// No description provided for @restoreContainersCount.
  ///
  /// In en, this message translates to:
  /// **'%s containers'**
  String get restoreContainersCount;

  /// No description provided for @restoreContainersCountSingular.
  ///
  /// In en, this message translates to:
  /// **'1 container'**
  String get restoreContainersCountSingular;

  /// No description provided for @restoreCurrentSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Current settings will be replaced'**
  String get restoreCurrentSettingsTitle;

  /// No description provided for @restoreCurrentSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Your current GitSync app and repository settings will be overwritten. Repository files and Git history will not be changed.'**
  String get restoreCurrentSettingsDescription;

  /// No description provided for @restorePremiumRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium required'**
  String get restorePremiumRequiredTitle;

  /// No description provided for @restorePremiumRequiredDescription.
  ///
  /// In en, this message translates to:
  /// **'This backup contains multiple containers. Restoring it requires Premium.'**
  String get restorePremiumRequiredDescription;

  /// No description provided for @restoreSettings.
  ///
  /// In en, this message translates to:
  /// **'Restore Settings'**
  String get restoreSettings;

  /// No description provided for @restoringSettings.
  ///
  /// In en, this message translates to:
  /// **'Restoring settings…'**
  String get restoringSettings;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore settings'**
  String get restoreFailed;

  /// No description provided for @settingsRestoredTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings restored'**
  String get settingsRestoredTitle;

  /// No description provided for @settingsRestoredDescription.
  ///
  /// In en, this message translates to:
  /// **'Your app and repository settings have been restored.'**
  String get settingsRestoredDescription;

  /// No description provided for @repositoryFilesUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Repository files and Git history were not changed.'**
  String get repositoryFilesUnchanged;

  /// No description provided for @community.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get community;

  /// No description provided for @reportABugDescription.
  ///
  /// In en, this message translates to:
  /// **'Report an issue to the GitSync GitHub tracker'**
  String get reportABugDescription;

  /// No description provided for @shareLogsDescription.
  ///
  /// In en, this message translates to:
  /// **'Send recent logs to the developer'**
  String get shareLogsDescription;

  /// No description provided for @requestAFeatureDescription.
  ///
  /// In en, this message translates to:
  /// **'Open the feature request page on GitHub'**
  String get requestAFeatureDescription;

  /// No description provided for @improveTranslationsDescription.
  ///
  /// In en, this message translates to:
  /// **'Help translate GitSync on GitHub'**
  String get improveTranslationsDescription;

  /// No description provided for @joinTheDiscussionDescription.
  ///
  /// In en, this message translates to:
  /// **'Join the GitSync community server'**
  String get joinTheDiscussionDescription;

  /// No description provided for @guides.
  ///
  /// In en, this message translates to:
  /// **'Guides'**
  String get guides;

  /// No description provided for @documentation.
  ///
  /// In en, this message translates to:
  /// **'Guides & Wiki'**
  String get documentation;

  /// No description provided for @viewDocumentation.
  ///
  /// In en, this message translates to:
  /// **'View Guides & Wiki'**
  String get viewDocumentation;

  /// No description provided for @viewDocumentationDescription.
  ///
  /// In en, this message translates to:
  /// **'Open the online documentation'**
  String get viewDocumentationDescription;

  /// No description provided for @guidedSetupDescription.
  ///
  /// In en, this message translates to:
  /// **'Replay the initial setup guide'**
  String get guidedSetupDescription;

  /// No description provided for @uiGuideDescription.
  ///
  /// In en, this message translates to:
  /// **'Replay the interface walkthrough'**
  String get uiGuideDescription;

  /// No description provided for @requestAFeature.
  ///
  /// In en, this message translates to:
  /// **'Request A Feature'**
  String get requestAFeature;

  /// No description provided for @sponsorCheckFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Sponsor Check Failed'**
  String get sponsorCheckFailedTitle;

  /// No description provided for @sponsorCheckFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'We could not reach GitHub to check your sponsorship. Check your connection and try again.'**
  String get sponsorCheckFailedMessage;

  /// No description provided for @sponsorCheckRejectedMessage.
  ///
  /// In en, this message translates to:
  /// **'GitHub rejected the linked account. Please sign in again.'**
  String get sponsorCheckRejectedMessage;

  /// No description provided for @sponsorNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'No Sponsorship Found'**
  String get sponsorNotFoundTitle;

  /// No description provided for @sponsorNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This GitHub account is not in the sponsor list. A new sponsorship can take up to a day to become active in the app.'**
  String get sponsorNotFoundMessage;

  /// No description provided for @becomeASponsor.
  ///
  /// In en, this message translates to:
  /// **'Become A Sponsor'**
  String get becomeASponsor;

  /// No description provided for @contributeTitle.
  ///
  /// In en, this message translates to:
  /// **'Support Our Work'**
  String get contributeTitle;

  /// No description provided for @improveTranslations.
  ///
  /// In en, this message translates to:
  /// **'Improve Translations'**
  String get improveTranslations;

  /// No description provided for @joinTheDiscussion.
  ///
  /// In en, this message translates to:
  /// **'Join The Discord'**
  String get joinTheDiscussion;

  /// No description provided for @noLogFilesFound.
  ///
  /// In en, this message translates to:
  /// **'No log files found!'**
  String get noLogFilesFound;

  /// No description provided for @guidedSetup.
  ///
  /// In en, this message translates to:
  /// **'Guided Setup'**
  String get guidedSetup;

  /// No description provided for @uiGuide.
  ///
  /// In en, this message translates to:
  /// **'UI Guide'**
  String get uiGuide;

  /// No description provided for @viewPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get viewPrivacyPolicy;

  /// No description provided for @viewEula.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use (EULA)'**
  String get viewEula;

  /// No description provided for @shareLogs.
  ///
  /// In en, this message translates to:
  /// **'Share Logs'**
  String get shareLogs;

  /// No description provided for @logsEmailSubjectTemplate.
  ///
  /// In en, this message translates to:
  /// **'GitSync Logs (%s)'**
  String get logsEmailSubjectTemplate;

  /// No description provided for @logsEmailRecipient.
  ///
  /// In en, this message translates to:
  /// **'bugsviscouspotential@gmail.com'**
  String get logsEmailRecipient;

  /// No description provided for @supportOurWorkDescription.
  ///
  /// In en, this message translates to:
  /// **'Support GitSync development'**
  String get supportOurWorkDescription;

  /// No description provided for @unlockPremiumDescription.
  ///
  /// In en, this message translates to:
  /// **'Unlock multiple repositories, filters and more'**
  String get unlockPremiumDescription;

  /// No description provided for @viewPrivacyPolicyDescription.
  ///
  /// In en, this message translates to:
  /// **'Read how GitSync handles your data'**
  String get viewPrivacyPolicyDescription;

  /// No description provided for @viewEulaDescription.
  ///
  /// In en, this message translates to:
  /// **'Read the terms for using GitSync'**
  String get viewEulaDescription;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// No description provided for @versionDescription.
  ///
  /// In en, this message translates to:
  /// **'Current app version'**
  String get versionDescription;

  /// No description provided for @clearAllDataDescription.
  ///
  /// In en, this message translates to:
  /// **'Remove all repositories and settings from this device'**
  String get clearAllDataDescription;

  /// No description provided for @repositoryDefaults.
  ///
  /// In en, this message translates to:
  /// **'Repository Defaults'**
  String get repositoryDefaults;

  /// No description provided for @miscellaneous.
  ///
  /// In en, this message translates to:
  /// **'Miscellaneous'**
  String get miscellaneous;

  /// No description provided for @file.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get file;

  /// No description provided for @folder.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get folder;

  /// No description provided for @directory.
  ///
  /// In en, this message translates to:
  /// **'Directory'**
  String get directory;

  /// No description provided for @confirmFileDirDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Deletion'**
  String get confirmFileDirDeleteTitle;

  /// No description provided for @confirmFileDirDeleteMsg.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the %s \"%s\" %s?'**
  String get confirmFileDirDeleteMsg;

  /// No description provided for @deleteMultipleSuffix.
  ///
  /// In en, this message translates to:
  /// **'and %s more and their contents'**
  String get deleteMultipleSuffix;

  /// No description provided for @deleteSingularSuffix.
  ///
  /// In en, this message translates to:
  /// **'and it\'s contents'**
  String get deleteSingularSuffix;

  /// No description provided for @createAFile.
  ///
  /// In en, this message translates to:
  /// **'Create a File'**
  String get createAFile;

  /// No description provided for @fileName.
  ///
  /// In en, this message translates to:
  /// **'File Name'**
  String get fileName;

  /// No description provided for @createADir.
  ///
  /// In en, this message translates to:
  /// **'Create a Directory'**
  String get createADir;

  /// No description provided for @dirName.
  ///
  /// In en, this message translates to:
  /// **'Folder Name'**
  String get dirName;

  /// No description provided for @renameFileDir.
  ///
  /// In en, this message translates to:
  /// **'Rename %s'**
  String get renameFileDir;

  /// No description provided for @readOnly.
  ///
  /// In en, this message translates to:
  /// **'Read-Only'**
  String get readOnly;

  /// No description provided for @cut.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get cut;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @experimental.
  ///
  /// In en, this message translates to:
  /// **'Experimental'**
  String get experimental;

  /// No description provided for @experimentalMsg.
  ///
  /// In en, this message translates to:
  /// **'Use at your own risk'**
  String get experimentalMsg;

  /// No description provided for @codeEditorLimits.
  ///
  /// In en, this message translates to:
  /// **'Code Editor Limits'**
  String get codeEditorLimits;

  /// No description provided for @codeEditorLimitsDescription.
  ///
  /// In en, this message translates to:
  /// **'The code editor provides basic, functional editing but hasn’t been exhaustively tested for edge cases or heavy use. \n\nIf you encounter bugs or want to suggest features, I welcome feedback! Please use the Bug Report or Feature Request options in Global Settings or below.'**
  String get codeEditorLimitsDescription;

  /// No description provided for @openFile.
  ///
  /// In en, this message translates to:
  /// **'Open File'**
  String get openFile;

  /// No description provided for @openFileDescription.
  ///
  /// In en, this message translates to:
  /// **'Preview/edit file contents'**
  String get openFileDescription;

  /// No description provided for @viewGitLog.
  ///
  /// In en, this message translates to:
  /// **'view git log'**
  String get viewGitLog;

  /// No description provided for @viewGitLogDescription.
  ///
  /// In en, this message translates to:
  /// **'View the full git log history'**
  String get viewGitLogDescription;

  /// No description provided for @openInTextastic.
  ///
  /// In en, this message translates to:
  /// **'Open in Textastic'**
  String get openInTextastic;

  /// No description provided for @openInTextasticDescription.
  ///
  /// In en, this message translates to:
  /// **'Open file in Textastic app'**
  String get openInTextasticDescription;

  /// No description provided for @ignoreUntrack.
  ///
  /// In en, this message translates to:
  /// **'.gitignore + Untrack'**
  String get ignoreUntrack;

  /// No description provided for @ignoreUntrackDescription.
  ///
  /// In en, this message translates to:
  /// **'Add files to .gitignore and untrack'**
  String get ignoreUntrackDescription;

  /// No description provided for @excludeUntrack.
  ///
  /// In en, this message translates to:
  /// **'.git/info/exclude + Untrack'**
  String get excludeUntrack;

  /// No description provided for @excludeUntrackDescription.
  ///
  /// In en, this message translates to:
  /// **'Add files to the local exclude file and untrack'**
  String get excludeUntrackDescription;

  /// No description provided for @ignoreOnly.
  ///
  /// In en, this message translates to:
  /// **'Add to .gitignore Only'**
  String get ignoreOnly;

  /// No description provided for @ignoreOnlyDescription.
  ///
  /// In en, this message translates to:
  /// **'Only add files to .gitignore'**
  String get ignoreOnlyDescription;

  /// No description provided for @excludeOnly.
  ///
  /// In en, this message translates to:
  /// **'Add to .git/info/exclude Only'**
  String get excludeOnly;

  /// No description provided for @excludeOnlyDescription.
  ///
  /// In en, this message translates to:
  /// **'Only add files to the local exclude file'**
  String get excludeOnlyDescription;

  /// No description provided for @untrack.
  ///
  /// In en, this message translates to:
  /// **'Untrack file(s)'**
  String get untrack;

  /// No description provided for @untrackDescription.
  ///
  /// In en, this message translates to:
  /// **'Untrack specified file(s)'**
  String get untrackDescription;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'selected'**
  String get selected;

  /// No description provided for @ignoreAndUntrack.
  ///
  /// In en, this message translates to:
  /// **'Ignore & Untrack'**
  String get ignoreAndUntrack;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @fileDiff.
  ///
  /// In en, this message translates to:
  /// **'File Diff'**
  String get fileDiff;

  /// No description provided for @openEditFile.
  ///
  /// In en, this message translates to:
  /// **'Open/Edit File'**
  String get openEditFile;

  /// No description provided for @filesChanged.
  ///
  /// In en, this message translates to:
  /// **'file(s) changed'**
  String get filesChanged;

  /// No description provided for @commits.
  ///
  /// In en, this message translates to:
  /// **'commits'**
  String get commits;

  /// No description provided for @diffThis.
  ///
  /// In en, this message translates to:
  /// **'This'**
  String get diffThis;

  /// No description provided for @diffPrev.
  ///
  /// In en, this message translates to:
  /// **'Prev'**
  String get diffPrev;

  /// No description provided for @diffSignatureNotSignedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not signed'**
  String get diffSignatureNotSignedTitle;

  /// No description provided for @diffSignatureNotSignedBody.
  ///
  /// In en, this message translates to:
  /// **'This repository signs commits, but this one wasn\'t signed. It was probably made before you imported a key, or on another device.'**
  String get diffSignatureNotSignedBody;

  /// No description provided for @diffSignatureVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Verified signature'**
  String get diffSignatureVerifiedTitle;

  /// No description provided for @diffSignatureVerifiedBody.
  ///
  /// In en, this message translates to:
  /// **'Signed with %s %s key that GitHub confirmed belongs to %s.'**
  String get diffSignatureVerifiedBody;

  /// No description provided for @diffSignatureLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Signed with your key'**
  String get diffSignatureLocalTitle;

  /// No description provided for @diffSignatureLocalBody.
  ///
  /// In en, this message translates to:
  /// **'Signed on this device with your signing key. GitHub will verify it once it\'s pushed.'**
  String get diffSignatureLocalBody;

  /// No description provided for @diffSignatureLocalPushedBody.
  ///
  /// In en, this message translates to:
  /// **'Signed on this device with your signing key.'**
  String get diffSignatureLocalPushedBody;

  /// No description provided for @diffSignatureUnverifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Signed, not verified'**
  String get diffSignatureUnverifiedTitle;

  /// No description provided for @diffSignatureUnverifiedBody.
  ///
  /// In en, this message translates to:
  /// **'This commit is signed, but GitSync can\'t check who signed it.'**
  String get diffSignatureUnverifiedBody;

  /// No description provided for @diffSignatureInvalidReason.
  ///
  /// In en, this message translates to:
  /// **'The signature is invalid.'**
  String get diffSignatureInvalidReason;

  /// No description provided for @diffSignatureTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get diffSignatureTypeLabel;

  /// No description provided for @diffSignatureKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get diffSignatureKeyLabel;

  /// No description provided for @diffSignatureSignerLabel.
  ///
  /// In en, this message translates to:
  /// **'Signer'**
  String get diffSignatureSignerLabel;

  /// No description provided for @diffSignatureVerifiedByLabel.
  ///
  /// In en, this message translates to:
  /// **'Verified by'**
  String get diffSignatureVerifiedByLabel;

  /// No description provided for @diffSignatureVerifiedByGithub.
  ///
  /// In en, this message translates to:
  /// **'GitHub'**
  String get diffSignatureVerifiedByGithub;

  /// No description provided for @diffSignatureVerifiedByLocal.
  ///
  /// In en, this message translates to:
  /// **'Your signing key'**
  String get diffSignatureVerifiedByLocal;

  /// No description provided for @diffSignatureNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get diffSignatureNotVerified;

  /// No description provided for @addMore.
  ///
  /// In en, this message translates to:
  /// **'Add More'**
  String get addMore;

  /// No description provided for @confirmRepositoryDelete.
  ///
  /// In en, this message translates to:
  /// **'Confirm Container Deletion'**
  String get confirmRepositoryDelete;

  /// No description provided for @confirmRepositoryDeleteMsg.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the repository container \"%s\"?'**
  String get confirmRepositoryDeleteMsg;

  /// No description provided for @deleteRepoDirectoryCheckbox.
  ///
  /// In en, this message translates to:
  /// **'Also delete the repository’s directory and all its contents'**
  String get deleteRepoDirectoryCheckbox;

  /// No description provided for @confirmRepositoryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Container Deletion'**
  String get confirmRepositoryDeleteTitle;

  /// No description provided for @confirmRepositoryDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the repository \"%s\" and it\'s contents?'**
  String get confirmRepositoryDeleteMessage;

  /// No description provided for @submodulesFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Submodules Found'**
  String get submodulesFoundTitle;

  /// No description provided for @submodulesFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'The repository you added contains submodules. Would you like to automatically add them as separate repositories in the app?\n\nThis is a premium feature.'**
  String get submodulesFoundMessage;

  /// No description provided for @submodulesFoundAction.
  ///
  /// In en, this message translates to:
  /// **'Add Submodules'**
  String get submodulesFoundAction;

  /// No description provided for @addRemote.
  ///
  /// In en, this message translates to:
  /// **'Add Remote'**
  String get addRemote;

  /// No description provided for @deleteRemote.
  ///
  /// In en, this message translates to:
  /// **'Delete Remote'**
  String get deleteRemote;

  /// No description provided for @renameRemote.
  ///
  /// In en, this message translates to:
  /// **'Rename Remote'**
  String get renameRemote;

  /// No description provided for @remoteName.
  ///
  /// In en, this message translates to:
  /// **'Remote Name'**
  String get remoteName;

  /// No description provided for @orEnterManually.
  ///
  /// In en, this message translates to:
  /// **'or enter manually'**
  String get orEnterManually;

  /// No description provided for @createOnProvider.
  ///
  /// In en, this message translates to:
  /// **'Create on %s'**
  String get createOnProvider;

  /// No description provided for @confirmBranchCheckoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Checkout Branch?'**
  String get confirmBranchCheckoutTitle;

  /// No description provided for @confirmBranchCheckoutMsgPart1.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to checkout the branch '**
  String get confirmBranchCheckoutMsgPart1;

  /// No description provided for @confirmBranchCheckoutMsgPart2.
  ///
  /// In en, this message translates to:
  /// **'?'**
  String get confirmBranchCheckoutMsgPart2;

  /// No description provided for @unsavedChangesMayBeLost.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes may be lost.'**
  String get unsavedChangesMayBeLost;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @branchesSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get branchesSheetTitle;

  /// No description provided for @branchesSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Switch, copy, rename, delete or create branches.'**
  String get branchesSheetSubtitle;

  /// No description provided for @newBranch.
  ///
  /// In en, this message translates to:
  /// **'New branch'**
  String get newBranch;

  /// No description provided for @copyBranchName.
  ///
  /// In en, this message translates to:
  /// **'Copy branch name'**
  String get copyBranchName;

  /// No description provided for @renameBranchAction.
  ///
  /// In en, this message translates to:
  /// **'Rename branch'**
  String get renameBranchAction;

  /// No description provided for @deleteBranchAction.
  ///
  /// In en, this message translates to:
  /// **'Delete branch'**
  String get deleteBranchAction;

  /// No description provided for @branchCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied \"%s\"'**
  String get branchCopied;

  /// No description provided for @branchDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted \"%s\"'**
  String get branchDeleted;

  /// No description provided for @branchCreated.
  ///
  /// In en, this message translates to:
  /// **'Created \"%s\"'**
  String get branchCreated;

  /// No description provided for @createBranch.
  ///
  /// In en, this message translates to:
  /// **'Create New Branch'**
  String get createBranch;

  /// No description provided for @createBranchName.
  ///
  /// In en, this message translates to:
  /// **'Branch Name'**
  String get createBranchName;

  /// No description provided for @createBranchBasedOn.
  ///
  /// In en, this message translates to:
  /// **'Based on'**
  String get createBranchBasedOn;

  /// No description provided for @createBranchBasedOnMsg.
  ///
  /// In en, this message translates to:
  /// **'Create a new branch based on \"%s\".'**
  String get createBranchBasedOnMsg;

  /// No description provided for @createBranchHint.
  ///
  /// In en, this message translates to:
  /// **'feature/new-branch'**
  String get createBranchHint;

  /// No description provided for @branchNameExists.
  ///
  /// In en, this message translates to:
  /// **'A branch named \"%s\" already exists.'**
  String get branchNameExists;

  /// No description provided for @renameBranch.
  ///
  /// In en, this message translates to:
  /// **'Rename Branch'**
  String get renameBranch;

  /// No description provided for @renameBranchDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose a new name for \"%s\".'**
  String get renameBranchDescription;

  /// No description provided for @renameBranchHint.
  ///
  /// In en, this message translates to:
  /// **'feature/name'**
  String get renameBranchHint;

  /// No description provided for @deleteBranch.
  ///
  /// In en, this message translates to:
  /// **'Delete Branch?'**
  String get deleteBranch;

  /// No description provided for @deleteBranchConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete branch \"%s\"?'**
  String get deleteBranchConfirm;

  /// No description provided for @deleteBranchNote.
  ///
  /// In en, this message translates to:
  /// **'This removes the branch from this repository. This cannot be undone.'**
  String get deleteBranchNote;

  /// No description provided for @menuAmendCommit.
  ///
  /// In en, this message translates to:
  /// **'Amend Commit'**
  String get menuAmendCommit;

  /// No description provided for @menuAmendCommitDesc.
  ///
  /// In en, this message translates to:
  /// **'Modify the most recent commit message or contents'**
  String get menuAmendCommitDesc;

  /// No description provided for @menuUndoCommit.
  ///
  /// In en, this message translates to:
  /// **'Undo Commit'**
  String get menuUndoCommit;

  /// No description provided for @menuUndoCommitDesc.
  ///
  /// In en, this message translates to:
  /// **'Undo this commit but keep the changes staged'**
  String get menuUndoCommitDesc;

  /// No description provided for @menuResetToCommit.
  ///
  /// In en, this message translates to:
  /// **'Reset to Commit'**
  String get menuResetToCommit;

  /// No description provided for @menuResetToCommitDesc.
  ///
  /// In en, this message translates to:
  /// **'Discard all commits after this one'**
  String get menuResetToCommitDesc;

  /// No description provided for @menuCheckoutCommit.
  ///
  /// In en, this message translates to:
  /// **'Checkout Commit'**
  String get menuCheckoutCommit;

  /// No description provided for @menuCheckoutCommitDesc.
  ///
  /// In en, this message translates to:
  /// **'Check out this commit (detached HEAD)'**
  String get menuCheckoutCommitDesc;

  /// No description provided for @menuRevertCommit.
  ///
  /// In en, this message translates to:
  /// **'Revert Commit Changes'**
  String get menuRevertCommit;

  /// No description provided for @menuRevertCommitDesc.
  ///
  /// In en, this message translates to:
  /// **'Create a new commit that undoes these changes'**
  String get menuRevertCommitDesc;

  /// No description provided for @menuCreateBranch.
  ///
  /// In en, this message translates to:
  /// **'Create Branch from Commit'**
  String get menuCreateBranch;

  /// No description provided for @menuCreateBranchDesc.
  ///
  /// In en, this message translates to:
  /// **'Create a new branch from this commit'**
  String get menuCreateBranchDesc;

  /// No description provided for @menuCreateTag.
  ///
  /// In en, this message translates to:
  /// **'Create Tag'**
  String get menuCreateTag;

  /// No description provided for @menuCreateTagDesc.
  ///
  /// In en, this message translates to:
  /// **'Create a tag on this commit'**
  String get menuCreateTagDesc;

  /// No description provided for @menuCherryPick.
  ///
  /// In en, this message translates to:
  /// **'Cherry Pick Commit'**
  String get menuCherryPick;

  /// No description provided for @menuCherryPickDesc.
  ///
  /// In en, this message translates to:
  /// **'Apply this commit onto the current branch'**
  String get menuCherryPickDesc;

  /// No description provided for @menuSelectCommits.
  ///
  /// In en, this message translates to:
  /// **'Select Commits'**
  String get menuSelectCommits;

  /// No description provided for @menuSelectCommitsDesc.
  ///
  /// In en, this message translates to:
  /// **'Select multiple commits for batch operations'**
  String get menuSelectCommitsDesc;

  /// No description provided for @menuCopySha.
  ///
  /// In en, this message translates to:
  /// **'Copy SHA'**
  String get menuCopySha;

  /// No description provided for @menuCopyShaDesc.
  ///
  /// In en, this message translates to:
  /// **'Copy the full commit hash to clipboard'**
  String get menuCopyShaDesc;

  /// No description provided for @menuCopyTag.
  ///
  /// In en, this message translates to:
  /// **'Copy Tag'**
  String get menuCopyTag;

  /// No description provided for @menuCopyTagDesc.
  ///
  /// In en, this message translates to:
  /// **'Copy the tag name to clipboard'**
  String get menuCopyTagDesc;

  /// No description provided for @menuViewOnProvider.
  ///
  /// In en, this message translates to:
  /// **'View on %s'**
  String get menuViewOnProvider;

  /// No description provided for @menuViewOnProviderDesc.
  ///
  /// In en, this message translates to:
  /// **'Open this commit in your browser'**
  String get menuViewOnProviderDesc;

  /// No description provided for @createBranchFromCommit.
  ///
  /// In en, this message translates to:
  /// **'Create Branch from Commit'**
  String get createBranchFromCommit;

  /// No description provided for @createBranchFromCommitMsg.
  ///
  /// In en, this message translates to:
  /// **'Create a new branch starting at commit %s.'**
  String get createBranchFromCommitMsg;

  /// No description provided for @checkoutCommit.
  ///
  /// In en, this message translates to:
  /// **'Checkout Commit'**
  String get checkoutCommit;

  /// No description provided for @checkoutCommitMsg.
  ///
  /// In en, this message translates to:
  /// **'This will put you in a detached HEAD state at commit'**
  String get checkoutCommitMsg;

  /// No description provided for @checkoutCommitDetachedWarning.
  ///
  /// In en, this message translates to:
  /// **'You will not be on any branch. Create a new branch to keep your changes.'**
  String get checkoutCommitDetachedWarning;

  /// No description provided for @createTagOnCommit.
  ///
  /// In en, this message translates to:
  /// **'Create Tag'**
  String get createTagOnCommit;

  /// No description provided for @createTagOnCommitMsg.
  ///
  /// In en, this message translates to:
  /// **'Create a tag on commit %s.'**
  String get createTagOnCommitMsg;

  /// No description provided for @tagName.
  ///
  /// In en, this message translates to:
  /// **'Tag Name'**
  String get tagName;

  /// No description provided for @revertCommit.
  ///
  /// In en, this message translates to:
  /// **'Revert Commit'**
  String get revertCommit;

  /// No description provided for @revertCommitMsg.
  ///
  /// In en, this message translates to:
  /// **'Revert the changes introduced by commit'**
  String get revertCommitMsg;

  /// No description provided for @revertCommitWarning.
  ///
  /// In en, this message translates to:
  /// **'This will create a new commit that undoes the changes.'**
  String get revertCommitWarning;

  /// No description provided for @revert.
  ///
  /// In en, this message translates to:
  /// **'Revert'**
  String get revert;

  /// No description provided for @amendCommit.
  ///
  /// In en, this message translates to:
  /// **'Amend Commit'**
  String get amendCommit;

  /// No description provided for @amendCommitMsg.
  ///
  /// In en, this message translates to:
  /// **'Edit the message for commit'**
  String get amendCommitMsg;

  /// No description provided for @amendCommitWarning.
  ///
  /// In en, this message translates to:
  /// **'This will rewrite the commit. A force push may be required if this commit has already been pushed.'**
  String get amendCommitWarning;

  /// No description provided for @amend.
  ///
  /// In en, this message translates to:
  /// **'Amend'**
  String get amend;

  /// No description provided for @undoCommit.
  ///
  /// In en, this message translates to:
  /// **'Undo Commit'**
  String get undoCommit;

  /// No description provided for @undoCommitMsg.
  ///
  /// In en, this message translates to:
  /// **'Undo commit'**
  String get undoCommitMsg;

  /// No description provided for @undoCommitWarning.
  ///
  /// In en, this message translates to:
  /// **'The commit will be removed but your changes will remain staged.'**
  String get undoCommitWarning;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @resetToCommit.
  ///
  /// In en, this message translates to:
  /// **'Reset to Commit'**
  String get resetToCommit;

  /// No description provided for @resetToCommitMsg.
  ///
  /// In en, this message translates to:
  /// **'Reset to commit'**
  String get resetToCommitMsg;

  /// No description provided for @resetToCommitWarning.
  ///
  /// In en, this message translates to:
  /// **'All commits after this one will be permanently lost and working directory changes will be discarded. This cannot be undone.'**
  String get resetToCommitWarning;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @cherryPickCommit.
  ///
  /// In en, this message translates to:
  /// **'Cherry Pick Commit'**
  String get cherryPickCommit;

  /// No description provided for @cherryPickCommitMsg.
  ///
  /// In en, this message translates to:
  /// **'Apply the changes from commit'**
  String get cherryPickCommitMsg;

  /// No description provided for @cherryPickCommitWarning.
  ///
  /// In en, this message translates to:
  /// **'This may produce merge conflicts if the changes overlap with the target branch.'**
  String get cherryPickCommitWarning;

  /// No description provided for @cherryPickTargetBranch.
  ///
  /// In en, this message translates to:
  /// **'Target Branch'**
  String get cherryPickTargetBranch;

  /// No description provided for @cherryPick.
  ///
  /// In en, this message translates to:
  /// **'Cherry Pick'**
  String get cherryPick;

  /// No description provided for @cherryPickCommits.
  ///
  /// In en, this message translates to:
  /// **'Cherry Pick Commits'**
  String get cherryPickCommits;

  /// No description provided for @cherryPickCommitsMsg.
  ///
  /// In en, this message translates to:
  /// **'Apply changes from %s commits onto'**
  String get cherryPickCommitsMsg;

  /// No description provided for @cherryPickCommitsWarning.
  ///
  /// In en, this message translates to:
  /// **'Commits will be applied in chronological order. Conflicts may occur at each step.'**
  String get cherryPickCommitsWarning;

  /// No description provided for @squashCommits.
  ///
  /// In en, this message translates to:
  /// **'Squash Commits'**
  String get squashCommits;

  /// No description provided for @squashCommitsMsg.
  ///
  /// In en, this message translates to:
  /// **'Combine %s commits into a single commit'**
  String get squashCommitsMsg;

  /// No description provided for @squashCommitsWarning.
  ///
  /// In en, this message translates to:
  /// **'This rewrites commit history. If these commits have been pushed, a force push will be required.'**
  String get squashCommitsWarning;

  /// No description provided for @squash.
  ///
  /// In en, this message translates to:
  /// **'Squash'**
  String get squash;

  /// No description provided for @squashCommitMessage.
  ///
  /// In en, this message translates to:
  /// **'Squash Message'**
  String get squashCommitMessage;

  /// No description provided for @selectCommits.
  ///
  /// In en, this message translates to:
  /// **'Select Commits'**
  String get selectCommits;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'%s selected'**
  String get selectedCount;

  /// No description provided for @issues.
  ///
  /// In en, this message translates to:
  /// **'Issues'**
  String get issues;

  /// No description provided for @issueFilterOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get issueFilterOpen;

  /// No description provided for @issueFilterClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get issueFilterClosed;

  /// No description provided for @issuesNotFound.
  ///
  /// In en, this message translates to:
  /// **'No issues found…'**
  String get issuesNotFound;

  /// No description provided for @filterLabels.
  ///
  /// In en, this message translates to:
  /// **'Labels'**
  String get filterLabels;

  /// No description provided for @filterAssignee.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get filterAssignee;

  /// No description provided for @filterNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get filterNone;

  /// No description provided for @pullRequests.
  ///
  /// In en, this message translates to:
  /// **'Pull Requests'**
  String get pullRequests;

  /// No description provided for @pullRequestsNotFound.
  ///
  /// In en, this message translates to:
  /// **'No pull requests found…'**
  String get pullRequestsNotFound;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @tagsNotFound.
  ///
  /// In en, this message translates to:
  /// **'No tags found…'**
  String get tagsNotFound;

  /// No description provided for @releases.
  ///
  /// In en, this message translates to:
  /// **'Releases'**
  String get releases;

  /// No description provided for @releasesNotFound.
  ///
  /// In en, this message translates to:
  /// **'No releases found…'**
  String get releasesNotFound;

  /// No description provided for @preRelease.
  ///
  /// In en, this message translates to:
  /// **'PRE-RELEASE'**
  String get preRelease;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'DRAFT'**
  String get draft;

  /// No description provided for @releaseAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get releaseAssets;

  /// No description provided for @noAssets.
  ///
  /// In en, this message translates to:
  /// **'No assets'**
  String get noAssets;

  /// No description provided for @actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actions;

  /// No description provided for @actionsNotFound.
  ///
  /// In en, this message translates to:
  /// **'No actions found…'**
  String get actionsNotFound;

  /// No description provided for @actionFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get actionFilterAll;

  /// No description provided for @actionFilterSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get actionFilterSuccess;

  /// No description provided for @actionFilterFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get actionFilterFailed;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @mergeRequests.
  ///
  /// In en, this message translates to:
  /// **'Merge Requests'**
  String get mergeRequests;

  /// No description provided for @jobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get jobs;

  /// No description provided for @comment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get comment;

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get downloading;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get downloadFailed;

  /// No description provided for @savedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to {name}'**
  String savedTo(Object name);

  /// No description provided for @saveAsset.
  ///
  /// In en, this message translates to:
  /// **'Save asset'**
  String get saveAsset;

  /// No description provided for @useOffline.
  ///
  /// In en, this message translates to:
  /// **'Use Offline'**
  String get useOffline;

  /// No description provided for @troubleshooting.
  ///
  /// In en, this message translates to:
  /// **'Troubleshooting'**
  String get troubleshooting;

  /// No description provided for @youreOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline.'**
  String get youreOffline;

  /// No description provided for @someFeaturesMayNotWork.
  ///
  /// In en, this message translates to:
  /// **'Some features may not work.'**
  String get someFeaturesMayNotWork;

  /// No description provided for @unsupportedGitAttributes.
  ///
  /// In en, this message translates to:
  /// **'This repo uses git filters, only available in store versions.'**
  String get unsupportedGitAttributes;

  /// No description provided for @tapToOpenPlayStore.
  ///
  /// In en, this message translates to:
  /// **'Tap to update.'**
  String get tapToOpenPlayStore;

  /// No description provided for @ongoingMergeConflict.
  ///
  /// In en, this message translates to:
  /// **'Ongoing merge conflict'**
  String get ongoingMergeConflict;

  /// No description provided for @networkStallRetry.
  ///
  /// In en, this message translates to:
  /// **'Poor network — will retry shortly'**
  String get networkStallRetry;

  /// No description provided for @networkUnavailableRetry.
  ///
  /// In en, this message translates to:
  /// **'Network unavailable!\nGitSync will retry when reconnected'**
  String get networkUnavailableRetry;

  /// No description provided for @networkStallManual.
  ///
  /// In en, this message translates to:
  /// **'Poor network — please try again'**
  String get networkStallManual;

  /// No description provided for @networkUnavailableManual.
  ///
  /// In en, this message translates to:
  /// **'Network unavailable — please try again'**
  String get networkUnavailableManual;

  /// No description provided for @networkRetryComplete.
  ///
  /// In en, this message translates to:
  /// **'Queued operation completed'**
  String get networkRetryComplete;

  /// No description provided for @pullFailed.
  ///
  /// In en, this message translates to:
  /// **'Pull failed! Please check for uncommitted changes and try again.'**
  String get pullFailed;

  /// No description provided for @reportABug.
  ///
  /// In en, this message translates to:
  /// **'Report a Bug'**
  String get reportABug;

  /// No description provided for @errorOccurredTitle.
  ///
  /// In en, this message translates to:
  /// **'An Error Occurred!'**
  String get errorOccurredTitle;

  /// No description provided for @cloneFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to clone repository!'**
  String get cloneFailed;

  /// No description provided for @mergingExceptionMessage.
  ///
  /// In en, this message translates to:
  /// **'MERGING'**
  String get mergingExceptionMessage;

  /// No description provided for @emptyNameOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Your Git configuration is missing an author name or email address. Please update your settings to include your author name and email.'**
  String get emptyNameOrEmail;

  /// No description provided for @errorReadingZlibStream.
  ///
  /// In en, this message translates to:
  /// **'This is a known issue with specific devices which can be fixed with the last legacy version of the app. Please download it for continued access, though some features may be limited'**
  String get errorReadingZlibStream;

  /// No description provided for @errorWhatHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get errorWhatHappened;

  /// No description provided for @errorSuggestedFix.
  ///
  /// In en, this message translates to:
  /// **'Suggested fix'**
  String get errorSuggestedFix;

  /// No description provided for @errorTechnicalDetails.
  ///
  /// In en, this message translates to:
  /// **'Technical details'**
  String get errorTechnicalDetails;

  /// No description provided for @errorDetailsMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get errorDetailsMore;

  /// No description provided for @errorDetailsLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get errorDetailsLess;

  /// No description provided for @errorCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get errorCopied;

  /// No description provided for @errorOpSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync'**
  String get errorOpSyncTitle;

  /// No description provided for @errorOpSyncVerb.
  ///
  /// In en, this message translates to:
  /// **'syncing'**
  String get errorOpSyncVerb;

  /// No description provided for @errorOpPushTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t push changes'**
  String get errorOpPushTitle;

  /// No description provided for @errorOpPushVerb.
  ///
  /// In en, this message translates to:
  /// **'pushing'**
  String get errorOpPushVerb;

  /// No description provided for @errorOpPullTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t pull changes'**
  String get errorOpPullTitle;

  /// No description provided for @errorOpPullVerb.
  ///
  /// In en, this message translates to:
  /// **'pulling'**
  String get errorOpPullVerb;

  /// No description provided for @errorOpFetchTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t fetch'**
  String get errorOpFetchTitle;

  /// No description provided for @errorOpFetchVerb.
  ///
  /// In en, this message translates to:
  /// **'fetching'**
  String get errorOpFetchVerb;

  /// No description provided for @errorOpCommitTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t commit'**
  String get errorOpCommitTitle;

  /// No description provided for @errorOpCommitVerb.
  ///
  /// In en, this message translates to:
  /// **'committing'**
  String get errorOpCommitVerb;

  /// No description provided for @errorOpCloneTitle.
  ///
  /// In en, this message translates to:
  /// **'Clone failed'**
  String get errorOpCloneTitle;

  /// No description provided for @errorOpCloneVerb.
  ///
  /// In en, this message translates to:
  /// **'cloning'**
  String get errorOpCloneVerb;

  /// No description provided for @errorUnknownVerb.
  ///
  /// In en, this message translates to:
  /// **'processing'**
  String get errorUnknownVerb;

  /// No description provided for @errorUnknownMessage.
  ///
  /// In en, this message translates to:
  /// **'Something unexpected went wrong while %s. It\'s probably not something you did.\n\nTry again, and if it keeps happening, please report it so it can be fixed.'**
  String get errorUnknownMessage;

  /// No description provided for @errorIndexDamagedMessage.
  ///
  /// In en, this message translates to:
  /// **'Git\'s index, the file that tracks what\'s staged, is damaged.'**
  String get errorIndexDamagedMessage;

  /// No description provided for @errorRepairIndexLabel.
  ///
  /// In en, this message translates to:
  /// **'Repair index'**
  String get errorRepairIndexLabel;

  /// No description provided for @errorRepairIndexDescription.
  ///
  /// In en, this message translates to:
  /// **'Rebuilds the index from your last commit. Your files and commits aren\'t touched.'**
  String get errorRepairIndexDescription;

  /// No description provided for @errorRepairIndexConfirm.
  ///
  /// In en, this message translates to:
  /// **'This replaces .git/index. Anything you staged will need staging again.'**
  String get errorRepairIndexConfirm;

  /// No description provided for @errorIndexLockedMessage.
  ///
  /// In en, this message translates to:
  /// **'Another Git operation left a lock file behind, so GitSync can\'t change the repo.'**
  String get errorIndexLockedMessage;

  /// No description provided for @errorRemoveLockLabel.
  ///
  /// In en, this message translates to:
  /// **'Remove lock file'**
  String get errorRemoveLockLabel;

  /// No description provided for @errorRemoveLockDescription.
  ///
  /// In en, this message translates to:
  /// **'Deletes the leftover .git/index.lock. Safe as long as no other Git app is using this folder.'**
  String get errorRemoveLockDescription;

  /// No description provided for @errorRemoveLockConfirm.
  ///
  /// In en, this message translates to:
  /// **'Make sure no other Git app is syncing this folder right now.'**
  String get errorRemoveLockConfirm;

  /// No description provided for @errorFetchRecordDamagedMessage.
  ///
  /// In en, this message translates to:
  /// **'The record of the last fetch is damaged.'**
  String get errorFetchRecordDamagedMessage;

  /// No description provided for @errorClearFetchLabel.
  ///
  /// In en, this message translates to:
  /// **'Clear fetch record'**
  String get errorClearFetchLabel;

  /// No description provided for @errorClearFetchDescription.
  ///
  /// In en, this message translates to:
  /// **'Deletes FETCH_HEAD. It\'s recreated on the next sync.'**
  String get errorClearFetchDescription;

  /// No description provided for @errorClearFetchConfirm.
  ///
  /// In en, this message translates to:
  /// **'This deletes .git/FETCH_HEAD. Nothing else is changed.'**
  String get errorClearFetchConfirm;

  /// No description provided for @errorDataDamagedMessage.
  ///
  /// In en, this message translates to:
  /// **'Some of the repository\'s stored data is damaged.'**
  String get errorDataDamagedMessage;

  /// No description provided for @errorRemoveDamagedLabel.
  ///
  /// In en, this message translates to:
  /// **'Remove damaged data'**
  String get errorRemoveDamagedLabel;

  /// No description provided for @errorRemoveDamagedDescription.
  ///
  /// In en, this message translates to:
  /// **'Deletes the damaged objects. They\'re downloaded again on the next sync.'**
  String get errorRemoveDamagedDescription;

  /// No description provided for @errorRemoveDamagedConfirm.
  ///
  /// In en, this message translates to:
  /// **'Unpushed commits that use the damaged data may be lost.'**
  String get errorRemoveDamagedConfirm;

  /// No description provided for @errorAndroidFilenameMessage.
  ///
  /// In en, this message translates to:
  /// **'A file in this repo has a name Android doesn\'t allow, so it can\'t be written. Rename it on another device and sync again.\n\nNot allowed characters are \" * / : < > ? \\ |'**
  String get errorAndroidFilenameMessage;

  /// No description provided for @errorOpenGuideLabel.
  ///
  /// In en, this message translates to:
  /// **'Open guide'**
  String get errorOpenGuideLabel;

  /// No description provided for @errorOpenGuideDescription.
  ///
  /// In en, this message translates to:
  /// **'Shows how to find and rename the affected files.'**
  String get errorOpenGuideDescription;

  /// No description provided for @errorAuthorMissingMessage.
  ///
  /// In en, this message translates to:
  /// **'Commits need an author name and email, and this repo doesn\'t have them set.'**
  String get errorAuthorMissingMessage;

  /// No description provided for @errorMmapMessage.
  ///
  /// In en, this message translates to:
  /// **'This is a known issue on some Android devices. Toggling memory mapped files may work around it.'**
  String get errorMmapMessage;

  /// No description provided for @errorToggleMmapLabel.
  ///
  /// In en, this message translates to:
  /// **'Toggle memory mapped files'**
  String get errorToggleMmapLabel;

  /// No description provided for @errorToggleMmapDescription.
  ///
  /// In en, this message translates to:
  /// **'Switches memory mapped files on or off for libgit2. Try the operation again after toggling.'**
  String get errorToggleMmapDescription;

  /// No description provided for @errorNetworkResolveMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Check your internet connection and the repository URL.'**
  String get errorNetworkResolveMessage;

  /// No description provided for @errorOfflineMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Connect to the internet and try again.'**
  String get errorOfflineMessage;

  /// No description provided for @errorAuthRejectedMessage.
  ///
  /// In en, this message translates to:
  /// **'The server rejected your login, or this repo needs one.'**
  String get errorAuthRejectedMessage;

  /// No description provided for @errorAuthMismatchMessage.
  ///
  /// In en, this message translates to:
  /// **'This repo needs a different kind of login than the one set.'**
  String get errorAuthMismatchMessage;

  /// No description provided for @errorClassNetMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Check your connection and try again.'**
  String get errorClassNetMessage;

  /// No description provided for @errorClassHttpMessage.
  ///
  /// In en, this message translates to:
  /// **'The server returned an error. If it mentions access, try signing in again.'**
  String get errorClassHttpMessage;

  /// No description provided for @errorClassSslMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t make a secure connection to the server. Check the date and time on your device, or try another network.'**
  String get errorClassSslMessage;

  /// No description provided for @errorClassSshMessage.
  ///
  /// In en, this message translates to:
  /// **'The SSH connection failed. Check your key is added to your account.'**
  String get errorClassSshMessage;

  /// No description provided for @errorClassCorruptedMessage.
  ///
  /// In en, this message translates to:
  /// **'Part of the repository\'s internal data is damaged.'**
  String get errorClassCorruptedMessage;

  /// No description provided for @errorClassFileMessage.
  ///
  /// In en, this message translates to:
  /// **'GitSync couldn\'t read or write a file in the repo folder. Check storage permissions.'**
  String get errorClassFileMessage;

  /// No description provided for @errorClassLocalChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'Local changes are blocking this operation.'**
  String get errorClassLocalChangesMessage;

  /// No description provided for @errorRetryLabel.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get errorRetryLabel;

  /// No description provided for @errorReauthLabel.
  ///
  /// In en, this message translates to:
  /// **'Re-authenticate'**
  String get errorReauthLabel;

  /// No description provided for @errorReauthDescription.
  ///
  /// In en, this message translates to:
  /// **'Sign in again or pick different credentials for this repo.'**
  String get errorReauthDescription;

  /// No description provided for @errorSetAuthorLabel.
  ///
  /// In en, this message translates to:
  /// **'Set author details'**
  String get errorSetAuthorLabel;

  /// No description provided for @errorSetAuthorDescription.
  ///
  /// In en, this message translates to:
  /// **'Opens repository settings at the author fields.'**
  String get errorSetAuthorDescription;

  /// No description provided for @errorFixedTitle.
  ///
  /// In en, this message translates to:
  /// **'Repaired'**
  String get errorFixedTitle;

  /// No description provided for @errorFixedLabel.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get errorFixedLabel;

  /// No description provided for @errorFixedMessage.
  ///
  /// In en, this message translates to:
  /// **'Now please try again.'**
  String get errorFixedMessage;

  /// No description provided for @errorAreYouSure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get errorAreYouSure;

  /// No description provided for @errorReportBug.
  ///
  /// In en, this message translates to:
  /// **'Report bug'**
  String get errorReportBug;

  /// No description provided for @gitObsidianFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Obsidian Git Warning'**
  String get gitObsidianFoundTitle;

  /// No description provided for @gitObsidianFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This repository seems to contain an Obsidian vault with the Obsidian Git plugin enabled.\n\nPlease disable the plugin on this device to avoid conflicts! More details on the process can be found in the linked documentation.'**
  String get gitObsidianFoundMessage;

  /// No description provided for @gitObsidianFoundAction.
  ///
  /// In en, this message translates to:
  /// **'View Documentation'**
  String get gitObsidianFoundAction;

  /// No description provided for @githubIssueOauthTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect GitHub to Report Automatically'**
  String get githubIssueOauthTitle;

  /// No description provided for @githubIssueOauthMsg.
  ///
  /// In en, this message translates to:
  /// **'You need to connect your GitHub account to report bugs and track their progress.\nYou can reset this connection anytime in Global Settings.'**
  String get githubIssueOauthMsg;

  /// No description provided for @includeLogs.
  ///
  /// In en, this message translates to:
  /// **'Include Log File(s)'**
  String get includeLogs;

  /// No description provided for @issueReportTitleTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get issueReportTitleTitle;

  /// No description provided for @issueReportTitleDesc.
  ///
  /// In en, this message translates to:
  /// **'A few words summarizing the issue'**
  String get issueReportTitleDesc;

  /// No description provided for @issueReportDescTitle.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get issueReportDescTitle;

  /// No description provided for @issueReportDescDesc.
  ///
  /// In en, this message translates to:
  /// **'Explain what’s happening in more detail'**
  String get issueReportDescDesc;

  /// No description provided for @issueReportMinimalReproTitle.
  ///
  /// In en, this message translates to:
  /// **'Reproduction Steps'**
  String get issueReportMinimalReproTitle;

  /// No description provided for @issueReportMinimalReproDesc.
  ///
  /// In en, this message translates to:
  /// **'Describe the steps taken leading up to the error'**
  String get issueReportMinimalReproDesc;

  /// No description provided for @includeLogFiles.
  ///
  /// In en, this message translates to:
  /// **'Include Log File(s)'**
  String get includeLogFiles;

  /// No description provided for @includeLogFilesDescription.
  ///
  /// In en, this message translates to:
  /// **'Including log files with your bug report is strongly recommended as they can greatly speed up diagnosing the root cause. \nIf you choose to disable \"Include log file(s)\", please copy and paste the relevant log excerpts into your report so we can reproduce the issue. You can review logs before sending by using the eye icon to confirm there’s nothing sensitive. \n\nIncluding logs is optional, not mandatory.'**
  String get includeLogFilesDescription;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @issueReportSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Issue Reported Successfully'**
  String get issueReportSuccessTitle;

  /// No description provided for @issueReportSuccessMsg.
  ///
  /// In en, this message translates to:
  /// **'Your issue has been reported. Bookmark this page to track progress and respond to messages. \n\nPlease avoid creating duplicate issues, as that makes resolution harder. \n\nIssues with no activity for 7 days are automatically closed.'**
  String get issueReportSuccessMsg;

  /// No description provided for @trackIssue.
  ///
  /// In en, this message translates to:
  /// **'Track Issue & Respond to Messages'**
  String get trackIssue;

  /// No description provided for @issueDuplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'Already Reported'**
  String get issueDuplicateTitle;

  /// No description provided for @issueDuplicateMsg.
  ///
  /// In en, this message translates to:
  /// **'This bug has already been reported and is being tracked in an open issue. \n\nOpen the issue to follow progress, or send your report as a message there so it reaches us without creating a duplicate.'**
  String get issueDuplicateMsg;

  /// No description provided for @viewIssue.
  ///
  /// In en, this message translates to:
  /// **'View Issue'**
  String get viewIssue;

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send As Message'**
  String get sendMessage;

  /// No description provided for @issueCommentSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Message Sent'**
  String get issueCommentSuccessTitle;

  /// No description provided for @issueCommentSuccessMsg.
  ///
  /// In en, this message translates to:
  /// **'Your report has been added to the existing issue. Bookmark this page to track progress and respond to messages. \n\nIssues with no activity for 7 days are automatically closed.'**
  String get issueCommentSuccessMsg;

  /// No description provided for @issueCommentFailedMsg.
  ///
  /// In en, this message translates to:
  /// **'Your message couldn’t be sent. Please check your connection and try again.'**
  String get issueCommentFailedMsg;

  /// No description provided for @issueReportFailedMsg.
  ///
  /// In en, this message translates to:
  /// **'Your report couldn’t be sent. Please check your connection and try again.'**
  String get issueReportFailedMsg;

  /// No description provided for @createNewRepository.
  ///
  /// In en, this message translates to:
  /// **'Create New Repository'**
  String get createNewRepository;

  /// No description provided for @noGitRepoFoundMsg.
  ///
  /// In en, this message translates to:
  /// **'No git repository was found in the selected folder. Would you like to create a new one here?'**
  String get noGitRepoFoundMsg;

  /// No description provided for @remoteSetupLaterMsg.
  ///
  /// In en, this message translates to:
  /// **'This creates a local repository.\nAuthenticate and add a remote to enable sync.'**
  String get remoteSetupLaterMsg;

  /// No description provided for @noRemoteConfigured.
  ///
  /// In en, this message translates to:
  /// **'No remote configured'**
  String get noRemoteConfigured;

  /// No description provided for @createRemoteRepo.
  ///
  /// In en, this message translates to:
  /// **'Create Remote Repository'**
  String get createRemoteRepo;

  /// No description provided for @repoName.
  ///
  /// In en, this message translates to:
  /// **'Repository Name'**
  String get repoName;

  /// No description provided for @repoPublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get repoPublic;

  /// No description provided for @repoPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get repoPrivate;

  /// No description provided for @creatingRemoteRepo.
  ///
  /// In en, this message translates to:
  /// **'Creating remote repository...'**
  String get creatingRemoteRepo;

  /// No description provided for @remoteRepoCreated.
  ///
  /// In en, this message translates to:
  /// **'Remote repository created and linked as origin'**
  String get remoteRepoCreated;

  /// No description provided for @remoteRepoCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create remote repository'**
  String get remoteRepoCreateFailed;

  /// No description provided for @noRemoteDetectedMsg.
  ///
  /// In en, this message translates to:
  /// **'This repository has no remote configured. Would you like to create one?'**
  String get noRemoteDetectedMsg;

  /// No description provided for @createAndLinkRemote.
  ///
  /// In en, this message translates to:
  /// **'Create & Link Remote'**
  String get createAndLinkRemote;

  /// No description provided for @createLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Local Only'**
  String get createLocalOnly;

  /// No description provided for @initMainBranch.
  ///
  /// In en, this message translates to:
  /// **'Initialize main branch'**
  String get initMainBranch;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @githubScopedLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Step 1: Sign In to GitHub'**
  String get githubScopedLoginTitle;

  /// No description provided for @githubScopedLoginMsg.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be redirected to GitHub to sign in.\n\nLog in with the account that has access to your repositories, then authorize GitSync.'**
  String get githubScopedLoginMsg;

  /// No description provided for @githubScopedRepoTitle.
  ///
  /// In en, this message translates to:
  /// **'Step 2: Select Repositories'**
  String get githubScopedRepoTitle;

  /// No description provided for @githubScopedRepoMsg.
  ///
  /// In en, this message translates to:
  /// **'Choose which repositories GitSync can access.\n\nWhen finished, close the browser to return to the app.'**
  String get githubScopedRepoMsg;

  /// No description provided for @issueNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description provided'**
  String get issueNoDescription;

  /// No description provided for @issueCloseIssue.
  ///
  /// In en, this message translates to:
  /// **'Close Issue'**
  String get issueCloseIssue;

  /// No description provided for @issueReopenIssue.
  ///
  /// In en, this message translates to:
  /// **'Reopen Issue'**
  String get issueReopenIssue;

  /// No description provided for @issueAddReaction.
  ///
  /// In en, this message translates to:
  /// **'Add Reaction'**
  String get issueAddReaction;

  /// No description provided for @issueStateUpdated.
  ///
  /// In en, this message translates to:
  /// **'Issue state updated'**
  String get issueStateUpdated;

  /// No description provided for @issueCommentAdded.
  ///
  /// In en, this message translates to:
  /// **'Comment added'**
  String get issueCommentAdded;

  /// No description provided for @issueCommentFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to add comment'**
  String get issueCommentFailed;

  /// No description provided for @issueStateUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update issue state'**
  String get issueStateUpdateFailed;

  /// No description provided for @issueReactionFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update reaction'**
  String get issueReactionFailed;

  /// No description provided for @issuePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get issuePreview;

  /// No description provided for @issueWrite.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get issueWrite;

  /// No description provided for @issueEditSuccess.
  ///
  /// In en, this message translates to:
  /// **'Issue updated'**
  String get issueEditSuccess;

  /// No description provided for @issueEditFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update issue'**
  String get issueEditFailed;

  /// No description provided for @createIssue.
  ///
  /// In en, this message translates to:
  /// **'Create Issue'**
  String get createIssue;

  /// No description provided for @createIssueTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get createIssueTitle;

  /// No description provided for @createIssueTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Issue title'**
  String get createIssueTitleHint;

  /// No description provided for @createIssueBody.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get createIssueBody;

  /// No description provided for @createIssueBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the issue…'**
  String get createIssueBodyHint;

  /// No description provided for @createIssueSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit Issue'**
  String get createIssueSubmit;

  /// No description provided for @createIssueSuccess.
  ///
  /// In en, this message translates to:
  /// **'Issue created successfully'**
  String get createIssueSuccess;

  /// No description provided for @createIssueFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create issue'**
  String get createIssueFailed;

  /// No description provided for @createIssueBlankIssue.
  ///
  /// In en, this message translates to:
  /// **'Blank Issue'**
  String get createIssueBlankIssue;

  /// No description provided for @createIssueSelectTemplate.
  ///
  /// In en, this message translates to:
  /// **'Choose a template'**
  String get createIssueSelectTemplate;

  /// No description provided for @createPr.
  ///
  /// In en, this message translates to:
  /// **'Create Pull Request'**
  String get createPr;

  /// No description provided for @createPrTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get createPrTitle;

  /// No description provided for @createPrTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Pull request title'**
  String get createPrTitleHint;

  /// No description provided for @createPrBody.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get createPrBody;

  /// No description provided for @createPrBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your changes…'**
  String get createPrBodyHint;

  /// No description provided for @createPrSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create Pull Request'**
  String get createPrSubmit;

  /// No description provided for @createPrSuccess.
  ///
  /// In en, this message translates to:
  /// **'Pull request created'**
  String get createPrSuccess;

  /// No description provided for @createPrFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create pull request'**
  String get createPrFailed;

  /// No description provided for @createPrLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load branches and templates'**
  String get createPrLoadFailed;

  /// No description provided for @createPrBaseBranch.
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get createPrBaseBranch;

  /// No description provided for @createPrHeadBranch.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get createPrHeadBranch;

  /// No description provided for @createPrSelectBranch.
  ///
  /// In en, this message translates to:
  /// **'Select branch'**
  String get createPrSelectBranch;

  /// No description provided for @prNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description provided'**
  String get prNoDescription;

  /// No description provided for @prNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get prNoActivity;

  /// No description provided for @prCommits.
  ///
  /// In en, this message translates to:
  /// **'Commits'**
  String get prCommits;

  /// No description provided for @prCommitsNotFound.
  ///
  /// In en, this message translates to:
  /// **'No commits found'**
  String get prCommitsNotFound;

  /// No description provided for @prChecks.
  ///
  /// In en, this message translates to:
  /// **'Checks'**
  String get prChecks;

  /// No description provided for @prChecksNotFound.
  ///
  /// In en, this message translates to:
  /// **'No checks found'**
  String get prChecksNotFound;

  /// No description provided for @prFilesChangedNotFound.
  ///
  /// In en, this message translates to:
  /// **'No changed files found'**
  String get prFilesChangedNotFound;

  /// No description provided for @prApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get prApproved;

  /// No description provided for @prChangesRequested.
  ///
  /// In en, this message translates to:
  /// **'Changes Requested'**
  String get prChangesRequested;

  /// No description provided for @prNotFound.
  ///
  /// In en, this message translates to:
  /// **'Pull request not found'**
  String get prNotFound;

  /// No description provided for @prCommentAdded.
  ///
  /// In en, this message translates to:
  /// **'Comment added'**
  String get prCommentAdded;

  /// No description provided for @prCommentFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to add comment'**
  String get prCommentFailed;

  /// No description provided for @prReactionFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update reaction'**
  String get prReactionFailed;

  /// No description provided for @prMentionedInPr.
  ///
  /// In en, this message translates to:
  /// **'mentioned this in pull request'**
  String get prMentionedInPr;

  /// No description provided for @prMentionedInIssue.
  ///
  /// In en, this message translates to:
  /// **'mentioned this in issue'**
  String get prMentionedInIssue;

  /// No description provided for @prForcePushed.
  ///
  /// In en, this message translates to:
  /// **'force-pushed from {before} to {after}'**
  String prForcePushed(Object after, Object before);

  /// No description provided for @recentCommits.
  ///
  /// In en, this message translates to:
  /// **'Recent Commits'**
  String get recentCommits;

  /// No description provided for @commitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Commits'**
  String get commitsTitle;

  /// No description provided for @branchManagement.
  ///
  /// In en, this message translates to:
  /// **'Branch Management'**
  String get branchManagement;

  /// No description provided for @tabChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get tabChat;

  /// No description provided for @tabFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get tabFiles;

  /// No description provided for @noRepoSetup.
  ///
  /// In en, this message translates to:
  /// **'Set up a repository first'**
  String get noRepoSetup;

  /// No description provided for @enableAiFeatures.
  ///
  /// In en, this message translates to:
  /// **'Enable AI Features'**
  String get enableAiFeatures;

  /// No description provided for @hideAiFeatures.
  ///
  /// In en, this message translates to:
  /// **'Hide AI Features'**
  String get hideAiFeatures;

  /// No description provided for @hideAiFeaturesConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide AI Features?'**
  String get hideAiFeaturesConfirmTitle;

  /// No description provided for @hideAiFeaturesConfirmMsg.
  ///
  /// In en, this message translates to:
  /// **'This will remove the AI tab and all AI buttons throughout the app. You can re-enable AI features anytime from Global Settings.'**
  String get hideAiFeaturesConfirmMsg;

  /// No description provided for @aiSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Up AI'**
  String get aiSetupTitle;

  /// No description provided for @aiSetupMsg.
  ///
  /// In en, this message translates to:
  /// **'Configure an AI provider to use this feature. Go to AI settings?'**
  String get aiSetupMsg;

  /// No description provided for @aiAlwaysAllowSession.
  ///
  /// In en, this message translates to:
  /// **'Always allow this session'**
  String get aiAlwaysAllowSession;

  /// No description provided for @aiAllowAllEdits.
  ///
  /// In en, this message translates to:
  /// **'Allow all edits this session'**
  String get aiAllowAllEdits;

  /// No description provided for @aiRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Rate limited. Your chat is saved. Wait a moment, then send again to carry on.'**
  String get aiRateLimited;

  /// No description provided for @aiStopGeneratingMsg.
  ///
  /// In en, this message translates to:
  /// **'This will cancel the current response. Any partial output will be kept.'**
  String get aiStopGeneratingMsg;

  /// No description provided for @remotes.
  ///
  /// In en, this message translates to:
  /// **'Remotes'**
  String get remotes;

  /// No description provided for @remoteCountOne.
  ///
  /// In en, this message translates to:
  /// **'%s remote'**
  String get remoteCountOne;

  /// No description provided for @remoteCountMany.
  ///
  /// In en, this message translates to:
  /// **'%s remotes'**
  String get remoteCountMany;

  /// No description provided for @remoteSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap a remote to use it for sync. Use the menu to edit or remove it.'**
  String get remoteSheetSubtitle;

  /// No description provided for @remoteActions.
  ///
  /// In en, this message translates to:
  /// **'Remote actions'**
  String get remoteActions;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @editUrl.
  ///
  /// In en, this message translates to:
  /// **'Edit URL'**
  String get editUrl;

  /// No description provided for @openInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get openInBrowser;

  /// No description provided for @copyUrl.
  ///
  /// In en, this message translates to:
  /// **'Copy URL'**
  String get copyUrl;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @removeRemote.
  ///
  /// In en, this message translates to:
  /// **'Remove remote'**
  String get removeRemote;

  /// No description provided for @removeRemoteDescription.
  ///
  /// In en, this message translates to:
  /// **'Remove \"%s\" from this repository?'**
  String get removeRemoteDescription;

  /// No description provided for @removeRemoteNote.
  ///
  /// In en, this message translates to:
  /// **'This only removes the remote from your local repository. Nothing is deleted on the remote host.'**
  String get removeRemoteNote;

  /// No description provided for @editRemoteUrl.
  ///
  /// In en, this message translates to:
  /// **'Edit remote URL'**
  String get editRemoteUrl;

  /// No description provided for @setRemoteUrlDescription.
  ///
  /// In en, this message translates to:
  /// **'Update the URL for \"%s\".'**
  String get setRemoteUrlDescription;

  /// No description provided for @renameRemoteDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose a new name for \"%s\".'**
  String get renameRemoteDescription;

  /// No description provided for @remoteNameExists.
  ///
  /// In en, this message translates to:
  /// **'A remote named \"%s\" already exists.'**
  String get remoteNameExists;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @remoteNameHint.
  ///
  /// In en, this message translates to:
  /// **'upstream'**
  String get remoteNameHint;

  /// No description provided for @remoteUrlHint.
  ///
  /// In en, this message translates to:
  /// **'https://github.com/…'**
  String get remoteUrlHint;

  /// No description provided for @addRemoteDescription.
  ///
  /// In en, this message translates to:
  /// **'Add another remote to push to or pull from.'**
  String get addRemoteDescription;

  /// No description provided for @addedAndSelectedRemote.
  ///
  /// In en, this message translates to:
  /// **'Added and selected \"%s\"'**
  String get addedAndSelectedRemote;

  /// No description provided for @updatedRemoteUrl.
  ///
  /// In en, this message translates to:
  /// **'Updated \"%s\" URL'**
  String get updatedRemoteUrl;

  /// No description provided for @renamedTo.
  ///
  /// In en, this message translates to:
  /// **'Renamed to \"%s\"'**
  String get renamedTo;

  /// No description provided for @removedRemote.
  ///
  /// In en, this message translates to:
  /// **'Removed \"%s\"'**
  String get removedRemote;

  /// No description provided for @urlCopied.
  ///
  /// In en, this message translates to:
  /// **'URL copied'**
  String get urlCopied;

  /// No description provided for @openingInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Opening in browser'**
  String get openingInBrowser;

  /// No description provided for @authScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Auth'**
  String get authScreenTitle;

  /// No description provided for @addSignIn.
  ///
  /// In en, this message translates to:
  /// **'Add sign-in'**
  String get addSignIn;

  /// No description provided for @signInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get signInAgain;

  /// No description provided for @signedInAgain.
  ///
  /// In en, this message translates to:
  /// **'Signed in again'**
  String get signedInAgain;

  /// No description provided for @signedInAgainUpdated.
  ///
  /// In en, this message translates to:
  /// **'Signed in again · updated for %s repositories'**
  String get signedInAgainUpdated;

  /// No description provided for @chooseSignInForRepo.
  ///
  /// In en, this message translates to:
  /// **'Choose a sign-in for this repository, or add a new one.'**
  String get chooseSignInForRepo;

  /// No description provided for @noSavedSignIns.
  ///
  /// In en, this message translates to:
  /// **'No saved sign-ins yet.'**
  String get noSavedSignIns;

  /// No description provided for @notUsed.
  ///
  /// In en, this message translates to:
  /// **'Not used'**
  String get notUsed;

  /// No description provided for @renamedSignIn.
  ///
  /// In en, this message translates to:
  /// **'Renamed to %s'**
  String get renamedSignIn;

  /// No description provided for @deletedSignIn.
  ///
  /// In en, this message translates to:
  /// **'Deleted %s'**
  String get deletedSignIn;

  /// No description provided for @renameSignIn.
  ///
  /// In en, this message translates to:
  /// **'Rename sign-in'**
  String get renameSignIn;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileName;

  /// No description provided for @renameSignInHelper.
  ///
  /// In en, this message translates to:
  /// **'Only changes how it appears in GitSync.'**
  String get renameSignInHelper;

  /// No description provided for @deleteSignIn.
  ///
  /// In en, this message translates to:
  /// **'Delete sign-in'**
  String get deleteSignIn;

  /// No description provided for @deleteSignInDescription.
  ///
  /// In en, this message translates to:
  /// **'Delete \"%s\" from this device?'**
  String get deleteSignInDescription;

  /// No description provided for @deleteSignInUnused.
  ///
  /// In en, this message translates to:
  /// **'No repositories use it.'**
  String get deleteSignInUnused;

  /// No description provided for @deleteSignInUsed.
  ///
  /// In en, this message translates to:
  /// **'%s uses it and will need to sign in again before syncing.'**
  String get deleteSignInUsed;

  /// No description provided for @deleteSignInUsedPlural.
  ///
  /// In en, this message translates to:
  /// **'%s use it and will need to sign in again before syncing.'**
  String get deleteSignInUsedPlural;

  /// No description provided for @useForAllRemotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Use for all remotes?'**
  String get useForAllRemotesTitle;

  /// No description provided for @useForAllRemotesDescription.
  ///
  /// In en, this message translates to:
  /// **'Use %s for every remote in this repository, or only %s?'**
  String get useForAllRemotesDescription;

  /// No description provided for @onlyRemote.
  ///
  /// In en, this message translates to:
  /// **'Only %s'**
  String get onlyRemote;

  /// No description provided for @allRemotes.
  ///
  /// In en, this message translates to:
  /// **'All remotes'**
  String get allRemotes;

  /// No description provided for @authDetailAllRepos.
  ///
  /// In en, this message translates to:
  /// **'All repos'**
  String get authDetailAllRepos;

  /// No description provided for @authDetailSelectedRepos.
  ///
  /// In en, this message translates to:
  /// **'Selected repos'**
  String get authDetailSelectedRepos;

  /// No description provided for @authDetailAnySsh.
  ///
  /// In en, this message translates to:
  /// **'Any SSH remote'**
  String get authDetailAnySsh;

  /// No description provided for @authDetailHttps.
  ///
  /// In en, this message translates to:
  /// **'HTTPS remote'**
  String get authDetailHttps;

  /// No description provided for @commitSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Commits'**
  String get commitSectionTitle;

  /// No description provided for @authorTitle.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get authorTitle;

  /// No description provided for @authorSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Used to identify you in commit history'**
  String get authorSheetSubtitle;

  /// No description provided for @syncMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync message'**
  String get syncMessageTitle;

  /// No description provided for @syncMessageSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Commit message used when GitSync syncs changes'**
  String get syncMessageSheetSubtitle;

  /// No description provided for @syncMessageHelper.
  ///
  /// In en, this message translates to:
  /// **'Use %s for the date and time'**
  String get syncMessageHelper;

  /// No description provided for @syncMessageTimeFormatHelper.
  ///
  /// In en, this message translates to:
  /// **'Uses standard datetime formatting syntax'**
  String get syncMessageTimeFormatHelper;

  /// No description provided for @defaultAuthorTitle.
  ///
  /// In en, this message translates to:
  /// **'Default author'**
  String get defaultAuthorTitle;

  /// No description provided for @defaultSyncMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Default sync message'**
  String get defaultSyncMessageTitle;

  /// No description provided for @commitSigningTitle.
  ///
  /// In en, this message translates to:
  /// **'Commit signing'**
  String get commitSigningTitle;

  /// No description provided for @commitSigningSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign commits to verify your identity'**
  String get commitSigningSheetSubtitle;

  /// No description provided for @keyImportedDescription.
  ///
  /// In en, this message translates to:
  /// **'Commits are signed with this key'**
  String get keyImportedDescription;

  /// No description provided for @authKeySigningDescription.
  ///
  /// In en, this message translates to:
  /// **'Using your SSH auth key for commit signing'**
  String get authKeySigningDescription;

  /// No description provided for @noKeyImported.
  ///
  /// In en, this message translates to:
  /// **'No key imported'**
  String get noKeyImported;

  /// No description provided for @authKeyInUse.
  ///
  /// In en, this message translates to:
  /// **'Auth key in use'**
  String get authKeyInUse;

  /// No description provided for @statusOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get statusOn;

  /// No description provided for @statusOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get statusOff;

  /// No description provided for @importMode.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importMode;

  /// No description provided for @generateMode.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get generateMode;

  /// No description provided for @generateSigningKey.
  ///
  /// In en, this message translates to:
  /// **'Generate & upload'**
  String get generateSigningKey;

  /// No description provided for @replaceKey.
  ///
  /// In en, this message translates to:
  /// **'Replace key'**
  String get replaceKey;

  /// No description provided for @signingKeyGeneratedUploaded.
  ///
  /// In en, this message translates to:
  /// **'Signing key generated and uploaded'**
  String get signingKeyGeneratedUploaded;

  /// No description provided for @signingKeyUploadUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Choose an OAuth sign-in to upload a signing key'**
  String get signingKeyUploadUnavailable;

  /// No description provided for @signingKeyUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not upload the signing key'**
  String get signingKeyUploadFailed;

  /// No description provided for @permissionsRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Additional permissions required'**
  String get permissionsRequiredTitle;

  /// No description provided for @permissionsRequiredDescription.
  ///
  /// In en, this message translates to:
  /// **'This sign-in was created with an older version of GitSync. Reauthorize it to grant the permissions this feature needs.'**
  String get permissionsRequiredDescription;

  /// No description provided for @requiredPermissionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Required permissions'**
  String get requiredPermissionsLabel;

  /// No description provided for @reauthorize.
  ///
  /// In en, this message translates to:
  /// **'Reauthorize'**
  String get reauthorize;

  /// No description provided for @generateKeyDescription.
  ///
  /// In en, this message translates to:
  /// **'Generate a new Ed25519 SSH key on this device and add it to %s for commit signing'**
  String get generateKeyDescription;

  /// No description provided for @generateKeyPassphraseHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for no passphrase'**
  String get generateKeyPassphraseHint;

  /// No description provided for @authKeyToggleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign commits with your SSH auth key. Supports Ed25519, ECDSA, and RSA.'**
  String get authKeyToggleSubtitle;

  /// No description provided for @commitSigningKeyTypes.
  ///
  /// In en, this message translates to:
  /// **'OpenSSH private key. Supports Ed25519, ECDSA, and RSA. Passphrase is optional. PEM, DSA, and FIDO security keys are not supported.'**
  String get commitSigningKeyTypes;

  /// No description provided for @oauthFeaturesSection.
  ///
  /// In en, this message translates to:
  /// **'OAuth features'**
  String get oauthFeaturesSection;

  /// No description provided for @postFooterTitle.
  ///
  /// In en, this message translates to:
  /// **'Post footer'**
  String get postFooterTitle;

  /// No description provided for @postFooterSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Appended to issues, comments, and pull requests you create'**
  String get postFooterSheetSubtitle;

  /// No description provided for @postFooterHint.
  ///
  /// In en, this message translates to:
  /// **'Add text to append…'**
  String get postFooterHint;

  /// No description provided for @filesSection.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get filesSection;

  /// No description provided for @gitIgnoreExcludeTitle.
  ///
  /// In en, this message translates to:
  /// **'.gitignore & exclude'**
  String get gitIgnoreExcludeTitle;

  /// No description provided for @noPatterns.
  ///
  /// In en, this message translates to:
  /// **'No patterns'**
  String get noPatterns;

  /// No description provided for @patternCountOne.
  ///
  /// In en, this message translates to:
  /// **'%s pattern'**
  String get patternCountOne;

  /// No description provided for @patternCountMany.
  ///
  /// In en, this message translates to:
  /// **'%s patterns'**
  String get patternCountMany;

  /// No description provided for @ignoreFilesSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Files or folders to ignore for this repository'**
  String get ignoreFilesSheetSubtitle;

  /// No description provided for @ignoreAllDevicesDescription.
  ///
  /// In en, this message translates to:
  /// **'Files or folders to ignore on all devices'**
  String get ignoreAllDevicesDescription;

  /// No description provided for @ignoreThisDeviceDescription.
  ///
  /// In en, this message translates to:
  /// **'Files or folders to ignore on this device'**
  String get ignoreThisDeviceDescription;

  /// No description provided for @openInEditor.
  ///
  /// In en, this message translates to:
  /// **'Open in editor'**
  String get openInEditor;

  /// No description provided for @fileContentsHint.
  ///
  /// In en, this message translates to:
  /// **'Enter file contents…'**
  String get fileContentsHint;

  /// No description provided for @untrackAllDescription.
  ///
  /// In en, this message translates to:
  /// **'Stop tracking files, keep them on disk'**
  String get untrackAllDescription;

  /// No description provided for @untrackAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Untrack all files'**
  String get untrackAllTitle;

  /// No description provided for @untrackAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Stop tracking all files in this repository?'**
  String get untrackAllConfirm;

  /// No description provided for @untrackAllNote.
  ///
  /// In en, this message translates to:
  /// **'Files stay on disk, but Git will stop tracking them until you add them again.'**
  String get untrackAllNote;

  /// No description provided for @untrackedAllFiles.
  ///
  /// In en, this message translates to:
  /// **'Untracked all files'**
  String get untrackedAllFiles;

  /// No description provided for @connectionSection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get connectionSection;

  /// No description provided for @logsTitle.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get logsTitle;

  /// No description provided for @newer.
  ///
  /// In en, this message translates to:
  /// **'Newer'**
  String get newer;

  /// No description provided for @older.
  ///
  /// In en, this message translates to:
  /// **'Older'**
  String get older;

  /// No description provided for @logLevelErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get logLevelErrors;

  /// No description provided for @logLevelWarnings.
  ///
  /// In en, this message translates to:
  /// **'Warnings'**
  String get logLevelWarnings;

  /// No description provided for @logLevelInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get logLevelInfo;

  /// No description provided for @logLevelRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get logLevelRoutine;

  /// No description provided for @logLevelDebug.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get logLevelDebug;

  /// No description provided for @noLogEntries.
  ///
  /// In en, this message translates to:
  /// **'No log entries'**
  String get noLogEntries;

  /// No description provided for @noMatchingLogEntries.
  ///
  /// In en, this message translates to:
  /// **'No log entries match the current filters'**
  String get noMatchingLogEntries;

  /// No description provided for @queueLabel.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get queueLabel;

  /// No description provided for @queueRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get queueRunning;

  /// No description provided for @queueQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get queueQueued;

  /// No description provided for @thisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get thisDevice;

  /// No description provided for @copyDeviceInfo.
  ///
  /// In en, this message translates to:
  /// **'Copy device info'**
  String get copyDeviceInfo;

  /// No description provided for @deviceInfoCopied.
  ///
  /// In en, this message translates to:
  /// **'Device info copied'**
  String get deviceInfoCopied;

  /// No description provided for @manualOnly.
  ///
  /// In en, this message translates to:
  /// **'Manual only'**
  String get manualOnly;

  /// No description provided for @scheduledEvery.
  ///
  /// In en, this message translates to:
  /// **'Every %s'**
  String get scheduledEvery;

  /// No description provided for @queueEmpty.
  ///
  /// In en, this message translates to:
  /// **'Queue empty'**
  String get queueEmpty;

  /// No description provided for @jumpToNextError.
  ///
  /// In en, this message translates to:
  /// **'Jump to next error'**
  String get jumpToNextError;

  /// No description provided for @prs.
  ///
  /// In en, this message translates to:
  /// **'PRs'**
  String get prs;

  /// No description provided for @mine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get mine;

  /// No description provided for @searchPullRequests.
  ///
  /// In en, this message translates to:
  /// **'Search pull requests…'**
  String get searchPullRequests;

  /// No description provided for @searchFilterAuthor.
  ///
  /// In en, this message translates to:
  /// **'Filter by author'**
  String get searchFilterAuthor;

  /// No description provided for @searchFilterAssignee.
  ///
  /// In en, this message translates to:
  /// **'Filter by assignee'**
  String get searchFilterAssignee;

  /// No description provided for @searchFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Filter by label'**
  String get searchFilterLabel;

  /// No description provided for @searchFilterState.
  ///
  /// In en, this message translates to:
  /// **'Filter by state'**
  String get searchFilterState;

  /// No description provided for @searchFilterReview.
  ///
  /// In en, this message translates to:
  /// **'Filter by review status'**
  String get searchFilterReview;

  /// No description provided for @searchFilterReviewRequested.
  ///
  /// In en, this message translates to:
  /// **'Filter by reviewer'**
  String get searchFilterReviewRequested;

  /// No description provided for @searchFilterMilestone.
  ///
  /// In en, this message translates to:
  /// **'Filter by milestone'**
  String get searchFilterMilestone;

  /// No description provided for @searchFilterWithout.
  ///
  /// In en, this message translates to:
  /// **'Filter with no value'**
  String get searchFilterWithout;

  /// No description provided for @oauthFeaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'OAuth Features'**
  String get oauthFeaturesTitle;

  /// No description provided for @newLabel.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newLabel;

  /// No description provided for @prChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get prChat;

  /// No description provided for @prCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Leave a comment…'**
  String get prCommentHint;

  /// No description provided for @prWantsToMerge.
  ///
  /// In en, this message translates to:
  /// **'%s wants to merge %s commits, %s'**
  String get prWantsToMerge;

  /// No description provided for @prMergedBy.
  ///
  /// In en, this message translates to:
  /// **'%s merged %s commits, %s'**
  String get prMergedBy;

  /// No description provided for @prClosedBy.
  ///
  /// In en, this message translates to:
  /// **'%s closed this pull request, %s'**
  String get prClosedBy;

  /// No description provided for @prChecksCount.
  ///
  /// In en, this message translates to:
  /// **'%s/%s checks'**
  String get prChecksCount;

  /// No description provided for @prNoReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews'**
  String get prNoReviews;

  /// No description provided for @prReviewRequired.
  ///
  /// In en, this message translates to:
  /// **'Review required'**
  String get prReviewRequired;

  /// No description provided for @prNoConflicts.
  ///
  /// In en, this message translates to:
  /// **'No conflicts'**
  String get prNoConflicts;

  /// No description provided for @prHasConflicts.
  ///
  /// In en, this message translates to:
  /// **'Conflicts'**
  String get prHasConflicts;

  /// No description provided for @prUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get prUnknown;

  /// No description provided for @prMerged.
  ///
  /// In en, this message translates to:
  /// **'Merged'**
  String get prMerged;

  /// No description provided for @prClose.
  ///
  /// In en, this message translates to:
  /// **'Close pull request'**
  String get prClose;

  /// No description provided for @prReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen pull request'**
  String get prReopen;

  /// No description provided for @prEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit pull request'**
  String get prEdit;

  /// No description provided for @prReadyForReview.
  ///
  /// In en, this message translates to:
  /// **'Ready for review'**
  String get prReadyForReview;

  /// No description provided for @prConvertToDraft.
  ///
  /// In en, this message translates to:
  /// **'Convert to draft'**
  String get prConvertToDraft;

  /// No description provided for @prMergedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Pull request merged'**
  String get prMergedSuccess;

  /// No description provided for @prMergeFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to merge pull request'**
  String get prMergeFailed;

  /// No description provided for @prClosedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Pull request closed'**
  String get prClosedSuccess;

  /// No description provided for @prReopenedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Pull request reopened'**
  String get prReopenedSuccess;

  /// No description provided for @prUpdated.
  ///
  /// In en, this message translates to:
  /// **'Pull request updated'**
  String get prUpdated;

  /// No description provided for @prUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update pull request'**
  String get prUpdateFailed;

  /// No description provided for @prReadySuccess.
  ///
  /// In en, this message translates to:
  /// **'Marked ready for review'**
  String get prReadySuccess;

  /// No description provided for @prDraftSuccess.
  ///
  /// In en, this message translates to:
  /// **'Converted to draft'**
  String get prDraftSuccess;

  /// No description provided for @prDraftFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update draft status'**
  String get prDraftFailed;

  /// No description provided for @prMergeCommit.
  ///
  /// In en, this message translates to:
  /// **'Merge commit'**
  String get prMergeCommit;

  /// No description provided for @prSquashAndMerge.
  ///
  /// In en, this message translates to:
  /// **'Squash and merge'**
  String get prSquashAndMerge;

  /// No description provided for @prRebaseAndMerge.
  ///
  /// In en, this message translates to:
  /// **'Rebase and merge'**
  String get prRebaseAndMerge;

  /// No description provided for @prMergeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Merge pull request %s?'**
  String get prMergeConfirm;

  /// No description provided for @prApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get prApprove;

  /// No description provided for @prRequestChanges.
  ///
  /// In en, this message translates to:
  /// **'Request changes'**
  String get prRequestChanges;

  /// No description provided for @prReviewSuccess.
  ///
  /// In en, this message translates to:
  /// **'Review submitted'**
  String get prReviewSuccess;

  /// No description provided for @prReviewFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit review'**
  String get prReviewFailed;

  /// No description provided for @prReviewBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Leave a review comment…'**
  String get prReviewBodyHint;

  /// No description provided for @prApprovedChanges.
  ///
  /// In en, this message translates to:
  /// **'approved these changes'**
  String get prApprovedChanges;

  /// No description provided for @prRequestedChangesEvent.
  ///
  /// In en, this message translates to:
  /// **'requested changes'**
  String get prRequestedChangesEvent;

  /// No description provided for @prReviewCommented.
  ///
  /// In en, this message translates to:
  /// **'left a review comment'**
  String get prReviewCommented;

  /// No description provided for @prReviewedChanges.
  ///
  /// In en, this message translates to:
  /// **'reviewed these changes'**
  String get prReviewedChanges;

  /// No description provided for @prLabeledEvent.
  ///
  /// In en, this message translates to:
  /// **'added the %s label'**
  String get prLabeledEvent;

  /// No description provided for @prCreateDraft.
  ///
  /// In en, this message translates to:
  /// **'Create as draft'**
  String get prCreateDraft;

  /// No description provided for @defaultBranch.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultBranch;

  /// No description provided for @linked.
  ///
  /// In en, this message translates to:
  /// **'Linked'**
  String get linked;

  /// No description provided for @issueEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit issue'**
  String get issueEdit;

  /// No description provided for @issueOpenedMeta.
  ///
  /// In en, this message translates to:
  /// **'%s opened this %s, %s comments'**
  String get issueOpenedMeta;

  /// No description provided for @issueClosedMeta.
  ///
  /// In en, this message translates to:
  /// **'%s closed this %s'**
  String get issueClosedMeta;

  /// No description provided for @issueEventClosed.
  ///
  /// In en, this message translates to:
  /// **'closed this issue'**
  String get issueEventClosed;

  /// No description provided for @issueEventReopened.
  ///
  /// In en, this message translates to:
  /// **'reopened this issue'**
  String get issueEventReopened;

  /// No description provided for @searchIssues.
  ///
  /// In en, this message translates to:
  /// **'Search issues…'**
  String get searchIssues;

  /// No description provided for @actionRunTitle.
  ///
  /// In en, this message translates to:
  /// **'Run #%s'**
  String get actionRunTitle;

  /// No description provided for @actionRunMeta.
  ///
  /// In en, this message translates to:
  /// **'%s by %s, %s'**
  String get actionRunMeta;

  /// No description provided for @actionDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get actionDuration;

  /// No description provided for @actionJobsComplete.
  ///
  /// In en, this message translates to:
  /// **'%s of %s complete'**
  String get actionJobsComplete;

  /// No description provided for @actionWorkflow.
  ///
  /// In en, this message translates to:
  /// **'Workflow'**
  String get actionWorkflow;

  /// No description provided for @actionCancelRun.
  ///
  /// In en, this message translates to:
  /// **'Cancel run'**
  String get actionCancelRun;

  /// No description provided for @actionRerunFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to re-run'**
  String get actionRerunFailed;

  /// No description provided for @actionRerunAll.
  ///
  /// In en, this message translates to:
  /// **'Re-run all'**
  String get actionRerunAll;

  /// No description provided for @actionRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get actionRunning;

  /// No description provided for @actionPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get actionPending;

  /// No description provided for @actionCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get actionCancelled;

  /// No description provided for @actionSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get actionSkipped;

  /// No description provided for @actionCancelSuccess.
  ///
  /// In en, this message translates to:
  /// **'Run cancelled'**
  String get actionCancelSuccess;

  /// No description provided for @actionCancelFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to cancel run'**
  String get actionCancelFailed;

  /// No description provided for @actionRerunSuccess.
  ///
  /// In en, this message translates to:
  /// **'Re-run requested'**
  String get actionRerunSuccess;

  /// No description provided for @searchActions.
  ///
  /// In en, this message translates to:
  /// **'Search actions…'**
  String get searchActions;

  /// No description provided for @release.
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get release;

  /// No description provided for @latest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get latest;

  /// No description provided for @editRelease.
  ///
  /// In en, this message translates to:
  /// **'Edit Release'**
  String get editRelease;

  /// No description provided for @releaseDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete release'**
  String get releaseDelete;

  /// No description provided for @releaseDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete release \"%s\"?'**
  String get releaseDeleteConfirm;

  /// No description provided for @releaseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Release deleted'**
  String get releaseDeleted;

  /// No description provided for @releaseDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete release'**
  String get releaseDeleteFailed;

  /// No description provided for @releaseMeta.
  ///
  /// In en, this message translates to:
  /// **'%s released this %s'**
  String get releaseMeta;

  /// No description provided for @releaseDownloads.
  ///
  /// In en, this message translates to:
  /// **'%s downloads'**
  String get releaseDownloads;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get sourceCode;

  /// No description provided for @createRelease.
  ///
  /// In en, this message translates to:
  /// **'Create Release'**
  String get createRelease;

  /// No description provided for @createReleaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create release'**
  String get createReleaseFailed;

  /// No description provided for @releaseCreated.
  ///
  /// In en, this message translates to:
  /// **'Release created'**
  String get releaseCreated;

  /// No description provided for @releaseUpdated.
  ///
  /// In en, this message translates to:
  /// **'Release updated'**
  String get releaseUpdated;

  /// No description provided for @releaseUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update release'**
  String get releaseUpdateFailed;

  /// No description provided for @releaseTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get releaseTag;

  /// No description provided for @releaseTagHint.
  ///
  /// In en, this message translates to:
  /// **'v1.0.0'**
  String get releaseTagHint;

  /// No description provided for @releaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get releaseTitle;

  /// No description provided for @releaseTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Release title'**
  String get releaseTitleHint;

  /// No description provided for @releaseNotes.
  ///
  /// In en, this message translates to:
  /// **'Release notes'**
  String get releaseNotes;

  /// No description provided for @releaseNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Describe this release…'**
  String get releaseNotesHint;

  /// No description provided for @searchReleases.
  ///
  /// In en, this message translates to:
  /// **'Search releases…'**
  String get searchReleases;

  /// No description provided for @createTag.
  ///
  /// In en, this message translates to:
  /// **'Create Tag'**
  String get createTag;

  /// No description provided for @tagCreated.
  ///
  /// In en, this message translates to:
  /// **'Tag created'**
  String get tagCreated;

  /// No description provided for @tagCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create tag'**
  String get tagCreateFailed;

  /// No description provided for @tagPushed.
  ///
  /// In en, this message translates to:
  /// **'Tag pushed'**
  String get tagPushed;

  /// No description provided for @tagPushFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to push tag'**
  String get tagPushFailed;

  /// No description provided for @tagDeleted.
  ///
  /// In en, this message translates to:
  /// **'Tag deleted'**
  String get tagDeleted;

  /// No description provided for @tagDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete tag'**
  String get tagDeleteFailed;

  /// No description provided for @tagDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete tag'**
  String get tagDelete;

  /// No description provided for @tagDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete tag \"%s\"?'**
  String get tagDeleteConfirm;

  /// No description provided for @pushTag.
  ///
  /// In en, this message translates to:
  /// **'Push tag'**
  String get pushTag;

  /// No description provided for @viewCommit.
  ///
  /// In en, this message translates to:
  /// **'View commit'**
  String get viewCommit;

  /// No description provided for @taggedBy.
  ///
  /// In en, this message translates to:
  /// **'Tagged by %s, %s'**
  String get taggedBy;

  /// No description provided for @searchTags.
  ///
  /// In en, this message translates to:
  /// **'Search tags…'**
  String get searchTags;

  /// No description provided for @tagTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get tagTarget;

  /// No description provided for @searchTagTarget.
  ///
  /// In en, this message translates to:
  /// **'Search branches or commits…'**
  String get searchTagTarget;

  /// No description provided for @useCommitSha.
  ///
  /// In en, this message translates to:
  /// **'Use commit %s'**
  String get useCommitSha;

  /// No description provided for @actionRerunFailedLabel.
  ///
  /// In en, this message translates to:
  /// **'Re-run failed'**
  String get actionRerunFailedLabel;

  /// No description provided for @uiGuideStepProgress.
  ///
  /// In en, this message translates to:
  /// **'%s / %s'**
  String get uiGuideStepProgress;

  /// No description provided for @uiGuideSkipTour.
  ///
  /// In en, this message translates to:
  /// **'Skip tour'**
  String get uiGuideSkipTour;

  /// No description provided for @uiGuideTopBarTag.
  ///
  /// In en, this message translates to:
  /// **'TOP BAR'**
  String get uiGuideTopBarTag;

  /// No description provided for @uiGuideTopBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Top bar and sidebar'**
  String get uiGuideTopBarTitle;

  /// No description provided for @uiGuideTopBarBody.
  ///
  /// In en, this message translates to:
  /// **'Ring shows sync progress, errors and logs. Repo pill opens the sidebar with repos, App Settings and Help.'**
  String get uiGuideTopBarBody;

  /// No description provided for @uiGuideHistoryTag.
  ///
  /// In en, this message translates to:
  /// **'HISTORY'**
  String get uiGuideHistoryTag;

  /// No description provided for @uiGuideHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent commits'**
  String get uiGuideHistoryTitle;

  /// No description provided for @uiGuideHistoryPointChanges.
  ///
  /// In en, this message translates to:
  /// **'Tap for changes. Hold for actions. Conflicts appear inline.'**
  String get uiGuideHistoryPointChanges;

  /// No description provided for @uiGuideHistoryPointViews.
  ///
  /// In en, this message translates to:
  /// **'Icons open the graph view, expanded view and commit selection.'**
  String get uiGuideHistoryPointViews;

  /// No description provided for @uiGuideBranchesTag.
  ///
  /// In en, this message translates to:
  /// **'BRANCHES'**
  String get uiGuideBranchesTag;

  /// No description provided for @uiGuideBranchesTitle.
  ///
  /// In en, this message translates to:
  /// **'Branches and worktrees'**
  String get uiGuideBranchesTitle;

  /// No description provided for @uiGuideBranchesPointSwitch.
  ///
  /// In en, this message translates to:
  /// **'Tap a branch to switch, create, rename or delete.'**
  String get uiGuideBranchesPointSwitch;

  /// No description provided for @uiGuideBranchesPointStashes.
  ///
  /// In en, this message translates to:
  /// **'Stashes and worktrees sit beside it.'**
  String get uiGuideBranchesPointStashes;

  /// No description provided for @uiGuideSyncTag.
  ///
  /// In en, this message translates to:
  /// **'SYNC'**
  String get uiGuideSyncTag;

  /// No description provided for @uiGuideSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync controls'**
  String get uiGuideSyncTitle;

  /// No description provided for @uiGuideSyncBody.
  ///
  /// In en, this message translates to:
  /// **'Sync now or use the menu. Gear opens repository settings, including sync options. Bell sets alerts.'**
  String get uiGuideSyncBody;

  /// No description provided for @uiGuideRepoTag.
  ///
  /// In en, this message translates to:
  /// **'REPOSITORY'**
  String get uiGuideRepoTag;

  /// No description provided for @uiGuideRepoTitle.
  ///
  /// In en, this message translates to:
  /// **'Repository card'**
  String get uiGuideRepoTitle;

  /// No description provided for @uiGuideRepoBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to edit auth, directory, remotes and sync. Filters, submodules and hooks sit above.'**
  String get uiGuideRepoBody;

  /// No description provided for @uiGuideRemoteTag.
  ///
  /// In en, this message translates to:
  /// **'REMOTE FEATURES'**
  String get uiGuideRemoteTag;

  /// No description provided for @uiGuideRemoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Remote features'**
  String get uiGuideRemoteTitle;

  /// No description provided for @uiGuideRemoteBody.
  ///
  /// In en, this message translates to:
  /// **'Issues, PRs, releases and more when signed in.'**
  String get uiGuideRemoteBody;

  /// No description provided for @uiGuideNavigationTag.
  ///
  /// In en, this message translates to:
  /// **'NAVIGATION'**
  String get uiGuideNavigationTag;

  /// No description provided for @uiGuideNavigationWithAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat, Home and Files'**
  String get uiGuideNavigationWithAiTitle;

  /// No description provided for @uiGuideNavigationTitle.
  ///
  /// In en, this message translates to:
  /// **'Home and Files'**
  String get uiGuideNavigationTitle;

  /// No description provided for @uiGuideNavigationWithAiBody.
  ///
  /// In en, this message translates to:
  /// **'Chat, Home, browse and edit files.'**
  String get uiGuideNavigationWithAiBody;

  /// No description provided for @uiGuideNavigationBody.
  ///
  /// In en, this message translates to:
  /// **'Switch between Home and Files to browse and edit your repository.'**
  String get uiGuideNavigationBody;

  /// No description provided for @uiGuideAppSettingsTag.
  ///
  /// In en, this message translates to:
  /// **'APP SETTINGS'**
  String get uiGuideAppSettingsTag;

  /// No description provided for @uiGuideAppSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Replay this guide anytime'**
  String get uiGuideAppSettingsTitle;

  /// No description provided for @uiGuideAppSettingsBody.
  ///
  /// In en, this message translates to:
  /// **'Find UI Guide in App Settings to replay this tour.'**
  String get uiGuideAppSettingsBody;

  /// No description provided for @firstSyncDoneCountdown.
  ///
  /// In en, this message translates to:
  /// **'DONE · %ss'**
  String get firstSyncDoneCountdown;

  /// No description provided for @firstSyncNoFilesChanged.
  ///
  /// In en, this message translates to:
  /// **'No files changed'**
  String get firstSyncNoFilesChanged;

  /// No description provided for @firstSyncUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Everything was already up to date.'**
  String get firstSyncUpToDate;

  /// No description provided for @firstSyncFileChanged.
  ///
  /// In en, this message translates to:
  /// **'%s file changed'**
  String get firstSyncFileChanged;

  /// No description provided for @firstSyncFilesChanged.
  ///
  /// In en, this message translates to:
  /// **'%s files changed'**
  String get firstSyncFilesChanged;

  /// No description provided for @firstSyncMoreFile.
  ///
  /// In en, this message translates to:
  /// **'+ %s more file'**
  String get firstSyncMoreFile;

  /// No description provided for @firstSyncMoreFiles.
  ///
  /// In en, this message translates to:
  /// **'+ %s more files'**
  String get firstSyncMoreFiles;

  /// No description provided for @firstSyncComplete.
  ///
  /// In en, this message translates to:
  /// **'FIRST SYNC COMPLETE'**
  String get firstSyncComplete;

  /// No description provided for @firstSyncSyncedJustNow.
  ///
  /// In en, this message translates to:
  /// **'Synced just now'**
  String get firstSyncSyncedJustNow;

  /// No description provided for @firstSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'FIRST SYNC FAILED'**
  String get firstSyncFailed;

  /// No description provided for @firstSyncCouldntSync.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync'**
  String get firstSyncCouldntSync;

  /// No description provided for @firstSyncFailedBody.
  ///
  /// In en, this message translates to:
  /// **'The first sync didn\'t finish. Your files are safe on this phone. Check the error sheet, then try again.'**
  String get firstSyncFailedBody;

  /// No description provided for @firstSyncTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get firstSyncTryAgain;

  /// No description provided for @firstSyncSkipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get firstSyncSkipForNow;

  /// No description provided for @firstSyncNextScheduled.
  ///
  /// In en, this message translates to:
  /// **'Next scheduled sync'**
  String get firstSyncNextScheduled;

  /// No description provided for @firstSyncScheduledFastForward.
  ///
  /// In en, this message translates to:
  /// **'Scheduled sync is on. Fast-forwarding your first sync.'**
  String get firstSyncScheduledFastForward;

  /// No description provided for @firstSyncLabel.
  ///
  /// In en, this message translates to:
  /// **'FIRST SYNC'**
  String get firstSyncLabel;

  /// No description provided for @firstSyncRunningScheduled.
  ///
  /// In en, this message translates to:
  /// **'Running your first scheduled sync'**
  String get firstSyncRunningScheduled;

  /// No description provided for @firstSyncSyncingFirst.
  ///
  /// In en, this message translates to:
  /// **'Syncing your first change'**
  String get firstSyncSyncingFirst;

  /// No description provided for @firstSyncScheduledRunning.
  ///
  /// In en, this message translates to:
  /// **'Scheduled sync is on. Running your first sync now.'**
  String get firstSyncScheduledRunning;

  /// No description provided for @firstSyncSendingFile.
  ///
  /// In en, this message translates to:
  /// **'Sending Daily/2026-12-25.md to %s…'**
  String get firstSyncSendingFile;

  /// No description provided for @firstSyncSeeItWork.
  ///
  /// In en, this message translates to:
  /// **'See it work'**
  String get firstSyncSeeItWork;

  /// No description provided for @firstSyncFinishWithSync.
  ///
  /// In en, this message translates to:
  /// **'Finish with Sync'**
  String get firstSyncFinishWithSync;

  /// No description provided for @firstSyncOpenAppPrompt.
  ///
  /// In en, this message translates to:
  /// **'Open %s and change anything. Then come back here.'**
  String get firstSyncOpenAppPrompt;

  /// No description provided for @firstSyncTapSyncPrompt.
  ///
  /// In en, this message translates to:
  /// **'Tap %s below your commits to run your first sync.'**
  String get firstSyncTapSyncPrompt;

  /// No description provided for @firstSyncWaitingApp.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a change in %s…'**
  String get firstSyncWaitingApp;

  /// No description provided for @firstSyncWaitingTap.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you to tap %s'**
  String get firstSyncWaitingTap;

  /// No description provided for @firstSyncOpenApp.
  ///
  /// In en, this message translates to:
  /// **'Open %s'**
  String get firstSyncOpenApp;

  /// No description provided for @firstSyncJoinApps.
  ///
  /// In en, this message translates to:
  /// **'%s or %s'**
  String get firstSyncJoinApps;

  /// No description provided for @onboardingSourceReddit.
  ///
  /// In en, this message translates to:
  /// **'Reddit'**
  String get onboardingSourceReddit;

  /// No description provided for @onboardingSourceYoutube.
  ///
  /// In en, this message translates to:
  /// **'YouTube'**
  String get onboardingSourceYoutube;

  /// No description provided for @onboardingSourceSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get onboardingSourceSearch;

  /// No description provided for @onboardingSourceAppStore.
  ///
  /// In en, this message translates to:
  /// **'App store'**
  String get onboardingSourceAppStore;

  /// No description provided for @onboardingSourceFriend.
  ///
  /// In en, this message translates to:
  /// **'A friend'**
  String get onboardingSourceFriend;

  /// No description provided for @onboardingSourceOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get onboardingSourceOther;

  /// No description provided for @onboardingQuickSyncTileSync.
  ///
  /// In en, this message translates to:
  /// **'Sync tile'**
  String get onboardingQuickSyncTileSync;

  /// No description provided for @onboardingQuickSyncManualTile.
  ///
  /// In en, this message translates to:
  /// **'Manual tile'**
  String get onboardingQuickSyncManualTile;

  /// No description provided for @onboardingQuickSyncShortcutSync.
  ///
  /// In en, this message translates to:
  /// **'Sync shortcut'**
  String get onboardingQuickSyncShortcutSync;

  /// No description provided for @onboardingQuickSyncManualShortcut.
  ///
  /// In en, this message translates to:
  /// **'Manual shortcut'**
  String get onboardingQuickSyncManualShortcut;

  /// No description provided for @onboardingQuickSyncWidgetSync.
  ///
  /// In en, this message translates to:
  /// **'Sync widget'**
  String get onboardingQuickSyncWidgetSync;

  /// No description provided for @onboardingQuickSyncManualWidget.
  ///
  /// In en, this message translates to:
  /// **'Manual widget'**
  String get onboardingQuickSyncManualWidget;

  /// No description provided for @onboardingHostDeviceOnly.
  ///
  /// In en, this message translates to:
  /// **'this phone only'**
  String get onboardingHostDeviceOnly;

  /// No description provided for @onboardingNowSuffix.
  ///
  /// In en, this message translates to:
  /// **' · now'**
  String get onboardingNowSuffix;

  /// No description provided for @onboardingNow.
  ///
  /// In en, this message translates to:
  /// **' · now'**
  String get onboardingNow;

  /// No description provided for @onboardingAChangeNeedsYouToPickAVersion.
  ///
  /// In en, this message translates to:
  /// **'A change needs you to pick a version'**
  String get onboardingAChangeNeedsYouToPickAVersion;

  /// No description provided for @onboardingAOneMinuteShortcutsAutomation.
  ///
  /// In en, this message translates to:
  /// **'A one-minute Shortcuts automation'**
  String get onboardingAOneMinuteShortcutsAutomation;

  /// No description provided for @onboardingAddQuickSyncShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Add Quick Sync shortcuts?'**
  String get onboardingAddQuickSyncShortcuts;

  /// No description provided for @onboardingAddTheGitSyncSyncActionAndSetIt.
  ///
  /// In en, this message translates to:
  /// **'Add the GitSync \"Sync\" action and set it to Run Immediately'**
  String get onboardingAddTheGitSyncSyncActionAndSetIt;

  /// No description provided for @onboardingAlertsOff.
  ///
  /// In en, this message translates to:
  /// **'Alerts off'**
  String get onboardingAlertsOff;

  /// No description provided for @onboardingAlertsOnlyWhenSomethingNeedsYou.
  ///
  /// In en, this message translates to:
  /// **'Alerts only when something needs you'**
  String get onboardingAlertsOnlyWhenSomethingNeedsYou;

  /// No description provided for @onboardingAllSet.
  ///
  /// In en, this message translates to:
  /// **'All set'**
  String get onboardingAllSet;

  /// No description provided for @onboardingAllowAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow access'**
  String get onboardingAllowAccess;

  /// No description provided for @onboardingAllowBackgroundSync.
  ///
  /// In en, this message translates to:
  /// **'Allow background sync'**
  String get onboardingAllowBackgroundSync;

  /// No description provided for @onboardingAllowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get onboardingAllowNotifications;

  /// No description provided for @onboardingAndroidCallsThisAllFilesAccessGitSyncOnly.
  ///
  /// In en, this message translates to:
  /// **'Android calls this \"All files access\". GitSync only touches the folders you choose.'**
  String get onboardingAndroidCallsThisAllFilesAccessGitSyncOnly;

  /// No description provided for @onboardingAndroidNeedsAccessibilityTurnedOnForGitSyncTo.
  ///
  /// In en, this message translates to:
  /// **'Android needs Accessibility turned on for GitSync to know when your selected apps open or close.'**
  String get onboardingAndroidNeedsAccessibilityTurnedOnForGitSyncTo;

  /// No description provided for @onboardingAnyGitHostOverHTTPSOrSSH.
  ///
  /// In en, this message translates to:
  /// **'Any Git host, over HTTPS or SSH'**
  String get onboardingAnyGitHostOverHTTPSOrSSH;

  /// No description provided for @onboardingAppSync.
  ///
  /// In en, this message translates to:
  /// **'App sync'**
  String get onboardingAppSync;

  /// No description provided for @onboardingAutoCommitPush.
  ///
  /// In en, this message translates to:
  /// **'Auto commit & push'**
  String get onboardingAutoCommitPush;

  /// No description provided for @onboardingBackgroundOperation.
  ///
  /// In en, this message translates to:
  /// **'Background operation'**
  String get onboardingBackgroundOperation;

  /// No description provided for @onboardingBranchManagement.
  ///
  /// In en, this message translates to:
  /// **'Branch management'**
  String get onboardingBranchManagement;

  /// No description provided for @onboardingBringYourAutomationsBack.
  ///
  /// In en, this message translates to:
  /// **'Bring your automations back'**
  String get onboardingBringYourAutomationsBack;

  /// No description provided for @onboardingBrowseYourReposPasteAURLOrPick.
  ///
  /// In en, this message translates to:
  /// **'Browse your repos, paste a URL, or pick a folder on this phone'**
  String get onboardingBrowseYourReposPasteAURLOrPick;

  /// No description provided for @onboardingChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get onboardingChange;

  /// No description provided for @onboardingChooseARepositoryOrFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose a repository or folder'**
  String get onboardingChooseARepositoryOrFolder;

  /// No description provided for @onboardingChooseARepositoryPasteAURLOrStart.
  ///
  /// In en, this message translates to:
  /// **'Choose a repository, paste a URL, or start with a folder on this phone.'**
  String get onboardingChooseARepositoryPasteAURLOrStart;

  /// No description provided for @onboardingClientModeManualCommitAndPush.
  ///
  /// In en, this message translates to:
  /// **'Client Mode · manual commit and push'**
  String get onboardingClientModeManualCommitAndPush;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @onboardingCreateSwitchAndMergeBranchesFromYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Create, switch and merge branches from your phone.'**
  String get onboardingCreateSwitchAndMergeBranchesFromYourPhone;

  /// No description provided for @onboardingDiffViewer.
  ///
  /// In en, this message translates to:
  /// **'Diff viewer'**
  String get onboardingDiffViewer;

  /// No description provided for @onboardingEMAIL.
  ///
  /// In en, this message translates to:
  /// **'EMAIL'**
  String get onboardingEMAIL;

  /// No description provided for @onboardingEasyConflictResolution.
  ///
  /// In en, this message translates to:
  /// **'Easy conflict resolution'**
  String get onboardingEasyConflictResolution;

  /// No description provided for @onboardingEditsMergeInsteadOfOverwriting.
  ///
  /// In en, this message translates to:
  /// **'Edits merge instead of overwriting'**
  String get onboardingEditsMergeInsteadOfOverwriting;

  /// No description provided for @onboardingEveryChangeIsSaved.
  ///
  /// In en, this message translates to:
  /// **'Every change is saved'**
  String get onboardingEveryChangeIsSaved;

  /// No description provided for @onboardingEveryDeviceOneHistory.
  ///
  /// In en, this message translates to:
  /// **'Every device, one history.'**
  String get onboardingEveryDeviceOneHistory;

  /// No description provided for @onboardingEverySoOftenInTheBackground.
  ///
  /// In en, this message translates to:
  /// **'Every so often in the background'**
  String get onboardingEverySoOftenInTheBackground;

  /// No description provided for @onboardingEverythingIsReadyYouCanChangeAnyOf.
  ///
  /// In en, this message translates to:
  /// **'Everything is ready. You can change any of this later in settings.'**
  String get onboardingEverythingIsReadyYouCanChangeAnyOf;

  /// No description provided for @onboardingFORSOMEONEWHOWANTSITAUTOMATIC.
  ///
  /// In en, this message translates to:
  /// **'FOR SOMEONE WHO WANTS IT AUTOMATIC'**
  String get onboardingFORSOMEONEWHOWANTSITAUTOMATIC;

  /// No description provided for @onboardingFORSOMEONEWHOWANTSMORECONTROL.
  ///
  /// In en, this message translates to:
  /// **'FOR SOMEONE WHO WANTS MORE CONTROL'**
  String get onboardingFORSOMEONEWHOWANTSMORECONTROL;

  /// No description provided for @onboardingFreePrivateRepositoriesThirdPartySignInNo.
  ///
  /// In en, this message translates to:
  /// **'Free private repositories. Third-party sign in, no affiliation implied.'**
  String get onboardingFreePrivateRepositoriesThirdPartySignInNo;

  /// No description provided for @onboardingFromNowOnEverySyncSavesYourChanges.
  ///
  /// In en, this message translates to:
  /// **'From now on every sync saves your changes, and you can go back to any saved version.'**
  String get onboardingFromNowOnEverySyncSavesYourChanges;

  /// No description provided for @onboardingGitSyncOnlyChecksWhichAppIsOpenIt.
  ///
  /// In en, this message translates to:
  /// **'GitSync only checks which app is open. It never reads your screen, and nothing is collected or shared.'**
  String get onboardingGitSyncOnlyChecksWhichAppIsOpenIt;

  /// No description provided for @onboardingGitSyncOnlyNotifiesYouWhenSyncNeedsYou.
  ///
  /// In en, this message translates to:
  /// **'GitSync only notifies you when sync needs you: a merge conflict, a stuck sync, or a failed run.'**
  String get onboardingGitSyncOnlyNotifiesYouWhenSyncNeedsYou;

  /// No description provided for @onboardingGitSyncSavesAndUploadsYourChangesForYou.
  ///
  /// In en, this message translates to:
  /// **'GitSync saves and uploads your changes for you.'**
  String get onboardingGitSyncSavesAndUploadsYourChangesForYou;

  /// No description provided for @onboardingHowDidYouFindUs.
  ///
  /// In en, this message translates to:
  /// **'How did you find us?'**
  String get onboardingHowDidYouFindUs;

  /// No description provided for @onboardingHowDoYouWantToWork.
  ///
  /// In en, this message translates to:
  /// **'How do you want to work?'**
  String get onboardingHowDoYouWantToWork;

  /// No description provided for @onboardingHowShouldGitSyncKeepUp.
  ///
  /// In en, this message translates to:
  /// **'How should GitSync keep up?'**
  String get onboardingHowShouldGitSyncKeepUp;

  /// No description provided for @onboardingHowShouldYourChangesBeSigned.
  ///
  /// In en, this message translates to:
  /// **'How should your changes be signed?'**
  String get onboardingHowShouldYourChangesBeSigned;

  /// No description provided for @onboardingIKnowGit.
  ///
  /// In en, this message translates to:
  /// **'I know Git'**
  String get onboardingIKnowGit;

  /// No description provided for @onboardingIVeAddedThem.
  ///
  /// In en, this message translates to:
  /// **'I\'ve added them'**
  String get onboardingIVeAddedThem;

  /// No description provided for @onboardingIVeSetItUp.
  ///
  /// In en, this message translates to:
  /// **'I\'ve set it up'**
  String get onboardingIVeSetItUp;

  /// No description provided for @onboardingInShortcutsTapAutomationThenNewAutomation.
  ///
  /// In en, this message translates to:
  /// **'In Shortcuts, tap Automation, then New Automation'**
  String get onboardingInShortcutsTapAutomationThenNewAutomation;

  /// No description provided for @onboardingJustThisDeviceForNow.
  ///
  /// In en, this message translates to:
  /// **'Just this device for now'**
  String get onboardingJustThisDeviceForNow;

  /// No description provided for @onboardingKeepYourHistoryOnThisPhoneConnectA.
  ///
  /// In en, this message translates to:
  /// **'Keep your history on this phone. Connect a server any time.'**
  String get onboardingKeepYourHistoryOnThisPhoneConnectA;

  /// No description provided for @onboardingKnowWhenASyncNeedsYouOrGets.
  ///
  /// In en, this message translates to:
  /// **'Know when a sync needs you or gets stuck'**
  String get onboardingKnowWhenASyncNeedsYouOrGets;

  /// No description provided for @onboardingLetGitSyncNoticeYourApps.
  ///
  /// In en, this message translates to:
  /// **'Let GitSync notice your apps'**
  String get onboardingLetGitSyncNoticeYourApps;

  /// No description provided for @onboardingLetYourOtherAppsSeeTheseFiles.
  ///
  /// In en, this message translates to:
  /// **'Let your other apps see these files'**
  String get onboardingLetYourOtherAppsSeeTheseFiles;

  /// No description provided for @onboardingLetSSetItUp.
  ///
  /// In en, this message translates to:
  /// **'Let\'s set it up'**
  String get onboardingLetSSetItUp;

  /// No description provided for @onboardingManualCommitPush.
  ///
  /// In en, this message translates to:
  /// **'Manual commit & push'**
  String get onboardingManualCommitPush;

  /// No description provided for @onboardingMultiRepoSupportIsNowPartOfA.
  ///
  /// In en, this message translates to:
  /// **'Multi-repo support is now part of a small one-time upgrade that helps fund development.'**
  String get onboardingMultiRepoSupportIsNowPartOfA;

  /// No description provided for @onboardingMyOwnServer.
  ///
  /// In en, this message translates to:
  /// **'My own server'**
  String get onboardingMyOwnServer;

  /// No description provided for @onboardingNAME.
  ///
  /// In en, this message translates to:
  /// **'NAME'**
  String get onboardingNAME;

  /// No description provided for @onboardingNoMore.
  ///
  /// In en, this message translates to:
  /// **'No more '**
  String get onboardingNoMore;

  /// No description provided for @onboardingNoNoiseForNormalSyncs.
  ///
  /// In en, this message translates to:
  /// **'No noise for normal syncs'**
  String get onboardingNoNoiseForNormalSyncs;

  /// No description provided for @onboardingNoNoiseForNormalSyncsYouCanChange.
  ///
  /// In en, this message translates to:
  /// **'No noise for normal syncs. You can change alerts later in each repository.'**
  String get onboardingNoNoiseForNormalSyncsYouCanChange;

  /// No description provided for @onboardingNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get onboardingNotNow;

  /// No description provided for @onboardingNotificationsNotGranted.
  ///
  /// In en, this message translates to:
  /// **'Notifications not granted'**
  String get onboardingNotificationsNotGranted;

  /// No description provided for @onboardingONLINESIGNINWITHONETAP.
  ///
  /// In en, this message translates to:
  /// **'ONLINE · SIGN IN WITH ONE TAP'**
  String get onboardingONLINESIGNINWITHONETAP;

  /// No description provided for @onboardingOTHER.
  ///
  /// In en, this message translates to:
  /// **'OTHER'**
  String get onboardingOTHER;

  /// No description provided for @onboardingOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get onboardingOn;

  /// No description provided for @onboardingOneLastThing.
  ///
  /// In en, this message translates to:
  /// **'One last thing'**
  String get onboardingOneLastThing;

  /// No description provided for @onboardingOneTapHelpsUsReachMorePeopleLike.
  ///
  /// In en, this message translates to:
  /// **'One tap helps us reach more people like you.'**
  String get onboardingOneTapHelpsUsReachMorePeopleLike;

  /// No description provided for @onboardingOnlyWhenYouSyncManually.
  ///
  /// In en, this message translates to:
  /// **'Only when you sync manually'**
  String get onboardingOnlyWhenYouSyncManually;

  /// No description provided for @onboardingOpenGitSync.
  ///
  /// In en, this message translates to:
  /// **'Open GitSync'**
  String get onboardingOpenGitSync;

  /// No description provided for @onboardingOpenShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Open Shortcuts'**
  String get onboardingOpenShortcuts;

  /// No description provided for @onboardingOpensShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Opens Shortcuts'**
  String get onboardingOpensShortcuts;

  /// No description provided for @onboardingOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get onboardingOptional;

  /// No description provided for @onboardingPickAsManyAsYouLikeYouCan.
  ///
  /// In en, this message translates to:
  /// **'Pick as many as you like. You can change these any time.'**
  String get onboardingPickAsManyAsYouLikeYouCan;

  /// No description provided for @onboardingPickTheInterfaceThatFitsYouYouCan.
  ///
  /// In en, this message translates to:
  /// **'Pick the interface that fits you. You can change this later in settings.'**
  String get onboardingPickTheInterfaceThatFitsYouYouCan;

  /// No description provided for @onboardingPickWhatToKeepWithoutUsingTheTerminal.
  ///
  /// In en, this message translates to:
  /// **'Pick what to keep without using the terminal.'**
  String get onboardingPickWhatToKeepWithoutUsingTheTerminal;

  /// No description provided for @onboardingPickWhatToSync.
  ///
  /// In en, this message translates to:
  /// **'Pick what to sync'**
  String get onboardingPickWhatToSync;

  /// No description provided for @onboardingQuickSync.
  ///
  /// In en, this message translates to:
  /// **'Quick sync'**
  String get onboardingQuickSync;

  /// No description provided for @onboardingQuickTileWidgetOrShortcut.
  ///
  /// In en, this message translates to:
  /// **'Quick tile, widget or shortcut'**
  String get onboardingQuickTileWidgetOrShortcut;

  /// No description provided for @onboardingReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get onboardingReady;

  /// No description provided for @onboardingRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get onboardingRecommended;

  /// No description provided for @onboardingReconnectYourAccounts.
  ///
  /// In en, this message translates to:
  /// **'Reconnect your accounts'**
  String get onboardingReconnectYourAccounts;

  /// No description provided for @onboardingRestoreABackup.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get onboardingRestoreABackup;

  /// No description provided for @onboardingRestoreScheduledSync.
  ///
  /// In en, this message translates to:
  /// **'Restore scheduled sync?'**
  String get onboardingRestoreScheduledSync;

  /// No description provided for @onboardingReviewChangesWriteTheMessageAndPushYourself.
  ///
  /// In en, this message translates to:
  /// **'Review changes, write the message and push yourself.'**
  String get onboardingReviewChangesWriteTheMessageAndPushYourself;

  /// No description provided for @onboardingRunsOnAScheduleOrWhenYourNotes.
  ///
  /// In en, this message translates to:
  /// **'Runs on a schedule or when your notes app closes.'**
  String get onboardingRunsOnAScheduleOrWhenYourNotes;

  /// No description provided for @onboardingSETUP.
  ///
  /// In en, this message translates to:
  /// **'SET UP'**
  String get onboardingSETUP;

  /// No description provided for @onboardingSIGNIN.
  ///
  /// In en, this message translates to:
  /// **'SIGN IN'**
  String get onboardingSIGNIN;

  /// No description provided for @onboardingScheduledSync.
  ///
  /// In en, this message translates to:
  /// **'Scheduled sync'**
  String get onboardingScheduledSync;

  /// No description provided for @onboardingSeeEveryChangedLineBeforeYouCommit.
  ///
  /// In en, this message translates to:
  /// **'See every changed line before you commit.'**
  String get onboardingSeeEveryChangedLineBeforeYouCommit;

  /// No description provided for @onboardingSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get onboardingSetUp;

  /// No description provided for @onboardingSetUpTheRemainingOptions.
  ///
  /// In en, this message translates to:
  /// **'Set up the remaining options'**
  String get onboardingSetUpTheRemainingOptions;

  /// No description provided for @onboardingShortcut.
  ///
  /// In en, this message translates to:
  /// **'Shortcut'**
  String get onboardingShortcut;

  /// No description provided for @onboardingSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get onboardingSignInAgain;

  /// No description provided for @onboardingSignInToYourServer.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your server'**
  String get onboardingSignInToYourServer;

  /// No description provided for @onboardingSignInsStayOnTheDeviceThatMade.
  ///
  /// In en, this message translates to:
  /// **'Sign-ins stay on the device that made the backup. Nothing is uploaded.'**
  String get onboardingSignInsStayOnTheDeviceThatMade;

  /// No description provided for @onboardingSoObsidianAndYourOtherAppsCanOpen.
  ///
  /// In en, this message translates to:
  /// **'So Obsidian and your other apps can open what GitSync syncs.'**
  String get onboardingSoObsidianAndYourOtherAppsCanOpen;

  /// No description provided for @onboardingSyncAlerts.
  ///
  /// In en, this message translates to:
  /// **'Sync alerts'**
  String get onboardingSyncAlerts;

  /// No description provided for @onboardingSyncAlertsTurnedOn.
  ///
  /// In en, this message translates to:
  /// **'Sync alerts turned on'**
  String get onboardingSyncAlertsTurnedOn;

  /// No description provided for @onboardingSyncIsStuckAndCanTFixItself.
  ///
  /// In en, this message translates to:
  /// **'Sync is stuck and can\'t fix itself'**
  String get onboardingSyncIsStuckAndCanTFixItself;

  /// No description provided for @onboardingSyncRunsQuietlyInTheBackgroundAlertsAre.
  ///
  /// In en, this message translates to:
  /// **'Sync runs quietly in the background. Alerts are how you know it\'s working, and when it needs you.'**
  String get onboardingSyncRunsQuietlyInTheBackgroundAlertsAre;

  /// No description provided for @onboardingSyncsAsYouStartAndFinishWriting.
  ///
  /// In en, this message translates to:
  /// **'Syncs as you start and finish writing'**
  String get onboardingSyncsAsYouStartAndFinishWriting;

  /// No description provided for @onboardingThanksForStickingWithUs.
  ///
  /// In en, this message translates to:
  /// **'Thanks for sticking with us :)'**
  String get onboardingThanksForStickingWithUs;

  /// No description provided for @onboardingThisIsTheNameAndEmailAttachedTo.
  ///
  /// In en, this message translates to:
  /// **'This is the name and email attached to every change you save.'**
  String get onboardingThisIsTheNameAndEmailAttachedTo;

  /// No description provided for @onboardingThisIsWhereYourHistoryIsKeptSo.
  ///
  /// In en, this message translates to:
  /// **'This is where your history is kept so every device can sync to it.'**
  String get onboardingThisIsWhereYourHistoryIsKeptSo;

  /// No description provided for @onboardingTile.
  ///
  /// In en, this message translates to:
  /// **'Tile'**
  String get onboardingTile;

  /// No description provided for @onboardingTurnOnAlerts.
  ///
  /// In en, this message translates to:
  /// **'Turn on alerts'**
  String get onboardingTurnOnAlerts;

  /// No description provided for @onboardingTurnOnInSettings.
  ///
  /// In en, this message translates to:
  /// **'Turn on in settings'**
  String get onboardingTurnOnInSettings;

  /// No description provided for @onboardingTurnOnSyncAlerts.
  ///
  /// In en, this message translates to:
  /// **'Turn on sync alerts?'**
  String get onboardingTurnOnSyncAlerts;

  /// No description provided for @onboardingWantAHeadsUpWhenSomethingNeedsYou.
  ///
  /// In en, this message translates to:
  /// **'Want a heads-up when something needs you?'**
  String get onboardingWantAHeadsUpWhenSomethingNeedsYou;

  /// No description provided for @onboardingWeRebuiltTheAppFromTheGroundUp.
  ///
  /// In en, this message translates to:
  /// **'We rebuilt the app from the ground up. Your old settings can\'t come across, but setting up again takes about a minute.'**
  String get onboardingWeRebuiltTheAppFromTheGroundUp;

  /// No description provided for @onboardingWelcomeToTheNewGitSync.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the new GitSync'**
  String get onboardingWelcomeToTheNewGitSync;

  /// No description provided for @onboardingWhenIOpenCloseAnApp.
  ///
  /// In en, this message translates to:
  /// **'When I open & close an app'**
  String get onboardingWhenIOpenCloseAnApp;

  /// No description provided for @onboardingWhenITap.
  ///
  /// In en, this message translates to:
  /// **'When I tap'**
  String get onboardingWhenITap;

  /// No description provided for @onboardingWhenYourAppsOpenOrClose.
  ///
  /// In en, this message translates to:
  /// **'When your apps open or close'**
  String get onboardingWhenYourAppsOpenOrClose;

  /// No description provided for @onboardingWhereShouldYourFilesLive.
  ///
  /// In en, this message translates to:
  /// **'Where should your files live?'**
  String get onboardingWhereShouldYourFilesLive;

  /// No description provided for @onboardingWidget.
  ///
  /// In en, this message translates to:
  /// **'Widget'**
  String get onboardingWidget;

  /// No description provided for @onboardingWidgetControlCenterOrShortcut.
  ///
  /// In en, this message translates to:
  /// **'Widget, Control Center or Shortcut'**
  String get onboardingWidgetControlCenterOrShortcut;

  /// No description provided for @onboardingWorksOffline.
  ///
  /// In en, this message translates to:
  /// **'Works offline'**
  String get onboardingWorksOffline;

  /// No description provided for @onboardingYouCanChangeThisLaterInAppSettings.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in App settings.'**
  String get onboardingYouCanChangeThisLaterInAppSettings;

  /// No description provided for @onboardingYouCanGoBackToAnyOfThose.
  ///
  /// In en, this message translates to:
  /// **'You can go back to any of those saved versions.'**
  String get onboardingYouCanGoBackToAnyOfThose;

  /// No description provided for @onboardingYouReAllSet.
  ///
  /// In en, this message translates to:
  /// **'You\'re all set'**
  String get onboardingYouReAllSet;

  /// No description provided for @onboardingYourBackupRemembersTheseSyncOptionsButDevice.
  ///
  /// In en, this message translates to:
  /// **'Your backup remembers these sync options, but device permissions and home screen shortcuts have to be set up again on this device.'**
  String get onboardingYourBackupRemembersTheseSyncOptionsButDevice;

  /// No description provided for @onboardingYourFilesLiveWhereYouChooseNotIn.
  ///
  /// In en, this message translates to:
  /// **'Your files live where you choose, not in our cloud'**
  String get onboardingYourFilesLiveWhereYouChooseNotIn;

  /// No description provided for @onboardingAllOffline.
  ///
  /// In en, this message translates to:
  /// **'all offline'**
  String get onboardingAllOffline;

  /// No description provided for @onboardingIOSDoesThisThroughAShortcutsAutomationIt.
  ///
  /// In en, this message translates to:
  /// **'iOS does this through a Shortcuts automation. It takes about a minute.'**
  String get onboardingIOSDoesThisThroughAShortcutsAutomationIt;

  /// No description provided for @onboardingInTheBackground.
  ///
  /// In en, this message translates to:
  /// **'in the background'**
  String get onboardingInTheBackground;

  /// No description provided for @onboardingSavedVersion.
  ///
  /// In en, this message translates to:
  /// **'saved version'**
  String get onboardingSavedVersion;

  /// No description provided for @onboardingSavedVersions.
  ///
  /// In en, this message translates to:
  /// **'saved versions'**
  String get onboardingSavedVersions;

  /// No description provided for @onboardingWhenYouTap.
  ///
  /// In en, this message translates to:
  /// **'when you tap'**
  String get onboardingWhenYouTap;

  /// No description provided for @onboardingWhenYourAppsOpenOrClose2.
  ///
  /// In en, this message translates to:
  /// **'when your apps open or close'**
  String get onboardingWhenYourAppsOpenOrClose2;

  /// No description provided for @onboardingAppsOr.
  ///
  /// In en, this message translates to:
  /// **'%s or %s'**
  String get onboardingAppsOr;

  /// No description provided for @onboardingRepoTargetProvider.
  ///
  /// In en, this message translates to:
  /// **'%s · %s'**
  String get onboardingRepoTargetProvider;

  /// No description provided for @onboardingRepoTargetHost.
  ///
  /// In en, this message translates to:
  /// **'%s/%s'**
  String get onboardingRepoTargetHost;

  /// No description provided for @onboardingDocumentsPath.
  ///
  /// In en, this message translates to:
  /// **'Documents/%s'**
  String get onboardingDocumentsPath;

  /// No description provided for @onboardingRepoFolderTarget.
  ///
  /// In en, this message translates to:
  /// **'Documents/%s → %s'**
  String get onboardingRepoFolderTarget;

  /// No description provided for @onboardingRepoDocumentsTarget.
  ///
  /// In en, this message translates to:
  /// **'%s → Documents/%s'**
  String get onboardingRepoDocumentsTarget;

  /// No description provided for @onboardingSyncWhenAppsOpenClose.
  ///
  /// In en, this message translates to:
  /// **'when your apps open or close'**
  String get onboardingSyncWhenAppsOpenClose;

  /// No description provided for @onboardingSyncWhenAppCloses.
  ///
  /// In en, this message translates to:
  /// **'when %s closes'**
  String get onboardingSyncWhenAppCloses;

  /// No description provided for @onboardingSyncEveryShort.
  ///
  /// In en, this message translates to:
  /// **'every %s'**
  String get onboardingSyncEveryShort;

  /// No description provided for @onboardingSyncWhenManual.
  ///
  /// In en, this message translates to:
  /// **'when you tap'**
  String get onboardingSyncWhenManual;

  /// No description provided for @onboardingSyncsSummary.
  ///
  /// In en, this message translates to:
  /// **'Syncs %s'**
  String get onboardingSyncsSummary;

  /// No description provided for @onboardingSignedInAgainOne.
  ///
  /// In en, this message translates to:
  /// **'Signed in again · %s repository reconnected'**
  String get onboardingSignedInAgainOne;

  /// No description provided for @onboardingSignedInAgainMany.
  ///
  /// In en, this message translates to:
  /// **'Signed in again · %s repositories reconnected'**
  String get onboardingSignedInAgainMany;

  /// No description provided for @onboardingReconnectedProgress.
  ///
  /// In en, this message translates to:
  /// **'%s OF %s RECONNECTED'**
  String get onboardingReconnectedProgress;

  /// No description provided for @onboardingUsedBy.
  ///
  /// In en, this message translates to:
  /// **'Used by %s'**
  String get onboardingUsedBy;

  /// No description provided for @onboardingSignInMore.
  ///
  /// In en, this message translates to:
  /// **'Sign in to %s more'**
  String get onboardingSignInMore;

  /// No description provided for @onboardingLetNoticeApps.
  ///
  /// In en, this message translates to:
  /// **'Let GitSync notice %s'**
  String get onboardingLetNoticeApps;

  /// No description provided for @onboardingLetNoticeAppOpens.
  ///
  /// In en, this message translates to:
  /// **'Let GitSync notice when %s opens'**
  String get onboardingLetNoticeAppOpens;

  /// No description provided for @onboardingAccessibilityApp.
  ///
  /// In en, this message translates to:
  /// **'Android needs Accessibility turned on for GitSync to know when %s opens or closes.'**
  String get onboardingAccessibilityApp;

  /// No description provided for @onboardingYourApp.
  ///
  /// In en, this message translates to:
  /// **'your app'**
  String get onboardingYourApp;

  /// No description provided for @onboardingAppSyncRestored.
  ///
  /// In en, this message translates to:
  /// **'App sync restored for %s'**
  String get onboardingAppSyncRestored;

  /// No description provided for @onboardingEveryLower.
  ///
  /// In en, this message translates to:
  /// **'every %s'**
  String get onboardingEveryLower;

  /// No description provided for @onboardingRestoreScheduledBody.
  ///
  /// In en, this message translates to:
  /// **'%s for %s. Allow GitSync to run it in the background and tell you when it needs attention.'**
  String get onboardingRestoreScheduledBody;

  /// No description provided for @onboardingRestoreScheduledFineprint.
  ///
  /// In en, this message translates to:
  /// **'You can change the schedule any time in %s settings.'**
  String get onboardingRestoreScheduledFineprint;

  /// No description provided for @onboardingScheduledRestoredToast.
  ///
  /// In en, this message translates to:
  /// **'Scheduled sync restored · %s for %s'**
  String get onboardingScheduledRestoredToast;

  /// No description provided for @onboardingQuickRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'Home screen tiles, widgets and shortcuts don\'t transfer in a backup. Add %s for %s from your home screen.'**
  String get onboardingQuickRestoreBody;

  /// No description provided for @onboardingQuickRestoreFineprint.
  ///
  /// In en, this message translates to:
  /// **'They stay linked to %s once added.'**
  String get onboardingQuickRestoreFineprint;

  /// No description provided for @onboardingQuickRestoredToast.
  ///
  /// In en, this message translates to:
  /// **'Quick sync restored for %s'**
  String get onboardingQuickRestoredToast;

  /// No description provided for @onboardingRestoreAuthBody.
  ///
  /// In en, this message translates to:
  /// **'Your backup restored %s repositories, but sign-ins stay on the device that made the backup. Sign in again for each account below.'**
  String get onboardingRestoreAuthBody;

  /// No description provided for @onboardingOpenOrClose.
  ///
  /// In en, this message translates to:
  /// **'open or close'**
  String get onboardingOpenOrClose;

  /// No description provided for @onboardingOpensOrCloses.
  ///
  /// In en, this message translates to:
  /// **'opens or closes'**
  String get onboardingOpensOrCloses;

  /// No description provided for @onboardingScheduledTaskSummary.
  ///
  /// In en, this message translates to:
  /// **'Every %s in the background'**
  String get onboardingScheduledTaskSummary;

  /// No description provided for @onboardingRestoreSyncProgress.
  ///
  /// In en, this message translates to:
  /// **'%s OF %s SET UP'**
  String get onboardingRestoreSyncProgress;

  /// No description provided for @onboardingRepoOnPhone.
  ///
  /// In en, this message translates to:
  /// **'%s is on this phone'**
  String get onboardingRepoOnPhone;

  /// No description provided for @onboardingRepoOnPhoneShort.
  ///
  /// In en, this message translates to:
  /// **'%s · on this phone'**
  String get onboardingRepoOnPhoneShort;

  /// No description provided for @onboardingFilesLabel.
  ///
  /// In en, this message translates to:
  /// **'files'**
  String get onboardingFilesLabel;

  /// No description provided for @onboardingAppOpensOrCloses.
  ///
  /// In en, this message translates to:
  /// **'When %s opens or closes'**
  String get onboardingAppOpensOrCloses;

  /// No description provided for @onboardingWhenIosAllows.
  ///
  /// In en, this message translates to:
  /// **'When iOS allows · %s'**
  String get onboardingWhenIosAllows;

  /// No description provided for @onboardingSyncWhenAppOpensCloses.
  ///
  /// In en, this message translates to:
  /// **'Sync when %s opens or closes'**
  String get onboardingSyncWhenAppOpensCloses;

  /// No description provided for @onboardingShortcutsInstruction.
  ///
  /// In en, this message translates to:
  /// **'Choose App, pick %s, tick Is Opened and Is Closed'**
  String get onboardingShortcutsInstruction;

  /// No description provided for @onboardingProviderOAuth.
  ///
  /// In en, this message translates to:
  /// **'%s OAuth'**
  String get onboardingProviderOAuth;

  /// No description provided for @onboardingAuthorNameHint.
  ///
  /// In en, this message translates to:
  /// **'Alex Smith'**
  String get onboardingAuthorNameHint;

  /// No description provided for @onboardingAuthorEmailHint.
  ///
  /// In en, this message translates to:
  /// **'alex@example.com'**
  String get onboardingAuthorEmailHint;

  /// No description provided for @onboardingExampleFileName.
  ///
  /// In en, this message translates to:
  /// **'final-v2-REAL.md'**
  String get onboardingExampleFileName;

  /// No description provided for @onboardingWhenAppsVerb.
  ///
  /// In en, this message translates to:
  /// **'When %s %s'**
  String get onboardingWhenAppsVerb;

  /// No description provided for @onboardingAuthProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'%s · %s'**
  String get onboardingAuthProfileSubtitle;

  /// No description provided for @onboardingAuthGithubApp.
  ///
  /// In en, this message translates to:
  /// **'GitHub App'**
  String get onboardingAuthGithubApp;

  /// No description provided for @onboardingAuthGithubOAuth.
  ///
  /// In en, this message translates to:
  /// **'GitHub OAuth'**
  String get onboardingAuthGithubOAuth;

  /// No description provided for @onboardingAuthGitlabOAuth.
  ///
  /// In en, this message translates to:
  /// **'GitLab OAuth'**
  String get onboardingAuthGitlabOAuth;

  /// No description provided for @onboardingAuthGiteaOAuth.
  ///
  /// In en, this message translates to:
  /// **'Gitea OAuth'**
  String get onboardingAuthGiteaOAuth;

  /// No description provided for @onboardingAuthCodebergOAuth.
  ///
  /// In en, this message translates to:
  /// **'Codeberg OAuth'**
  String get onboardingAuthCodebergOAuth;

  /// No description provided for @onboardingAuthHttps.
  ///
  /// In en, this message translates to:
  /// **'HTTPS'**
  String get onboardingAuthHttps;

  /// No description provided for @onboardingAuthSshKey.
  ///
  /// In en, this message translates to:
  /// **'SSH key'**
  String get onboardingAuthSshKey;

  /// No description provided for @onboardingMergeConflictPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge conflict in %s'**
  String get onboardingMergeConflictPreviewTitle;

  /// No description provided for @onboardingMergeConflictPreviewBody.
  ///
  /// In en, this message translates to:
  /// **'Daily/2026-12-25.md changed on two devices. Tap to choose what to keep.'**
  String get onboardingMergeConflictPreviewBody;

  /// No description provided for @onboardingReadyRepoTarget.
  ///
  /// In en, this message translates to:
  /// **'%s → %s'**
  String get onboardingReadyRepoTarget;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['de', 'ar', 'en', 'es', 'fr', 'ja', 'pt', 'ru', 'vi', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
