import 'package:flutter/material.dart';
import 'package:ai_interview_assistant/models/api_result.dart';
import 'package:ai_interview_assistant/models/knowledge_base.dart';
import 'package:ai_interview_assistant/models/rag_chat.dart';
import 'package:ai_interview_assistant/models/resume.dart';
import 'package:ai_interview_assistant/services/file_picker_service.dart';
import 'package:ai_interview_assistant/services/interview_service.dart';
import 'package:ai_interview_assistant/services/kb_service.dart';
import 'package:ai_interview_assistant/services/rag_chat_service.dart';
import 'package:ai_interview_assistant/services/resume_service.dart';
import 'package:ai_interview_assistant/utils/score_utils.dart';
import 'package:ai_interview_assistant/utils/uri_utils.dart';
import 'package:ai_interview_assistant/widgets/loading_widget.dart';

class IndexPage extends StatefulWidget {
  const IndexPage({super.key});

  @override
  State<IndexPage> createState() => _IndexPageState();
}

class _IndexPageState extends State<IndexPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey _kbPillKey = GlobalKey();
  final TextEditingController _chatController = TextEditingController();

  List<Resume> _resumeList = [];
  List<InterviewItem> _interviewList = [];
  List<RagSession> _chatList = [];
  List<KbDoc> _kbList = [];
  List<int> _selectedKbIds = [];
  bool _isLoading = false;
  bool _showMore = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _chatController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait<ApiResult<dynamic>>([
        ResumeService.getList(),
        KbService.list(),
      ]);
      _resumeList = (results[0] as ApiResult<List<Resume>>).data;
      _kbList = (results[1] as ApiResult<List<KbDoc>>).data;
      await _loadInterviews();
      await _loadChatHistory();
    } catch (e) {
      debugPrint('初始加载失败: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadInterviews() async {
    final allInterviews = <InterviewItem>[];
    for (final resume in _resumeList) {
      try {
        final detailRes = await ResumeService.getDetail(resume.id);
        for (final interview in detailRes.data.interviews) {
          allInterviews.add(
            InterviewItem(
              id: interview.id,
              sessionId: interview.sessionId,
              totalQuestions: interview.totalQuestions,
              status: interview.status,
              evaluateStatus: interview.evaluateStatus,
              overallScore: interview.overallScore,
              createdAt: interview.createdAt,
              completedAt: interview.completedAt,
              resumeFilename: UriUtils.safeDecode(resume.filename),
            ),
          );
        }
      } catch (_) {
        // 单条简历的面试记录加载失败不影响首页。
      }
    }
    allInterviews.sort(
      (a, b) => DateTime.parse(b.createdAt).compareTo(DateTime.parse(a.createdAt)),
    );
    if (mounted) {
      setState(() => _interviewList = allInterviews.take(10).toList());
    }
  }

  Future<void> _loadChatHistory() async {
    try {
      final res = await RagChatService.list();
      if (mounted) setState(() => _chatList = res.data.take(10).toList());
    } catch (e) {
      debugPrint('加载对话历史失败: $e');
    }
  }

  Future<void> _loadResumes() async {
    try {
      final res = await ResumeService.getList();
      if (mounted) setState(() => _resumeList = res.data);
    } catch (e) {
      debugPrint('加载简历失败: $e');
    }
  }

  Future<void> _handleUploadResume() async {
    try {
      final filePath = await filePickerService.pickDocument();
      if (filePath == null) return;

      setState(() => _isLoading = true);
      await ResumeService.upload(filePath);
      _showSnack('上传成功，AI 分析中...');
      await _loadResumes();
    } catch (e) {
      _showSnack('上传失败');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleAddKnowledgeBase() async {
    try {
      final filePath = await filePickerService.pickDocument();
      if (filePath == null) return;

      setState(() => _isLoading = true);
      await KbService.upload(filePath);
      _showSnack('知识库上传成功，正在向量化处理');
      final res = await KbService.list();
      if (mounted) setState(() => _kbList = res.data);
    } catch (e) {
      _showSnack('知识库上传失败');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleDeleteInterview(String sessionId) async {
    try {
      await InterviewService.delete(sessionId);
      _showSnack('删除成功');
      await _loadInterviews();
    } catch (e) {
      _showSnack('删除失败');
    }
  }

  Future<void> _handleDeleteChat(int sessionId) async {
    try {
      await RagChatService.delete(sessionId);
      _showSnack('删除成功');
      await _loadChatHistory();
    } catch (e) {
      _showSnack('删除失败');
    }
  }

  Future<void> _handleDeleteResume(int resumeId) async {
    try {
      await ResumeService.delete(resumeId);
      _showSnack('删除成功');
      await _loadInitialData();
    } catch (e) {
      _showSnack('删除失败');
    }
  }

  void _handleSendChat() {
    final msg = _chatController.text.trim();
    if (msg.isEmpty) return;
    if (_selectedKbIds.isEmpty) {
      _showSnack('请先选择知识库');
      return;
    }
    _chatController.clear();
    Navigator.pushNamed(
      context,
      '/rag-chat',
      arguments: {
        'initialQuestion': msg,
        'selectedKbIds': _selectedKbIds,
      },
    );
  }

  void _toggleKbSelection(int kbId) {
    setState(() {
      if (_selectedKbIds.contains(kbId)) {
        _selectedKbIds.remove(kbId);
      } else {
        _selectedKbIds.add(kbId);
      }
    });
  }

  bool _isKbSelected(int kbId) => _selectedKbIds.contains(kbId);

  String _getSelectedKbText() {
    if (_selectedKbIds.isEmpty) return '未选择知识库';
    if (_selectedKbIds.length == 1) {
      for (final kb in _kbList) {
        if (int.tryParse(kb.id) == _selectedKbIds[0]) {
          final name = kb.name;
          return name.length > 6 ? '${name.substring(0, 6)}...' : name;
        }
      }
    }
    return '已选择 ${_selectedKbIds.length} 个知识库';
  }

  void _showKbMenu(BuildContext context) {
    final RenderBox? button =
        _kbPillKey.currentContext?.findRenderObject() as RenderBox?;
    if (button == null) return;
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(button.size.bottomRight(Offset.zero),
            ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );

    showMenu<int>(
      context: context,
      position: position,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      constraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      items: _kbList.isEmpty
          ? [
              const PopupMenuItem(
                enabled: false,
                height: 28,
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Text('无知识库', style: TextStyle(fontSize: 13)),
              ),
            ]
          : _kbList.map((kb) {
              final kbId = int.tryParse(kb.id) ?? 0;
              return PopupMenuItem<int>(
                value: kbId,
                height: 28,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        kb.name,
                        style: const TextStyle(fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_isKbSelected(kbId)) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.check,
                          color: Color(0xFF1890FF), size: 14),
                    ],
                  ],
                ),
              );
            }).toList(),
    ).then((kbId) {
      if (kbId != null) _toggleKbSelection(kbId);
    });
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: const Text('AI智能面试助手'),
      ),
      drawer: _buildSideBar(),
      body: _isLoading
          ? const LoadingWidget(message: '加载中...')
          : Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadInitialData,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 160, 16, 24),
                      children: [
                        _buildUploadSection(),
                      ],
                    ),
                  ),
                ),
                _buildChatInput(),
              ],
            ),
    );
  }

  Widget _buildUploadSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              '开始您的 AI 模拟面试',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              '上传 PDF 或 Word 简历，AI 将为您定制专属面试方案',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            InkWell(
              onTap: _handleUploadResume,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black26),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  children: [
                    Text('点击此处上传文件'),
                    SizedBox(height: 4),
                    Text(
                      '支持 PDF、DOC、DOCX、TXT，最大 10MB',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey[300]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          TextField(
            controller: _chatController,
            decoration: const InputDecoration(
              hintText: '向 AI 提问或上传简历...',
              border: InputBorder.none,
            ),
            onSubmitted: (_) => _handleSendChat(),
          ),
          const Divider(color: Color(0xFFE8E8E8)),
          Row(
            children: [
              GestureDetector(
                key: _kbPillKey,
                onTap: () => _showKbMenu(context),
                child: _Pill(
                  label: _getSelectedKbText(),
                  icon: Icons.arrow_drop_down,
                  color: _selectedKbIds.isEmpty
                      ? Colors.grey
                      : const Color(0xFF0A59F7),
                  bgColor: const Color(0xFFEBEDF0),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: _handleAddKnowledgeBase,
                child: const _Pill(label: '添加', icon: Icons.add),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => Navigator.pushNamed(context, '/knowledge-base'),
                child: const _Pill(label: '管理'),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.send, color: Color(0xFF1890FF)),
                onPressed: _handleSendChat,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSideBar() {
    return Drawer(
      backgroundColor: const Color(0xFFF9FAFB),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 72, 16, 12),
            child: Row(
              children: [
                const Text(
                  '历史',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => setState(() => _isEditing = !_isEditing),
                  child: Text(
                    _isEditing ? '退出编辑' : '编辑',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF0A59F7),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Color(0xFFE5E7EB), height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      '加载中...',
                      style: TextStyle(fontSize: 14, color: Color(0xFF9CA3AF)),
                    ),
                  )
                else if (_interviewList.isEmpty &&
                    _chatList.isEmpty &&
                    _resumeList.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      '暂无数据，请先上传简历',
                      style: TextStyle(fontSize: 14, color: Color(0xFF9CA3AF)),
                    ),
                  )
                else ...[
                  if (_interviewList.isNotEmpty) ...[
                    const _DrawerSectionTitle('面试记录'),
                    ..._interviewList.map(_buildInterviewItem),
                  ],
                  if (_chatList.isNotEmpty) ...[
                    const _DrawerSectionTitle('对话历史'),
                    ..._chatList.map(_buildChatItem),
                  ],
                  if (_resumeList.isNotEmpty) ...[
                    const _DrawerSectionTitle('简历'),
                    ..._resumeList
                        .take(_showMore ? _resumeList.length : 10)
                        .map(_buildResumeItem),
                    if (_resumeList.length > 10 && !_showMore)
                      GestureDetector(
                        onTap: () => setState(() => _showMore = true),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            '展示更多 ▼',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF0A59F7),
                            ),
                          ),
                        ),
                      ),
                  ],
                ],
              ],
            ),
          ),
          const Divider(color: Color(0xFFE5E7EB), height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/interview-list');
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFF0F7FF),
                        foregroundColor: const Color(0xFF0A59F7),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      child: const Text('面试记录'),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/resume-list');
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFF0F7FF),
                        foregroundColor: const Color(0xFF0A59F7),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      child: const Text('所有简历'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInterviewItem(InterviewItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: GestureDetector(
        onTap: () {
          if (_isEditing) return;
          Navigator.pop(context);
          if (item.status == 'EVALUATED' || item.status == 'COMPLETED') {
            Navigator.pushNamed(context, '/interview-report',
                arguments: item.sessionId);
          } else {
            _showSnack('报告生成中，请稍后查看');
          }
        },
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F7FF),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '面试 #${item.id}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1F2937),
                      ),
                      maxLines: 1,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ScoreUtils.getStatusText(item.status),
                      style: TextStyle(
                        fontSize: 11,
                        color: item.status == 'EVALUATED'
                            ? const Color(0xFF52C41A)
                            : const Color(0xFF1890FF),
                      ),
                    ),
                  ],
                ),
              ),
              if (_isEditing)
                GestureDetector(
                  onTap: () => _handleDeleteInterview(item.sessionId),
                  child: const Text(
                    '✕',
                    style: TextStyle(fontSize: 16, color: Color(0xFFFF4D4F)),
                  ),
                )
              else
                Text(
                  item.createdAt.length >= 10
                      ? item.createdAt.substring(5, 10)
                      : '',
                  style: const TextStyle(
                      fontSize: 11, color: Color(0xFF9CA3AF)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatItem(RagSession item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: GestureDetector(
        onTap: () {
          if (_isEditing) return;
          Navigator.pop(context);
          Navigator.pushNamed(
            context,
            '/rag-chat',
            arguments: {'sessionId': item.id},
          );
        },
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF9F0FF),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1F2937),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.messageCount}条消息',
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xFF6B7280)),
                    ),
                  ],
                ),
              ),
              if (_isEditing)
                GestureDetector(
                  onTap: () => _handleDeleteChat(item.id),
                  child: const Text(
                    '✕',
                    style: TextStyle(fontSize: 16, color: Color(0xFFFF4D4F)),
                  ),
                )
              else
                Text(
                  item.updatedAt.length >= 10
                      ? item.updatedAt.substring(5, 10)
                      : '',
                  style: const TextStyle(
                      fontSize: 11, color: Color(0xFF9CA3AF)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResumeItem(Resume item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: GestureDetector(
        onTap: () {
          if (_isEditing) return;
          Navigator.pop(context);
          Navigator.pushNamed(context, '/resume-detail', arguments: item.id);
        },
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF6FFED),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      UriUtils.safeDecode(item.filename),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1F2937),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.latestScore > 0
                          ? '评分: ${item.latestScore}'
                          : '待分析',
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xFF6B7280)),
                    ),
                  ],
                ),
              ),
              if (_isEditing)
                GestureDetector(
                  onTap: () => _handleDeleteResume(item.id),
                  child: const Text(
                    '✕',
                    style: TextStyle(fontSize: 16, color: Color(0xFFFF4D4F)),
                  ),
                )
              else
                Text(
                  item.uploadedAt.length >= 10
                      ? item.uploadedAt.substring(5, 10)
                      : '',
                  style: const TextStyle(
                      fontSize: 11, color: Color(0xFF9CA3AF)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color color;
  final Color bgColor;

  const _Pill({
    required this.label,
    this.icon,
    this.color = const Color(0xFF0A59F7),
    this.bgColor = const Color(0xFFE6EEFF),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 120),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: color),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerSectionTitle extends StatelessWidget {
  final String title;

  const _DrawerSectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title,
        style: const TextStyle(fontSize: 12, color: Color(0xFF999999)),
      ),
    );
  }
}
