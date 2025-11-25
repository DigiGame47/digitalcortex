import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../pages/inventory_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _authService = AuthService();

  String _selectedMain = 'Home';
  String _selectedSub = '';

  bool _ventasExpanded = true;
  bool _comprasExpanded = true;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isWide = size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFF070B1F), // fondo oscuro global
      body: SafeArea(
        child: Row(
          children: [
            // ================== MENÚ LATERAL ==================
            _SideMenu(
              selectedMain: _selectedMain,
              selectedSub: _selectedSub,
              ventasExpanded: _ventasExpanded,
              comprasExpanded: _comprasExpanded,
              onSelectMain: (value) {
                setState(() {
                  _selectedMain = value;
                  _selectedSub = '';
                });
              },
              onSelectSub: (main, sub) {
                setState(() {
                  _selectedMain = main;
                  _selectedSub = sub;
                });
              },
              onToggleVentas: () =>
                  setState(() => _ventasExpanded = !_ventasExpanded),
              onToggleCompras: () =>
                  setState(() => _comprasExpanded = !_comprasExpanded),
              onLogout: () async {
                await _authService.signOut();
              },
            ),

            // ================== CONTENIDO PRINCIPAL ==================
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF050816),
                ),
                child: Column(
                  children: [
                    _TopBar(isWide: isWide),
                    const SizedBox(height: 16),
                    Expanded(
                      child: _selectedMain == 'Inventario'
                          // ======== AQUÍ SE CARGA LA VISTA INVENTARIO ========
                          ? const InventoryPage()
                          // ======== DASHBOARD POR DEFECTO (HOME, ETC.) ========
                          : SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _selectedSub.isEmpty
                                        ? _selectedMain
                                        : '${_selectedMain} · $_selectedSub',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // ====== GRID PRINCIPAL DE TARJETAS ======
                                  LayoutBuilder(
                                    builder: (context, constraints) {
                                      int crossAxisCount = 2;
                                      if (constraints.maxWidth > 1200) {
                                        crossAxisCount = 3;
                                      } else if (constraints.maxWidth < 800) {
                                        crossAxisCount = 1;
                                      }

                                      return GridView(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: crossAxisCount,
                                          crossAxisSpacing: 16,
                                          mainAxisSpacing: 16,
                                          childAspectRatio: 1.6,
                                        ),
                                        children: const [
                                          _GradientCard(
                                            title: 'Ventas del mes',
                                            subtitle: '+18.5% vs mes anterior',
                                            value: r'$ 24,530',
                                            gradientColors: [
                                              Color(0xFFFB6A6A),
                                              Color(0xFFFBB26A),
                                            ],
                                          ),
                                          _SimpleCard(
                                            title: 'Pedidos abiertos',
                                            value: '42',
                                            footer:
                                                '8 pendientes de liquidación',
                                          ),
                                          _SimpleCard(
                                            title: 'Stock crítico',
                                            value: '17 ítems',
                                            footer: 'Revisa módulo Inventario',
                                          ),
                                        ],
                                      );
                                    },
                                  ),

                                  const SizedBox(height: 24),

                                  // ====== SEGUNDA FILA: GRAFICAS/LISTADOS MOCK ======
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: const [
                                      Expanded(
                                        flex: 2,
                                        child: _ChartPlaceholderCard(
                                          title: 'Evolución de ventas',
                                          subtitle:
                                              'Resumen diario de los últimos 30 días',
                                        ),
                                      ),
                                      SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          children: [
                                            _ListPlaceholderCard(
                                              title: 'Últimos pedidos',
                                              items: [
                                                'Pedido #1045 · 230.00',
                                                'Pedido #1044 · 180.50',
                                                'Pedido #1043 · 980.00',
                                                'Pedido #1042 · 42.99',
                                              ],
                                            ),
                                            SizedBox(height: 16),
                                            _ListPlaceholderCard(
                                              title: 'Alertas de inventario',
                                              items: [
                                                'AUD JBL Tune 510BT · 3 uds',
                                                'Skullcandy Crusher Evo · 2 uds',
                                                'JBL Endurance Race · 4 uds',
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===================== WIDGET: MENU LATERAL =====================

class _SideMenu extends StatelessWidget {
  final String selectedMain;
  final String selectedSub;
  final bool ventasExpanded;
  final bool comprasExpanded;
  final void Function(String) onSelectMain;
  final void Function(String main, String sub) onSelectSub;
  final VoidCallback onToggleVentas;
  final VoidCallback onToggleCompras;
  final VoidCallback onLogout;

  const _SideMenu({
    required this.selectedMain,
    required this.selectedSub,
    required this.ventasExpanded,
    required this.comprasExpanded,
    required this.onSelectMain,
    required this.onSelectSub,
    required this.onToggleVentas,
    required this.onToggleCompras,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: Color(0xFF060A1D),
      ),
      child: Column(
        children: [
          // Logo + usuario
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: const Color(0xFF2D5BFF),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.bubble_chart_outlined,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Digital Cortex',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Color(0xFF151A30), height: 1),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  _SideItem(
                    icon: Icons.home_outlined,
                    label: 'Home',
                    active: selectedMain == 'Home',
                    onTap: () => onSelectMain('Home'),
                  ),
                  const SizedBox(height: 8),

                  // ------ Ventas ------
                  _SectionHeader(
                    icon: Icons.shopping_cart_outlined,
                    label: 'Ventas',
                    expanded: ventasExpanded,
                    onTap: onToggleVentas,
                    active: selectedMain == 'Ventas',
                  ),
                  if (ventasExpanded) ...[
                    _SubItem(
                      label: 'Pedidos',
                      active:
                          selectedMain == 'Ventas' && selectedSub == 'Pedidos',
                      onTap: () => onSelectSub('Ventas', 'Pedidos'),
                    ),
                    _SubItem(
                      label: 'Liquidaciones',
                      active: selectedMain == 'Ventas' &&
                          selectedSub == 'Liquidaciones',
                      onTap: () => onSelectSub('Ventas', 'Liquidaciones'),
                    ),
                    _SubItem(
                      label: 'Devoluciones',
                      active: selectedMain == 'Ventas' &&
                          selectedSub == 'Devoluciones',
                      onTap: () => onSelectSub('Ventas', 'Devoluciones'),
                    ),
                  ],
                  const SizedBox(height: 8),

                  // ------ Compras ------
                  _SectionHeader(
                    icon: Icons.shopping_bag_outlined,
                    label: 'Compras',
                    expanded: comprasExpanded,
                    onTap: onToggleCompras,
                    active: selectedMain == 'Compras',
                  ),
                  if (comprasExpanded) ...[
                    _SubItem(
                      label: 'Resumen compras',
                      active: selectedMain == 'Compras' &&
                          selectedSub == 'Resumen compras',
                      onTap: () => onSelectSub('Compras', 'Resumen compras'),
                    ),
                    _SubItem(
                      label: 'Seguimiento compras',
                      active: selectedMain == 'Compras' &&
                          selectedSub == 'Seguimiento compras',
                      onTap: () =>
                          onSelectSub('Compras', 'Seguimiento compras'),
                    ),
                  ],
                  const SizedBox(height: 8),

                  _SideItem(
                    icon: Icons.inventory_2_outlined,
                    label: 'Inventario',
                    active: selectedMain == 'Inventario',
                    onTap: () => onSelectMain('Inventario'),
                  ),
                  const SizedBox(height: 8),
                  _SideItem(
                    icon: Icons.bar_chart_outlined,
                    label: 'Reportes',
                    active: selectedMain == 'Reportes',
                    onTap: () => onSelectMain('Reportes'),
                  ),
                  const SizedBox(height: 8),
                  _SideItem(
                    icon: Icons.settings_outlined,
                    label: 'Configuración',
                    active: selectedMain == 'Configuración',
                    onTap: () => onSelectMain('Configuración'),
                  ),
                ],
              ),
            ),
          ),

          // Logout
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: InkWell(
              onTap: onLogout,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF121831),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.logout, color: Colors.redAccent, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Cerrar sesión',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SideItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SideItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? Colors.white : const Color(0xFF7A88B7);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF1B2340) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool expanded;
  final VoidCallback onTap;
  final bool active;

  const _SectionHeader({
    required this.icon,
    required this.label,
    required this.expanded,
    required this.onTap,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? Colors.white : const Color(0xFF7A88B7);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF1B2340) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              expanded ? Icons.expand_less : Icons.expand_more,
              color: color,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class _SubItem extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SubItem({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? Colors.white : const Color(0xFF7A88B7);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.fromLTRB(32, 4, 16, 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF202847) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================= TOP BAR =======================

class _TopBar extends StatelessWidget {
  final bool isWide;

  const _TopBar({required this.isWide});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: [
          if (isWide)
            Expanded(
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF0D1024),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: const [
                    Icon(Icons.search, color: Color(0xFF7079B5), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Buscar…',
                      style: TextStyle(
                        color: Color(0xFF7079B5),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            const SizedBox.shrink(),
          if (isWide) const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0D1024),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      user?.email ?? 'Usuario',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Text(
                      'Cuenta verificada',
                      style: TextStyle(
                        color: Color(0xFF4CD964),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                const CircleAvatar(
                  radius: 18,
                  backgroundColor: Color(0xFF1C2340),
                  child: Icon(Icons.person, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ======================= TARJETAS =======================

class _GradientCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String value;
  final List<Color> gradientColors;

  const _GradientCard({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: gradientColors.last.withOpacity(0.4),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _SimpleCard extends StatelessWidget {
  final String title;
  final String value;
  final String footer;

  const _SimpleCard({
    required this.title,
    required this.value,
    required this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF11172D),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 18,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            footer,
            style: const TextStyle(
              color: Color(0xFF7A88B7),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartPlaceholderCard extends StatelessWidget {
  final String title;
  final String subtitle;

  const _ChartPlaceholderCard({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: const Color(0xFF11172D),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 18,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              color: Color(0xFF7A88B7),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF151C33),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Text(
                  '📊 Aquí irá la gráfica\n(placeholder)',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF7A88B7),
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ListPlaceholderCard extends StatelessWidget {
  final String title;
  final List<String> items;

  const _ListPlaceholderCard({
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF11172D),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 18,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ...items.map(
            (e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(Icons.circle, size: 6, color: Color(0xFF4CD964)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      e,
                      style: const TextStyle(
                        color: Color(0xFFCED3FF),
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
