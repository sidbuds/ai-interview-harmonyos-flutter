import 'package:flutter/material.dart';
import 'package:ai_interview_assistant/models/interview.dart';
import 'package:ai_interview_assistant/services/interview_service.dart';
import 'package:ai_interview_assistant/services/resume_service.dart';
import 'package:ai_interview_assistant/config/app_config.dart';
import 'package:ai_interview_assistant/widgets/loading_widget.dart';

class InterviewPage extends StatefulWidget {
  const InterviewPage({super.key});

  @override
  State<InterviewPage> createState() => _InterviewPageState();
}

class _InterviewPageState extends State<InterviewPage> {
  String _sessionId = '';
  int _resumeId = 0;
  String _resumeText = '';
  InterviewSession? _session;
  InterviewQuestion? _currentQuestion;
  final TextEditingController _answerController = TextEditingController();
  bool _isLoading = false;
  bool _isSubmitting = false;
  int _questionIndex = 0;
  bool _showUnfinishedDialog = false;
  InterviewSession? _unfinishedSession;
  bool _checkingUnfinished = false;
  bool _isCreating = false;
  int _questionCount = 8;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      _resumeId = args['resumeId'] ?? 0;
      _questionCount = args['questionCount'] ?? 8;
      _loadResumeText();
      _checkUnfinishedSession();
    } else if (args is String) {
      _sessionId = args;
      _loadSession();
    }
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _checkUnfinishedSession() async {
    if (_resumeId == 0) return;
    setState(() => _checkingUnfinished = true);
    try {
      final res = await InterviewService.findUnfinished(_resumeId);
      if (res.data.sessionId.isNotEmpty) {
        setState(() {
          _unfinishedSession = res.data;
          _showUnfinishedDialog = true;
          _checkingUnfinished = false;
        });
      } else {
        setState(() => _checkingUnfinished = false);
        await _createInterview();
      }
    } catch (e) {
      setState(() => _checkingUnfinished = false);
      await _createInterview();
    }
  }

  Future<void> _loadResumeText() async {
    if (_resumeId == 0) return;
    try {
      final res = await ResumeService.getDetail(_resumeId);
      if (res.data.resumeText.isNotEmpty) {
        setState(() => _resumeText = res.data.resumeText);
      }
    } catch (e) {
      print('加载简历内容失败: $e');
    }
  }

  void _handleContinueUnfinished() {
    if (_unfinishedSession == null) return;
    setState(() {
      _sessionId = _unfinishedSession!.sessionId;
      _showUnfinishedDialog = false;
      _unfinishedSession = null;
    });
    _loadSession();
  }

  void _handleStartNew() {
    setState(() {
      _showUnfinishedDialog = false;
      _unfinishedSession = null;
    });
    _createInterview();
  }

  Future<void> _createInterview() async {
    if (_resumeId == 0) return;
    setState(() => _isCreating = true);
    try {
      final res = await InterviewService.create(
        _resumeId,
        _questionCount,
        _resumeText,
      );
      setState(() {
        _sessionId = res.data.sessionId;
      });

      if (res.data.questions.isNotEmpty) {
        setState(() {
          _session = res.data;
          _questionIndex = res.data.currentQuestionIndex;
          _currentQuestion = res.data.questions[_questionIndex];
          _isCreating = false;
        });
      } else {
        await Future.delayed(const Duration(seconds: 2));
        await _loadSession();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('创建面试失败')),
      );
      setState(() => _isCreating = false);
    }
  }

  Future<void> _loadSession() async {
    if (_sessionId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('会话ID无效')),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      final res = await InterviewService.getSession(_sessionId);
      setState(() {
        _session = res.data;
        _questionIndex = res.data.currentQuestionIndex;
        if (res.data.questions.isNotEmpty) {
          _currentQuestion = res.data.questions[_questionIndex];
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('加载失败')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleSubmitAnswer() async {
    if (_answerController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入答案')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final res = await InterviewService.submitAnswer(
        _sessionId,
        _questionIndex,
        _answerController.text,
      );

      final responseData = res.data as Map<String, dynamic>;
      final hasNext = responseData['hasNext'] as bool?;

      if (hasNext == false ||
          _questionIndex >= (_session?.totalQuestions ?? 1) - 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('作答完成，报告生成中...')),
        );
        Navigator.pop(context);
      } else {
        setState(() {
          _questionIndex++;
          _answerController.clear();
          if (_session?.questions != null &&
              _questionIndex < _session!.questions.length) {
            _currentQuestion = _session!.questions[_questionIndex];
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('提交失败')),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  Future<void> _handleSaveAnswer() async {
    if (_answerController.text.trim().isEmpty) return;
    try {
      await InterviewService.saveAnswer(
        _sessionId,
        _questionIndex,
        _answerController.text,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('答案已暂存')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('暂存失败')),
      );
    }
  }

  Future<void> _handleCompleteInterview() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认交卷'),
        content: const Text('确定要提前交卷吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('确认交卷'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await InterviewService.complete(_sessionId);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('作答完成，报告生成中...')),
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('交卷失败')),
        );
      }
    }
  }

  int _getProgressPercent() {
    if (_session == null || _session!.totalQuestions == 0) return 0;
    return ((_questionIndex / _session!.totalQuestions) * 100).round();
  }

  String _getCategoryText(String category) {
    return AppConfig.categoryNames[category] ?? category;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('模拟面试'),
        actions: [
          TextButton(
            onPressed: _handleCompleteInterview,
            child: const Text(
              '交卷',
              style: TextStyle(color: Color(0xFF1890FF)),
            ),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_checkingUnfinished) {
      return const LoadingWidget(message: '检查未完成的面试...');
    }

    if (_showUnfinishedDialog && _unfinishedSession != null) {
      return _buildUnfinishedDialog();
    }

    if (_isCreating) {
      return const LoadingWidget(message: '正在生成面试题目...');
    }

    if (_isLoading) {
      return const LoadingWidget(message: '加载问题中...');
    }

    return _buildInterviewContent();
  }

  Widget _buildUnfinishedDialog() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Column(
                children: [
                  const Text(
                    '检测到未完成的模拟面试',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD97706),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '已完成 ${_unfinishedSession!.currentQuestionIndex} / ${_unfinishedSession!.totalQuestions} 题',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF92400E),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _handleContinueUnfinished,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD97706),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('继续完成'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _handleStartNew,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFD97706),
                      side: const BorderSide(color: Color(0xFFD97706)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('开始新的'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInterviewContent() {
    return Column(
      children: [
        // 进度条
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    '问题 ${_questionIndex + 1}/${_session?.totalQuestions ?? 0}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const Spacer(),
                  Text(
                    '${_getProgressPercent()}%',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF1890FF),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: _getProgressPercent() / 100,
                backgroundColor: Colors.grey[200],
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF1890FF),
                ),
              ),
            ],
          ),
        ),
        // 问题内容
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_currentQuestion?.category.isNotEmpty == true)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE6F7FF),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _getCategoryText(_currentQuestion!.category),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF1890FF),
                              ),
                            ),
                          ),
                        const SizedBox(height: 12),
                        Text(
                          _currentQuestion?.question ?? '暂无问题',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF333333),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '你的回答',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _answerController,
                          maxLines: 8,
                          decoration: InputDecoration(
                            hintText: '请输入你的回答...',
                            filled: true,
                            fillColor: Colors.grey[100],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // 底部按钮
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _handleSaveAnswer,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('暂存答案'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _handleSubmitAnswer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1890FF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(_isSubmitting ? '提交中...' : '提交并下一题'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
