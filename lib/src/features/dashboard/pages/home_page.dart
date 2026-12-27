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
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ksrvnjord_main_app/assets/svgs.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  createState() => _HomePageState();
}

class _BestuursEvaluationForm extends StatefulWidget {
  const _BestuursEvaluationForm({required this.onSubmit, this.formUrl});

  final Future<void> Function(String feedback, double rating) onSubmit;
  final String? formUrl;

  @override
  State<_BestuursEvaluationForm> createState() =>
      _BestuursEvaluationFormState();
}

class _BestuursEvaluationFormState extends State<_BestuursEvaluationForm> {
  final _controller = TextEditingController();
  bool _isSubmitting = false;
  bool _submitted = false;
  String? _error;
  double _rating = 0;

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
      await widget.onSubmit(_controller.text.trim(), _rating);
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _submitted = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _error = "Fout bij het versturen van de feedback.";
        });
      }
    }
  }

  Future<void> _openForm() async {
    try {
      final canOpenLink = await launchUrl(
        Uri.parse(widget.formUrl!),
        mode: LaunchMode.externalApplication,
      );
      if (!canOpenLink && mounted) {
        setState(() => _error = "ERROR: De link is ongeldig");
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = "ERROR: De link kon niet geopend worden");
      }
    }
  }

  Widget _buildRedirectPage(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isValidLink = widget.formUrl != null && widget.formUrl!.isNotEmpty;

    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      icon: SvgPicture.asset(
        Svgs.swanWhite,
        width: 40,
        height: 40,
        colorFilter: ColorFilter.mode(scheme.primary, BlendMode.srcIn),
      ),
      title: Text("Bedankt voor je feedback"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Je evaluatie is anoniem verstuurd.",
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          if (isValidLink) ...[
            const SizedBox(height: 12),
            Text(
              "Vond je dit nu interessant? Klik op de onderstaande knop om de volledige bestuursevaluatie in te vullen.",
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_error!, style: TextStyle(color: scheme.error)),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Sluiten"),
        ),
        if (isValidLink)
          FilledButton.icon(
            onPressed: _openForm,
            icon: const Icon(Icons.open_in_new, size: 18),
            label: const Text("Naar de officiële evaluatie"),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_submitted) {
      return _buildRedirectPage(context);
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final canSubmit = !_isSubmitting && _rating >= 1;

    const double swanSize = 26;

    Widget swan(Color color) => SvgPicture.asset(
          Svgs.swanWhite,
          width: swanSize,
          height: swanSize,
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        );

    Widget halfSwan(Color filled, Color empty) => SizedBox(
        width: swanSize,
        height: swanSize,
        child: Stack(
          children: [
            swan(empty),
            ClipRect(
                child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: 0.5,
              child: swan(filled),
            ))
          ],
        ));

    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: Text("Anonieme bestuursevaluatie"),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Geef het huidige bestuursbeleid een cijfer van 1-10",
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 20),
            Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: RatingBar(
                  allowHalfRating: true,
                  minRating: 1,
                  itemCount: 10,
                  itemSize: swanSize,
                  glow: false,
                  updateOnDrag: true,
                  ignoreGestures: _isSubmitting,
                  itemPadding: const EdgeInsets.symmetric(horizontal: 2),
                  ratingWidget: RatingWidget(
                    empty: swan(scheme.outlineVariant),
                    half: halfSwan(scheme.primary, scheme.outlineVariant),
                    full: swan(scheme.primary),
                  ),
                  onRatingUpdate: (rating) => setState(() => _rating = rating),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
                child: Text(
              _rating < 1 ? "Tik op een zwaan" : "$_rating",
              style: theme.textTheme.titleMedium,
            )),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              enabled: !_isSubmitting,
              maxLength: 1726,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: "Toelichting (optioneel)",
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            if (_error != null)
              Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _error!,
                    style: TextStyle(color: scheme.error),
                  ))
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: canSubmit ? _submit : null,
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
    final String? formUrl;
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('config')
          .doc('bestuurs_evaluation')
          .get();
      final data = snapshot.data();
      if (data == null || !data['active']) {
        debugPrint("No config or not active");
        return;
      }
      year = data['year'] as String;
      formUrl = data['formUrl'] as String?;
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
            formUrl: formUrl,
            onSubmit: (feedback, rating) async {
              await _submitFeedback(feedback, year, rating);
              await prefs.setBool(key, true);
            },
          )),
    );
  }

  Future<void> _submitFeedback(
      String feedback, String year, double rating) async {
    await FirebaseFirestore.instance.collection('bestuurs_evaluaties').add({
      'year': year,
      'rating': rating,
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
