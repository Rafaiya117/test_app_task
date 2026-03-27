import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:test_app/controllers/character_controller.dart';
import 'package:test_app/models/character.dart';
import 'package:test_app/views/character_detail_screen.dart';
import 'package:test_app/views/character_list_screen.dart';

final GoRouter router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => CharacterListScreen(),
      routes: [
        GoRoute(
          path: 'detail/:id',
          builder: (context, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
            final controller = context.read<CharacterController>();
            final character = controller.characters.firstWhere(
              (c) => c.id == id,
              orElse: () => Character(
                id: id,
                name: 'Unknown',
                status: 'unknown',
                species: 'unknown',
                type: '',
                gender: 'unknown',
                origin: 'unknown',
                location: 'unknown',
                image: '',
              ),
            );
            return CharacterDetailScreen(character: character);
          },
        ),
      ],
    ),
  ],
);