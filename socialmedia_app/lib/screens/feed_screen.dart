import 'package:flutter/material.dart';
import '../models/verse_model.dart';
import '../services/api_service.dart';
import '../widgets/post_card.dart';
import '../providers/theme_provider.dart';
import '../screens/comments_screen.dart';
import 'package:provider/provider.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final VerseApiService _apiService = VerseApiService();
  late Future<List<VersePost>> _postsFuture;
  final TextEditingController _searchController = TextEditingController();
  List<VersePost> _allPosts = [];
  List<VersePost> _filteredPosts = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  void _loadPosts() async {
    _postsFuture = _apiService.fetchVerses();
    final posts = await _apiService.fetchVerses();
    if (mounted) {
      setState(() {
        _allPosts = posts;
        _filteredPosts = posts;
      });
    }
  }

  void _filterPosts(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredPosts = _allPosts;
      } else {
        _filteredPosts = _allPosts.where((post) {
          return post.userName.toLowerCase().contains(query.toLowerCase()) ||
              post.verseReference.toLowerCase().contains(query.toLowerCase()) ||
              post.verseContent.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        _filteredPosts = _allPosts;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search verses, people...',
            hintStyle: TextStyle(
              color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
            ),
            border: InputBorder.none,
          ),
          style: const TextStyle(fontSize: 18),
          onChanged: _filterPosts,
        )
            : const Text("BibleShare"),
        actions: [
          // Search Toggle Button
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: _toggleSearch,
          ),
          // Theme Toggle Button
          IconButton(
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return RotationTransition(
                  turns: animation,
                  child: ScaleTransition(scale: animation, child: child),
                );
              },
              child: Icon(
                isDarkMode ? Icons.light_mode : Icons.dark_mode,
                key: ValueKey(isDarkMode),
                color: isDarkMode ? Colors.yellow : Colors.blueGrey,
              ),
            ),
            onPressed: () => themeProvider.toggleTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.add_box_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Create post feature coming soon!'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Notifications coming soon!'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            _loadPosts();
            await Future.delayed(const Duration(seconds: 1));
          },
          child: CustomScrollView(
            slivers: [
              // Stories
              SliverToBoxAdapter(
                child: Container(
                  height: 110,
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: 10,
                    itemBuilder: (context, index) {
                      final names = [
                        'Your Story',
                        'Sarah',
                        'David',
                        'Michael',
                        'Emily',
                        'James',
                        'Jennifer',
                        'Robert',
                        'Amanda',
                        'Christopher'
                      ];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: InkWell(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Viewing ${names[index]}\'s story'),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: index == 0
                                        ? [Colors.blue, Colors.purple]
                                        : isDarkMode
                                        ? [Colors.pink, Colors.orange]
                                        : [Colors.blue, Colors.purple],
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: 32,
                                  backgroundImage: NetworkImage(
                                      'https://i.pravatar.cc/150?img=$index'),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                names[index],
                                style: TextStyle(
                                  color: Theme.of(context).textTheme.bodySmall?.color,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Posts
              FutureBuilder<List<VersePost>>(
                future: _postsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting && _allPosts.isEmpty) {
                    return const SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Colors.amber,
                        ),
                      ),
                    );
                  } else if (_filteredPosts.isNotEmpty) {
                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (context, index) {
                          return PostCard(
                            post: _filteredPosts[index],
                            onLike: () {
                              _showLikeAnimation(context, _filteredPosts[index]);
                            },
                            onComment: () {
                              // Navigate to comments screen
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CommentsScreen(
                                    post: _filteredPosts[index],
                                  ),
                                ),
                              );
                            },
                            onSave: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Saved ${_filteredPosts[index].verseReference} to bookmarks!',
                                  ),
                                  duration: const Duration(seconds: 1),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            },
                          );
                        },
                        childCount: _filteredPosts.length,
                      ),
                    );
                  } else if (_isSearching && _filteredPosts.isEmpty) {
                    return SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 80,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No results found',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Try searching with different keywords',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return const SliverToBoxAdapter(child: SizedBox.shrink());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLikeAnimation(BuildContext context, VersePost post) {
    // Show a heart animation using a dialog (simpler approach)
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (BuildContext dialogContext) {
        return Center(
          child: TweenAnimationBuilder(
            tween: Tween<double>(begin: 0, end: 1),
            duration: const Duration(milliseconds: 800),
            curve: Curves.elasticOut,
            builder: (context, double value, child) {
              return Opacity(
                opacity: 1 - value,
                child: Transform.scale(
                  scale: 1 + value * 2,
                  child: const Icon(
                    Icons.favorite,
                    color: Colors.red,
                    size: 100,
                  ),
                ),
              );
            },
            onEnd: () {
              Navigator.of(dialogContext).pop();
            },
          ),
        );
      },
    );

    // Show snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Liked ${post.verseReference} ❤️'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.red.withOpacity(0.8),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}