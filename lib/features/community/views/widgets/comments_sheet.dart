import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sanaa_artl/core/themes/app_colors.dart';
import 'package:sanaa_artl/features/community/controllers/community_provider.dart';
import 'package:sanaa_artl/features/settings/controllers/theme_provider.dart';
import 'package:sanaa_artl/features/profile/views/profile_view.dart';

class CommentsSheet extends StatefulWidget {
  final String postId;

  const CommentsSheet({super.key, required this.postId});

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submitComment() {
    if (_commentController.text.isEmpty) return;

    context.read<CommunityProvider>().addComment(
      widget.postId,
      _commentController.text,
    );
    _commentController.clear();
    FocusScope.of(context).unfocus(); // Close keyboard after submitting
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: AppColors.getCardColor(isDark),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Handle Bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text(
            'التعليقات',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppColors.getTextColor(isDark),
            ),
          ),
          const Divider(),

          // Comments List
          Expanded(
            child: Consumer<CommunityProvider>(
              builder: (context, provider, child) {
                // Determine the correct post
                final postIndex = provider.posts.indexWhere(
                  (p) => p.id == widget.postId,
                );
                if (postIndex == -1) return const SizedBox();
                final post = provider.posts[postIndex];

                if (post.comments.isEmpty) {
                  return Center(
                    child: Text(
                      'كن أول من يعلق!',
                      style: TextStyle(
                        color: AppColors.getSubtextColor(isDark),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: post.comments.length,
                  itemBuilder: (context, index) {
                    final comment = post.comments[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ProfilePage(
                                        userId: comment.author.id,
                                      ),
                                    ),
                                  );
                                },
                                child: CircleAvatar(
                                  radius: 18,
                                  backgroundColor: Theme.of(
                                    context,
                                  ).primaryColor.withOpacity(0.2),
                                  backgroundImage:
                                      comment.author.profileImage.isNotEmpty
                                      ? AssetImage(comment.author.profileImage)
                                      : null,
                                  child: comment.author.profileImage.isEmpty
                                      ? Icon(
                                          Icons.person,
                                          size: 18,
                                          color: Theme.of(context).primaryColor,
                                        )
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => ProfilePage(
                                                  userId: comment.author.id,
                                                ),
                                              ),
                                            );
                                          },
                                          child: Text(
                                            comment.author.name,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                              color: AppColors.getTextColor(
                                                isDark,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          provider.getTimeAgo(
                                            comment.timestamp,
                                          ),
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      comment.content,
                                      style: TextStyle(
                                        color: AppColors.getSubtextColor(
                                          isDark,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    // Row التفاعلات
                                    Row(
                                      children: [
                                        // زر الإعجاب
                                        InkWell(
                                          onTap: () {
                                            // TODO: Implement toggleLikeComment
                                          },
                                          child: Row(
                                            children: [
                                              _buildActionButton(
                                                context,
                                                icon: comment.isLiked
                                                    ? Icons.favorite
                                                    : Icons.favorite_border,
                                                label: '${comment.likesCount}',
                                                color: comment.isLiked
                                                    ? Colors.red
                                                    : null,
                                                onTap: () {
                                                  context.read<CommunityProvider>()
                                                      .toggleLikeComment(
                                                        widget.postId,
                                                        comment.id,
                                                      );
                                                },
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${comment.likesCount}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        //! زر الرد
                                        InkWell(
                                          onTap: () {
                                            // provider.replyToComment(comment.id);
                                          },
                                          child: Row(
                                            children: const [
                                              Icon(
                                                Icons.reply,
                                                size: 16,
                                                color: Colors.grey,
                                              ),
                                              SizedBox(width: 4),
                                              Text(
                                                'رد',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 16),

                                        //! زر الابلاغ
                                        // زر الإبلاغ
                                        InkWell(
                                          onTap: () {
                                            final screenContext = context;
                                            showDialog(
                                              context: context,
                                              builder: (dialogContext) => AlertDialog(
                                                title: const Text(
                                                  'اختر سبب الإبلاغ',
                                                  style: TextStyle(fontWeight: FontWeight.bold),
                                                  textAlign: TextAlign.center,
                                                ),
                                                content: Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    ListTile(
                                                      leading: const Icon(Icons.block, color: Colors.red),
                                                      title: const Text('محتوى غير لائق'),
                                                      onTap: () {
                                                        screenContext.read<CommunityProvider>().reportComment(comment.id);
                                                        Navigator.pop(dialogContext);
                                                        Future.delayed(const Duration(milliseconds: 100), () {
                                                          showDialog(
                                                            context: screenContext,
                                                            builder: (confirmContext) => AlertDialog(
                                                              title: const Text('تم الإبلاغ'),
                                                              content: const Text('شكراً لك على الإبلاغ عن هذا التعليق'),
                                                              actions: [
                                                                TextButton(
                                                                  onPressed: () => Navigator.pop(confirmContext),
                                                                  child: const Text('حسناً'),
                                                                ),
                                                              ],
                                                            ),
                                                          );
                                                        });
                                                      },
                                                    ),
                                                    ListTile(
                                                      leading: const Icon(Icons.warning, color: Colors.orange),
                                                      title: const Text('سرقة حقوق ملكية'),
                                                      onTap: () {
                                                        screenContext.read<CommunityProvider>().reportComment(comment.id);
                                                        Navigator.pop(dialogContext);
                                                        Future.delayed(const Duration(milliseconds: 100), () {
                                                          showDialog(
                                                            context: screenContext,
                                                            builder: (confirmContext) => AlertDialog(
                                                              title: const Text('تم الإبلاغ'),
                                                              content: const Text('شكراً لك على الإبلاغ عن هذا التعليق'),
                                                              actions: [
                                                                TextButton(
                                                                  onPressed: () => Navigator.pop(confirmContext),
                                                                  child: const Text('حسناً'),
                                                                ),
                                                              ],
                                                            ),
                                                          );
                                                        });
                                                      },
                                                    ),
                                                    ListTile(
                                                      leading: const Icon(Icons.more_horiz, color: Colors.grey),
                                                      title: const Text('آخر'),
                                                      onTap: () {
                                                        screenContext.read<CommunityProvider>().reportComment(comment.id);
                                                        Navigator.pop(dialogContext);
                                                        Future.delayed(const Duration(milliseconds: 100), () {
                                                          showDialog(
                                                            context: screenContext,
                                                            builder: (confirmContext) => AlertDialog(
                                                              title: const Text('تم الإبلاغ'),
                                                              content: const Text('شكراً لك على الإبلاغ عن هذا التعليق'),
                                                              actions: [
                                                                TextButton(
                                                                  onPressed: () => Navigator.pop(confirmContext),
                                                                  child: const Text('حسناً'),
                                                                ),
                                                              ],
                                                            ),
                                                          );
                                                        });
                                                      },
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                          child: Row(
                                            children: const [
                                              Icon(
                                                Icons.flag,
                                                size: 16,
                                                color: Colors.orange,
                                              ),
                                              SizedBox(width: 4),
                                              Text(
                                                'إبلاغ',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.orange,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Input Area
          Container(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 12,
              bottom: 12 + MediaQuery.of(context).viewInsets.bottom,
            ),
            decoration: BoxDecoration(
              color: AppColors.getCardColor(isDark),
              border: Border(
                top: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.getBackgroundColor(isDark),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: TextField(
                      controller: _commentController,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                      ),
                      decoration: InputDecoration(
                        hintText: 'أكتب تعليقاً...',
                        hintTextDirection: TextDirection.rtl,
                        hintStyle: TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _submitComment,
                  icon: Icon(Icons.send, color: Theme.of(context).primaryColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    Color? color,
    required VoidCallback onTap,
  }) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final contentColor = color ?? AppColors.getSubtextColor(isDark);

    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 16, color: contentColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: contentColor),
          ),
        ],
      ),
    );
  }
}
