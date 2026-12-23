import 'package:flutter/material.dart';
import '../../../core/widgets/motorcycle.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/glass_card.dart';

import '../controllers/garage_controller.dart';
import '../models/garage_models.dart';
import '../../../core/vehicle_intelligence/vehicle_intelligence_service.dart';

/// RiderMate 2.0 — Comprehensive Garage & Vehicle Management Dashboard Screen
class GarageDashboardScreen extends StatefulWidget {
  const GarageDashboardScreen({super.key});

  @override
  State<GarageDashboardScreen> createState() => _GarageDashboardScreenState();
}

class _GarageDashboardScreenState extends State<GarageDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GarageController>();
    final primaryVehicle = controller.primaryVehicle;

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.onSurfaceVariant),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.profile);
            }
          },
        ),
        title: Text(
          'Garage',
          style: AppTextStyles.headlineMd(color: AppColors.onSurface),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Handlebar button',
            onPressed: () => context.push('/safety/handlebar'),
            icon: const Icon(Icons.bluetooth),
          ),

          IconButton(
            icon: const Icon(
              Icons.add_circle_outline_rounded,
              color: AppColors.circuitOrange,
            ),
            onPressed: () => _showAddVehicleDialog(context),
            tooltip: 'Add Vehicle',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: AppColors.circuitOrange,
          labelColor: AppColors.circuitOrange,
          unselectedLabelColor: AppColors.onSurfaceVariant,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Vehicles'),
            Tab(text: 'Service'),
            Tab(text: 'Challans'),
          ],
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPrimaryVehicleTab(context, controller, primaryVehicle),
                _buildVehiclesListTab(context, controller),
                _buildServiceHistoryTab(context, controller),
                _buildChallansTab(context, controller),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrimaryVehicleTab(
    BuildContext context,
    GarageController controller,
    VehicleModel? vehicle,
  ) {
    if (vehicle == null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(22, 32, 22, 40),
        children: [
          const Motorcycle(),
          const SizedBox(height: 24),
          Text(
            'Your first vehicle',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Keep service dates, insurance and emissions records together.',
            style: TextStyle(
              fontSize: 16,
              height: 1.45,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.circuitOrange,
              foregroundColor: Colors.black,
            ),
            onPressed: () => _showAddVehicleDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Add vehicle'),
          ),
        ],
      );
    }
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.marginMobile,
        AppSpacing.md,
        AppSpacing.marginMobile,
        100,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            vehicle.brand,
            style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
          ),
          Text(
            vehicle.model,
            style: AppTextStyles.headlineLg(color: AppColors.onSurface),
          ),
          const SizedBox(height: 6),
          Text(
            [
              vehicle.year.toString(),
              if (vehicle.engineCc > 0) '${vehicle.engineCc} cc',
              if (vehicle.registrationNumber.isNotEmpty)
                vehicle.maskedRegistrationNumber,
            ].join('  ·  '),
            style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Odometer',
                  style: TextStyle(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                Text(
                  '${vehicle.odometerKm.toStringAsFixed(0)} km',
                  style: AppTextStyles.headlineMd(color: AppColors.onSurface),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _showUpdateOdometerDialog(context, vehicle),
                  icon: const Icon(Icons.speed),
                  label: const Text('Update odometer'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _buildSectionHeader('Maintenance'),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(
              Icons.build_outlined,
              color: AppColors.onSurfaceVariant,
            ),
            title: Text(
              vehicle.lastServiceDate == null
                  ? 'No service recorded'
                  : vehicle.isServiceDue
                  ? 'Service due'
                  : 'Next service',
              style: AppTextStyles.bodyMd(color: AppColors.onSurface),
            ),
            subtitle: Text(
              vehicle.lastServiceDate == null
                  ? 'Log a service to track your interval.'
                  : '${vehicle.nextServiceDate?.toLocal().toString().split(" ").first ?? "Date not set"} · ${vehicle.serviceKmRemaining.clamp(0, double.infinity).toStringAsFixed(0)} km remaining',
              style: AppTextStyles.bodySm(color: AppColors.onSurfaceVariant),
            ),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.circuitOrange,
              foregroundColor: Colors.black,
            ),
            onPressed: () => _showAddServiceRecordDialog(context, vehicle),
            icon: const Icon(Icons.add),
            label: const Text('Log service'),
          ),
          const SizedBox(height: 20),
          _buildSectionHeader('Documents'),
          for (final insurance in [true, false])
            ListTile(
              title: Text(
                insurance ? 'Insurance expiry' : 'Pollution certificate expiry',
              ),
              subtitle: Text(
                (insurance ? vehicle.insuranceExpiry : vehicle.pucExpiry)
                        ?.toLocal()
                        .toString()
                        .split(' ')
                        .first ??
                    'Not recorded',
              ),
              trailing: const Icon(Icons.edit_calendar),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  firstDate: DateTime(1990),
                  lastDate: DateTime(2100),
                  initialDate: DateTime.now(),
                );
                if (date == null ||
                    !context.mounted ||
                    controller.primaryVehicle?.id != vehicle.id) {
                  return;
                }
                await controller.saveVehicle(
                  insurance
                      ? vehicle.copyWith(insuranceExpiry: date)
                      : vehicle.copyWith(pucExpiry: date),
                );
              },
            ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(
              Icons.gavel_outlined,
              color: AppColors.onSurfaceVariant,
            ),
            title: const Text(
              'Check challans',
              style: TextStyle(color: AppColors.onSurface),
            ),
            onTap: () => _showChallanDialog(context),
          ),
        ],
      ),
    );
  }

  Widget _buildVehiclesListTab(
    BuildContext context,
    GarageController controller,
  ) {
    final vehicles = controller.vehicles;

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.marginMobile),
      itemCount: vehicles.length,
      separatorBuilder: (context, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final v = vehicles[index];
        final isPrimary = v.id == controller.primaryVehicle?.id;
        return GlassCard(
          child: ListTile(
            leading: Icon(
              Icons.two_wheeler_rounded,
              color: isPrimary
                  ? AppColors.circuitOrange
                  : AppColors.onSurfaceVariant,
              size: 32,
            ),
            title: Text(
              '${v.brand} ${v.model}',
              style: AppTextStyles.headlineSm(),
            ),
            subtitle: Text(
              'Odometer: ${v.odometerKm.toStringAsFixed(0)} km • ${v.maskedRegistrationNumber}',
              style: AppTextStyles.caption(color: AppColors.onSurfaceVariant),
            ),
            trailing: isPrimary
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.circuitOrange.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.circuitOrange),
                    ),
                    child: const Text(
                      'PRIMARY',
                      style: TextStyle(
                        color: AppColors.circuitOrange,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : TextButton(
                    onPressed: () => controller.setPrimaryVehicle(v.id),
                    child: const Text(
                      'Make Primary',
                      style: TextStyle(color: AppColors.circuitOrange),
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildServiceHistoryTab(
    BuildContext context,
    GarageController controller,
  ) {
    final history = controller.serviceHistory;

    if (history.isEmpty) {
      return Center(
        child: Text(
          'No service records logged for this vehicle.',
          style: AppTextStyles.bodySm(color: AppColors.onSurfaceVariant),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.marginMobile),
      itemCount: history.length,
      separatorBuilder: (context, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final item = history[index];
        return GlassCard(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: AppColors.circuitOrange,
              child: Icon(Icons.build, color: Colors.white, size: 20),
            ),
            title: Text(
              item.serviceType,
              style: AppTextStyles.bodyMd(color: AppColors.onSurface),
            ),
            subtitle: Text(
              item.workshopName.trim().isEmpty
                  ? 'Odo: ${item.odometer.toStringAsFixed(0)} km'
                  : 'Odo: ${item.odometer.toStringAsFixed(0)} km • ${item.workshopName.trim()}',
              style: AppTextStyles.caption(color: AppColors.onSurfaceVariant),
            ),
            trailing: Text(
              'INR ${item.cost.toStringAsFixed(0)}',
              style: AppTextStyles.statLabel(color: Colors.greenAccent),
            ),
          ),
        );
      },
    );
  }

  Widget _buildChallansTab(BuildContext context, GarageController controller) {
    final challans = controller.challans;

    if (challans.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.marginMobile),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.gavel_rounded,
                size: 64,
                color: AppColors.onSurfaceVariant,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'No pending challans',
                style: AppTextStyles.headlineSm(color: AppColors.onSurface),
              ),
              const SizedBox(height: 6),
              Text(
                'You have no active challans logged for this vehicle.',
                style: AppTextStyles.bodySm(color: AppColors.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.marginMobile),
      itemCount: challans.length,
      separatorBuilder: (context, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final challan = challans[index];
        final isPending = challan.status.toLowerCase() == 'pending';
        return GlassCard(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isPending
                  ? Colors.redAccent
                  : Colors.greenAccent,
              child: const Icon(
                Icons.receipt_long_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            title: Text(
              challan.offense.isNotEmpty
                  ? challan.offense
                  : 'Traffic Violation',
              style: AppTextStyles.bodyMd(color: AppColors.onSurface),
            ),
            subtitle: Text(
              '${challan.challanNumber}\nDate: ${challan.date.toString().substring(0, 10)}',
              style: AppTextStyles.caption(color: AppColors.onSurfaceVariant),
            ),
            isThreeLine: true,
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${challan.amount.toStringAsFixed(0)}',
                  style: AppTextStyles.statLabel(
                    color: isPending ? Colors.redAccent : Colors.greenAccent,
                  ),
                ),
                Text(
                  challan.status.toUpperCase(),
                  style: AppTextStyles.caption(
                    color: isPending ? Colors.redAccent : Colors.greenAccent,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Text(
        title,
        style: AppTextStyles.labelCapsSm(color: AppColors.onSurfaceVariant),
      ),
    );
  }

  void _showAddVehicleDialog(BuildContext context) {
    final brandCtrl = TextEditingController();
    final modelCtrl = TextEditingController();
    final regCtrl = TextEditingController();
    final odoCtrl = TextEditingController();
    final yearCtrl = TextEditingController();
    int detectedCc = 0;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
        backgroundColor: const Color(0xFF1C1C1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Add vehicle',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: StatefulBuilder(
          builder: (context, setStateBuilder) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Authorized API Warning Banner
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.circuitOrange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.circuitOrange.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.two_wheeler,
                        color: AppColors.circuitOrange,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Enter your own details or select a model from the local catalogue.',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: regCtrl,
                  textCapitalization: TextCapitalization.characters,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Registration',
                    hintText: 'Optional',
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.circuitOrange,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.search, size: 16, color: Colors.white),
                  label: const Text(
                    'Lookup',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () async {
                    final service = VehicleIntelligenceService();
                    final cleanReg = regCtrl.text.trim().toUpperCase();
                    if (cleanReg.isNotEmpty) {
                      final data = await service.lookupVehicle(cleanReg);
                      if (data != null) {
                        setStateBuilder(() {
                          regCtrl.text = cleanReg;
                          brandCtrl.text = data.brand;
                          modelCtrl.text = data.modelName;
                          detectedCc = data.engineCc;
                        });
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Found: ${data.makerModel} (${data.engineCc} cc) • ${data.source}',
                              ),
                              backgroundColor: Colors.green.shade800,
                            ),
                          );
                        }
                      } else {
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Registration lookup unavailable. Enter vehicle details manually.',
                              ),
                            ),
                          );
                        }
                      }
                    } else {
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Please enter a registration plate number.',
                            ),
                          ),
                        );
                      }
                    }
                  },
                ),
                const SizedBox(height: 12),

                // Popular Brand Selector Chips
                const Text(
                  'Quick Select Brand:',
                  style: TextStyle(color: Colors.white60, fontSize: 11),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: VehicleIntelligenceService.popularBrands.map((
                      brandName,
                    ) {
                      final isSelected =
                          brandCtrl.text.toLowerCase() ==
                          brandName.toLowerCase();
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          selected: isSelected,
                          label: Text(
                            brandName,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected ? Colors.white : Colors.white70,
                            ),
                          ),
                          backgroundColor: Colors.white10,
                          selectedColor: AppColors.circuitOrange,
                          checkmarkColor: Colors.white,
                          onSelected: (selected) {
                            setStateBuilder(() {
                              brandCtrl.text = brandName;
                              final models =
                                  VehicleIntelligenceService.getModelsForBrand(
                                    brandName,
                                  );
                              if (models.isNotEmpty) {
                                modelCtrl.text = models.first.model;
                                detectedCc = models.first.engineCc;
                              }
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),

                // Matching Models Chips
                if (brandCtrl.text.isNotEmpty) ...[
                  const Text(
                    'Popular Models:',
                    style: TextStyle(color: Colors.white60, fontSize: 11),
                  ),
                  const SizedBox(height: 6),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children:
                          VehicleIntelligenceService.getModelsForBrand(
                            brandCtrl.text,
                          ).map((spec) {
                            final isSelected =
                                modelCtrl.text.toLowerCase() ==
                                spec.model.toLowerCase();
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ActionChip(
                                backgroundColor: isSelected
                                    ? AppColors.circuitOrange.withValues(
                                        alpha: 0.3,
                                      )
                                    : Colors.white10,
                                side: BorderSide(
                                  color: isSelected
                                      ? AppColors.circuitOrange
                                      : Colors.white24,
                                ),
                                label: Text(
                                  '${spec.model} (${spec.engineCc} cc)',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isSelected
                                        ? AppColors.circuitOrange
                                        : Colors.white,
                                  ),
                                ),
                                onPressed: () {
                                  setStateBuilder(() {
                                    modelCtrl.text = spec.model;
                                    detectedCc = spec.engineCc;
                                  });
                                },
                              ),
                            );
                          }).toList(),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],

                TextField(
                  controller: brandCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Brand',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),
                TextField(
                  controller: modelCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Model',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),
                TextField(
                  controller: yearCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Model year'),
                ),
                TextField(
                  controller: odoCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Odometer (km)',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white54),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.circuitOrange,
            ),
            onPressed: () {
              final brand = brandCtrl.text.trim();
              final model = modelCtrl.text.trim();
              final year = int.tryParse(yearCtrl.text.trim());
              final odo = double.tryParse(odoCtrl.text.trim());
              if (brand.isEmpty ||
                  model.isEmpty ||
                  year == null ||
                  year < 1900 ||
                  year > DateTime.now().year + 1 ||
                  odo == null ||
                  !odo.isFinite ||
                  odo < 0) {
                final issues = [
                  if (brand.isEmpty) 'Enter the brand.',
                  if (model.isEmpty) 'Enter the model.',
                  if (year == null ||
                      year < 1900 ||
                      year > DateTime.now().year + 1)
                    'Enter a model year from 1900 to ${DateTime.now().year + 1}.',
                  if (odo == null || !odo.isFinite || odo < 0)
                    'Enter an odometer reading of 0 km or more.',
                ];
                showDialog<void>(
                  context: ctx,
                  builder: (alert) => AlertDialog(
                    scrollable: true,
                    title: const Text('Check vehicle details'),
                    content: Text(issues.join('\n\n')),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(alert),
                        child: const Text('Edit'),
                      ),
                    ],
                  ),
                );
                return;
              }
              int finalCc = detectedCc;
              final matchingSpec = VehicleIntelligenceService.catalogue
                  .firstWhere(
                    (s) =>
                        s.brand.toLowerCase() == brand.toLowerCase() &&
                        s.model.toLowerCase() == model.toLowerCase(),
                    orElse: () => MotorcycleSpec(
                      brand: brand,
                      model: model,
                      engineCc: detectedCc,
                    ),
                  );
              finalCc = matchingSpec.engineCc;

              final newVehicle = VehicleModel(
                id: 'veh_${DateTime.now().millisecondsSinceEpoch}',
                userId: '',
                brand: brand,
                model: model,
                engineCc: finalCc,
                year: year,
                registrationNumber: regCtrl.text.trim().toUpperCase(),
                odometerKm: odo,
                isPrimary: true,
              );
              context.read<GarageController>().saveVehicle(newVehicle);
              Navigator.of(ctx).pop();
            },
            child: const Text(
              'Save vehicle',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddServiceRecordDialog(BuildContext context, VehicleModel vehicle) {
    final typeCtrl = TextEditingController(text: 'General Service');
    final odoCtrl = TextEditingController(
      text: vehicle.odometerKm.toStringAsFixed(0),
    );
    final costCtrl = TextEditingController();
    final workshopCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
        scrollable: true,
        backgroundColor: const Color(0xFF1C1C1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Log service',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: typeCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Service Type',
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),
            TextField(
              controller: odoCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Odometer (km)',
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),
            TextField(
              controller: costCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Cost (₹)',
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),
            TextField(
              controller: workshopCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Workshop / Mechanic',
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white54),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.circuitOrange,
            ),
            onPressed: () {
              final odo = double.tryParse(odoCtrl.text.trim());
              final price = double.tryParse(costCtrl.text.trim());
              if (typeCtrl.text.trim().isEmpty ||
                  odo == null ||
                  !odo.isFinite ||
                  odo < vehicle.odometerKm ||
                  price == null ||
                  !price.isFinite ||
                  price < 0) {
                showDialog<void>(
                  context: ctx,
                  builder: (alert) => AlertDialog(
                    title: const Text('Check service details'),
                    content: const Text(
                      'Enter a service type, a current odometer reading and a cost of zero or more.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(alert),
                        child: const Text('Edit'),
                      ),
                    ],
                  ),
                );
                return;
              }
              final rec = MaintenanceRecord(
                id: 'maint_${DateTime.now().millisecondsSinceEpoch}',
                vehicleId: vehicle.id,
                userId: '',
                serviceType: typeCtrl.text.trim(),
                date: DateTime.now(),
                odometer: odo,
                cost: price,
                workshopName: workshopCtrl.text.trim(),
                createdAt: DateTime.now(),
              );
              context.read<GarageController>().addMaintenanceRecord(rec);
              Navigator.of(ctx).pop();
            },
            child: const Text(
              'Save service',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showUpdateOdometerDialog(BuildContext context, VehicleModel vehicle) {
    final odoCtrl = TextEditingController(
      text: vehicle.odometerKm.toStringAsFixed(0),
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
        backgroundColor: const Color(0xFF1C1C1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Update Vehicle Odometer',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: odoCtrl,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'New Odometer (km)',
            labelStyle: TextStyle(color: Colors.white70),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white54),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.circuitOrange,
            ),
            onPressed: () {
              final newOdo = double.tryParse(odoCtrl.text.trim());
              if (newOdo == null ||
                  !newOdo.isFinite ||
                  newOdo < vehicle.odometerKm) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Enter a valid reading at least as high as the last one.',
                    ),
                  ),
                );
                return;
              }
              final updated = vehicle.copyWith(odometerKm: newOdo);
              context.read<GarageController>().saveVehicle(updated);
              Navigator.of(ctx).pop();
            },
            child: const Text('Update', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showChallanDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
        backgroundColor: const Color(0xFF1C1C1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Traffic Challan Status',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Automatic government challan lookup is currently unavailable without an official API key.\n\nPlease visit the official Parivahan e-Challan portal to check pending challans safely.',
          style: TextStyle(color: Colors.white70, height: 1.4),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.circuitOrange,
            ),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
