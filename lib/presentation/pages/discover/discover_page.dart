import 'package:flutter/material.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({Key? key}) : super(key: key);

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  @override
  Widget build(BuildContext context) {
    // Define colors from the screenshot
    const Color accentColor = Color(0xFFF37553); // Orange accent
    const Color lightBgColor = Color(0xFFFAFAFA);
    const Color searchBgColor = Color(0xFFF0F0F0);
    const Color secondaryTextColor = Colors.grey;
    const Color primaryTextColor = Colors.black;

    // Get theme for text styles
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: lightBgColor,
      // --- New AppBar ---
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const CircleAvatar(
                  radius: 20,
                  backgroundImage: NetworkImage(
                    'https://picsum.photos/id/1027/200/200',
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.notifications_outlined,
                    color: primaryTextColor,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            // --- New Search Bar ---
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search',
                    hintStyle: textTheme.bodyLarge?.copyWith(
                      color: secondaryTextColor,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: secondaryTextColor,
                    ),
                    suffixIcon: const Icon(
                      Icons.tune_outlined,
                      color: secondaryTextColor,
                    ),
                    filled: true,
                    fillColor: searchBgColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),

            // --- New "Live" Section ---
            SliverToBoxAdapter(
              child: SizedBox(
                height: 180,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: 4,
                  itemBuilder: (context, index) {
                    final titles = [
                      'Robbinsoh',
                      'Nathan S',
                      'Budiarti',
                      'Alex',
                    ];
                    final images = [
                      'https://picsum.photos/seed/campfire/300/400',
                      'https://picsum.photos/seed/kitchen/300/400',
                      'https://picsum.photos/seed/coffee/300/400',
                      'https://picsum.photos/seed/nature/300/400',
                    ];
                    final tags = ['Live', 'Premier', 'Live', ''];

                    return _LiveStoryCard(
                      imageUrl: images[index],
                      name: titles[index],
                      tag: tags[index],
                    );
                  },
                ),
              ),
            ),

            // --- New "Trending" Header ---
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 24.0, 16.0, 16.0),
                child: Text(
                  'Trending',
                  style: textTheme.titleLarge?.copyWith(
                    color: primaryTextColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                ),
              ),
            ),
          ];
        },
        // --- New "Trending" Post Feed ---
        body: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: 5,
          itemBuilder: (context, index) {
            return const _TrendingPostCard();
          },
        ),
      ),
    );
  }
}

// --- New Widget for "Live" Stories ---
class _LiveStoryCard extends StatelessWidget {
  final String imageUrl;
  final String name;
  final String tag;

  const _LiveStoryCard({
    required this.imageUrl,
    required this.name,
    required this.tag,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background Image
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(imageUrl, fit: BoxFit.cover),
          ),
          // Gradient
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
              ),
            ),
          ),
          // Tag
          if (tag.isNotEmpty)
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: tag == 'Live' ? Colors.red : Colors.blue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  tag,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          // Name
          Positioned(
            bottom: 12,
            left: 12,
            right: 12,
            child: Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// --- New Widget for "Trending" Posts ---
class _TrendingPostCard extends StatelessWidget {
  const _TrendingPostCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 450,
      margin: const EdgeInsets.only(bottom: 16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Main Image
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.network(
              'https://picsum.photos/seed/${DateTime.now().millisecond}/400/600',
              fit: BoxFit.cover,
            ),
          ),
          // Bottom Gradient
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.6, 1.0],
                colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
              ),
            ),
          ),
          // Action Buttons
          Positioned(
            bottom: 20,
            right: 20,
            child: Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.favorite, color: Colors.red, size: 30),
                  onPressed: () {},
                ),
                const Text('12.3k', style: TextStyle(color: Colors.white)),
                const SizedBox(height: 12),
                IconButton(
                  icon: const Icon(
                    Icons.comment_outlined,
                    color: Colors.white,
                    size: 30,
                  ),
                  onPressed: () {},
                ),
                const Text('200', style: TextStyle(color: Colors.white)),
                const SizedBox(height: 12),
                IconButton(
                  icon: const Icon(
                    Icons.share_outlined,
                    color: Colors.white,
                    size: 30,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          // User Info
          Positioned(
            bottom: 20,
            left: 20,
            right: 100, // Make space for action buttons
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 20,
                  backgroundImage: NetworkImage(
                    'https://picsum.photos/id/1011/200/200',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Samantha Raol',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '@raolsmmt',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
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
    );
  }
}
