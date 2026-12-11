

import 'package:comedy_club_chalenge/models/comedy_event.dart';

final List<ComedyEvent> comedyEventData = [
  ComedyEvent(
    title: 'Friday Night Live',
    price: '₺350',
    description:
        'Enjoy a hilarious Friday night with talented '
        'stand-up comedians and unforgettable jokes.',
    date: DateTime(2026, 12, 4, 20, 00),
    imageUrl:
        'https://images.unsplash.com/photo-1524368535928-5b5e00ddc76b?w=600',
  ),
  ComedyEvent(
    title: 'Comedy Weekend',
    price: '₺450',
    description:
        'A special weekend full of laughter, comedy '
        'performances and great entertainment.',
    date: DateTime(2026, 12, 5, 21, 00),
    imageUrl:
        'https://images.unsplash.com/photo-1492684223066-81342ee5ff30?w=600',
  ),
  ComedyEvent(
    title: 'Open Mic Night',
    price: '₺200',
    description:
        'Discover new comedians as they take the stage '
        'and share their funniest stories.',
    date: DateTime(2026, 12, 11, 19, 30),
    imageUrl:
        'https://images.unsplash.com/photo-1501386761578-eac5c94b800a?w=600',
  ),
];

const String clubImageUrl =
    'https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=1200';

const List<String> pastEventImages = [
  'https://images.unsplash.com/photo-1459749411175-04bf5292ceea?w=500',
  'https://images.unsplash.com/photo-1492684223066-81342ee5ff30?w=500',
  'https://images.unsplash.com/photo-1501386761578-eac5c94b800a?w=500',
];
