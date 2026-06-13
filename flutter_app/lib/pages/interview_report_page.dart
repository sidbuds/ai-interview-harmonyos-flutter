import 'package:flutter/material.dart';
import 'package:ai_interview_assistant/models/interview.dart';
import 'package:ai_interview_assistant/services/interview_service.dart';
import 'package:ai_interview_assistant/config/app_config.dart';
import 'package:ai_interview_assistant/utils/score_utils.dart';
import 'package:ai_interview_assistant/widgets/loading_widget.dart';
import 'package:ai_interview_assistant/widgets/empty_widget.dart';

class InterviewReportPage extends StatefulWidget {
  const InterviewReportPage({super.key});

  @override
  State<InterviewReportPage> createState() => _InterviewReportPageState();
}

class _InterviewReportPageState extends State<InterviewReportPage>
    with SingleTickerProviderStateMixin {
  String _sessionId = '';
  InterviewReport? _report;
  bool _isLoading = false;
  String _errorMessage = '';
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String && args.isNotEmpty) {
      _sessionId = args;
      _loadReport();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadReport() async {
    if (_sessionId.isEmpty) {
      setState(() => _errorMessage = '会话ID无效');
      return;
    }
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final res = await InterviewService.getDetail(_sessionId);
      final detail = res.data;
      if (detail.overallScore > 0) {
        setState(() {
          _report = _convertDetailToReport(detail);
        });
      }
    } catch (e) {
      setState(() => _errorMessage = '加载报告失败: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  InterviewReport _convertDetailToReport(InterviewDetail detail) {
    final questionDetails = <QuestionEvaluation>[];
    final refAnswers = <ReferenceAnswer>[];

    for (final a in detail.answers) {
      questionDetails.add(QuestionEvaluation(
        questionIndex: a.questionIndex,
        question: a.question,
        category: a.category,
        userAnswer: a.userAnswer,
        score: a.score,
        feedback: a.feedback,
      ));
      if (a.referenceAnswer.isNotEmpty) {
        refAnswers.add(ReferenceAnswer(
          questionIndex: a.questionIndex,
          question: a.question,
          referenceAnswer: a.referenceAnswer,
          keyPoints: a.keyPoints,
        ));
      }
    }

    return InterviewReport(
      sessionId: detail.sessionId,
      totalQuestions: detail.totalQuestions,
      overallScore: detail.overallScore,
      categoryScores: [],
      questionDetails: questionDetails,
      overallFeedback: detail.overallFeedback,
      strengths: detail.strengths,
      improvements: detail.improvements,
      referenceAnswers: refAnswers,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('面试报告'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingWidget(message: '加载报告中...');
    }

    if (_errorMessage.isNotEmpty) {
      return EmptyWidget(
        message: _errorMessage,
        onRetry: _loadReport,
      );
    }

    if (_report == null) {
      return EmptyWidget(
        message: '暂无报告数据',
        onRetry: _loadReport,
      );
    }

    return Column(
      children: [
        _buildTabBar(),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildOverviewTab(),
              _buildDetailsTab(),
              _buildReferenceTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: const Color(0xFF1890FF),
        unselectedLabelColor: Colors.grey,
        indicatorColor: const Color(0xFF1890FF),
        tabs: const [
          Tab(text: '总览'),
          Tab(text: '详情'),
          Tab(text: '参考答案'),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Text(
                    '综合评分',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_report!.overallScore}',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: ScoreUtils.getScoreColor(_report!.overallScore),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: ScoreUtils.getScoreColor(_report!.overallScore)
                          .withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      ScoreUtils.getScoreLevel(_report!.overallScore),
                      style: TextStyle(
                        fontSize: 14,
                        color: ScoreUtils.getScoreColor(_report!.overallScore),
                      ),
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
                    '总体评价',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _report!.overallFeedback,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          if (_report!.strengths.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '优势',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...(_report!.strengths.map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('•',
                                style: TextStyle(color: Color(0xFF52C41A))),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                s,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
                  ],
                ),
              ),
            ),
          ],
          if (_report!.improvements.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '待改进',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...(_report!.improvements.map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('•',
                                style: TextStyle(color: Color(0xFFFF4D4F))),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                s,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailsTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _report!.questionDetails.length,
      itemBuilder: (context, index) {
        final item = _report!.questionDetails[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '问题 ${item.questionIndex + 1}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1890FF).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        AppConfig.categoryNames[item.category] ?? item.category,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF1890FF),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${item.score}分',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: ScoreUtils.getScoreColor(item.score),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  item.question,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
                ),
                const SizedBox(height: 8),
                const Text(
                  '你的回答',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  item.userAnswer.isEmpty ? '未作答' : item.userAnswer,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                const Text(
                  '评价',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  item.feedback,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReferenceTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _report!.referenceAnswers.length,
      itemBuilder: (context, index) {
        final item = _report!.referenceAnswers[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '问题 ${item.questionIndex + 1}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.question,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
                ),
                const SizedBox(height: 8),
                const Text(
                  '参考答案',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  item.referenceAnswer,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                if (item.keyPoints.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const Text(
                    '关键点',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  ...item.keyPoints.map(
                    (kp) => Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('•',
                              style: TextStyle(color: Color(0xFF1890FF))),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              kp,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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
