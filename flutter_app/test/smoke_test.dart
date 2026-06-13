import 'package:flutter_test/flutter_test.dart';
import 'package:ai_interview_assistant/config/app_config.dart';
import 'package:ai_interview_assistant/utils/score_utils.dart';

void main() {
  test('app config and status labels are valid', () {
    expect(AppConfig.supportedFileTypes, contains('pdf'));
    expect(AppConfig.categoryNames['PROJECT'], '项目经历');
    expect(ScoreUtils.getStatusText('PROCESSING'), '处理中');
    expect(ScoreUtils.getScoreLevel(90), '优秀');
  });
}
