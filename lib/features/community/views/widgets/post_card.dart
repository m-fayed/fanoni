import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sanaa_artl/core/themes/app_colors.dart';
import 'package:sanaa_artl/features/community/controllers/community_provider.dart';
import 'package:sanaa_artl/features/community/models/post.dart';
import 'package:sanaa_artl/features/community/views/widgets/comments_sheet.dart';
import 'package:sanaa_artl/features/community/views/image_gallery_viewer.dart';
import 'package:sanaa_artl/features/settings/controllers/theme_provider.dart';
import 'package:sanaa_artl/features/profile/views/profile_view.dart';

class PostCard extends StatefulWidget {
  final Post post;

  const PostCard({super.key, required this.post});

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  late bool _isFollowing;

  @override
  void initState() {
    super.initState();
    _isFollowing = false;
  }

  void _toggleFollow() {
    setState(() {
      _isFollowing = !_isFollowing;
    });
    // TODO: Add API call to follow/unfollow
  }

  void _navigateToProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfilePage(
          userId: widget.post.author.id,
          username: widget.post.author.name,
          avatarUrl: widget.post.author.profileImage,
          isFollowing: _isFollowing,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Card with Header and Content
        Container(
          margin: const EdgeInsets.only(bottom: 1),
          decoration: BoxDecoration(
            color: AppColors.getCardColor(isDark),
            border: Border(
              bottom: BorderSide(color: Colors.grey.withOpacity(0.1), width: 1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Row(
                  children: [
                    //! صورة المستخدم
                    GestureDetector(
                      onTap: () => _navigateToProfile(context),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                        ),
                        child: CircleAvatar(
                          backgroundColor: Theme.of(context).primaryColor,
                          backgroundImage: widget.post.author.profileImage.isNotEmpty
                              ? _getImageProvider(widget.post.author.profileImage)
                              : null,
                          child: widget.post.author.profileImage.isEmpty
                              ? const Icon(
                                  Icons.person,
                                  color: Colors.white,
                                  size: 18,
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    //! اسم المستخدم وتاريخ النشر
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _navigateToProfile(context),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.post.author.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: AppColors.getTextColor(isDark),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 1),
                            Text(
                              _formatDate(widget.post.timestamp),
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.getSubtextColor(isDark),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    //! زر المتابعة
                    GestureDetector(
                      onTap: _toggleFollow,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _isFollowing
                              ? Colors.green.withValues(alpha: 0.1)
                              : const Color(0xFFB48609).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: _isFollowing
                                ? Colors.green.withValues(alpha: 0.3)
                                : Colors.blue.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: _isFollowing
                            ? const Icon(
                                Icons.check,
                                size: 14,
                                color: Colors.green,
                              )
                            : const Text(
                                "متابعة",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF0A0A0A),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    //! زر القائمة
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey.withValues(alpha: 0.1),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.more_horiz, size: 18),
                        padding: EdgeInsets.zero,
                        color: AppColors.getSubtextColor(isDark),
                        onPressed: () => _showPostMenu(context, isDark),
                      ),
                    ),
                  ],
                ),
              ),
              // Content
              if (post.content.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                  child: Text(
                    post.content,
                    style: TextStyle(
                      color: AppColors.getTextColor(isDark),
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                ),
            ],
          ),
        ),
        // Full-bleed Image (outside card padding)
        if (post.imageUrl != null && post.imageUrl!.isNotEmpty)
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ImageGalleryViewer(
                    images: [post.imageUrl!],
                    initialIndex: 0,
                    heroTagPrefix: 'post-${post.id}',
                  ),
                ),
              );
            },
            child: AspectRatio(
              aspectRatio: 1 / 1.01,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'post-${post.id}-0',
                    child: Image(
                      image: _getImageProvider(post.imageUrl!),
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return _buildShimmerOverlay();
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey.shade300,
                          child: const Icon(Icons.broken_image, color: Colors.grey),
                        );
                      },
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.center,
                          colors: [
                            Colors.black.withValues(alpha: 0.08),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        // Card with Stats and Action Buttons (after image)
        Container(
          margin: const EdgeInsets.only(top: 1),
          decoration: BoxDecoration(
            color: AppColors.getCardColor(isDark),
            border: Border(
              bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.1), width: 1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stats
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    if (post.likesCount > 0)
                      Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF0dacbe),
                            ),
                            child: const Icon(
                              Icons.thumb_up,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatNumber(post.likesCount),
                            style: TextStyle(
                              color: AppColors.getSubtextColor(isDark),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    if (post.commentsCount > 0)
                      Row(
                        children: [
                          if (post.likesCount > 0)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                "•",
                                style: TextStyle(
                                  color: AppColors.getSubtextColor(isDark),
                                ),
                              ),
                            ),
                          Text(
                            "${_formatNumber(post.commentsCount)} تعليق",
                            style: TextStyle(
                              color: AppColors.getSubtextColor(isDark),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    const Spacer(),
                    Text(
                      " مشاهدة",
                      style: TextStyle(
                        color: AppColors.getSubtextColor(isDark),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              // Action Buttons
              Container(
                height: 40,
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.grey.withValues(alpha: 0.1), width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    _buildFacebookLikeButton(context, isDark),
                    _buildCommentButton(context, isDark),
                    _buildShareButton(context, isDark),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFacebookLikeButton(BuildContext context, bool isDark) {
    return Expanded(
      child: InkWell(
        onTap: () {
          context.read<CommunityProvider>().toggleLike(widget.post.id);
        },
        child: Container(
          height: 40,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.post.isLiked ? Icons.thumb_up : Icons.thumb_up_alt_outlined,
                size: 18,
                color: widget.post.isLiked
                    ? const Color(0xFFB48609)
                    : AppColors.getSubtextColor(isDark),
              ),
              const SizedBox(width: 6),
              Text(
                "إعجاب",
                style: TextStyle(
                  color: widget.post.isLiked
                      ? const Color(0xFFB48609)
                      : AppColors.getSubtextColor(isDark),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCommentButton(BuildContext context, bool isDark) {
    return Expanded(
      child: InkWell(
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => CommentsSheet(postId: widget.post.id),
          );
        },
        child: Container(
          height: 40,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.mode_comment_outlined,
                size: 18,
                color: AppColors.getSubtextColor(isDark),
              ),
              const SizedBox(width: 6),
              Text(
                "تعليق",
                style: TextStyle(
                  color: AppColors.getSubtextColor(isDark),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShareButton(BuildContext context, bool isDark) {
    return Expanded(
      child: InkWell(
        onTap: () async {
          final postLink = 'https://example.com/post/${widget.post.id}';
          await Clipboard.setData(ClipboardData(text: postLink));
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('تم نسخ رابط المنشور'),
              backgroundColor: Theme.of(context).primaryColor,
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        child: Container(
          height: 40,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.share_outlined,
                size: 18,
                color: AppColors.getSubtextColor(isDark),
              ),
              const SizedBox(width: 6),
              Text(
                "مشاركة",
                style: TextStyle(
                  color: AppColors.getSubtextColor(isDark),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPostMenu(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppColors.getCardColor(isDark),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),

              // Menu Items
              if (widget.post.author.id == 'current_user') ...[
                _buildMenuItem(
                  context,
                  icon: Icons.edit,
                  title: 'تعديل المنشور',
                  color: Colors.black,
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.delete,
                  title: 'حذف المنشور',
                  color: Colors.red,
                  onTap: () {
                    context.read<CommunityProvider>().deletePost(widget.post.id);
                    Navigator.pop(context);
                  },
                ),
              ],

              _buildMenuItem(
                context,
                icon: Icons.flag,
                title: 'الإبلاغ عن المنشور',
                color: Colors.orange,
                onTap: () => _showReportDialog(context),
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // todo الابلاغات
  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color, size: 24),
      title: Text(
        title,
        style: TextStyle(
          color: color,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }

  void _showReportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'اختر سبب الإبلاغ',
          style: TextStyle(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildReportOption(
              icon: Icons.block,
              title: 'محتوى غير لائق',
              color: Colors.red,
            ),
            _buildReportOption(
              icon: Icons.warning,
              title: 'سرقة حقوق ملكية',
              color: Colors.orange,
            ),
            _buildReportOption(
              icon: Icons.more_horiz,
              title: 'آخر',
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportOption({
    required IconData icon,
    required String title,
    required Color color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title),
      onTap: () {
        Navigator.pop(context as BuildContext);
        // يمكن إضافة منطق الإبلاغ هنا
      },
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays >= 7) {
      return '${(diff.inDays / 7).floor()} أسبوع';
    } else if (diff.inDays > 0) {
      return 'منذ ${diff.inDays} يوم';
    } else if (diff.inHours > 0) {
      return 'منذ ${diff.inHours} ساعة';
    } else if (diff.inMinutes > 0) {
      return 'منذ ${diff.inMinutes} دقيقة';
    } else {
      return 'الآن';
    }
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}م';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}ك';
    }
    return number.toString();
  }

  ImageProvider _getImageProvider(String imageUrl) {
    if (imageUrl.startsWith('assets/')) {
      return AssetImage(imageUrl);
    }
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return NetworkImage(imageUrl);
    }
    if (imageUrl.startsWith('/') ||
        imageUrl.startsWith('C:') ||
        imageUrl.startsWith('file://')) {
      final cleanPath = imageUrl.replaceFirst('file://', '');
      final file = File(cleanPath);
      if (file.existsSync()) {
        return FileImage(file);
      }
    }
    return AssetImage(imageUrl);
  }

  Widget _buildShimmerOverlay() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(color: Colors.grey.shade300),
    );
  }
}
