import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/constants/project_data.dart';

void main() {
  group('Portfolio featured projects', () {
    test('shows the three priority projects first in the correct order', () {
      final titles = projectItems
          .take(3)
          .map((project) => project['title'] as String)
          .toList();

      expect(titles, equals(['ForensiQ', 'LifeSandbox', 'DevClean']));
    });

    test('every featured project links to its public GitHub repository', () {
      for (final project in projectItems) {
        final url = project['url'] as String;
        expect(
          url.startsWith('https://github.com/ChinmayBansal010/'),
          isTrue,
          reason: 'Every featured project must link to the owner\'s public GitHub repository.',
        );
      }
    });

    test('outdated projects are not included in the featured list', () {
      final titles = projectItems
          .map((project) => project['title'] as String)
          .toList();

      expect(titles, isNot(contains('DocuMind')));
      expect(titles, isNot(contains('ExcuseMoi — NLP Text Studio')));
    });
  });
}
