import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';

class AudioPlayerService {
  AudioPlayerService._privateConstructor();
  static final AudioPlayerService _instance = AudioPlayerService._privateConstructor();

  factory AudioPlayerService() {
    return _instance;
  }

  final AudioPlayer player = AudioPlayer();

  Future<void> playSongs(List<SongModel> songs, int initialIndex) async {
    final playlist = ConcatenatingAudioSource(
      children: songs.map((song) {
        return AudioSource.uri(Uri.parse(song.uri!), tag: song);
      }).toList(),
    );

    try {
      await player.setAudioSource(playlist, initialIndex: initialIndex);
      await player.play();
    } catch (e) {
      print("Error playing songs: $e");
    }
  }
}
