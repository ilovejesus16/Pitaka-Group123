import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
import '../widgets/bottom_navbar.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  String _selected = "Day";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text("Statistics"),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 1),
      body: Column(
        children: [
          const SizedBox(height: 16),

          // 🔥 MODERN SEGMENT CONTROL
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: ["Day", "Week", "Month", "Year"].map((tab) {
                final selected = _selected == tab;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selected = tab),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? Colors.black : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Text(
                          tab,
                          style: TextStyle(
                            color: selected ? Colors.white : Colors.black,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 20),

          // 🔥 CHART + ANALYTICS
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _firestoreService.getTransactions(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final data = snapshot.data!;
                final chartData = _groupData(data);

                final expenses =
                    data.where((t) => t['isIncome'] == false).toList();

                expenses.sort((a, b) =>
                    ((b['amount'] ?? 0) as num)
                        .compareTo((a['amount'] ?? 0) as num));

                final topSpending =
                    expenses.isNotEmpty ? expenses.first : null;

                return SingleChildScrollView(
                  child: Column(
                    children: [
                      // 🔥 CHART CARD
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            )
                          ],
                        ),
                        child: SizedBox(
                          height: 250,
                          child: LineChart(
                            LineChartData(
                              backgroundColor: Colors.white,
                              borderData: FlBorderData(show: false),

                              titlesData: FlTitlesData(
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 32,
                                    getTitlesWidget: (value, meta) => Text(
                                      value.toInt().toString(),
                                      style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey),
                                    ),
                                  ),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      final labels =
                                          chartData.keys.toList();
                                      final idx = value.toInt();

                                      if (idx < 0 ||
                                          idx >= labels.length) {
                                        return const SizedBox();
                                      }

                                      return Text(
                                        labels[idx],
                                        style: const TextStyle(
                                            fontSize: 10,
                                            color: Colors.grey),
                                      );
                                    },
                                  ),
                                ),
                              ),

                              gridData: FlGridData(
                                show: true,
                                getDrawingHorizontalLine: (value) =>
                                    FlLine(
                                        color: Colors.grey.shade200,
                                        strokeWidth: 1),
                                getDrawingVerticalLine: (value) =>
                                    FlLine(
                                        color: Colors.grey.shade200,
                                        strokeWidth: 1),
                              ),

                              lineBarsData: [
                                LineChartBarData(
                                  isCurved: true,
                                  color: Colors.black,
                                  barWidth: 3,
                                  dotData:
                                      const FlDotData(show: false),
                                  belowBarData: BarAreaData(
                                    show: true,
                                    color: Colors.black.withOpacity(0.05),
                                  ),
                                  spots: [
                                    for (int i = 0;
                                        i < chartData.values.length;
                                        i++)
                                      FlSpot(
                                          i.toDouble(),
                                          chartData.values
                                              .elementAt(i)
                                              .toDouble()),
                                  ],
                                )
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // 🔥 TOP SPENDING CARD
                      if (topSpending != null)
                        Container(
                          margin:
                              const EdgeInsets.symmetric(horizontal: 16),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 15,
                              )
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Top Spending",
                                    style: TextStyle(
                                        color: Colors.grey),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    topSpending['title'],
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                  ),
                                ],
                              ),
                              Text(
                                "₱${(topSpending['amount'] ?? 0)}",
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              )
                            ],
                          ),
                        ),

                      const SizedBox(height: 20),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Map<String, double> _groupData(List<Map<String, dynamic>> txs) {
    final now = DateTime.now();
    final Map<String, double> grouped = {};

    DateTime? toDate(dynamic ts) {
      if (ts == null) return null;
      if (ts is Timestamp) return ts.toDate();
      if (ts is DateTime) return ts;
      return null;
    }

    if (_selected == "Day") {
      for (int h = 0; h < 24; h++) {
        grouped["$h"] = 0;
      }
      for (final t in txs) {
        final dt = toDate(t['timestamp']);
        final amt = (t['amount'] as num?)?.toDouble() ?? 0;
        if (dt != null &&
            dt.year == now.year &&
            dt.month == now.month &&
            dt.day == now.day) {
          grouped["${dt.hour}"] =
              (grouped["${dt.hour}"] ?? 0) + amt;
        }
      }
    } else if (_selected == "Week") {
      const weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
      for (var d in weekdays) {
        grouped[d] = 0;
      }
      for (final t in txs) {
        final dt = toDate(t['timestamp']);
        final amt = (t['amount'] as num?)?.toDouble() ?? 0;
        if (dt != null) {
          final diff = now.difference(dt).inDays;
          if (diff < 7 && diff >= 0) {
            grouped[weekdays[dt.weekday - 1]] =
                (grouped[weekdays[dt.weekday - 1]] ?? 0) + amt;
          }
        }
      }
    } else if (_selected == "Month") {
      const months = [
        "Jan","Feb","Mar","Apr","May","Jun",
        "Jul","Aug","Sep","Oct","Nov","Dec"
      ];
      for (var m in months) {
        grouped[m] = 0;
      }
      for (final t in txs) {
        final dt = toDate(t['timestamp']);
        final amt = (t['amount'] as num?)?.toDouble() ?? 0;
        if (dt != null && dt.year == now.year) {
          grouped[months[dt.month - 1]] =
              (grouped[months[dt.month - 1]] ?? 0) + amt;
        }
      }
    } else {
      for (int y = now.year - 3; y <= now.year; y++) {
        grouped["$y"] = 0;
      }
      for (final t in txs) {
        final dt = toDate(t['timestamp']);
        final amt = (t['amount'] as num?)?.toDouble() ?? 0;
        if (dt != null) {
          grouped["${dt.year}"] =
              (grouped["${dt.year}"] ?? 0) + amt;
        }
      }
    }

    return grouped;
  }
}