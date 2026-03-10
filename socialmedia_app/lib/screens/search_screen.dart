import 'package:flutter/material.dart';
import '../models/verse_model.dart';
import '../services/api_service.dart';
import '../widgets/post_card.dart';

// UserTile widget
class UserTile extends StatelessWidget {
  final String userName;
  final String userHandle;
  final String avatarUrl;
  final VoidCallback? onTap;

  const UserTile({
    super.key,
    required this.userName,
    required this.userHandle,
    required this.avatarUrl,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      leading: CircleAvatar(
        backgroundImage: NetworkImage(avatarUrl),
      ),
      title: Text(
        userName,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: isDarkMode ? Colors.white : Colors.black,
        ),
      ),
      subtitle: Text(
        userHandle,
        style: TextStyle(
          color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
        ),
      ),
      trailing: OutlinedButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Following ${userName}'),
              duration: const Duration(seconds: 1),
            ),
          );
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: isDarkMode ? Colors.white : Colors.black,
          side: BorderSide(
            color: isDarkMode ? Colors.grey[600]! : Colors.grey[300]!,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: const Text('Follow'),
      ),
      onTap: onTap,
    );
  }
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final VerseApiService _apiService = VerseApiService();
  final TextEditingController _searchController = TextEditingController();
  List<VersePost> _allPosts = [];
  List<VersePost> _searchResults = [];
  bool _isLoading = true;
  String _selectedFilter = 'Top';

  final List<String> _filters = ['Top', 'Recent', 'People', 'Verses'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final posts = await _apiService.fetchVerses();
    setState(() {
      _allPosts = posts;
      _isLoading = false;
    });
  }

  void _performSearch(String query) {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
      });
      return;
    }

    setState(() {
      _searchResults = _allPosts.where((post) {
        final matchesQuery = post.userName.toLowerCase().contains(query.toLowerCase()) ||
            post.userHandle.toLowerCase().contains(query.toLowerCase()) ||
            post.verseReference.toLowerCase().contains(query.toLowerCase()) ||
            post.verseContent.toLowerCase().contains(query.toLowerCase());

        if (!matchesQuery) return false;

        // Apply filters
        switch (_selectedFilter) {
          case 'People':
            return post.userName.toLowerCase().contains(query.toLowerCase()) ||
                post.userHandle.toLowerCase().contains(query.toLowerCase());
          case 'Verses':
            return post.verseReference.toLowerCase().contains(query.toLowerCase()) ||
                post.verseContent.toLowerCase().contains(query.toLowerCase());
          case 'Recent':
            return true;
          default:
            return true;
        }
      }).toList();

      // Apply sorting
      if (_selectedFilter == 'Recent') {
        _searchResults.sort((a, b) => b.id.compareTo(a.id));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search BibleShare...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _performSearch('');
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: isDarkMode ? Colors.grey[800] : Colors.grey[200],
              ),
              onChanged: _performSearch,
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : Column(
        children: [
          // Filter Chips
          if (_searchController.text.isNotEmpty)
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                itemBuilder: (context, index) {
                  final filter = _filters[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FilterChip(
                      label: Text(filter),
                      selected: _selectedFilter == filter,
                      onSelected: (selected) {
                        setState(() {
                          _selectedFilter = filter;
                          _performSearch(_searchController.text);
                        });
                      },
                      backgroundColor: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                      selectedColor: isDarkMode ? Colors.amber[700] : Colors.amber,
                      labelStyle: TextStyle(
                        color: _selectedFilter == filter
                            ? Colors.black
                            : isDarkMode
                            ? Colors.white
                            : Colors.black87,
                      ),
                    ),
                  );
                },
              ),
            ),

          // Search Results
          Expanded(
            child: _searchController.text.isEmpty
                ? _buildEmptySearch()
                : _searchResults.isEmpty
                ? _buildNoResults()
                : ListView.builder(
              itemCount: _searchResults.length,
              itemBuilder: (context, index) {
                final result = _searchResults[index];

                // Show different UI based on filter
                if (_selectedFilter == 'People') {
                  return UserTile(
                    userName: result.userName,
                    userHandle: result.userHandle,
                    avatarUrl: result.avatarUrl,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Viewing ${result.userName}\'s profile'),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                  );
                } else {
                  return PostCard(
                    post: result,
                    onLike: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Liked ${result.verseReference}'),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                    onComment: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Comments coming soon!'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                    onSave: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Saved to bookmarks!'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySearch() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search,
            size: 100,
            color: isDarkMode ? Colors.grey[600] : Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Discover verses and people',
            style: TextStyle(
              fontSize: 18,
              color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Search for Bible verses, topics, or friends',
            style: TextStyle(
              fontSize: 14,
              color: isDarkMode ? Colors.grey[500] : Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 100,
            color: isDarkMode ? Colors.grey[600] : Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No results found',
            style: TextStyle(
              fontSize: 18,
              color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try different keywords or filters',
            style: TextStyle(
              fontSize: 14,
              color: isDarkMode ? Colors.grey[500] : Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}