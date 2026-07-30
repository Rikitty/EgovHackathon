import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_controller.dart';
import 'pages.dart';

enum _AuthMode { signIn, createAccount }

enum _RegistrationStep { email, magicLink, createPin }

class LoginPage extends StatefulWidget {
  const LoginPage({required this.controller, super.key});

  final AppController controller;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final pin = TextEditingController();
  final confirmPin = TextEditingController();
  StreamSubscription<AuthState>? authSubscription;

  _AuthMode mode = _AuthMode.signIn;
  _RegistrationStep registrationStep = _RegistrationStep.email;
  bool restoringSession = true;

  bool get loading =>
      restoringSession ||
      widget.controller.authLoading ||
      widget.controller.ssoLoading;

  String? get error =>
      widget.controller.authError ?? widget.controller.ssoError;

  @override
  void initState() {
    super.initState();
    authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen(
      _handleAuthChange,
      onError: (_, __) {
        if (mounted) setState(() {});
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreSession());
  }

  @override
  void dispose() {
    email.dispose();
    pin.dispose();
    confirmPin.dispose();
    authSubscription?.cancel();
    super.dispose();
  }

  void _handleAuthChange(AuthState state) {
    if (!mounted ||
        state.event != AuthChangeEvent.signedIn ||
        mode != _AuthMode.createAccount ||
        registrationStep != _RegistrationStep.magicLink) {
      return;
    }
    setState(() => registrationStep = _RegistrationStep.createPin);
  }

  Future<void> _restoreSession() async {
    if (widget.controller.hasAuthSession) {
      try {
        await widget.controller.restoreAuthSession();
        if (!mounted) return;
        if (!widget.controller.hasPin) {
          mode = _AuthMode.createAccount;
          registrationStep = _RegistrationStep.createPin;
        } else {
          _openHome();
          return;
        }
      } catch (_) {
        // The normal sign-in form remains available.
      }
    }
    if (mounted) setState(() => restoringSession = false);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    widget.controller.clearAuthError();
    setState(() {});
    try {
      if (mode == _AuthMode.signIn) {
        await widget.controller.signInWithPin(
          email: email.text,
          pin: pin.text,
        );
        if (!mounted) return;
        _openHome();
        return;
      }

      switch (registrationStep) {
        case _RegistrationStep.email:
          await widget.controller.sendEmailLink(email.text);
          if (mounted) {
            setState(() => registrationStep = _RegistrationStep.magicLink);
          }
          return;
        case _RegistrationStep.magicLink:
          if (!widget.controller.hasAuthSession) {
            throw const FormatException(
              'Open the sign-in link from your email first.',
            );
          }
          if (mounted) {
            setState(() => registrationStep = _RegistrationStep.createPin);
          }
          return;
        case _RegistrationStep.createPin:
          if (pin.text != confirmPin.text) {
            throw const FormatException('The PINs do not match.');
          }
          await widget.controller.createPin(pin.text);
          if (mounted) _openHome();
          return;
      }
    } catch (caught) {
      if (!mounted) return;
      if (widget.controller.authError == null &&
          widget.controller.ssoError == null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                caught.toString().replaceFirst('FormatException: ', ''),
                textAlign: TextAlign.center,
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
      setState(() {});
    }
  }

  void _openHome() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => SuperHomePage(controller: widget.controller),
      ),
    );
  }

  void _switchMode() {
    widget.controller.clearAuthError();
    setState(() {
      mode = mode == _AuthMode.signIn
          ? _AuthMode.createAccount
          : _AuthMode.signIn;
      registrationStep = _RegistrationStep.email;
      pin.clear();
      confirmPin.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: restoringSession
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(26, 28, 26, 24),
                children: [
                  const Center(child: EgovBrand()),
                  const SizedBox(height: 34),
                  Icon(
                    mode == _AuthMode.signIn
                        ? Icons.lock_person_rounded
                        : Icons.person_add_alt_1_rounded,
                    size: 54,
                    color: blue,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: muted,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 30),
                  ..._fields,
                  if (error != null) ...[
                    const SizedBox(height: 14),
                    _ErrorCard(message: error!),
                  ],
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed:
                        loading ||
                            (mode == _AuthMode.createAccount &&
                                registrationStep ==
                                    _RegistrationStep.magicLink)
                        ? null
                        : _submit,
                    child: loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(_buttonLabel),
                  ),
                  if (_showResend) ...[
                    const SizedBox(height: 4),
                    TextButton(
                      onPressed: loading
                          ? null
                          : () async {
                              try {
                                await widget.controller.sendEmailLink(
                                  email.text,
                                );
                                if (mounted) {
                                  toast(context, 'A new sign-in link was sent.');
                                  setState(() {});
                                }
                              } catch (_) {
                                if (mounted) setState(() {});
                              }
                            },
                      child: const Text('Send a new link'),
                    ),
                  ],
                  if (_showModeSwitch) ...[
                    const SizedBox(height: 4),
                    TextButton(
                      onPressed: loading ? null : _switchMode,
                      child: Text(
                        mode == _AuthMode.signIn
                            ? 'Create an account'
                            : 'I already have an account',
                      ),
                    ),
                  ],
                  const SizedBox(height: 35),
                  const _PrivacyNotice(),
                  const SizedBox(height: 30),
                  const Skyline(),
                ],
              ),
      ),
    );
  }

  String get _title {
    if (mode == _AuthMode.signIn) return 'Welcome back';
    return switch (registrationStep) {
      _RegistrationStep.email => 'Create your eGrad account',
      _RegistrationStep.magicLink => 'Check your email',
      _RegistrationStep.createPin => 'Create your PIN',
    };
  }

  String get _subtitle {
    if (mode == _AuthMode.signIn) {
      return 'Sign in using your verified email and 6-digit PIN.';
    }
    return switch (registrationStep) {
      _RegistrationStep.email =>
        'We will email a secure sign-in link.',
      _RegistrationStep.magicLink =>
        'Tap the sign-in link sent to ${email.text.trim()}. '
            'It will return you to this app automatically.',
      _RegistrationStep.createPin =>
        'Use this PIN for your next eGrad sign-in.',
    };
  }

  List<Widget> get _fields {
    if (mode == _AuthMode.signIn) {
      return [
        _emailField(),
        const SizedBox(height: 14),
        _pinField(pin, label: '6-digit PIN'),
      ];
    }
    return switch (registrationStep) {
      _RegistrationStep.email => [_emailField()],
      _RegistrationStep.magicLink => [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: blueLight,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.mark_email_read_rounded, color: blue),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Leave this screen open, check your email, and tap the '
                  'Supabase sign-in link.',
                  style: TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
      _RegistrationStep.createPin => [
        _pinField(pin, label: 'Create 6-digit PIN'),
        const SizedBox(height: 14),
        _pinField(confirmPin, label: 'Confirm PIN'),
      ],
    };
  }

  Widget _emailField() => TextField(
    controller: email,
    enabled: !loading,
    keyboardType: TextInputType.emailAddress,
    autocorrect: false,
    textInputAction: TextInputAction.next,
    decoration: const InputDecoration(
      labelText: 'Email address',
      prefixIcon: Icon(Icons.email_outlined),
    ),
  );

  Widget _pinField(
    TextEditingController controller, {
    required String label,
  }) => TextField(
    controller: controller,
    enabled: !loading,
    obscureText: true,
    keyboardType: TextInputType.number,
    maxLength: 6,
    textAlign: TextAlign.center,
    decoration: InputDecoration(
      labelText: label,
      counterText: '',
      prefixIcon: const Icon(Icons.pin_rounded),
    ),
  );

  String get _buttonLabel {
    if (mode == _AuthMode.signIn) return 'Sign in';
    return switch (registrationStep) {
      _RegistrationStep.email => 'Send sign-in link',
      _RegistrationStep.magicLink => 'Waiting for email link',
      _RegistrationStep.createPin => 'Save PIN',
    };
  }

  bool get _showResend =>
      mode == _AuthMode.createAccount &&
      registrationStep == _RegistrationStep.magicLink;

  bool get _showModeSwitch =>
      mode == _AuthMode.signIn ||
      (mode == _AuthMode.createAccount &&
          registrationStep == _RegistrationStep.email);
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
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
              message,
              style: const TextStyle(color: red, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrivacyNotice extends StatelessWidget {
  const _PrivacyNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: blueLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, color: blue, size: 21),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Your account and uploaded resumes are private and isolated '
              'from other users.',
              style: TextStyle(
                color: ink,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
