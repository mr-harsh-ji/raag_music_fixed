import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../services/audio_player_service.dart';
import 'player_screen.dart';

class AllSongsScreen extends StatelessWidget {
  final List<SongModel> songs;
  final AudioPlayerService _audioPlayerService = GetIt.instance<AudioPlayerService>();

  AllSongsScreen({super.key, required this.songs});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF282828),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("All Songs"),
      ),
      body: ListView.builder(
        itemCount: songs.length,
        itemBuilder: (context, index) {
          final song = songs[index];
          return ListTile(
            leading: QueryArtworkWidget(
              id: song.id,
              type: ArtworkType.AUDIO,
              artworkBorder: BorderRadius.circular(4.0),
              nullArtworkWidget: const Icon(Icons.music_note, color: Colors.white),
            ),
            title: Text(
              song.title,
              style: const TextStyle(color: Colors.white),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              song.artist ?? "Unknown Artist",
              style: const TextStyle(color: Colors.grey),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () {
              _audioPlayerService.playSongs(songs, index);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const PlayerScreen()));
            },
          );
        },
      ),
    );
  }
}
