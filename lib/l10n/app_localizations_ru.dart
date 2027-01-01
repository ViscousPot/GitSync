// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get dismiss => 'Закрыть';

  @override
  String get dontShowAgain => 'Больше не показывать';

  @override
  String get skip => 'Пропустить';

  @override
  String get done => 'Готово';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get ok => 'ОК';

  @override
  String get select => 'Выбрать';

  @override
  String get cancel => 'Отмена';

  @override
  String get learnMore => 'Узнать больше';

  @override
  String get loadingElipsis => 'Загрузка…';

  @override
  String get previous => 'Назад';

  @override
  String get next => 'Далее';

  @override
  String get finish => 'Завершить';

  @override
  String get rename => 'Переименовать';

  @override
  String get renameDescription => 'Переименовать выбранный файл или папку';

  @override
  String get selectAllDescription => 'Выбрать все видимые файлы и папки';

  @override
  String get deselectAllDescription => 'Отменить выбор всех выбранных файлов и папок';

  @override
  String get add => 'Добавить';

  @override
  String get delete => 'Удалить';

  @override
  String get optionalLabel => '(необязательно)';

  @override
  String get ios => 'iOS';

  @override
  String get android => 'Android';

  @override
  String get syncStartPull => 'Синхронизация изменений…';

  @override
  String get syncStartPush => 'Синхронизация локальных изменений…';

  @override
  String get syncNotRequired => 'Синхронизация не требуется!';

  @override
  String get syncComplete => 'Репозиторий синхронизирован!';

  @override
  String get syncInProgress => 'Синхр. выполняется';

  @override
  String get syncScheduled => 'Синхр. запланирована';

  @override
  String get detectingChanges => 'Обнаружение изменений…';

  @override
  String get thisActionCannotBeUndone => 'Это действие нельзя отменить.';

  @override
  String get forcePushProgressLabel => 'прогресс принудительной отправки';

  @override
  String get forcePullProgressLabel => 'прогресс принудительного получения';

  @override
  String get moreSyncOptionsLabel => 'дополнительные параметры синхронизации';

  @override
  String get repositorySettingsLabel => 'настройки репозитория';

  @override
  String get selectDirLabel => 'выбрать папку';

  @override
  String get backLabel => 'назад';

  @override
  String get premiumDialogTitle => 'Разблокировать Премиум';

  @override
  String get premiumTitle => 'Premium';

  @override
  String get premiumOnboardingTitle => 'More than one repo?';

  @override
  String get premiumOnboardingSubtitle =>
      'Premium is a one-time upgrade for multiple repositories, filters and LFS. Skip if one repo is all you need.';

  @override
  String get restorePurchase => 'Восстановить покупку';

  @override
  String get premiumPurchaseNow => 'Purchase now · %s';

  @override
  String get premiumEnterprise => 'Enterprise';

  @override
  String get premiumNotNow => 'Not now';

  @override
  String get premiumFootnote =>
      'Purchased via GitHub Sponsors · may take up to 1 day to activate\nRestore Purchase · sign in with GitHub to verify sponsor status\nEnterprise · volume licensing and custom billing for teams';

  @override
  String get premiumAiBadge => 'AI Credits';

  @override
  String get premiumAiTitle => 'AI Credits Included';

  @override
  String get premiumAiSubtitle => 'A one-time bonus, automatically credited with Premium.';

  @override
  String get premiumAiCreditsFeature => '37,000 AI credits (~105 chats), on the house';

  @override
  String get premiumAiPoweredFeature => 'Powered by Claude, no API key needed';

  @override
  String get premiumAiHostedFeature => 'Hosted by GitSync, ready to use in-app';

  @override
  String get premiumAiKeepFeature => 'Keep what you don\'t spend';

  @override
  String get premiumIosOnlyTag => 'iOS only';

  @override
  String get premiumLargeFilesBadge => 'Large files';

  @override
  String get premiumFiltersBadge => 'Filters';

  @override
  String get premiumStoreOnly => 'Store only';

  @override
  String get premiumAvailableOnPlayStore => 'Available on the Play Store';

  @override
  String get premiumMultiRepoTitle => 'Управление несколькими репозиториями';

  @override
  String get premiumMultiRepoSubtitle => 'Одно приложение. Все ваши репозитории.\nКаждый со своими учётными данными и настройками.';

  @override
  String get premiumUnlimitedContainers => 'Безлимитные контейнеры';

  @override
  String get premiumIndependentAuth => 'Независимая авторизация для каждого репозитория';

  @override
  String get premiumAutoAddSubmodules => 'Авто-добавление подмодулей';

  @override
  String get premiumEnhancedSyncSubtitle => 'Автоматическая фоновая синхронизация на iOS.\nДо одного раза в минуту.';

  @override
  String get premiumSyncPerMinute => 'Синхронизация каждую минуту';

  @override
  String get premiumServerTriggered => 'Push-уведомления с сервера';

  @override
  String get premiumWorksAppClosed => 'Работает даже при закрытом приложении';

  @override
  String get premiumReliableDelivery => 'Надёжная доставка по расписанию';

  @override
  String get premiumGitLfsTitle => 'Git LFS';

  @override
  String get premiumGitLfsSubtitle =>
      'Полная поддержка Git Large File Storage.\nСинхронизируйте репозитории с большими бинарными файлами без усилий.';

  @override
  String get premiumFullLfsSupport => 'Полная поддержка Git LFS';

  @override
  String get premiumTrackLargeFiles => 'Отслеживание больших бинарных файлов';

  @override
  String get premiumAutoLfsPullPush => 'Автоматический LFS pull/push';

  @override
  String get premiumGitFiltersTitle => 'Git-фильтры';

  @override
  String get premiumGitFiltersSubtitle => 'Поддержка git-фильтров, включая git-lfs,\ngit-crypt и другие в ближайшее время.';

  @override
  String get premiumGitLfsFilter => 'Фильтр git-lfs';

  @override
  String get premiumGitCryptFilter => 'Фильтр git-crypt';

  @override
  String get premiumMoreFiltersSoon => 'Скоро появятся новые фильтры';

  @override
  String get premiumIndieDevTitle => 'Built by one developer';

  @override
  String get premiumIndieDevSubtitle => 'GitSync is an independent project, not a company. Buying Premium pays for the time that goes into it.';

  @override
  String get switchToClientMode => 'Переключиться в режим клиента…';

  @override
  String get switchToSyncMode => 'Переключиться в режим синхронизации…';

  @override
  String get defaultTo => 'По умолчанию';

  @override
  String get clientMode => 'Режим клиента';

  @override
  String get clientModeDescription => 'Расширенный Git UI\n(Продвинутый)';

  @override
  String get syncMode => 'Режим синхронизации';

  @override
  String get syncModeDescription => 'Автоматическая синхронизация\n(Для начинающих)';

  @override
  String get syncNow => 'Синхронизировать изменения';

  @override
  String get syncAllChanges => 'Синхронизировать все изменения';

  @override
  String get stageAndCommit => 'Индексировать и коммитить';

  @override
  String get downloadChanges => 'Скачать изменения';

  @override
  String get uploadChanges => 'Загрузить изменения';

  @override
  String get downloadAndOverwrite => 'Скачать + Перезаписать';

  @override
  String get uploadAndOverwrite => 'Загрузить + Перезаписать';

  @override
  String get fetchRemote => 'Получить из %s';

  @override
  String get pullChanges => 'Получить изменения';

  @override
  String get pushChanges => 'Отправить изменения';

  @override
  String get updateSubmodules => 'Обновить подмодули';

  @override
  String get forcePush => 'Принудительная отправка';

  @override
  String get forcePushing => 'Принудительная отправка…';

  @override
  String get confirmForcePush => 'Подтвердить принудительную отправку';

  @override
  String get confirmForcePushMsg => 'Вы уверены, что хотите принудительно отправить эти изменения? Все текущие конфликты слияния будут прерваны.';

  @override
  String get forcePull => 'Принудительное получение';

  @override
  String get forcePulling => 'Принудительное получение…';

  @override
  String get confirmForcePull => 'Подтвердить принудительное получение';

  @override
  String get confirmForcePullMsg =>
      'Вы уверены, что хотите принудительно получить эти изменения? Все текущие конфликты слияния будут проигнорированы.';

  @override
  String get localHistoryOverwriteWarning => 'Это действие перезапишет локальную историю и не может быть отменено.';

  @override
  String get forcePushPullMessage => 'Пожалуйста, не закрывайте и не выходите из приложения до завершения процесса.';

  @override
  String get manualSync => 'Ручная синхронизация';

  @override
  String get manualSyncMsg => 'Выберите файлы, которые вы хотите синхронизировать';

  @override
  String get commit => 'Коммит';

  @override
  String get unstage => 'Снять с индексации';

  @override
  String get stage => 'Индексировать';

  @override
  String get selectAll => 'Выбрать все';

  @override
  String get deselectAll => 'Снять выделение со всех';

  @override
  String get noUncommittedChanges => 'Нет незафиксированных изменений';

  @override
  String get discardChanges => 'Отменить изменения';

  @override
  String get discardChangesTitle => 'Отменить изменения?';

  @override
  String get discardChangesMsg => 'Вы уверены, что хотите отменить все изменения в \"%s\"?';

  @override
  String get mergeConflictItemMessage => 'Есть конфликт слияния! Нажмите для разрешения';

  @override
  String get conflictingFiles => 'Conflicting files';

  @override
  String get mergeConflict => 'Конфликт слияния';

  @override
  String get mergeDialogMessage => 'Используйте редактор для разрешения конфликтов слияния';

  @override
  String get commitMessage => 'Сообщение коммита';

  @override
  String get abortMerge => 'Прервать слияние';

  @override
  String get resolveLater => 'Решить позже';

  @override
  String get keepChanges => 'Оставить изменения';

  @override
  String get current => 'Текущие';

  @override
  String get both => 'Оба';

  @override
  String get remote => 'Удаленные';

  @override
  String get incoming => 'Входящие';

  @override
  String get merge => 'Слияние';

  @override
  String get resolve => 'Решить';

  @override
  String get merging => 'Слияние…';

  @override
  String get resolving => 'Решение…';

  @override
  String get clearSelection => 'Очистить выбор';

  @override
  String get keepSelected => 'Сохранить выбранные';

  @override
  String get resolveAll => 'Решить всё';

  @override
  String get allCurrent => 'Все текущие';

  @override
  String get allIncoming => 'Все входящие';

  @override
  String get iosClearDataTitle => 'Новая установка?';

  @override
  String get iosClearDataMsg =>
      'Возможно, это переустановка. На iOS связка ключей не очищается при удалении.\n\nЕсли это не новая установка, можете пропустить этот шаг.';

  @override
  String get clearDataConfirmTitle => 'Подтверждение сброса данных';

  @override
  String get clearDataConfirmMsg => 'Все данные приложения, включая связку ключей, будут удалены. Продолжить?';

  @override
  String get iosClearDataAction => 'Очистить все данные';

  @override
  String get legacyAppUserDialogTitle => 'Добро пожаловать в новую версию!';

  @override
  String get legacyAppUserDialogMessagePart1 => 'Мы полностью перестроили приложение для лучшей производительности и будущего роста.';

  @override
  String get legacyAppUserDialogMessagePart2 =>
      'К сожалению, ваши старые настройки не могут быть перенесены, поэтому вам нужно будет настроить все заново.\n\nВсе ваши любимые функции по-прежнему здесь. Поддержка нескольких репозиториев теперь является частью небольшого разового обновления, которое помогает поддерживать дальнейшую разработку.';

  @override
  String get legacyAppUserDialogMessagePart3 => 'Спасибо, что остаетесь с нами :)';

  @override
  String get setUp => 'Настроить';

  @override
  String get welcomeSetupPrompt => 'Хотите выполнить быструю настройку?';

  @override
  String get welcomePositive => 'Поехали';

  @override
  String get welcomeNegative => 'Я знаком';

  @override
  String get notificationDialogTitle => 'Включить уведомления';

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
  String get allFilesAccessDialogTitle => 'Включить \"Доступ ко всем файлам\"';

  @override
  String get authorDetailsPromptTitle => 'Требуются данные автора';

  @override
  String get authorDetailsPromptMessage => 'Отсутствует имя автора или email. Пожалуйста, обновите их в настройках репозитория перед синхронизацией.';

  @override
  String get authorDetailsShowcasePrompt => 'Заполните данные автора';

  @override
  String get goToSettings => 'Перейти в настройки';

  @override
  String get onboardingSyncSettingsTitle => 'Настройки синхронизации';

  @override
  String get onboardingSyncSettingsSubtitle => 'Выберите, как синхронизировать ваши репозитории.';

  @override
  String get onboardingAppSyncFeatureOpen => 'Запускать синхронизацию при открытии приложения';

  @override
  String get onboardingAppSyncFeatureClose => 'Запускать синхронизацию при закрытии приложения';

  @override
  String get onboardingAppSyncFeatureSelect => 'Выбрать приложения для отслеживания';

  @override
  String get onboardingScheduledSyncFeatureFreq => 'Установить частоту синхронизации';

  @override
  String get onboardingScheduledSyncFeatureCustom => 'Выбрать произвольные интервалы на Android';

  @override
  String get onboardingScheduledSyncFeatureBg => 'Работает в фоне';

  @override
  String get onboardingQuickSyncFeatureTile => 'Синхронизация через плитку быстрых настроек';

  @override
  String get onboardingQuickSyncFeatureShortcut => 'Синхронизация через ярлыки приложения';

  @override
  String get onboardingQuickSyncFeatureWidget => 'Синхронизация через виджет на главном экране';

  @override
  String get onboardingOtherSyncFeatureAndroid => 'Android intents';

  @override
  String get onboardingOtherSyncFeatureIos => 'iOS intents';

  @override
  String get onboardingOtherSyncDescription => 'Explore additional sync methods for your platform';

  @override
  String get onboardingTapToConfigure => 'Tap to configure';

  @override
  String get showcaseGlobalSettingsTitle => 'Глобальные настройки';

  @override
  String get showcaseGlobalSettingsSubtitle => 'Общеприложенческие настройки и инструменты.';

  @override
  String get showcaseGlobalSettingsFeatureTheme => 'Настройка темы, языка и параметров отображения';

  @override
  String get showcaseGlobalSettingsFeatureBackup => 'Резервное копирование или восстановление конфигурации';

  @override
  String get showcaseGlobalSettingsFeatureSetup => 'Перезапуск guided setup или UI-тура';

  @override
  String get showcaseSyncProgressTitle => 'Статус синхронизации';

  @override
  String get showcaseSyncProgressSubtitle => 'Видите, что происходит, с первого взгляда.';

  @override
  String get showcaseSyncProgressFeatureWatch => 'Отслеживайте активные операции синхронизации в реальном времени';

  @override
  String get showcaseSyncProgressFeatureConfirm => 'Подтверждает успешное завершение синхронизации';

  @override
  String get showcaseSyncProgressFeatureErrors => 'Нажмите, чтобы увидеть ошибки или открыть просмотрщик логов';

  @override
  String get showcaseAddMoreTitle => 'Ваши контейнеры';

  @override
  String get showcaseAddMoreSubtitle => 'Управляйте несколькими репозиториями в одном месте.';

  @override
  String get showcaseAddMoreFeatureSwitch => 'Мгновенно переключайтесь между контейнерами';

  @override
  String get showcaseAddMoreFeatureManage => 'Переименовывайте или удаляйте контейнеры по необходимости';

  @override
  String get showcaseAddMoreFeaturePremium => 'Добавляйте больше контейнеров с Premium';

  @override
  String get showcaseControlTitle => 'Управление синхронизацией';

  @override
  String get showcaseControlSubtitle => 'Ваши инструменты для синхронизации и коммитов.';

  @override
  String get showcaseControlFeatureSync => 'Запуск ручной синхронизации одним нажатием';

  @override
  String get showcaseControlFeatureHistory => 'Просмотр последних коммитов';

  @override
  String get showcaseControlFeatureConflicts => 'Разрешение конфликтов слияния';

  @override
  String get showcaseControlFeatureMore => 'Доступ к force push, force pull и другим функциям';

  @override
  String get showcaseSetupGuideTitle => 'Настройка и руководство';

  @override
  String get showcaseSetupGuideSubtitle => 'Повторно пройдите обучение в любое время.';

  @override
  String get showcaseSetupGuideFeatureSetup => 'Повторный запуск guided setup с нуля';

  @override
  String get showcaseSetupGuideFeatureTour => 'Быстрый тур по основным элементам интерфейса';

  @override
  String get showcaseRepoTitle => 'Ваш репозиторий';

  @override
  String get showcaseRepoSubtitle => 'Ваш командный центр для управления этим репозиторием.';

  @override
  String get showcaseRepoFeatureAuth => 'Аутентифицируйтесь через вашего git-провайдера';

  @override
  String get showcaseRepoFeatureDir => 'Смените или выберите локальную директорию';

  @override
  String get showcaseRepoFeatureBrowse => 'Просматривайте и редактируйте файлы напрямую';

  @override
  String get showcaseRepoFeatureRemote => 'Просмотр или изменение удалённого URL';

  @override
  String get onboardingClientMode => 'Режим клиента';

  @override
  String get onboardingClientModeDescription => 'Всё, что вы ожидаете от git-клиента';

  @override
  String get onboardingClientFeatureBranch => 'Управление ветками';

  @override
  String get onboardingClientFeatureCommit => 'Ручной коммит и push';

  @override
  String get onboardingClientFeatureDiff => 'Просмотр изменений';

  @override
  String get onboardingSyncMode => 'Режим синхронизации';

  @override
  String get onboardingSyncModeDescription => 'Автоматическая фоновая синхронизация файлов';

  @override
  String get onboardingSyncFeatureAutoCommit => 'Авто-коммит и push';

  @override
  String get onboardingSyncFeatureBackground => 'Фоновая работа';

  @override
  String get onboardingSyncFeatureConflict => 'Простое разрешение конфликтов';

  @override
  String get onboardingFileExplorer => 'Проводник';

  @override
  String get onboardingBrowseFeatureHidden => 'Просмотр скрытых файлов';

  @override
  String get onboardingBrowseFeatureLog => 'Просмотр git-лога';

  @override
  String get onboardingBrowseFeatureIgnore => 'Снятие с отслеживания и игнорирование файлов';

  @override
  String get onboardingCodeEditor => 'Редактор кода';

  @override
  String get onboardingEditFeatureSyntax => 'Подсветка синтаксиса';

  @override
  String get onboardingEditFeatureAutosave => 'Автосохранение';

  @override
  String get onboardingEditFeatureExperimental => 'Экспериментальная функция';

  @override
  String get onboardingNotificationDescription => 'Уведомления информируют вас о:';

  @override
  String get onboardingNotificationFeatureSync => 'Обновлениях статуса синхронизации';

  @override
  String get onboardingNotificationFeatureConflict => 'Предупреждениях о конфликтах слияния';

  @override
  String get onboardingNotificationFeatureBug => 'Уведомлениях об ошибках';

  @override
  String get onboardingNotificationDefault => 'Все уведомления по умолчанию отключены.';

  @override
  String get onboardingFileAccessDescription => 'Доступ к файлам необходим для:';

  @override
  String get onboardingFileAccessFeatureSync => 'Синхронизации вашего репозитория';

  @override
  String get onboardingFileAccessFeatureReadWrite => 'Чтения и записи файлов';

  @override
  String get onboardingFileAccessFeatureDirectory => 'Доступа к выбранной вами папке';

  @override
  String get onboardingPremiumFeatures => 'Премиум-функции';

  @override
  String get onboardingWelcomeTitle => 'Лёгкая синхронизация файлов';

  @override
  String get onboardingWelcomeDescWorks => 'Работает\n';

  @override
  String get onboardingWelcomeDescBackground => 'в фоне,\n';

  @override
  String get onboardingWelcomeDescYourWork => 'ваша работа\n';

  @override
  String get onboardingWelcomeDescFocus => 'всегда в фокусе';

  @override
  String get onboardingChooseYourFocus => 'Выберите фокус';

  @override
  String get onboardingChangeLaterInSettings => 'Вы сможете изменить это позже в настройках';

  @override
  String get onboardingBrowseEditTitle => 'Обзор и редактирование';

  @override
  String get onboardingBrowseEditSubtitle => 'Встроенные инструменты для ваших файлов';

  @override
  String get onboardingAlmostThereTitle => 'Почти готово!';

  @override
  String get onboardingAlmostThereSubtitle => 'Вот что дальше:';

  @override
  String get onboardingStepAuthenticate => 'Аутентифицируйтесь через вашего Git-провайдера';

  @override
  String get onboardingStepClone => 'Клонируйте репозиторий на устройство';

  @override
  String get onboardingStepSyncSettings => 'Настройте параметры синхронизации';

  @override
  String get onboardingStepWiki => 'Загляните в wiki, если нужна помощь';

  @override
  String get onboardingStepAllSet => 'И вы готовы!';

  @override
  String get onboardingAuthTitle => 'Аутентификация';

  @override
  String get onboardingAuthSubtitle => 'Аутентифицируйтесь через вашего git-провайдера';

  @override
  String get onboardingLaunchWiki => 'Открыть wiki';

  @override
  String get onboardingHowYouFoundUsTitle => 'Как вы узнали о GitSync?';

  @override
  String get onboardingHowYouFoundUsSubtitle => 'Помогите нам понять, откуда приходят наши пользователи (выберите все подходящие варианты)';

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
  String get sourceWordOfMouth => 'Сарафанное радио';

  @override
  String get sourceAdvertisements => 'Реклама';

  @override
  String get sourceObsidian => 'Плагин Git для Obsidian';

  @override
  String get sourceAiSearch => 'Поиск ИИ (ChatGPT, Claude, Grok)';

  @override
  String get sourceOther => 'Другое';

  @override
  String get sourceOtherHint => 'Укажите, где';

  @override
  String get currentBranch => 'Текущая ветка';

  @override
  String get detachedHead => 'Отсоединенная HEAD';

  @override
  String get unbornBranch => 'Нерождённая ветка';

  @override
  String get commitsNotFound => 'Коммиты не найдены…';

  @override
  String get filesNotFound => 'No files found…';

  @override
  String get repoNotFound => 'Репозиторий не найден…';

  @override
  String get committed => 'зафиксировано';

  @override
  String get additions => '%s ++';

  @override
  String get deletions => '%s --';

  @override
  String get remoteUrl => 'URL репозитория';

  @override
  String get setRemoteUrl => 'Установить удалённый URL';

  @override
  String get launchInBrowser => 'Открыть в браузере';

  @override
  String get auth => 'АВТОРИЗАЦИЯ';

  @override
  String get syncSettings => 'Настройки синхронизации';

  @override
  String get enableApplicationObserver => 'Настройки синхронизации приложения';

  @override
  String get appSyncDescription => 'Автоматическая синхронизация при открытии или закрытии выбранного приложения';

  @override
  String get appSyncIosDescription => 'Автоматическая синхронизация при открытии или закрытии GitSync';

  @override
  String get iosAppSyncDocsLinkText => 'Синхронизировать при открытии/закрытии других приложений';

  @override
  String get accessibilityServiceDisclosureTitle => 'Служба спец. возможностей';

  @override
  String get accessibilityServiceDisclosureMessage =>
      'Для улучшения вашего опыта\nGitSync использует службу специальных возможностей Android для обнаружения открытия или закрытия приложений.\n\nЭто помогает нам предоставить персонализированные функции без сохранения или передачи данных.\n\nᴘᴏᴊᴀʟᴜʏsᴛᴀ ᴠᴋʟᴊuᴄʜɪᴛᴇ ɢɪᴛsʏɴᴄ ɴᴀ sʟᴇᴅᴜʏsᴄʜᴇᴍ ᴇᴋʀᴀɴᴇ';

  @override
  String get search => 'Поиск';

  @override
  String get searchEllipsis => 'Поиск…';

  @override
  String get applicationNotSet => 'Выбрать приложение(я)';

  @override
  String get selectApplication => 'Выбрать приложение(я)';

  @override
  String get multipleApplicationSelected => 'Выбрано (%s)';

  @override
  String get saveApplication => 'Сохранить';

  @override
  String get syncOnAppClosed => 'Синхронизация при закрытии приложения(й)';

  @override
  String get syncOnAppOpened => 'Синхронизация при открытии приложения(й)';

  @override
  String get iosSyncOnAppClosed => 'Синхронизация при закрытии GitSync';

  @override
  String get iosSyncOnAppOpened => 'Синхронизация при открытии GitSync';

  @override
  String get scheduledSyncSettings => 'Настройки запланированной синхронизации';

  @override
  String get scheduledSyncDescription => 'Автоматическая периодическая синхронизация в фоне';

  @override
  String get tabHome => 'Главная';

  @override
  String get iosDefaultSyncRate => 'когда iOS позволяет';

  @override
  String get every => 'каждые';

  @override
  String get scheduledSync => 'Запланированная синхронизация';

  @override
  String get custom => 'Пользовательский';

  @override
  String get interval15min => '15 мин';

  @override
  String get interval30min => '30 мин';

  @override
  String get interval1hour => '1 ч';

  @override
  String get interval6hours => '6 ч';

  @override
  String get interval12hours => '12 ч';

  @override
  String get interval1day => '1 день';

  @override
  String get interval1week => '1 нед';

  @override
  String get minutes => 'мин.';

  @override
  String get hours => 'ч.';

  @override
  String get days => 'дн.';

  @override
  String get weeks => 'нед.';

  @override
  String get enhancedScheduledSync => 'Расширенная запланированная синхронизация';

  @override
  String get quickSyncSettings => 'Настройки быстрой синхронизации';

  @override
  String get quickSyncDescription => 'Синхронизация через настраиваемые плитки, ярлыки или виджеты';

  @override
  String get otherSyncSettings => 'Другие настройки синхронизации';

  @override
  String get useForTileSync => 'Использовать для синхронизации плитки';

  @override
  String get useForTileManualSync => 'Использовать для ручной синхронизации плитки';

  @override
  String get useForShortcutSync => 'Использовать для ярлыка синхронизации';

  @override
  String get useForShortcutManualSync => 'Использовать для ярлыка ручной синхронизации';

  @override
  String get useForWidgetSync => 'Использовать для виджета синхронизации';

  @override
  String get useForWidgetManualSync => 'Использовать для виджета ручной синхронизации';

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
  String get remoteAuthMismatchTitle => 'Авторизация не подходит для этого репозитория';

  @override
  String get remoteAuthMismatchUsesSsh => 'Этот репозиторий использует SSH — нажмите для смены';

  @override
  String get remoteAuthMismatchUsesHttps => 'Этот репозиторий использует HTTPS или OAuth — нажмите для смены';

  @override
  String get selectYourGitProviderAndAuthenticate => 'Выберите вашего провайдера git и авторизуйтесь';

  @override
  String get oauthProviders => 'Провайдеры OAuth';

  @override
  String get gitProtocols => 'Протоколы Git';

  @override
  String get oauthNoAffiliation => 'Авторизация через третьи стороны;\nникакой принадлежности или одобрения не подразумевается.';

  @override
  String get oauth => 'OAuth';

  @override
  String get or => 'или';

  @override
  String get oauthAllRepos => 'OAuth (Все репозитории)';

  @override
  String get oauthScoped => 'OAuth (Ограниченный)';

  @override
  String get ensureTokenScope => 'Убедитесь, что ваш токен включает область \"repo\" для полной функциональности.';

  @override
  String get user => 'пользователь';

  @override
  String get exampleUser => 'IvanPetrov12';

  @override
  String get token => 'токен';

  @override
  String get exampleToken => 'ghp_1234abcd5678efgh';

  @override
  String get login => 'войти';

  @override
  String get pubKey => 'публичный ключ';

  @override
  String get privKey => 'приватный ключ';

  @override
  String get passphrase => 'Парольная фраза';

  @override
  String get privateKey => 'Приватный ключ';

  @override
  String get sshPubKeyExample => 'ssh-ed25519 AABBCCDDEEFF112233445566';

  @override
  String get sshPrivKeyExample => '-----BEGIN OPENSSH PRIVATE KEY----- AABBCCDDEEFF112233445566';

  @override
  String get generateKeys => 'сгенерировать ключи';

  @override
  String get confirmKeySaved => 'подтвердить сохранение ключа';

  @override
  String get confirmPrivKeyCopy => 'Подтвердить копирование ключа';

  @override
  String get confirmPrivKeyCopyMsg =>
      'Вы уверены, что хотите скопировать ваш приватный ключ в буфер обмена?\n\nЛюбой, кто имеет доступ к этому ключу, может управлять вашей учетной записью. Убедитесь, что вставляете его только в безопасных местах и очищаете буфер обмена после этого.';

  @override
  String get understood => 'Понял';

  @override
  String get importPrivateKeyMsg =>
      'Вставьте ваш приватный ключ ниже, чтобы использовать существующую учетную запись.\n\nУбедитесь, что вставляете ключ в безопасной среде, поскольку любой, кто имеет доступ к этому ключу, может управлять вашей учетной записью.';

  @override
  String get sshAuthKeyTypes =>
      'Supports OpenSSH Ed25519, ECDSA, and RSA keys. PEM RSA and ECDSA keys also work. Passphrase is optional. DSA and FIDO security keys are not supported.';

  @override
  String get importKey => 'импорт';

  @override
  String get clone => 'клонировать';

  @override
  String get gitRepoUrlHint => 'https://git.abc/xyz.git';

  @override
  String get confirmCloneOverwriteTitle => 'Папка не пуста';

  @override
  String get confirmCloneOverwriteMsg => 'Выбранная вами папка уже содержит файлы. Клонирование в неё перезапишет её содержимое.';

  @override
  String get confirmCloneOverwriteWarning => 'Это действие необратимо.';

  @override
  String get confirmCloneOverwriteAction => 'Перезаписать';

  @override
  String get repoSearchLimits => 'Ограничения поиска';

  @override
  String get repoSearchLimitsDescription =>
      'Поиск проверяет только первые 100 репозиториев. Если нужный не найден, клонируйте напрямую по HTTPS или SSH.';

  @override
  String get bareClone => 'Bare Clone';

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
  String get dangerZone => 'Опасная зона';

  @override
  String get removeFromGitSync => 'Remove from GitSync';

  @override
  String get removeFromGitSyncSubtitle => 'Keeps files on disk unless you choose otherwise';

  @override
  String get repositorySettings => 'Настройки репозитория';

  @override
  String get repositoryCard => 'Repository';

  @override
  String get edit => 'Edit';

  @override
  String get settings => 'Настройки';

  @override
  String get importCommitKey => 'Импортировать ключ';

  @override
  String get commitKeyImported => 'Ключ импортирован';

  @override
  String get useSshKey => 'Использовать ключ AUTH для подписи коммитов';

  @override
  String get syncMessageLabel => 'Сообщение синхронизации';

  @override
  String get defaultSyncMessageLabel => 'Сообщение синхронизации по умолчанию';

  @override
  String get syncMessageTimeFormatLabel => 'Формат времени сообщения синхронизации';

  @override
  String get defaultSyncMessageTimeFormatLabel => 'Формат времени сообщения синхронизации';

  @override
  String get remoteLabel => 'удаленный репозиторий по умолчанию';

  @override
  String get defaultRemote => 'origin';

  @override
  String get authorNameLabel => 'имя автора';

  @override
  String get defaultAuthorNameLabel => 'имя автора по умолчанию';

  @override
  String get authorName => 'IvanPetrov12';

  @override
  String get authorEmailLabel => 'email автора';

  @override
  String get defaultAuthorEmailLabel => 'email автора по умолчанию';

  @override
  String get authorEmail => 'ivan12@petrov.com';

  @override
  String get postFooterLabel => 'подвал';

  @override
  String get postFooterDialogInfo =>
      'Этот текст автоматически добавляется в конец issues, комментариев и pull request, которые вы создаёте. Вы можете изменить или удалить его в настройках вашего репозитория.\n\nЗначение по умолчанию для новых репозиториев можно задать в глобальных настройках в разделе «По умолчанию для репозиториев».';

  @override
  String get gitIgnore => '.gitignore';

  @override
  String get gitIgnoreHint => '.trash/\n./…';

  @override
  String get gitInfoExclude => '.git/info/exclude';

  @override
  String get gitInfoExcludeHint => '.trash/\n./…';

  @override
  String get disableSsl => 'Отключить SSL';

  @override
  String get disableSslDescription => 'Отключить безопасное соединение для HTTP-репозиториев';

  @override
  String get disableSslPromptTitle => 'Отключить SSL?';

  @override
  String get disableSslPromptMsg => 'Адрес начинается с \"http\" (небезопасно). Отключение SSL сделает URL совместимым, но снизит безопасность.';

  @override
  String get proceedAnyway => 'Всё равно продолжить?';

  @override
  String get moreOptions => 'Ещё опции';

  @override
  String get untrackAll => 'Снять всё с отслеживания';

  @override
  String get darkMode => 'Тёмная\nтема';

  @override
  String get lightMode => 'Светлая\nтема';

  @override
  String get system => 'Системная';

  @override
  String get general => 'General';

  @override
  String get signIns => 'Sign-ins';

  @override
  String get signInsSubtitle => 'Saved sign-ins your repositories share';

  @override
  String get language => 'Язык';

  @override
  String get languageDescription => 'Change the app display language';

  @override
  String get languageSheetSubtitle => 'Choose the app display language';

  @override
  String get browseEditDir => 'Каталог для обзора и редактирования';

  @override
  String get browseEditDirDescription => 'Open and edit files in a local directory';

  @override
  String get enableLineWrap => 'Включить перенос строк в редакторах';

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
  String get excludeFromRecents => 'Исключить из недавних';

  @override
  String get backupRestoreTitle => 'Восстановление зашифрованной конфигурации';

  @override
  String get encryptedBackup => 'Зашифрованная копия';

  @override
  String get encryptedRestore => 'Зашифрованное восстановление';

  @override
  String get restore => 'Восстановить';

  @override
  String get selectBackupLocation => 'Выберите место для сохранения';

  @override
  String get backupFileTemplate => 'backup_%s.gsbak';

  @override
  String get invalidPassword => 'Неверный пароль';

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
  String get community => 'Сообщество';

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
  String get guides => 'Руководства';

  @override
  String get documentation => 'Руководства и Wiki';

  @override
  String get viewDocumentation => 'Руководства и Wiki';

  @override
  String get viewDocumentationDescription => 'Open the online documentation';

  @override
  String get guidedSetupDescription => 'Replay the initial setup guide';

  @override
  String get uiGuideDescription => 'Replay the interface walkthrough';

  @override
  String get requestAFeature => 'Запросить функцию';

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
  String get contributeTitle => 'Поддержите нашу работу';

  @override
  String get improveTranslations => 'Улучшить переводы';

  @override
  String get joinTheDiscussion => 'Присоединиться к Discord';

  @override
  String get noLogFilesFound => 'Файлы журналов не найдены!';

  @override
  String get guidedSetup => 'Пошаговая настройка';

  @override
  String get uiGuide => 'Руководство по интерфейсу';

  @override
  String get viewPrivacyPolicy => 'Конфиденциальность';

  @override
  String get viewEula => 'Условия использования (EULA)';

  @override
  String get shareLogs => 'Поделиться логами';

  @override
  String get logsEmailSubjectTemplate => 'Журналы GitSync (%s)';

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
  String get repositoryDefaults => 'Стандартные настройки репозитория';

  @override
  String get miscellaneous => 'Разное';

  @override
  String get file => 'Файл';

  @override
  String get folder => 'Папка';

  @override
  String get directory => 'Каталог';

  @override
  String get confirmFileDirDeleteTitle => 'Confirm Deletion';

  @override
  String get confirmFileDirDeleteMsg => 'Вы уверены, что хотите удалить %s «%s» %s?';

  @override
  String get deleteMultipleSuffix => 'и %s других и их содержимое';

  @override
  String get deleteSingularSuffix => 'и его содержимое';

  @override
  String get createAFile => 'Создать файл';

  @override
  String get fileName => 'Имя файла';

  @override
  String get createADir => 'Создать папку';

  @override
  String get dirName => 'Имя папки';

  @override
  String get renameFileDir => 'Переименовать %s';

  @override
  String get readOnly => 'Только чтение';

  @override
  String get cut => 'Вырезать';

  @override
  String get copy => 'Копировать';

  @override
  String get paste => 'Вставить';

  @override
  String get experimental => 'Экспериментально';

  @override
  String get experimentalMsg => 'Используйте на свой страх и риск';

  @override
  String get codeEditorLimits => 'Ограничения редактора кода';

  @override
  String get codeEditorLimitsDescription =>
      'Редактор предоставляет базовое редактирование. Если вы нашли ошибку, сообщите через соответствующие опции.';

  @override
  String get openFile => 'Открыть файл';

  @override
  String get openFileDescription => 'Предпросмотр/редактирование содержимого';

  @override
  String get viewGitLog => 'просмотреть git лог';

  @override
  String get viewGitLogDescription => 'Просмотреть полную историю git';

  @override
  String get openInTextastic => 'Open in Textastic';

  @override
  String get openInTextasticDescription => 'Open file in Textastic app';

  @override
  String get ignoreUntrack => '.gitignore + Снять с отслеживания';

  @override
  String get ignoreUntrackDescription => 'Добавить в .gitignore и снять с отслеживания';

  @override
  String get excludeUntrack => '.git/info/exclude + Снять с отслеживания';

  @override
  String get excludeUntrackDescription => 'Добавить в локальный файл исключений и снять с отслеживания';

  @override
  String get ignoreOnly => 'Только добавить в .gitignore';

  @override
  String get ignoreOnlyDescription => 'Только добавить файлы в .gitignore';

  @override
  String get excludeOnly => 'Только добавить в .git/info/exclude';

  @override
  String get excludeOnlyDescription => 'Только добавить в локальный файл исключений';

  @override
  String get untrack => 'Снять с отслеживания файл(ы)';

  @override
  String get untrackDescription => 'Снять указанные файлы с отслеживания';

  @override
  String get selected => 'выбрано';

  @override
  String get ignoreAndUntrack => 'Игнорировать и снять с отслеживания';

  @override
  String get open => 'Открыть';

  @override
  String get fileDiff => 'Разница файлов';

  @override
  String get openEditFile => 'Открыть/Редактировать файл';

  @override
  String get filesChanged => 'файл(ов) изменено';

  @override
  String get commits => 'коммитов';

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
  String get addMore => 'Добавить еще';

  @override
  String get confirmRepositoryDelete => 'Подтвердить удаление репозитория';

  @override
  String get confirmRepositoryDeleteMsg => 'Вы уверены, что хотите удалить контейнер репозитория \"%s\"?';

  @override
  String get deleteRepoDirectoryCheckbox => 'Также удалить папку репозитория и все её содержимое';

  @override
  String get confirmRepositoryDeleteTitle => 'Подтвердить удаление репозитория';

  @override
  String get confirmRepositoryDeleteMessage => 'Вы уверены, что хотите удалить репозиторий \"%s\" и его содержимое?';

  @override
  String get submodulesFoundTitle => 'Подмодули найдены';

  @override
  String get submodulesFoundMessage =>
      'Добавленный репозиторий содержит подмодули. Хотите добавить их как отдельные репозитории?\n\nЭто премиум-функция.';

  @override
  String get submodulesFoundAction => 'Добавить подмодули';

  @override
  String get addRemote => 'Добавить репозиторий';

  @override
  String get deleteRemote => 'Удалить репозиторий';

  @override
  String get renameRemote => 'Переименовать репозиторий';

  @override
  String get remoteName => 'Имя репозитория';

  @override
  String get orEnterManually => 'или ввести вручную';

  @override
  String get createOnProvider => 'Создать на %s';

  @override
  String get confirmBranchCheckoutTitle => 'Переключиться на ветку?';

  @override
  String get confirmBranchCheckoutMsgPart1 => 'Вы уверены, что хотите переключиться на ветку ';

  @override
  String get confirmBranchCheckoutMsgPart2 => '?';

  @override
  String get unsavedChangesMayBeLost => 'Несохраненные изменения могут быть потеряны.';

  @override
  String get checkout => 'Переключиться';

  @override
  String get create => 'Создать';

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
  String get createBranch => 'Создать новую ветку';

  @override
  String get createBranchName => 'Имя ветки';

  @override
  String get createBranchBasedOn => 'На основе';

  @override
  String get createBranchBasedOnMsg => 'Create a new branch based on \"%s\".';

  @override
  String get createBranchHint => 'feature/new-branch';

  @override
  String get branchNameExists => 'A branch named \"%s\" already exists.';

  @override
  String get renameBranch => 'Переименовать ветку';

  @override
  String get renameBranchDescription => 'Choose a new name for \"%s\".';

  @override
  String get renameBranchHint => 'feature/name';

  @override
  String get deleteBranch => 'Удалить ветку?';

  @override
  String get deleteBranchConfirm => 'Delete branch \"%s\"?';

  @override
  String get deleteBranchNote => 'This removes the branch from this repository. This cannot be undone.';

  @override
  String get menuAmendCommit => 'Исправить коммит';

  @override
  String get menuAmendCommitDesc => 'Изменить сообщение или содержимое последнего коммита';

  @override
  String get menuUndoCommit => 'Отменить коммит';

  @override
  String get menuUndoCommitDesc => 'Отменить этот коммит, но оставить изменения в индексе';

  @override
  String get menuResetToCommit => 'Сбросить к коммиту';

  @override
  String get menuResetToCommitDesc => 'Отбросить все коммиты после этого';

  @override
  String get menuCheckoutCommit => 'Переключиться на коммит';

  @override
  String get menuCheckoutCommitDesc => 'Переключиться на этот коммит (detached HEAD)';

  @override
  String get menuRevertCommit => 'Откатить изменения коммита';

  @override
  String get menuRevertCommitDesc => 'Создать новый коммит, отменяющий эти изменения';

  @override
  String get menuCreateBranch => 'Создать ветку из коммита';

  @override
  String get menuCreateBranchDesc => 'Создать новую ветку из этого коммита';

  @override
  String get menuCreateTag => 'Создать тег';

  @override
  String get menuCreateTagDesc => 'Создать тег на этом коммите';

  @override
  String get menuCherryPick => 'Cherry Pick коммита';

  @override
  String get menuCherryPickDesc => 'Применить этот коммит на текущую ветку';

  @override
  String get menuSelectCommits => 'Выбрать коммиты';

  @override
  String get menuSelectCommitsDesc => 'Выбрать несколько коммитов для пакетных операций';

  @override
  String get menuCopySha => 'Копировать SHA';

  @override
  String get menuCopyShaDesc => 'Скопировать полный хеш коммита в буфер обмена';

  @override
  String get menuCopyTag => 'Копировать тег';

  @override
  String get menuCopyTagDesc => 'Скопировать имя тега в буфер обмена';

  @override
  String get menuViewOnProvider => 'Открыть на %s';

  @override
  String get menuViewOnProviderDesc => 'Открыть этот коммит в браузере';

  @override
  String get createBranchFromCommit => 'Создать ветку из коммита';

  @override
  String get createBranchFromCommitMsg => 'Создать новую ветку начиная с коммита %s.';

  @override
  String get checkoutCommit => 'Переключиться на коммит';

  @override
  String get checkoutCommitMsg => 'Это переведёт вас в состояние detached HEAD на коммите';

  @override
  String get checkoutCommitDetachedWarning => 'Вы не будете ни на какой ветке. Создайте новую ветку, чтобы сохранить изменения.';

  @override
  String get createTagOnCommit => 'Создать тег';

  @override
  String get createTagOnCommitMsg => 'Создать тег на коммите %s.';

  @override
  String get tagName => 'Имя тега';

  @override
  String get revertCommit => 'Откатить коммит';

  @override
  String get revertCommitMsg => 'Откатить изменения, внесённые коммитом';

  @override
  String get revertCommitWarning => 'Будет создан новый коммит, отменяющий изменения.';

  @override
  String get revert => 'Откатить';

  @override
  String get amendCommit => 'Исправить коммит';

  @override
  String get amendCommitMsg => 'Изменить сообщение коммита';

  @override
  String get amendCommitWarning => 'Это перезапишет коммит. Может потребоваться force push, если этот коммит уже был отправлен.';

  @override
  String get amend => 'Исправить';

  @override
  String get undoCommit => 'Отменить коммит';

  @override
  String get undoCommitMsg => 'Отменить коммит';

  @override
  String get undoCommitWarning => 'Коммит будет удалён, но ваши изменения останутся в индексе.';

  @override
  String get undo => 'Отменить';

  @override
  String get resetToCommit => 'Сбросить к коммиту';

  @override
  String get resetToCommitMsg => 'Сбросить к коммиту';

  @override
  String get resetToCommitWarning =>
      'Все коммиты после этого будут безвозвратно потеряны, а изменения в рабочей директории будут отброшены. Это действие нельзя отменить.';

  @override
  String get reset => 'Сбросить';

  @override
  String get cherryPickCommit => 'Cherry Pick коммита';

  @override
  String get cherryPickCommitMsg => 'Применить изменения из коммита';

  @override
  String get cherryPickCommitWarning => 'Это может вызвать конфликты слияния, если изменения пересекаются с целевой веткой.';

  @override
  String get cherryPickTargetBranch => 'Целевая ветка';

  @override
  String get cherryPick => 'Cherry Pick';

  @override
  String get cherryPickCommits => 'Cherry Pick коммитов';

  @override
  String get cherryPickCommitsMsg => 'Применить изменения из %s коммитов на';

  @override
  String get cherryPickCommitsWarning => 'Коммиты будут применены в хронологическом порядке. На каждом шаге возможны конфликты.';

  @override
  String get squashCommits => 'Сквош коммитов';

  @override
  String get squashCommitsMsg => 'Объединить %s коммитов в один';

  @override
  String get squashCommitsWarning => 'Это переписывает историю коммитов. Если эти коммиты уже были отправлены, потребуется force push.';

  @override
  String get squash => 'Сквош';

  @override
  String get squashCommitMessage => 'Сообщение сквоша';

  @override
  String get selectCommits => 'Выбрать коммиты';

  @override
  String get selectedCount => 'Выбрано: %s';

  @override
  String get issues => 'Задачи';

  @override
  String get issueFilterOpen => 'Открытые';

  @override
  String get issueFilterClosed => 'Закрытые';

  @override
  String get issuesNotFound => 'Issues не найдены…';

  @override
  String get filterLabels => 'Метки';

  @override
  String get filterAssignee => 'Ответственный';

  @override
  String get filterNone => 'Нет';

  @override
  String get pullRequests => 'Pull Request\'ы';

  @override
  String get pullRequestsNotFound => 'Pull requests не найдены…';

  @override
  String get tags => 'Теги';

  @override
  String get tagsNotFound => 'Теги не найдены…';

  @override
  String get releases => 'Релизы';

  @override
  String get releasesNotFound => 'Релизы не найдены…';

  @override
  String get preRelease => 'ПРЕ-РЕЛИЗ';

  @override
  String get draft => 'ЧЕРНОВИК';

  @override
  String get releaseAssets => 'Ассеты';

  @override
  String get noAssets => 'Нет ассетов';

  @override
  String get actions => 'Действия';

  @override
  String get actionsNotFound => 'Действия не найдены…';

  @override
  String get actionFilterAll => 'Все';

  @override
  String get actionFilterSuccess => 'Успех';

  @override
  String get actionFilterFailed => 'Ошибка';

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
  String get saveAsset => 'Save asset';

  @override
  String get useOffline => 'Use Offline';

  @override
  String get troubleshooting => 'Устранение неполадок';

  @override
  String get youreOffline => 'Вы офлайн.';

  @override
  String get someFeaturesMayNotWork => 'Некоторые функции могут не работать.';

  @override
  String get unsupportedGitAttributes => 'Этот репозиторий использует git-фильтры, доступные только в версиях из магазина.';

  @override
  String get tapToOpenPlayStore => 'Нажмите для обновления.';

  @override
  String get ongoingMergeConflict => 'Текущий конфликт слияния';

  @override
  String get networkStallRetry => 'Слабая сеть — скоро повторим';

  @override
  String get networkUnavailableRetry => 'Сеть недоступна!\nGitSync повторит попытку при подключении';

  @override
  String get networkStallManual => 'Слабая сеть — попробуйте снова';

  @override
  String get networkUnavailableManual => 'Сеть недоступна — попробуйте снова';

  @override
  String get networkRetryComplete => 'Операция из очереди выполнена';

  @override
  String get pullFailed => 'Получение не удалось! Пожалуйста, проверьте незафиксированные изменения и попробуйте снова.';

  @override
  String get reportABug => 'Сообщить об ошибке';

  @override
  String get errorOccurredTitle => 'Произошла ошибка!';

  @override
  String get cloneFailed => 'Не удалось клонировать репозиторий!';

  @override
  String get mergingExceptionMessage => 'СЛИЯНИЕ';

  @override
  String get emptyNameOrEmail => 'В конфигурации Git отсутствует имя автора или email.';

  @override
  String get errorReadingZlibStream => 'Известная проблема на некоторых устройствах. Решается последней устаревшей версией приложения.';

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
  String get errorMmapMessage => 'This is a known issue on some Android devices. Toggling memory mapped files may work around it.';

  @override
  String get errorToggleMmapLabel => 'Toggle memory mapped files';

  @override
  String get errorToggleMmapDescription => 'Switches memory mapped files on or off for libgit2. Try the operation again after toggling.';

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
  String get gitObsidianFoundTitle => 'Предупреждение Obsidian Git';

  @override
  String get gitObsidianFoundMessage =>
      'Этот репозиторий, похоже, содержит хранилище Obsidian с включённым плагином Obsidian Git.\n\nПожалуйста, отключите плагин на этом устройстве во избежание конфликтов!';

  @override
  String get gitObsidianFoundAction => 'Просмотреть документацию';

  @override
  String get githubIssueOauthTitle => 'Подключить GitHub для автоматических отчетов';

  @override
  String get githubIssueOauthMsg =>
      'Вам нужно подключить вашу учетную запись GitHub для сообщения об ошибках и отслеживания их прогресса.\nВы можете сбросить это подключение в любое время в глобальных настройках.';

  @override
  String get includeLogs => 'Приложить файл(ы) журнала';

  @override
  String get issueReportTitleTitle => 'Заголовок';

  @override
  String get issueReportTitleDesc => 'Несколько слов, резюмирующих проблему';

  @override
  String get issueReportDescTitle => 'Описание';

  @override
  String get issueReportDescDesc => 'Объясните, что происходит, более подробно';

  @override
  String get issueReportMinimalReproTitle => 'Шаги воспроизведения';

  @override
  String get issueReportMinimalReproDesc => 'Опишите шаги, приводящие к ошибке';

  @override
  String get includeLogFiles => 'Приложить файл(ы) журнала';

  @override
  String get includeLogFilesDescription =>
      'Настоятельно рекомендуется прилагать файлы журналов.\n\nЕсли вы отключите эту опцию, скопируйте соответствующие выдержки в отчёт.\n\nЖурналы прилагать необязательно.';

  @override
  String get report => 'Сообщить';

  @override
  String get issueReportSuccessTitle => 'Проблема успешно зарегистрирована';

  @override
  String get issueReportSuccessMsg =>
      'Ваша проблема была зарегистрирована. Вы можете отслеживать её прогресс и отвечать на сообщения, используя ссылку ниже.\n\nПроблемы без активности в течение 7 дней автоматически закрываются.';

  @override
  String get trackIssue => 'Отслеживать проблему';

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
  String get createNewRepository => 'Создать новый репозиторий';

  @override
  String get noGitRepoFoundMsg => 'В выбранной папке не найден git-репозиторий. Хотите создать новый здесь?';

  @override
  String get remoteSetupLaterMsg =>
      'Будет создан локальный репозиторий.\nВыполните аутентификацию и добавьте удалённый репозиторий для включения синхронизации.';

  @override
  String get noRemoteConfigured => 'Удалённый репозиторий не настроен';

  @override
  String get createRemoteRepo => 'Создать удалённый репозиторий';

  @override
  String get repoName => 'Имя репозитория';

  @override
  String get repoPublic => 'Публичный';

  @override
  String get repoPrivate => 'Приватный';

  @override
  String get creatingRemoteRepo => 'Создание удалённого репозитория…';

  @override
  String get remoteRepoCreated => 'Удалённый репозиторий создан и привязан как origin';

  @override
  String get remoteRepoCreateFailed => 'Не удалось создать удалённый репозиторий';

  @override
  String get noRemoteDetectedMsg => 'У этого репозитория не настроен удалённый репозиторий. Создать его?';

  @override
  String get createAndLinkRemote => 'Создать и привязать репозиторий';

  @override
  String get createLocalOnly => 'Только локально';

  @override
  String get initMainBranch => 'Инициализировать ветку main';

  @override
  String get continueLabel => 'Продолжить';

  @override
  String get githubScopedLoginTitle => 'Шаг 1: Войти в GitHub';

  @override
  String get githubScopedLoginMsg =>
      'Вы будете перенаправлены в GitHub для входа.\n\nВойдите с аккаунтом, у которого есть доступ к вашим репозиториям, затем авторизуйте GitSync.';

  @override
  String get githubScopedRepoTitle => 'Шаг 2: Выбрать репозитории';

  @override
  String get githubScopedRepoMsg =>
      'Выберите, к каким репозиториям GitSync может получить доступ.\n\nКогда закончите, закройте браузер, чтобы вернуться в приложение.';

  @override
  String get issueNoDescription => 'Описание не указано';

  @override
  String get issueCloseIssue => 'Закрыть issue';

  @override
  String get issueReopenIssue => 'Открыть issue заново';

  @override
  String get issueAddReaction => 'Добавить реакцию';

  @override
  String get issueStateUpdated => 'Статус issue обновлён';

  @override
  String get issueCommentAdded => 'Комментарий добавлен';

  @override
  String get issueCommentFailed => 'Не удалось добавить комментарий';

  @override
  String get issueStateUpdateFailed => 'Не удалось обновить статус';

  @override
  String get issueReactionFailed => 'Не удалось обновить реакцию';

  @override
  String get issuePreview => 'Предпросмотр';

  @override
  String get issueWrite => 'Написать';

  @override
  String get issueEditSuccess => 'Issue обновлён';

  @override
  String get issueEditFailed => 'Не удалось обновить issue';

  @override
  String get createIssue => 'Создать задачу';

  @override
  String get createIssueTitle => 'Заголовок';

  @override
  String get createIssueTitleHint => 'Заголовок issue';

  @override
  String get createIssueBody => 'Описание';

  @override
  String get createIssueBodyHint => 'Опишите issue…';

  @override
  String get createIssueSubmit => 'Отправить issue';

  @override
  String get createIssueSuccess => 'Issue успешно создан';

  @override
  String get createIssueFailed => 'Не удалось создать issue';

  @override
  String get createIssueBlankIssue => 'Пустой issue';

  @override
  String get createIssueSelectTemplate => 'Выберите шаблон';

  @override
  String get createPr => 'Создать pull request';

  @override
  String get createPrTitle => 'Заголовок';

  @override
  String get createPrTitleHint => 'Заголовок pull request';

  @override
  String get createPrBody => 'Описание';

  @override
  String get createPrBodyHint => 'Опишите ваши изменения…';

  @override
  String get createPrSubmit => 'Создать pull request';

  @override
  String get createPrSuccess => 'Pull request создан';

  @override
  String get createPrFailed => 'Не удалось создать pull request';

  @override
  String get createPrLoadFailed => 'Could not load branches and templates';

  @override
  String get createPrBaseBranch => 'База';

  @override
  String get createPrHeadBranch => 'Сравнить';

  @override
  String get createPrSelectBranch => 'Выбрать ветку';

  @override
  String get prNoDescription => 'Описание не указано';

  @override
  String get prNoActivity => 'Пока нет активности';

  @override
  String get prCommits => 'Коммиты';

  @override
  String get prCommitsNotFound => 'Коммиты не найдены';

  @override
  String get prChecks => 'Проверки';

  @override
  String get prChecksNotFound => 'Проверки не найдены';

  @override
  String get prFilesChangedNotFound => 'Изменённые файлы не найдены';

  @override
  String get prApproved => 'Одобрено';

  @override
  String get prChangesRequested => 'Запрошены изменения';

  @override
  String get prNotFound => 'Pull request не найден';

  @override
  String get prCommentAdded => 'Комментарий добавлен';

  @override
  String get prCommentFailed => 'Не удалось добавить комментарий';

  @override
  String get prReactionFailed => 'Не удалось обновить реакцию';

  @override
  String get prMentionedInPr => 'упомянут в pull request';

  @override
  String get prMentionedInIssue => 'упомянут в issue';

  @override
  String prForcePushed(Object after, Object before) {
    return 'force-push с $before на $after';
  }

  @override
  String get recentCommits => 'Последние коммиты';

  @override
  String get commitsTitle => 'Commits';

  @override
  String get branchManagement => 'Управление ветками';

  @override
  String get tabChat => 'Чат';

  @override
  String get tabFiles => 'Файлы';

  @override
  String get noRepoSetup => 'Сначала настройте репозиторий';

  @override
  String get enableAiFeatures => 'Включить функции ИИ';

  @override
  String get hideAiFeatures => 'Скрыть функции ИИ';

  @override
  String get hideAiFeaturesConfirmTitle => 'Скрыть функции ИИ?';

  @override
  String get hideAiFeaturesConfirmMsg =>
      'Это удалит вкладку ИИ и все кнопки ИИ в приложении. Вы можете снова включить функции ИИ в любое время в глобальных настройках.';

  @override
  String get aiSetupTitle => 'Настроить ИИ';

  @override
  String get aiSetupMsg => 'Настройте поставщика ИИ для использования этой функции. Перейти в настройки ИИ?';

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

  @override
  String get uiGuideStepProgress => '%s / %s';

  @override
  String get uiGuideSkipTour => 'Skip tour';

  @override
  String get uiGuideTopBarTag => 'TOP BAR';

  @override
  String get uiGuideTopBarTitle => 'Top bar and sidebar';

  @override
  String get uiGuideTopBarBody => 'Ring shows sync progress, errors and logs. Repo pill opens the sidebar with repos, App Settings and Help.';

  @override
  String get uiGuideHistoryTag => 'HISTORY';

  @override
  String get uiGuideHistoryTitle => 'Recent commits';

  @override
  String get uiGuideHistoryPointChanges => 'Tap for changes. Hold for actions. Conflicts appear inline.';

  @override
  String get uiGuideHistoryPointViews => 'Icons open the graph view, expanded view and commit selection.';

  @override
  String get uiGuideBranchesTag => 'BRANCHES';

  @override
  String get uiGuideBranchesTitle => 'Branches and worktrees';

  @override
  String get uiGuideBranchesPointSwitch => 'Tap a branch to switch, create, rename or delete.';

  @override
  String get uiGuideBranchesPointStashes => 'Stashes and worktrees sit beside it.';

  @override
  String get uiGuideSyncTag => 'SYNC';

  @override
  String get uiGuideSyncTitle => 'Sync controls';

  @override
  String get uiGuideSyncBody => 'Sync now or use the menu. Gear opens repository settings, including sync options. Bell sets alerts.';

  @override
  String get uiGuideRepoTag => 'REPOSITORY';

  @override
  String get uiGuideRepoTitle => 'Repository card';

  @override
  String get uiGuideRepoBody => 'Tap to edit auth, directory, remotes and sync. Filters, submodules and hooks sit above.';

  @override
  String get uiGuideRemoteTag => 'REMOTE FEATURES';

  @override
  String get uiGuideRemoteTitle => 'Remote features';

  @override
  String get uiGuideRemoteBody => 'Issues, PRs, releases and more when signed in.';

  @override
  String get uiGuideNavigationTag => 'NAVIGATION';

  @override
  String get uiGuideNavigationWithAiTitle => 'Chat, Home and Files';

  @override
  String get uiGuideNavigationTitle => 'Home and Files';

  @override
  String get uiGuideNavigationWithAiBody => 'Chat, Home, browse and edit files.';

  @override
  String get uiGuideNavigationBody => 'Switch between Home and Files to browse and edit your repository.';

  @override
  String get uiGuideAppSettingsTag => 'APP SETTINGS';

  @override
  String get uiGuideAppSettingsTitle => 'Replay this guide anytime';

  @override
  String get uiGuideAppSettingsBody => 'Find UI Guide in App Settings to replay this tour.';

  @override
  String get firstSyncDoneCountdown => 'DONE · %ss';

  @override
  String get firstSyncNoFilesChanged => 'No files changed';

  @override
  String get firstSyncUpToDate => 'Everything was already up to date.';

  @override
  String get firstSyncFileChanged => '%s file changed';

  @override
  String get firstSyncFilesChanged => '%s files changed';

  @override
  String get firstSyncMoreFile => '+ %s more file';

  @override
  String get firstSyncMoreFiles => '+ %s more files';

  @override
  String get firstSyncComplete => 'FIRST SYNC COMPLETE';

  @override
  String get firstSyncSyncedJustNow => 'Synced just now';

  @override
  String get firstSyncFailed => 'FIRST SYNC FAILED';

  @override
  String get firstSyncCouldntSync => 'Couldn\'t sync';

  @override
  String get firstSyncFailedBody => 'The first sync didn\'t finish. Your files are safe on this phone. Check the error sheet, then try again.';

  @override
  String get firstSyncTryAgain => 'Try again';

  @override
  String get firstSyncSkipForNow => 'Skip for now';

  @override
  String get firstSyncNextScheduled => 'Next scheduled sync';

  @override
  String get firstSyncScheduledFastForward => 'Scheduled sync is on. Fast-forwarding your first sync.';

  @override
  String get firstSyncLabel => 'FIRST SYNC';

  @override
  String get firstSyncRunningScheduled => 'Running your first scheduled sync';

  @override
  String get firstSyncSyncingFirst => 'Syncing your first change';

  @override
  String get firstSyncScheduledRunning => 'Scheduled sync is on. Running your first sync now.';

  @override
  String get firstSyncSendingFile => 'Sending Daily/2026-12-25.md to %s…';

  @override
  String get firstSyncSeeItWork => 'See it work';

  @override
  String get firstSyncFinishWithSync => 'Finish with Sync';

  @override
  String get firstSyncOpenAppPrompt => 'Open %s and change anything. Then come back here.';

  @override
  String get firstSyncTapSyncPrompt => 'Tap %s below your commits to run your first sync.';

  @override
  String get firstSyncWaitingApp => 'Waiting for a change in %s…';

  @override
  String get firstSyncWaitingTap => 'Waiting for you to tap %s';

  @override
  String get firstSyncOpenApp => 'Open %s';

  @override
  String get firstSyncJoinApps => '%s or %s';

  @override
  String get onboardingSourceReddit => 'Reddit';

  @override
  String get onboardingSourceYoutube => 'YouTube';

  @override
  String get onboardingSourceSearch => 'Search';

  @override
  String get onboardingSourceAppStore => 'App store';

  @override
  String get onboardingSourceFriend => 'A friend';

  @override
  String get onboardingSourceOther => 'Other';

  @override
  String get onboardingQuickSyncTileSync => 'Sync tile';

  @override
  String get onboardingQuickSyncManualTile => 'Manual tile';

  @override
  String get onboardingQuickSyncShortcutSync => 'Sync shortcut';

  @override
  String get onboardingQuickSyncManualShortcut => 'Manual shortcut';

  @override
  String get onboardingQuickSyncWidgetSync => 'Sync widget';

  @override
  String get onboardingQuickSyncManualWidget => 'Manual widget';

  @override
  String get onboardingHostDeviceOnly => 'this phone only';

  @override
  String get onboardingNowSuffix => ' · now';

  @override
  String get onboardingNow => ' · now';

  @override
  String get onboardingAChangeNeedsYouToPickAVersion => 'A change needs you to pick a version';

  @override
  String get onboardingAOneMinuteShortcutsAutomation => 'A one-minute Shortcuts automation';

  @override
  String get onboardingAddQuickSyncShortcuts => 'Add Quick Sync shortcuts?';

  @override
  String get onboardingAddTheGitSyncSyncActionAndSetIt => 'Add the GitSync \"Sync\" action and set it to Run Immediately';

  @override
  String get onboardingAlertsOff => 'Alerts off';

  @override
  String get onboardingAlertsOnlyWhenSomethingNeedsYou => 'Alerts only when something needs you';

  @override
  String get onboardingAllSet => 'All set';

  @override
  String get onboardingAllowAccess => 'Allow access';

  @override
  String get onboardingAllowBackgroundSync => 'Allow background sync';

  @override
  String get onboardingAllowNotifications => 'Allow notifications';

  @override
  String get onboardingAndroidCallsThisAllFilesAccessGitSyncOnly =>
      'Android calls this \"All files access\". GitSync only touches the folders you choose.';

  @override
  String get onboardingAndroidNeedsAccessibilityTurnedOnForGitSyncTo =>
      'Android needs Accessibility turned on for GitSync to know when your selected apps open or close.';

  @override
  String get onboardingAnyGitHostOverHTTPSOrSSH => 'Any Git host, over HTTPS or SSH';

  @override
  String get onboardingAppSync => 'App sync';

  @override
  String get onboardingAutoCommitPush => 'Auto commit & push';

  @override
  String get onboardingBackgroundOperation => 'Background operation';

  @override
  String get onboardingBranchManagement => 'Branch management';

  @override
  String get onboardingBringYourAutomationsBack => 'Bring your automations back';

  @override
  String get onboardingBrowseYourReposPasteAURLOrPick => 'Browse your repos, paste a URL, or pick a folder on this phone';

  @override
  String get onboardingChange => 'Change';

  @override
  String get onboardingChooseARepositoryOrFolder => 'Choose a repository or folder';

  @override
  String get onboardingChooseARepositoryPasteAURLOrStart => 'Choose a repository, paste a URL, or start with a folder on this phone.';

  @override
  String get onboardingClientModeManualCommitAndPush => 'Client Mode · manual commit and push';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingCreateSwitchAndMergeBranchesFromYourPhone => 'Create, switch and merge branches from your phone.';

  @override
  String get onboardingDiffViewer => 'Diff viewer';

  @override
  String get onboardingEMAIL => 'EMAIL';

  @override
  String get onboardingEasyConflictResolution => 'Easy conflict resolution';

  @override
  String get onboardingEditsMergeInsteadOfOverwriting => 'Edits merge instead of overwriting';

  @override
  String get onboardingEveryChangeIsSaved => 'Every change is saved';

  @override
  String get onboardingEveryDeviceOneHistory => 'Every device, one history.';

  @override
  String get onboardingEverySoOftenInTheBackground => 'Every so often in the background';

  @override
  String get onboardingEverythingIsReadyYouCanChangeAnyOf => 'Everything is ready. You can change any of this later in settings.';

  @override
  String get onboardingFORSOMEONEWHOWANTSITAUTOMATIC => 'FOR SOMEONE WHO WANTS IT AUTOMATIC';

  @override
  String get onboardingFORSOMEONEWHOWANTSMORECONTROL => 'FOR SOMEONE WHO WANTS MORE CONTROL';

  @override
  String get onboardingFreePrivateRepositoriesThirdPartySignInNo => 'Free private repositories. Third-party sign in, no affiliation implied.';

  @override
  String get onboardingFromNowOnEverySyncSavesYourChanges => 'From now on every sync saves your changes, and you can go back to any saved version.';

  @override
  String get onboardingGitSyncOnlyChecksWhichAppIsOpenIt =>
      'GitSync only checks which app is open. It never reads your screen, and nothing is collected or shared.';

  @override
  String get onboardingGitSyncOnlyNotifiesYouWhenSyncNeedsYou =>
      'GitSync only notifies you when sync needs you: a merge conflict, a stuck sync, or a failed run.';

  @override
  String get onboardingGitSyncSavesAndUploadsYourChangesForYou => 'GitSync saves and uploads your changes for you.';

  @override
  String get onboardingHowDidYouFindUs => 'How did you find us?';

  @override
  String get onboardingHowDoYouWantToWork => 'How do you want to work?';

  @override
  String get onboardingHowShouldGitSyncKeepUp => 'How should GitSync keep up?';

  @override
  String get onboardingHowShouldYourChangesBeSigned => 'How should your changes be signed?';

  @override
  String get onboardingIKnowGit => 'I know Git';

  @override
  String get onboardingIVeAddedThem => 'I\'ve added them';

  @override
  String get onboardingIVeSetItUp => 'I\'ve set it up';

  @override
  String get onboardingInShortcutsTapAutomationThenNewAutomation => 'In Shortcuts, tap Automation, then New Automation';

  @override
  String get onboardingJustThisDeviceForNow => 'Just this device for now';

  @override
  String get onboardingKeepYourHistoryOnThisPhoneConnectA => 'Keep your history on this phone. Connect a server any time.';

  @override
  String get onboardingKnowWhenASyncNeedsYouOrGets => 'Know when a sync needs you or gets stuck';

  @override
  String get onboardingLetGitSyncNoticeYourApps => 'Let GitSync notice your apps';

  @override
  String get onboardingLetYourOtherAppsSeeTheseFiles => 'Let your other apps see these files';

  @override
  String get onboardingLetSSetItUp => 'Let\'s set it up';

  @override
  String get onboardingManualCommitPush => 'Manual commit & push';

  @override
  String get onboardingMultiRepoSupportIsNowPartOfA => 'Multi-repo support is now part of a small one-time upgrade that helps fund development.';

  @override
  String get onboardingMyOwnServer => 'My own server';

  @override
  String get onboardingNAME => 'NAME';

  @override
  String get onboardingNoMore => 'No more ';

  @override
  String get onboardingNoNoiseForNormalSyncs => 'No noise for normal syncs';

  @override
  String get onboardingNoNoiseForNormalSyncsYouCanChange => 'No noise for normal syncs. You can change alerts later in each repository.';

  @override
  String get onboardingNotNow => 'Not now';

  @override
  String get onboardingNotificationsNotGranted => 'Notifications not granted';

  @override
  String get onboardingONLINESIGNINWITHONETAP => 'ONLINE · SIGN IN WITH ONE TAP';

  @override
  String get onboardingOTHER => 'OTHER';

  @override
  String get onboardingOn => 'On';

  @override
  String get onboardingOneLastThing => 'One last thing';

  @override
  String get onboardingOneTapHelpsUsReachMorePeopleLike => 'One tap helps us reach more people like you.';

  @override
  String get onboardingOnlyWhenYouSyncManually => 'Only when you sync manually';

  @override
  String get onboardingOpenGitSync => 'Open GitSync';

  @override
  String get onboardingOpenShortcuts => 'Open Shortcuts';

  @override
  String get onboardingOpensShortcuts => 'Opens Shortcuts';

  @override
  String get onboardingOptional => 'Optional';

  @override
  String get onboardingPickAsManyAsYouLikeYouCan => 'Pick as many as you like. You can change these any time.';

  @override
  String get onboardingPickTheInterfaceThatFitsYouYouCan => 'Pick the interface that fits you. You can change this later in settings.';

  @override
  String get onboardingPickWhatToKeepWithoutUsingTheTerminal => 'Pick what to keep without using the terminal.';

  @override
  String get onboardingPickWhatToSync => 'Pick what to sync';

  @override
  String get onboardingQuickSync => 'Quick sync';

  @override
  String get onboardingQuickTileWidgetOrShortcut => 'Quick tile, widget or shortcut';

  @override
  String get onboardingReady => 'Ready';

  @override
  String get onboardingRecommended => 'Recommended';

  @override
  String get onboardingReconnectYourAccounts => 'Reconnect your accounts';

  @override
  String get onboardingRestoreABackup => 'Restore a backup';

  @override
  String get onboardingRestoreScheduledSync => 'Restore scheduled sync?';

  @override
  String get onboardingReviewChangesWriteTheMessageAndPushYourself => 'Review changes, write the message and push yourself.';

  @override
  String get onboardingRunsOnAScheduleOrWhenYourNotes => 'Runs on a schedule or when your notes app closes.';

  @override
  String get onboardingSETUP => 'SET UP';

  @override
  String get onboardingSIGNIN => 'SIGN IN';

  @override
  String get onboardingScheduledSync => 'Scheduled sync';

  @override
  String get onboardingSeeEveryChangedLineBeforeYouCommit => 'See every changed line before you commit.';

  @override
  String get onboardingSetUp => 'Set up';

  @override
  String get onboardingSetUpTheRemainingOptions => 'Set up the remaining options';

  @override
  String get onboardingShortcut => 'Shortcut';

  @override
  String get onboardingSignInAgain => 'Sign in again';

  @override
  String get onboardingSignInToYourServer => 'Sign in to your server';

  @override
  String get onboardingSignInsStayOnTheDeviceThatMade => 'Sign-ins stay on the device that made the backup. Nothing is uploaded.';

  @override
  String get onboardingSoObsidianAndYourOtherAppsCanOpen => 'So Obsidian and your other apps can open what GitSync syncs.';

  @override
  String get onboardingSyncAlerts => 'Sync alerts';

  @override
  String get onboardingSyncAlertsTurnedOn => 'Sync alerts turned on';

  @override
  String get onboardingSyncIsStuckAndCanTFixItself => 'Sync is stuck and can\'t fix itself';

  @override
  String get onboardingSyncRunsQuietlyInTheBackgroundAlertsAre =>
      'Sync runs quietly in the background. Alerts are how you know it\'s working, and when it needs you.';

  @override
  String get onboardingSyncsAsYouStartAndFinishWriting => 'Syncs as you start and finish writing';

  @override
  String get onboardingThanksForStickingWithUs => 'Thanks for sticking with us :)';

  @override
  String get onboardingThisIsTheNameAndEmailAttachedTo => 'This is the name and email attached to every change you save.';

  @override
  String get onboardingThisIsWhereYourHistoryIsKeptSo => 'This is where your history is kept so every device can sync to it.';

  @override
  String get onboardingTile => 'Tile';

  @override
  String get onboardingTurnOnAlerts => 'Turn on alerts';

  @override
  String get onboardingTurnOnInSettings => 'Turn on in settings';

  @override
  String get onboardingTurnOnSyncAlerts => 'Turn on sync alerts?';

  @override
  String get onboardingWantAHeadsUpWhenSomethingNeedsYou => 'Want a heads-up when something needs you?';

  @override
  String get onboardingWeRebuiltTheAppFromTheGroundUp =>
      'We rebuilt the app from the ground up. Your old settings can\'t come across, but setting up again takes about a minute.';

  @override
  String get onboardingWelcomeToTheNewGitSync => 'Welcome to the new GitSync';

  @override
  String get onboardingWhenIOpenCloseAnApp => 'When I open & close an app';

  @override
  String get onboardingWhenITap => 'When I tap';

  @override
  String get onboardingWhenYourAppsOpenOrClose => 'When your apps open or close';

  @override
  String get onboardingWhereShouldYourFilesLive => 'Where should your files live?';

  @override
  String get onboardingWidget => 'Widget';

  @override
  String get onboardingWidgetControlCenterOrShortcut => 'Widget, Control Center or Shortcut';

  @override
  String get onboardingWorksOffline => 'Works offline';

  @override
  String get onboardingYouCanChangeThisLaterInAppSettings => 'You can change this later in App settings.';

  @override
  String get onboardingYouCanGoBackToAnyOfThose => 'You can go back to any of those saved versions.';

  @override
  String get onboardingYouReAllSet => 'You\'re all set';

  @override
  String get onboardingYourBackupRemembersTheseSyncOptionsButDevice =>
      'Your backup remembers these sync options, but device permissions and home screen shortcuts have to be set up again on this device.';

  @override
  String get onboardingYourFilesLiveWhereYouChooseNotIn => 'Your files live where you choose, not in our cloud';

  @override
  String get onboardingAllOffline => 'all offline';

  @override
  String get onboardingIOSDoesThisThroughAShortcutsAutomationIt => 'iOS does this through a Shortcuts automation. It takes about a minute.';

  @override
  String get onboardingInTheBackground => 'in the background';

  @override
  String get onboardingSavedVersion => 'saved version';

  @override
  String get onboardingSavedVersions => 'saved versions';

  @override
  String get onboardingWhenYouTap => 'when you tap';

  @override
  String get onboardingWhenYourAppsOpenOrClose2 => 'when your apps open or close';

  @override
  String get onboardingAppsOr => '%s or %s';

  @override
  String get onboardingRepoTargetProvider => '%s · %s';

  @override
  String get onboardingRepoTargetHost => '%s/%s';

  @override
  String get onboardingDocumentsPath => 'Documents/%s';

  @override
  String get onboardingRepoFolderTarget => 'Documents/%s → %s';

  @override
  String get onboardingRepoDocumentsTarget => '%s → Documents/%s';

  @override
  String get onboardingSyncWhenAppsOpenClose => 'when your apps open or close';

  @override
  String get onboardingSyncWhenAppCloses => 'when %s closes';

  @override
  String get onboardingSyncEveryShort => 'every %s';

  @override
  String get onboardingSyncWhenManual => 'when you tap';

  @override
  String get onboardingSyncsSummary => 'Syncs %s';

  @override
  String get onboardingSignedInAgainOne => 'Signed in again · %s repository reconnected';

  @override
  String get onboardingSignedInAgainMany => 'Signed in again · %s repositories reconnected';

  @override
  String get onboardingReconnectedProgress => '%s OF %s RECONNECTED';

  @override
  String get onboardingUsedBy => 'Used by %s';

  @override
  String get onboardingSignInMore => 'Sign in to %s more';

  @override
  String get onboardingLetNoticeApps => 'Let GitSync notice %s';

  @override
  String get onboardingLetNoticeAppOpens => 'Let GitSync notice when %s opens';

  @override
  String get onboardingAccessibilityApp => 'Android needs Accessibility turned on for GitSync to know when %s opens or closes.';

  @override
  String get onboardingYourApp => 'your app';

  @override
  String get onboardingAppSyncRestored => 'App sync restored for %s';

  @override
  String get onboardingEveryLower => 'every %s';

  @override
  String get onboardingRestoreScheduledBody => '%s for %s. Allow GitSync to run it in the background and tell you when it needs attention.';

  @override
  String get onboardingRestoreScheduledFineprint => 'You can change the schedule any time in %s settings.';

  @override
  String get onboardingScheduledRestoredToast => 'Scheduled sync restored · %s for %s';

  @override
  String get onboardingQuickRestoreBody =>
      'Home screen tiles, widgets and shortcuts don\'t transfer in a backup. Add %s for %s from your home screen.';

  @override
  String get onboardingQuickRestoreFineprint => 'They stay linked to %s once added.';

  @override
  String get onboardingQuickRestoredToast => 'Quick sync restored for %s';

  @override
  String get onboardingRestoreAuthBody =>
      'Your backup restored %s repositories, but sign-ins stay on the device that made the backup. Sign in again for each account below.';

  @override
  String get onboardingOpenOrClose => 'open or close';

  @override
  String get onboardingOpensOrCloses => 'opens or closes';

  @override
  String get onboardingScheduledTaskSummary => 'Every %s in the background';

  @override
  String get onboardingRestoreSyncProgress => '%s OF %s SET UP';

  @override
  String get onboardingRepoOnPhone => '%s is on this phone';

  @override
  String get onboardingRepoOnPhoneShort => '%s · on this phone';

  @override
  String get onboardingFilesLabel => 'files';

  @override
  String get onboardingAppOpensOrCloses => 'When %s opens or closes';

  @override
  String get onboardingWhenIosAllows => 'When iOS allows · %s';

  @override
  String get onboardingSyncWhenAppOpensCloses => 'Sync when %s opens or closes';

  @override
  String get onboardingShortcutsInstruction => 'Choose App, pick %s, tick Is Opened and Is Closed';

  @override
  String get onboardingProviderOAuth => '%s OAuth';

  @override
  String get onboardingAuthorNameHint => 'Alex Smith';

  @override
  String get onboardingAuthorEmailHint => 'alex@example.com';

  @override
  String get onboardingExampleFileName => 'final-v2-REAL.md';

  @override
  String get onboardingWhenAppsVerb => 'When %s %s';

  @override
  String get onboardingAuthProfileSubtitle => '%s · %s';

  @override
  String get onboardingAuthGithubApp => 'GitHub App';

  @override
  String get onboardingAuthGithubOAuth => 'GitHub OAuth';

  @override
  String get onboardingAuthGitlabOAuth => 'GitLab OAuth';

  @override
  String get onboardingAuthGiteaOAuth => 'Gitea OAuth';

  @override
  String get onboardingAuthCodebergOAuth => 'Codeberg OAuth';

  @override
  String get onboardingAuthHttps => 'HTTPS';

  @override
  String get onboardingAuthSshKey => 'SSH key';

  @override
  String get onboardingMergeConflictPreviewTitle => 'Merge conflict in %s';

  @override
  String get onboardingMergeConflictPreviewBody => 'Daily/2026-12-25.md changed on two devices. Tap to choose what to keep.';

  @override
  String get onboardingReadyRepoTarget => '%s → %s';
}
