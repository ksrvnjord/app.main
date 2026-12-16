import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ksrvnjord_main_app/assets/images.dart';
import 'package:ksrvnjord_main_app/src/features/dashboard/api/vaarverbod_provider.dart';
import 'package:ksrvnjord_main_app/src/features/announcements/widgets/announcements_widget.dart';
import 'package:ksrvnjord_main_app/src/features/dashboard/widgets/forms_widget.dart';
import 'package:ksrvnjord_main_app/src/features/dashboard/widgets/swan_divider.dart';
import 'package:ksrvnjord_main_app/src/features/dashboard/widgets/vaarverbod_widget.dart';
import 'package:ksrvnjord_main_app/src/features/events/widgets/coming_week_events_widget.dart';
import 'package:ksrvnjord_main_app/src/features/notifications/widgets/notification_home_widget.dart';
import 'package:ksrvnjord_main_app/src/features/profiles/widgets/my_profile_picture.dart';
import 'package:ksrvnjord_main_app/src/features/shared/widgets/firebase_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:styled_widget/styled_widget.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  createState() => _HomePageState();
}

class _BestuursEvaluationForm extends StatefulWidget {
  const _BestuursEvaluationForm({required this.onSubmit});

  final Future<void> Function(String feedback) onSubmit;

  @override
  State<_BestuursEvaluationForm> createState() =>
      _BestuursEvaluationFormState();
}

class _BestuursEvaluationFormState extends State<_BestuursEvaluationForm> {
  final _controller = TextEditingController();
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      await widget.onSubmit(_controller.text.trim());
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _error = "Fout bij het versturen van de feedback.";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Bestuursevaluatie"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            enabled: !_isSubmitting,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(hintText: "Jouw feedback"),
          ),
          if (_error != null)
            Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ))
        ],
      ),
      actions: [
        FilledButton(
          onPressed: (_isSubmitting || _controller.text.trim().isEmpty)
              ? null
              : _submit,
          child: _isSubmitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Text("Versturen"),
        )
      ],
    );
  }
}

class _HomePageState extends ConsumerState<HomePage> {
  static const _keyFeedbackGiven = 'bestuurs_evaluation_given';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _giveBestuurFeedback(),
    );
  }

  Future<void> _giveBestuurFeedback() async {
    final String year;
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('config')
          .doc('bestuurs_evaluation')
          .get();
      final data = snapshot.data();
      if (data == null || !data['active']) {
        debugPrint( "No config or not active");
        return;
      }
      year = data['year'] as String;
    } catch (e) {
      debugPrint("Error: $e");
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    final key = '$_keyFeedbackGiven$year';
    if (prefs.getBool(key) ?? false) {
      return;
    }

    for (final k in prefs
        .getKeys()
        .where((k) => k.startsWith(_keyFeedbackGiven) && k != key)
        .toList()) {
      await prefs.remove(k);
    }
    if (!mounted) {
      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
          canPop: false,
          child: _BestuursEvaluationForm(
            onSubmit: (feedback) async {
              await _submitFeedback(feedback, year);
              await prefs.setBool(key, true);
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
            },
          )),
    );
  }

  Future<void> _submitFeedback(String feedback, String year) async {
    await FirebaseFirestore.instance.collection('bestuurs_evaluaties').add({
      'year': year,
      'feedback': feedback,
    });
  }

  /// We only need to refresh providers that we don't listen to through a stream.
  Future<void> _refresh() async {
    final futureProviders = [
      vaarverbodProvider,
    ];

    final autoDisposeFutureProviders = [];

    for (final provider in autoDisposeFutureProviders) {
      ref.invalidate(provider);
    }
    for (final provider in futureProviders) {
      ref.invalidate(provider);
    }

    // ignore: avoid-ignoring-return-values
    await Future.wait([
      for (final p in autoDisposeFutureProviders) ref.watch(p.future),
      for (final FutureProvider provider in futureProviders)
        ref.watch(provider.future),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    const double elementVPadding = 16;
    const double elementHPadding = 8;

    const double logoHeight = 56;
    const double myProfileSize = 26;
    const double notificationIconSize = 30;
    const double coffeeIconSize = 30;

    double screenTopPadding = MediaQuery.of(context).padding.top;

    const double logoLeftPadding = 8;

    const double bottomPaddingLogo = 10; // To align logo with the ProfileIcon.

    const double vaarverbodTopPadding = 4;

    return Scaffold(
      // ignore: arguments-ordering
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(screenTopPadding),
        child: SizedBox(height: screenTopPadding),
      ),
      body: RefreshIndicator(
        // ignore: sort_child_properties_last
        child: ListView(
          padding: const EdgeInsets.only(bottom: 80),
          children: <Widget>[
            [
              Image.asset(
                Theme.of(context).brightness == Brightness.light
                    ? Images.appLogoBlue
                    : Images.appLogo,
                height: logoHeight,
              ).padding(
                bottom: bottomPaddingLogo,
                left: logoLeftPadding,
              ), // To align logo with the ProfileIcon.
              FirebaseWidget(
                onAuthenticated: Row(
                  children: [
                    IconButton(
                        iconSize: coffeeIconSize,
                        onPressed: () => context.goNamed("Coffee Manual"),
                        icon: const Icon(Icons.coffee)),
                    IconButton(
                      iconSize: notificationIconSize,
                      onPressed: () => context.goNamed("Notifications"),
                      icon: const NotificationHomePageWidget(),
                    ),
                    IconButton(
                      iconSize: myProfileSize,
                      onPressed: () => context.goNamed("Edit Profile"),
                      icon: const MyProfilePicture(
                          profileIconSize: myProfileSize),
                    ),
                  ],
                ),
              ),
            ].toRow(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
            ),
            const VaarverbodWidget().padding(
              horizontal: elementHPadding,
              top: vaarverbodTopPadding,
            ),
            FirebaseWidget(
              onAuthenticated: const FormsWidget().padding(
                vertical: elementVPadding,
              ),
            ),
            const SwanDivider(),
            FirebaseWidget(
              onAuthenticated: const ComingWeekEventsWidget().padding(
                vertical: elementVPadding,
              ),
            ),
            const SwanDivider(),
            FirebaseWidget(
              onAuthenticated: const AnnouncementsWidget().padding(
                vertical: elementVPadding,
              ),
            ),
          ],
        ),
        onRefresh: _refresh,
      ),
    );
  }
}
