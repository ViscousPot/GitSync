import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/component/ui_labeled_field.dart';
import 'package:GitSync/ui/component/ui_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sprintf/sprintf.dart';

class UiDeviceCard extends StatefulWidget {
  const UiDeviceCard({super.key, required this.entries, this.initiallyExpanded = false});

  final List<(String, String)> entries;
  final bool initiallyExpanded;

  @override
  State<UiDeviceCard> createState() => _UiDeviceCardState();
}

class _UiDeviceCardState extends State<UiDeviceCard> {
  late bool _expanded = widget.initiallyExpanded;

  ({String unit, int rate}) _parseSchedule(String raw) {
    final parts = raw.split('|');
    final unit = parts.isNotEmpty ? parts.first.trim() : 'never';
    final rate = parts.length > 1 ? int.tryParse(parts[1].trim()) ?? 0 : 0;
    return (unit: unit, rate: rate);
  }

  String _scheduleLabel(BuildContext context, String raw) {
    final schedule = _parseSchedule(raw);
    if (schedule.unit == 'never' || schedule.rate <= 0) return context.t.manualOnly;
    final interval = switch ((schedule.unit, schedule.rate)) {
      ('min', 15) => context.t.interval15min,
      ('min', 30) => context.t.interval30min,
      ('hour', 1) => context.t.interval1hour,
      ('hour', 6) => context.t.interval6hours,
      ('hour', 12) => context.t.interval12hours,
      ('day', 1) => context.t.interval1day,
      ('week', 1) => context.t.interval1week,
      _ =>
        '${schedule.rate} ${switch (schedule.unit) {
          'min' => context.t.minutes,
          'hour' => context.t.hours,
          'day' => context.t.days,
          'week' => context.t.weeks,
          _ => schedule.unit,
        }}',
    };
    return sprintf(context.t.scheduledEvery, [interval]);
  }

  String _deviceSummary(List<(String, String)> entries) {
    String find(String needle) => entries.firstWhere((entry) => entry.$1.toLowerCase().contains(needle), orElse: () => ('', '')).$2;
    final model = find('model');
    final platform = find('platform');
    final os = find('os');
    final platformOs = [platform, os].where((value) => value.isNotEmpty).join(' ');
    final summary = [if (model.isNotEmpty) model, if (platformOs.isNotEmpty) platformOs].join(' · ');
    return summary.isNotEmpty ? summary : entries.take(2).map((entry) => entry.$2).join(' · ');
  }

  void _copyDeviceInfo(BuildContext context) {
    Clipboard.setData(ClipboardData(text: widget.entries.map((entry) => '${entry.$1}: ${entry.$2}').join('\n')));
    Fluttertoast.showToast(msg: context.t.deviceInfoCopied, toastLength: Toast.LENGTH_SHORT, gravity: null);
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.entries;
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final expanded = landscape || _expanded;
    return Material(
      color: context.colours.secondaryDark,
      borderRadius: BorderRadius.all(cornerRadiusMD),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.all(cornerRadiusMD),
            onTap: landscape ? null : () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.t.thisDevice.toUpperCase(), style: uiTinyLabelStyle(context)),
                        SizedBox(height: spaceXXXXS),
                        Text(
                          _deviceSummary(entries),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  if (!landscape) ...[
                    SizedBox(width: spaceXS),
                    FaIcon(expanded ? FontAwesomeIcons.chevronUp : FontAwesomeIcons.chevronDown, size: textSM, color: context.colours.secondaryLight),
                  ],
                ],
              ),
            ),
          ),
          if (expanded) ...[
            Padding(
              padding: EdgeInsets.only(left: spaceSM, right: spaceSM, bottom: spaceSM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Divider(height: 1, color: context.colours.tertiaryDark),
                  SizedBox(height: spaceXS),
                  for (final entry in entries)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: spaceXXXXS),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 104,
                            child: Text(
                              entry.$1,
                              style: TextStyle(color: context.colours.secondaryLight, fontSize: textXS, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Expanded(
                            child: entry.$1 == 'Scheduled Sync'
                                ? Builder(
                                    builder: (context) {
                                      final schedule = _parseSchedule(entry.$2);
                                      final enabled = schedule.unit != 'never' && schedule.rate > 0;
                                      return Align(
                                        alignment: Alignment.centerLeft,
                                        child: UiPill(
                                          _scheduleLabel(context, entry.$2),
                                          icon: enabled ? FontAwesomeIcons.clock : FontAwesomeIcons.handPointer,
                                          textColor: enabled ? context.colours.primaryLight : context.colours.secondaryLight,
                                        ),
                                      );
                                    },
                                  )
                                : Text(
                                    entry.$2,
                                    style: TextStyle(color: context.colours.primaryLight, fontSize: textXS),
                                  ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: spaceSM, right: spaceSM, bottom: spaceSM),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _copyDeviceInfo(context),
                  style: ButtonStyle(
                    backgroundColor: WidgetStatePropertyAll(context.colours.tertiaryDark),
                    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: spaceSM, vertical: spaceXS)),
                    minimumSize: WidgetStatePropertyAll(Size.zero),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusSM))),
                  ),
                  icon: FaIcon(FontAwesomeIcons.copy, size: textSM, color: context.colours.primaryLight),
                  label: Text(
                    context.t.copyDeviceInfo.toUpperCase(),
                    style: TextStyle(color: context.colours.primaryLight, fontSize: textXS, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
