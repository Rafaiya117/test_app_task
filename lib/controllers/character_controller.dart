import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../core/api_service.dart';
import '../models/character.dart';

class CharacterController extends ChangeNotifier {
  final ApiService api;
  CharacterController(this.api);

  List<Character> characters = [];
  int page = 1;
  bool isLoading = false;

  final cacheBox = Hive.box('characters');
  final overrideBox = Hive.box('overrides');

  Future<void> fetchCharacters({bool refresh = false}) async {
    if (isLoading) return;

    if (refresh) {
      page = 1;
      characters.clear();
    }

    isLoading = true;
    notifyListeners();

    try {
      final data = await api.fetchCharacters(page);
      List<Character> fetched =
          data.map((e) => Character.fromJson(e)).toList();

      for (var e in data) {
        cacheBox.put(e['id'], e);
      }

      characters.addAll(_applyOverrides(fetched));
      page++;
    } catch (e) {
      // fallback from cache
      characters = cacheBox.values
          .map((e) => Character.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      characters = _applyOverrides(characters);
    }

    isLoading = false;
    notifyListeners();
  }

  List<Character> _applyOverrides(List<Character> list) {
    return list.map((c) {
      final override = overrideBox.get(c.id);
      if (override == null) return c;

      final f = Map<String, dynamic>.from(override['fields']);

      return Character(
        id: c.id,
        name: f['name'] ?? c.name,
        status: f['status'] ?? c.status,
        species: f['species'] ?? c.species,
        type: f['type'] ?? c.type,
        gender: f['gender'] ?? c.gender,
        origin: f['origin'] ?? c.origin,
        location: f['location'] ?? c.location,
        image: f['image'] ?? c.image,
      );
    }).toList();
  }

  void saveOverride(int id, Map<String, dynamic> fields) {
    overrideBox.put(id, {'id': id, 'fields': fields});
    characters = _applyOverrides(characters);
    notifyListeners();
  }
}