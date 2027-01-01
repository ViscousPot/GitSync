import 'dart:io';

import 'package:GitSync/constant/dimens.dart';
import 'package:GitSync/constant/strings.dart';
import 'package:GitSync/ui/component/ui_page.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

class ImageViewer extends StatelessWidget {
  const ImageViewer({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context) => UiPage(
    title: p.basename(path),
    onBack: () => Navigator.of(context).canPop() ? Navigator.pop(context) : null,
    child: Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: spaceSM),
        child: Image.file(File(path)),
      ),
    ),
  );
}

Route createImageViewerRoute({required String path}) {
  return PageRouteBuilder(
    settings: const RouteSettings(name: image_viewer),
    pageBuilder: (context, animation, secondaryAnimation) => ImageViewer(path: path),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(0.0, 1.0);
      const end = Offset.zero;
      const curve = Curves.ease;

      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

      return SlideTransition(position: animation.drive(tween), child: child);
    },
  );
}
