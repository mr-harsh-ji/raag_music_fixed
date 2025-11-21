import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/audio_player_service.dart';
import 'all_songs_screen.dart';
import 'player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final OnAudioQuery _audioQuery = OnAudioQuery();
  final AudioPlayerService _audioPlayerService =
      GetIt.instance<AudioPlayerService>();
  bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    _checkAndRequestPermissions();
  }

  Future<void> _checkAndRequestPermissions() async {
    var status = await Permission.audio.status;
    if (!status.isGranted) {
      status = await Permission.audio.request();
    }
    setState(() {
      _hasPermission = status.isGranted;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF282828), Color(0xFF000000)],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text(
              "RaagMusic",
              style: TextStyle(
                color: Color(0xffF8AB02),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: _hasPermission
              ? FutureBuilder<List<SongModel>>(
                  future: _audioQuery.querySongs(
                    sortType: SongSortType.TITLE,
                    orderType: OrderType.DESC_OR_GREATER, // Corrected value
                    uriType: UriType.EXTERNAL,
                    ignoreCase: true,
                  ),
                  builder: (context, item) {
                    if (item.hasError) {
                      return Center(
                        child: Text(
                          item.error.toString(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      );
                    }

                    if (item.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final songs = item.data;
                    if (songs == null || songs.isEmpty) {
                      return const Center(
                        child: Text(
                          "No Songs Found",
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    }

                    return SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12, right: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            //1st grid box player...
                            const Text(
                              "Quick picks",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 20,
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: (70) * 3,
                              child: GridView.builder(
                                scrollDirection: Axis.horizontal,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      mainAxisSpacing: 2,
                                      crossAxisSpacing: 12,
                                      mainAxisExtent: 320,
                                    ),
                                itemCount: songs.length > 9 ? 9 : songs.length,
                                itemBuilder: (context, index) {
                                  final song = songs[index];
                                  return GestureDetector(
                                    onTap: () {
                                      _audioPlayerService.playSongs(
                                        songs,
                                        index,
                                      );
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          // Corrected call
                                          builder: (context) =>
                                              const PlayerScreen(),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.only(
                                        bottom: 4.0,
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          QueryArtworkWidget(
                                            id: song.id,
                                            type: ArtworkType.AUDIO,
                                            artworkBorder:
                                                BorderRadius.circular(8.0),
                                            artworkWidth: 60,
                                            artworkHeight: 60,
                                            artworkFit: BoxFit.cover,
                                            nullArtworkWidget: Container(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(8.0),
                                                color: Colors.grey[800],
                                              ),
                                              width: 60,
                                              height: 60,
                                              child: Icon(
                                                CupertinoIcons
                                                    .double_music_note,
                                                color: Colors.white,
                                                size: 30,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  song.title,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 17,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  song.artist ??
                                                      "Unknown Artist",
                                                  style: const TextStyle(
                                                    color: Colors.grey,
                                                    fontSize: 13,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: () {},
                                            icon: const Icon(
                                              Icons.more_vert,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),

                            //1st square box player---
                            const SizedBox(height: 15),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "Recently played",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontSize: 20,
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            AllSongsScreen(songs: songs),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    "See all",
                                    style: TextStyle(
                                      color: Colors.grey[400],
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 190,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: songs.length > 15
                                    ? 15
                                    : songs.length,
                                itemBuilder: (context, index) {
                                  final song = songs[index];
                                  return GestureDetector(
                                    onTap: () {
                                      _audioPlayerService.playSongs(
                                        songs,
                                        index,
                                      );
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          // Corrected call
                                          builder: (context) =>
                                              const PlayerScreen(),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: 130,
                                      margin: const EdgeInsets.only(
                                        right: 12.0,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          QueryArtworkWidget(
                                            id: song.id,
                                            type: ArtworkType.AUDIO,
                                            artworkBorder:
                                                BorderRadius.circular(8.0),
                                            artworkWidth: 130,
                                            artworkHeight: 130,
                                            artworkFit: BoxFit.cover,
                                            nullArtworkWidget: Container(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(8.0),
                                                color: Colors.grey[800],
                                              ),
                                              width: 130,
                                              height: 130,
                                              child: Icon(
                                                CupertinoIcons
                                                    .double_music_note,
                                                color: Colors.white,
                                                size: 50,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            song.title,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            song.artist ?? "Unknown Artist",
                                            style: TextStyle(
                                              color: Colors.grey[400],
                                              fontSize: 12,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),

                            //2nd square box player---
                            const SizedBox(height: 15),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "My top tracks",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontSize: 20,
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            AllSongsScreen(songs: songs),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    "See all",
                                    style: TextStyle(
                                      color: Colors.grey[400],
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 190,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: songs.length > 15
                                    ? 15
                                    : songs.length,
                                itemBuilder: (context, index) {
                                  final song = songs[index];
                                  return GestureDetector(
                                    onTap: () {
                                      _audioPlayerService.playSongs(
                                        songs,
                                        index,
                                      );
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          // Corrected call
                                          builder: (context) =>
                                          const PlayerScreen(),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: 130,
                                      margin: const EdgeInsets.only(
                                        right: 12.0,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          QueryArtworkWidget(
                                            id: song.id,
                                            type: ArtworkType.AUDIO,
                                            artworkBorder:
                                            BorderRadius.circular(8.0),
                                            artworkWidth: 130,
                                            artworkHeight: 130,
                                            artworkFit: BoxFit.cover,
                                            nullArtworkWidget: Container(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                BorderRadius.circular(8.0),
                                                color: Colors.grey[800],
                                              ),
                                              width: 130,
                                              height: 130,
                                              child: Icon(
                                                CupertinoIcons
                                                    .double_music_note,
                                                color: Colors.white,
                                                size: 50,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            song.title,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            song.artist ?? "Unknown Artist",
                                            style: TextStyle(
                                              color: Colors.grey[400],
                                              fontSize: 12,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),

                            //2nd grid box player...
                            const Text(
                              "Last session",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 20,
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: (70) * 3,
                              child: GridView.builder(
                                scrollDirection: Axis.horizontal,
                                gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  mainAxisSpacing: 2,
                                  crossAxisSpacing: 12,
                                  mainAxisExtent: 320,
                                ),
                                itemCount: songs.length > 9 ? 9 : songs.length,
                                itemBuilder: (context, index) {
                                  final song = songs[index];
                                  return GestureDetector(
                                    onTap: () {
                                      _audioPlayerService.playSongs(
                                        songs,
                                        index,
                                      );
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          // Corrected call
                                          builder: (context) =>
                                          const PlayerScreen(),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.only(
                                        bottom: 4.0,
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                        children: [
                                          QueryArtworkWidget(
                                            id: song.id,
                                            type: ArtworkType.AUDIO,
                                            artworkBorder:
                                            BorderRadius.circular(8.0),
                                            artworkWidth: 60,
                                            artworkHeight: 60,
                                            artworkFit: BoxFit.cover,
                                            nullArtworkWidget: Container(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                BorderRadius.circular(8.0),
                                                color: Colors.grey[800],
                                              ),
                                              width: 60,
                                              height: 60,
                                              child: Icon(
                                                CupertinoIcons
                                                    .double_music_note,
                                                color: Colors.white,
                                                size: 30,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                              MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  song.title,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 17,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                  TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  song.artist ??
                                                      "Unknown Artist",
                                                  style: const TextStyle(
                                                    color: Colors.grey,
                                                    fontSize: 13,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                  TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: () {},
                                            icon: const Icon(
                                              Icons.more_vert,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                )
              : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Permission not granted to read audio files.",
                        style: TextStyle(color: Colors.white, fontSize: 18),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: _checkAndRequestPermissions,
                        child: const Text("Request Permission"),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
