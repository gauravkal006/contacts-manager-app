import 'dart:async';

import 'package:contacts_manager_app/features/contacts/domain/repositories/contacts_repository.dart';
import 'package:contacts_manager_app/features/contacts/presentation/providers/contacts_providers.dart';
import 'package:contacts_manager_app/features/contacts/presentation/providers/contacts_search_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockContactsRepository extends Mock implements ContactsRepository {}

void main() {
  late MockContactsRepository mockRepo;
  late ProviderContainer container;

  setUp(() {
    mockRepo = MockContactsRepository();
    container = ProviderContainer(
      overrides: [
        contactsRepositoryProvider.overrideWithValue(mockRepo),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('ContactsSearchController', () {
    test('debounces rapid queries by 350 ms', () async {
      when(
        () => mockRepo.searchRemoteAndCache(
          any(),
          isStale: any(named: 'isStale'),
        ),
      ).thenAnswer((_) async {});

      final notifier = container.read(contactsSearchControllerProvider.notifier);

      notifier.onQueryChanged('a');
      await Future<void>.delayed(const Duration(milliseconds: 120));
      notifier.onQueryChanged('al');
      await Future<void>.delayed(const Duration(milliseconds: 120));
      notifier.onQueryChanged('ali');

      // Still before 350 ms after last keystroke.
      expect(
        container.read(contactsSearchControllerProvider).debouncedQuery,
        isEmpty,
      );
      verifyNever(
        () => mockRepo.searchRemoteAndCache(
          any(),
          isStale: any(named: 'isStale'),
        ),
      );

      await Future<void>.delayed(const Duration(milliseconds: 380));

      expect(
        container.read(contactsSearchControllerProvider).debouncedQuery,
        'ali',
      );
      verify(
        () => mockRepo.searchRemoteAndCache(
          'ali',
          isStale: any(named: 'isStale'),
        ),
      ).called(1);
    });

    test('marks earlier search response as stale when a newer search starts',
        () async {
      final firstCompleter = Completer<void>();
      final secondCompleter = Completer<void>();
      bool Function()? firstIsStale;
      bool Function()? secondIsStale;

      when(
        () => mockRepo.searchRemoteAndCache(
          'first',
          isStale: any(named: 'isStale'),
        ),
      ).thenAnswer((invocation) {
        firstIsStale =
            invocation.namedArguments[#isStale] as bool Function()?;
        return firstCompleter.future;
      });

      when(
        () => mockRepo.searchRemoteAndCache(
          'second',
          isStale: any(named: 'isStale'),
        ),
      ).thenAnswer((invocation) {
        secondIsStale =
            invocation.namedArguments[#isStale] as bool Function()?;
        return secondCompleter.future;
      });

      final notifier = container.read(contactsSearchControllerProvider.notifier);

      notifier.onQueryChanged('first');
      await Future<void>.delayed(const Duration(milliseconds: 380));
      expect(
        container.read(contactsSearchControllerProvider).isSearchingRemote,
        isTrue,
      );

      notifier.onQueryChanged('second');
      await Future<void>.delayed(const Duration(milliseconds: 380));

      expect(firstIsStale?.call(), isTrue);
      expect(secondIsStale?.call(), isFalse);

      // Complete second first, then first late.
      secondCompleter.complete();
      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(contactsSearchControllerProvider).isSearchingRemote,
        isFalse,
      );

      firstCompleter.complete();
      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(contactsSearchControllerProvider).debouncedQuery,
        'second',
      );
      expect(
        container.read(contactsSearchControllerProvider).isSearchingRemote,
        isFalse,
      );
    });

    test('clearSearch cancels pending debounce and marks active search stale',
        () async {
      final completer = Completer<void>();
      bool Function()? isStale;

      when(
        () => mockRepo.searchRemoteAndCache(
          'emily',
          isStale: any(named: 'isStale'),
        ),
      ).thenAnswer((invocation) {
        isStale = invocation.namedArguments[#isStale] as bool Function()?;
        return completer.future;
      });

      final notifier = container.read(contactsSearchControllerProvider.notifier);
      notifier.onQueryChanged('emily');
      await Future<void>.delayed(const Duration(milliseconds: 380));

      notifier.clearSearch();
      expect(
        container.read(contactsSearchControllerProvider).debouncedQuery,
        isEmpty,
      );
      expect(
        container.read(contactsSearchControllerProvider).isSearchingRemote,
        isFalse,
      );
      expect(isStale?.call(), isTrue);

      completer.complete();
      await Future<void>.delayed(Duration.zero);
    });
  });
}
