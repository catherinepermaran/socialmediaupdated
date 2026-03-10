import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../models/verse_model.dart';
import '../services/api_service.dart';
import '../screens/comments_screen.dart';

class ReelsScreen extends StatefulWidget {
  const ReelsScreen({super.key});

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  final VerseApiService _apiService = VerseApiService();
  late Future<List<VersePost>> _reelsFuture;
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Store video controllers for each reel - allow null values
  final Map<int, VideoPlayerController?> _videoControllers = {};
  final Map<int, bool> _isMuted = {};

  // Bible-themed video URLs (public domain/creative commons religious videos)
  final List<Map<String, dynamic>> _bibleVideos = [
    {
      'url': 'https://media.istockphoto.com/id/1202262417/video/church-service-with-praise-and-worship-music.mp4',
      'title': 'The Creation',
      'verse': 'Genesis 1:1',
      'description': 'In the beginning, God created the heavens and the earth.',
      'story': 'The story of creation - how God spoke the world into existence in seven days. On day one, God created light. On day two, He created the sky. On day three, He created land and plants. On day four, He created the sun, moon, and stars. On day five, He created fish and birds. On day six, He created animals and humans. On day seven, He rested.',
      'theme': 'Creation',
      'color': Colors.blue,
      'icon': Icons.wb_sunny,
    },
    {
      'url': 'https://media.istockphoto.com/id/1172374594/video/sunset-at-sea-with-cross-on-the-coast.mp4',
      'title': 'Noah\'s Ark',
      'verse': 'Genesis 6:14',
      'description': 'Make yourself an ark of gopher wood. Make rooms in the ark, and cover it inside and out with pitch.',
      'story': 'God saw that the earth was filled with violence and corruption. He instructed Noah, a righteous man, to build an ark to save his family and two of every kind of animal. Noah obeyed God, and when the ark was complete, God sent rain for 40 days and 40 nights, flooding the entire earth. After the flood, God placed a rainbow in the sky as a promise never to destroy the earth by flood again.',
      'theme': 'Salvation',
      'color': Colors.brown,
      'icon': Icons.sailing,
    },
    {
      'url': 'https://media.istockphoto.com/id/1127154517/video/beautiful-sunset-with-clouds-and-sun-rays.mp4',
      'title': 'Abraham\'s Covenant',
      'verse': 'Genesis 12:2',
      'description': 'I will make you into a great nation, and I will bless you; I will make your name great, and you will be a blessing.',
      'story': 'God called Abraham (then called Abram) to leave his homeland of Ur and go to a land that God would show him. God promised to make Abraham the father of a great nation, even though he and his wife Sarah were old and childless. Abraham believed God\'s promise, and it was credited to him as righteousness. Through Abraham\'s descendants, all nations of the earth would be blessed.',
      'theme': 'Faith',
      'color': Colors.orange,
      'icon': Icons.star,
    },
    {
      'url': 'https://media.istockphoto.com/id/1151192375/video/burning-flame-on-black-background.mp4',
      'title': 'Moses and the Burning Bush',
      'verse': 'Exodus 3:2',
      'description': 'There the angel of the LORD appeared to him in flames of fire from within a bush. Moses saw that though the bush was on fire it did not burn up.',
      'story': 'While tending sheep in the wilderness, Moses saw a remarkable sight: a bush that was on fire but not consumed. When he approached, God spoke to him from the bush, calling him to lead the Israelites out of slavery in Egypt. Despite his fears and insecurities, Moses obeyed God and became one of the greatest leaders in biblical history.',
      'theme': 'Calling',
      'color': Colors.red,
      'icon': Icons.local_fire_department,
    },
    {
      'url': 'https://media.istockphoto.com/id/1170830998/video/moses-splits-the-sea-3d-animation-exodus-the-bible.mp4',
      'title': 'The Ten Commandments',
      'verse': 'Exodus 20:3',
      'description': 'You shall have no other gods before me.',
      'story': 'After freeing the Israelites from Egypt, God led them to Mount Sinai. There, amidst thunder, lightning, and smoke, God gave Moses the Ten Commandments - His divine law for His people. These commandments formed the foundation of God\'s covenant with Israel and continue to guide believers today in their relationship with God and others.',
      'theme': 'Law',
      'color': Colors.purple,
      'icon': Icons.table_rows,
    },
    {
      'url': 'https://media.istockphoto.com/id/1281198297/video/ancient-battle-scene-with-army-of-soldiers-on-a-field-at-sunset.mp4',
      'title': 'David and Goliath',
      'verse': '1 Samuel 17:45',
      'description': 'David said to the Philistine, "You come against me with sword and spear and javelin, but I come against you in the name of the LORD Almighty."',
      'story': 'The Philistine army had a champion named Goliath, a giant over nine feet tall who terrified the Israelite soldiers. Young David, a shepherd boy, volunteered to fight him, not with weapons of war but with faith in God. With just a sling and five smooth stones, David struck Goliath and defeated him, proving that God can bring victory through those who trust in Him.',
      'theme': 'Courage',
      'color': Colors.green,
      'icon': Icons.shield,
    },
    {
      'url': 'https://media.istockphoto.com/id/1278915297/video/lion-walking-in-the-savannah.mp4',
      'title': 'Daniel in the Lion\'s Den',
      'verse': 'Daniel 6:22',
      'description': 'My God sent his angel and shut the mouths of the lions. They have not hurt me, because I was found innocent in his sight.',
      'story': 'Daniel served faithfully under the Persian king Darius, but jealous officials tricked the king into signing a law that made it illegal to pray to anyone except the king. Daniel continued to pray to God, and was thrown into a den of lions as punishment. God sent an angel to shut the mouths of the lions, and Daniel was completely unharmed.',
      'theme': 'Protection',
      'color': Colors.amber,
      'icon': Icons.pets,
    },
    {
      'url': 'https://media.istockphoto.com/id/1253729962/video/whale-underwater-surface.mp4',
      'title': 'Jonah and the Whale',
      'verse': 'Jonah 2:1',
      'description': 'From inside the fish Jonah prayed to the LORD his God.',
      'story': 'God told Jonah to go to Nineveh and preach against their wickedness, but Jonah ran away on a ship in the opposite direction. God sent a great storm, and Jonah was thrown overboard. A great fish swallowed him, and for three days and nights, Jonah prayed from inside the fish. God caused the fish to vomit Jonah onto dry land, and Jonah finally obeyed God\'s call.',
      'theme': 'Repentance',
      'color': Colors.teal,
      'icon': Icons.water,
    },
    {
      'url': 'https://media.istockphoto.com/id/1271851171/video/bethlehem-star-shining-over-manger-silhouette-of-holy-family-nativity-scene-merry-christmas.mp4',
      'title': 'The Birth of Jesus',
      'verse': 'Luke 2:7',
      'description': 'And she gave birth to her firstborn, a son. She wrapped him in cloths and placed him in a manger, because there was no guest room available for them.',
      'story': 'Mary and Joseph traveled to Bethlehem for a census, and while they were there, the time came for Jesus to be born. Because there was no room in the inn, Jesus was born in a humble stable and laid in a manger. Angels announced His birth to shepherds in the fields, and wise men from the East came to worship Him, fulfilling Old Testament prophecies.',
      'theme': 'Hope',
      'color': Colors.yellow,
      'icon': Icons.crib,
    },
    {
      'url': 'https://media.istockphoto.com/id/1347812192/video/jesus-walking-on-water-christian-animation.mp4',
      'title': 'Jesus Walks on Water',
      'verse': 'Matthew 14:29',
      'description': '"Come," he said. Then Peter got down out of the boat, walked on the water and came toward Jesus.',
      'story': 'After feeding the five thousand, Jesus sent His disciples ahead in a boat while He went up on a mountainside to pray. During the night, a storm arose, and Jesus came to them walking on the water. Peter asked to come to Jesus on the water, and for a moment, he walked on water too - until he took his eyes off Jesus and began to sink. Jesus caught him, teaching a powerful lesson about faith.',
      'theme': 'Faith',
      'color': Colors.lightBlue,
      'icon': Icons.water_drop,
    },
    {
      'url': 'https://media.istockphoto.com/id/1266817874/video/good-samaritan-helping-injured-man-by-the-road.mp4',
      'title': 'The Good Samaritan',
      'verse': 'Luke 10:33',
      'description': 'But a Samaritan, as he traveled, came where the man was; and when he saw him, he took pity on him.',
      'story': 'A man was robbed, beaten, and left for dead on the road. A priest and a Levite both passed by without helping. But a Samaritan, someone despised by the Jews, stopped and cared for the man, taking him to an inn and paying for his recovery. Jesus told this parable to teach that our neighbor is anyone in need, and we should love them as ourselves.',
      'theme': 'Compassion',
      'color': Colors.pink,
      'icon': Icons.volunteer_activism,
    },
    {
      'url': 'https://media.istockphoto.com/id/1130675732/video/father-hugging-his-son-at-sunset-family-love-and-relationship-concept.mp4',
      'title': 'The Prodigal Son',
      'verse': 'Luke 15:20',
      'description': 'But while he was still a long way off, his father saw him and was filled with compassion for him; he ran to his son, threw his arms around him and kissed him.',
      'story': 'A younger son demanded his inheritance early and wasted it on reckless living. When a famine came, he found himself feeding pigs and longing to eat their food. He decided to return home and ask to be a servant. But his father saw him from a distance, ran to him, and welcomed him back with open arms, celebrating his return. This parable shows God\'s unconditional love for repentant sinners.',
      'theme': 'Forgiveness',
      'color': Colors.orange,
      'icon': Icons.family_restroom,
    },
    {
      'url': 'https://media.istockphoto.com/id/1174180212/video/cross-on-golgotha-at-sunset-with-jesus-christ-silhouette.mp4',
      'title': 'The Crucifixion',
      'verse': 'John 19:30',
      'description': 'When he had received the drink, Jesus said, "It is finished." With that, he bowed his head and gave up his spirit.',
      'story': 'Jesus was arrested, tried unjustly, and condemned to death by crucifixion. He was beaten, mocked, and forced to carry His cross to Golgotha. There, He was nailed to the cross between two criminals. For six hours, He hung on the cross, speaking words of forgiveness and love. At the ninth hour, He cried out, "It is finished," and gave up His spirit, completing the work of salvation.',
      'theme': 'Sacrifice',
      'color': Colors.red,
      'icon': Icons.cruelty_free,
    },
    {
      'url': 'https://media.istockphoto.com/id/1272060378/video/empty-tomb-of-jesus-christ-with-light-coming-out-3d-animation.mp4',
      'title': 'The Resurrection',
      'verse': 'Matthew 28:6',
      'description': 'He is not here; he has risen, just as he said. Come and see the place where he lay.',
      'story': 'On the third day after His crucifixion, women went to Jesus\' tomb to anoint His body. They found the stone rolled away and the tomb empty. An angel told them, "He is not here; He has risen!" Jesus appeared to Mary Magdalene, to His disciples, and to more than 500 people, proving that He had conquered death. His resurrection is the foundation of Christian faith.',
      'theme': 'Victory',
      'color': Colors.yellow,
      'icon': Icons.celebration,
    },
    {
      'url': 'https://media.istockphoto.com/id/1297349747/video/jesus-ascends-to-heaven-3d-animation-christian-bible-concept.mp4',
      'title': 'The Ascension',
      'verse': 'Acts 1:9',
      'description': 'After he said this, he was taken up before their very eyes, and a cloud hid him from their sight.',
      'story': 'For forty days after His resurrection, Jesus appeared to His disciples and taught them about the Kingdom of God. Then, on the Mount of Olives, He blessed them and was taken up into heaven, a cloud hiding Him from their sight. Two angels appeared and promised that Jesus would return in the same way they saw Him go into heaven.',
      'theme': 'Hope',
      'color': Colors.purple,
      'icon': Icons.cloud,
    },
    {
      'url': 'https://media.istockphoto.com/id/1132753661/video/fire-flames-on-black-background.mp4',
      'title': 'Pentecost',
      'verse': 'Acts 2:4',
      'description': 'All of them were filled with the Holy Spirit and began to speak in other tongues as the Spirit enabled them.',
      'story': 'Fifty days after the resurrection, the disciples were gathered together when suddenly a sound like a mighty wind filled the house and tongues of fire rested on each of them. They were filled with the Holy Spirit and began to speak in other languages. Peter preached to the crowd, and about 3,000 people were baptized that day, marking the birth of the church.',
      'theme': 'Empowerment',
      'color': Colors.red,
      'icon': Icons.whatshot,
    },
    {
      'url': 'https://media.istockphoto.com/id/1254500303/video/dramatic-sunlight-through-clouds-and-cross-silhouette.mp4',
      'title': 'Paul\'s Conversion',
      'verse': 'Acts 9:4',
      'description': 'He fell to the ground and heard a voice say to him, "Saul, Saul, why do you persecute me?"',
      'story': 'Saul of Tarsus was a zealous persecutor of Christians, arresting and imprisoning them. On the road to Damascus to arrest more believers, a bright light from heaven suddenly shone around him. He fell to the ground and heard Jesus\' voice. Blinded by the encounter, he was led to Damascus where a disciple named Ananias restored his sight. Saul was baptized and became Paul, the greatest missionary in church history.',
      'theme': 'Transformation',
      'color': Colors.green,
      'icon': Icons.tour,
    },
    {
      'url': 'https://media.istockphoto.com/id/1130244883/video/medieval-knight-armor-on-battlefield.mp4',
      'title': 'The Armor of God',
      'verse': 'Ephesians 6:11',
      'description': 'Put on the full armor of God, so that you can take your stand against the devil\'s schemes.',
      'story': 'Paul taught believers about spiritual warfare, describing the armor God provides: the belt of truth, the breastplate of righteousness, shoes of the gospel of peace, the shield of faith, the helmet of salvation, and the sword of the Spirit (God\'s Word). With this armor, believers can stand firm against spiritual attacks and remain strong in their faith.',
      'theme': 'Spiritual Warfare',
      'color': Colors.grey,
      'icon': Icons.shield,
    },
    {
      'url': 'https://media.istockphoto.com/id/1285394832/video/orchard-with-various-fruit-trees.mp4',
      'title': 'The Fruit of the Spirit',
      'verse': 'Galatians 5:22',
      'description': 'But the fruit of the Spirit is love, joy, peace, forbearance, kindness, goodness, faithfulness.',
      'story': 'Paul contrasted the acts of the sinful nature with the fruit that the Holy Spirit produces in believers\' lives. This fruit includes love, joy, peace, patience, kindness, goodness, faithfulness, gentleness, and self-control. These qualities are not manufactured by human effort but grow naturally as believers walk in step with the Spirit.',
      'theme': 'Character',
      'color': Colors.green,
      'icon': Icons.forest,
    },
    {
      'url': 'https://media.istockphoto.com/id/1266822972/video/golden-heavenly-clouds-background-loop.mp4',
      'title': 'The New Jerusalem',
      'verse': 'Revelation 21:4',
      'description': 'He will wipe every tear from their eyes. There will be no more death or mourning or crying or pain, for the old order of things has passed away.',
      'story': 'John received a vision of the new heaven and new earth, and the holy city, the New Jerusalem, coming down from heaven. God will dwell with His people, and there will be no more death, sorrow, crying, or pain. The city shines with the glory of God, with streets of gold and gates of pearl, and the river of the water of life flows from God\'s throne.',
      'theme': 'Eternal Hope',
      'color': Colors.amber,
      'icon': Icons.location_city,
    },
  ];

  @override
  void initState() {
    super.initState();
    _reelsFuture = _apiService.fetchVerses();
  }

  @override
  void dispose() {
    _pageController.dispose();
    // Dispose all video controllers
    for (var controller in _videoControllers.values) {
      controller?.dispose();
    }
    super.dispose();
  }

  void _initializeVideo(int index, String? videoUrl) {
    if (_videoControllers.containsKey(index)) return;

    try {
      // Use Bible video URL
      final videoToUse = _bibleVideos[index % _bibleVideos.length]['url']!;

      final controller = VideoPlayerController.networkUrl(
        Uri.parse(videoToUse),
        videoPlayerOptions: VideoPlayerOptions(
          mixWithOthers: true,
        ),
      );

      controller.initialize().then((_) {
        if (mounted) {
          setState(() {
            _videoControllers[index] = controller;
            _isMuted[index] = false;
          });

          // Auto-play if this is the current page
          if (_currentPage == index) {
            controller.play();
            controller.setLooping(true);
          }
        }
      }).catchError((error) {
        print('Error initializing video: $error');
        // If video fails, remove the entry
        if (mounted) {
          setState(() {
            _videoControllers.remove(index);
          });
        }
      });
    } catch (e) {
      print('Error creating video controller: $e');
    }
  }

  void _onPageChanged(int index) {
    // Pause previous video
    if (_videoControllers.containsKey(_currentPage)) {
      _videoControllers[_currentPage]?.pause();
    }

    setState(() {
      _currentPage = index;
    });

    // Play new video
    if (_videoControllers.containsKey(index)) {
      _videoControllers[index]?.play();
      _videoControllers[index]?.setLooping(true);
    }
  }

  void _toggleMute(int index) {
    setState(() {
      _isMuted[index] = !(_isMuted[index] ?? false);
      _videoControllers[index]?.setVolume(_isMuted[index] == true ? 0 : 1);
    });
  }

  void _showFullStory(BuildContext context, Map<String, dynamic> bibleVideo) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: bibleVideo['color'].withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    bibleVideo['icon'],
                    color: bibleVideo['color'],
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bibleVideo['title'],
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        bibleVideo['verse'],
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.amber.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),
            const Text(
              'The Story',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  bibleVideo['story'],
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.6,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.menu_book, color: Colors.amber),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Key Verse',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.amber,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '"${bibleVideo['description']}"',
                          style: const TextStyle(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Bible Stories',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.amber.shade700,
                Colors.brown.shade600,
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Open your Bible and read along! 📖'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<VersePost>>(
        future: _reelsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Colors.amber),
                  const SizedBox(height: 20),
                  Text(
                    'Opening the Bible... 📖',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          } else if (snapshot.hasData) {
            final reels = snapshot.data!;

            return PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              itemCount: _bibleVideos.length * 2,
              onPageChanged: _onPageChanged,
              itemBuilder: (context, index) {
                final videoIndex = index % _bibleVideos.length;
                final bibleVideo = _bibleVideos[videoIndex];
                final reelIndex = index % reels.length;
                final reel = reels[reelIndex];

                // Initialize video
                _initializeVideo(index, bibleVideo['url']);

                final controller = _videoControllers[index];
                final isInitialized = controller?.value.isInitialized ?? false;
                final isMuted = _isMuted[index] ?? false;

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    // Video Background
                    if (isInitialized && controller != null)
                      GestureDetector(
                        onTap: () {
                          if (controller.value.isPlaying) {
                            controller.pause();
                          } else {
                            controller.play();
                          }
                        },
                        child: Stack(
                          children: [
                            // Video Player
                            SizedBox.expand(
                              child: FittedBox(
                                fit: BoxFit.cover,
                                child: SizedBox(
                                  width: controller.value.size.width,
                                  height: controller.value.size.height,
                                  child: VideoPlayer(controller),
                                ),
                              ),
                            ),

                            // Play/Pause Overlay
                            if (!controller.value.isPlaying)
                              Container(
                                color: Colors.black.withOpacity(0.4),
                                child: const Center(
                                  child: Icon(
                                    Icons.play_arrow,
                                    color: Colors.white,
                                    size: 80,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      )
                    else
                    // Fallback Image if video fails
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              bibleVideo['color'].withOpacity(0.7),
                              bibleVideo['color'].withOpacity(0.3),
                            ],
                          ),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                bibleVideo['icon'],
                                color: Colors.white,
                                size: 80,
                              ),
                              const SizedBox(height: 20),
                              Text(
                                bibleVideo['title'],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Gradient Overlay
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.8),
                          ],
                        ),
                      ),
                    ),

                    // Mute/Unmute Button
                    if (isInitialized && controller != null)
                      Positioned(
                        top: 40,
                        right: 16,
                        child: GestureDetector(
                          onTap: () => _toggleMute(index),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isMuted ? Icons.volume_off : Icons.volume_up,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ),

                    // Theme Badge
                    Positioned(
                      top: 40,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: bibleVideo['color'],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(bibleVideo['icon'], color: Colors.white, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              bibleVideo['theme'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Content
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Bible Story Title
                          Text(
                            bibleVideo['title'],
                            style: const TextStyle(
                              color: Colors.amber,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  blurRadius: 10,
                                  color: Colors.black45,
                                  offset: Offset(2, 2),
                                ),
                              ],
                            ),
                          ),

                          // Verse Reference
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              bibleVideo['verse'],
                              style: const TextStyle(
                                color: Colors.amber,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),

                          // Verse Text
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.amber.withOpacity(0.3)),
                            ),
                            child: Text(
                              '"${bibleVideo['description']}"',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontStyle: FontStyle.italic,
                                height: 1.5,
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Read Full Story Button
                          GestureDetector(
                            onTap: () => _showFullStory(context, bibleVideo),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.amber,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.menu_book, color: Colors.black, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    'Read Full Story',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // User Info
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundImage: NetworkImage(reel.avatarUrl),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      reel.userName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      'Sharing God\'s Word',
                                      style: TextStyle(
                                        color: Colors.grey[300],
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Action Buttons
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildReelActionButton(
                                icon: Icons.favorite,
                                label: _formatCount(1500 + index * 100),
                                color: Colors.red,
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Amen! 🙏 You loved "${bibleVideo['title']}"'),
                                      duration: const Duration(seconds: 2),
                                      backgroundColor: Colors.red.shade400,
                                    ),
                                  );
                                },
                              ),
                              _buildReelActionButton(
                                icon: Icons.chat_bubble_outline,
                                label: _formatCount(45 + index * 5),
                                color: Colors.blue,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => CommentsScreen(post: reel),
                                    ),
                                  );
                                },
                              ),
                              _buildReelActionButton(
                                icon: Icons.bookmark_border,
                                label: 'Save',
                                color: Colors.amber,
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('📖 "${bibleVideo['title']}" saved to your Bible study!'),
                                      duration: const Duration(seconds: 2),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                },
                              ),
                              _buildReelActionButton(
                                icon: Icons.share_outlined,
                                label: 'Share',
                                color: Colors.green,
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Share "${bibleVideo['title']}" to spread God\'s Word! 🙌'),
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // Bible Reading Progress
                          LinearProgressIndicator(
                            value: (index % _bibleVideos.length + 1) / _bibleVideos.length,
                            backgroundColor: Colors.white24,
                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          }
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.menu_book, size: 80, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'Open your Bible daily',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Explore God\'s Word through these stories',
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildReelActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }
}