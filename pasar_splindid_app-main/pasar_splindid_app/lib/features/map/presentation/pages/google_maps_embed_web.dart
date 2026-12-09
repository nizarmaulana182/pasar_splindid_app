import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

final Set<String> _registeredViewTypes = {};

Widget buildGoogleMapsEmbed(String apiKey) {
  final viewType = 'pasar-splendid-google-map-${apiKey.hashCode}';
  if (_registeredViewTypes.add(viewType)) {
    ui_web.platformViewRegistry.registerViewFactory(viewType, (viewId) {
      final iframe = web.HTMLIFrameElement()
        ..src = Uri.https('www.google.com', '/maps/embed/v1/place', {
          'key': apiKey,
          'q': 'Pasar Splendid Malang, Jl. Brawijaya, Kota Malang',
          'zoom': '16',
          'language': 'id',
        }).toString()
        ..title = 'Peta Google Pasar Splendid Malang';
      iframe
        ..setAttribute('allowfullscreen', 'true')
        ..setAttribute('loading', 'lazy')
        ..style.border = '0'
        ..style.width = '100%'
        ..style.height = '100%';
      return iframe;
    });
  }

  return HtmlElementView(viewType: viewType);
}
