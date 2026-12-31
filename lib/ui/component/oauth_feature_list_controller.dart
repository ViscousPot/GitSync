import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:flutter/material.dart';
import 'package:GitSync/type/showcase_feature.dart';

class OAuthPageCallbacks<T> {
  const OAuthPageCallbacks({required this.onPage, required this.onNext, required this.onError});

  final void Function(List<T>) onPage;
  final void Function(void Function()?) onNext;
  final void Function() onError;
}

typedef OAuthPageLoader<T> = void Function(OAuthPageCallbacks<T> callbacks);

abstract class OAuthFeatureListControllerBase extends ChangeNotifier {
  String get key;
  bool get featureActive => hasListeners;
  void markStale();
  void refresh();
}

class OAuthFeatureListController<T> extends OAuthFeatureListControllerBase {
  OAuthFeatureListController({required this.key, required this.featureKey, required this.loader});

  @override
  final String key;
  final String featureKey;
  final OAuthPageLoader<T> loader;

  List<T> items = [];
  bool loading = false;
  bool loadingMore = false;
  bool error = false;
  bool loaded = false;
  bool stale = false;
  double scrollOffset = 0;
  int _generation = 0;
  bool _appending = false;
  void Function()? _nextPage;

  bool get hasNext => _nextPage != null;

  void ensureLoaded() {
    if (!loaded) {
      refresh();
    } else if (stale) {
      refresh();
    }
  }

  @override
  void markStale() {
    stale = true;
  }

  void replaceItems(List<T> items) {
    this.items = items;
    loading = false;
    loadingMore = false;
    error = false;
    loaded = true;
    stale = false;
    notifyListeners();
  }

  @override
  void refresh() {
    stale = false;
    final generation = ++_generation;
    _nextPage = null;
    _appending = false;
    items = [];
    loading = true;
    loadingMore = false;
    error = false;
    loaded = false;
    notifyListeners();
    _invoke(generation);
  }

  void _invoke(int generation) {
    final callbacks = OAuthPageCallbacks<T>(
      onPage: (page) {
        if (generation != _generation) return;
        if (_appending) {
          items = [...items, ...page];
          _appending = false;
        } else {
          items = page;
        }
        loading = false;
        loaded = true;
        error = false;
        notifyListeners();
      },
      onNext: (next) {
        if (generation != _generation) return;
        _nextPage = next;
        loading = false;
        loadingMore = false;
        loaded = true;
        notifyListeners();
      },
      onError: () {
        if (generation != _generation) return;
        loading = false;
        loadingMore = false;
        error = true;
        loaded = true;
        _nextPage = null;
        notifyListeners();
      },
    );
    try {
      loader(callbacks);
    } catch (_) {
      callbacks.onError();
    }
  }

  void loadNext() {
    final next = _nextPage;
    if (next == null || loading || loadingMore) return;
    _nextPage = null;
    _appending = true;
    loadingMore = true;
    notifyListeners();
    try {
      next();
    } catch (_) {
      loadingMore = false;
      error = true;
      notifyListeners();
    }
  }
}

class OAuthFeatureListCache {
  static final Map<String, OAuthFeatureListControllerBase> _controllers = {};

  static String key(ShowcaseFeature feature, String remoteWebUrl, [String query = '']) => '${feature.name}|$remoteWebUrl|$query';

  static OAuthFeatureListController<T> get<T>({
    required String key,
    required ShowcaseFeature feature,
    required OAuthPageLoader<T> loader,
  }) {
    final existing = _controllers[key];
    if (existing is OAuthFeatureListController<T>) return existing;
    final controller = OAuthFeatureListController<T>(key: key, featureKey: feature.name, loader: loader);
    _controllers[key] = controller;
    return controller;
  }

  static void replaceDefaultItems<T>(ShowcaseFeature feature, String remoteWebUrl, List<T> items) {
    final controller = _controllers[key(feature, remoteWebUrl)];
    if (controller is OAuthFeatureListController<T>) controller.replaceItems(items);
  }

  static void invalidateFeature(ShowcaseFeature feature, String remoteWebUrl) {
    final prefix = '${feature.name}|$remoteWebUrl|';
    for (final controller in _controllers.values.where((c) => c.key.startsWith(prefix)).toList()) {
      if (controller.featureActive) {
        controller.refresh();
      } else {
        controller.markStale();
      }
    }
  }

  static void clear() => _controllers.clear();
}


class OAuthFeatureListQuery {
  const OAuthFeatureListQuery({this.filter = '', this.search = ''});

  final String filter;
  final String search;
}

class OAuthFeatureListQueryStore {
  static final Map<String, OAuthFeatureListQuery> _queries = {};

  static String _key(ShowcaseFeature feature, String remoteWebUrl) => '${feature.name}|$remoteWebUrl';

  static OAuthFeatureListQuery? read(ShowcaseFeature feature, String remoteWebUrl) => _queries[_key(feature, remoteWebUrl)];

  static void save(ShowcaseFeature feature, String remoteWebUrl, {required String filter, required String search}) {
    _queries[_key(feature, remoteWebUrl)] = OAuthFeatureListQuery(filter: filter, search: search);
  }

  static void clear() => _queries.clear();
}


class OAuthFeatureSuggestionStore {
  static final Map<String, Set<String>> _authors = {};
  static final Map<String, Set<String>> _labels = {};

  static void addAuthors(String remoteWebUrl, Iterable<String> authors) {
    final set = _authors.putIfAbsent(remoteWebUrl, () => <String>{});
    set.addAll(authors.where((author) => author.isNotEmpty));
  }

  static void addLabels(String remoteWebUrl, Iterable<String> labels) {
    final set = _labels.putIfAbsent(remoteWebUrl, () => <String>{});
    set.addAll(labels.where((label) => label.isNotEmpty));
  }

  static List<String> authors(String remoteWebUrl) => ['@me', ...?_authors[remoteWebUrl]];

  static List<String> labels(String remoteWebUrl) => _labels[remoteWebUrl]?.toList() ?? const [];

  static void clear() {
    _authors.clear();
    _labels.clear();
  }
}

class OAuthFeatureListView<T> extends StatefulWidget {
  const OAuthFeatureListView({
    super.key,
    required this.controller,
    required this.onRefresh,
    required this.itemBuilder,
    required this.emptyBuilder,
    this.filter,
    this.onItems,
  });

  final OAuthFeatureListController<T> controller;
  final List<T> Function(List<T> items)? filter;
  final void Function(List<T> items)? onItems;
  final Future<void> Function() onRefresh;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final Widget Function(BuildContext context, BoxConstraints constraints) emptyBuilder;

  @override
  State<OAuthFeatureListView<T>> createState() => _OAuthFeatureListViewState<T>();
}

class _OAuthFeatureListViewState<T> extends State<OAuthFeatureListView<T>> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController(initialScrollOffset: widget.controller.scrollOffset);
    _scrollController.addListener(_onScroll);
    widget.controller.addListener(_onControllerChanged);
    if (widget.controller.loaded) widget.onItems?.call(widget.controller.items);
    _scheduleAutoFill();
  }

  @override
  void didUpdateWidget(covariant OAuthFeatureListView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
      widget.onItems?.call(widget.controller.items);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scrollController.hasClients) return;
        final target = widget.controller.scrollOffset.clamp(0.0, _scrollController.position.maxScrollExtent);
        if ((_scrollController.offset - target).abs() > 0.5) _scrollController.jumpTo(target);
      });
      _scheduleAutoFill();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _scrollController.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    widget.onItems?.call(widget.controller.items);
    if (mounted) setState(() {});
    _scheduleAutoFill();
  }

  void _scheduleAutoFill() {
    final controller = widget.controller;
    if (!controller.hasNext || controller.loading || controller.loadingMore) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.controller != controller) return;
      if (!_scrollController.hasClients) return;
      if (_scrollController.position.maxScrollExtent <= 0 && controller.hasNext) {
        controller.loadNext();
      }
    });
  }

  void _onScroll() {
    final offset = _scrollController.offset;
    if ((widget.controller.scrollOffset - offset).abs() > 0.5) widget.controller.scrollOffset = offset;
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      widget.controller.loadNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final visible = widget.filter?.call(controller.items) ?? controller.items;
    final showTrailingLoader = controller.loading || controller.loadingMore || controller.hasNext;
    return RefreshIndicator(
      color: context.colours.tertiaryDark,
      onRefresh: widget.onRefresh,
      child: visible.isEmpty && !controller.loading
          ? LayoutBuilder(builder: (context, constraints) => widget.emptyBuilder(context, constraints))
          : ListView.builder(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: visible.length + (showTrailingLoader ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= visible.length) {
                  return Padding(
                    padding: EdgeInsets.all(spaceMD),
                    child: Center(
                      child: CircularProgressIndicator(color: context.colours.secondaryLight, strokeWidth: spaceXXXXS),
                    ),
                  );
                }
                return Padding(
                  padding: EdgeInsets.only(bottom: spaceXS),
                  child: widget.itemBuilder(context, visible[index]),
                );
              },
            ),
    );
  }
}
