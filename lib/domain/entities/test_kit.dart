import 'package:material_ui/material_ui.dart';

/// A field test kit that an officer must select before capturing evidence.
class TestKit {
  final String id;
  final String name;
  final String category;
  final String description;
  final IconData icon;

  const TestKit({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.icon,
  });
}

/// Static catalogue of test kits available in the field.
/// In a production build this would be fetched from a backend / local DB.
class TestKitCatalogue {
  TestKitCatalogue._();

  static const List<TestKit> kits = [
    TestKit(
      id: 'kit-narcotics-01',
      name: 'NARK II — Narcotics Field Kit',
      category: 'Narcotics',
      description:
          'Presumptive colour-test kit for detection of common narcotic substances.',
      icon: Icons.science_outlined,
    ),
    TestKit(
      id: 'kit-alcohol-01',
      name: 'Breath Alcohol Test Kit',
      category: 'Alcohol',
      description: 'Digital breathalyser test strip / sensor cartridge.',
      icon: Icons.local_bar_outlined,
    ),
    TestKit(
      id: 'kit-marquis-01',
      name: 'Marquis Reagent Kit',
      category: 'Narcotics',
      description:
          'Government-standard NIK colorimetric reagent for presumptive '
          'screening of opiates, MDMA, and amphetamines.',
      icon: Icons.science_outlined,
    ),
    TestKit(
      id: 'kit-duquenois-01',
      name: 'Duquenois-Levine Reagent Kit',
      category: 'Narcotics',
      description:
          'Official DEA/NIK presumptive reagent kit for cannabis and '
          'cannabinoid (THC) identification.',
      icon: Icons.eco_outlined,
    ),
    TestKit(
      id: 'kit-scott-01',
      name: 'Scott Reagent Kit',
      category: 'Narcotics',
      description:
          'Standard law-enforcement colorimetric kit for presumptive '
          'identification of cocaine base and hydrochloride.',
      icon: Icons.science_outlined,
    ),
    TestKit(
      id: 'kit-mandelin-01',
      name: 'Mandelin Reagent Kit',
      category: 'Narcotics',
      description:
          'Government-issued NIK reagent kit for presumptive screening of '
          'methadone and amphetamine-class substances.',
      icon: Icons.science_outlined,
    ),
  ];
}
