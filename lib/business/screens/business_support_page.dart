import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ══════════════════════════════════════════════════════════════════════════════
//  business_support_page.dart
//  Travel Guide App — Business Side
// ══════════════════════════════════════════════════════════════════════════════

class _Faq {
  final String question;
  final String answer;
  bool expanded;
  _Faq(this.question, this.answer) : expanded = false;
}

class BusinessSupportPage extends StatefulWidget {
  const BusinessSupportPage({super.key});

  @override
  State<BusinessSupportPage> createState() => _BusinessSupportPageState();
}

class _BusinessSupportPageState extends State<BusinessSupportPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _subjectCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  String _selectedCategory = 'General';
  bool _sending = false;

  final List<String> _categories = [
    'General',
    'Bookings',
    'Payments',
    'Reviews',
    'Technical',
    'Account',
  ];

  final List<_Faq> _faqs = [
    _Faq(
      'How do I confirm or decline a booking?',
      'Go to Bookings > Pending, then tap the booking to view details. Use the Confirm or Decline buttons. If auto-confirm is enabled in Settings, bookings are approved automatically.',
    ),
    _Faq(
      'How are my business ratings calculated?',
      'Your overall rating is the weighted average of all verified reviews left by guests who completed a booking through the app. Ratings cannot be removed unless they violate our community guidelines.',
    ),
    _Faq(
      'How do I update my menu or room listings?',
      'Go to My Business > Listings and tap the item you want to edit. Changes go live within minutes after saving.',
    ),
    _Faq(
      'When do I get paid for online bookings?',
      'Payments are released 24 hours after the guest checks in or dines. Funds are transferred to your registered bank account within 3–5 business days.',
    ),
    _Faq(
      'Can I block specific time slots or dates?',
      'Yes — open your Calendar, tap any date or slot, and select "Block". Blocked slots are invisible to guests during booking.',
    ),
    _Faq(
      'How do I respond to a negative review?',
      'Open Reviews, find the review, and tap "Reply". Your response will be visible publicly. Keep replies professional and solution-focused.',
    ),
    _Faq(
      'How do I get the Verified badge?',
      'Submit your business registration documents via Settings > Business Profile > Verification. Approval typically takes 2–5 business days.',
    ),
  ];

  List<_Faq> get _filteredFaqs {
    final q = _searchCtrl.text.toLowerCase();
    if (q.isEmpty) return _faqs;
    return _faqs
        .where(
          (f) =>
              f.question.toLowerCase().contains(q) ||
              f.answer.toLowerCase().contains(q),
        )
        .toList();
  }

  // ── Design tokens ──────────────────────────────────────────────────────────
  static const _bg = Color(0xFF0F1117);
  static const _card = Color(0xFF1A1D27);
  static const _accent = Color(0xFFE8A020);
  static const _textPrimary = Color(0xFFF0F0F0);
  static const _textSecondary = Color(0xFF8A8FA8);
  static const _divider = Color(0xFF252836);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _searchCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildQuickActions(),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [_buildFaqTab(), _buildContactTab()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: _textPrimary,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Help & Support',
                  style: TextStyle(
                    color: _textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  'We\'re here to help',
                  style: TextStyle(color: _textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Quick action chips ────────────────────────────────────────────────────
  Widget _buildQuickActions() {
    final actions = [
      (Icons.chat_bubble_outline_rounded, 'Live Chat', const Color(0xFF4A9EFF)),
      (Icons.call_outlined, 'Call Us', const Color(0xFF06D6A0)),
      (Icons.email_outlined, 'Email', _accent),
      (Icons.article_outlined, 'Docs', const Color(0xFFBB86FC)),
    ];
    return SizedBox(
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: actions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (ctx, i) {
          final (icon, label, color) = actions[i];
          return GestureDetector(
            onTap: () => _showSnack('$label — coming soon'),
            child: Container(
              width: 90,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: color.withOpacity(0.25),
                  width: 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: color, size: 20),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Tab bar ────────────────────────────────────────────────────────────────
  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      height: 40,
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: _accent,
          borderRadius: BorderRadius.circular(10),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.white,
        unselectedLabelColor: _textSecondary,
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.all(4),
        tabs: const [
          Tab(text: 'FAQ'),
          Tab(text: 'Contact Us'),
        ],
      ),
    );
  }

  // ── FAQ Tab ────────────────────────────────────────────────────────────────
  Widget _buildFaqTab() {
    final filtered = _filteredFaqs;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      children: [
        // Search
        Container(
          height: 44,
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: _searchCtrl,
            style: const TextStyle(color: _textPrimary, fontSize: 14),
            decoration: const InputDecoration(
              hintText: 'Search FAQs…',
              hintStyle: TextStyle(color: _textSecondary, fontSize: 14),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: _textSecondary,
                size: 20,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Text(
                'No results for "${_searchCtrl.text}"',
                style: const TextStyle(color: _textSecondary),
              ),
            ),
          )
        else
          ...filtered.map((faq) => _buildFaqItem(faq)),
      ],
    );
  }

  Widget _buildFaqItem(_Faq faq) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: faq.expanded
              ? _accent.withOpacity(0.3)
              : Colors.transparent,
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => faq.expanded = !faq.expanded);
          },
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: _accent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.help_outline_rounded,
                        color: _accent,
                        size: 14,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        faq.question,
                        style: const TextStyle(
                          color: _textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: faq.expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: _textSecondary,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                if (faq.expanded) ...[
                  const SizedBox(height: 12),
                  const Divider(color: _divider, height: 1),
                  const SizedBox(height: 12),
                  Text(
                    faq.answer,
                    style: const TextStyle(
                      color: _textSecondary,
                      fontSize: 13,
                      height: 1.55,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Contact Tab ────────────────────────────────────────────────────────────
  Widget _buildContactTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Response time badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF06D6A0).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF06D6A0).withOpacity(0.25),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  color: Color(0xFF06D6A0),
                  size: 16,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Average response time: ',
                  style: TextStyle(color: _textSecondary, fontSize: 12.5),
                ),
                const Text(
                  'under 2 hours',
                  style: TextStyle(
                    color: Color(0xFF06D6A0),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Category
          const Text(
            'Category',
            style: TextStyle(
              color: _textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _categories.map((c) => _buildCategoryChip(c)).toList(),
          ),
          const SizedBox(height: 20),
          // Subject
          _buildLabel('Subject'),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _subjectCtrl,
            hint: 'Brief description of your issue',
          ),
          const SizedBox(height: 16),
          // Message
          _buildLabel('Message'),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _messageCtrl,
            hint: 'Describe your issue in detail…',
            maxLines: 5,
          ),
          const SizedBox(height: 20),
          // Attach
          GestureDetector(
            onTap: () => _showSnack('Attachment — coming soon'),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _divider),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.attach_file_rounded,
                    color: _textSecondary,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Attach a screenshot (optional)',
                    style: TextStyle(color: _textSecondary, fontSize: 13),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _accent.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Browse',
                      style: TextStyle(
                        color: _accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Send button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _sending ? null : _sendMessage,
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                disabledBackgroundColor: _accent.withOpacity(0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: _sending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.send_rounded, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Send Message',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label) {
    final selected = _selectedCategory == label;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedCategory = label);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? _accent : _card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? _accent : _divider, width: 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : _textSecondary,
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(
    text,
    style: const TextStyle(
      color: _textSecondary,
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.1,
    ),
  );

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(color: _textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: _textSecondary, fontSize: 13.5),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  // ── Actions ────────────────────────────────────────────────────────────────
  Future<void> _sendMessage() async {
    if (_subjectCtrl.text.isEmpty || _messageCtrl.text.isEmpty) {
      _showSnack('Please fill in all fields');
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() => _sending = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _sending = false);
    _subjectCtrl.clear();
    _messageCtrl.clear();
    _showSnack('Message sent! We\'ll reply shortly ✓');
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: _card,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
