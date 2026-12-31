import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/awareness_resource.dart';

class AwarenessResourceRepository {
  static const _assetPath = 'assets/data/awareness_resources.json';

  Future<List<AwarenessResource>> loadResources() async {
    final source = await rootBundle.loadString(_assetPath, cache: false);
    final document = jsonDecode(source) as Map<String, dynamic>;
    final resources = document['resources'] as List<dynamic>;
    return resources
        .map(
          (resource) =>
              AwarenessResource.fromJson(resource as Map<String, dynamic>),
        )
        .toList(growable: false);
  }
}
