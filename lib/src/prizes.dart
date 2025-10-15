import 'package:flutter/material.dart';
import 'package:kidia/src/splash_screen.dart';

class PricingPaywallPage extends StatelessWidget {
  const PricingPaywallPage({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = const Color(0xFF1556D6); // azul KIDIA
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FF),
      body: SafeArea(
        child: Column(
          children: [
            // Encabezado
            Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
              decoration: BoxDecoration(
                color: primary,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
                boxShadow: const [
                  BoxShadow(blurRadius: 20, color: Colors.black26, offset: Offset(0, 8)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 20,
                        backgroundImage: AssetImage("assets/icon/logo_app.png"),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: const Text(
                          '¡Desbloquea KIDIA!',
                          style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          softWrap: false,
                        ),
                      ),
                      const SizedBox(width: 10),
                      // (sin botón Restaurar)
                      IconButton(
                        onPressed: () {}, // no hace nada por ahora
                        icon: const Icon(Icons.info_outline, color: Colors.white70),
                        tooltip: 'Más información',
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'IA educativa, actividades personalizadas y soporte continuo.',
                    style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.3),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Tarjetas de planes
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                children: const [
                  _PlanCard(
                    titulo: 'Básico',
                    precio: '\$189.99 MXN',
                    periodo: '/mes/usuario',
                    bullets: [
                      'Acceso a IA básica',
                      'Hasta 5 asistentes virtuales',
                      'Soporte por email',
                    ],
                  ),
                  SizedBox(height: 14),
                  _PlanCard.destacado(
                    titulo: 'Profesional',
                    precio: '\$389.99 MXN',
                    periodo: '/mes/usuario',
                    bullets: [
                      'Todo en Básico, y más…',
                      'Funciones de accesibilidad',
                      'Analíticas básicas',
                      'Soporte prioritario',
                    ],
                    etiqueta: 'MÁS POPULAR',
                  ),
                  SizedBox(height: 14),
                  _PlanCard(
                    titulo: 'Avanzado',
                    precio: '\$789.99 MXN',
                    periodo: '/mes/usuario',
                    bullets: [
                      'Todo en Profesional, y más…',
                      'Asistentes ilimitados',
                      'IA generativa personalizada',
                      'Soporte 24/7',
                    ],
                  ),
                  SizedBox(height: 28),
                ],
              ),
            ),

            // CTA inferior
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {}, // estática
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Elegir plan',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const SplashScreen()),
                      );
                    }, // estática
                    child: const Text('Continuar con versión limitada'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String titulo;
  final String precio;
  final String periodo;
  final List<String> bullets;
  final bool esDestacado;
  final String? etiqueta;

  const _PlanCard({
    required this.titulo,
    required this.precio,
    required this.periodo,
    required this.bullets,
    this.esDestacado = false,
    this.etiqueta,
  });

  const _PlanCard.destacado({
    required this.titulo,
    required this.precio,
    required this.periodo,
    required this.bullets,
    this.etiqueta,
  }) : esDestacado = true;

  @override
  Widget build(BuildContext context) {
    final border = esDestacado ? const Color(0xFF1556D6) : const Color(0xFFE2E8F8);
    final chipBg = esDestacado ? const Color(0xFF1556D6) : Colors.black.withOpacity(0.06);

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border, width: esDestacado ? 2 : 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(esDestacado ? 0.12 : 0.06),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(precio, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(periodo, style: TextStyle(color: Colors.grey[600]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...bullets.map((b) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle, size: 18, color: Color(0xFF22C55E)),
                        const SizedBox(width: 8),
                        Expanded(child: Text(b, style: const TextStyle(fontSize: 14, height: 1.3))),
                      ],
                    ),
                  )),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {}, // estática
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Elegir Plan'),
                ),
              ),
            ],
          ),
        ),
        if (etiqueta != null)
          Positioned(
            right: 14,
            top: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: chipBg,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text(
                etiqueta!,
                style: TextStyle(
                  color: esDestacado ? Colors.white : Colors.black87,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
