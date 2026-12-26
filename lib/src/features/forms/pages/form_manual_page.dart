import 'package:flutter/material.dart';

class FormManualSection {
  const FormManualSection(this.title, this.steps);
  final String title;
  final List<String> steps;
}

class FormManualPage extends StatelessWidget {
  const FormManualPage({super.key});

  static const List<FormManualSection> sections = [
    FormManualSection('Formulierinformatie', [
      "Kies de auteur van de form onder 'Auteur', je kunt kiezen om vanuit jezelf of vanuit een comissie waaraan je deelneemt een form te versturen.",
      "Geef je form een duidelijke titel, onder 'Formulier naam'.",
      "Schrijf een korte omschrijving van de form, zodat de ontvanger weet waar de form over gaat, onder 'Beschrijving form'.",
      "Onder 'Open tot:' kun je aangeven tot wanneer de form open staat voor invullen. Hier kun je de datum en de tijd kiezen.",
    ]),
    FormManualSection('Instellingen', [
      "Maximum aantal inzendingen: vink dit aan als je het aantal inzendingen wilt beperken. Vul daaronder het maximum in.",
      "Maximum aantal inzendingen tonen in de app: vink dit aan als ontvangers het maximum aantal inzendingen moeten kunnen zien.",
      "Formulier specifiek maken voor bepaalde groep: vink dit aan en kies daarna voor welke groep(en) de form zichtbaar is.",
      "Formulierantwoorden direct definitief maken: vink dit aan als antwoorden meteen definitief zijn en niet meer aangepast kunnen worden.",
    ]),
    FormManualSection('Vragen', [
      "In de vragen sectie kun je kiezen tussen een vraag toevoegen of een info-blok toevoegen.",
      "Er zijn vijf verschillende soorten vragen die je kunt toevoegen, deze kun je vinden in het drop down menu: open vraag, enkelvoudige meerkeuzevraag (Eén keuze), meervoudige meerkeuzevraag (Meerdere keuzes), afbeelding (bijv. een selfie) en datum (bijv. een geboortedatum).",
      "Rechtsboven bij elke vraag kan je aanvinken of een vraag verplicht is of niet.",
      "Door op de knop 'Verwijder vraag' te klikken verwijder je de vraag.",
      "Een info-blok is een tekstblok dat je kunt gebruiken om extra informatie te geven over de form of een vraag. Je kunt hier bijvoorbeeld uitleg geven over hoe de form ingevuld moet worden. Deze kun je een titel en een korte beschrijving geven. Ook kun je eventueel een afbeelding toevoegen.",
      "Door op de knop 'Verwijder info-blok' te klikken verwijder je het info-blok.",
      "Doormiddel van de pijltjesknoppen aan de rechterkant van de vragen kun je de volgorde van de vragen en info-blokken aanpassen.",
    ]),
    FormManualSection('Publiceren', [
      "Je kunt er voor kiezen om de form als concept op te slaan, zodat je deze nog later kunt bewerken en publiceren. Je kunt dit doen door op de knop 'Als concept opslaan' te klikken.",
      "Als je klaar bent met het maken van de form, vink je het vakje 'Formulier is een concept' uit. De 'Als concept opslaan' knop wordt dan vervangen door de 'Definitief publiceren' knop. Door op deze knop te klikken wordt de form gepubliceerd.",
      "De form kan ook gepubliceerd worden door in de 'Beheer Forms' pagina te klikken op de knop 'Hef Draftstatus op'.",
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    const double pagePadding = 16.0;
    const double pageSpacing = 12.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Form handleiding')),
      body: ListView(
        padding: const EdgeInsets.all(pagePadding),
        children: [
          for (final section in sections) ...[
            Padding(
              padding: const EdgeInsets.only(top: pageSpacing, bottom: 8),
              child: Text(
                section.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ),
            for (int i = 0; i < section.steps.length; i++) ...[
              ListTile(
                leading: CircleAvatar(child: Text('${i + 1}')),
                title: Text(section.steps[i],
                    style: const TextStyle(height: 1.35)),
              ),
              const SizedBox(height: pageSpacing),
            ],
          ],
        ],
      ),
    );
  }
}
