import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tune_vault/service/discover_service.dart';
import 'package:tune_vault/service/library_service.dart';
import 'package:tune_vault/service/playlist_service.dart';
import 'package:tune_vault/ui/screens/discover.dart';
import 'package:tune_vault/ui/screens/home_shell.dart';
import 'package:tune_vault/ui/screens/library.dart';
import 'package:tune_vault/ui/screens/playlist.dart';

GoRouter createAppRouter({
  required LibraryService libraryService,
  required PlaylistService playlistService,
  required DiscoverService discoverService,
  required ValueNotifier<int> playlistsRevision,
  required VoidCallback onPlaylistsChanged,
}) {
  return GoRouter(
    initialLocation: "/library",
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return HomeShell(navigationShell: navigationShell);
        },
        branches: [
          // branch 0 - libray
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: "/library",
                builder: (context, state) => const Library(),
                // LibraryScreen(
                //   library: libraryService,
                //   playback: playbackController,
                //   playlistService: playlistService,
                //   onPlaylistsChanged: onPlaylistsChanged,
                // )
              ),
            ],
          ),

          // branch 1 - playlist
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: "/playlist",
                builder: (context, state) => const Playlist(),

                routes: [
                  GoRoute(
                    path: ":id",
                    builder: (context, state) {
                      final String id = state.pathParameters['id']!;
                      final matches = playlistService.playlists
                          .where((p) => p.id == id)
                          .toList();

                      if (matches.isEmpty) {
                        return const Scaffold(
                          body: Center(child: Text("Playlist not found")),
                        );
                      }

                      return Scaffold(
                        appBar: AppBar(title: Text(matches.first.name)),
                        body: Center(child: Text("Playlist ID: $id")),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),

          // branch 2 - discover
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: "/discover",
                builder: (context, state) => const Discover(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
