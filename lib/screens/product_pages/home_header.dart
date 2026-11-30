
import 'package:material_ui/material_ui.dart';

class HomeHeader extends StatelessWidget {
  final int productCount;

  const HomeHeader({
    super.key,
    required this.productCount,
  });

  static const Color primary = Color(0xFFFF5722);
  static const Color dark = Color(0xFF191919);

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'STEP INTO STYLE.',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w900,
                color: dark,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Find the perfect pair for every step.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 22),

            // PROMOTIONAL BANNER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: dark,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'FIND YOUR\nNEXT FAVORITE.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Fresh kicks. Timeless style.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),

                        const SizedBox(height: 14),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: primary,
                            borderRadius:
                                BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'EXPLORE COLLECTION',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Icon(
                    Icons.directions_run_rounded,
                    size: 85,
                    color: primary,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // SECTION TITLE
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Popular Sneakers',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: dark,
                  ),
                ),

                Text(
                  '$productCount Products',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 5),

            const Text(
              'Discover shoes picked just for you.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}
