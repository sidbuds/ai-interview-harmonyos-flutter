import 'package:flutter/material.dart';
import 'package:ai_interview_assistant/models/resume.dart';
import 'package:ai_interview_assistant/services/resume_service.dart';
import 'package:ai_interview_assistant/utils/date_utils.dart';
import 'package:ai_interview_assistant/utils/score_utils.dart';
import 'package:ai_interview_assistant/widgets/loading_widget.dart';
import 'package:ai_interview_assistant/widgets/empty_widget.dart';
import 'package:ai_interview_assistant/widgets/score_card.dart';
import 'package:ai_interview_assistant/utils/uri_utils.dart';

class ResumeDetailPage extends StatefulWidget {
  const ResumeDetailPage({super.key});

  @override
  State<ResumeDetailPage> createState() => _ResumeDetailPageState();
}

class _ResumeDetailPageState extends State<ResumeDetailPage>
    with SingleTickerProviderStateMixin {
  int _resumeId = 0;
  ResumeDetail? _detail;
  bool _isLoading = false;
  late TabController _tabController;
  int _questionCount = 5;
  List<InterviewItem> _interviewList = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is int && args > 0) {
      _resumeId = args;
      _loadDetail();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadDetail() async {
    setState(() => _isLoading = true);
    try {
      final res = await ResumeService.getDetail(_resumeId);
      setState(() {
        _detail = res.data;
        _interviewList = res.data.interviews;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('加载失败')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _handleStartInterview() {
    if (_detail == null || _detail!.resumeText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('简历内容为空，请等待分析完成')),
      );
      return;
    }
    Navigator.pushNamed(
      context,
      '/interview',
      arguments: {
        'resumeId': _resumeId,
        'questionCount': _questionCount,
      },
    );
  }

  Future<void> _handleReanalyze() async {
    try {
      await ResumeService.reanalyze(_resumeId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('重新分析中...')),
      );
      await _loadDetail();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('重新分析失败')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('简历详情'),
      ),
      body: _isLoading
          ? const LoadingWidget(message: '加载中...')
          : _detail == null
              ? EmptyWidget(
                  message: '加载失败',
                  onRetry: _loadDetail,
                )
              : Column(
                  children: [
                    _buildHeader(),
                    _buildTabBar(),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildAnalysisTab(),
                          _buildInterviewTab(),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  UriUtils.safeDecode(_detail!.filename),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: ScoreUtils.getStatusColor(_detail!.analyzeStatus)
                      .withOpacity(0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  ScoreUtils.getStatusText(_detail!.analyzeStatus),
                  style: TextStyle(
                    fontSize: 12,
                    color: ScoreUtils.getStatusColor(_detail!.analyzeStatus),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '上传时间: ${AppDateUtils.formatDate(_detail!.uploadedAt)}',
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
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
          Tab(text: '分析结果'),
          Tab(text: '面试记录'),
        ],
      ),
    );
  }

  Widget _buildAnalysisTab() {
    if (_detail!.analyses.isEmpty) {
      return const EmptyWidget(message: '暂无分析结果');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _detail!.analyses.length,
      itemBuilder: (context, index) {
        final analysis = _detail!.analyses[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      '综合评分',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${analysis.overallScore}',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: ScoreUtils.getScoreColor(analysis.overallScore),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      '分',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ScoreCard(label: '内容', score: analysis.contentScore),
                    ScoreCard(label: '结构', score: analysis.structureScore),
                    ScoreCard(label: '技能', score: analysis.skillMatchScore),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ScoreCard(label: '表达', score: analysis.expressionScore),
                    ScoreCard(label: '项目', score: analysis.projectScore),
                    const SizedBox(width: 80),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  '总结',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  analysis.summary,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                if (analysis.strengths.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    '优势',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...analysis.strengths.map(
                    (strength) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '•',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF52C41A),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              strength,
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
                const SizedBox(height: 8),
                Text(
                  '分析时间: ${AppDateUtils.formatDate(analysis.analyzedAt)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInterviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '面试配置',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '题目数量',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    children: [6, 8, 10, 12, 15].map((count) {
                      return ChoiceChip(
                        label: Text('$count'),
                        selected: _questionCount == count,
                        selectedColor: const Color(0xFF1890FF),
                        labelStyle: TextStyle(
                          color: _questionCount == count
                              ? Colors.white
                              : Colors.grey,
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _questionCount = count);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '简历预览（前500字）',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    constraints: const BoxConstraints(maxHeight: 120),
                    child: SingleChildScrollView(
                      child: Text(
                        _detail!.resumeText.isNotEmpty
                            ? _detail!.resumeText.substring(
                                0,
                                _detail!.resumeText.length > 500
                                    ? 500
                                    : _detail!.resumeText.length,
                              ) +
                                (_detail!.resumeText.length > 500 ? '...' : '')
                            : '暂无简历内容',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '题目分布：项目经历(20%) + MySQL(20%) + Redis(20%) + Java基础/集合/并发(30%) + Spring(10%)',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _handleStartInterview,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1890FF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('开始模拟面试'),
            ),
          ),
          if (_interviewList.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '历史面试',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._interviewList.map((item) => _buildInterviewItem(item)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInterviewItem(InterviewItem item) {
    return ListTile(
      title: Row(
        children: [
          Text(
            '面试 #${item.id}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: item.status == 'EVALUATED'
                  ? const Color(0xFF52C41A).withOpacity(0.1)
                  : const Color(0xFF1890FF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              item.status == 'EVALUATED' ? '已完成' : '进行中',
              style: TextStyle(
                fontSize: 12,
                color: item.status == 'EVALUATED'
                    ? const Color(0xFF52C41A)
                    : const Color(0xFF1890FF),
              ),
            ),
          ),
        ],
      ),
      subtitle: Row(
        children: [
          Text(
            '${item.totalQuestions}题',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(width: 12),
          Text(
            AppDateUtils.formatDate(item.createdAt),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          if (item.overallScore > 0) ...[
            const SizedBox(width: 12),
            Text(
              '评分: ${item.overallScore}',
              style: const TextStyle(fontSize: 12, color: Color(0xFF1890FF)),
            ),
          ],
        ],
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: () {
        if (item.status == 'EVALUATED' || item.status == 'COMPLETED') {
          Navigator.pushNamed(
            context,
            '/interview-report',
            arguments: item.sessionId,
          );
        } else if (item.status == 'IN_PROGRESS') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('报告生成中，请稍后查看')),
          );
        }
      },
    );
  }
}
