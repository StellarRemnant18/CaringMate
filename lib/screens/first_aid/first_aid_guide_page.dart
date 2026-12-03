
import 'package:flutter/material.dart';

import '../../data/first_aid_data.dart';
import '../../models/first_aid_guide.dart';

class FirstAidGuidePage extends StatelessWidget {
  const FirstAidGuidePage({
    super.key,
    required this.guideId,
  });

  final String guideId;

  @override
  Widget build(BuildContext context) {
    final guide = firstAidGuideById(guideId);

    return Scaffold(
      appBar: AppBar(
        title: Text(guide?.title ?? 'First Aid Guide'),
      ),
      body: guide == null
          ? _buildUnavailableContent()
          : _buildGuideContent(guide),
    );
  }

  Widget _buildUnavailableContent() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Icon(
          Icons.menu_book_rounded,
          size: 54,
          color: Colors.red,
        ),
        const SizedBox(height: 16),
        const Text(
          'Guide content is being prepared',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Detailed information for this First Aid topic '
          'will appear here once the guide content has been added.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade700,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        _emergencyNotice(),
        const SizedBox(height: 14),
        _clinicalReviewNotice(),
      ],
    );
  }

  Widget _buildGuideContent(FirstAidGuide guide) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          guide.title,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          guide.summary,
          style: TextStyle(
            fontSize: 15,
            height: 1.5,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 20),
        _emergencyNotice(),
        const SizedBox(height: 12),
        _clinicalReviewNotice(),
        const SizedBox(height: 20),
        ...guide.sections.map(
          (section) => _GuideSectionCard(section: section),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _emergencyNotice() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.red.withValues(alpha: 0.3),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.emergency_rounded,
            color: Colors.red,
            size: 25,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'For a serious or life-threatening emergency in India, '
              'call 112 immediately. Follow the emergency '
              'dispatcher\'s instructions. This guide does not '
              'replace professional medical care.',
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _clinicalReviewNotice() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.orange.withValues(alpha: 0.3),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: Colors.orange,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Educational information only. These First Aid '
              'guides are draft content and require review by '
              'qualified medical professionals before clinical '
              'publication. In an emergency, follow professional '
              'emergency-service instructions.',
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideSectionCard extends StatelessWidget {
  const _GuideSectionCard({
    required this.section,
  });

  final FirstAidSection section;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              section.title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...section.paragraphs.map(
              (paragraph) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  paragraph,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
              ),
            ),
            if (section.bulletPoints.isNotEmpty) ...[
              const SizedBox(height: 4),
              ...section.bulletPoints.map(
                (point) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '•  ',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          point,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (section.importantNote != null &&
                section.importantNote!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  section.importantNote!,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
