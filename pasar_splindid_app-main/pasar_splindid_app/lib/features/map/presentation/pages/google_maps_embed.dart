import 'package:flutter/widgets.dart';

import 'google_maps_embed_stub.dart'
    if (dart.library.js_interop) 'google_maps_embed_web.dart' as platform;

Widget buildGoogleMapsEmbed(String apiKey) =>
    platform.buildGoogleMapsEmbed(apiKey);
