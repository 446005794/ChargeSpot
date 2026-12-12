
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BookingException implements Exception {
  final String message;

  const BookingException(this.message);

  @override
  String toString() => message;
}

class BookingService {
  final FirebaseFirestore _db =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  static const int slotMinutes = 30;

  String _slotId(int charger, DateTime start) {
  final slotIndex =
      start.toUtc().millisecondsSinceEpoch ~/ 1800000;

  return '${charger}_$slotIndex';
}

Future<void> checkIn(String bookingId) async {
  final user = _auth.currentUser;

  if (user == null) {
    throw const BookingException(
      'Please sign in first.',
    );
  }

  final bookingRef = _db
      .collection('users')
      .doc(user.uid)
      .collection('bookings')
      .doc(bookingId);

  await _db.runTransaction<void>((transaction) async {
    final snapshot = await transaction.get(bookingRef);

    if (!snapshot.exists) {
      throw const BookingException(
        'Booking not found.',
      );
    }

    final data = snapshot.data()!;

    if (data['status'] != 'confirmed') {
      throw const BookingException(
        'This booking cannot be checked in.',
      );
    }

    final start =
        (data['startTime'] as Timestamp).toDate();

    final end =
        (data['endTime'] as Timestamp).toDate();

    final now = DateTime.now();

    final earliest =
        start.subtract(const Duration(minutes: 15));

    final latest =
        start.add(const Duration(minutes: 15));

    if (now.isBefore(earliest)) {
      throw const BookingException(
        'Check-in opens 15 minutes before your booking.',
      );
    }

    if (now.isAfter(latest) || !now.isBefore(end)) {
      throw const BookingException(
        'Your check-in period has expired.',
      );
    }

    transaction.update(bookingRef, {
      'status': 'checked_in',
      'checkedInAt': FieldValue.serverTimestamp(),
    });
  });
}

  Future<void> startCharging(String bookingId) =>
      _sessionAction(bookingId, 'start');

  Future<void> endCharging(String bookingId) =>
      _sessionAction(bookingId, 'end');

  Future<void> payBooking(String bookingId) =>
      _sessionAction(bookingId, 'pay');

  Future<void> _sessionAction(String bookingId, String action) async {
    final user = _auth.currentUser;
    if (user == null) throw const BookingException('Please sign in first.');
    final userRef = _db.collection('users').doc(user.uid);
    final ref = userRef.collection('bookings').doc(bookingId);
    await _db.runTransaction<void>((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data();
      if (data == null) throw const BookingException('Booking not found.');
      final now = DateTime.now();
      if (data['paymentStatus'] != 'pending') {
        throw const BookingException('Payment already completed.');
      }
      if (action == 'start') {
        if (data['status'] != 'checked_in' ||
            now.isBefore((data['startTime'] as Timestamp).toDate()) ||
            !now.isBefore((data['endTime'] as Timestamp).toDate())) {
          throw const BookingException('Start charging during your reserved time after check-in.');
        }
        tx.update(ref, {'status': 'charging', 'sessionStartedAt': FieldValue.serverTimestamp()});
      } else if (action == 'end') {
        if (data['status'] != 'charging') {
          throw const BookingException('No active session.');
        }
        tx.update(ref, {'status': 'completed', 'sessionEndedAt': FieldValue.serverTimestamp(), 'finalCost': data['estimatedCost']});
      } else if (action == 'pay') {
        if (data['status'] != 'completed') {
          throw const BookingException('Complete charging first.');
        }
        final prefs = await tx.get(userRef.collection('walletSettings').doc('preferences'));
        final methodId = prefs.data()?['primaryMethodId'];
        if (methodId is! String || methodId.isEmpty) {
          throw const BookingException('Select a primary demo payment method in Profile first.');
        }
        final method = await tx.get(userRef.collection('paymentMethods').doc(methodId));
        if (method.data()?['simulated'] != true) {
          throw const BookingException('Select a valid demo payment method.');
        }
        tx.update(ref, {'paymentStatus': 'paid', 'paidAt': FieldValue.serverTimestamp(), 'paymentMethodId': methodId});
      } else {
        throw const BookingException('Invalid session action.');
      }
    });
  }

  Future<String> createBooking({
    required String stationId,
    required String vehicleId,
    required int charger,
    required DateTime start,
    required int duration,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw const BookingException(
        'Please sign in first.',
      );
    }

    if (![30, 60, 90, 120].contains(duration)) {
      throw const BookingException(
        'Invalid charging duration.',
      );
    }

    final now = DateTime.now();
    final startUtc = start.toUtc();

    if (!startUtc.isAfter(now.toUtc())) {
      throw const BookingException(
        'Please select a future time.',
      );
    }

    if (startUtc.isAfter(
      now.toUtc().add(const Duration(days: 30)),
    )) {
      throw const BookingException(
        'Bookings are limited to 30 days ahead.',
      );
    }

    if (startUtc.millisecondsSinceEpoch %
            (slotMinutes * 60000) !=
        0) {
      throw const BookingException(
        'Select a time ending in :00 or :30.',
      );
    }

    final uid = user.uid;

    final stationRef =
        _db.collection('stations').doc(stationId);

    final userRef =
        _db.collection('users').doc(uid);

    final vehicleRef =
        userRef.collection('vehicles').doc(vehicleId);

    final bookingRef =
        userRef.collection('bookings').doc();

    final endUtc = startUtc.add(
      Duration(minutes: duration),
    );

    final slotCount = duration ~/ slotMinutes;

    final slotRefs = List.generate(
      slotCount,
      (index) {
        final slotStart = startUtc.add(
          Duration(minutes: index * slotMinutes),
        );

        return stationRef
            .collection('bookingSlots')
            .doc(_slotId(charger, slotStart));
      },
    );

    await _db.runTransaction<void>(
      (transaction) async {
        final stationSnapshot =
            await transaction.get(stationRef);

        final vehicleSnapshot =
            await transaction.get(vehicleRef);

        if (!stationSnapshot.exists) {
          throw const BookingException(
            'Station no longer exists.',
          );
        }

        if (!vehicleSnapshot.exists) {
          throw const BookingException(
            'Vehicle no longer exists.',
          );
        }

        final station = stationSnapshot.data()!;
        final vehicle = vehicleSnapshot.data()!;

        final available =
            (station['available'] as num).toInt();

        final total =
            (station['chargers'] as num).toInt();

        if (charger < 1 ||
            charger > total ||
            charger > available) {
          throw const BookingException(
            'Selected charger is unavailable.',
          );
        }

        if (vehicle['connector'] !=
            station['connector']) {
          throw const BookingException(
            'Vehicle connector is incompatible.',
          );
        }

        final power =
            (station['power'] as num).toDouble();

        final price =
            (station['price'] as num).toDouble();

        final capacity =
            (vehicle['batteryCapacity'] as num)
                .toDouble();

        if (!power.isFinite ||
            !price.isFinite ||
            !capacity.isFinite ||
            power <= 0 ||
            price < 0 ||
            capacity <= 0) {
          throw const BookingException(
            'Invalid charging information.',
          );
        }

        final energy =
            (power * duration / 60)
                .clamp(0.0, capacity)
                .toDouble();

        final estimatedCost =
            (energy * price * 100).round() / 100;

        // Read all requested slots before writing.

        for (final slotRef in slotRefs) {
          final slotSnapshot =
              await transaction.get(slotRef);

          if (slotSnapshot.exists) {
            throw const BookingException(
              'This charger is already reserved '
              'during the selected time.',
            );
          }
        }

        // Create the booking.

        transaction.set(bookingRef, {
          'userId': uid,
          'stationId': stationId,
          'stationName': station['name'],
          'stationLocation': station['location'],
          'vehicleId': vehicleId,
          'vehicleName':
              '${vehicle['brand']} ${vehicle['model']}',
          'chargerNumber': charger,
          'connector': station['connector'],
          'power': power,
          'pricePerKwh': price,
          'startSlot':
    startUtc.millisecondsSinceEpoch ~/ 1800000,
          'startTime': Timestamp.fromDate(startUtc),
          'endTime': Timestamp.fromDate(endUtc),
          'duration': duration,
          'estimatedEnergy': energy,
          'estimatedCost': estimatedCost,
          'status': 'confirmed',
          'paymentStatus': 'pending',
          'slotIds':
              slotRefs.map((ref) => ref.id).toList(),
          'createdAt': FieldValue.serverTimestamp(),
        });

        // Reserve every required time slot.

        for (int i = 0; i < slotRefs.length; i++) {
          final slotStart = startUtc.add(
            Duration(minutes: i * slotMinutes),
          );

          transaction.set(slotRefs[i], {
            'bookingId': bookingRef.id,
            'slotIndex':
    slotStart.millisecondsSinceEpoch ~/ 1800000,
            'userId': uid,
            'chargerNumber': charger,
            'startTime':
                Timestamp.fromDate(slotStart),
            'endTime': Timestamp.fromDate(
              slotStart.add(
                const Duration(minutes: slotMinutes),
              ),
            ),
          });
        }
      },
    );

    return bookingRef.id;
  }

Future<void> cancelBooking(String bookingId) async {
  final user = _auth.currentUser;

  if (user == null) {
    throw const BookingException(
      'Please sign in first.',
    );
  }

  final bookingRef = _db
      .collection('users')
      .doc(user.uid)
      .collection('bookings')
      .doc(bookingId);

  await _db.runTransaction<void>((transaction) async {
    final snapshot = await transaction.get(bookingRef);

    if (!snapshot.exists) {
      throw const BookingException(
        'Booking not found.',
      );
    }

    final data = snapshot.data()!;

    if (data['status'] != 'confirmed') {
      throw const BookingException(
        'This booking cannot be cancelled.',
      );
    }

    final start = (data['startTime'] as Timestamp).toDate();

    if (!start.isAfter(DateTime.now())) {
      throw const BookingException(
        'This booking has already started.',
      );
    }

    final stationId = data['stationId'] as String;
    final slotIds = List<String>.from(data['slotIds']);

    final slotRefs = slotIds.map((slotId) {
      return _db
          .collection('stations')
          .doc(stationId)
          .collection('bookingSlots')
          .doc(slotId);
    }).toList();

    for (final ref in slotRefs) {
      final slot = await transaction.get(ref);

      if (!slot.exists ||
          slot.data()?['bookingId'] != bookingId ||
          slot.data()?['userId'] != user.uid) {
        throw const BookingException(
          'Unable to verify reservation slots.',
        );
      }
    }

    transaction.update(bookingRef, {
      'status': 'cancelled',
      'cancelledAt': FieldValue.serverTimestamp(),
    });

    for (final ref in slotRefs) {
      transaction.delete(ref);
    }
  });
}

Future<String> modifyBooking(
  String bookingId,
  DateTime newStart,
) async {
  final user = _auth.currentUser;

  if (user == null) {
    throw const BookingException('Please sign in first.');
  }

  final uid = user.uid;
  final start = newStart.toUtc();
  final now = DateTime.now().toUtc();

  if (!start.isAfter(now) ||
      start.isAfter(now.add(const Duration(days: 30)))) {
    throw const BookingException('Invalid booking date.');
  }

  if (start.millisecondsSinceEpoch % 1800000 != 0) {
    throw const BookingException(
      'Select a time ending in :00 or :30.',
    );
  }

  final bookingsRef = _db
      .collection('users')
      .doc(uid)
      .collection('bookings');

  final oldRef = bookingsRef.doc(bookingId);
  final newRef = bookingsRef.doc();

  await _db.runTransaction<void>((transaction) async {
    final oldSnapshot = await transaction.get(oldRef);

    if (!oldSnapshot.exists) {
      throw const BookingException('Booking not found.');
    }

    final old = oldSnapshot.data()!;

    if (old['status'] != 'confirmed' ||
        old['paymentStatus'] != 'pending' ||
        !(old['startTime'] as Timestamp)
            .toDate()
            .isAfter(DateTime.now())) {
      throw const BookingException(
        'This booking cannot be modified.',
      );
    }

    final duration = (old['duration'] as num).toInt();

    if (![30, 60].contains(duration)) {
      throw const BookingException(
        'Rescheduling currently supports 30 and 60 minutes.',
      );
    }

    final charger =
        (old['chargerNumber'] as num).toInt();

    final stationRef = _db
        .collection('stations')
        .doc(old['stationId'] as String);

    final vehicleRef = _db
        .collection('users')
        .doc(uid)
        .collection('vehicles')
        .doc(old['vehicleId'] as String);

    final stationSnapshot =
        await transaction.get(stationRef);

    final vehicleSnapshot =
        await transaction.get(vehicleRef);

    if (!stationSnapshot.exists ||
        !vehicleSnapshot.exists) {
      throw const BookingException(
        'Station or vehicle no longer exists.',
      );
    }

    final station = stationSnapshot.data()!;
    final vehicle = vehicleSnapshot.data()!;

    if (charger < 1 ||
        charger > (station['available'] as num) ||
        charger > (station['chargers'] as num) ||
        vehicle['connector'] != station['connector']) {
      throw const BookingException(
        'Charger or vehicle is unavailable.',
      );
    }

    final power = (station['power'] as num).toDouble();
    final price = (station['price'] as num).toDouble();
    final capacity =
        (vehicle['batteryCapacity'] as num).toDouble();

    if (!power.isFinite ||
        !price.isFinite ||
        !capacity.isFinite ||
        power <= 0 ||
        price < 0 ||
        capacity <= 0) {
      throw const BookingException(
        'Invalid charging information.',
      );
    }

    final energy =
        (power * duration / 60)
            .clamp(0.0, capacity)
            .toDouble();

    final cost = (energy * price * 100).round() / 100;

    final slots = stationRef.collection('bookingSlots');

    final oldIds = List<String>.from(old['slotIds']);

    final startSlot =
        start.millisecondsSinceEpoch ~/ 1800000;

    final newIds = List.generate(
      duration ~/ 30,
      (i) => '${charger}_${startSlot + i}',
    );

    if (newIds.any(oldIds.contains)) {
      throw const BookingException(
        'Choose a time outside your original reservation.',
      );
    }

    for (final id in oldIds) {
      final snapshot =
          await transaction.get(slots.doc(id));

      if (!snapshot.exists ||
          snapshot.data()?['bookingId'] != bookingId ||
          snapshot.data()?['userId'] != uid) {
        throw const BookingException(
          'Unable to verify original booking.',
        );
      }
    }

    for (final id in newIds) {
      final snapshot =
          await transaction.get(slots.doc(id));

      if (snapshot.exists) {
        throw const BookingException(
          'The selected time is already reserved.',
        );
      }
    }

    transaction.set(newRef, {
      'userId': uid,
      'stationId': old['stationId'],
      'stationName': station['name'],
      'stationLocation': station['location'],
      'vehicleId': old['vehicleId'],
      'vehicleName':
          '${vehicle['brand']} ${vehicle['model']}',
      'chargerNumber': charger,
      'connector': station['connector'],
      'power': power,
      'pricePerKwh': price,
      'startSlot': startSlot,
      'startTime': Timestamp.fromDate(start),
      'endTime': Timestamp.fromDate(
        start.add(Duration(minutes: duration)),
      ),
      'duration': duration,
      'estimatedEnergy': energy,
      'estimatedCost': cost,
      'status': 'confirmed',
      'paymentStatus': 'pending',
      'slotIds': newIds,
      'createdAt': FieldValue.serverTimestamp(),
    });

    for (int i = 0; i < newIds.length; i++) {
      final slotStart =
          start.add(Duration(minutes: i * 30));

      transaction.set(slots.doc(newIds[i]), {
        'bookingId': newRef.id,
        'userId': uid,
        'chargerNumber': charger,
        'slotIndex': startSlot + i,
        'startTime': Timestamp.fromDate(slotStart),
        'endTime': Timestamp.fromDate(
          slotStart.add(const Duration(minutes: 30)),
        ),
      });
    }

    transaction.update(oldRef, {
      'status': 'cancelled',
      'cancelledAt': FieldValue.serverTimestamp(),
    });

    for (final id in oldIds) {
      transaction.delete(slots.doc(id));
    }
  });

  return newRef.id;
}

  Stream<QuerySnapshot<Map<String, dynamic>>> getMyBookings() {
    final user = _auth.currentUser;

    if (user == null) {
      throw const BookingException(
        'Please sign in first.',
      );
    }

    return _db
        .collection('users')
        .doc(user.uid)
        .collection('bookings')
        .orderBy('startTime', descending: true)
        .snapshots();
  }
}
