import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ksrvnjord_main_app/src/features/profiles/api/njord_year.dart';
import 'package:ksrvnjord_main_app/src/features/profiles/choice/widgets/almanak_structure_choice_widget.dart';
import 'package:ksrvnjord_main_app/src/features/profiles/substructures/widgets/almanak_random_image_widget.dart';
import 'package:ksrvnjord_main_app/src/features/shared/widgets/firebase_widget.dart';
import 'package:styled_widget/styled_widget.dart';

class AlmanakPage extends ConsumerWidget {
  const AlmanakPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const double choiceWidgetPadding = 8;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Almanak"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          const FirebaseWidget(
            onAuthenticated: AlmanakStructureChoiceWidget(
              pushRoute: "Bestuur",
              title: "Bestuur",
              imagePath:
                  'assets/images/bestuur.jpg', // This is a saveguard, because we get it from the cloud
              alignment: Alignment(0, -0.55),
            ),
          ),
          [
            const AlmanakStructureChoiceWidget(
              pushRoute: "Leeden",
              title: "Leeden",
              imagePath: 'assets/images/leeden.png',
            ).expanded(),
          ].toRow(),
          FirebaseWidget(
            onAuthenticated: [
              [
                AlmanakStructureChoiceWidget(
                  pushRoute: "Commissies",
                  title: "Commissies",
                  imagePath: 'assets/images/commissies.jpeg',
                  imageWidget:
                      RandomCommissieImage(year: getNjordYear().toString()),
                ).expanded(),
                const AlmanakStructureChoiceWidget(
                  pushRoute: "Ploegen",
                  title: "Ploegen",
                  imagePath: 'assets/images/ploegen.jpg',
                ).expanded(),
              ].toRow(
                separator: const SizedBox(
                  width: choiceWidgetPadding,
                ),
              ),
              [
                AlmanakStructureChoiceWidget(
                  pushRoute: "Verticalen",
                  title: "Verticalen",
                  imageWidget: RandomVerticalImage(),
                ).expanded(),
                const AlmanakStructureChoiceWidget(
                  pushRoute: "Substructuren",
                  title: "Substructuren",
                  imagePath: 'assets/images/substructures.jpeg',
                ).expanded(),
              ].toRow(
                separator: const SizedBox(
                  width: choiceWidgetPadding,
                ),
              ),
              [
                const AlmanakStructureChoiceWidget(
                  pushRoute: "Huizen",
                  title: "Huizen",
                  imagePath: 'assets/images/huizen.jpeg',
                ).expanded(),
                const AlmanakStructureChoiceWidget(
                  pushRoute: "Partners",
                  title: "Njord-Partners",
                  imagePath: 'assets/images/partners.jpeg',
                ).expanded(),
              ].toRow(
                separator: const SizedBox(
                  width: choiceWidgetPadding,
                ),
              ),
              [
                const AlmanakStructureChoiceWidget(
                  pushRoute: "Charity",
                  title: "",
                  imagePath: 'assets/images/anne_bo_wit.jpeg',
                  // fit: BoxFit.fitWidth,
                ).expanded(),
              ].toRow(
                separator: const SizedBox(
                  width: choiceWidgetPadding,
                ),
              ),
            ].toColumn(
              separator: const SizedBox(
                height: choiceWidgetPadding,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
