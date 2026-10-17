import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/storage_service.dart';
import '../controller/ummah_controller.dart';
import '../models/ummah_models.dart';

class UmmahPage extends StatefulWidget {
  final bool showAppBar;
  const UmmahPage({super.key, this.showAppBar = false});

  @override
  State<UmmahPage> createState() => _UmmahPageState();
}

class _UmmahPageState extends State<UmmahPage> {
  late final UmmahController _controller;

  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _controller = UmmahController();
    _currentUserId = StorageService().getUserId();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showPostOptions(UmmahPostModel topic) {
    final isOwner = _currentUserId != null && topic.author.id == _currentUserId;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4C2C7),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                if (isOwner)
                  ListTile(
                    leading: const Icon(Icons.delete_outline_rounded, color: Color(0xFFDC2626)),
                    title: Text(
                      'Delete Post',
                      style: GoogleFonts.inter(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFDC2626),
                      ),
                    ),
                    onTap: () async {
                      Navigator.of(context).pop();
                      final confirm = await _showConfirmDialog(
                        title: 'Delete Post',
                        message: 'Are you sure you want to delete this discussion post?',
                        confirmText: 'Delete',
                        isDestructive: true,
                      );
                      if (confirm == true) {
                        final ok = await _controller.deletePost(topic.id);
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(ok ? 'Post deleted successfully' : 'Failed to delete post'),
                              backgroundColor: ok ? const Color(0xFF047857) : const Color(0xFFDC2626),
                            ),
                          );
                        }
                      }
                    },
                  )
                else ...[
                  ListTile(
                    leading: const Icon(Icons.flag_outlined, color: Color(0xFFD97706)),
                    title: Text(
                      'Report Post / Inappropriate Content',
                      style: GoogleFonts.inter(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1E0A12),
                      ),
                    ),
                    subtitle: Text(
                      'Flag for moderator review under Islamic guidelines',
                      style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF7A6B71)),
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      _showReportDialog(topic.id, topic.author.id ?? '');
                    },
                  ),
                  if (topic.author.id != null && topic.author.id!.isNotEmpty)
                    ListTile(
                      leading: const Icon(Icons.block_rounded, color: Color(0xFFDC2626)),
                      title: Text(
                        'Block User (${topic.author.name})',
                        style: GoogleFonts.inter(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFDC2626),
                        ),
                      ),
                      subtitle: Text(
                        'You will not see posts or comments from this user',
                        style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF7A6B71)),
                      ),
                      onTap: () async {
                        Navigator.of(context).pop();
                        final confirm = await _showConfirmDialog(
                          title: 'Block User',
                          message: 'Are you sure you want to block ${topic.author.name}? Their posts will be hidden from your feed.',
                          confirmText: 'Block',
                          isDestructive: true,
                        );
                        if (confirm == true) {
                          final ok = await _controller.blockUser(topic.author.id!);
                          if (mounted) {
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(ok ? 'User has been blocked' : 'Failed to block user'),
                                backgroundColor: ok ? const Color(0xFF047857) : const Color(0xFFDC2626),
                              ),
                            );
                          }
                        }
                      },
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<bool?> _showConfirmDialog({
    required String title,
    required String message,
    required String confirmText,
    bool isDestructive = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700, color: const Color(0xFF1E0A12)),
        ),
        content: Text(
          message,
          style: GoogleFonts.inter(fontSize: 13.5, color: const Color(0xFF5A484E)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(color: const Color(0xFF7A6B71), fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isDestructive ? const Color(0xFFDC2626) : const Color(0xFF6E0D2A),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              confirmText,
              style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  void _showReportDialog(String postId, String reportedUserId, {String? commentId}) {
    String selectedReason = 'INAPPROPRIATE_CONTENT';
    final detailsController = TextEditingController();

    final reasons = [
      {'key': 'INAPPROPRIATE_CONTENT', 'label': 'Inappropriate or Unislamic content'},
      {'key': 'HARASSMENT', 'label': 'Disrespectful language or harassment'},
      {'key': 'SPAM', 'label': 'Spam, advertising, or self-promotion'},
      {'key': 'MISINFORMATION', 'label': 'Misleading religious information'},
      {'key': 'OTHER', 'label': 'Other safety concerns'},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setReportState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 16,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 38,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD4C2C7),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.shield_outlined, color: Color(0xFF6E0D2A), size: 22),
                        const SizedBox(width: 8),
                        Text(
                          'Report Community Content',
                          style: GoogleFonts.inter(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E0A12),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Help us maintain a respectful, halal and welcoming space for all brothers and sisters.',
                      style: GoogleFonts.inter(fontSize: 12.5, color: const Color(0xFF7A6B71)),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Reason for report',
                      style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF2C141C)),
                    ),
                    const SizedBox(height: 8),
                    ...reasons.map((r) {
                      final isSelected = selectedReason == r['key'];
                      return InkWell(
                        onTap: () {
                          setReportState(() {
                            selectedReason = r['key']!;
                          });
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFFDE8EF) : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected ? const Color(0xFF6E0D2A) : const Color(0xFFEBE3E6),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                                size: 18,
                                color: isSelected ? const Color(0xFF6E0D2A) : const Color(0xFFB5A4AA),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  r['label']!,
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                    color: isSelected ? const Color(0xFF6E0D2A) : const Color(0xFF3B2D32),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                    Text(
                      'Additional details (optional)',
                      style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF2C141C)),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: detailsController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Describe why this content violates community guidelines...',
                        hintStyle: GoogleFonts.inter(fontSize: 12.5, color: const Color(0xFF9E8D93)),
                        filled: true,
                        fillColor: const Color(0xFFF9F5F6),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE5D5DA)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE5D5DA)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF6E0D2A)),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6E0D2A),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () async {
                          Navigator.of(context).pop();
                          final ok = await _controller.reportPost(
                            postId: postId,
                            reportedUserId: reportedUserId,
                            reason: selectedReason,
                            description: detailsController.text.trim().isNotEmpty
                                ? detailsController.text.trim()
                                : null,
                            commentId: commentId,
                          );
                          if (mounted) {
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(ok
                                    ? 'Thank you. Your report has been submitted for moderation.'
                                    : 'Failed to submit report. Please try again.'),
                                backgroundColor: ok ? const Color(0xFF047857) : const Color(0xFFDC2626),
                              ),
                            );
                          }
                        },
                        child: Text(
                          'Submit Report',
                          style: GoogleFonts.inter(fontSize: 14.5, fontWeight: FontWeight.w600, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showCreatePostSheet() {
    final titleController = TextEditingController();
    final detailsController = TextEditingController();
    String selectedCategory = 'Halal Marriage';
    bool isAnonymous = false;

    final categories = [
      'Halal Marriage',
      'Deen & Practice',
      'Career & Life',
      'Reverts Support',
      'Wali & Family',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                    left: 24,
                    right: 24,
                    top: 14,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    // Handle bar
                    Center(
                      child: Container(
                        width: 44,
                        height: 4.5,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD4C2C7),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Start a Halal Discussion',
                          style: GoogleFonts.inter(
                            fontSize: 18.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF2C141C),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: Color(0xFF6E5E64)),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Category Selector Chips
                    Text(
                      'Select Category',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6E5E64),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: categories.map((cat) {
                        final isSel = selectedCategory == cat;
                        return InkWell(
                          onTap: () {
                            setSheetState(() {
                              selectedCategory = cat;
                            });
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSel ? const Color(0xFF5E0B25) : const Color(0xFFF3ECEF),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              cat,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                                color: isSel ? Colors.white : const Color(0xFF5A484E),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // Question / Title Field
                    TextField(
                      controller: titleController,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2C141C),
                      ),
                      decoration: InputDecoration(
                        hintText: 'Discussion Title or Question...',
                        hintStyle: GoogleFonts.inter(
                          fontSize: 15,
                          color: const Color(0xFF9E8B92),
                          fontWeight: FontWeight.w400,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8F4F5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Details / Context Field
                    TextField(
                      controller: detailsController,
                      maxLines: 4,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: const Color(0xFF2C141C),
                      ),
                      decoration: InputDecoration(
                        hintText: 'Share context, questions, or details with the community...',
                        hintStyle: GoogleFonts.inter(
                          fontSize: 13.5,
                          color: const Color(0xFF9E8B92),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8F4F5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Anonymous Toggle
                    Row(
                      children: [
                        Checkbox(
                          value: isAnonymous,
                          activeColor: const Color(0xFF6E0D2A),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          onChanged: (val) {
                            setSheetState(() {
                              isAnonymous = val ?? false;
                            });
                          },
                        ),
                        Text(
                          'Post Anonymously (Hide my name)',
                          style: GoogleFonts.inter(
                            fontSize: 13.5,
                            color: const Color(0xFF5A484E),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Post Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _controller.isPosting
                            ? null
                            : () async {
                                final title = titleController.text.trim();
                                final details = detailsController.text.trim();

                                if (title.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Please enter a discussion title or question.'),
                                      behavior: SnackBarBehavior.floating,
                                      backgroundColor: Color(0xFF6E0D2A),
                                    ),
                                  );
                                  return;
                                }

                                final success = await _controller.createPost(
                                  title: title,
                                  content: details.isNotEmpty
                                      ? details
                                      : 'What do you think about this topic?',
                                  category: selectedCategory,
                                  isAnonymous: isAnonymous,
                                );

                                if (mounted) {
                                  Navigator.of(context).pop();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        success
                                            ? 'Discussion "$title" published to Ummah!'
                                            : 'Failed to publish. Please try again.',
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                      backgroundColor: const Color(0xFF6E0D2A),
                                    ),
                                  );
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6E0D2A),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26),
                          ),
                        ),
                        child: _controller.isPosting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                'Publish Discussion',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFFCF7F7), // Soft warm blush canvas
          floatingActionButton: _controller.selectedTabIndex == 0
              ? FloatingActionButton.extended(
                  onPressed: _showCreatePostSheet,
                  backgroundColor: const Color(0xFF6E0D2A),
                  foregroundColor: Colors.white,
                  elevation: 4,
                  icon: const Icon(Icons.add_rounded, size: 22),
                  label: Text(
                    'New Post',
                    style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                )
              : null,
          appBar: widget.showAppBar
              ? AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF2C141C)),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                )
              : null,
          body: SafeArea(
            child: RefreshIndicator(
              color: const Color(0xFF6E0D2A),
              backgroundColor: Colors.white,
              onRefresh: () async {
                if (_controller.selectedTabIndex == 0) {
                  await _controller.fetchPosts(refresh: true);
                } else {
                  await _controller.fetchResources(refresh: true);
                }
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 8),

                    // 1. Logo Monogram
                    Image.asset(
                      'assets/logocolor.png',
                      width: 48,
                      height: 48,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Image.asset(
                        'assets/logononcolor.png',
                        width: 48,
                        height: 48,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 2. Title: Ummah
                    Text(
                      'Ummah',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF5E0B25),
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // 3. Subtitle: A Supportive Community
                    Text(
                      'A Supportive Community',
                      style: GoogleFonts.inter(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF6E5E64),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 4. Capsule Segmented Switcher: Discussions | Resources
                    Container(
                      height: 48,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3ECEF),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildSegmentButton(
                              title: 'Discussions',
                              isSelected: _controller.selectedTabIndex == 0,
                              onTap: () => _controller.setSelectedTabIndex(0),
                            ),
                          ),
                          Expanded(
                            child: _buildSegmentButton(
                              title: 'Resources',
                              isSelected: _controller.selectedTabIndex == 1,
                              onTap: () => _controller.setSelectedTabIndex(1),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 5. Quick Composer / Create Post Box
                    if (_controller.selectedTabIndex == 0) ...[
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _showCreatePostSheet,
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: const Color(0xFFF1E6EA)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.02),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFDE8EF),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.edit_note_rounded,
                                    color: Color(0xFF6E0D2A),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Ask a marriage or Deen question...',
                                    style: GoogleFonts.inter(
                                      fontSize: 13.5,
                                      color: const Color(0xFF887D82),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF6E0D2A),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    'Post',
                                    style: GoogleFonts.inter(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Horizontal Category Filter Chips
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          children: UmmahController.categories.map((cat) {
                            final isSel = _controller.selectedCategory == cat;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: InkWell(
                                onTap: () => _controller.setSelectedCategory(cat),
                                borderRadius: BorderRadius.circular(16),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: isSel ? const Color(0xFF5E0B25) : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isSel ? const Color(0xFF5E0B25) : const Color(0xFFEADBDF),
                                    ),
                                  ),
                                  child: Text(
                                    cat,
                                    style: GoogleFonts.inter(
                                      fontSize: 12.5,
                                      fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                                      color: isSel ? Colors.white : const Color(0xFF5A484E),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // 6. Content View based on active tab
                    if (_controller.selectedTabIndex == 0)
                      _buildDiscussionsList()
                    else
                      _buildResourcesList(),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSegmentButton({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFDF0F3) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 14.5,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? const Color(0xFF5E0B25) : const Color(0xFF7A6B71),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDiscussionsList() {
    if (_controller.isLoadingPosts && _controller.posts.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40.0),
        child: Column(
          children: [
            const CircularProgressIndicator(color: Color(0xFF6E0D2A), strokeWidth: 2.5),
            const SizedBox(height: 16),
            Text(
              'Loading Ummah discussions...',
              style: GoogleFonts.inter(fontSize: 13.5, color: const Color(0xFF7A6B71)),
            ),
          ],
        ),
      );
    }

    if (_controller.posts.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF1E6EA)),
        ),
        child: Column(
          children: [
            const Icon(Icons.forum_outlined, size: 48, color: Color(0xFFB5A4AA)),
            const SizedBox(height: 12),
            Text(
              'No discussions found in this category',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFF2C141C)),
            ),
            const SizedBox(height: 6),
            Text(
              'Be the first to start a conversation or ask a question.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF7A6B71)),
            ),
          ],
        ),
      );
    }

    return Column(
      children: List.generate(_controller.posts.length, (index) {
        final topic = _controller.posts[index];
        final isLast = index == _controller.posts.length - 1;

        return Column(
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _openDiscussionDetail(topic),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 4.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Circular Avatar / Icon
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFDE8EF),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          topic.icon,
                          color: const Color(0xFF6E0D2A),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Topic Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Author & Anonymous badge with More Options button
                            Row(
                              children: [
                                Text(
                                  topic.author.name,
                                  style: GoogleFonts.inter(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF7A6B71),
                                  ),
                                ),
                                if (topic.isAnonymous) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEBE3E6),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'Anonymous',
                                      style: GoogleFonts.inter(fontSize: 9.5, fontWeight: FontWeight.w600, color: const Color(0xFF6E5E64)),
                                    ),
                                  ),
                                ],
                                const Spacer(),
                                InkWell(
                                  onTap: () => _showPostOptions(topic),
                                  borderRadius: BorderRadius.circular(16),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4.0),
                                    child: Icon(
                                      Icons.more_horiz_rounded,
                                      size: 18,
                                      color: Color(0xFF9E8D93),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),

                            // Title
                            Text(
                              topic.title,
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1E0A12),
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 4),

                            // Subtitle / Question
                            Text(
                              topic.content,
                              style: GoogleFonts.inter(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF5A484E),
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Action / Engagement Icons (Heart & Comments)
                            Row(
                              children: [
                                // Heart Like Button
                                InkWell(
                                  onTap: () => _controller.toggleLike(topic.id),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 4.0),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          topic.isLiked
                                              ? Icons.favorite_rounded
                                              : Icons.favorite_border_rounded,
                                          size: 17,
                                          color: topic.isLiked
                                              ? const Color(0xFF6E0D2A)
                                              : const Color(0xFF7A6B71),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${topic.likesCount}',
                                          style: GoogleFonts.inter(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: topic.isLiked
                                                ? const Color(0xFF6E0D2A)
                                                : const Color(0xFF7A6B71),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 18),

                                // Comment Count
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.chat_bubble_outline_rounded,
                                      size: 16,
                                      color: Color(0xFF7A6B71),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${topic.commentsCount}',
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF7A6B71),
                                      ),
                                    ),
                                  ],
                                ),
                                if (topic.category.isNotEmpty) ...[
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFDE8EF),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      topic.category,
                                      style: GoogleFonts.inter(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF6E0D2A),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (!isLast)
              const Divider(
                color: Color(0xFFF1E6EA),
                thickness: 1.0,
                height: 14,
              ),
          ],
        );
      }),
    );
  }

  Widget _buildResourcesList() {
    if (_controller.isLoadingResources && _controller.resources.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40.0),
        child: Column(
          children: [
            const CircularProgressIndicator(color: Color(0xFF6E0D2A), strokeWidth: 2.5),
            const SizedBox(height: 16),
            Text(
              'Loading Islamic resources & guides...',
              style: GoogleFonts.inter(fontSize: 13.5, color: const Color(0xFF7A6B71)),
            ),
          ],
        ),
      );
    }

    return Column(
      children: _controller.resources.map((resource) {
        return InkWell(
          onTap: () => _openResourceDetail(resource),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFF1E6EA)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFDE8EF),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(resource.icon, color: const Color(0xFF6E0D2A), size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        resource.category.toUpperCase(),
                        style: GoogleFonts.inter(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF6E0D2A),
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        resource.title,
                        style: GoogleFonts.inter(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E0A12),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        resource.readTime,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF7A6B71),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF7A6B71), size: 14),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  void _openResourceDetail(UmmahResourceModel resource) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4C2C7),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDE8EF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          resource.category,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF6E0D2A),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Color(0xFF6E5E64)),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    children: [
                      Text(
                        resource.title,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E0A12),
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.access_time_rounded, size: 14, color: Color(0xFF7A6B71)),
                          const SizedBox(width: 4),
                          Text(
                            resource.readTime,
                            style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF7A6B71)),
                          ),
                          const SizedBox(width: 12),
                          const Icon(Icons.person_outline_rounded, size: 14, color: Color(0xFF7A6B71)),
                          const SizedBox(width: 4),
                          Text(
                            resource.author,
                            style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF7A6B71)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(color: Color(0xFFF1E6EA)),
                      const SizedBox(height: 12),
                      Text(
                        resource.content,
                        style: GoogleFonts.inter(
                          fontSize: 14.5,
                          height: 1.6,
                          color: const Color(0xFF3B2D32),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _openDiscussionDetail(UmmahPostModel topic) {
    _controller.fetchComments(topic.id);
    final commentController = TextEditingController();
    bool isAnonymousComment = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDetailState) {
            return AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return DraggableScrollableSheet(
                  initialChildSize: 0.85,
                  minChildSize: 0.5,
                  maxChildSize: 0.95,
                  expand: false,
                  builder: (context, scrollController) {
                    return Column(
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 12, bottom: 8),
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFFD4C2C7),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFDE8EF),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      topic.category,
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF6E0D2A),
                                      ),
                                    ),
                                  ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.more_horiz_rounded, color: Color(0xFF6E5E64)),
                                      onPressed: () => _showPostOptions(topic),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.close_rounded, color: Color(0xFF6E5E64)),
                                      onPressed: () => Navigator.of(context).pop(),
                                    ),
                                  ],
                                ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                topic.title,
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1E0A12),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                topic.content,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: const Color(0xFF5A484E),
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Divider(color: Color(0xFFF1E6EA)),
                            ],
                          ),
                        ),
                        Expanded(
                          child: _controller.isLoadingComments
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF6E0D2A),
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : _controller.currentComments.isEmpty
                                  ? Center(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 32.0),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Icon(
                                              Icons.chat_bubble_outline_rounded,
                                              size: 36,
                                              color: Color(0xFFB5A4AA),
                                            ),
                                            const SizedBox(height: 10),
                                            Text(
                                              'No comments yet.',
                                              style: GoogleFonts.inter(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: const Color(0xFF2C141C),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Be the first to share your respectful advice or thoughts!',
                                              textAlign: TextAlign.center,
                                              style: GoogleFonts.inter(
                                                fontSize: 12.5,
                                                color: const Color(0xFF7A6B71),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      controller: scrollController,
                                      padding: const EdgeInsets.symmetric(horizontal: 24),
                                      itemCount: _controller.currentComments.length,
                                      itemBuilder: (context, index) {
                                        final comment = _controller.currentComments[index];
                                        return _buildCommentItem(
                                          comment: comment,
                                          postId: topic.id,
                                        );
                                      },
                                    ),
                        ),
                        SafeArea(
                          child: Container(
                            padding: EdgeInsets.only(
                              bottom: MediaQuery.of(context).viewInsets.bottom + 8,
                              left: 16,
                              right: 16,
                              top: 8,
                            ),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              border: Border(top: BorderSide(color: Color(0xFFF1E6EA))),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    Checkbox(
                                      value: isAnonymousComment,
                                      activeColor: const Color(0xFF6E0D2A),
                                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      onChanged: (val) {
                                        setDetailState(() {
                                          isAnonymousComment = val ?? false;
                                        });
                                      },
                                    ),
                                    Text(
                                      'Comment anonymously',
                                      style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF5A484E)),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 14),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF4ECEF),
                                          borderRadius: BorderRadius.circular(22),
                                        ),
                                        child: TextField(
                                          controller: commentController,
                                          decoration: InputDecoration(
                                            hintText: 'Add a respectful comment...',
                                            hintStyle: GoogleFonts.inter(
                                              fontSize: 13.5,
                                              color: const Color(0xFF7A6B71),
                                            ),
                                            border: InputBorder.none,
                                            isDense: true,
                                            contentPadding: const EdgeInsets.symmetric(vertical: 10),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      icon: const Icon(Icons.send_rounded, color: Color(0xFF6E0D2A)),
                                      onPressed: () async {
                                        final text = commentController.text.trim();
                                        if (text.isEmpty) return;

                                        final ok = await _controller.addComment(
                                          postId: topic.id,
                                          content: text,
                                          isAnonymous: isAnonymousComment,
                                        );

                                        if (ok) {
                                          commentController.clear();
                                          setDetailState(() {});
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildCommentItem({
    required UmmahCommentModel comment,
    required String postId,
  }) {
    final isOwner = _currentUserId != null && comment.author.id == _currentUserId;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    comment.author.name,
                    style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w700, color: const Color(0xFF1E0A12)),
                  ),
                  if (comment.isAnonymous) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEBE3E6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Anon',
                        style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w600, color: const Color(0xFF6E5E64)),
                      ),
                    ),
                  ],
                ],
              ),
              Row(
                children: [
                  Text(
                    comment.timeAgo,
                    style: GoogleFonts.inter(fontSize: 11.5, color: const Color(0xFF7A6B71)),
                  ),
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: () => _showCommentOptions(comment, postId),
                    borderRadius: BorderRadius.circular(12),
                    child: const Padding(
                      padding: EdgeInsets.all(4.0),
                      child: Icon(
                        Icons.more_horiz_rounded,
                        size: 16,
                        color: Color(0xFF9E8D93),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            comment.content,
            style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF4A3E42)),
          ),
        ],
      ),
    );
  }

  void _showCommentOptions(UmmahCommentModel comment, String postId) {
    final isOwner = _currentUserId != null && comment.author.id == _currentUserId;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4C2C7),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                if (isOwner)
                  ListTile(
                    leading: const Icon(Icons.delete_outline_rounded, color: Color(0xFFDC2626)),
                    title: Text(
                      'Delete Comment',
                      style: GoogleFonts.inter(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFDC2626),
                      ),
                    ),
                    onTap: () async {
                      Navigator.of(context).pop();
                      final confirm = await _showConfirmDialog(
                        title: 'Delete Comment',
                        message: 'Are you sure you want to delete your comment?',
                        confirmText: 'Delete',
                        isDestructive: true,
                      );
                      if (confirm == true) {
                        final ok = await _controller.deleteComment(postId, comment.id);
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(ok ? 'Comment deleted' : 'Failed to delete comment'),
                              backgroundColor: ok ? const Color(0xFF047857) : const Color(0xFFDC2626),
                            ),
                          );
                        }
                      }
                    },
                  )
                else ...[
                  ListTile(
                    leading: const Icon(Icons.flag_outlined, color: Color(0xFFD97706)),
                    title: Text(
                      'Report Comment',
                      style: GoogleFonts.inter(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1E0A12),
                      ),
                    ),
                    subtitle: Text(
                      'Flag inappropriate or offensive comment',
                      style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF7A6B71)),
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      _showReportDialog(postId, comment.author.id ?? '', commentId: comment.id);
                    },
                  ),
                  if (comment.author.id != null && comment.author.id!.isNotEmpty)
                    ListTile(
                      leading: const Icon(Icons.block_rounded, color: Color(0xFFDC2626)),
                      title: Text(
                        'Block User (${comment.author.name})',
                        style: GoogleFonts.inter(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFDC2626),
                        ),
                      ),
                      onTap: () async {
                        Navigator.of(context).pop();
                        final confirm = await _showConfirmDialog(
                          title: 'Block User',
                          message: 'Are you sure you want to block ${comment.author.name}?',
                          confirmText: 'Block',
                          isDestructive: true,
                        );
                        if (confirm == true) {
                          final ok = await _controller.blockUser(comment.author.id!);
                          if (mounted) {
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(ok ? 'User blocked' : 'Failed to block user'),
                                backgroundColor: ok ? const Color(0xFF047857) : const Color(0xFFDC2626),
                              ),
                            );
                          }
                        }
                      },
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
