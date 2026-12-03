
import 'package:flutter/material.dart';

import '../../data/first_aid_data.dart';
import '../../models/first_aid_guide.dart';
import '../../widgets/app_widgets.dart';
import 'first_aid/first_aid_category_page.dart';

class FirstAidHomePage extends StatelessWidget {
  const FirstAidHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('First Aid'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
        children: [
          const PageHeader(
            title: 'First Aid & Emergency Care',
            subtitle:
                'Learn how to recognise emergencies and understand the first steps to take while professional help is arranged.',
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFE7E7),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: Color(0xFFD93645),
                    size: 38,
                  ),
                ),
                const SizedBox(width: 13),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Be prepared. Act safely.',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Explore educational first-aid guides covering common injuries, medical emergencies, environmental hazards and sudden illness.',
                        style: TextStyle(fontSize: 12, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeading(
            title: 'First Aid Categories',
            subtitle: 'Choose a category to explore its guides',
          ),
          const SizedBox(height: 10),
          for (final category in firstAidCategories) ...[
            _CategoryCard(category: category),
            const SizedBox(height: 11),
          ],
          const SizedBox(height: 8),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.emergency_rounded,
                      color: Color(0xFFD93645),
                    ),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Important emergency information',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                const Text(
                  'For an emergency in India, call 112. Do not delay professional medical assistance to read a guide. Follow the emergency operator’s instructions.',
                  style: TextStyle(fontSize: 12, height: 1.5),
                ),
                const SizedBox(height: 7),
                Text(
                  'These guides are educational and do not replace professional medical care or practical first-aid training.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.5,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});

  final FirstAidCategory category;

  IconData get _icon {
    switch (category.iconName) {
      case 'medical_services':
        return Icons.medical_services_rounded;
      case 'health_and_safety':
        return Icons.health_and_safety_rounded;
      case 'wb_sunny':
        return Icons.wb_sunny_rounded;
      case 'warning_amber':
        return Icons.warning_amber_rounded;
      default:
        return Icons.health_and_safety_rounded;
    }
  }

  Color get _color {
    switch (category.id) {
      case 'accidents_injuries':
        return const Color(0xFFD95757);
      case 'medical_emergencies':
        return const Color(0xFF397BC5);
      case 'environmental_emergencies':
        return const Color(0xFFD18A2D);
      case 'poisoning_sudden_illness':
        return const Color(0xFF8B65B8);
      default:
        return const Color(0xFF0F766E);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.push<void>(
            context,
            MaterialPageRoute<void>(
              builder: (_) => FirstAidCategoryPage(category: category),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(_icon, color: _color, size: 25),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      category.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            height: 1.4,
                          ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${category.guideIds.length} guides',
                      style: TextStyle(
                        color: _color,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
