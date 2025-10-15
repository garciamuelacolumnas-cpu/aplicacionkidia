import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/palette.dart';

class WhoWeArePage extends StatefulWidget {
  const WhoWeArePage({super.key});

  @override
  State<WhoWeArePage> createState() => _WhoWeArePageState();
}

class _WhoWeArePageState extends State<WhoWeArePage> {
  final _Profile _director = const _Profile(
    name: 'Guillermo García Muela',
    role: 'Director General',
    photo: 'assets/images/integrants/garciamuela.jpeg',
    bio: 'garciamuela2016@gmail.com',
  );
  final List<_Profile> _team = [
    _Profile(
      name: 'Víctor Eduardo Acosta Villalón',
      role: 'Student',
      photo: 'assets/images/integrants/tsu_victor_acosta.jpg',
      bio: 'project_lead'.tr(),
    ),
    _Profile(
      name: 'Luis Jerónimo Loera Moreno',
      role: 'Student',
      photo: 'assets/images/integrants/tsu_luis_jeronimo.jpg',
      bio: 'ai_developer'.tr(),
    ),
    /*_Profile(
      name: 'PhD. Diego Arturo Soto Monterrubio',
      role: 'Advisor',
      photo: 'assets/images/integrants/dr_diego_soto.jpg',
      bio: 'project_advisor'.tr(),
    ),
    _Profile(
      name: 'Mr. José Antonio Rodríguez Ahumada',
      role: 'Advisor',
      photo: 'assets/images/integrants/mr_antonio_ahumada.jpg',
      bio: 'project_advisor'.tr(),
    ),
    */
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('who_we_are'.tr()),
        backgroundColor: Palette.primaryColor,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // HEADER CARD
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // LEFT 1/3: solid KIDIA color with logo centered
                  Expanded(
                    flex: 2,
                    child: Container(
                      height: 210,
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Palette.primaryColor,
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(16),
                        ),
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/images/logo/kidia_logo2.png',
                          height: 100,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),

                  // RIGHT 2/3: description on white background
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        'kidia_description'.tr(),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[800],
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // STUDENTS SECTION
            Text(
              'members'.tr(),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            // NEW: Director destacado a ancho completo
            _FeaturedDirectorCard(profile: _director),
            const SizedBox(height: 24),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _team.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.77,
              ),
              itemBuilder: (context, i) => _ProfileCard(profile: _team[i]),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedDirectorCard extends StatelessWidget {
  final _Profile profile;
  const _FeaturedDirectorCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Foto a ancho completo
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.asset(
                profile.photo,
                width: double.infinity,
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),
            ),
            // Degradado para legibilidad
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.55),
                    ],
                  ),
                ),
              ),
            ),
            // Texto
            Positioned(
              left: 16,
              right: 16,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    profile.role,
                    style: TextStyle(
                      color: Palette.primaryColor.shade100,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}


class _ProfileCard extends StatelessWidget {
  final _Profile profile;
  const _ProfileCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child:
          Stack(
            children: [
              AspectRatio(
                  aspectRatio: 9 / 12,
                  child: Image.asset(
                    profile.photo,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.55),
                        ],
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      profile.name,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        profile.bio,
                        style: TextStyle(
                          color: Palette.primaryColor.shade100,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
      ),
    );
  }
}

class _Profile {
  final String name;
  final String role;
  final String photo;
  final String bio;
  const _Profile({
    required this.name,
    required this.role,
    required this.photo,
    required this.bio,
  });
}
