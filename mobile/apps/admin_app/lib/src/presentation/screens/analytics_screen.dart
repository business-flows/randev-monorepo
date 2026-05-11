import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_ui/randev_ui.dart';
import 'package:fl_chart/fl_chart.dart';
import '../controllers/admin_dashboard_controller.dart';
import 'widgets/admin_nav_drawer.dart';

/// Platform-wide analytics screen
class AnalyticsScreen extends GetView<AdminDashboardController> {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadDashboard();
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('Platform Analytics', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
      drawer: const AdminNavDrawer(selectedIndex: 4),
      body: RefreshIndicator(
        onRefresh: controller.refresh,
        child: Obx(() {
          if (controller.isLoading.value) {
            return const SkeletonList(itemCount: 4, itemHeight: 120);
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildKpiSection(),
                const SizedBox(height: 24),
                _buildGrowthCharts(),
                const SizedBox(height: 24),
                _buildDistributionSection(),
                const SizedBox(height: 32),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildKpiSection() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.8,
      children: [
        _KpiCard(
          label: 'Total Revenue',
          value: '\$${controller.platformRevenue.toStringAsFixed(0)}',
          change: '+12%',
          isPositive: true,
          icon: Icons.attach_money,
          color: Colors.green.shade600,
        ),
        _KpiCard(
          label: 'Total Bookings',
          value: '${controller.totalBookings}',
          change: '+8%',
          isPositive: true,
          icon: Icons.calendar_today,
          color: Colors.blue.shade600,
        ),
        _KpiCard(
          label: 'Active Users',
          value: '${controller.totalUsers}',
          change: '+23%',
          isPositive: true,
          icon: Icons.people,
          color: Colors.purple.shade600,
        ),
        _KpiCard(
          label: 'Businesses',
          value: '${controller.totalBusinesses}',
          change: '+5%',
          isPositive: true,
          icon: Icons.store,
          color: Colors.orange.shade600,
        ),
      ],
    );
  }

  Widget _buildGrowthCharts() {
    return AppCard.elevated(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Revenue & Bookings Growth',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 240,
            child: controller.revenueSpots.isEmpty
                ? _buildEmptyChart()
                : LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (value) =>
                            FlLine(color: Colors.grey.shade200, strokeWidth: 1),
                      ),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            getTitlesWidget: (value, _) => Text(
                              '\$${value.toInt()}',
                              style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey.shade600),
                            ),
                          ),
                        ),
                        bottomTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: controller.revenueSpots,
                          isCurved: true,
                          color: Colors.green.shade600,
                          barWidth: 3,
                          belowBarData: BarAreaData(
                            show: true,
                            color: Colors.green.shade600.withOpacity(0.1),
                          ),
                          dotData: const FlDotData(show: false),
                        ),
                        LineChartBarData(
                          spots: controller.bookingSpots.map((s) => FlSpot(s.x, s.y * 10)).toList(),
                          isCurved: true,
                          color: Theme.of(Get.context!).colorScheme.primary,
                          barWidth: 3,
                          belowBarData: BarAreaData(
                            show: true,
                            color: Theme.of(Get.context!).colorScheme.primary.withOpacity(0.1),
                          ),
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendItem(color: Colors.green.shade600, label: 'Revenue'),
              const SizedBox(width: 24),
              _LegendItem(
                color: Theme.of(Get.context!).colorScheme.primary,
                label: 'Bookings',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDistributionSection() {
    return AppCard.elevated(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'User Distribution by Role',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(
                    color: Colors.blue.shade400,
                    value: 65,
                    title: '65%',
                    radius: 60,
                    titleStyle: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    color: Colors.green.shade400,
                    value: 20,
                    title: '20%',
                    radius: 50,
                    titleStyle: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    color: Colors.orange.shade400,
                    value: 10,
                    title: '10%',
                    radius: 45,
                    titleStyle: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    color: Colors.purple.shade400,
                    value: 5,
                    title: '5%',
                    radius: 40,
                    titleStyle: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _LegendItem(color: Colors.blue.shade400, label: 'Clients'),
              _LegendItem(color: Colors.green.shade400, label: 'Staff'),
              _LegendItem(color: Colors.orange.shade400, label: 'Managers'),
              _LegendItem(color: Colors.purple.shade400, label: 'Admins'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyChart() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.show_chart, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 8),
          Text(
            'No data available',
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String change;
  final bool isPositive;
  final IconData icon;
  final Color color;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.change,
    required this.isPositive,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard.elevated(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isPositive ? Colors.green.shade50 : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  change,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isPositive ? Colors.green.shade700 : Colors.red.shade700,
                  ),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Text(
                label,
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade700),
        ),
      ],
    );
  }
}
