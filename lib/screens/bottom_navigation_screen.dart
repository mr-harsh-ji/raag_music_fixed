import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../services/audio_player_service.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'player_screen.dart';
import 'search_screen.dart';

class BottomNavigationScreen extends StatefulWidget {
  const BottomNavigationScreen({super.key});

  @override
  State<BottomNavigationScreen> createState() => _BottomNavigationScreenState();
}

class _BottomNavigationScreenState extends State<BottomNavigationScreen> {
  int _selectedIndex = 0;
  final AudioPlayerService _audioPlayerService =
      GetIt.instance<AudioPlayerService>();
  late AudioPlayer _audioPlayer;

  final List<Widget> _screens = [
    const HomeScreen(),
    const SearchScreen(),
    const LibraryScreen(),
  ];

  static const List<Map<String, dynamic>> _navBarItemsData = [
    {'icon': Icons.home, 'label': 'Home', 'selectedColor': Colors.black},
    {'icon': Icons.search, 'label': 'Search', 'selectedColor': Colors.black},
    {
      'icon': Icons.my_library_music_rounded,
      'label': 'Library',
      'selectedColor': Colors.black,
    },
  ];

  @override
  void initState() {
    super.initState();
    _audioPlayer = _audioPlayerService.player;
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _screens[_selectedIndex],

          // Dynamic Floating Mini Music Player
          StreamBuilder<SequenceState?>(
            stream: _audioPlayer.sequenceStateStream,
            builder: (context, snapshot) {
              final state = snapshot.data;
              // If no song is playing or playlist is empty, show nothing
              if (state?.sequence.isEmpty ?? true) {
                return const SizedBox.shrink();
              }
              // Get the current song metadata from the tag
              final currentSong = state!.currentSource!.tag as SongModel;

              return Positioned(
                left: 10,
                right: 10,
                bottom: 5,
                // Adjust this value to position it above the BottomNavigationBar
                child: GestureDetector(
                  onTap: () {
                    // Navigate to the full player screen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const PlayerScreen(),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[900]?.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        QueryArtworkWidget(
                          id: currentSong.id,
                          type: ArtworkType.AUDIO,
                          artworkBorder: BorderRadius.circular(8.0),
                          artworkWidth: 50,
                          artworkHeight: 50,
                          artworkFit: BoxFit.cover,
                          nullArtworkWidget: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15.0),
                                color: Colors.grey[800],
                              ),
                              width: 50,
                              height: 50,
                              child: Icon(
                                  CupertinoIcons.double_music_note,
                                  color: Colors.white, size: 30)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                currentSong.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                currentSong.artist ?? "Unknown Artist",
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.skip_previous,
                            color: Color(0xffF8AB02),
                          ),
                          onPressed: _audioPlayer.seekToPrevious,
                        ),
                        // Play/Pause button that reflects the player state
                        StreamBuilder<bool>(
                          stream: _audioPlayer.playingStream,
                          builder: (context, snapshot) {
                            final isPlaying = snapshot.data ?? false;
                            return IconButton(
                              icon: Icon(
                                isPlaying ? Icons.pause : Icons.play_arrow,
                                color: const Color(0xffF8AB02),
                              ),
                              onPressed: () {
                                if (isPlaying) {
                                  _audioPlayer.pause();
                                } else {
                                  _audioPlayer.play();
                                }
                              },
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.skip_next,
                            color: Color(0xffF8AB02),
                          ),
                          onPressed: _audioPlayer.seekToNext,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: _navBarItemsData.map((itemData) {
          return BottomNavigationBarItem(
            icon: Icon(itemData['icon'] as IconData),
            label: itemData['label'] as String,
            backgroundColor: itemData['selectedColor'] as Color,
          );
        }).toList(),
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.shifting,
        selectedItemColor: const Color(0xffF8AB02),
        unselectedItemColor: Colors.white54,
        showUnselectedLabels: false,
        showSelectedLabels: true,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }
}
