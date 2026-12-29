import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/l10n/app_localizations.dart';
import 'package:GitSync/ui/component/ui_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localized_locales/flutter_localized_locales.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Future<String?> showLanguageSheet(BuildContext context, {String selected = 'en'}) =>
    showUiSheet<String>(context, builder: (_) => LanguageSheet(selected: selected));

class LanguageSheet extends StatelessWidget {
  const LanguageSheet({super.key, this.selected = 'en'});

  final String selected;

  static const _preferredOrder = ["en", "zh", "zh_Hant", "pt", "es", "ru", "fr", "de", "ja"];

  static final Map<String, String> languages = {
    for (final locale in [
      ..._preferredOrder,
      ...AppLocalizations.supportedLocales.map((locale) => locale.languageCode).where((code) => !_preferredOrder.contains(code)),
    ])
      locale: LocaleNamesLocalizationsDelegate.nativeLocaleNames[locale] ?? locale,
  };

  static String labelFor(String locale) => languages[locale] ?? LocaleNamesLocalizationsDelegate.nativeLocaleNames[locale] ?? locale;

  Widget _option(BuildContext context, String locale, String label) {
    final isSelected = locale == selected;
    return Material(
      color: context.colours.secondaryDark,
      borderRadius: BorderRadius.all(cornerRadiusMD),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).pop(locale),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? context.colours.tertiaryInfo : context.colours.primaryLight,
                    fontSize: textMD,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(width: spaceSM),
              if (isSelected) FaIcon(FontAwesomeIcons.check, size: textMD, color: context.colours.tertiaryInfo),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = languages.entries.toList();
    return UiSheetFrame(
      title: context.t.language,
      subtitle: context.t.languageSheetSubtitle,
      maxHeightFactor: 0.88,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            _option(context, entries[i].key, entries[i].value),
            if (i < entries.length - 1) SizedBox(height: spaceXS),
          ],
        ],
      ),
    );
  }
}
