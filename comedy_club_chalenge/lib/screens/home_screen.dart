import 'package:flutter/material.dart';

import '../data/comedy_event_data.dart';
import '../widgets/club_header.dart';
import '../widgets/club_hero_section.dart';
import '../widgets/event_card.dart';
import '../widgets/gallery_item.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF12121B),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // CLUB HEADER
                const ClubHeader(),

                const SizedBox(height: 24),

                // CLUB HERO SECTION
                const ClubHeroSection(imageUrl: clubImageUrl),

                const SizedBox(height: 32),

                // UPCOMING SHOWS TITLE
                const Text(
                  'Upcoming Shows',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 16),

                // UPCOMING SHOWS LIST
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: comedyEventData.length,
                  separatorBuilder: (context, index) {
                    return const SizedBox(height: 14);
                  },
                  itemBuilder: (context, index) {
                    return EventCard(event: comedyEventData[index]);
                  },
                ),

                const SizedBox(height: 32),

                // GALLERY TITLE
                const Text(
                  'Past Events Gallery',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 16),

                // HORIZONTAL GALLERY
                SizedBox(
                  height: 135,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: pastEventImages.length,
                    separatorBuilder: (context, index) {
                      return const SizedBox(width: 12);
                    },
                    itemBuilder: (context, index) {
                      return GalleryItem(imageUrl: pastEventImages[index]);
                    },
                  ),
                ),

                const SizedBox(height: 30),

                // FOOTER
                const Center(
                  child: Text(
                    'Laugh more, worry less!',
                    style: TextStyle(color: Color(0xFFB8B4C5), fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
