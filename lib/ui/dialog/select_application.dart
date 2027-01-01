import 'dart:async';

import 'package:GitSync/api/accessibility_service_helper.dart';
import 'package:GitSync/api/helper.dart';
import 'package:GitSync/api/manager/storage.dart';
import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/global.dart';
import 'package:GitSync/ui/dialog/ui_dialog.dart';
import 'package:flutter/material.dart' as mat;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Future<void> showDialog(BuildContext parentContext, Set<String>? prevSelectedApplications) async {
  final List<String> selectedApplications = prevSelectedApplications?.toList() ?? [];
  final searchController = TextEditingController();
  final Map<String, Uint8List?> iconCache = {};
  final Map<String, String> labelCache = {};
  bool initialised = false;
  List<String> originalDeviceApplications = [];
  List<String>? deviceApplications;

  return await mat.showDialog(
    context: parentContext,
    builder: (BuildContext context) => UiAlertDialog(
      title: SizedBox(
        width: uiDialogWidth(context),
        child: Text(context.t.selectApplication, style: uiDialogTitleStyle(context)),
      ),
      content: StatefulBuilder(
        builder: (BuildContext context, setState) {
          initAsync(() async {
            if (initialised) return;

            initialised = true;
            originalDeviceApplications = await AccessibilityServiceHelper.getDeviceApplications();
            deviceApplications = [...originalDeviceApplications];
            setState(() {});
          });
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              uiDialogTextField(
                context,
                controller: searchController,
                label: context.t.search,
                onChanged: (searchText) {
                  debounce(selectApplicationSearchReference, 100, () async {
                    if (searchText.isEmpty) {
                      deviceApplications = [...originalDeviceApplications];
                    }

                    final List<String> filteredPackageNames = [];

                    for (var devicePackageName in originalDeviceApplications) {
                      Future<String> labelFuture;
                      if (labelCache.containsKey(devicePackageName)) {
                        labelFuture = Future.value(labelCache[devicePackageName]!);
                      } else {
                        labelFuture = AccessibilityServiceHelper.getApplicationLabel(devicePackageName).then((label) {
                          labelCache[devicePackageName] = label;
                          return label;
                        });
                      }
                      if ((await labelFuture).toLowerCase().contains(searchText.toLowerCase().trim())) {
                        filteredPackageNames.add(devicePackageName);
                      }
                    }

                    deviceApplications = [...filteredPackageNames];
                    setState(() {});
                  });
                },
              ),
              SizedBox(height: spaceMD),
              deviceApplications == null
                  ? Padding(
                      padding: EdgeInsets.symmetric(vertical: spaceSM),
                      child: Center(child: CircularProgressIndicator(color: context.colours.primaryLight)),
                    )
                  : SizedBox(
                      width: double.maxFinite,
                      height: MediaQuery.of(context).size.height / 3,
                      child: GridView.builder(
                        shrinkWrap: true,
                        itemCount: <String>{...selectedApplications, ...(deviceApplications!)}.toList().length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: spaceSM,
                          mainAxisSpacing: spaceSM,
                        ),
                        itemBuilder: (BuildContext context, int index) {
                          final packageName = <String>{...selectedApplications, ...deviceApplications!}.toList()[index];

                          Future<Uint8List?> iconFuture;
                          if (iconCache.containsKey(packageName)) {
                            iconFuture = Future.value(iconCache[packageName]!);
                          } else {
                            iconFuture = AccessibilityServiceHelper.getApplicationIcon(packageName).then((bytes) {
                              iconCache[packageName] = bytes;
                              return bytes;
                            });
                          }

                          Future<String> labelFuture;
                          if (labelCache.containsKey(packageName)) {
                            labelFuture = Future.value(labelCache[packageName]!);
                          } else {
                            labelFuture = AccessibilityServiceHelper.getApplicationLabel(packageName).then((label) {
                              labelCache[packageName] = label;
                              return label;
                            });
                          }

                          return Stack(
                            key: Key(packageName),
                            children: [
                              TextButton(
                                onPressed: () {
                                  if (selectedApplications.contains(packageName)) {
                                    selectedApplications.remove(packageName);
                                  } else {
                                    selectedApplications.add(packageName);
                                  }
                                  setState(() {});
                                },
                                style: ButtonStyle(
                                  alignment: Alignment.centerLeft,
                                  backgroundColor: WidgetStatePropertyAll(context.colours.secondaryDark),
                                  padding: WidgetStatePropertyAll(EdgeInsets.all(spaceSM)),
                                  shape: WidgetStatePropertyAll(
                                    RoundedRectangleBorder(borderRadius: BorderRadius.all(cornerRadiusMD), side: BorderSide.none),
                                  ),
                                ),
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                        height: textXXL,
                                        width: textXXL,
                                        child: FutureBuilder(
                                          future: iconFuture,
                                          builder: (context, snapshot) => snapshot.data == null
                                              ? CircularProgressIndicator(color: context.colours.tertiaryLight)
                                              : Image.memory(snapshot.data!, height: textXXL, width: textXXL, gaplessPlayback: true),
                                        ),
                                      ),
                                      SizedBox(height: spaceSM),
                                      FutureBuilder(
                                        future: labelFuture,
                                        builder: (context, snapshot) => Text(
                                          (snapshot.data ?? "").toUpperCase(),
                                          textAlign: TextAlign.center,
                                          style: TextStyle(color: context.colours.primaryLight, fontSize: textSM, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (selectedApplications.contains(packageName))
                                Positioned(
                                  top: spaceSM,
                                  right: spaceSM,
                                  child: FaIcon(FontAwesomeIcons.solidCircleCheck, color: context.colours.primaryPositive, size: textXL),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
            ],
          );
        },
      ),
      actions: [
        uiDialogActionButton(context, context.t.cancel),
        uiDialogActionButton(
          context,
          context.t.saveApplication,
          icon: FontAwesomeIcons.check,
          colour: context.colours.primaryPositive,
          textColour: context.colours.primaryDark,
          onPressed: () async {
            await uiSettingsManager.setStringList(StorageKey.setman_packageNames, selectedApplications);
            if (!context.mounted) return;
            Navigator.of(context).pop();
          },
        ),
      ],
    ),
  );
}
