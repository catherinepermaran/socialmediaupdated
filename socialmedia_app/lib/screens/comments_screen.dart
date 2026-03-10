import 'package:flutter/material.dart';
import '../models/verse_model.dart';
import '../models/comment_model.dart';
import '../widgets/comment_tile.dart';
import '../providers/theme_provider.dart';
import 'package:provider/provider.dart';

class CommentsScreen extends StatefulWidget {
  final VersePost post;

  const CommentsScreen({
    super.key,
    required this.post,
  });

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocus = FocusNode();
  late TabController _tabController;

  List<Comment> _comments = [];
  List<Comment> _filteredComments = [];
  String _selectedFilter = 'Top';
  bool _isLoading = false;

  final List<String> _filters = ['Top', 'Recent', 'Most Liked'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadComments();
  }

  void _loadComments() {
    setState(() => _isLoading = true);

    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final mockComments = _generateMockComments();
      setState(() {
        _comments = mockComments;
        _filterComments(_selectedFilter);
        _isLoading = false;
      });
    });
  }

  List<Comment> _generateMockComments() {
    return [
      Comment(
        id: '1',
        userName: 'Sarah Mitchell',
        userHandle: '@sarah_m',
        avatarUrl: 'https://i.pravatar.cc/150?img=1',
        content: 'This verse has been such a comfort to me during difficult times. Thank you for sharing! 🙏',
        timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
        likes: 24,
        replies: [
          Comment(
            id: '1-1',
            userName: 'David Thompson',
            userHandle: '@david_t',
            avatarUrl: 'https://i.pravatar.cc/150?img=2',
            content: 'Same here! It\'s amazing how God\'s word speaks to us.',
            timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
            likes: 8,
            replies: [],
          ),
          Comment(
            id: '1-2',
            userName: 'Emily Roberts',
            userHandle: '@emily_r',
            avatarUrl: 'https://i.pravatar.cc/150?img=3',
            content: 'Amen! 🙌',
            timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
            likes: 3,
            replies: [],
          ),
        ],
      ),
      Comment(
        id: '2',
        userName: 'Michael Anderson',
        userHandle: '@mike_a',
        avatarUrl: 'https://i.pravatar.cc/150?img=4',
        content: 'One of my favorite verses! I meditate on this every morning.',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        likes: 15,
        replies: [],
      ),
      Comment(
        id: '3',
        userName: 'Jennifer Martinez',
        userHandle: '@jenn_m',
        avatarUrl: 'https://i.pravatar.cc/150?img=5',
        content: 'Beautifully shared! The way you presented this verse really touched my heart. ❤️',
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        likes: 32,
        replies: [
          Comment(
            id: '3-1',
            userName: 'Christopher Lee',
            userHandle: '@chris_l',
            avatarUrl: 'https://i.pravatar.cc/150?img=6',
            content: 'I agree! The visual really adds to the message.',
            timestamp: DateTime.now().subtract(const Duration(hours: 4)),
            likes: 7,
            replies: [],
          ),
        ],
      ),
      Comment(
        id: '4',
        userName: 'Amanda Garcia',
        userHandle: '@amanda_g',
        avatarUrl: 'https://i.pravatar.cc/150?img=7',
        content: 'Just what I needed to hear today. God\'s timing is perfect! ✨',
        timestamp: DateTime.now().subtract(const Duration(hours: 8)),
        likes: 41,
        replies: [],
      ),
      Comment(
        id: '5',
        userName: 'Robert Brown',
        userHandle: '@rob_b',
        avatarUrl: 'https://i.pravatar.cc/150?img=8',
        content: 'Can someone explain the historical context of this verse? I\'d love to understand it better.',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        likes: 12,
        replies: [
          Comment(
            id: '5-1',
            userName: 'Nicole Clark',
            userHandle: '@nicole_c',
            avatarUrl: 'https://i.pravatar.cc/150?img=9',
            content: 'Great question! This verse was written during...',
            timestamp: DateTime.now().subtract(const Duration(hours: 20)),
            likes: 19,
            replies: [],
          ),
          Comment(
            id: '5-2',
            userName: 'Andrew Lewis',
            userHandle: '@andrew_l',
            avatarUrl: 'https://i.pravatar.cc/150?img=10',
            content: 'I can recommend some study resources if you\'re interested!',
            timestamp: DateTime.now().subtract(const Duration(hours: 18)),
            likes: 6,
            replies: [],
          ),
        ],
      ),
    ];
  }

  void _filterComments(String filter) {
    setState(() {
      _selectedFilter = filter;

      switch (filter) {
        case 'Recent':
          _filteredComments = List.from(_comments)
            ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
          break;
        case 'Most Liked':
          _filteredComments = List.from(_comments)
            ..sort((a, b) => b.likes.compareTo(a.likes));
          break;
        case 'Top':
        default:
          _filteredComments = List.from(_comments)
            ..sort((a, b) {
              int aScore = a.likes + (DateTime.now().difference(a.timestamp).inHours < 24 ? 10 : 0);
              int bScore = b.likes + (DateTime.now().difference(b.timestamp).inHours < 24 ? 10 : 0);
              return bScore.compareTo(aScore);
            });
          break;
      }
    });
  }

  void _addComment() {
    if (_commentController.text.trim().isEmpty) return;

    final newComment = Comment(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userName: 'catherine', // Updated to catherine
      userHandle: '@catherine', // Updated to catherine
      avatarUrl: 'https://i.pravatar.cc/150?img=7',
      content: _commentController.text.trim(),
      timestamp: DateTime.now(),
      likes: 0,
      replies: [],
    );

    setState(() {
      _comments.insert(0, newComment);
      _filterComments(_selectedFilter);
      _commentController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Comment added!'),
        duration: Duration(seconds: 1),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _likeComment(Comment comment) {
    setState(() {
      comment.isLiked = !comment.isLiked;
      if (comment.isLiked) {
        comment.likes += 1;
      } else {
        comment.likes -= 1;
      }
      _filterComments(_selectedFilter);
    });
  }

  void _replyToComment(Comment comment) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final replyController = TextEditingController();

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Reply to ${comment.userName}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: replyController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Write your reply...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[800]
                      : Colors.grey[200],
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      if (replyController.text.trim().isEmpty) {
                        Navigator.pop(context);
                        return;
                      }

                      final reply = Comment(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        userName: 'catherine', // Updated to catherine
                        userHandle: '@catherine', // Updated to catherine
                        avatarUrl: 'https://i.pravatar.cc/150?img=7',
                        content: replyController.text.trim(),
                        timestamp: DateTime.now(),
                        likes: 0,
                        replies: [],
                      );

                      setState(() {
                        comment.replies.add(reply);
                      });

                      Navigator.pop(context);

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Reply added!'),
                          duration: Duration(seconds: 1),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                    ),
                    child: const Text('Reply'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Comments'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.amber,
          labelColor: isDarkMode ? Colors.white : Colors.black,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'Comments'),
            Tab(text: 'About'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Comments Tab
          Column(
            children: [
              // Original Post Preview
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isDarkMode ? Colors.grey[800]! : Colors.grey[300]!,
                    ),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundImage: NetworkImage(widget.post.avatarUrl),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                widget.post.userName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                widget.post.userHandle,
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              widget.post.verseReference,
                              style: const TextStyle(
                                color: Colors.amber,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.post.verseContent,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Filter Chips
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      const Text('Sort by: '),
                      const SizedBox(width: 8),
                      ..._filters.map((filter) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(filter),
                          selected: _selectedFilter == filter,
                          onSelected: (selected) {
                            _filterComments(filter);
                          },
                          backgroundColor: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                          selectedColor: Colors.amber,
                          labelStyle: TextStyle(
                            color: _selectedFilter == filter
                                ? Colors.black
                                : isDarkMode
                                ? Colors.white
                                : Colors.black87,
                          ),
                        ),
                      )),
                    ],
                  ),
                ),
              ),

              // Comments List
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.amber))
                    : _filteredComments.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.comment,
                        size: 60,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No comments yet',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Be the first to comment!',
                        style: TextStyle(
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _filteredComments.length,
                  itemBuilder: (context, index) {
                    final comment = _filteredComments[index];
                    return CommentTile(
                      comment: comment,
                      onLike: () => _likeComment(comment),
                      onReply: () => _replyToComment(comment),
                      level: 0,
                    );
                  },
                ),
              ),

              // Comment Input
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.grey[900] : Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundImage: const NetworkImage('https://i.pravatar.cc/150?img=7'), // Catherine's avatar
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _commentController,
                        focusNode: _commentFocus,
                        decoration: InputDecoration(
                          hintText: 'Add a comment...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                        maxLines: null,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _addComment(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: Icon(
                        Icons.send,
                        color: _commentController.text.isNotEmpty
                            ? Colors.amber
                            : Colors.grey,
                      ),
                      onPressed: _addComment,
                    ),
                  ],
                ),
              ),
            ],
          ),

          // About Tab
          Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'About this Verse',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDarkMode ? Colors.grey[900] : Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.amber.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.menu_book,
                                color: Colors.amber,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.post.verseReference,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'King James Version',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 16),
                        const Text(
                          'Context:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _getVerseContext(widget.post.verseReference),
                          style: const TextStyle(height: 1.5),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Key Themes:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: _getVerseThemes(widget.post.verseReference).map((theme) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.amber.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.amber.withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                theme,
                                style: const TextStyle(
                                  color: Colors.amber,
                                  fontSize: 12,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Share feature coming soon!'),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                          icon: const Icon(Icons.share),
                          label: const Text('Share Verse'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            _tabController.animateTo(0);
                            _commentFocus.requestFocus();
                          },
                          icon: const Icon(Icons.comment),
                          label: const Text('Join Discussion'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getVerseContext(String reference) {
    final contexts = {
      'John 3:16': 'This verse is part of Jesus\' conversation with Nicodemus, a Pharisee and member of the Sanhedrin. It summarizes the gospel message of God\'s love and salvation through faith in Christ.',
      'Proverbs 3:5-6': 'Part of Solomon\'s wisdom literature, these verses emphasize trusting God completely rather than relying on human understanding. They promise divine guidance to those who acknowledge God.',
      'Psalm 23:1': 'The opening of David\'s most famous psalm, establishing the metaphor of God as a shepherd who provides for and protects His people.',
      'Romans 8:28': 'Paul writes to the Roman church about God\'s sovereignty, assuring believers that God works all circumstances for their good according to His purpose.',
      'Jeremiah 29:11': 'Written by Jeremiah to the exiles in Babylon, this verse expresses God\'s plans for Israel\'s future restoration and hope.',
      'Philippians 4:13': 'Paul writes from prison, expressing contentment and strength through Christ in all circumstances.',
    };
    return contexts[reference] ?? 'This verse is part of the biblical text and carries deep spiritual meaning for believers. Study it in context with surrounding verses for deeper understanding.';
  }

  List<String> _getVerseThemes(String reference) {
    final themes = {
      'John 3:16': ['Love', 'Salvation', 'Faith', 'Eternal Life'],
      'Proverbs 3:5-6': ['Trust', 'Guidance', 'Wisdom', 'Faith'],
      'Psalm 23:1': ['Provision', 'Shepherd', 'Trust', 'Peace'],
      'Romans 8:28': ['Sovereignty', 'Purpose', 'Hope', 'Goodness'],
      'Jeremiah 29:11': ['Hope', 'Future', 'Plans', 'Peace'],
      'Philippians 4:13': ['Strength', 'Empowerment', 'Faith', 'Perseverance'],
    };
    return themes[reference] ?? ['Faith', 'Hope', 'Love', 'Trust'];
  }

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocus.dispose();
    _tabController.dispose();
    super.dispose();
  }
}