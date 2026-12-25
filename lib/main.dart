import 'package:flutter/material.dart';
import 'package:tune_vault/service/library_service.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/service/player_service.dart';
import 'package:tune_vault/ui/screens/home_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  PlayerService playerService = PlayerService();
  LibraryService libraryService = LibraryService();
  libraryService.loadDefaultTracks();
  PlaybackController playbackController = PlaybackController(
    playerService: playerService,
  );

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeShell(
        libraryService: libraryService,
        playbackController: playbackController,
      ),
    ),
  );
}
