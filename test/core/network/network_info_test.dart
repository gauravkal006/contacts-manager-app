import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:contacts_manager_app/core/network/network_info.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockConnectivity extends Mock implements Connectivity {}

void main() {
  late MockConnectivity mockConnectivity;
  late ConnectivityNetworkInfo networkInfo;

  setUp(() {
    mockConnectivity = MockConnectivity();
    networkInfo = ConnectivityNetworkInfo(mockConnectivity);
  });

  group('ConnectivityNetworkInfo', () {
    test('isConnected returns true when wifi or mobile is active, false on none',
        () async {
      when(() => mockConnectivity.checkConnectivity())
          .thenAnswer((_) async => [ConnectivityResult.wifi]);
      expect(await networkInfo.isConnected, isTrue);

      when(() => mockConnectivity.checkConnectivity())
          .thenAnswer((_) async => [ConnectivityResult.none]);
      expect(await networkInfo.isConnected, isFalse);
    });

    test('onConnectivityChanged maps results and deduplicates consecutive states',
        () async {
      final controller = StreamController<List<ConnectivityResult>>();
      when(() => mockConnectivity.onConnectivityChanged)
          .thenAnswer((_) => controller.stream);

      final emissions = <bool>[];
      final sub = networkInfo.onConnectivityChanged.listen(emissions.add);

      controller.add([ConnectivityResult.none]);
      controller.add([ConnectivityResult.none]);
      controller.add([ConnectivityResult.mobile]);
      controller.add([ConnectivityResult.wifi]);
      controller.add([ConnectivityResult.none]);

      await Future<void>.delayed(Duration.zero);
      expect(emissions, [false, true, false]);

      await sub.cancel();
      await controller.close();
    });
  });
}
