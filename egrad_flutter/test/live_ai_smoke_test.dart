import 'package:egrad_flutter/app_controller.dart';
import 'package:flutter_test/flutter_test.dart';

const runLiveAiTest = bool.fromEnvironment('RUN_LIVE_AI_TEST');

void main() {
  test(
    'live eGov AI returns parsed CV skills and job matches',
    () async {
      final controller = AppController();
      controller.setUploadedCv(
        name: 'smoke-test-resume.txt',
        text:
            'Junior web developer skilled in JavaScript, React, SQL, '
            'communication, teamwork, and problem solving.',
      );

      await controller.reviewCvWithAi();

      expect(controller.jobAnalysis, isNotNull);
      expect(controller.activeSkills, isNotEmpty);
      expect(controller.jobAnalysis!.matches.length, controller.jobs.length);
      for (final job in controller.jobs) {
        expect(controller.matchScore(job), inInclusiveRange(0, 100));
      }
    },
    skip: runLiveAiTest
        ? false
        : 'Set RUN_LIVE_AI_TEST=true to consume one live AI request.',
  );

  test(
    'live eGov AI returns parsed Philippine contract findings',
    () async {
      final controller = AppController();

      await controller.reviewContractWithAi(controller.contractText);

      expect(controller.contractAnalysis, isNotNull);
      expect(controller.contractAnalysis!.summary, isNotEmpty);
      expect(controller.contractAnalysis!.clauses, isNotEmpty);
    },
    skip: runLiveAiTest
        ? false
        : 'Set RUN_LIVE_AI_TEST=true to consume one live AI request.',
  );
}
