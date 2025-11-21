import 'dart:async';
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:marquee/marquee.dart';

import '../services/audio_player_service.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  final AudioPlayerService _audioPlayerService =
      GetIt.instance<AudioPlayerService>();
  late AudioPlayer _audioPlayer;
  late PageController _pageController;

  bool _isVolumeSliderVisible = false;
  Timer? _volumeHideTimer;

  @override
  void initState() {
    super.initState();
    _audioPlayer = _audioPlayerService.player;
    _pageController = PageController(
      initialPage: _audioPlayer.currentIndex ?? 0,
    );

    _audioPlayer.currentIndexStream.listen((index) {
      if (index != null && index != _pageController.page?.round()) {
        _pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 400),
          curve: Curves.ease,
        );
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _volumeHideTimer?.cancel();
    super.dispose();
  }

  void _showVolumeSlider() {
    _volumeHideTimer?.cancel();
    if (mounted) setState(() => _isVolumeSliderVisible = true);
    _volumeHideTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isVolumeSliderVisible = false);
    });
  }

  // CORRECTED DURATION FORMATTING
  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    if (duration.inHours > 0) {
      return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
    }
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  void _playPause() =>
      _audioPlayer.playing ? _audioPlayer.pause() : _audioPlayer.play();

  void _showSpeedSelector(BuildContext context) {
    final speeds = [
      {'value': 0.25, 'label': '0.25x 🐌'},
      {'value': 0.5, 'label': '0.5x 🐢'},
      {'value': 0.75, 'label': '0.75x 🦥'},
      {'value': 1.0, 'label': '1.0x 🙂'},
      {'value': 1.25, 'label': '1.25x 🐕'},
      {'value': 1.5, 'label': '1.5x 🦊'},
      {'value': 1.75, 'label': '1.75x 🐆'},
      {'value': 2.0, 'label': '2.0x 🐇'},
    ];
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Select Speed'),
        backgroundColor: const Color(0xFF282828),
        titleTextStyle: const TextStyle(color: Color(0xffF8AB02), fontSize: 20),
        children: speeds
            .map(
              (speedData) => SimpleDialogOption(
                onPressed: () {
                  _audioPlayer.setSpeed(speedData['value'] as double);
                  Navigator.pop(context);
                },
                child: Text(
                  speedData['label'] as String,
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildMarquee(String text, TextStyle style) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textPainter = TextPainter(
          text: TextSpan(text: text, style: style),
          maxLines: 1,
          textDirection: TextDirection.ltr,
        )..layout();
        return textPainter.width > constraints.maxWidth
            ? Marquee(
                text: text,
                style: style,
                scrollAxis: Axis.horizontal,
                crossAxisAlignment: CrossAxisAlignment.center,
                blankSpace: 20.0,
                velocity: 50.0,
                pauseAfterRound: const Duration(seconds: 1),
              )
            : Center(
                child: Text(text, style: style, textAlign: TextAlign.center),
              );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    var scrSize = MediaQuery.of(context).size;

    return StreamBuilder<SequenceState?>(
      stream: _audioPlayer.sequenceStateStream,
      builder: (context, snapshot) {
        final state = snapshot.data;
        final sequence = state?.sequence ?? [];
        if (sequence.isEmpty) {
          return const Scaffold(
            backgroundColor: Color(0xFF282828),
            body: Center(
              child: Text(
                "No Song Playing",
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
        }

        final currentSong = state!.currentSource!.tag as SongModel;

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
              body: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          color: Colors.white,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () {},
                            icon: Icon(Icons.lyrics, color: Colors.white),
                          ),
                          IconButton(
                            onPressed: () {},
                            icon: Icon(Icons.more_vert, color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: scrSize.height * 0.02),
                  RawGestureDetector(
                    gestures: {
                      VerticalDragGestureRecognizer:
                          GestureRecognizerFactoryWithHandlers<
                            VerticalDragGestureRecognizer
                          >(() => VerticalDragGestureRecognizer(), (instance) {
                            instance.onUpdate = (details) {
                              // REVERTED to internal audio player volume for smoothness
                              final newVolume =
                                  (_audioPlayer.volume - details.delta.dy / 200)
                                      .clamp(0.0, 1.0);
                              _audioPlayer.setVolume(newVolume);
                              _showVolumeSlider();
                            };
                          }),
                    },
                    child: SizedBox(
                      height: scrSize.height * 0.4,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          PageView.builder(
                            controller: _pageController,
                            itemCount: sequence.length,
                            onPageChanged: (index) =>
                                _audioPlayer.seek(Duration.zero, index: index),
                            itemBuilder: (context, index) {
                              final song = sequence[index].tag as SongModel;
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20.0,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8.0),
                                  child: QueryArtworkWidget(
                                    id: song.id,
                                    type: ArtworkType.AUDIO,
                                    artworkWidth: scrSize.width * 0.85,
                                    artworkHeight: scrSize.height * 0.4,
                                    artworkFit: BoxFit.cover,
                                    artworkQuality: FilterQuality.high,
                                    size: 1000,
                                    keepOldArtwork: true,
                                    nullArtworkWidget: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          15.0,
                                        ),
                                        color: Colors.grey[800],
                                      ),
                                      width: scrSize.width * 0.85,
                                      height: scrSize.height * 0.4,
                                      child: Icon(
                                        CupertinoIcons.double_music_note,
                                        color: Colors.white,
                                        size: 200,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 300),
                            opacity: _isVolumeSliderVisible ? 1.0 : 0.0,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(50),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 10,
                                  sigmaY: 10,
                                ),
                                child: Container(
                                  width: 80,
                                  height: scrSize.height * 0.30,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                  ),
                                  child: StreamBuilder<double>(
                                    stream: _audioPlayer.volumeStream,
                                    // REVERTED to internal volume stream
                                    builder: (context, volumeSnapshot) {
                                      final volume =
                                          volumeSnapshot.data ??
                                          _audioPlayer.volume;
                                      return Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Align(
                                            alignment: Alignment.bottomCenter,
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(50),
                                              child: Align(
                                                heightFactor: volume,
                                                child: Container(
                                                  color: Color(0xffF8AB02)
                                                      .withOpacity(0.9),
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            bottom: 20,
                                            child: Icon(
                                              volume > 0.5
                                                  ? Icons.volume_up
                                                  : volume > 0
                                                  ? Icons.volume_down
                                                  : Icons.volume_off,
                                              color: Colors.white,
                                              size: 30,
                                            ),
                                          ),
                                          Text(
                                            "${(volume * 100).toStringAsFixed(0)}%",
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          SizedBox(height: scrSize.height * 0.05),
                          Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: _buildMarquee(
                              currentSong.title,
                              const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 35,
                              ),
                            ),
                          ),
                          Container(
                            height: 25,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: _buildMarquee(
                              currentSong.artist ?? "Unknown Artist",
                              const TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 20.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                StreamBuilder<double>(
                                  stream: _audioPlayer.speedStream,
                                  builder: (context, snapshot) => TextButton(
                                    onPressed: () =>
                                        _showSpeedSelector(context),
                                    child: Text(
                                      '${snapshot.data ?? 1.0}x',
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20.0,
                            ),
                            child: StreamBuilder<Duration>(
                              stream: _audioPlayer.positionStream,
                              builder: (context, snapshot) {
                                final position = snapshot.data ?? Duration.zero;
                                final duration =
                                    _audioPlayer.duration ?? Duration.zero;
                                return Column(
                                  children: [
                                    Slider(
                                      value: (duration.inSeconds > 0)
                                          ? (position.inSeconds /
                                                    duration.inSeconds)
                                                .clamp(0.0, 1.0)
                                          : 0.0,
                                      min: 0.0,
                                      max: 1.0,
                                      onChanged: (value) =>
                                          _audioPlayer.seek(duration * value),
                                      activeColor: Color(0xffF8AB02),
                                      inactiveColor: Colors.grey,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20.0,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            _formatDuration(position),
                                            style: TextStyle(
                                              color: Colors.grey,
                                            ),
                                          ),
                                          Text(
                                            _formatDuration(duration),
                                            style: TextStyle(
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(30.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                StreamBuilder<bool>(
                                  stream: _audioPlayer.shuffleModeEnabledStream,
                                  builder: (context, snapshot) => IconButton(
                                    icon: Icon(Icons.shuffle),
                                    color: snapshot.data ?? false
                                        ? Color(0xffF8AB02)
                                        : Color(0xff765204),
                                    onPressed: () async {
                                      await _audioPlayer.setShuffleModeEnabled(
                                        !(snapshot.data ?? false),
                                      );
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            "Shuffle ${!(snapshot.data ?? false) ? "ON" : "OFF"}",
                                          ),
                                          duration: Duration(seconds: 1),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.skip_previous_rounded),
                                  color: Color(0xffF8AB02),
                                  iconSize: 40,
                                  onPressed: _audioPlayer.seekToPrevious,
                                ),
                                StreamBuilder<bool>(
                                  stream: _audioPlayer.playingStream,
                                  builder: (context, snapshot) => IconButton(
                                    icon: Icon(
                                      snapshot.data ?? false
                                          ? Icons.pause_circle_filled_rounded
                                          : Icons.play_circle_fill_rounded,
                                    ),
                                    color: Color(0xffF8AB02),
                                    iconSize: 60,
                                    onPressed: _playPause,
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.skip_next_rounded),
                                  color: Color(0xffF8AB02),
                                  iconSize: 40,
                                  onPressed: _audioPlayer.seekToNext,
                                ),
                                StreamBuilder<LoopMode>(
                                  stream: _audioPlayer.loopModeStream,
                                  builder: (context, snapshot) => IconButton(
                                    icon: Icon(
                                      snapshot.data == LoopMode.one
                                          ? Icons.repeat_one
                                          : Icons.repeat,
                                    ),
                                    color: snapshot.data != LoopMode.off
                                        ? Color(0xffF8AB02)
                                        : Color(0xff765204),
                                    onPressed: () {
                                      final newMode =
                                          snapshot.data == LoopMode.off
                                          ? LoopMode.one
                                          : LoopMode.off;
                                      _audioPlayer.setLoopMode(newMode);
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            "Repeat ${newMode == LoopMode.one ? "ON" : "OFF"}",
                                          ),
                                          duration: Duration(seconds: 1),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
