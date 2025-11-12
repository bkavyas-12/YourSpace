import 'package:flutter/material.dart';

class Post {
  String id;
  String author;
  String title;
  String content;
  String category;
  int likes;
  List<String> comments;
  bool isDraft;

  Post({
    required this.id,
    required this.author,
    required this.title,
    required this.content,
    required this.category,
    this.likes = 0,
    this.comments = const [],
    this.isDraft = false,
  });
}

List<Post> _posts = [];

const List<String> _motivationalQuotes = [
  'Write what disturbs you, what you fear, what you have not identified, what you have not been able to name.',
  'Fill your paper with the breathings of your heart.',
  'Every word is a universe waiting to be discovered.',
  'The first draft is just you telling yourself the story.',
];

void main() {
  runApp(const YourSpaceApp());
}

class YourSpaceApp extends StatelessWidget {
  const YourSpaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YourSpace',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.pink,
        primaryColor: const Color(0xFFE91E63),
        scaffoldBackgroundColor: const Color(0xFFFFF0F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF5E1E9),
          titleTextStyle: TextStyle(
            color: Color(0xFF6A0572),
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
          elevation: 0,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFFF0F8FF),
          selectedItemColor: Color(0xFFE91E63),
          unselectedItemColor: Colors.grey,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
          shadowColor: Color(0x33E91E63),
        ),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        children: [
          HomeScreen(allPosts: _posts.where((p) => !p.isDraft).toList()),
          CreatePostScreen(
            onPostCreated: (newPost) {
              setState(() => _posts.add(newPost));
              _onItemTapped(0);
            },
            onDraftSaved: (newDraft) {
              setState(() => _posts.add(newDraft));
              _onItemTapped(2);
            },
          ),
          MySpaceScreen(
            userPosts: _posts.where((p) => p.author == 'Anya').toList(),
            onUpdate: () => setState(() {}),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.edit_outlined),
            activeIcon: Icon(Icons.edit),
            label: 'Write',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star_outline),
            activeIcon: Icon(Icons.star),
            label: 'My Space',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        elevation: 10,
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final List<Post> allPosts;
  const HomeScreen({required this.allPosts, super.key});

  @override
  Widget build(BuildContext context) {
    final int quoteIndex = DateTime.now().day % _motivationalQuotes.length;
    final String dailyQuote = _motivationalQuotes[quoteIndex];

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          title: const Text('YourSpace ✨', style: TextStyle(fontSize: 24)),
          centerTitle: true,
          floating: true,
          expandedHeight: 120,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).appBarTheme.backgroundColor!,
                    const Color(0xFFDCD0FF),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 60, left: 16, right: 16),
                  child: Text(
                    dailyQuote,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      color: Color(0xFF6A0572),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (allPosts.isEmpty)
          SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.dashboard_customize_outlined, size: 80, color: Colors.grey),
                  const SizedBox(height: 10),
                  const Text('The feed is empty! Be the first to post.'),
                ],
              ),
            ),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: PostCard(post: allPosts[index]),
              ),
              childCount: allPosts.length,
            ),
          ),
      ],
    );
  }
}

class PostCard extends StatefulWidget {
  final Post post;
  const PostCard({required this.post, super.key});
  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> with SingleTickerProviderStateMixin {
  late Post _post;
  late AnimationController _likeController;
  late Animation<double> _likeScaleAnimation;

  @override
  void initState() {
    super.initState();
    _post = widget.post;
    _likeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _likeScaleAnimation = Tween<double>(begin: 1.0, end: 1.5)
        .animate(CurvedAnimation(parent: _likeController, curve: Curves.elasticOut));
  }

  @override
  void dispose() {
    _likeController.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() {
      _post.likes++;
      _likeController.forward(from: 0);
    });
  }

  void _showCommentModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          top: 20,
          left: 20,
          right: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: CommentSection(post: _post),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String preview = _post.content.length > 150
        ? '${_post.content.substring(0, 150)}...'
        : _post.content;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Theme.of(context).primaryColor.withAlpha(51),
                  child: Text(_post.author[0].toUpperCase(),
                      style: TextStyle(color: Theme.of(context).primaryColor)),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_post.author, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(_post.category, style: const TextStyle(fontSize: 12)),
                  ],
                ),
                const Spacer(),
                Icon(
                  _post.category == 'Story'
                      ? Icons.book_outlined
                      : _post.category == 'Poem'
                          ? Icons.brush_outlined
                          : Icons.note_outlined,
                ),
              ],
            ),
            const Divider(),
            Text(_post.title,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF6A0572))),
            const SizedBox(height: 10),
            Text(preview),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: _toggleLike,
                  child: ScaleTransition(
                    scale: _likeScaleAnimation,
                    child: Row(
                      children: [
                        const Icon(Icons.favorite, color: Colors.redAccent),
                        const SizedBox(width: 5),
                        Text('${_post.likes}', style: const TextStyle(color: Colors.redAccent)),
                      ],
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _showCommentModal(context),
                  icon: const Icon(Icons.comment_outlined),
                  label: Text('${_post.comments.length} Comments'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CommentSection extends StatefulWidget {
  final Post post;
  const CommentSection({required this.post, super.key});
  @override
  State<CommentSection> createState() => _CommentSectionState();
}

class _CommentSectionState extends State<CommentSection> {
  final TextEditingController _commentController = TextEditingController();

  void _addComment() {
    if (_commentController.text.trim().isNotEmpty) {
      setState(() {
        widget.post.comments.add(_commentController.text.trim());
        _commentController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 400,
      child: Column(
        children: [
          Text('Comments on "${widget.post.title}"',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: widget.post.comments.length,
              itemBuilder: (context, index) => ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(widget.post.comments[index]),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _commentController,
                  decoration: const InputDecoration(hintText: 'Add a comment...'),
                ),
              ),
              IconButton(onPressed: _addComment, icon: const Icon(Icons.send)),
            ],
          ),
        ],
      ),
    );
  }
}

class CreatePostScreen extends StatefulWidget {
  final Function(Post) onPostCreated;
  final Function(Post) onDraftSaved;
  const CreatePostScreen({required this.onPostCreated, required this.onDraftSaved, super.key});
  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _content = '';
  String _category = 'Story';

  void _clearFields() {
    setState(() {
      _title = '';
      _content = '';
      _category = 'Story';
      _formKey.currentState?.reset();
    });
  }

  void _handlePost(bool isDraft) {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final newId = 'p${_posts.length + 1}';
      final newPost = Post(
        id: newId,
        author: 'Anya',
        title: _title.isEmpty ? 'Untitled Work' : _title,
        content: _content,
        category: _category,
        isDraft: isDraft,
      );
      if (isDraft) {
        widget.onDraftSaved(newPost);
      } else {
        widget.onPostCreated(newPost);
      }
      _clearFields();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Your Masterpiece ✍️')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: ['Story', 'Poem', 'Note']
                    .map((value) => DropdownMenuItem(value: value, child: Text(value)))
                    .toList(),
                onChanged: (val) => setState(() => _category = val!),
              ),
              const SizedBox(height: 15),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Title (Optional)'),
                onSaved: (v) => _title = v ?? '',
              ),
              const SizedBox(height: 15),
              TextFormField(
                maxLines: 10,
                decoration: const InputDecoration(hintText: 'Start writing...'),
                validator: (v) => v == null || v.length < 20 ? 'At least 20 characters' : null,
                onSaved: (v) => _content = v ?? '',
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _handlePost(true),
                      icon: const Icon(Icons.drafts_outlined),
                      label: const Text('Save Draft'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _handlePost(false),
                      icon: const Icon(Icons.send_outlined),
                      label: const Text('Post'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: _clearFields,
                icon: const Icon(Icons.clear_all),
                label: const Text('Clear All'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MySpaceScreen extends StatelessWidget {
  final List<Post> userPosts;
  final VoidCallback onUpdate;
  const MySpaceScreen({required this.userPosts, required this.onUpdate, super.key});

  @override
  Widget build(BuildContext context) {
    final drafts = userPosts.where((p) => p.isDraft).toList();
    final published = userPosts.where((p) => !p.isDraft).toList();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Your Space 💫'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Published (${published.length})'),
              Tab(text: 'Drafts (${drafts.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildPostList(context, published, false),
            _buildPostList(context, drafts, true),
          ],
        ),
      ),
    );
  }

  Widget _buildPostList(BuildContext context, List<Post> posts, bool isDraft) {
    if (posts.isEmpty) {
      return const Center(child: Text('No posts yet.'));
    }
    return ListView.builder(
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        return ListTile(
          title: Text(post.title),
          subtitle: Text(post.content.length > 50
              ? '${post.content.substring(0, 50)}...'
              : post.content),
          trailing: isDraft
              ? IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    _posts.removeWhere((p) => p.id == post.id);
                    onUpdate();
                  },
                )
              : Text('Likes: ${post.likes}'),
        );
      },
    );
  }
}
