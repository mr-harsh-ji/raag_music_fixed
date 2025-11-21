import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> with SingleTickerProviderStateMixin {
  final OnAudioQuery _audioQuery = OnAudioQuery();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
            title: const Text("Library"),
            bottom: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: "Albums"),
                Tab(text: "Artists"),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildAlbumView(),
              _buildArtistView(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAlbumView() {
    return FutureBuilder<List<AlbumModel>>(
      future: _audioQuery.queryAlbums(
        sortType: null,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      ),
      builder: (context, item) {
        if (item.hasError) {
          return Center(child: Text(item.error.toString(), style: const TextStyle(color: Colors.white)));
        }

        if (item.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final albums = item.data;
        if (albums == null || albums.isEmpty) {
          return const Center(child: Text("No Albums Found", style: TextStyle(color: Colors.white)));
        }

        return GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.8,
          ),
          itemCount: albums.length,
          itemBuilder: (context, index) {
            return Card(
              color: Colors.transparent,
              elevation: 0,
              child: Column(
                children: [
                  QueryArtworkWidget(
                    id: albums[index].id,
                    type: ArtworkType.ALBUM,
                    artworkWidth: 150,
                    artworkHeight: 150,
                    nullArtworkWidget: const Icon(
                      Icons.album,
                      color: Colors.white,
                      size: 150,
                    ),
                  ),
                  Text(
                    albums[index].album,
                    style: const TextStyle(color: Colors.white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    albums[index].artist ?? "Unknown Artist",
                    style: const TextStyle(color: Colors.grey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildArtistView() {
    return FutureBuilder<List<ArtistModel>>(
      future: _audioQuery.queryArtists(
        sortType: null,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      ),
      builder: (context, item) {
        if (item.hasError) {
          return Center(child: Text(item.error.toString(), style: const TextStyle(color: Colors.white)));
        }

        if (item.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final artists = item.data;
        if (artists == null || artists.isEmpty) {
          return const Center(child: Text("No Artists Found", style: TextStyle(color: Colors.white)));
        }

        return ListView.builder(
          itemCount: artists.length,
          itemBuilder: (context, index) {
            return ListTile(
              leading: QueryArtworkWidget(
                id: artists[index].id,
                type: ArtworkType.ARTIST,
                nullArtworkWidget: const Icon(
                  Icons.person,
                  color: Colors.white,
                ),
              ),
              title: Text(
                artists[index].artist,
                style: const TextStyle(color: Colors.white),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                "${artists[index].numberOfAlbums} Albums | ${artists[index].numberOfTracks} Songs",
                style: const TextStyle(color: Colors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            );
          },
        );
      },
    );
  }
}
