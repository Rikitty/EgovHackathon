import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'app_controller.dart';
import 'auth_page.dart';
import 'models.dart';
import 'services/cv_pdf_service.dart';
import 'services/egov_api_service.dart';

const ink = Color(0xFF132049);
const muted = Color(0xFF7C88A6);
const blue = Color(0xFF1651D0);
const blueLight = Color(0xFFEAF0FE);
const green = Color(0xFF1FA35A);
const greenLight = Color(0xFFE8F8EF);
const amber = Color(0xFFB87700);
const amberLight = Color(0xFFFFF6E0);
const red = Color(0xFFE4363B);
const line = Color(0xFFE7ECF6);

void openPage(BuildContext context, Widget page) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
}

void toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.center),
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
}

class ControllerPage extends StatelessWidget {
  const ControllerPage({
    required this.controller,
    required this.builder,
    super.key,
  });

  final AppController controller;
  final Widget Function(BuildContext) builder;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => builder(context),
    );
  }
}

class LegacyEgovLoginPage extends StatefulWidget {
  const LegacyEgovLoginPage({required this.controller, super.key});

  final AppController controller;

  @override
  State<LegacyEgovLoginPage> createState() => _LegacyEgovLoginPageState();
}

class _LegacyEgovLoginPageState extends State<LegacyEgovLoginPage> {
  final oneTimeCode = TextEditingController();

  @override
  void dispose() {
    oneTimeCode.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    FocusScope.of(context).unfocus();
    final signIn = widget.controller.signInWithEgov(oneTimeCode.text);
    setState(() {});
    try {
      await signIn;
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => SuperHomePage(controller: widget.controller),
        ),
      );
    } catch (_) {
      // A safe error message is displayed by the controller.
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(26, 28, 26, 24),
          children: [
            const Center(child: EgovBrand()),
            const SizedBox(height: 38),
            const Text(
              'Sign in with eGovPH',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: ink,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Use the one-time code issued by your eGovPH account.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 38),
            TextField(
              controller: oneTimeCode,
              enabled: !widget.controller.ssoLoading,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) {
                if (!widget.controller.ssoLoading) _signIn();
              },
              decoration: const InputDecoration(
                labelText: 'One-time code',
                hintText: 'Paste your eGovPH code',
                prefixIcon: Icon(Icons.key_rounded),
              ),
            ),
            if (widget.controller.ssoError != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEEE),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFC5C7)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.error_outline_rounded, color: red),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.controller.ssoError!,
                        style: const TextStyle(
                          color: red,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 22),
            FilledButton(
              onPressed: widget.controller.ssoLoading ? null : _signIn,
              child: widget.controller.ssoLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Continue with eGovPH'),
            ),
            TextButton(
              onPressed: widget.controller.ssoLoading
                  ? null
                  : () => toast(
                      context,
                      'Generate the one-time code from the eGovPH test portal.',
                    ),
              child: const Text('Where do I get the code?'),
            ),
            const SizedBox(height: 70),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: blueLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline_rounded, color: blue, size: 19),
                    SizedBox(width: 8),
                    Text(
                      'Secure eGovPH verification',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Center(
              child: Text(
                'Your private credentials stay on the secure server.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 18),
            const Skyline(),
          ],
        ),
      ),
    );
  }
}

class SuperHomePage extends StatelessWidget {
  const SuperHomePage({required this.controller, super.key});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const EgovBrand(),
                  CircleAvatar(
                    radius: 23,
                    backgroundColor: blue,
                    child: Text(
                      controller.signedInInitials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
              child: Text.rich(
                TextSpan(
                  text: 'Mabuhay, ',
                  style: const TextStyle(
                    color: muted,
                    fontWeight: FontWeight.w600,
                  ),
                  children: [
                    TextSpan(
                      text: controller.signedInName,
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const InfoCard(
              margin: EdgeInsets.fromLTRB(22, 14, 22, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(Icons.dark_mode_rounded, color: ink, size: 20),
                  Text(
                    'Tue · Jul 21, 2026',
                    style: TextStyle(color: ink, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            const InfoCard(
              margin: EdgeInsets.fromLTRB(22, 14, 22, 0),
              child: Row(
                children: [
                  Icon(Icons.search, color: muted),
                  SizedBox(width: 10),
                  Text(
                    'Search services like ',
                    style: TextStyle(color: muted, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    'eGrad',
                    style: TextStyle(color: ink, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 22, 14, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _serviceIcon(Icons.apartment, 'NGAs'),
                  _serviceIcon(Icons.location_city, 'LGUs'),
                  _serviceIcon(Icons.flight, 'Travel'),
                  _serviceIcon(Icons.health_and_safety, 'Health'),
                  _serviceIcon(
                    Icons.school,
                    'eGrad',
                    badge: true,
                    onTap: () => openPage(
                      context,
                      EgradHomePage(controller: controller),
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () =>
                  openPage(context, EgradHomePage(controller: controller)),
              child: Container(
                margin: const EdgeInsets.fromLTRB(22, 18, 22, 0),
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0E3AA0), Color(0xFF3E77F0)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: softShadow,
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NEW MINI-APP',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'eGrad — Your Career\nPassport from School to Work',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        height: 1.25,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 14),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        child: Text(
                          'Open eGrad  →',
                          style: TextStyle(
                            color: Color(0xFF0E3AA0),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 26),
            const Row(
              children: [
                SizedBox(width: 22),
                Expanded(
                  child: MiniAppCard(
                    icon: Icons.work_outline,
                    label: 'eTrabaho',
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: MiniAppCard(
                    icon: Icons.auto_awesome_outlined,
                    label: 'eGov AI',
                    green: true,
                  ),
                ),
                SizedBox(width: 22),
              ],
            ),
            const SizedBox(height: 26),
          ],
        ),
      ),
      bottomNavigationBar: EgradBottomNav(
        controller: controller,
        active: NavItem.home,
      ),
    );
  }

  Widget _serviceIcon(
    IconData icon,
    String label, {
    bool badge = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: SizedBox(
        width: 64,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 29,
                  backgroundColor: blueLight,
                  child: Icon(icon, color: blue),
                ),
                if (badge)
                  const Positioned(
                    right: -4,
                    top: -5,
                    child: ChipLabel('NEW', color: red),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: ink,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EgradHomePage extends StatelessWidget {
  const EgradHomePage({required this.controller, super.key});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ControllerPage(
      controller: controller,
      builder: (context) {
        final uploaded = controller.cvUploaded;
        return Scaffold(
          body: SafeArea(
            child: ListView(
              children: [
                const EgradTopBar(
                  title: 'eGrad',
                  subtitle: 'Your Career Passport',
                ),
                Container(
                  margin: const EdgeInsets.fromLTRB(22, 14, 22, 0),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF122B6B), blue, Color(0xFF3E77F0)],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: softShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Hi ${controller.signedInName}, let's build\nyour career!",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const SizedBox(
                        width: 245,
                        child: Text(
                          'One passport for job matching, verified documents, fair contracts, and your growing work history.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12.5,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  margin: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: uploaded ? greenLight : amberLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        uploaded ? Icons.verified_outlined : Icons.upload_file,
                        color: uploaded ? green : amber,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              uploaded ? 'CV Verified' : 'Upload your CV',
                              style: const TextStyle(
                                color: ink,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              uploaded
                                  ? controller.fileName ?? 'CV on file'
                                  : 'Required to unlock Job Matching',
                              style: const TextStyle(
                                color: muted,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!uploaded)
                        FilledButton(
                          onPressed: () => openPage(
                            context,
                            CvUploadPage(controller: controller),
                          ),
                          child: const Text('Upload'),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 6),
                  child: GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1.2,
                    children: [
                      FeatureCard(
                        icon: Icons.work_outline,
                        title: 'Job Matching',
                        subtitle: 'AI-matched jobs from your CV, 1-tap apply',
                        locked: !uploaded,
                        onTap: () {
                          if (!uploaded) {
                            toast(
                              context,
                              'Upload your CV first to unlock Job Matching',
                            );
                            openPage(
                              context,
                              CvUploadPage(controller: controller),
                            );
                          } else {
                            openPage(
                              context,
                              JobMatchPage(controller: controller),
                            );
                          }
                        },
                      ),
                      FeatureCard(
                        icon: Icons.folder_outlined,
                        title: 'Doc Wallet',
                        subtitle:
                            'Start with your Barangay first-time jobseeker cert',
                        color: const Color(0xFFC97A1A),
                        background: const Color(0xFFFFF1E3),
                        onTap: () => openPage(
                          context,
                          DocWalletPage(controller: controller),
                        ),
                      ),
                      FeatureCard(
                        icon: Icons.gpp_good_outlined,
                        title: 'E-Credentials',
                        subtitle: 'AI flags unfair clauses before you sign',
                        color: green,
                        background: greenLight,
                        onTap: () => openPage(
                          context,
                          EContractPage(controller: controller),
                        ),
                      ),
                      FeatureCard(
                        icon: Icons.history,
                        title: 'Job History',
                        subtitle:
                            '${controller.history.length} roles on record',
                        color: const Color(0xFF7C4DDC),
                        background: const Color(0xFFF1E9FF),
                        onTap: () => openPage(
                          context,
                          JobHistoryPage(controller: controller),
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => openPage(
                    context,
                    CredibilityPage(controller: controller),
                  ),
                  child: InfoCard(
                    margin: const EdgeInsets.fromLTRB(22, 12, 22, 24),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: const Color(0xFFFBBB21),
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.white,
                            child: Text(
                              controller.credibilityAverage == 0
                                  ? '–'
                                  : controller.credibilityAverage
                                        .toStringAsFixed(1),
                              style: const TextStyle(
                                color: ink,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Credibility Profile',
                                style: TextStyle(
                                  color: ink,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                'Ratings & recommendations build over time',
                                style: TextStyle(color: muted, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: muted),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class CvUploadPage extends StatelessWidget {
  const CvUploadPage({required this.controller, super.key});

  final AppController controller;

  Future<void> _pickCv(BuildContext context) async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
        allowMultiple: false,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final file = result.files.single;
      final bytes = file.bytes;
      if (bytes == null) {
        throw const FormatException('The selected PDF could not be loaded.');
      }

      final text = const CvPdfService().extractText(
        fileName: file.name,
        bytes: bytes,
      );
      await controller.uploadCvPdf(
        name: file.name,
        bytes: bytes,
        extractedText: text,
      );
      if (context.mounted) {
        toast(context, 'PDF saved to Supabase and ready for review');
      }
    } on FormatException catch (error) {
      if (context.mounted) toast(context, error.message);
    } catch (error) {
      if (context.mounted) {
        toast(context, 'Unable to upload PDF: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ControllerPage(
      controller: controller,
      builder: (context) => Scaffold(
        body: SafeArea(
          child: ListView(
            children: [
              const EgradTopBar(
                title: 'Upload CV',
                subtitle: 'Prerequisite for Job Matching',
              ),
              InkWell(
                onTap: controller.cvStorageLoading
                    ? null
                    : () => _pickCv(context),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  margin: const EdgeInsets.all(22),
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFC6D5F5),
                      width: 2,
                    ),
                  ),
                  child: const Column(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: blueLight,
                        child: Icon(Icons.upload_file, color: blue),
                      ),
                      SizedBox(height: 14),
                      Text(
                        'Upload your CV / Résumé for review',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: ink,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'PDF only | Up to 5 MB',
                        style: TextStyle(color: muted, fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
              ),
              if (controller.cvStorageLoading)
                const Padding(
                  padding: EdgeInsets.fromLTRB(22, 0, 22, 14),
                  child: Column(
                    children: [
                      LinearProgressIndicator(),
                      SizedBox(height: 8),
                      Text(
                        'Saving PDF to Supabase...',
                        style: TextStyle(color: muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              if (controller.cvStorageError != null)
                ErrorNotice(controller.cvStorageError!),
              if (controller.cvUploaded)
                Container(
                  margin: const EdgeInsets.fromLTRB(22, 0, 22, 14),
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: greenLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.description_outlined, color: green),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          controller.fileName ?? 'CV',
                          style: const TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const Icon(Icons.check, color: green),
                    ],
                  ),
                ),
              const InfoCard(
                margin: EdgeInsets.fromLTRB(22, 4, 22, 18),
                child: Column(
                  children: [
                    CheckLine(
                      text:
                          "We'll extract your skills, education, and experience automatically.",
                    ),
                    CheckLine(
                      text:
                          'Your verified eGovPH documents will be cross-checked for accuracy.',
                    ),
                    CheckLine(
                      text:
                          'This unlocks AI matching against prototype job vacancies.',
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: FilledButton(
                  onPressed: controller.cvUploaded && !controller.aiJobLoading
                      ? () async {
                          try {
                            await controller.reviewCvWithAi();
                            if (context.mounted) {
                              toast(context, 'eGov AI review complete');
                            }
                          } catch (_) {
                            // The inline error notice provides the message.
                          }
                        }
                      : null,
                  child: controller.aiJobLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Review CV with eGov AI'),
                ),
              ),
              if (controller.aiJobError != null)
                ErrorNotice(controller.aiJobError!),
              if (controller.cvReviewResult != null)
                InfoCard(
                  margin: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CV Review Result',
                        style: TextStyle(
                          color: ink,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        controller.cvReviewResult!,
                        style: const TextStyle(
                          color: muted,
                          height: 1.55,
                          fontSize: 13,
                        ),
                      ),
                      if (controller.activeSkills.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Skills: ${controller.activeSkills.join(', ')}',
                          style: const TextStyle(
                            color: blue,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Back'),
                          ),
                          const SizedBox(width: 10),
                          FilledButton(
                            onPressed: () {
                              controller.saveCv();
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      JobMatchPage(controller: controller),
                                ),
                              );
                            },
                            child: const Text('Use this CV'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class JobMatchPage extends StatelessWidget {
  const JobMatchPage({required this.controller, super.key});

  final AppController controller;

  Future<void> _decision(BuildContext context, Job job) async {
    final hired = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              job.role,
              style: const TextStyle(
                color: ink,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Did the employer decide to hire you for this role?',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, height: 1.5),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Not this time'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Yes, hired!'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (hired == null || !context.mounted) return;
    controller.recordEmployerDecision(job, hired);
    toast(
      context,
      hired ? 'New role added to your Job History' : 'Keep applying!',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ControllerPage(
      controller: controller,
      builder: (context) => Scaffold(
        body: SafeArea(
          child: ListView(
            children: [
              const EgradTopBar(
                title: 'Job Matching',
                subtitle: 'AI-assisted matching from your CV',
              ),
              SectionSubtitle(
                controller.activeSkills.isEmpty
                    ? 'Sample vacancies only. Run eGov AI CV review to generate matches.'
                    : 'Demo vacancies matched from: ${controller.activeSkills.join(', ')}.',
                top: 12,
              ),
              const SizedBox(height: 14),
              ...controller.jobs.map(
                (job) => JobCard(
                  job: job,
                  match: controller.matchScore(job),
                  reasons:
                      controller.jobAnalysis?.matches[job.id]?.reasons ??
                      const [],
                  onApply: () {
                    controller.applyForJob(job);
                    toast(context, 'Application submitted to ${job.company}');
                  },
                  onDecision: () => _decision(context, job),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
                child: FilledButton.tonal(
                  onPressed:
                      controller.aiJobLoading ||
                          controller.activeCvText.trim().isEmpty
                      ? null
                      : () async {
                          try {
                            await controller.reviewCvWithAi();
                            if (context.mounted) {
                              toast(context, 'AI job matches refreshed');
                            }
                          } catch (_) {
                            // The inline error notice provides the message.
                          }
                        },
                  child: controller.aiJobLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Refresh eGov AI Job Match'),
                ),
              ),
              if (controller.aiJobError != null)
                ErrorNotice(controller.aiJobError!),
            ],
          ),
        ),
      ),
    );
  }
}

class DocWalletPage extends StatelessWidget {
  const DocWalletPage({required this.controller, super.key});

  final AppController controller;

  static const docs = [
    ('NBI Clearance', 'Issued Jun 12, 2026', 'Verified'),
    ('Police Clearance', 'Issued Jun 15, 2026', 'Verified'),
    ('Barangay Clearance', 'Issued Jul 10, 2026', 'Verified'),
    ('PSA Birth Certificate', 'Synced from PSA Serbilis', 'Verified'),
    ('Medical Certificate', 'Submitted Jul 18, 2026', 'Pending'),
  ];

  @override
  Widget build(BuildContext context) {
    return ControllerPage(
      controller: controller,
      builder: (context) {
        final released =
            controller.barangayStatus == BarangayCertificateStatus.released;
        return Scaffold(
          body: SafeArea(
            child: ListView(
              children: [
                const EgradTopBar(
                  title: 'Doc Wallet',
                  subtitle: 'Your verified credentials',
                ),
                const SectionSubtitle(
                  'Step 1 of your first-time jobseeker requirements',
                  top: 12,
                ),
                InfoCard(
                  margin: const EdgeInsets.fromLTRB(22, 14, 22, 0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xFFFFF1E3),
                            child: Icon(
                              Icons.gpp_good_outlined,
                              color: Color(0xFFC97A1A),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Barangay Certification',
                                  style: TextStyle(
                                    color: ink,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  'First-Time Jobseeker (RA 11261)',
                                  style: TextStyle(
                                    color: muted,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StatusChip(_barangayLabel(controller.barangayStatus)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Required before other pre-employment documents can be requested or submitted. One free certification per first-time jobseeker.',
                        style: TextStyle(
                          color: muted,
                          fontSize: 11.5,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (controller.barangayStatus ==
                          BarangayCertificateStatus.notRequested)
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: () {
                              controller.requestBarangayCertificate();
                              toast(context, 'Certification requested');
                            },
                            child: const Text('Request Certification'),
                          ),
                        )
                      else if (controller.barangayStatus ==
                          BarangayCertificateStatus.processing)
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () {
                              controller.releaseBarangayCertificate();
                              toast(
                                context,
                                'Certification released! Documents unlocked.',
                              );
                            },
                            child: const Text('Simulate Barangay Hall Release'),
                          ),
                        )
                      else
                        const Row(
                          children: [
                            Icon(Icons.verified, color: green, size: 18),
                            SizedBox(width: 7),
                            Text(
                              'Pre-employment requirements unlocked',
                              style: TextStyle(
                                color: green,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                const SectionTitle('Pre-Employment Requirements', top: 22),
                SectionSubtitle(
                  released
                      ? 'Pulled securely from connected eGovPH agencies'
                      : 'Unlocks once your certification is released',
                ),
                const SizedBox(height: 12),
                ...docs.map(
                  (doc) => DocumentRow(
                    title: doc.$1,
                    subtitle: released
                        ? doc.$2
                        : 'Locked until Barangay Certification is released',
                    label: released ? doc.$3 : 'Locked',
                    locked: !released,
                    onTap: () => toast(
                      context,
                      released
                          ? 'Opening ${doc.$1}…'
                          : 'Release your Barangay Certification first',
                    ),
                  ),
                ),
                const SectionTitle('Saved CVs', top: 18),
                const SectionSubtitle(
                  'Manage your uploaded resumes for job matching',
                ),
                const SizedBox(height: 12),
                if (controller.savedCvs.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(30),
                    child: Text(
                      'No saved CVs yet.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: muted),
                    ),
                  )
                else
                  ...controller.savedCvs.map(
                    (cv) => InfoCard(
                      margin: const EdgeInsets.fromLTRB(22, 0, 22, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cv.name,
                                  style: const TextStyle(
                                    color: ink,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  'Skills: ${cv.skills.join(', ')}',
                                  maxLines: 2,
                                  style: const TextStyle(
                                    color: muted,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              controller.selectCv(cv.id);
                              toast(context, '${cv.name} selected');
                            },
                            child: const Text('Use'),
                          ),
                          IconButton(
                            onPressed: () => controller.deleteCv(cv.id),
                            icon: const Icon(Icons.delete_outline, color: red),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _barangayLabel(BarangayCertificateStatus status) =>
      switch (status) {
        BarangayCertificateStatus.notRequested => 'Not Requested',
        BarangayCertificateStatus.processing => 'Processing',
        BarangayCertificateStatus.released => 'Released',
      };
}

class ApiHubPage extends StatefulWidget {
  const ApiHubPage({required this.controller, super.key});

  final AppController controller;

  @override
  State<ApiHubPage> createState() => _ApiHubPageState();
}

class _ApiHubPageState extends State<ApiHubPage> {
  late final Map<String, TextEditingController> fields;

  AppController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    fields = {
      'base': TextEditingController(text: c.apiBaseUrl),
      'access': TextEditingController(text: c.apiAccessCode),
      'bearer': TextEditingController(text: c.apiBearerToken),
      'exchange': TextEditingController(text: c.ssoExchangeCode),
      'scope': TextEditingController(text: c.ssoScope),
      'partner': TextEditingController(text: c.ssoPartnerCode),
      'secret': TextEditingController(text: c.ssoPartnerSecret),
    };
  }

  @override
  void dispose() {
    for (final item in fields.values) {
      item.dispose();
    }
    super.dispose();
  }

  void _sync() {
    c
      ..apiBaseUrl = fields['base']!.text.trim()
      ..apiAccessCode = fields['access']!.text.trim()
      ..apiBearerToken = fields['bearer']!.text.trim()
      ..ssoExchangeCode = fields['exchange']!.text.trim()
      ..ssoScope = fields['scope']!.text.trim()
      ..ssoPartnerCode = fields['partner']!.text.trim()
      ..ssoPartnerSecret = fields['secret']!.text.trim();
  }

  Future<void> _run(BuildContext context, EgovEndpoint endpoint) async {
    _sync();
    try {
      await c.runApi(endpoint);
      if (endpoint == EgovEndpoint.accessToken && c.apiBearerToken.isNotEmpty) {
        fields['bearer']!.text = c.apiBearerToken;
      }
      if (context.mounted) {
        toast(context, '${egovEndpoints[endpoint]!.title} completed');
      }
    } catch (error) {
      if (context.mounted) toast(context, error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return ControllerPage(
      controller: c,
      builder: (context) => Scaffold(
        body: SafeArea(
          child: ListView(
            children: [
              const EgradTopBar(
                title: 'API Hub',
                subtitle: 'eGov platform API integration',
              ),
              const SectionSubtitle(
                'Configure the eGov API base URL and credentials, then run requests directly.',
                top: 12,
              ),
              ApiField(label: 'API Base URL', controller: fields['base']!),
              ApiField(label: 'Access Code', controller: fields['access']!),
              ApiField(
                label: 'Bearer / Hackathon Token',
                controller: fields['bearer']!,
                obscure: true,
              ),
              ApiField(
                label: 'SSO Exchange Code',
                controller: fields['exchange']!,
              ),
              ApiField(label: 'SSO Scope', controller: fields['scope']!),
              ApiField(label: 'Partner Code', controller: fields['partner']!),
              ApiField(
                label: 'Partner Secret',
                controller: fields['secret']!,
                obscure: true,
              ),
              ...egovEndpoints.entries.map((entry) {
                final info = entry.value;
                return InfoCard(
                  margin: const EdgeInsets.fromLTRB(22, 0, 22, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              info.title,
                              style: const TextStyle(
                                color: ink,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${info.method} ${info.path}\n${info.description}',
                              style: const TextStyle(
                                color: muted,
                                fontSize: 10.5,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      FilledButton(
                        onPressed: c.apiLoading
                            ? null
                            : () => _run(context, entry.key),
                        child: const Text('Run'),
                      ),
                    ],
                  ),
                );
              }),
              if (c.apiLoading)
                const Padding(
                  padding: EdgeInsets.all(22),
                  child: LinearProgressIndicator(),
                ),
              if (c.apiLastResponse != null) ...[
                const SectionTitle('Last API response', top: 14),
                InfoCard(
                  margin: const EdgeInsets.fromLTRB(22, 4, 22, 24),
                  child: SelectableText(
                    c.prettyApiResponse(),
                    style: const TextStyle(
                      color: ink,
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        bottomNavigationBar:
            EgradBottomNav(controller: c, active: NavItem.home),
      ),
    );
  }
}

class EContractPage extends StatelessWidget {
  const EContractPage({required this.controller, super.key});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ControllerPage(
      controller: controller,
      builder: (context) {
        final college = controller.educationLevel == EducationLevel.college;
        return Scaffold(
          body: SafeArea(
            child: ListView(
              children: [
                const EgradTopBar(
                  title: 'E-Credentials',
                  subtitle: 'Academic & contract verification',
                ),
                const SectionTitle('Academic Credential Verification', top: 14),
                const SectionSubtitle(
                  "Required document depends on the applicant's education level",
                ),
                ChoiceToggle(
                  left: 'College Level',
                  right: 'SHS / High School',
                  leftSelected: college,
                  onLeft: () =>
                      controller.setEducationLevel(EducationLevel.college),
                  onRight: () =>
                      controller.setEducationLevel(EducationLevel.highSchool),
                ),
                SectionSubtitle(
                  college
                      ? 'Verified using Diploma & Transcript of Records (TOR)'
                      : 'Verified using Form 137',
                ),
                const SizedBox(height: 12),
                if (college) ...[
                  const DocumentRow(
                    title: 'Diploma — BS Information Technology',
                    subtitle: 'Verified against CHED-linked school records',
                    label: 'Verified',
                  ),
                  const DocumentRow(
                    title: 'Transcript of Records (TOR)',
                    subtitle: 'Verified against CHED-linked school records',
                    label: 'Verified',
                  ),
                ] else
                  const DocumentRow(
                    title: 'Form 137',
                    subtitle: 'Verified against DepEd LIS records',
                    label: 'Verified',
                  ),
                const SectionTitle('Employment Contract Review', top: 22),
                const SectionSubtitle(
                  'AI flags unfair clauses before you sign',
                ),
                ChoiceToggle(
                  left: 'Employer View',
                  right: 'Employee View',
                  leftSelected:
                      controller.contractView == ContractView.employer,
                  onLeft: () =>
                      controller.setContractView(ContractView.employer),
                  onRight: () =>
                      controller.setContractView(ContractView.employee),
                ),
                InfoCard(
                  margin: const EdgeInsets.fromLTRB(22, 0, 22, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.contractView == ContractView.employer
                            ? 'Paste offer/contract for AI compliance check'
                            : 'Contract shared by employer for your review',
                        style: const TextStyle(
                          color: ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: controller.contractText,
                        minLines: 8,
                        maxLines: 14,
                        onChanged: (value) => controller.contractText = value,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 10.5,
                          height: 1.5,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Paste the employment contract here',
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: controller.contractReviewLoading
                              ? null
                              : () async {
                                  try {
                                    await controller.reviewContractWithAi(
                                      controller.contractText,
                                    );
                                    if (context.mounted) {
                                      toast(
                                        context,
                                        'eGov AI contract review complete',
                                      );
                                    }
                                  } catch (error) {
                                    if (context.mounted) {
                                      toast(
                                        context,
                                        'Contract review failed: $error',
                                      );
                                    }
                                  }
                                },
                          icon: const Icon(Icons.auto_awesome, size: 18),
                          label: controller.contractReviewLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Run eGov AI Clause Review'),
                        ),
                      ),
                    ],
                  ),
                ),
                if (controller.contractReviewError != null)
                  ErrorNotice(controller.contractReviewError!),
                if (controller.contractAnalysis != null) ...[
                  const SectionTitle('AI Review Results', top: 22),
                  SectionSubtitle(controller.contractAnalysis!.summary),
                  ...controller.contractAnalysis!.clauses.map(
                    (clause) => ClauseCard(
                      warning: clause.needsAttention,
                      title: clause.text,
                      note: clause.note,
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class JobHistoryPage extends StatelessWidget {
  const JobHistoryPage({required this.controller, super.key});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ControllerPage(
      controller: controller,
      builder: (context) => Scaffold(
        body: SafeArea(
          child: controller.history.isEmpty
              ? Column(
                  children: [
                    const EgradTopBar(
                      title: 'Job History',
                      subtitle: 'Your work record',
                    ),
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(30),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const CircleAvatar(
                                radius: 38,
                                backgroundColor: blueLight,
                                child: Icon(
                                  Icons.history,
                                  color: blue,
                                  size: 34,
                                ),
                              ),
                              const SizedBox(height: 18),
                              const Text(
                                'No job history yet',
                                style: TextStyle(
                                  color: ink,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                "Once you're hired through eGrad, roles will appear here with employer ratings.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: muted,
                                  fontSize: 12,
                                  height: 1.6,
                                ),
                              ),
                              const SizedBox(height: 20),
                              FilledButton(
                                onPressed: () => openPage(
                                  context,
                                  JobMatchPage(controller: controller),
                                ),
                                child: const Text('Start Job Matching'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : ListView(
                  children: [
                    const EgradTopBar(
                      title: 'Job History',
                      subtitle: 'Your work record',
                    ),
                    const SectionSubtitle(
                      'Auto-populated after employer confirmation',
                      top: 12,
                    ),
                    const SizedBox(height: 14),
                    ...controller.history.map(
                      (item) => InfoCard(
                        margin: const EdgeInsets.fromLTRB(22, 0, 22, 14),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: blueLight,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    item.logoText,
                                    style: const TextStyle(
                                      color: blue,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.role,
                                        style: const TextStyle(
                                          color: ink,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      Text(
                                        '${item.company} · ${item.dates}',
                                        style: const TextStyle(
                                          color: muted,
                                          fontSize: 10.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                StatusChip(
                                  'Rating ${item.rating.toStringAsFixed(1)}',
                                  amberStyle: true,
                                ),
                              ],
                            ),
                            const Divider(height: 22),
                            Text(
                              '"${item.review}"',
                              style: const TextStyle(
                                color: muted,
                                fontSize: 11.5,
                                fontStyle: FontStyle.italic,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        bottomNavigationBar: EgradBottomNav(
          controller: controller,
          active: NavItem.history,
        ),
      ),
    );
  }
}

class CredibilityPage extends StatelessWidget {
  const CredibilityPage({required this.controller, super.key});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ControllerPage(
      controller: controller,
      builder: (context) {
        final average = controller.credibilityAverage;
        return Scaffold(
          body: SafeArea(
            child: ListView(
              children: [
                const EgradTopBar(
                  title: 'Credibility Profile',
                  subtitle: 'Built from verified work history',
                ),
                const SizedBox(height: 20),
                Center(
                  child: Container(
                    width: 132,
                    height: 132,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFFBBB21),
                    ),
                    child: Container(
                      width: 106,
                      height: 106,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            average == 0 ? '–' : average.toStringAsFixed(1),
                            style: const TextStyle(
                              color: ink,
                              fontSize: 27,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const Text(
                            'out of 5.0',
                            style: TextStyle(color: muted, fontSize: 10.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  controller.history.isEmpty
                      ? 'Complete your first role to unlock a rating'
                      : 'Based on ${controller.history.length} completed roles',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: muted, fontSize: 12.5),
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Row(
                    children: [
                      Expanded(
                        child: StatBox(
                          '${controller.history.length}',
                          'Jobs\nCompleted',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatBox(
                          '${controller.history.length}',
                          'Employer\nRecommendations',
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: StatBox('4', 'Verified\nDocuments'),
                      ),
                    ],
                  ),
                ),
                const SectionTitle('Badges'),
                SizedBox(
                  height: 58,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    scrollDirection: Axis.horizontal,
                    children: [
                      const BadgePill('eGrad Verified'),
                      Opacity(
                        opacity: controller.history.isEmpty ? .4 : 1,
                        child: const BadgePill('Reliable Worker'),
                      ),
                      Opacity(
                        opacity: controller.history.isEmpty ? .4 : 1,
                        child: const BadgePill('Fast Riser'),
                      ),
                      Opacity(
                        opacity: controller.history.length > 1 ? 1 : .4,
                        child: const BadgePill('Repeat Hire'),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await controller.signOut();
                      if (!context.mounted) return;
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) => LoginPage(controller: controller),
                        ),
                        (_) => false,
                      );
                    },
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Sign out'),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: EgradBottomNav(
            controller: controller,
            active: NavItem.account,
          ),
        );
      },
    );
  }
}

class EgovBrand extends StatelessWidget {
  const EgovBrand({super.key});

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 26, fontWeight: FontWeight.w900);
    return const Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'e',
            style: TextStyle(color: blue),
          ),
          TextSpan(
            text: 'G',
            style: TextStyle(color: red),
          ),
          TextSpan(
            text: 'O',
            style: TextStyle(color: Color(0xFFFBBB21)),
          ),
          TextSpan(
            text: 'V',
            style: TextStyle(color: blue),
          ),
          TextSpan(
            text: 'PH',
            style: TextStyle(color: muted, fontSize: 12),
          ),
        ],
      ),
      style: style,
    );
  }
}

class Skyline extends StatelessWidget {
  const Skyline({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 125,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(9, (index) {
          final heights = [
            55.0,
            82.0,
            65.0,
            115.0,
            72.0,
            100.0,
            58.0,
            88.0,
            64.0,
          ];
          return Container(
            width: 26,
            height: heights[index],
            decoration: const BoxDecoration(
              color: Color(0xFF7B98DE),
              borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
            ),
          );
        }),
      ),
    );
  }
}

class EgradTopBar extends StatelessWidget {
  const EgradTopBar({required this.title, required this.subtitle, super.key});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: softShadow,
            ),
            child: IconButton(
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.chevron_left, color: ink),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  color: muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum NavItem { home, history, account }

class EgradBottomNav extends StatelessWidget {
  const EgradBottomNav({
    required this.controller,
    required this.active,
    super.key,
  });

  final AppController controller;
  final NavItem active;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      height: 68,
      selectedIndex: active.index,
      onDestinationSelected: (index) {
        if (index == active.index) return;
        final page = switch (NavItem.values[index]) {
          NavItem.home => SuperHomePage(controller: controller),
          NavItem.history => JobHistoryPage(controller: controller),
          NavItem.account => CredibilityPage(controller: controller),
        };
        Navigator.of(
          context,
        ).pushReplacement(MaterialPageRoute(builder: (_) => page));
      },
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.history), label: 'History'),
        NavigationDestination(icon: Icon(Icons.grid_view), label: 'Account'),
      ],
    );
  }
}

class InfoCard extends StatelessWidget {
  const InfoCard({required this.child, this.margin, super.key});

  final Widget child;
  final EdgeInsets? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: softShadow,
      ),
      child: child,
    );
  }
}

final softShadow = [
  BoxShadow(
    color: const Color(0xFF14285A).withValues(alpha: .10),
    blurRadius: 18,
    offset: const Offset(0, 7),
  ),
];

class MiniAppCard extends StatelessWidget {
  const MiniAppCard({
    required this.icon,
    required this.label,
    this.green = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final bool green;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 118,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: green
              ? [const Color(0xFFDFF6E8), const Color(0xFFEFFCF3)]
              : [const Color(0xFFFFE3E4), const Color(0xFFFFF3EC)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: blue, size: 26),
          Text(
            label,
            style: const TextStyle(color: ink, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class FeatureCard extends StatelessWidget {
  const FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.locked = false,
    this.color = blue,
    this.background = blueLight,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool locked;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: locked ? .55 : 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: softShadow,
          ),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: background,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: muted,
                          fontSize: 10.5,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (locked)
                const Positioned(
                  right: 0,
                  top: 0,
                  child: Icon(Icons.lock, size: 16),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class CheckLine extends StatelessWidget {
  const CheckLine({required this.text, super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.verified_outlined, color: green, size: 17),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: muted, fontSize: 12, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

class JobCard extends StatelessWidget {
  const JobCard({
    required this.job,
    required this.match,
    required this.reasons,
    required this.onApply,
    required this.onDecision,
    super.key,
  });

  final Job job;
  final int? match;
  final List<String> reasons;
  final VoidCallback onApply;
  final VoidCallback onDecision;

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      margin: const EdgeInsets.fromLTRB(22, 0, 22, 16),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: blueLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  job.logoText,
                  style: const TextStyle(
                    color: blue,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.role,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '${job.company} · ${job.location}',
                      style: const TextStyle(color: muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              if (match != null) StatusChip('$match% match'),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              const StatusChip('Demo vacancy', blueStyle: true),
              ...job.tags.map((item) => StatusChip(item, blueStyle: true)),
              StatusChip(job.salary),
            ],
          ),
          if (reasons.isNotEmpty) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                reasons.join(' '),
                style: const TextStyle(
                  color: muted,
                  fontSize: 10.5,
                  height: 1.4,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              if (!job.applied)
                FilledButton(
                  onPressed: onApply,
                  child: const Text('1-Tap Apply'),
                )
              else ...[
                const Icon(Icons.check, color: green, size: 18),
                const SizedBox(width: 6),
                const Text(
                  'Applied',
                  style: TextStyle(color: green, fontWeight: FontWeight.w900),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onDecision,
                  child: const Text('Simulate employer decision'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class DocumentRow extends StatelessWidget {
  const DocumentRow({
    required this.title,
    required this.subtitle,
    required this.label,
    this.locked = false,
    this.onTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final String label;
  final bool locked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: locked ? .58 : 1,
      child: InfoCard(
        margin: const EdgeInsets.fromLTRB(22, 0, 22, 12),
        child: InkWell(
          onTap: onTap,
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: blueLight,
                child: Icon(
                  locked ? Icons.lock_outline : Icons.description_outlined,
                  color: locked ? muted : blue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(color: muted, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              StatusChip(
                label,
                blueStyle: locked,
                amberStyle: label == 'Pending',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip(
    this.text, {
    this.blueStyle = false,
    this.amberStyle = false,
    super.key,
  });

  final String text;
  final bool blueStyle;
  final bool amberStyle;

  @override
  Widget build(BuildContext context) {
    final bg = amberStyle ? amberLight : (blueStyle ? blueLight : greenLight);
    final fg = amberStyle ? amber : (blueStyle ? blue : green);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: fg,
          fontSize: 10.5,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class ChipLabel extends StatelessWidget {
  const ChipLabel(this.text, {required this.color, super.key});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 8,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {this.top = 18, super.key});
  final String text;
  final double top;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(22, top, 22, 4),
      child: Text(
        text,
        style: const TextStyle(
          color: ink,
          fontSize: 15.5,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class SectionSubtitle extends StatelessWidget {
  const SectionSubtitle(this.text, {this.top = 0, super.key});
  final String text;
  final double top;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(22, top, 22, 6),
      child: Text(text, style: const TextStyle(color: muted, fontSize: 11.5)),
    );
  }
}

class ApiField extends StatelessWidget {
  const ApiField({
    required this.label,
    required this.controller,
    this.obscure = false,
    super.key,
  });
  final String label;
  final TextEditingController controller;
  final bool obscure;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 8),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        autocorrect: false,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: obscure ? const Icon(Icons.key_outlined) : null,
        ),
      ),
    );
  }
}

class ApiExplanationCard extends StatelessWidget {
  const ApiExplanationCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const InfoCard(
      margin: EdgeInsets.fromLTRB(22, 14, 22, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'eGov document token API',
            style: TextStyle(color: ink, fontWeight: FontWeight.w900),
          ),
          SizedBox(height: 8),
          Text(
            'POST {{base}}/api/v1/egov/integration/token\n'
            'Content-Type: application/json\n\n'
            '{ "access_code": "{{access_code}}" }',
            style: TextStyle(
              color: ink,
              fontFamily: 'monospace',
              fontSize: 11,
              height: 1.5,
            ),
          ),
          SizedBox(height: 14),
          Text(
            'SSO token API',
            style: TextStyle(color: ink, fontWeight: FontWeight.w900),
          ),
          SizedBox(height: 8),
          Text(
            'POST {{base}}/api/token\n'
            '{ exchange_code, scope, partner_code, partner_secret }',
            style: TextStyle(
              color: ink,
              fontFamily: 'monospace',
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class ChoiceToggle extends StatelessWidget {
  const ChoiceToggle({
    required this.left,
    required this.right,
    required this.leftSelected,
    required this.onLeft,
    required this.onRight,
    super.key,
  });
  final String left;
  final String right;
  final bool leftSelected;
  final VoidCallback onLeft;
  final VoidCallback onRight;

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      margin: const EdgeInsets.all(16).copyWith(left: 22, right: 22),
      child: Row(
        children: [
          Expanded(
            child: _ToggleButton(
              text: left,
              selected: leftSelected,
              onTap: onLeft,
            ),
          ),
          Expanded(
            child: _ToggleButton(
              text: right,
              selected: !leftSelected,
              onTap: onRight,
            ),
          ),
        ],
      ),
    );
  }
}

class ErrorNotice extends StatelessWidget {
  const ErrorNotice(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(22, 12, 22, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEDEE),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: red.withValues(alpha: .25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: red, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: red, fontSize: 11.5, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  const _ToggleButton({
    required this.text,
    required this.selected,
    required this.onTap,
  });
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? blue : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? Colors.white : muted,
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class ClauseCard extends StatelessWidget {
  const ClauseCard({
    required this.warning,
    required this.title,
    required this.note,
    super.key,
  });
  final bool warning;
  final String title;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(22, 10, 22, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border(
          left: BorderSide(color: warning ? red : green, width: 4),
        ),
        boxShadow: softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            warning ? 'NEEDS ATTENTION' : 'LOOKS FAIR',
            style: TextStyle(
              color: warning ? red : green,
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(
              color: ink,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            note,
            style: const TextStyle(color: muted, fontSize: 11, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class StatBox extends StatelessWidget {
  const StatBox(this.number, this.label, {super.key});
  final String number;
  final String label;

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      child: Column(
        children: [
          Text(
            number,
            style: const TextStyle(
              color: blue,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: muted, fontSize: 9.5, height: 1.3),
          ),
        ],
      ),
    );
  }
}

class BadgePill extends StatelessWidget {
  const BadgePill(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 10, bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: softShadow,
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: ink,
          fontSize: 11.5,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
