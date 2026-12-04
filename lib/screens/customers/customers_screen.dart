import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/customer_model.dart';
import '../../services/customer_service.dart';
import '../../utils/constants.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/customer_card.dart';
import 'customer_edit_sheet.dart';
import 'customer_profile_screen.dart';
import 'customer_registration_screen.dart';

/// Searchable and filterable customer directory styled to match the Studio Indhu UI.
class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final TextEditingController _searchController = TextEditingController();
  CustomerFilter _filter = CustomerFilter.all;
  CustomerSort _sort = CustomerSort.newest;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AtelierScope.of(context);
    final results = controller.customerService.searchAndFilter(
      query: _searchController.text,
      filter: _filter,
      sort: _sort,
    );

    return Scaffold(
      backgroundColor: AppColors.softLavender,
      body: Stack(
        children: [
          // Soft warm golden glow behind top-right action cluster
          Positioned(
            top: -54,
            right: -46,
            width: 240,
            height: 190,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      const Color(0x47FFE29A),
                      const Color(0x18FFEAB8),
                      AppColors.softLavender.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Soft lavender organic wave sweeping above the bottom navigation dock
          if (results.isEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 180,
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _BottomLavenderWavePainter(),
                ),
              ),
            ),

          SafeArea(
            bottom: false,
            child: ResponsivePageBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _CustomersHeader(
                          sort: _sort,
                          onSortSelected: (value) =>
                              setState(() => _sort = value),
                          onAddTap: () => _openRegistration(context),
                        ),
                        const SizedBox(height: 16),
                        _CustomersSearchPill(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          onClear: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        ),
                        const SizedBox(height: 12),
                        _CustomerFilterDropdown(
                          selected: _filter,
                          onSelected: (value) =>
                              setState(() => _filter = value),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: results.isEmpty
                        ? _CustomersEmptyState(
                            onRegisterTap: () => _openRegistration(context),
                          )
                        : LayoutBuilder(
                            builder: (context, constraints) {
                              final isTablet = constraints.maxWidth >=
                                  AppConstants.tabletBreakpoint;
                              if (!isTablet) {
                                return ListView.separated(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    6,
                                    16,
                                    108,
                                  ),
                                  itemCount: results.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (_, idx) =>
                                      _buildCard(context, results[idx]),
                                );
                              }
                              return GridView.builder(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 6, 16, 24),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                  mainAxisExtent: 278,
                                ),
                                itemCount: results.length,
                                itemBuilder: (_, idx) =>
                                    _buildCard(context, results[idx]),
                              );
                            },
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

  Widget _buildCard(BuildContext context, CustomerModel customer) {
    return CustomerCard(
      customer: customer,
      onView: () => _openProfile(context, customer.customerId, initialTab: 0),
      onEdit: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => CustomerEditSheet(customer: customer),
        ),
      ),
    );
  }

  void _openProfile(
    BuildContext context,
    String customerId, {
    int initialTab = 0,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CustomerProfileScreen(
          customerId: customerId,
          initialTabIndex: initialTab,
        ),
      ),
    );
  }

  void _openRegistration(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const CustomerRegistrationScreen(),
      ),
    );
  }
}

class _CustomersHeader extends StatelessWidget {
  final CustomerSort sort;
  final ValueChanged<CustomerSort> onSortSelected;
  final VoidCallback onAddTap;

  const _CustomersHeader({
    required this.sort,
    required this.onSortSelected,
    required this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFFD54F),
                Color(0xFFF5A912),
              ],
            ),
          ),
        ),
        const SizedBox(width: 9),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Customers',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.obsidianDark,
                  letterSpacing: -0.4,
                  height: 1.1,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Manage and explore your customers.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.subtleText,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        PopupMenuButton<CustomerSort>(
          tooltip: 'Sort customers',
          initialValue: sort,
          onSelected: onSortSelected,
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: CustomerSort.newest,
              child: Text('Newest Registered'),
            ),
            PopupMenuItem(
              value: CustomerSort.nameAsc,
              child: Text('Name (A–Z)'),
            ),
            PopupMenuItem(
              value: CustomerSort.latestOrder,
              child: Text('Latest Order Date'),
            ),
          ],
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: const Color(0xFFECE6F6)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0E141322),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.filter_alt_outlined,
              size: 19,
              color: AppColors.obsidianDark,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onAddTap,
            borderRadius: BorderRadius.circular(999),
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.brightPurple,
                    AppColors.royalPurple,
                  ],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x367C2AE8),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, size: 17, color: Colors.white),
                  SizedBox(width: 4),
                  Text(
                    'Add',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CustomersSearchPill extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _CustomersSearchPill({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFECE6F6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0B141322),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(
          fontSize: 13.5,
          color: AppColors.obsidianDark,
        ),
        decoration: InputDecoration(
          hintText: 'Search by name, CUS-ID, or phone number...',
          hintStyle: const TextStyle(
            fontSize: 13,
            color: AppColors.subtleText,
          ),
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 14, right: 8),
            child: Icon(
              Icons.search_rounded,
              size: 20,
              color: AppColors.royalPurple,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 42,
            minHeight: 42,
          ),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  onPressed: onClear,
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.subtleText,
                  ),
                )
              : null,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 13,
          ),
        ),
      ),
    );
  }
}

class _CustomerFilterDropdown extends StatelessWidget {
  final CustomerFilter selected;
  final ValueChanged<CustomerFilter> onSelected;

  const _CustomerFilterDropdown({
    required this.selected,
    required this.onSelected,
  });

  IconData _iconFor(CustomerFilter filter) {
    switch (filter) {
      case CustomerFilter.all:
        return Icons.groups_outlined;
      case CustomerFilter.recent:
        return Icons.access_time_rounded;
      case CustomerFilter.active:
        return Icons.star_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<CustomerFilter>(
      initialValue: selected,
      tooltip: 'Filter customers',
      onSelected: onSelected,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      itemBuilder: (_) => [
        for (final filter in CustomerFilter.values)
          PopupMenuItem<CustomerFilter>(
            value: filter,
            child: Row(
              children: [
                Icon(
                  _iconFor(filter),
                  size: 17,
                  color: filter == selected
                      ? AppColors.royalPurple
                      : AppColors.obsidianDark,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    filter.label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: filter == selected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: filter == selected
                          ? AppColors.royalPurple
                          : AppColors.obsidianDark,
                    ),
                  ),
                ),
                if (filter == selected)
                  const Icon(
                    Icons.check_rounded,
                    size: 17,
                    color: AppColors.royalPurple,
                  ),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFECE6F6)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0B141322),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              _iconFor(selected),
              size: 17,
              color: AppColors.royalPurple,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                selected.label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.obsidianDark,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 19,
              color: AppColors.mutedCharcoal,
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomersEmptyState extends StatelessWidget {
  final VoidCallback onRegisterTap;

  const _CustomersEmptyState({required this.onRegisterTap});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 460;
        final illustrationH = compact ? 168.0 : 210.0;
        final backdropSize = compact ? 142.0 : 176.0;

        return SizedBox(
          width: double.infinity,
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                24,
                compact ? 8 : 18,
                24,
                104,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 122).clamp(0.0, 620.0),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 248,
                  height: illustrationH,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      // Warm cream circular backdrop matching reference
                      Positioned(
                        top: compact ? 14 : 20,
                        left: 24,
                        child: Container(
                          width: backdropSize,
                          height: backdropSize,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                Color(0xFFFFF3D4),
                                Color(0xFFFFF8E8),
                                Color(0x00FFFBF0),
                              ],
                              stops: [0.0, 0.72, 1.0],
                            ),
                          ),
                        ),
                      ),
                      // Golden 3-ray sparkle lines at top-right of mannequin head
                      Positioned(
                        top: compact ? 8 : 14,
                        right: 36,
                        width: 34,
                        height: 30,
                        child: CustomPaint(
                          painter: _GoldenSparklesPainter(),
                        ),
                      ),
                      // User-provided mannequin, fabric & spool illustration
                      Image.asset(
                        'assets/images/customers_empty_illustration.png',
                        height: illustrationH,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: compact ? 14 : 20),
                const Text(
                  'No matching customers',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.obsidianDark,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Try changing the search query or register\na new customer.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.subtleText,
                  ),
                ),
                SizedBox(height: compact ? 18 : 24),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onRegisterTap,
                    borderRadius: BorderRadius.circular(999),
                    child: Ink(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 15,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        gradient: const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            AppColors.brightPurple,
                            AppColors.royalPurple,
                          ],
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x3D7C2AE8),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.person_add_alt_1_outlined,
                            size: 19,
                            color: Colors.white,
                          ),
                          SizedBox(width: 9),
                          Text(
                            'Register Customer',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: -0.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
      },
    );
  }
}

class _GoldenSparklesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF7B500)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width * 0.14, size.height * 0.42),
      Offset(size.width * 0.34, size.height * 0.08),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.30, size.height * 0.66),
      Offset(size.width * 0.80, size.height * 0.30),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.36, size.height * 0.88),
      Offset(size.width * 0.82, size.height * 0.84),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BottomLavenderWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(0, h * 0.42)
      ..cubicTo(
        w * 0.28,
        h * 0.56,
        w * 0.58,
        h * 0.16,
        w,
        h * 0.06,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0x52D8BFFB),
          Color(0x2AEADBFB),
          Color(0x00FBF9FE),
        ],
        stops: [0.0, 0.55, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
