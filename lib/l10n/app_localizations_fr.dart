// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get dismiss => 'Ignorer';

  @override
  String get dontShowAgain => 'Ne plus afficher';

  @override
  String get skip => 'Passer';

  @override
  String get done => 'Terminé';

  @override
  String get confirm => 'Confirmer';

  @override
  String get ok => 'OK';

  @override
  String get select => 'Sélectionner';

  @override
  String get cancel => 'Annuler';

  @override
  String get learnMore => 'En savoir plus';

  @override
  String get loadingElipsis => 'Chargement…';

  @override
  String get previous => 'Précédent';

  @override
  String get next => 'Suivant';

  @override
  String get finish => 'Terminer';

  @override
  String get rename => 'Renommer';

  @override
  String get renameDescription => 'Renommer le fichier ou dossier sélectionné';

  @override
  String get selectAllDescription => 'Sélectionner tous les fichiers et dossiers visibles';

  @override
  String get deselectAllDescription => 'Désélectionner tous les fichiers et dossiers sélectionnés';

  @override
  String get add => 'Ajouter';

  @override
  String get delete => 'Supprimer';

  @override
  String get optionalLabel => '(facultatif)';

  @override
  String get ios => 'iOS';

  @override
  String get android => 'Android';

  @override
  String get syncStarting => 'Détection des modifications…';

  @override
  String get syncStartPull => 'Sync des modifications…';

  @override
  String get syncStartPush => 'Sync des modifications locales…';

  @override
  String get syncNotRequired => 'Sync non requise !';

  @override
  String get syncComplete => 'Dépôt synchronisé !';

  @override
  String get syncInProgress => 'Sync en cours';

  @override
  String get syncScheduled => 'Sync planifiée';

  @override
  String get detectingChanges => 'Détection des modifications…';

  @override
  String get thisActionCannotBeUndone => 'Cette action ne peut pas être annulée.';

  @override
  String get cloneProgressLabel => 'progression du clonage';

  @override
  String get forcePushProgressLabel => 'progression du push forcé';

  @override
  String get forcePullProgressLabel => 'progression du pull forcé';

  @override
  String get moreSyncOptionsLabel => 'plus d\'options de sync';

  @override
  String get repositorySettingsLabel => 'paramètres du dépôt';

  @override
  String get addBranchLabel => 'ajouter une branche';

  @override
  String get deselectDirLabel => 'désélectionner le répertoire';

  @override
  String get selectDirLabel => 'sélectionner le répertoire';

  @override
  String get syncMessagesLabel => 'désactiver/activer les messages de sync';

  @override
  String get backLabel => 'retour';

  @override
  String get authDropdownLabel => 'menu déroulant d\'authentification';

  @override
  String get premiumDialogTitle => 'Débloquer Premium';

  @override
  String get restorePurchase => 'Restaurer l\'achat';

  @override
  String get premiumStoreOnlyBanner => 'Version boutique uniquement — Disponible sur l\'App Store ou le Play Store';

  @override
  String get premiumMultiRepoTitle => 'Gérer plusieurs dépôts';

  @override
  String get premiumMultiRepoSubtitle => 'Une seule app. Tous vos dépôts.\nChacun avec ses propres identifiants et paramètres.';

  @override
  String get premiumUnlimitedContainers => 'Conteneurs illimités';

  @override
  String get premiumIndependentAuth => 'Auth indépendante par dépôt';

  @override
  String get premiumAutoAddSubmodules => 'Ajout auto des sous-modules';

  @override
  String get premiumEnhancedSyncSubtitle => 'Synchronisation automatique en arrière-plan sur iOS.\nJusqu\'à une fois par minute.';

  @override
  String get premiumSyncPerMinute => 'Synchro jusqu\'à chaque minute';

  @override
  String get premiumServerTriggered => 'Notifications push du serveur';

  @override
  String get premiumWorksAppClosed => 'Fonctionne même quand l\'app est fermée';

  @override
  String get premiumReliableDelivery => 'Distribution fiable et ponctuelle';

  @override
  String get premiumGitLfsTitle => 'Git LFS';

  @override
  String get premiumGitLfsSubtitle =>
      'Prise en charge complète de Git Large File Storage.\nSynchronisez les dépôts avec des fichiers binaires volumineux sans effort.';

  @override
  String get premiumFullLfsSupport => 'Prise en charge complète de Git LFS';

  @override
  String get premiumTrackLargeFiles => 'Suivre les fichiers binaires volumineux';

  @override
  String get premiumAutoLfsPullPush => 'Pull/push LFS automatique';

  @override
  String get premiumGitFiltersTitle => 'Filtres Git';

  @override
  String get premiumGitFiltersSubtitle => 'Prise en charge des filtres git dont git-lfs,\ngit-crypt, et d\'autres à venir.';

  @override
  String get premiumGitLfsFilter => 'Filtre git-lfs';

  @override
  String get premiumGitCryptFilter => 'Filtre git-crypt';

  @override
  String get premiumMoreFiltersSoon => 'Plus de filtres à venir';

  @override
  String get premiumGitHooksTitle => 'Git Hooks';

  @override
  String get premiumGitHooksSubtitle => 'Exécutez les hooks pre-commit automatiquement\navant chaque synchronisation.';

  @override
  String get premiumHookTrailingWhitespace => 'trailing-whitespace';

  @override
  String get premiumHookEndOfFileFixer => 'end-of-file-fixer';

  @override
  String get premiumHookCheckYamlJson => 'check-yaml / check-json';

  @override
  String get premiumHookMixedLineEnding => 'mixed-line-ending';

  @override
  String get premiumHookDetectPrivateKey => 'detect-private-key';

  @override
  String get premiumIndieDevTitle => 'Built by one developer';

  @override
  String get premiumIndieDevSubtitle => 'GitSync is an independent project, not a company. Buying Premium pays for the time that goes into it.';

  @override
  String get switchToClientMode => 'Passer en mode client…';

  @override
  String get switchToSyncMode => 'Passer en mode sync…';

  @override
  String get defaultTo => 'Par défaut';

  @override
  String get clientMode => 'Mode client';

  @override
  String get clientModeDescription => 'Interface Git étendue\n(Avancé)';

  @override
  String get syncMode => 'Mode sync';

  @override
  String get syncModeDescription => 'Synchronisation automatique\n(Débutant)';

  @override
  String get syncNow => 'Sync les modifications';

  @override
  String get syncAllChanges => 'Sync toutes les modifications';

  @override
  String get stageAndCommit => 'Préparer et valider';

  @override
  String get downloadChanges => 'Télécharger les modifications';

  @override
  String get uploadChanges => 'Téléverser les modifications';

  @override
  String get downloadAndOverwrite => 'Télécharger + Écraser';

  @override
  String get uploadAndOverwrite => 'Téléverser + Écraser';

  @override
  String get fetchRemote => 'Récupérer %s';

  @override
  String get pullChanges => 'Récupérer les modifications';

  @override
  String get pushChanges => 'Envoyer les modifications';

  @override
  String get updateSubmodules => 'MAJ sous-modules';

  @override
  String get forcePush => 'Push forcé';

  @override
  String get forcePushing => 'Push forcé…';

  @override
  String get confirmForcePush => 'Confirmer le push forcé';

  @override
  String get confirmForcePushMsg =>
      'Voulez-vous vraiment forcer l\'envoi de ces modifications ? Tous les conflits de fusion en cours seront abandonnés.';

  @override
  String get forcePull => 'Pull forcé';

  @override
  String get forcePulling => 'Pull forcé…';

  @override
  String get confirmForcePull => 'Confirmer le pull forcé';

  @override
  String get confirmForcePullMsg =>
      'Voulez-vous vraiment forcer la récupération de ces modifications ? Tous les conflits de fusion en cours seront ignorés.';

  @override
  String get localHistoryOverwriteWarning => 'Cette action écrasera l\'historique local et ne pourra pas être annulée.';

  @override
  String get forcePushPullMessage => 'Veuillez ne pas fermer ou quitter l\'application tant que le processus n\'est pas terminé.';

  @override
  String get manualSync => 'Synchronisation manuelle';

  @override
  String get manualSyncMsg => 'Sélectionnez les fichiers que vous souhaitez synchroniser';

  @override
  String get commit => 'Valider';

  @override
  String get unstage => 'Désindexer';

  @override
  String get stage => 'Indexer';

  @override
  String get selectAll => 'Tout sélectionner';

  @override
  String get deselectAll => 'Tout désélectionner';

  @override
  String get noUncommittedChanges => 'Aucune modification non validée';

  @override
  String get discardChanges => 'Ignorer les modifications';

  @override
  String get discardChangesTitle => 'Ignorer les modifications ?';

  @override
  String get discardChangesMsg => 'Voulez-vous vraiment ignorer toutes les modifications apportées à \"%s\"?';

  @override
  String get mergeConflictItemMessage => 'Il y a un conflit de fusion ! Appuyez pour résoudre';

  @override
  String get conflictingFiles => 'Conflicting files';

  @override
  String get mergeConflict => 'Conflit de fusion';

  @override
  String get mergeDialogMessage => 'Utilisez l\'éditeur pour résoudre les conflits de fusion';

  @override
  String get commitMessage => 'Message de commit';

  @override
  String get abortMerge => 'Abandonner la fusion';

  @override
  String get resolveLater => 'Résoudre plus tard';

  @override
  String get keepChanges => 'Conserver les modifications';

  @override
  String get current => 'Actuel';

  @override
  String get both => 'Les deux';

  @override
  String get remote => 'Distant';

  @override
  String get incoming => 'Entrant';

  @override
  String get merge => 'Fusionner';

  @override
  String get resolve => 'Résoudre';

  @override
  String get merging => 'Fusion en cours…';

  @override
  String get resolving => 'Résolution…';

  @override
  String get clearSelection => 'Effacer la sélection';

  @override
  String get keepSelected => 'Garder la sélection';

  @override
  String get resolveAll => 'Tout résoudre';

  @override
  String get allCurrent => 'Tout actuel';

  @override
  String get allIncoming => 'Tout entrant';

  @override
  String get iosClearDataTitle => 'Est-ce une nouvelle installation ?';

  @override
  String get iosClearDataMsg =>
      'Nous avons détecté qu\'il pourrait s\'agir d\'une réinstallation, mais il pourrait aussi s\'agir d\'une fausse alerte. Sur iOS, votre Trousseau n\'est pas effacé lorsque vous supprimez et réinstallez l\'application, donc certaines données peuvent encore être stockées en toute sécurité.\n\nSi ce n\'est pas une nouvelle installation, ou si vous ne souhaitez pas réinitialiser, vous pouvez ignorer cette étape en toute sécurité.';

  @override
  String get clearDataConfirmTitle => 'Confirmer la réinitialisation des données de l\'application';

  @override
  String get clearDataConfirmMsg =>
      'Cela supprimera définitivement toutes les données de l\'application, y compris les entrées du Trousseau. Êtes-vous sûr de vouloir continuer ?';

  @override
  String get iosClearDataAction => 'Tout effacer';

  @override
  String get legacyAppUserDialogTitle => 'Bienvenue dans la nouvelle version !';

  @override
  String get legacyAppUserDialogMessagePart1 =>
      'Nous avons reconstruit l\'application à partir de zéro pour de meilleures performances et une croissance future.';

  @override
  String get legacyAppUserDialogMessagePart2 =>
      'Malheureusement, vos anciens paramètres ne peuvent pas être transférés, vous devrez donc tout reconfigurer.\n\nToutes vos fonctionnalités préférées sont toujours là. La prise en charge de plusieurs dépôts fait désormais partie d\'une petite mise à niveau unique qui contribue à soutenir le développement continu.';

  @override
  String get legacyAppUserDialogMessagePart3 => 'Merci de votre fidélité :)';

  @override
  String get setUp => 'Configurer';

  @override
  String get welcomeSetupPrompt => 'Souhaitez-vous faire une configuration rapide pour commencer ?';

  @override
  String get welcomePositive => 'Allons-y';

  @override
  String get welcomeNegative => 'Je connais déjà';

  @override
  String get notificationDialogTitle => 'Activer les notifications';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsSubtitle => 'Choose which system notifications GitSync can send';

  @override
  String get notificationsRowSubtitle => 'System alerts for sync, conflicts, errors and retries';

  @override
  String get notificationsOnCount => '%s on';

  @override
  String get notificationsSyncStatus => 'Sync status';

  @override
  String get notificationsNetworkRetries => 'Network retries';

  @override
  String get notificationsActivityTitle => 'Activity & progress';

  @override
  String get notificationsActivitySubtitle => 'Sync scheduled, in progress, detecting changes, syncing, resolving merge';

  @override
  String get notificationsCompletionTitle => 'Completion';

  @override
  String get notificationsCompletionSubtitle => 'Repository synced, sync not required';

  @override
  String get notificationsRetryWarningsTitle => 'Retry warnings';

  @override
  String get notificationsRetryWarningsSubtitle => 'Poor network or unavailable, will retry';

  @override
  String get notificationsManualRetryTitle => 'Manual retry errors';

  @override
  String get notificationsManualRetrySubtitle => 'Poor network or unavailable, please try again';

  @override
  String get notificationsRetryCompletedTitle => 'Retry completed';

  @override
  String get notificationsRetryCompletedSubtitle => 'Queued operation completed';

  @override
  String get notificationsEssential => 'Essential';

  @override
  String get notificationsEssentialSubtitle => 'Important alerts. Turning these off requires confirmation';

  @override
  String get notificationsEssentialDisclaimer => 'Essential notifications are strongly recommended, but you can still turn them off.';

  @override
  String get notificationsSyncBlockedTitle => 'Sync blocked';

  @override
  String get notificationsSyncBlockedSubtitle => 'Sync can\'t start because of credentials, repo, or conflict';

  @override
  String get notificationsMergeConflictTitle => 'Conflict alert';

  @override
  String get notificationsMergeConflictSubtitle => 'Tap to fix notification when a background pull or push hits a merge conflict';

  @override
  String get notificationsBugReportTitle => 'Bug report notification';

  @override
  String get notificationsBugReportSubtitle => 'Alert for unexpected errors with a shortcut to send a bug report';

  @override
  String get notificationsDisableSyncBlockedTitle => 'Turn off sync blocked alerts?';

  @override
  String get notificationsDisableSyncBlockedMessage => 'You may miss alerts when sync can\'t start.';

  @override
  String get notificationsDisableMergeConflictTitle => 'Turn off merge conflict alerts?';

  @override
  String get notificationsDisableMergeConflictMessage => 'You may miss the tap to fix alert when a background sync hits a merge conflict.';

  @override
  String get notificationsDisableBugReportTitle => 'Turn off bug report notifications?';

  @override
  String get notificationsDisableBugReportMessage => 'You may miss alerts for unexpected errors and prompts to send a bug report.';

  @override
  String get notificationsTurnOff => 'Turn off';

  @override
  String get allFilesAccessDialogTitle => 'Activer \"Accès à tous les fichiers\"';

  @override
  String get authorDetailsPromptTitle => 'Détails de l\'auteur requis';

  @override
  String get authorDetailsPromptMessage =>
      'Votre nom ou e-mail d\'auteur est manquant. Veuillez les mettre à jour dans les paramètres du dépôt avant de synchroniser.';

  @override
  String get authorDetailsShowcasePrompt => 'Renseignez vos détails d\'auteur';

  @override
  String get goToSettings => 'Aller aux paramètres';

  @override
  String get onboardingSyncSettingsTitle => 'Paramètres de synchro';

  @override
  String get onboardingSyncSettingsSubtitle => 'Choisissez comment synchroniser vos dépôts.';

  @override
  String get onboardingAppSyncFeatureOpen => 'Déclencher la synchro à l\'ouverture de l\'app';

  @override
  String get onboardingAppSyncFeatureClose => 'Déclencher la synchro à la fermeture de l\'app';

  @override
  String get onboardingAppSyncFeatureSelect => 'Sélectionner les apps à surveiller';

  @override
  String get onboardingScheduledSyncFeatureFreq => 'Définir la fréquence de synchro';

  @override
  String get onboardingScheduledSyncFeatureCustom => 'Choisir des intervalles personnalisés sur Android';

  @override
  String get onboardingScheduledSyncFeatureBg => 'Fonctionne en arrière-plan';

  @override
  String get onboardingQuickSyncFeatureTile => 'Synchro via la vignette de réglages rapides';

  @override
  String get onboardingQuickSyncFeatureShortcut => 'Synchro via les raccourcis de l\'app';

  @override
  String get onboardingQuickSyncFeatureWidget => 'Synchro via le widget d\'écran d\'accueil';

  @override
  String get onboardingOtherSyncFeatureAndroid => 'Intents Android';

  @override
  String get onboardingOtherSyncFeatureIos => 'Intents iOS';

  @override
  String get onboardingOtherSyncDescription => 'Explore additional sync methods for your platform';

  @override
  String get onboardingTapToConfigure => 'Tap to configure';

  @override
  String get showcaseGlobalSettingsTitle => 'Paramètres globaux';

  @override
  String get showcaseGlobalSettingsSubtitle => 'Vos préférences et outils à l\'échelle de l\'app.';

  @override
  String get showcaseGlobalSettingsFeatureTheme => 'Ajuster le thème, la langue et les options d\'affichage';

  @override
  String get showcaseGlobalSettingsFeatureBackup => 'Sauvegarder ou restaurer votre configuration';

  @override
  String get showcaseGlobalSettingsFeatureSetup => 'Relancer la configuration guidée ou la visite';

  @override
  String get showcaseSyncProgressTitle => 'Statut de la synchro';

  @override
  String get showcaseSyncProgressSubtitle => 'Voyez ce qui se passe en un coup d\'œil.';

  @override
  String get showcaseSyncProgressFeatureWatch => 'Suivez les opérations de synchro en temps réel';

  @override
  String get showcaseSyncProgressFeatureConfirm => 'Confirme quand une synchro réussit';

  @override
  String get showcaseSyncProgressFeatureErrors => 'Tapez pour voir les erreurs ou ouvrir le journal';

  @override
  String get showcaseAddMoreTitle => 'Vos conteneurs';

  @override
  String get showcaseAddMoreSubtitle => 'Gérez plusieurs dépôts en un seul endroit.';

  @override
  String get showcaseAddMoreFeatureSwitch => 'Basculez instantanément entre les conteneurs';

  @override
  String get showcaseAddMoreFeatureManage => 'Renommez ou supprimez les conteneurs selon vos besoins';

  @override
  String get showcaseAddMoreFeaturePremium => 'Ajoutez plus de conteneurs avec Premium';

  @override
  String get showcaseControlTitle => 'Contrôles de synchro';

  @override
  String get showcaseControlSubtitle => 'Vos outils de synchronisation et de validation.';

  @override
  String get showcaseControlFeatureSync => 'Déclencher une synchro manuelle d\'une tape';

  @override
  String get showcaseControlFeatureHistory => 'Voir l\'historique des validations récentes';

  @override
  String get showcaseControlFeatureConflicts => 'Résoudre les conflits de fusion';

  @override
  String get showcaseControlFeatureMore => 'Accéder au push forcé, pull forcé, etc.';

  @override
  String get showcaseAutoSyncTitle => 'Synchro automatique';

  @override
  String get showcaseAutoSyncSubtitle => 'Gardez vos dépôts synchronisés automatiquement.';

  @override
  String get showcaseAutoSyncFeatureApp => 'Synchroniser quand des apps sélectionnées s\'ouvrent ou se ferment';

  @override
  String get showcaseAutoSyncFeatureSchedule => 'Planifier des synchronisations périodiques en arrière-plan';

  @override
  String get showcaseAutoSyncFeatureQuick => 'Synchroniser via les vignettes rapides, raccourcis ou widgets';

  @override
  String get showcaseAutoSyncFeaturePremium => 'Débloquez des vitesses de synchro améliorées avec Premium';

  @override
  String get showcaseSetupGuideTitle => 'Configuration et guide';

  @override
  String get showcaseSetupGuideSubtitle => 'Revisitez le guide à tout moment.';

  @override
  String get showcaseSetupGuideFeatureSetup => 'Relancer la configuration guidée';

  @override
  String get showcaseSetupGuideFeatureTour => 'Faire une visite rapide des points forts de l\'interface';

  @override
  String get showcaseRepoTitle => 'Votre dépôt';

  @override
  String get showcaseRepoSubtitle => 'Votre centre de commande pour gérer ce dépôt.';

  @override
  String get showcaseRepoFeatureAuth => 'Authentifiez-vous avec votre fournisseur git';

  @override
  String get showcaseRepoFeatureDir => 'Changez ou sélectionnez votre dossier local';

  @override
  String get showcaseRepoFeatureBrowse => 'Parcourez et éditez les fichiers directement';

  @override
  String get showcaseRepoFeatureRemote => 'Voir ou modifier l\'URL du dépôt distant';

  @override
  String get onboardingClientMode => 'Mode Client';

  @override
  String get onboardingClientModeDescription => 'Tout ce que vous attendez d\'un client git';

  @override
  String get onboardingClientFeatureBranch => 'Gestion des branches';

  @override
  String get onboardingClientFeatureCommit => 'Validation et push manuels';

  @override
  String get onboardingClientFeatureDiff => 'Visualisateur de différences';

  @override
  String get onboardingSyncMode => 'Mode Synchronisation';

  @override
  String get onboardingSyncModeDescription => 'Synchronisation automatique des fichiers en arrière-plan';

  @override
  String get onboardingSyncFeatureAutoCommit => 'Validation et push automatiques';

  @override
  String get onboardingSyncFeatureBackground => 'Fonctionnement en arrière-plan';

  @override
  String get onboardingSyncFeatureConflict => 'Résolution facile des conflits';

  @override
  String get onboardingFileExplorer => 'Explorateur de fichiers';

  @override
  String get onboardingBrowseFeatureHidden => 'Voir les fichiers cachés';

  @override
  String get onboardingBrowseFeatureLog => 'Voir le journal git';

  @override
  String get onboardingBrowseFeatureIgnore => 'Désindexer et ignorer des fichiers';

  @override
  String get onboardingCodeEditor => 'Éditeur de code';

  @override
  String get onboardingEditFeatureSyntax => 'Coloration syntaxique';

  @override
  String get onboardingEditFeatureAutosave => 'Sauvegarde automatique';

  @override
  String get onboardingEditFeatureExperimental => 'Fonctionnalité expérimentale';

  @override
  String get onboardingNotificationDescription => 'Les notifications vous informent de :';

  @override
  String get onboardingNotificationFeatureSync => 'Mises à jour du statut de synchro';

  @override
  String get onboardingNotificationFeatureConflict => 'Alertes de conflit de fusion';

  @override
  String get onboardingNotificationFeatureBug => 'Signalements de bugs';

  @override
  String get onboardingNotificationDefault => 'Toutes les notifications sont désactivées par défaut.';

  @override
  String get onboardingFileAccessDescription => 'L\'accès aux fichiers est nécessaire pour :';

  @override
  String get onboardingFileAccessFeatureSync => 'Synchroniser votre dépôt';

  @override
  String get onboardingFileAccessFeatureReadWrite => 'Lire et écrire des fichiers';

  @override
  String get onboardingFileAccessFeatureDirectory => 'Accéder à votre dossier sélectionné';

  @override
  String get onboardingPremiumFeatures => 'Fonctionnalités Premium';

  @override
  String get onboardingWelcomeTitle => 'Synchronisation sans effort';

  @override
  String get onboardingWelcomeDescWorks => 'Fonctionne\n';

  @override
  String get onboardingWelcomeDescBackground => 'en arrière-plan,\n';

  @override
  String get onboardingWelcomeDescYourWork => 'votre travail\n';

  @override
  String get onboardingWelcomeDescFocus => 'toujours au premier plan';

  @override
  String get onboardingChooseYourFocus => 'Choisissez votre objectif';

  @override
  String get onboardingChangeLaterInSettings => 'Vous pourrez modifier cela plus tard dans les paramètres';

  @override
  String get onboardingBrowseEditTitle => 'Parcourir et éditer';

  @override
  String get onboardingBrowseEditSubtitle => 'Outils intégrés pour vos fichiers';

  @override
  String get onboardingAlmostThereTitle => 'Plus qu\'un pas !';

  @override
  String get onboardingAlmostThereSubtitle => 'Voici la suite :';

  @override
  String get onboardingStepAuthenticate => 'Authentifiez-vous avec votre fournisseur Git';

  @override
  String get onboardingStepClone => 'Clonez un dépôt sur votre appareil';

  @override
  String get onboardingStepSyncSettings => 'Configurez vos paramètres de synchronisation';

  @override
  String get onboardingStepWiki => 'Consultez le wiki si besoin d\'aide';

  @override
  String get onboardingStepAllSet => 'Et vous serez fin prêt !';

  @override
  String get onboardingAuthTitle => 'Authentification';

  @override
  String get onboardingAuthSubtitle => 'Authentifiez-vous avec votre fournisseur git';

  @override
  String get onboardingLaunchWiki => 'Lancer le wiki';

  @override
  String get onboardingHowYouFoundUsTitle => 'Comment avez-vous découvert GitSync ?';

  @override
  String get onboardingHowYouFoundUsSubtitle => 'Aidez-nous à comprendre d\'où viennent nos utilisateurs (sélectionnez tout ce qui s\'applique)';

  @override
  String get sourceReddit => 'Reddit';

  @override
  String get sourceYoutube => 'YouTube';

  @override
  String get sourceDiscord => 'Discord';

  @override
  String get sourceMedium => 'Medium';

  @override
  String get sourceGoogle => 'Google Search';

  @override
  String get sourceGithubFdroid => 'GitHub / F-Droid';

  @override
  String get sourceStore => 'Play Store / App Store';

  @override
  String get sourceWordOfMouth => 'Bouche-à-oreille';

  @override
  String get sourceAdvertisements => 'Publicités';

  @override
  String get sourceObsidian => 'Plugin Git Obsidian';

  @override
  String get sourceAiSearch => 'Recherche IA (ChatGPT, Claude, Grok)';

  @override
  String get sourceOther => 'Autre';

  @override
  String get sourceOtherHint => 'Dites-nous où';

  @override
  String get currentBranch => 'Branche actuelle';

  @override
  String get detachedHead => 'Tête détachée';

  @override
  String get unbornBranch => 'Branche à naître';

  @override
  String get commitsNotFound => 'Aucun commit trouvé…';

  @override
  String get filesNotFound => 'No files found…';

  @override
  String get repoNotFound => 'Aucun dépôt trouvé…';

  @override
  String get committed => 'validé';

  @override
  String get additions => '%s ++';

  @override
  String get deletions => '%s --';

  @override
  String get modifyRemoteUrl => 'Modifier l\'URL distante';

  @override
  String get modify => 'Modifier';

  @override
  String get remoteUrl => 'URL du dépôt distant';

  @override
  String get setRemoteUrl => 'Définir l\'URL distante';

  @override
  String get launchInBrowser => 'Ouvrir dans le navigateur';

  @override
  String get auth => 'AUTH';

  @override
  String get openFileExplorer => 'Parcourir & Modifier';

  @override
  String get syncSettings => 'Paramètres de sync';

  @override
  String get enableApplicationObserver => 'Paramètres de synchronisation de l\'appli';

  @override
  String get appSyncDescription => 'Synchronisation automatique quand l\'app sélectionnée est ouverte ou fermée';

  @override
  String get appSyncIosDescription => 'Synchronisation automatique quand GitSync est ouvert ou fermé';

  @override
  String get iosAppSyncDocsLinkText => 'Synchroniser lors de l\'ouverture/fermeture d\'autres applications';

  @override
  String get accessibilityServiceDisclosureTitle => 'Avis de service d\'accessibilité';

  @override
  String get accessibilityServiceDisclosureMessage =>
      'Pour améliorer votre expérience,\nGitSync utilise le service d\'accessibilité d\'Android pour détecter quand les applications sont ouvertes ou fermées.\n\nCela nous aide à fournir des fonctionnalités personnalisées sans stocker ni partager de données.\n\nᴠᴇᴜɪʟʟᴇᴢ ᴀᴄᴛɪᴠᴇʀ ɢɪᴛsʏɴᴄ sᴜʀ ʟᴀ ᴘʀᴏᴄʜᴀɪɴᴇ Éᴄʀᴀɴ';

  @override
  String get search => 'Rechercher';

  @override
  String get searchEllipsis => 'Rechercher…';

  @override
  String get applicationNotSet => 'Choisir app(s)';

  @override
  String get selectApplication => 'Sélectionner l\'application(s)';

  @override
  String get multipleApplicationSelected => 'Sélectionné (%s)';

  @override
  String get saveApplication => 'Enregistrer';

  @override
  String get syncOnAppClosed => 'Synchroniser à la fermeture des applications';

  @override
  String get syncOnAppOpened => 'Synchroniser à l\'ouverture des applications';

  @override
  String get iosSyncOnAppClosed => 'Synchroniser à la fermeture de GitSync';

  @override
  String get iosSyncOnAppOpened => 'Synchroniser à l\'ouverture de GitSync';

  @override
  String get scheduledSyncSettings => 'Paramètres de sync planifiée';

  @override
  String get scheduledSyncDescription => 'Synchronise automatiquement en arrière-plan';

  @override
  String get tabHome => 'Accueil';

  @override
  String get iosDefaultSyncRate => 'quand iOS le permet';

  @override
  String get every => 'tous les';

  @override
  String get scheduledSync => 'Synchro planifiée';

  @override
  String get custom => 'Personnalisé';

  @override
  String get interval15min => '15 min';

  @override
  String get interval30min => '30 min';

  @override
  String get interval1hour => '1 h';

  @override
  String get interval6hours => '6 h';

  @override
  String get interval12hours => '12 h';

  @override
  String get interval1day => '1 jour';

  @override
  String get interval1week => '1 semaine';

  @override
  String get minutes => 'minute(s)';

  @override
  String get hours => 'heure(s)';

  @override
  String get days => 'jour(s)';

  @override
  String get weeks => 'semaine(s)';

  @override
  String get enhancedScheduledSync => 'Synchronisation planifiée améliorée';

  @override
  String get quickSyncSettings => 'Paramètres de synchro rapide';

  @override
  String get quickSyncDescription => 'Synchroniser via des vignettes, raccourcis ou widgets personnalisables';

  @override
  String get otherSyncSettings => 'Autres paramètres de sync';

  @override
  String get useForTileSync => 'Utiliser pour la synchronisation de vignette';

  @override
  String get useForTileManualSync => 'Utiliser pour la synchronisation manuelle de vignette';

  @override
  String get useForShortcutSync => 'Utiliser pour le raccourci de synchro';

  @override
  String get useForShortcutManualSync => 'Utiliser pour le raccourci de synchro manuelle';

  @override
  String get useForWidgetSync => 'Utiliser pour le widget de synchro';

  @override
  String get useForWidgetManualSync => 'Utiliser pour le widget de synchro manuelle';

  @override
  String get syncSection => 'Sync';

  @override
  String get appSync => 'App sync';

  @override
  String get appSyncSummaryOpen => 'On app open';

  @override
  String get appSyncSummaryClose => 'On app close';

  @override
  String get appSyncSummaryOpenClose => 'On app open and close';

  @override
  String get appSyncDebounceSection => 'Debounce';

  @override
  String get appSyncDebounceLabel => 'At most one sync per';

  @override
  String get appSyncDebounceDescriptionOff => 'Syncs every time an app opens or closes.';

  @override
  String get appSyncDebounceDescription => 'Switching apps quickly won\'t trigger repeated syncs. GitSync syncs at most once every %s.';

  @override
  String get setupFinishTitle => 'Finish setup';

  @override
  String get setupRequiredCount => '%s required';

  @override
  String get setupOptionalCount => '%s optional';

  @override
  String get setupHide => 'Hide';

  @override
  String get setupSignIn => 'Sign in';

  @override
  String get setupAutoSync => 'Auto sync';

  @override
  String get setupRequired => 'Required';

  @override
  String get setupOptional => 'Optional';

  @override
  String get setupNotNow => 'Not now';

  @override
  String get setupUsingOffline => 'Using offline';

  @override
  String get setupManualSyncOnly => 'Manual sync only';

  @override
  String get setupSetUp => 'Set up';

  @override
  String get setupNotSignedIn => 'Not signed in';

  @override
  String get setupAuthCaption => 'Needed to clone private repos, push to a remote, and use issues and PRs.';

  @override
  String get setupLocalOnly => 'None · local only';

  @override
  String get setupAddRemote => 'Add remote';

  @override
  String get setupRepoCaptionSignedIn => 'Clone from your account or a URL, or pick any folder. GitSync can create a repo there.';

  @override
  String get setupRepoCaptionOffline => 'Clone a public repo by URL, or pick any folder. GitSync can create a repo there.';

  @override
  String get setupLocalRepo => 'Local repo';

  @override
  String get setupAppSyncSubtitle => 'Sync when apps open or close';

  @override
  String get setupScheduledSyncSubtitle => 'Sync in the background on a timer';

  @override
  String get setupSyncCaption => 'Without auto sync you can still sync any time with the Sync button or Quick Sync.';

  @override
  String get permissionRequired => 'Permission required';

  @override
  String get accessibilityService => 'Accessibility service';

  @override
  String get accessibilityServiceRequired => 'Accessibility service required';

  @override
  String get accessibilityServiceDescription =>
      'GitSync uses Android\'s Accessibility Service to detect when your selected apps are opened or closed.';

  @override
  String get enableAccessibilityService => 'Enable accessibility service';

  @override
  String get appsLabel => 'Apps';

  @override
  String get noApplicationsFound => 'No applications found';

  @override
  String get quickSync => 'Quick sync';

  @override
  String get quickSyncOnCount => '%s on';

  @override
  String get otherSyncSettingsSubtitle => 'Explore additional sync methods for your platform';

  @override
  String get syncMinute => 'minute';

  @override
  String get syncMinutes => 'minutes';

  @override
  String get syncHour => 'hour';

  @override
  String get syncHours => 'hours';

  @override
  String get syncDay => 'day';

  @override
  String get syncDays => 'days';

  @override
  String get syncWeek => 'week';

  @override
  String get syncWeeks => 'weeks';

  @override
  String get remoteAuthMismatchTitle => 'L\'authentification ne fonctionnera pas avec ce dépôt distant';

  @override
  String get remoteAuthMismatchUsesSsh => 'Ce dépôt distant utilise SSH — tapez pour changer';

  @override
  String get remoteAuthMismatchUsesHttps => 'Ce dépôt distant utilise HTTPS ou OAuth — tapez pour changer';

  @override
  String get selectYourGitProviderAndAuthenticate => 'Sélectionnez votre fournisseur Git et authentifiez-vous';

  @override
  String get oauthProviders => 'Fournisseurs oAuth';

  @override
  String get gitProtocols => 'Protocoles Git';

  @override
  String get oauthNoAffiliation => 'Authentification via des tiers ;\naucune affiliation ou approbation implicite.';

  @override
  String get replacesExistingAuth => 'Remplace l\'authentification\nexistante du conteneur';

  @override
  String get oauth => 'OAuth';

  @override
  String get copyFromContainer => 'Copier du conteneur';

  @override
  String get or => 'ou';

  @override
  String get enterPAT => 'Saisir un Personal Access Token';

  @override
  String get usePAT => 'Utiliser PAT';

  @override
  String get oauthAllRepos => 'OAuth (Tous les dépôts)';

  @override
  String get oauthScoped => 'OAuth (Limité)';

  @override
  String get ensureTokenScope => 'Assurez-vous que votre jeton inclut la portée \"repo\" pour une fonctionnalité complète.';

  @override
  String get user => 'utilisateur';

  @override
  String get exampleUser => 'JeanDupont12';

  @override
  String get token => 'jeton';

  @override
  String get exampleToken => 'ghp_1234abcd5678efgh';

  @override
  String get login => 'connexion';

  @override
  String get pubKey => 'clé publique';

  @override
  String get privKey => 'clé privée';

  @override
  String get passphrase => 'Phrase de passe';

  @override
  String get privateKey => 'Clé privée';

  @override
  String get sshPubKeyExample => 'ssh-ed25519 AABBCCDDEEFF112233445566';

  @override
  String get sshPrivKeyExample => '-----BEGIN OPENSSH PRIVATE KEY----- AABBCCDDEEFF112233445566';

  @override
  String get generateKeys => 'générer des clés';

  @override
  String get confirmKeySaved => 'confirmer que la clé publique a été enregistrée';

  @override
  String get copiedText => 'Texte copié !';

  @override
  String get confirmPrivKeyCopy => 'Confirmer la copie de la clé privée';

  @override
  String get confirmPrivKeyCopyMsg =>
      'Êtes-vous sûr de vouloir copier votre clé privée dans le presse-papiers ?\n\nToute personne ayant accès à cette clé peut contrôler votre compte. Assurez-vous de la coller uniquement dans des emplacements sécurisés et de vider votre presse-papiers par la suite.';

  @override
  String get understood => 'Compris';

  @override
  String get importPrivateKey => 'Importer la clé privée';

  @override
  String get importPrivateKeyMsg =>
      'Collez votre clé privée ci-dessous pour utiliser un compte existant.\n\nAssurez-vous de coller la clé dans un environnement sécurisé, car toute personne ayant accès à cette clé peut contrôler votre compte.';

  @override
  String get sshAuthKeyTypes =>
      'Supports OpenSSH Ed25519, ECDSA, and RSA keys. PEM RSA and ECDSA keys also work. Passphrase is optional. DSA and FIDO security keys are not supported.';

  @override
  String get importKey => 'importer';

  @override
  String get cloneRepo => 'Cloner le dépôt distant';

  @override
  String get clone => 'cloner';

  @override
  String get chooseHowToClone => 'Choisissez comment cloner le dépôt :';

  @override
  String get directCloningMsg => 'Clonage direct : Clone le dépôt dans le dossier sélectionné';

  @override
  String get nestedCloningMsg => 'Clonage imbriqué : Crée un dossier nommé d\'après le dépôt dans le dossier sélectionné';

  @override
  String get directClone => 'Clone direct';

  @override
  String get nestedClone => 'Clone imbriqué';

  @override
  String get gitRepoUrlHint => 'https://git.abc/xyz.git';

  @override
  String get invalidRepositoryUrlTitle => 'URL de dépôt invalide !';

  @override
  String get invalidRepositoryUrlMessage => 'URL de dépôt invalide !';

  @override
  String get cloneAnyway => 'Cloner quand même';

  @override
  String get iHaveALocalRepository => 'J\'ai un dépôt local';

  @override
  String get cloningRepository => 'Clonage du dépôt…';

  @override
  String get cloneMessagePart1 => 'NE QUITTEZ PAS CET ÉCRAN';

  @override
  String get cloneMessagePart2 => 'Cela peut prendre un certain temps en fonction de la taille de votre dépôt\n';

  @override
  String get selectCloneDirectory => 'Sélectionnez un dossier pour cloner dedans';

  @override
  String get confirmCloneOverwriteTitle => 'Dossier non vide';

  @override
  String get confirmCloneOverwriteMsg => 'Le dossier que vous avez sélectionné contient déjà des fichiers. Le cloner dedans écrasera son contenu.';

  @override
  String get confirmCloneOverwriteWarning => 'Cette action est irréversible.';

  @override
  String get confirmCloneOverwriteAction => 'Écraser';

  @override
  String get repoSearchLimits => 'Limites de recherche';

  @override
  String get repoSearchLimitsDescription =>
      'La recherche examine uniquement les 100 premiers dépôts. Si le dépôt attendu n\'apparaît pas, clonez-le directement via son URL HTTPS ou SSH.';

  @override
  String get advancedOptions => 'Options avancées';

  @override
  String get shallowClone => 'Clone superficiel (Profondeur)';

  @override
  String get bareClone => 'Clone nu';

  @override
  String get cloneDepthPlaceholder => 'complet';

  @override
  String get addRepositorySheetTitle => 'Add repository';

  @override
  String get setUpRepositorySheetTitle => 'Set up repository';

  @override
  String get addRepositorySheetSubtitle => 'Adds a new repository to the sidebar, named after the repo. Your other repositories aren\'t changed.';

  @override
  String get changeRepositorySheetTitle => 'Change repository';

  @override
  String get changeRepositorySheetSubtitle =>
      'Points %s at a different repo or folder. Auth and sync settings stay the same, and nothing on disk is deleted.';

  @override
  String get setUpRepositorySheetSubtitle => 'Clone a repo or pick a folder on this device. You can change it later in repository settings.';

  @override
  String get repoSheetNoAuth => 'None · public repos and local folders only';

  @override
  String get repoSheetUrlTab => 'URL';

  @override
  String get repoSheetLocalTab => 'Local';

  @override
  String get repoSheetSearchRepos => 'Search your repos…';

  @override
  String get repoSheetRepositoriesCount => '%s repositories';

  @override
  String get repoSheetSignInToBrowseTitle => 'Sign in to browse your repos';

  @override
  String get repoSheetSignInToBrowseBody =>
      'Sign in with GitHub, GitLab, Gitea or Codeberg to pick from a list, or copy auth from another repository. You can still clone public repos by URL.';

  @override
  String get repoSheetUseUrl => 'Use URL';

  @override
  String get repoSheetSignIn => 'Sign in';

  @override
  String get repoSheetUrlEmptyHint => 'HTTPS or SSH. Paste from your git host.';

  @override
  String get repoSheetUrlInvalid => 'That doesn\'t look like a git URL';

  @override
  String get repoSheetUrlKind => '%s URL';

  @override
  String get repoSheetUrlSshMismatch => 'SSH URL, but this repo is set up for OAuth. Use the HTTPS URL, or switch auth to SSH.';

  @override
  String get repoSheetContinue => 'Continue';

  @override
  String get repoSheetLocalSetupTitle => 'Start with a folder on this phone';

  @override
  String get repoSheetLocalOpenTitle => 'Open a folder on this device';

  @override
  String get repoSheetLocalSetupBodySignedIn => 'Pick your vault or notes folder. We\'ll create a private repo for it and set up sync.';

  @override
  String get repoSheetLocalSetupBody => 'Pick your vault or notes folder. GitSync will keep your history here, and you can add a server later.';

  @override
  String get repoSheetLocalOpenBody =>
      'Pick a folder that\'s already a git repo. If it isn\'t one yet, GitSync can set it up and you can add a remote later.';

  @override
  String get repoSheetChooseFolder => 'Choose folder';

  @override
  String get repoSheetLocation => 'Location';

  @override
  String get repoSheetLocalFolder => 'Local folder';

  @override
  String get repoSheetCreateFolder => 'Create \"%s\" folder';

  @override
  String get repoSheetCreateFolderSubtitle => 'Clone into a new folder inside the one you picked';

  @override
  String get repoSheetDirectFolderWarning => 'Contents of the selected folder will be replaced by the repository.';

  @override
  String get repoSheetHistory => 'History';

  @override
  String get repoSheetFullHistory => 'Full history';

  @override
  String get repoSheetRecentOnly => 'Recent only';

  @override
  String get repoSheetLatestCommitOnly => 'Latest commit only';

  @override
  String get repoSheetLastCommits => 'Last %s commits';

  @override
  String get repoSheetShallowHelper => 'Faster and smaller. Older commits won\'t be in the history view, but syncing works as normal.';

  @override
  String get repoSheetFullHistoryHelper => 'Downloads every commit. Needed to browse the full history offline.';

  @override
  String get repoSheetBareCloneSubtitle => 'Git data only, no working files. You won\'t be able to edit files.';

  @override
  String get repoSheetBranch => 'Branch';

  @override
  String get repoSheetCheckOut => 'Check out';

  @override
  String get repoSheetGitRepoFound => 'Git repository found';

  @override
  String get repoSheetLocalNotGit =>
      'This folder isn\'t a git repository yet. GitSync will set it up here and create a private repo if you\'re signed in.';

  @override
  String get repoSheetUseThisFolder => 'Use this folder';

  @override
  String get repoSheetSetUpRepoHere => 'Set up repo here';

  @override
  String get repoSheetAddButton => 'Add repository';

  @override
  String get repoSheetSetUpAndAdd => 'Set up & add';

  @override
  String get repoSheetNoReposFound => 'No repositories found';

  @override
  String get repoSheetCloning => 'Cloning…';

  @override
  String get repoSheetKeepOpen => 'Keep GitSync open until the clone finishes.';

  @override
  String get repoSheetReplaceRepo => '%s will switch to this repo.';

  @override
  String get repoSheetReplaceRepoRename => '%s will switch to this repo and show as %s in the sidebar.';

  @override
  String get repoSheetReplaceFolder => '%s will switch to this folder.';

  @override
  String get repoSheetReplaceFolderRename => '%s will switch to this folder and show as %s in the sidebar.';

  @override
  String get cloneStageReceivingObjects => 'Receiving objects';

  @override
  String get cloneStageResolvingDeltas => 'Resolving deltas';

  @override
  String get cloneStageCheckingOutFiles => 'Checking out files';

  @override
  String get repoSheetCloneAndSwitch => 'Clone & switch';

  @override
  String get repoSheetSwitchToThisFolder => 'Switch to this folder';

  @override
  String get repoSheetSetUpAndSwitch => 'Set up & switch';

  @override
  String get sidebarRepositoriesTitle => 'Repositories';

  @override
  String get sidebarRepositoryCount => '%s repositories';

  @override
  String get sidebarSingleRepositoryCount => '1 of 1 repository';

  @override
  String get sidebarPremium => 'Premium';

  @override
  String get sidebarFree => 'Free';

  @override
  String get sidebarCloneOrOpenFolder => 'Clone or open a folder';

  @override
  String get sidebarUnlockMultipleRepos => 'Unlock multiple repositories with Premium';

  @override
  String get sidebarGetPremium => 'Get Premium';

  @override
  String get sidebarPremiumFeatures => 'Multiple repos · Filters · LFS';

  @override
  String get sidebarAppSettings => 'App settings';

  @override
  String get sidebarHelpDocs => 'Help & docs';

  @override
  String get sidebarToPull => 'To pull';

  @override
  String get sidebarToPullCount => '%s to pull';

  @override
  String get sidebarToPush => 'To push';

  @override
  String get sidebarToPushCount => '%s to push';

  @override
  String get sidebarUncommitted => 'Uncommitted';

  @override
  String get repoNotSynced => 'Not synced';

  @override
  String get newRepository => 'New repository';

  @override
  String get choosingWhatToAdd => 'Choosing what to add';

  @override
  String get dangerZone => 'Zone dangereuse';

  @override
  String get removeFromGitSync => 'Remove from GitSync';

  @override
  String get removeFromGitSyncSubtitle => 'Keeps files on disk unless you choose otherwise';

  @override
  String get repositorySettings => 'Paramètres du dépôt';

  @override
  String get repositoryCard => 'Repository';

  @override
  String get edit => 'Edit';

  @override
  String get settings => 'Paramètres';

  @override
  String get signedCommitsLabel => 'Commits signés';

  @override
  String get signedCommitsDescription => 'signer les commits pour vérifier votre identité';

  @override
  String get importCommitKey => 'Importer la clé';

  @override
  String get commitKeyImported => 'Clé importée';

  @override
  String get useSshKey => 'Utiliser la clé AUTH pour la signature des commits';

  @override
  String get syncMessageLabel => 'Message de sync';

  @override
  String get defaultSyncMessageLabel => 'Message de synchronisation par défaut';

  @override
  String get syncMessageDescription => 'utiliser %s pour la date et l\'heure';

  @override
  String get syncMessageTimeFormatLabel => 'Format de l\'heure du message de synchronisation';

  @override
  String get defaultSyncMessageTimeFormatLabel => 'Format horaire du message de synchronisation';

  @override
  String get syncMessageTimeFormatDescription => 'utilise la syntaxe standard de formatage de date et d\'heure';

  @override
  String get remoteLabel => 'distant par défaut';

  @override
  String get defaultRemote => 'origin';

  @override
  String get authorNameLabel => 'nom de l\'auteur';

  @override
  String get defaultAuthorNameLabel => 'nom d\'auteur par défaut';

  @override
  String get authorNameDescription => 'utilisé pour vous identifier dans l\'historique des validations';

  @override
  String get authorName => 'JeanDupont12';

  @override
  String get authorEmailLabel => 'e-mail de l\'auteur';

  @override
  String get defaultAuthorEmailLabel => 'email d\'auteur par défaut';

  @override
  String get authorEmailDescription => 'attaché à vos validations pour l\'attribution';

  @override
  String get authorEmail => 'jean12@dupont.com';

  @override
  String get postFooterLabel => 'pied de page';

  @override
  String get postFooterDescription => 'ajouté aux issues, commentaires et pull requests que vous créez';

  @override
  String get postFooterDialogInfo =>
      'Ce texte est automatiquement ajouté à la fin des issues, commentaires et pull requests que vous créez. Vous pouvez le modifier ou le supprimer dans les paramètres de votre dépôt.\n\nLa valeur par défaut des nouveaux dépôts peut être définie dans les paramètres globaux, sous Valeurs par défaut des dépôts.';

  @override
  String get gitIgnore => '.gitignore';

  @override
  String get gitIgnoreDescription => 'liste des fichiers ou dossiers à ignorer sur tous les appareils';

  @override
  String get gitIgnoreHint => '.trash/\n./…';

  @override
  String get gitInfoExclude => '.git/info/exclude';

  @override
  String get gitInfoExcludeDescription => 'liste des fichiers ou dossiers à ignorer sur cet appareil';

  @override
  String get gitInfoExcludeHint => '.trash/\n./…';

  @override
  String get disableSsl => 'Désactiver le SSL';

  @override
  String get disableSslDescription => 'Désactiver la connexion sécurisée pour les dépôts HTTP';

  @override
  String get disableSslPromptTitle => 'Désactiver le SSL ?';

  @override
  String get disableSslPromptMsg =>
      'L\'adresse que vous avez clonée commence par \"http\" (non sécurisé). La désactivation du SSL correspondra à l\'URL mais réduira la sécurité.';

  @override
  String get optimisedSync => 'Synchro optimisée';

  @override
  String get optimisedSyncDescription => 'Réduire intelligemment les opérations de synchronisation';

  @override
  String get proceedAnyway => 'Continuer quand même ?';

  @override
  String get moreOptions => 'Plus d\'options';

  @override
  String get untrackAll => 'Tout désindexer';

  @override
  String get globalSettings => 'Paramètres globaux';

  @override
  String get darkMode => 'Mode\nsombre';

  @override
  String get lightMode => 'Mode\nclair';

  @override
  String get system => 'Système';

  @override
  String get general => 'General';

  @override
  String get signIns => 'Sign-ins';

  @override
  String get signInsSubtitle => 'Saved sign-ins your repositories share';

  @override
  String get language => 'Langue';

  @override
  String get languageDescription => 'Change the app display language';

  @override
  String get languageSheetSubtitle => 'Choose the app display language';

  @override
  String get browseEditDir => 'Parcourir & Modifier le répertoire';

  @override
  String get browseEditDirDescription => 'Open and edit files in a local directory';

  @override
  String get enableLineWrap => 'Activer le retour à la ligne dans les éditeurs';

  @override
  String get enableLineWrapDescription => 'Wrap long lines in editors instead of scrolling sideways';

  @override
  String get enableAiFeaturesDescription => 'Show the AI chat tab and AI actions';

  @override
  String get excludeFromRecentsDescription => 'Hide GitSync previews from the recent apps list';

  @override
  String get disableMmap => 'Disable Memory Mapped Files';

  @override
  String get disableMmapDescription => 'Work around clone/sync failures on shared storage. Uses more memory and may be slower.';

  @override
  String get excludeFromRecents => 'Exclure des récents';

  @override
  String get backupRestoreTitle => 'Récupération de configuration chiffrée';

  @override
  String get encryptedBackup => 'Sauvegarde chiffrée';

  @override
  String get encryptedRestore => 'Restauration chiffrée';

  @override
  String get backup => 'Sauvegarde';

  @override
  String get restore => 'Restaurer';

  @override
  String get selectBackupLocation => 'Sélectionnez l\'emplacement pour enregistrer la sauvegarde';

  @override
  String get backupFileTemplate => 'backup_%s.gsbak';

  @override
  String get enterPassword => 'Entrez le mot de passe %s';

  @override
  String get invalidPassword => 'Mot de passe invalide';

  @override
  String get encryptedBackupDescription => 'Save app and repository settings to an encrypted file';

  @override
  String get encryptedRestoreDescription => 'Restore app and repository settings from an encrypted file';

  @override
  String get backupSheetSubtitle => 'Save a copy of your GitSync setup to a password-protected file.';

  @override
  String get whatGetsBackedUp => 'What gets backed up';

  @override
  String get backupAppSettings => 'App settings';

  @override
  String get backupAppSettingsDescription => 'Theme, language, AI, sync defaults';

  @override
  String get backupRepositorySettings => 'Repository settings';

  @override
  String get backupRepositorySettingsDescription => 'Remotes, auth, sync, filters, hooks';

  @override
  String get backupContainerList => 'Container list and layout';

  @override
  String get backupContainerListDescription => 'Containers, names and arrangement';

  @override
  String get backupExcludesFiles => 'Repository files and Git history are not included.';

  @override
  String get backupPasswordWarningTitle => 'Password cannot be recovered';

  @override
  String get backupPasswordWarningDescription => 'GitSync does not store this password. You will need it to restore this backup.';

  @override
  String get backupPasswordLabel => 'Password';

  @override
  String get backupPasswordHelper => 'Choose a password for this backup';

  @override
  String get backupPasswordHint => 'Enter a password';

  @override
  String get confirmBackupPasswordLabel => 'Confirm password';

  @override
  String get confirmBackupPasswordHelper => 'Re-enter the same password';

  @override
  String get confirmBackupPasswordHint => 'Re-enter password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get createBackup => 'Create Backup';

  @override
  String get encryptingBackup => 'Encrypting Backup…';

  @override
  String get backupCreatedTitle => 'Backup Created';

  @override
  String get backupCreatedDescription => 'Keep this file and your password somewhere safe.';

  @override
  String get backupFailed => 'Could not create backup';

  @override
  String get restoreSheetSubtitle => 'Restore app and repository settings from a GitSync backup.';

  @override
  String get backupFileLabel => 'Backup file';

  @override
  String get selectBackupFile => 'Select backup file';

  @override
  String get encryptedBackupFile => 'Encrypted backup file';

  @override
  String get browse => 'Browse';

  @override
  String get change => 'Change';

  @override
  String get restorePasswordLabel => 'Backup password';

  @override
  String get restorePasswordHelper => 'The password used when this backup was created';

  @override
  String get restorePasswordHint => 'Enter backup password';

  @override
  String get unlockBackup => 'Unlock Backup';

  @override
  String get unlockingBackup => 'Unlocking…';

  @override
  String get reviewRestoreTitle => 'Review Restore';

  @override
  String get reviewRestoreDescription => 'Check what will be restored before continuing.';

  @override
  String get backupUnlocked => 'Backup unlocked';

  @override
  String get whatWillBeRestored => 'What will be restored';

  @override
  String get restoreContainersCount => '%s containers';

  @override
  String get restoreContainersCountSingular => '1 container';

  @override
  String get restoreCurrentSettingsTitle => 'Current settings will be replaced';

  @override
  String get restoreCurrentSettingsDescription =>
      'Your current GitSync app and repository settings will be overwritten. Repository files and Git history will not be changed.';

  @override
  String get restorePremiumRequiredTitle => 'Premium required';

  @override
  String get restorePremiumRequiredDescription => 'This backup contains multiple containers. Restoring it requires Premium.';

  @override
  String get restoreSettings => 'Restore Settings';

  @override
  String get restoringSettings => 'Restoring settings…';

  @override
  String get restoreFailed => 'Could not restore settings';

  @override
  String get settingsRestoredTitle => 'Settings restored';

  @override
  String get settingsRestoredDescription => 'Your app and repository settings have been restored.';

  @override
  String get repositoryFilesUnchanged => 'Repository files and Git history were not changed.';

  @override
  String get community => 'Communauté';

  @override
  String get reportABugDescription => 'Report an issue to the GitSync GitHub tracker';

  @override
  String get shareLogsDescription => 'Send recent logs to the developer';

  @override
  String get requestAFeatureDescription => 'Open the feature request page on GitHub';

  @override
  String get improveTranslationsDescription => 'Help translate GitSync on GitHub';

  @override
  String get joinTheDiscussionDescription => 'Join the GitSync community server';

  @override
  String get guides => 'Guides';

  @override
  String get documentation => 'Guides et Wiki';

  @override
  String get viewDocumentation => 'Afficher les guides et le wiki';

  @override
  String get viewDocumentationDescription => 'Open the online documentation';

  @override
  String get guidedSetupDescription => 'Replay the initial setup guide';

  @override
  String get uiGuideDescription => 'Replay the interface walkthrough';

  @override
  String get requestAFeature => 'Demander une fonctionnalité';

  @override
  String get sponsorCheckFailedTitle => 'Sponsor Check Failed';

  @override
  String get sponsorCheckFailedMessage => 'We could not reach GitHub to check your sponsorship. Check your connection and try again.';

  @override
  String get sponsorCheckRejectedMessage => 'GitHub rejected the linked account. Please sign in again.';

  @override
  String get sponsorNotFoundTitle => 'No Sponsorship Found';

  @override
  String get sponsorNotFoundMessage =>
      'This GitHub account is not in the sponsor list. A new sponsorship can take up to a day to become active in the app.';

  @override
  String get becomeASponsor => 'Become A Sponsor';

  @override
  String get contributeTitle => 'Soutenez notre travail';

  @override
  String get improveTranslations => 'Améliorer les traductions';

  @override
  String get joinTheDiscussion => 'Rejoindre le Discord';

  @override
  String get noLogFilesFound => 'Aucun fichier journal trouvé !';

  @override
  String get guidedSetup => 'Configuration guidée';

  @override
  String get uiGuide => 'Guide de l\'interface utilisateur';

  @override
  String get viewPrivacyPolicy => 'Confidentialité';

  @override
  String get viewEula => 'Conditions d\'utilisation (CLUF)';

  @override
  String get shareLogs => 'Partager les journaux';

  @override
  String get logsEmailSubjectTemplate => 'Journaux GitSync (%s)';

  @override
  String get logsEmailRecipient => 'bugsviscouspotential@gmail.com';

  @override
  String get supportOurWorkDescription => 'Support GitSync development';

  @override
  String get unlockPremiumDescription => 'Unlock multiple repositories, filters and more';

  @override
  String get viewPrivacyPolicyDescription => 'Read how GitSync handles your data';

  @override
  String get viewEulaDescription => 'Read the terms for using GitSync';

  @override
  String get versionLabel => 'Version';

  @override
  String get versionDescription => 'Current app version';

  @override
  String get clearAllDataDescription => 'Remove all repositories and settings from this device';

  @override
  String get repositoryDefaults => 'Valeurs par défaut du dépôt';

  @override
  String get miscellaneous => 'Divers';

  @override
  String get file => 'Fichier';

  @override
  String get folder => 'Dossier';

  @override
  String get directory => 'Répertoire';

  @override
  String get confirmFileDirDeleteTitle => 'Confirm Deletion';

  @override
  String get confirmFileDirDeleteMsg => 'Êtes-vous sûr de vouloir supprimer le %s \"%s\" %s?';

  @override
  String get deleteMultipleSuffix => 'et %s de plus et leur contenu';

  @override
  String get deleteSingularSuffix => 'et son contenu';

  @override
  String get createAFile => 'Créer un fichier';

  @override
  String get fileName => 'Nom du fichier';

  @override
  String get createADir => 'Créer un répertoire';

  @override
  String get dirName => 'Nom du dossier';

  @override
  String get renameFileDir => 'Renommer %s';

  @override
  String get fileTooLarge => 'Fichier de plus de %s lignes';

  @override
  String get readOnly => 'Lecture seule';

  @override
  String get cut => 'Couper';

  @override
  String get copy => 'Copier';

  @override
  String get paste => 'Coller';

  @override
  String get experimental => 'Expérimental';

  @override
  String get experimentalMsg => 'Utilisez à vos risques et périls';

  @override
  String get codeEditorLimits => 'Limites de l\'éditeur';

  @override
  String get codeEditorLimitsDescription =>
      'L\'éditeur offre une édition basique. Si vous rencontrez des bugs, merci de signaler via les options de signalement.';

  @override
  String get openFile => 'Ouvrir le fichier';

  @override
  String get openFileDescription => 'Prévisualiser/éditer le contenu';

  @override
  String get viewGitLog => 'voir le journal git';

  @override
  String get viewGitLogDescription => 'Voir l\'historique complet du journal git';

  @override
  String get openInTextastic => 'Open in Textastic';

  @override
  String get openInTextasticDescription => 'Open file in Textastic app';

  @override
  String get ignoreUntrack => '.gitignore + Désindexer';

  @override
  String get ignoreUntrackDescription => 'Ajouter au .gitignore et désindexer';

  @override
  String get excludeUntrack => '.git/info/exclude + Désindexer';

  @override
  String get excludeUntrackDescription => 'Ajouter au fichier d\'exclusion local et désindexer';

  @override
  String get ignoreOnly => 'Ajouter seulement à .gitignore';

  @override
  String get ignoreOnlyDescription => 'Ajouter uniquement au .gitignore';

  @override
  String get excludeOnly => 'Ajouter seulement à .git/info/exclude';

  @override
  String get excludeOnlyDescription => 'Ajouter uniquement au fichier d\'exclusion local';

  @override
  String get untrack => 'Désindexer le(s) fichier(s)';

  @override
  String get untrackDescription => 'Désindexer le(s) fichier(s) spécifié(s)';

  @override
  String get selected => 'sélectionné';

  @override
  String get ignoreAndUntrack => 'Ignorer et désindexer';

  @override
  String get open => 'Ouvrir';

  @override
  String get fileDiff => 'Diff du fichier';

  @override
  String get openEditFile => 'Ouvrir/Éditer le fichier';

  @override
  String get filesChanged => 'fichier(s) modifié(s)';

  @override
  String get commits => 'validations';

  @override
  String get diffThis => 'This';

  @override
  String get diffPrev => 'Prev';

  @override
  String get diffSignatureNotSignedTitle => 'Not signed';

  @override
  String get diffSignatureNotSignedBody =>
      'This repository signs commits, but this one wasn\'t signed. It was probably made before you imported a key, or on another device.';

  @override
  String get diffSignatureVerifiedTitle => 'Verified signature';

  @override
  String get diffSignatureVerifiedBody => 'Signed with %s %s key that GitHub confirmed belongs to %s.';

  @override
  String get diffSignatureLocalTitle => 'Signed with your key';

  @override
  String get diffSignatureLocalBody => 'Signed on this device with your signing key. GitHub will verify it once it\'s pushed.';

  @override
  String get diffSignatureLocalPushedBody => 'Signed on this device with your signing key.';

  @override
  String get diffSignatureUnverifiedTitle => 'Signed, not verified';

  @override
  String get diffSignatureUnverifiedBody => 'This commit is signed, but GitSync can\'t check who signed it.';

  @override
  String get diffSignatureInvalidReason => 'The signature is invalid.';

  @override
  String get diffSignatureTypeLabel => 'Type';

  @override
  String get diffSignatureKeyLabel => 'Key';

  @override
  String get diffSignatureSignerLabel => 'Signer';

  @override
  String get diffSignatureVerifiedByLabel => 'Verified by';

  @override
  String get diffSignatureVerifiedByGithub => 'GitHub';

  @override
  String get diffSignatureVerifiedByLocal => 'Your signing key';

  @override
  String get diffSignatureNotVerified => 'Not verified';

  @override
  String get defaultContainerName => 'alias';

  @override
  String get renameRepository => 'Renommer le conteneur';

  @override
  String get renameRepositoryMsg => 'Entrez un nouvel alias pour le conteneur du dépôt';

  @override
  String get addMore => 'Ajouter plus';

  @override
  String get addRepository => 'Ajouter un conteneur';

  @override
  String get addRepositoryMsg => 'Donnez un alias unique à votre nouveau conteneur de dépôt. Cela vous aidera à l\'identifier plus tard.';

  @override
  String get confirmRepositoryDelete => 'Confirmer la suppression du conteneur';

  @override
  String get confirmRepositoryDeleteMsg => 'Voulez-vous vraiment supprimer le conteneur de dépôt \"%s\" ?';

  @override
  String get deleteRepoDirectoryCheckbox => 'Supprimer également le répertoire du dépôt et tout son contenu';

  @override
  String get confirmRepositoryDeleteTitle => 'Confirmer la suppression du conteneur';

  @override
  String get confirmRepositoryDeleteMessage => 'Voulez-vous vraiment supprimer le dépôt \"%s\" et son contenu ?';

  @override
  String get submodulesFoundTitle => 'Sous-modules trouvés';

  @override
  String get submodulesFoundMessage =>
      'Le dépôt que vous avez ajouté contient des sous-modules. Souhaitez-vous les ajouter automatiquement en tant que dépôts séparés dans l\'application ?\n\nCeci est une fonctionnalité premium.';

  @override
  String get submodulesFoundAction => 'Ajouter les sous-modules';

  @override
  String get addRemote => 'Ajouter un dépôt distant';

  @override
  String get deleteRemote => 'Supprimer le dépôt distant';

  @override
  String get renameRemote => 'Renommer le dépôt distant';

  @override
  String get remoteName => 'Nom du dépôt distant';

  @override
  String get confirmDeleteRemote => 'Voulez-vous vraiment supprimer le dépôt distant « %s » ?';

  @override
  String get orEnterManually => 'ou saisir manuellement';

  @override
  String get createOnProvider => 'Créer sur %s';

  @override
  String get confirmBranchCheckoutTitle => 'Changer de branche ?';

  @override
  String get confirmBranchCheckoutMsgPart1 => 'Voulez-vous vraiment changer pour la branche ';

  @override
  String get confirmBranchCheckoutMsgPart2 => ' ?';

  @override
  String get unsavedChangesMayBeLost => 'Les modifications non enregistrées peuvent être perdues.';

  @override
  String get checkout => 'Changer';

  @override
  String get create => 'Créer';

  @override
  String get branchesSheetTitle => 'Branches';

  @override
  String get branchesSheetSubtitle => 'Switch, copy, rename, delete or create branches.';

  @override
  String get newBranch => 'New branch';

  @override
  String get copyBranchName => 'Copy branch name';

  @override
  String get renameBranchAction => 'Rename branch';

  @override
  String get deleteBranchAction => 'Delete branch';

  @override
  String get branchCopied => 'Copied \"%s\"';

  @override
  String get branchDeleted => 'Deleted \"%s\"';

  @override
  String get branchCreated => 'Created \"%s\"';

  @override
  String get createBranch => 'Créer une nouvelle branche';

  @override
  String get createBranchName => 'Nom de la branche';

  @override
  String get createBranchBasedOn => 'Basé sur';

  @override
  String get createBranchBasedOnMsg => 'Create a new branch based on \"%s\".';

  @override
  String get createBranchHint => 'feature/new-branch';

  @override
  String get branchNameExists => 'A branch named \"%s\" already exists.';

  @override
  String get renameBranch => 'Renommer la branche';

  @override
  String get renameBranchDescription => 'Choose a new name for \"%s\".';

  @override
  String get renameBranchHint => 'feature/name';

  @override
  String get deleteBranch => 'Supprimer la branche ?';

  @override
  String get deleteBranchConfirm => 'Delete branch \"%s\"?';

  @override
  String get deleteBranchNote => 'This removes the branch from this repository. This cannot be undone.';

  @override
  String get confirmDeleteBranchMsg => 'Voulez-vous vraiment supprimer la branche « %s » ?';

  @override
  String get menuAmendCommit => 'Amender la validation';

  @override
  String get menuAmendCommitDesc => 'Modifier le message ou le contenu de la dernière validation';

  @override
  String get menuUndoCommit => 'Annuler la validation';

  @override
  String get menuUndoCommitDesc => 'Annuler cette validation mais garder les modifications indexées';

  @override
  String get menuResetToCommit => 'Réinitialiser à la validation';

  @override
  String get menuResetToCommitDesc => 'Supprimer toutes les validations après celle-ci';

  @override
  String get menuCheckoutCommit => 'Extraire la validation';

  @override
  String get menuCheckoutCommitDesc => 'Extraire cette validation (HEAD détaché)';

  @override
  String get menuRevertCommit => 'Revert les modifications';

  @override
  String get menuRevertCommitDesc => 'Créer une nouvelle validation qui annule ces modifications';

  @override
  String get menuCreateBranch => 'Créer une branche';

  @override
  String get menuCreateBranchDesc => 'Créer une nouvelle branche à partir de cette validation';

  @override
  String get menuCreateTag => 'Créer une étiquette';

  @override
  String get menuCreateTagDesc => 'Créer une étiquette sur cette validation';

  @override
  String get menuCherryPick => 'Cherry Pick la validation';

  @override
  String get menuCherryPickDesc => 'Appliquer cette validation sur la branche courante';

  @override
  String get menuSelectCommits => 'Sélectionner des validations';

  @override
  String get menuSelectCommitsDesc => 'Sélectionner plusieurs validations pour des opérations par lots';

  @override
  String get menuCopySha => 'Copier SHA';

  @override
  String get menuCopyShaDesc => 'Copier le hash complet de la validation dans le presse-papiers';

  @override
  String get menuCopyTag => 'Copier l\'étiquette';

  @override
  String get menuCopyTagDesc => 'Copier le nom de l\'étiquette dans le presse-papiers';

  @override
  String get menuViewOnProvider => 'Voir sur %s';

  @override
  String get menuViewOnProviderDesc => 'Ouvrir cette validation dans votre navigateur';

  @override
  String get createBranchFromCommit => 'Créer une branche depuis la validation';

  @override
  String get createBranchFromCommitMsg => 'Créer une nouvelle branche à partir de la validation %s.';

  @override
  String get checkoutCommit => 'Extraire la validation';

  @override
  String get checkoutCommitMsg => 'Cela vous placera dans un état HEAD détaché à la validation';

  @override
  String get checkoutCommitDetachedWarning => 'Vous ne serez sur aucune branche. Créez une nouvelle branche pour conserver vos modifications.';

  @override
  String get createTagOnCommit => 'Créer une étiquette';

  @override
  String get createTagOnCommitMsg => 'Créer une étiquette sur la validation %s.';

  @override
  String get tagName => 'Nom de l\'étiquette';

  @override
  String get revertCommit => 'Revert la validation';

  @override
  String get revertCommitMsg => 'Revert les modifications introduites par la validation';

  @override
  String get revertCommitWarning => 'Cela créera une nouvelle validation qui annule les modifications.';

  @override
  String get revert => 'Revert';

  @override
  String get amendCommit => 'Amender la validation';

  @override
  String get amendCommitMsg => 'Modifier le message de la validation';

  @override
  String get amendCommitWarning => 'Cela réécrira la validation. Un push forcé peut être nécessaire si cette validation a déjà été poussée.';

  @override
  String get amend => 'Amender';

  @override
  String get undoCommit => 'Annuler la validation';

  @override
  String get undoCommitMsg => 'Annuler la validation';

  @override
  String get undoCommitWarning => 'La validation sera supprimée mais vos modifications resteront indexées.';

  @override
  String get undo => 'Annuler';

  @override
  String get resetToCommit => 'Réinitialiser à la validation';

  @override
  String get resetToCommitMsg => 'Réinitialiser à la validation';

  @override
  String get resetToCommitWarning =>
      'Toutes les validations après celle-ci seront définitivement perdues et les modifications du répertoire de travail seront supprimées. Cette action est irréversible.';

  @override
  String get reset => 'Réinitialiser';

  @override
  String get cherryPickCommit => 'Cherry Pick la validation';

  @override
  String get cherryPickCommitMsg => 'Appliquer les modifications de la validation';

  @override
  String get cherryPickCommitWarning => 'Cela peut produire des conflits de fusion si les modifications chevauchent la branche cible.';

  @override
  String get cherryPickTargetBranch => 'Branche cible';

  @override
  String get cherryPick => 'Cherry Pick';

  @override
  String get cherryPickCommits => 'Cherry Pick des validations';

  @override
  String get cherryPickCommitsMsg => 'Appliquer les modifications de %s validations sur';

  @override
  String get cherryPickCommitsWarning =>
      'Les validations seront appliquées dans l\'ordre chronologique. Des conflits peuvent survenir à chaque étape.';

  @override
  String get squashCommits => 'Squash des validations';

  @override
  String get squashCommitsMsg => 'Combiner %s validations en une seule';

  @override
  String get squashCommitsWarning =>
      'Cela réécrit l\'historique des validations. Si ces validations ont déjà été poussées, un push forcé sera nécessaire.';

  @override
  String get squash => 'Squash';

  @override
  String get squashCommitMessage => 'Message de squash';

  @override
  String get selectCommits => 'Sélectionner des validations';

  @override
  String get selectedCount => '%s sélectionné(s)';

  @override
  String get squashRequiresConsecutive => 'Le squash nécessite des validations consécutives à partir de la dernière validation';

  @override
  String get issues => 'Issues';

  @override
  String get issueFilterOpen => 'Ouvertes';

  @override
  String get issueFilterClosed => 'Fermées';

  @override
  String get issueFilterAll => 'Toutes';

  @override
  String get issuesNotFound => 'Aucune issue trouvée…';

  @override
  String get filterAuthor => 'Auteur';

  @override
  String get filterLabels => 'Étiquettes';

  @override
  String get filterAssignee => 'Assigné';

  @override
  String get filterMilestone => 'Jalon';

  @override
  String get filterProject => 'Projet';

  @override
  String get filterNone => 'Aucun';

  @override
  String get filterMilestonesEmpty => 'Aucun jalon trouvé';

  @override
  String get filterProjectsEmpty => 'Aucun projet trouvé';

  @override
  String get sortNewest => 'Plus récentes';

  @override
  String get sortOldest => 'Plus anciennes';

  @override
  String get sortMostCommented => 'Plus commentées';

  @override
  String get sortRecentlyUpdated => 'Récemment mises à jour';

  @override
  String get filterSidebar => 'Filtres';

  @override
  String get filterReviewer => 'Relecteur';

  @override
  String get pullRequests => 'Pull Requests';

  @override
  String get pullRequestsNotFound => 'Aucune pull request trouvée…';

  @override
  String get tags => 'Étiquettes';

  @override
  String get tagsNotFound => 'Aucune étiquette trouvée…';

  @override
  String get releases => 'Releases';

  @override
  String get releasesNotFound => 'Aucune release trouvée…';

  @override
  String get preRelease => 'PRÉ-RELEASE';

  @override
  String get draft => 'BROUILLON';

  @override
  String get releaseAssets => 'Ressources';

  @override
  String get noAssets => 'Aucune ressource';

  @override
  String get actions => 'Actions';

  @override
  String get actionsNotFound => 'Aucune action trouvée…';

  @override
  String get actionFilterAll => 'Toutes';

  @override
  String get actionFilterSuccess => 'Succès';

  @override
  String get actionFilterFailed => 'Échec';

  @override
  String get fetchFailed => 'Could not load…';

  @override
  String get retry => 'Retry';

  @override
  String get mergeRequests => 'Merge Requests';

  @override
  String get jobs => 'Jobs';

  @override
  String get comment => 'Comment';

  @override
  String get downloading => 'Downloading…';

  @override
  String get downloadFailed => 'Download failed';

  @override
  String savedTo(Object name) {
    return 'Saved to $name';
  }

  @override
  String get saveArchive => 'Save archive';

  @override
  String get saveAsset => 'Save asset';

  @override
  String get useOffline => 'Use Offline';

  @override
  String get attemptAutoFix => 'Correction auto ?';

  @override
  String get troubleshooting => 'Dépannage';

  @override
  String get youreOffline => 'Vous êtes hors ligne.';

  @override
  String get someFeaturesMayNotWork => 'Certaines fonctionnalités peuvent ne pas fonctionner.';

  @override
  String get unsupportedGitAttributes => 'Ce dépôt utilise des filtres git, disponibles uniquement dans les versions boutique.';

  @override
  String get tapToOpenPlayStore => 'Tapez pour mettre à jour.';

  @override
  String get ongoingMergeConflict => 'Conflit de fusion en cours';

  @override
  String get networkStallRetry => 'Connexion lente — nouvelle tentative';

  @override
  String get networkUnavailableRetry => 'Réseau indisponible !\nGitSync réessaiera lors de la reconnexion';

  @override
  String get networkStallManual => 'Connexion lente — veuillez réessayer';

  @override
  String get networkUnavailableManual => 'Réseau indisponible — veuillez réessayer';

  @override
  String get networkRetryComplete => 'Opération en file d\'attente terminée';

  @override
  String get failedToResolveAddressMessage => 'Impossible d\'atteindre le serveur. Vérifiez votre connexion internet ou l\'URL du dépôt.';

  @override
  String get pullFailed => 'Échec du pull ! Veuillez vérifier les modifications non validées et réessayer.';

  @override
  String get reportABug => 'Signaler un bug';

  @override
  String get errorOccurredTitle => 'Une erreur s\'est produite !';

  @override
  String get errorOccurredMessagePart1 =>
      'Si cela a causé des problèmes, veuillez créer rapidement un rapport de bug en utilisant le bouton ci-dessous.';

  @override
  String get errorOccurredMessagePart2 => 'Sinon, vous pouvez ignorer et continuer.';

  @override
  String get cloneFailed => 'Échec du clonage du dépôt !';

  @override
  String get mergingExceptionMessage => 'FUSION EN COURS';

  @override
  String get fieldCannotBeEmpty => 'Le champ ne peut pas être vide';

  @override
  String get androidLimitedFilepathCharacters =>
      'Ce problème est dû aux restrictions de nommage Android. Veuillez renommer les fichiers concernés sur un autre appareil et resynchroniser.\n\nCaractères non supportés : \" * / : < > ? \\ |';

  @override
  String get emptyNameOrEmail => 'Votre configuration Git est incomplète : nom d\'auteur ou email manquant.';

  @override
  String get errorReadingZlibStream => 'Un problème connu sur certains appareils, résolu avec la dernière version legacy de l\'application.';

  @override
  String get errorWhatHappened => 'What happened';

  @override
  String get errorSuggestedFix => 'Suggested fix';

  @override
  String get errorTechnicalDetails => 'Technical details';

  @override
  String get errorDetailsMore => 'More';

  @override
  String get errorDetailsLess => 'Less';

  @override
  String get errorCopied => 'Copied';

  @override
  String get errorOpSyncTitle => 'Couldn\'t sync';

  @override
  String get errorOpSyncVerb => 'syncing';

  @override
  String get errorOpPushTitle => 'Couldn\'t push changes';

  @override
  String get errorOpPushVerb => 'pushing';

  @override
  String get errorOpPullTitle => 'Couldn\'t pull changes';

  @override
  String get errorOpPullVerb => 'pulling';

  @override
  String get errorOpFetchTitle => 'Couldn\'t fetch';

  @override
  String get errorOpFetchVerb => 'fetching';

  @override
  String get errorOpCommitTitle => 'Couldn\'t commit';

  @override
  String get errorOpCommitVerb => 'committing';

  @override
  String get errorOpCloneTitle => 'Clone failed';

  @override
  String get errorOpCloneVerb => 'cloning';

  @override
  String get errorUnknownVerb => 'processing';

  @override
  String get errorUnknownMessage =>
      'Something unexpected went wrong while %s. It\'s probably not something you did.\n\nTry again, and if it keeps happening, please report it so it can be fixed.';

  @override
  String get errorIndexDamagedMessage => 'Git\'s index, the file that tracks what\'s staged, is damaged.';

  @override
  String get errorRepairIndexLabel => 'Repair index';

  @override
  String get errorRepairIndexDescription => 'Rebuilds the index from your last commit. Your files and commits aren\'t touched.';

  @override
  String get errorRepairIndexConfirm => 'This replaces .git/index. Anything you staged will need staging again.';

  @override
  String get errorIndexLockedMessage => 'Another Git operation left a lock file behind, so GitSync can\'t change the repo.';

  @override
  String get errorRemoveLockLabel => 'Remove lock file';

  @override
  String get errorRemoveLockDescription => 'Deletes the leftover .git/index.lock. Safe as long as no other Git app is using this folder.';

  @override
  String get errorRemoveLockConfirm => 'Make sure no other Git app is syncing this folder right now.';

  @override
  String get errorFetchRecordDamagedMessage => 'The record of the last fetch is damaged.';

  @override
  String get errorClearFetchLabel => 'Clear fetch record';

  @override
  String get errorClearFetchDescription => 'Deletes FETCH_HEAD. It\'s recreated on the next sync.';

  @override
  String get errorClearFetchConfirm => 'This deletes .git/FETCH_HEAD. Nothing else is changed.';

  @override
  String get errorDataDamagedMessage => 'Some of the repository\'s stored data is damaged.';

  @override
  String get errorRemoveDamagedLabel => 'Remove damaged data';

  @override
  String get errorRemoveDamagedDescription => 'Deletes the damaged objects. They\'re downloaded again on the next sync.';

  @override
  String get errorRemoveDamagedConfirm => 'Unpushed commits that use the damaged data may be lost.';

  @override
  String get errorAndroidFilenameMessage =>
      'A file in this repo has a name Android doesn\'t allow, so it can\'t be written. Rename it on another device and sync again.\n\nNot allowed characters are \" * / : < > ? \\ |';

  @override
  String get errorOpenGuideLabel => 'Open guide';

  @override
  String get errorOpenGuideDescription => 'Shows how to find and rename the affected files.';

  @override
  String get errorAuthorMissingMessage => 'Commits need an author name and email, and this repo doesn\'t have them set.';

  @override
  String get errorLegacyVersionMessage =>
      'This is a known issue on some devices. The last legacy version of the app works around it, with some features missing.';

  @override
  String get errorMmapMessage => 'This is a known issue on some Android devices. Toggling memory mapped files may work around it.';

  @override
  String get errorToggleMmapLabel => 'Toggle memory mapped files';

  @override
  String get errorToggleMmapDescription => 'Switches memory mapped files on or off for libgit2. Try the operation again after toggling.';

  @override
  String get errorGetLegacyLabel => 'Get legacy version';

  @override
  String get errorGetLegacyDescription => 'Opens the v1.708 release page.';

  @override
  String get errorNetworkResolveMessage => 'Couldn\'t reach the server. Check your internet connection and the repository URL.';

  @override
  String get errorOfflineMessage => 'You\'re offline. Connect to the internet and try again.';

  @override
  String get errorAuthRejectedMessage => 'The server rejected your login, or this repo needs one.';

  @override
  String get errorAuthMismatchMessage => 'This repo needs a different kind of login than the one set.';

  @override
  String get errorClassNetMessage => 'Couldn\'t reach the server. Check your connection and try again.';

  @override
  String get errorClassHttpMessage => 'The server returned an error. If it mentions access, try signing in again.';

  @override
  String get errorClassSslMessage =>
      'Couldn\'t make a secure connection to the server. Check the date and time on your device, or try another network.';

  @override
  String get errorClassSshMessage => 'The SSH connection failed. Check your key is added to your account.';

  @override
  String get errorClassCorruptedMessage => 'Part of the repository\'s internal data is damaged.';

  @override
  String get errorClassFileMessage => 'GitSync couldn\'t read or write a file in the repo folder. Check storage permissions.';

  @override
  String get errorClassLocalChangesMessage => 'Local changes are blocking this operation.';

  @override
  String get errorRetryLabel => 'Try again';

  @override
  String get errorReauthLabel => 'Re-authenticate';

  @override
  String get errorReauthDescription => 'Sign in again or pick different credentials for this repo.';

  @override
  String get errorSetAuthorLabel => 'Set author details';

  @override
  String get errorSetAuthorDescription => 'Opens repository settings at the author fields.';

  @override
  String get errorFixedTitle => 'Repaired';

  @override
  String get errorFixedLabel => 'Fixed';

  @override
  String get errorFixedMessage => 'Now please try again.';

  @override
  String get errorAreYouSure => 'Are you sure?';

  @override
  String get errorReportBug => 'Report bug';

  @override
  String get gitObsidianFoundTitle => 'Avertissement Obsidian Git';

  @override
  String get gitObsidianFoundMessage =>
      'Ce dépôt semble contenir un coffre Obsidian avec le plugin Obsidian Git activé.\n\nVeuillez désactiver le plugin sur cet appareil pour éviter des conflits !';

  @override
  String get gitObsidianFoundAction => 'Voir la documentation';

  @override
  String get githubIssueOauthTitle => 'Connectez GitHub pour signaler automatiquement';

  @override
  String get githubIssueOauthMsg =>
      'Vous devez connecter votre compte GitHub pour signaler les bugs et suivre leur progression.\nVous pouvez réinitialiser cette connexion à tout moment dans les paramètres globaux.';

  @override
  String get includeLogs => 'Inclure le(s) fichier(s) journal';

  @override
  String get issueReportTitleTitle => 'Titre';

  @override
  String get issueReportTitleDesc => 'Quelques mots résumant le problème';

  @override
  String get issueReportDescTitle => 'Description';

  @override
  String get issueReportDescDesc => 'Expliquez plus en détail ce qui se passe';

  @override
  String get issueReportMinimalReproTitle => 'Étapes de reproduction';

  @override
  String get issueReportMinimalReproDesc => 'Décrivez les étapes menant à l\'erreur';

  @override
  String get includeLogFiles => 'Inclure le(s) fichier(s) journal';

  @override
  String get includeLogFilesDescription =>
      'Inclure les fichiers journaux est vivement recommandé.\n\nSi vous désactivez cette option, veuillez copier les extraits pertinents dans votre rapport.\n\nL\'inclusion des journaux est facultative.';

  @override
  String get report => 'Signaler';

  @override
  String get issueReportSuccessTitle => 'Problème signalé avec succès';

  @override
  String get issueReportSuccessMsg =>
      'Votre problème a été signalé. Marquez cette page pour suivre la progression et répondre aux messages.\n\nVeuillez éviter de créer des problèmes en double, car cela rend la résolution plus difficile.\n\nLes problèmes sans activité pendant 7 jours sont automatiquement fermés.';

  @override
  String get trackIssue => 'Suivre le problème et répondre aux messages';

  @override
  String get issueDuplicateTitle => 'Already Reported';

  @override
  String get issueDuplicateMsg =>
      'This bug has already been reported and is being tracked in an open issue. \n\nOpen the issue to follow progress, or send your report as a message there so it reaches us without creating a duplicate.';

  @override
  String get viewIssue => 'View Issue';

  @override
  String get sendMessage => 'Send As Message';

  @override
  String get issueCommentSuccessTitle => 'Message Sent';

  @override
  String get issueCommentSuccessMsg =>
      'Your report has been added to the existing issue. Bookmark this page to track progress and respond to messages. \n\nIssues with no activity for 7 days are automatically closed.';

  @override
  String get issueCommentFailedMsg => 'Your message couldn’t be sent. Please check your connection and try again.';

  @override
  String get issueReportFailedMsg => 'Your report couldn’t be sent. Please check your connection and try again.';

  @override
  String get createNewRepository => 'Créer un nouveau dépôt';

  @override
  String get noGitRepoFoundMsg => 'Aucun dépôt git trouvé dans le dossier sélectionné. Voulez-vous en créer un nouveau ici ?';

  @override
  String get remoteSetupLaterMsg => 'Cela crée un dépôt local.\nAuthentifiez-vous et ajoutez un dépôt distant pour activer la synchronisation.';

  @override
  String get localOnlyNoRemote => 'Local uniquement — ajoutez un dépôt distant pour synchroniser';

  @override
  String get noRemoteConfigured => 'Aucun dépôt distant configuré';

  @override
  String get createRemoteRepo => 'Créer un dépôt distant';

  @override
  String get repoName => 'Nom du dépôt';

  @override
  String get repoPublic => 'Public';

  @override
  String get repoPrivate => 'Privé';

  @override
  String get creatingRemoteRepo => 'Création du dépôt distant…';

  @override
  String get remoteRepoCreated => 'Dépôt distant créé et lié comme origin';

  @override
  String get remoteRepoCreateFailed => 'Échec de la création du dépôt distant';

  @override
  String get noRemoteDetectedMsg => 'Ce dépôt n\'a pas de dépôt distant configuré. Souhaitez-vous en créer un ?';

  @override
  String get createAndLinkRemote => 'Créer et lier un dépôt distant';

  @override
  String get createLocalOnly => 'Local uniquement';

  @override
  String get initMainBranch => 'Initialiser la branche main';

  @override
  String get continueLabel => 'Continuer';

  @override
  String get githubScopedLoginTitle => 'Étape 1 : Connexion à GitHub';

  @override
  String get githubScopedLoginMsg =>
      'Vous serez redirigé vers GitHub pour vous connecter.\n\nConnectez-vous avec le compte qui a accès à vos dépôts, puis autorisez GitSync.';

  @override
  String get githubScopedRepoTitle => 'Étape 2 : Sélectionner des dépôts';

  @override
  String get githubScopedRepoMsg =>
      'Choisissez les dépôts auxquels GitSync peut accéder.\n\nUne fois terminé, fermez le navigateur pour revenir à l\'app.';

  @override
  String get issueDescription => 'Description';

  @override
  String get issueNoDescription => 'Aucune description fournie';

  @override
  String get issueComments => 'Commentaires';

  @override
  String get issueNoComments => 'Aucun commentaire pour l\'instant';

  @override
  String get issueAddComment => 'Ajouter un commentaire…';

  @override
  String get issueSubmitComment => 'Envoyer';

  @override
  String get issueCloseIssue => 'Fermer l\'issue';

  @override
  String get issueReopenIssue => 'Rouvrir l\'issue';

  @override
  String get issueAddReaction => 'Ajouter une réaction';

  @override
  String get issueWriteDisabled => 'Vous n\'avez pas les droits d\'écriture';

  @override
  String get issueStateUpdated => 'État de l\'issue mis à jour';

  @override
  String get issueCommentAdded => 'Commentaire ajouté';

  @override
  String get issueCommentFailed => 'Échec de l\'ajout du commentaire';

  @override
  String get issueStateUpdateFailed => 'Échec de la mise à jour de l\'état';

  @override
  String get issueReactionFailed => 'Échec de la mise à jour de la réaction';

  @override
  String get issuePreview => 'Aperçu';

  @override
  String get issueWrite => 'Écrire';

  @override
  String get issueEditSuccess => 'Issue mise à jour';

  @override
  String get issueEditFailed => 'Échec de la mise à jour de l\'issue';

  @override
  String get createIssue => 'Créer une issue';

  @override
  String get createIssueTitle => 'Titre';

  @override
  String get createIssueTitleHint => 'Titre de l\'issue';

  @override
  String get createIssueBody => 'Description';

  @override
  String get createIssueBodyHint => 'Décrivez l\'issue…';

  @override
  String get createIssueSubmit => 'Envoyer l\'issue';

  @override
  String get createIssueSuccess => 'Issue créée avec succès';

  @override
  String get createIssueFailed => 'Échec de la création de l\'issue';

  @override
  String get createIssueBlankIssue => 'Issue vierge';

  @override
  String get createIssueSelectTemplate => 'Choisir un modèle';

  @override
  String get createIssueRequired => 'Requis';

  @override
  String get createPr => 'Créer une pull request';

  @override
  String get createPrTitle => 'Titre';

  @override
  String get createPrTitleHint => 'Titre de la pull request';

  @override
  String get createPrBody => 'Description';

  @override
  String get createPrBodyHint => 'Décrivez vos modifications…';

  @override
  String get createPrSubmit => 'Créer la pull request';

  @override
  String get createPrSuccess => 'Pull request créée';

  @override
  String get createPrFailed => 'Échec de la création de la pull request';

  @override
  String get createPrLoadFailed => 'Could not load branches and templates';

  @override
  String get createPrBaseBranch => 'Base';

  @override
  String get createPrHeadBranch => 'Comparer';

  @override
  String get createPrSelectBranch => 'Sélectionner une branche';

  @override
  String get prDescription => 'Description';

  @override
  String get prNoDescription => 'Aucune description fournie';

  @override
  String get prActivity => 'Activité';

  @override
  String get prNoActivity => 'Aucune activité pour l\'instant';

  @override
  String get prCommits => 'Validations';

  @override
  String get prCommitsNotFound => 'Aucune validation trouvée';

  @override
  String get prChecks => 'Vérifications';

  @override
  String get prChecksNotFound => 'Aucune vérification trouvée';

  @override
  String get prAllChecksPassed => 'Toutes les vérifications réussies';

  @override
  String prChecksFailed(Object count) {
    return '$count vérification(s) échouée(s)';
  }

  @override
  String get prChecksPending => 'Vérifications en attente';

  @override
  String get prFilesChanged => 'Fichiers modifiés';

  @override
  String get prFilesChangedNotFound => 'Aucun fichier modifié trouvé';

  @override
  String get prConversation => 'Conversation';

  @override
  String get prApproved => 'Approuvée';

  @override
  String get prChangesRequested => 'Modifications demandées';

  @override
  String get prCommented => 'Commenté';

  @override
  String get prNotFound => 'Pull request introuvable';

  @override
  String get prCommentAdded => 'Commentaire ajouté';

  @override
  String get prCommentFailed => 'Échec de l\'ajout du commentaire';

  @override
  String get prReactionFailed => 'Échec de la mise à jour de la réaction';

  @override
  String get prMentionedInPr => 'mentionné dans la pull request';

  @override
  String get prMentionedInIssue => 'mentionné dans l\'issue';

  @override
  String prForcePushed(Object after, Object before) {
    return 'force-push de $before vers $after';
  }

  @override
  String get recentCommits => 'Validations récentes';

  @override
  String get commitsTitle => 'Commits';

  @override
  String get branchManagement => 'Gestion des branches';

  @override
  String get providerTools => 'Outils du fournisseur';

  @override
  String get tabChat => 'Discussion';

  @override
  String get tabFiles => 'Fichiers';

  @override
  String get chatComingSoon => 'Fonctionnalités de chat à venir';

  @override
  String get chatComingSoonSubtitle => 'Interagissez avec vos fichiers via Claude Code';

  @override
  String get noRepoSetup => 'Configurez d\'abord un dépôt';

  @override
  String get enableAiFeatures => 'Activer les fonctionnalités IA';

  @override
  String get hideAiFeatures => 'Masquer les fonctionnalités IA';

  @override
  String get hideAiFeaturesConfirmTitle => 'Masquer les fonctionnalités IA ?';

  @override
  String get hideAiFeaturesConfirmMsg =>
      'Cela supprimera l\'onglet IA et tous les boutons IA dans l\'application. Vous pouvez réactiver les fonctionnalités IA à tout moment depuis les paramètres globaux.';

  @override
  String get aiSetupTitle => 'Configurer l\'IA';

  @override
  String get aiSetupMsg => 'Configurez un fournisseur d\'IA pour utiliser cette fonctionnalité. Aller dans les paramètres IA ?';

  @override
  String get aiAlwaysAllowSession => 'Always allow this session';

  @override
  String get aiAllowAllEdits => 'Allow all edits this session';

  @override
  String get aiRateLimited => 'Rate limited. Your chat is saved. Wait a moment, then send again to carry on.';

  @override
  String get aiStopGeneratingMsg => 'This will cancel the current response. Any partial output will be kept.';

  @override
  String get remotes => 'Remotes';

  @override
  String get remoteCountOne => '%s remote';

  @override
  String get remoteCountMany => '%s remotes';

  @override
  String get remoteSheetSubtitle => 'Tap a remote to use it for sync. Use the menu to edit or remove it.';

  @override
  String get remoteActions => 'Remote actions';

  @override
  String get active => 'Active';

  @override
  String get editUrl => 'Edit URL';

  @override
  String get openInBrowser => 'Open in browser';

  @override
  String get copyUrl => 'Copy URL';

  @override
  String get remove => 'Remove';

  @override
  String get removeRemote => 'Remove remote';

  @override
  String get removeRemoteDescription => 'Remove \"%s\" from this repository?';

  @override
  String get removeRemoteNote => 'This only removes the remote from your local repository. Nothing is deleted on the remote host.';

  @override
  String get editRemoteUrl => 'Edit remote URL';

  @override
  String get setRemoteUrlDescription => 'Update the URL for \"%s\".';

  @override
  String get renameRemoteDescription => 'Choose a new name for \"%s\".';

  @override
  String get remoteNameExists => 'A remote named \"%s\" already exists.';

  @override
  String get save => 'Save';

  @override
  String get remoteNameHint => 'upstream';

  @override
  String get remoteUrlHint => 'https://github.com/…';

  @override
  String get addRemoteDescription => 'Add another remote to push to or pull from.';

  @override
  String get addedAndSelectedRemote => 'Added and selected \"%s\"';

  @override
  String get updatedRemoteUrl => 'Updated \"%s\" URL';

  @override
  String get renamedTo => 'Renamed to \"%s\"';

  @override
  String get removedRemote => 'Removed \"%s\"';

  @override
  String get urlCopied => 'URL copied';

  @override
  String get openingInBrowser => 'Opening in browser';

  @override
  String get authScreenTitle => 'Auth';

  @override
  String get addSignIn => 'Add sign-in';

  @override
  String get signInAgain => 'Sign in again';

  @override
  String get signedInAgain => 'Signed in again';

  @override
  String get signedInAgainUpdated => 'Signed in again · updated for %s repositories';

  @override
  String get chooseSignInForRepo => 'Choose a sign-in for this repository, or add a new one.';

  @override
  String get noSavedSignIns => 'No saved sign-ins yet.';

  @override
  String get notUsed => 'Not used';

  @override
  String get renamedSignIn => 'Renamed to %s';

  @override
  String get deletedSignIn => 'Deleted %s';

  @override
  String get renameSignIn => 'Rename sign-in';

  @override
  String get profileName => 'Name';

  @override
  String get renameSignInHelper => 'Only changes how it appears in GitSync.';

  @override
  String get deleteSignIn => 'Delete sign-in';

  @override
  String get deleteSignInDescription => 'Delete \"%s\" from this device?';

  @override
  String get deleteSignInUnused => 'No repositories use it.';

  @override
  String get deleteSignInUsed => '%s uses it and will need to sign in again before syncing.';

  @override
  String get deleteSignInUsedPlural => '%s use it and will need to sign in again before syncing.';

  @override
  String get useForAllRemotesTitle => 'Use for all remotes?';

  @override
  String get useForAllRemotesDescription => 'Use %s for every remote in this repository, or only %s?';

  @override
  String get onlyRemote => 'Only %s';

  @override
  String get allRemotes => 'All remotes';

  @override
  String get authDetailAllRepos => 'All repos';

  @override
  String get authDetailSelectedRepos => 'Selected repos';

  @override
  String get authDetailAnySsh => 'Any SSH remote';

  @override
  String get authDetailHttps => 'HTTPS remote';

  @override
  String get commitSectionTitle => 'Commits';

  @override
  String get authorTitle => 'Author';

  @override
  String get authorSheetSubtitle => 'Used to identify you in commit history';

  @override
  String get syncMessageTitle => 'Sync message';

  @override
  String get syncMessageSheetSubtitle => 'Commit message used when GitSync syncs changes';

  @override
  String get syncMessageHelper => 'Use %s for the date and time';

  @override
  String get syncMessageTimeFormatHelper => 'Uses standard datetime formatting syntax';

  @override
  String get defaultAuthorTitle => 'Default author';

  @override
  String get defaultSyncMessageTitle => 'Default sync message';

  @override
  String get commitSigningTitle => 'Commit signing';

  @override
  String get commitSigningSheetSubtitle => 'Sign commits to verify your identity';

  @override
  String get keyImportedDescription => 'Commits are signed with this key';

  @override
  String get authKeySigningDescription => 'Using your SSH auth key for commit signing';

  @override
  String get noKeyImported => 'No key imported';

  @override
  String get authKeyInUse => 'Auth key in use';

  @override
  String get statusOn => 'On';

  @override
  String get statusOff => 'Off';

  @override
  String get importMode => 'Import';

  @override
  String get generateMode => 'Generate';

  @override
  String get generateSigningKey => 'Generate & upload';

  @override
  String get replaceKey => 'Replace key';

  @override
  String get signingKeyGeneratedUploaded => 'Signing key generated and uploaded';

  @override
  String get signingKeyUploadUnavailable => 'Choose an OAuth sign-in to upload a signing key';

  @override
  String get signingKeyUploadFailed => 'Could not upload the signing key';

  @override
  String get permissionsRequiredTitle => 'Additional permissions required';

  @override
  String get permissionsRequiredDescription =>
      'This sign-in was created with an older version of GitSync. Reauthorize it to grant the permissions this feature needs.';

  @override
  String get requiredPermissionsLabel => 'Required permissions';

  @override
  String get reauthorize => 'Reauthorize';

  @override
  String get generateKeyDescription => 'Generate a new Ed25519 SSH key on this device and add it to %s for commit signing';

  @override
  String get generateKeyPassphraseHint => 'Leave empty for no passphrase';

  @override
  String get authKeyToggleSubtitle => 'Sign commits with your SSH auth key. Supports Ed25519, ECDSA, and RSA.';

  @override
  String get commitSigningKeyTypes =>
      'OpenSSH private key. Supports Ed25519, ECDSA, and RSA. Passphrase is optional. PEM, DSA, and FIDO security keys are not supported.';

  @override
  String get oauthFeaturesSection => 'OAuth features';

  @override
  String get postFooterTitle => 'Post footer';

  @override
  String get postFooterSheetSubtitle => 'Appended to issues, comments, and pull requests you create';

  @override
  String get postFooterHint => 'Add text to append…';

  @override
  String get filesSection => 'Files';

  @override
  String get gitIgnoreExcludeTitle => '.gitignore & exclude';

  @override
  String get noPatterns => 'No patterns';

  @override
  String get patternCountOne => '%s pattern';

  @override
  String get patternCountMany => '%s patterns';

  @override
  String get ignoreFilesSheetSubtitle => 'Files or folders to ignore for this repository';

  @override
  String get ignoreAllDevicesDescription => 'Files or folders to ignore on all devices';

  @override
  String get ignoreThisDeviceDescription => 'Files or folders to ignore on this device';

  @override
  String get openInEditor => 'Open in editor';

  @override
  String get fileContentsHint => 'Enter file contents…';

  @override
  String get untrackAllDescription => 'Stop tracking files, keep them on disk';

  @override
  String get untrackAllTitle => 'Untrack all files';

  @override
  String get untrackAllConfirm => 'Stop tracking all files in this repository?';

  @override
  String get untrackAllNote => 'Files stay on disk, but Git will stop tracking them until you add them again.';

  @override
  String get untrackedAllFiles => 'Untracked all files';

  @override
  String get connectionSection => 'Connection';

  @override
  String get logsTitle => 'Logs';

  @override
  String get newer => 'Newer';

  @override
  String get older => 'Older';

  @override
  String get logFilterShow => 'Show';

  @override
  String get logLevelErrors => 'Errors';

  @override
  String get logLevelWarnings => 'Warnings';

  @override
  String get logLevelInfo => 'Info';

  @override
  String get logLevelRoutine => 'Routine';

  @override
  String get logLevelDebug => 'Debug';

  @override
  String get jumpToError => 'Jump to error';

  @override
  String get noLogEntries => 'No log entries';

  @override
  String get noMatchingLogEntries => 'No log entries match the current filters';

  @override
  String get queueLabel => 'Queue';

  @override
  String get queueRunning => 'Running';

  @override
  String get queueQueued => 'Queued';

  @override
  String get thisDevice => 'This device';

  @override
  String get copyDeviceInfo => 'Copy device info';

  @override
  String get deviceInfoCopied => 'Device info copied';

  @override
  String get manualOnly => 'Manual only';

  @override
  String get scheduledEvery => 'Every %s';

  @override
  String get queueEmpty => 'Queue empty';

  @override
  String get jumpToNextError => 'Jump to next error';

  @override
  String get prs => 'PRs';

  @override
  String get mine => 'Mine';

  @override
  String get searchPullRequests => 'Search pull requests…';

  @override
  String get searchFilterAuthor => 'Filter by author';

  @override
  String get searchFilterAssignee => 'Filter by assignee';

  @override
  String get searchFilterLabel => 'Filter by label';

  @override
  String get searchFilterState => 'Filter by state';

  @override
  String get searchFilterReview => 'Filter by review status';

  @override
  String get searchFilterReviewRequested => 'Filter by reviewer';

  @override
  String get searchFilterMilestone => 'Filter by milestone';

  @override
  String get searchFilterWithout => 'Filter with no value';

  @override
  String get oauthFeaturesTitle => 'OAuth Features';

  @override
  String get newLabel => 'New';

  @override
  String get prChat => 'Chat';

  @override
  String get prCommentHint => 'Leave a comment…';

  @override
  String get prWantsToMerge => '%s wants to merge %s commits, %s';

  @override
  String get prMergedBy => '%s merged %s commits, %s';

  @override
  String get prClosedBy => '%s closed this pull request, %s';

  @override
  String get prChecksCount => '%s/%s checks';

  @override
  String get prNoReviews => 'No reviews';

  @override
  String get prReviewRequired => 'Review required';

  @override
  String get prNoConflicts => 'No conflicts';

  @override
  String get prHasConflicts => 'Conflicts';

  @override
  String get prUnknown => 'Unknown';

  @override
  String get prMerged => 'Merged';

  @override
  String get prClose => 'Close pull request';

  @override
  String get prReopen => 'Reopen pull request';

  @override
  String get prEdit => 'Edit pull request';

  @override
  String get prReadyForReview => 'Ready for review';

  @override
  String get prConvertToDraft => 'Convert to draft';

  @override
  String get prMergedSuccess => 'Pull request merged';

  @override
  String get prMergeFailed => 'Failed to merge pull request';

  @override
  String get prClosedSuccess => 'Pull request closed';

  @override
  String get prReopenedSuccess => 'Pull request reopened';

  @override
  String get prUpdated => 'Pull request updated';

  @override
  String get prUpdateFailed => 'Failed to update pull request';

  @override
  String get prReadySuccess => 'Marked ready for review';

  @override
  String get prDraftSuccess => 'Converted to draft';

  @override
  String get prDraftFailed => 'Failed to update draft status';

  @override
  String get prMergeCommit => 'Merge commit';

  @override
  String get prSquashAndMerge => 'Squash and merge';

  @override
  String get prRebaseAndMerge => 'Rebase and merge';

  @override
  String get prMergeConfirm => 'Merge pull request %s?';

  @override
  String get prApprove => 'Approve';

  @override
  String get prRequestChanges => 'Request changes';

  @override
  String get prReviewSuccess => 'Review submitted';

  @override
  String get prReviewFailed => 'Failed to submit review';

  @override
  String get prReviewBodyHint => 'Leave a review comment…';

  @override
  String get prApprovedChanges => 'approved these changes';

  @override
  String get prRequestedChangesEvent => 'requested changes';

  @override
  String get prReviewCommented => 'left a review comment';

  @override
  String get prReviewedChanges => 'reviewed these changes';

  @override
  String get prLabeledEvent => 'added the %s label';

  @override
  String get prCreateDraft => 'Create as draft';

  @override
  String get defaultBranch => 'Default';

  @override
  String get linked => 'Linked';

  @override
  String get issueEdit => 'Edit issue';

  @override
  String get issueOpenedMeta => '%s opened this %s, %s comments';

  @override
  String get issueClosedMeta => '%s closed this %s';

  @override
  String get issueEventClosed => 'closed this issue';

  @override
  String get issueEventReopened => 'reopened this issue';

  @override
  String get searchIssues => 'Search issues…';

  @override
  String get actionRunTitle => 'Run #%s';

  @override
  String get actionRunMeta => '%s by %s, %s';

  @override
  String get actionDuration => 'Duration';

  @override
  String get actionJobsComplete => '%s of %s complete';

  @override
  String get actionWorkflow => 'Workflow';

  @override
  String get actionCancelRun => 'Cancel run';

  @override
  String get actionRerunFailed => 'Failed to re-run';

  @override
  String get actionRerunAll => 'Re-run all';

  @override
  String get actionRunning => 'Running';

  @override
  String get actionPending => 'Pending';

  @override
  String get actionCancelled => 'Cancelled';

  @override
  String get actionSkipped => 'Skipped';

  @override
  String get actionCancelSuccess => 'Run cancelled';

  @override
  String get actionCancelFailed => 'Failed to cancel run';

  @override
  String get actionRerunSuccess => 'Re-run requested';

  @override
  String get searchActions => 'Search actions…';

  @override
  String get release => 'Release';

  @override
  String get latest => 'Latest';

  @override
  String get editRelease => 'Edit Release';

  @override
  String get releaseDelete => 'Delete release';

  @override
  String get releaseDeleteConfirm => 'Delete release \"%s\"?';

  @override
  String get releaseDeleted => 'Release deleted';

  @override
  String get releaseDeleteFailed => 'Failed to delete release';

  @override
  String get releaseMeta => '%s released this %s';

  @override
  String get releaseDownloads => '%s downloads';

  @override
  String get sourceCode => 'Source code';

  @override
  String get createRelease => 'Create Release';

  @override
  String get createReleaseFailed => 'Failed to create release';

  @override
  String get releaseCreated => 'Release created';

  @override
  String get releaseUpdated => 'Release updated';

  @override
  String get releaseUpdateFailed => 'Failed to update release';

  @override
  String get releaseTag => 'Tag';

  @override
  String get releaseTagHint => 'v1.0.0';

  @override
  String get releaseTitle => 'Title';

  @override
  String get releaseTitleHint => 'Release title';

  @override
  String get releaseNotes => 'Release notes';

  @override
  String get releaseNotesHint => 'Describe this release…';

  @override
  String get searchReleases => 'Search releases…';

  @override
  String get createTag => 'Create Tag';

  @override
  String get tagCreated => 'Tag created';

  @override
  String get tagCreateFailed => 'Failed to create tag';

  @override
  String get tagPushed => 'Tag pushed';

  @override
  String get tagPushFailed => 'Failed to push tag';

  @override
  String get tagDeleted => 'Tag deleted';

  @override
  String get tagDeleteFailed => 'Failed to delete tag';

  @override
  String get tagDelete => 'Delete tag';

  @override
  String get tagDeleteConfirm => 'Delete tag \"%s\"?';

  @override
  String get pushTag => 'Push tag';

  @override
  String get viewCommit => 'View commit';

  @override
  String get taggedBy => 'Tagged by %s, %s';

  @override
  String get searchTags => 'Search tags…';

  @override
  String get tagTarget => 'Target';

  @override
  String get searchTagTarget => 'Search branches or commits…';

  @override
  String get useCommitSha => 'Use commit %s';

  @override
  String get actionRerunFailedLabel => 'Re-run failed';
}
