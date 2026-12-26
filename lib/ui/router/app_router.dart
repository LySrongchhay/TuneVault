import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tune_vault/service/discover_service.dart';
import 'package:tune_vault/service/library_service.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/service/playlist_service.dart';
import 'package:tune_vault/ui/screens/discover.dart';
import 'package:tune_vault/ui/screens/home_shell.dart';
import 'package:tune_vault/ui/screens/library.dart';
import 'package:tune_vault/ui/screens/playlist.dart';
import 'package:tune_vault/ui/screens/playlist_detail.dart';

GoRouter createAppRouter({
  required LibraryService libraryService,
  required PlaylistService playlistService,
  required DiscoverService discoverService,
  required PlaybackController playbackController,
  required ValueNotifier<int> playlistsRevision,
  required VoidCallback onPlaylistsChanged,
}) {
  return GoRouter(
    initialLocation: "/library",
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          final bool showAppBar = !state.uri.path.startsWith('/playlist/');
          return HomeShell(
            navigationShell: navigationShell,
            playbackController: playbackController,
            showAppBar: showAppBar,
          );
        },
        branches: [
          // branch 0 - library
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: "/library",
                builder: (context, state) => LibraryScreen(
                  libraryService: libraryService,
                  playbackController: playbackController,
                ),
              ),
            ],
          ),

          // branch 1 - playlist
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: "/playlist",
                builder: (context, state) => PlaylistScreen(
                  playlistService: playlistService,
                  playback: playbackController,
                  revision: playlistsRevision,
                  onPlaylistsChanged: onPlaylistsChanged,
                ),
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

                      return PlaylistDetailScreen(
                        playlist: matches.first,
                        libraryService: libraryService,
                        playlistService: playlistService,
                        playback: playbackController,
                        revision: playlistsRevision,
                        onPlaylistsChanged: onPlaylistsChanged,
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
                builder: (context, state) => DiscoverScreen(
                  discoverService: discoverService,
                  playback: playbackController,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
