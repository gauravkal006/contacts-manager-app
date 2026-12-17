import 'package:contacts_manager_app/features/contacts/data/models/contact_dto.dart';
import 'package:contacts_manager_app/features/contacts/data/models/contacts_response_dto.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/sync_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ContactDto & ContactsResponseDto', () {
    test('deserializes DummyJSON response and maps to domain Contact', () {
      final json = <String, dynamic>{
        'users': [
          {
            'id': 1,
            'firstName': 'Emily',
            'lastName': 'Johnson',
            'email': 'emily.johnson@x.dummyjson.com',
            'phone': '+81 965-431-3024',
            'image': 'https://dummyjson.com/icon/emilys/128',
            'company': {
              'name': 'Dooley, Kozey and Cronin',
              'title': 'Sales Manager',
            },
          },
        ],
        'total': 208,
        'skip': 0,
        'limit': 20,
      };

      final response = ContactsResponseDto.fromJson(json);
      expect(response.total, 208);
      expect(response.skip, 0);
      expect(response.limit, 20);
      expect(response.users, hasLength(1));

      final contact = response.users.first.toDomain();
      expect(contact.localId, 'srv_1');
      expect(contact.serverId, 1);
      expect(contact.fullName, 'Emily Johnson');
      expect(contact.initials, 'EJ');
      expect(contact.email, 'emily.johnson@x.dummyjson.com');
      expect(contact.phone, '+81 965-431-3024');
      expect(contact.company, 'Dooley, Kozey and Cronin');
      expect(contact.jobTitle, 'Sales Manager');
      expect(contact.syncStatus, SyncStatus.synced);
      expect(contact.isDeleted, isFalse);
    });

    test('toMutationPayload formats fields for API create/update', () {
      final contact = Contact(
        localId: 'local-1',
        firstName: 'Ada',
        lastName: 'Lovelace',
        email: 'ada@example.com',
        phone: '+1 555-0100',
        company: 'Analytical Engine',
        jobTitle: 'Mathematician',
        syncStatus: SyncStatus.pending,
        updatedAt: DateTime.utc(2026, 1, 1),
      );

      final payload = ContactDto.toMutationPayload(contact);
      expect(payload, {
        'firstName': 'Ada',
        'lastName': 'Lovelace',
        'email': 'ada@example.com',
        'phone': '+1 555-0100',
        'company': {
          'name': 'Analytical Engine',
          'title': 'Mathematician',
        },
      });
    });
  });
}
