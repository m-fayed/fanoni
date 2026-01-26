import 'package:flutter/foundation.dart';
import 'package:sanaa_artl/features/community/data/community_repository.dart';
import 'package:sanaa_artl/features/community/data/community_repository_impl.dart';
import 'package:sanaa_artl/features/community/models/post.dart';
import 'package:sanaa_artl/database/database_helper.dart';

/// CommunityProvider - مزود بيانات المجتمع (Controller في MVC)
/// يدير المنشورات والتعليقات والإعجابات عبر المستودع
class CommunityProvider with ChangeNotifier {
  final CommunityRepository _repository;

  List<Post> _posts = [];
  bool _isLoading = false;
  String _searchQuery = '';
  // يفترض أن يأتي هذا من AuthProvider أو Session، لكن للتبسيط نبقيه كما كان مؤقتاً
  final String _currentUserId = 'current_user';

  CommunityProvider({CommunityRepository? repository})
    : _repository = repository ?? CommunityRepositoryImpl();

  List<Post> get posts {
    if (_searchQuery.isEmpty) return _posts;
    return _posts
        .where(
          (p) =>
              p.content.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              p.author.name.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();
  }

  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// تهيئة البيانات
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    await loadPosts();
    _isLoading = false;
    notifyListeners();
  }

  /// تحميل المنشورات
  Future<void> loadPosts() async {
    final result = await _repository.getPosts();

    result.fold(
      (failure) {
        // Handle error
      },
      (posts) async {
        // استعادة حالة الإعجابات المحفوظة من قاعدة البيانات
        final savedLikes = await DatabaseHelper.instance.getAllCommentLikes();
        
        for (var post in posts) {
          for (int i = 0; i < post.comments.length; i++) {
            final comment = post.comments[i];
            final savedLike = savedLikes.firstWhere(
              (like) =>
                  like['post_id'] == post.id && like['comment_id'] == comment.id,
              orElse: () => {},
            );

            if (savedLike.isNotEmpty) {
              // تحديث حالة الإعجاب والعدد من قاعدة البيانات
              final updatedComment = Comment(
                id: comment.id,
                author: comment.author,
                content: comment.content,
                timestamp: comment.timestamp,
                isLiked: savedLike['is_liked'] == 1,
                likesCount: savedLike['likes_count'] ?? 0,
              );
              post.comments[i] = updatedComment;
            }
          }
        }

        _posts = posts;
        notifyListeners();
      },
    );
  }

  /// تبديل الإعجاب
  Future<void> toggleLike(String postId) async {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;

    final result = await _repository.toggleLike(postId, _currentUserId);

    result.fold(
      (failure) {
        debugPrint('Error toggling like: ${failure.message}');
      },
      (isActive) {
        final post = _posts[index];
        _posts[index] = post.copyWith(
          isLiked: isActive,
          likesCount: isActive ? post.likesCount + 1 : post.likesCount - 1,
        );
        notifyListeners();
      },
    );
  }

  /// تبديل الإعجاب بالتعليق
  Future<void> toggleLikeComment(String postId, String commentId) async {
    final postIndex = _posts.indexWhere((p) => p.id == postId);
    if (postIndex == -1) return;

    final post = _posts[postIndex];
    final commentIndex = post.comments.indexWhere((c) => c.id == commentId);
    if (commentIndex == -1) return;

    final comment = post.comments[commentIndex];
    
    // تبديل حالة الإعجاب محلياً
    final updatedComment = Comment(
      id: comment.id,
      author: comment.author,
      content: comment.content,
      timestamp: comment.timestamp,
      isLiked: !comment.isLiked,
      likesCount: !comment.isLiked 
          ? comment.likesCount + 1 
          : comment.likesCount - 1,
    );

    final updatedComments = [...post.comments];
    updatedComments[commentIndex] = updatedComment;

    _posts[postIndex] = post.copyWith(comments: updatedComments);
    notifyListeners();
    
    // حفظ الحالة في قاعدة البيانات
    await DatabaseHelper.instance.saveCommentLike(
      postId,
      commentId,
      updatedComment.isLiked,
      updatedComment.likesCount,
    );
  }

  /// إضافة منشور جديد مع دعم **عدة صور**
  Future<void> addPost(String content, [List<String>? imageUrls]) async {
    // ملاحظة: هنا قمنا بتغيير imageUrl واحد إلى قائمة imageUrls
    final result = await _repository.addPost(
      content: content,
      imageUrls: imageUrls,
      authorId: _currentUserId,
    );

    result.fold(
      (failure) {
        debugPrint('Error adding post: ${failure.message}');
      },
      (newPost) {
        _posts.insert(0, newPost);
        notifyListeners();
      },
    );
  }

  /// حذف منشور
  Future<void> deletePost(String postId) async {
    final result = await _repository.deletePost(postId);

    result.fold(
      (failure) {
        debugPrint('Error deleting post: ${failure.message}');
      },
      (_) {
        _posts.removeWhere((p) => p.id == postId);
        notifyListeners();
      },
    );
  }

  /// إضافة تعليق
  Future<void> addComment(String postId, String content) async {
    final result = await _repository.addComment(
      postId: postId,
      content: content,
      authorId: _currentUserId,
    );

    result.fold(
      (failure) {
        debugPrint('Error adding comment: ${failure.message}');
      },
      (newComment) {
        final index = _posts.indexWhere((p) => p.id == postId);
        if (index != -1) {
          final post = _posts[index];
          final updatedComments = [...post.comments, newComment];

          _posts[index] = post.copyWith(
            comments: updatedComments,
            commentsCount: post.commentsCount + 1,
          );
          notifyListeners();
        }
      },
    );
  }

  /// إبلاغ عن تعليق
  Future<void> reportComment(String commentId) async {
    debugPrint('تم الإبلاغ عن التعليق: $commentId');
    // TODO: Add API call to report comment
    // يمكن إضافة رسالة تأكيد للمستخدم
  }

  // Helper for Date formatting
  String getTimeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.inDays > 7) {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } else if (difference.inDays > 0) {
      return 'منذ ${difference.inDays} يوم';
    } else if (difference.inHours > 0) {
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inMinutes > 0) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else {
      return 'الآن';
    }
  }

  Future<void> refresh() async {
    await loadPosts();
  }
}
