import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ai_interview_assistant/providers/app_state.dart';
import 'package:ai_interview_assistant/pages/index_page.dart';
import 'package:ai_interview_assistant/pages/resume_list_page.dart';
import 'package:ai_interview_assistant/pages/resume_detail_page.dart';
import 'package:ai_interview_assistant/pages/interview_list_page.dart';
import 'package:ai_interview_assistant/pages/interview_page.dart';
import 'package:ai_interview_assistant/pages/interview_report_page.dart';
import 'package:ai_interview_assistant/pages/rag_chat_page.dart';
import 'package:ai_interview_assistant/pages/knowledge_base_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: MaterialApp(
        title: 'AI智能面试助手',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1890FF),
            primary: const Color(0xFF1890FF),
          ),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF5F5F5),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black87,
            elevation: 0.5,
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const IndexPage(),
          '/resume-list': (context) => const ResumeListPage(),
          '/resume-detail': (context) => const ResumeDetailPage(),
          '/interview-list': (context) => const InterviewListPage(),
          '/interview': (context) => const InterviewPage(),
          '/interview-report': (context) => const InterviewReportPage(),
          '/rag-chat': (context) => const RagChatPage(),
          '/knowledge-base': (context) => const KnowledgeBasePage(),
        },
      ),
    );
  }
}
