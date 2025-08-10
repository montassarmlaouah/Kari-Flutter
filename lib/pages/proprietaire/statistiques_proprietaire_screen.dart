import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../buttom_nav.dart';
import 'package:fl_chart/fl_chart.dart';

class StatistiquesProprietaireScreen extends StatefulWidget {
  const StatistiquesProprietaireScreen({Key? key}) : super(key: key);

  @override
  State<StatistiquesProprietaireScreen> createState() => _StatistiquesProprietaireScreenState();
}

class _StatistiquesProprietaireScreenState extends State<StatistiquesProprietaireScreen> {
  Map<String, dynamic> statistiques = {};
  bool isLoading = true;
  int? proprietaireId;
  int _selectedIndex = 2;
  List<Color> gradientColors = [
    const Color(0xff23b6e6),
    const Color(0xff02d39a),
  ];

  @override
  void initState() {
    super.initState();
    loadUserAndFetchStats();
  }

  Future<void> loadUserAndFetchStats() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user');

    if (userData != null) {
      final user = json.decode(userData);
      setState(() {
        proprietaireId = user['id'];
      });
      fetchStatistiques();
    } else {
      print("Utilisateur non trouvé");
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> fetchStatistiques() async {
    if (proprietaireId == null) return;

    final url = Uri.parse(
        'http://192.168.1.4/kari/api/statistiques.php?proprietaire_id=$proprietaireId');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          statistiques = data;
          isLoading = false;
        });
      } else {
        throw Exception('Erreur de chargement des statistiques: ${response.statusCode}');
      }
    } catch (e) {
      print('Erreur: $e');
      setState(() {
        isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur de connexion: $e')),
        );
      }
    }
  }

  Widget buildStatCard(String title, dynamic value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: color.withOpacity(0.1),
        ),
        child: Row(
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('$value',
                    style: TextStyle(
                        fontSize: 20,
                        color: color,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueChart() {
    if (statistiques['monthly_revenue'] == null ||
        (statistiques['monthly_revenue'] as List).isEmpty) {
      return const Center(child: Text("Aucune donnée disponible"));
    }

    List<dynamic> monthlyData = statistiques['monthly_revenue'];
    double maxY = 0;
    for (var item in monthlyData) {
      double value = double.tryParse(item['revenue'].toString()) ?? 0;
      if (value > maxY) maxY = value;
    }

    return AspectRatio(
      aspectRatio: 2,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: true),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() < monthlyData.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        monthlyData[value.toInt()]['nom_mois'] ?? '',
                        style: const TextStyle(fontSize: 10),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  return Text('${value.toInt()} DT',
                      style: const TextStyle(fontSize: 10));
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: true),
          minX: 0,
          maxX: (monthlyData.length - 1).toDouble(),
          minY: 0,
          maxY: maxY * 1.1,
          lineBarsData: [
            LineChartBarData(
              spots: monthlyData.asMap().entries.map((entry) {
                return FlSpot(
                  entry.key.toDouble(),
                  double.tryParse(entry.value['revenue'].toString()) ?? 0,
                );
              }).toList(),
              isCurved: true,
              gradient: LinearGradient(colors: gradientColors),
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: gradientColors
                      .map((color) => color.withOpacity(0.3))
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeChart() {
    if (statistiques['stats'] == null ||
        statistiques['stats']['bookings'] == null) {
      return const Center(child: Text("Aucune donnée disponible"));
    }

    Map<String, dynamic> bookings = statistiques['stats']['bookings'];
    double confirmed = (bookings['confirmed'] ?? 0).toDouble();
    double pending = (bookings['pending'] ?? 0).toDouble();
    double cancelled = (bookings['cancelled'] ?? 0).toDouble();

    double total = confirmed + pending + cancelled;
    if (total == 0) {
      return const Center(child: Text("Aucune donnée disponible"));
    }

    return AspectRatio(
      aspectRatio: 1.7,
      child: PieChart(
        PieChartData(
          sections: [
            PieChartSectionData(
              value: confirmed,
              color: Colors.green,
              title: '${((confirmed / total) * 100).toStringAsFixed(1)}%',
              radius: 60,
              titleStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            PieChartSectionData(
              value: pending,
              color: Colors.orange,
              title: '${((pending / total) * 100).toStringAsFixed(1)}%',
              radius: 60,
              titleStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            PieChartSectionData(
              value: cancelled,
              color: Colors.red,
              title: '${((cancelled / total) * 100).toStringAsFixed(1)}%',
              radius: 60,
              titleStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity() {
    if (statistiques['recent_activity'] == null ||
        (statistiques['recent_activity'] as List).isEmpty) {
      return const Center(child: Text("Aucune activité récente"));
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: statistiques['recent_activity'].length,
      itemBuilder: (context, index) {
        var activity = statistiques['recent_activity'][index];
        return ListTile(
          leading: Icon(
            activity['statut'] == 'Confirmée'
                ? Icons.check_circle
                : activity['statut'] == 'Annulée'
                ? Icons.cancel
                : Icons.access_time,
            color: activity['statut'] == 'Confirmée'
                ? Colors.green
                : activity['statut'] == 'Annulée'
                ? Colors.red
                : Colors.orange,
          ),
          title: Text(activity['maison_titre'] ?? ''),
          subtitle: Text(activity['statut'] ?? ''),
          trailing: Text('${activity['prix_total'] ?? 0} DT'),
        );
      },
    );
  }

  Widget _buildTopProperties() {
    if (statistiques['top_properties'] == null ||
        (statistiques['top_properties'] as List).isEmpty) {
      return const Center(child: Text("Aucune propriété disponible"));
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: statistiques['top_properties'].length,
      itemBuilder: (context, index) {
        var property = statistiques['top_properties'][index];
        return ListTile(
          leading: const Icon(Icons.home),
          title: Text(property['titre'] ?? ''),
          subtitle: Text('${property['total_reservations'] ?? 0} réservations'),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 16),
                  Text('${property['rating']?.toStringAsFixed(1) ?? '0.0'}'),
                ],
              ),
              Text('${property['revenue'] ?? 0} DT'),
            ],
          ),
        );
      },
    );
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final turquoise = const Color(0xFF00CFC1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques'),
        backgroundColor: turquoise,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchStatistiques,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : statistiques.isEmpty
          ? const Center(child: Text("Aucune donnée disponible"))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Statistiques & Analytics',
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Text(
              'Analysez vos performances et optimisez vos revenus',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.5,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                buildStatCard(
                    "Revenus Totaux",
                    "${statistiques['stats']?['revenue']?['total']?.toStringAsFixed(0) ?? '0'} DT",
                    Icons.attach_money,
                    Colors.green),
                buildStatCard(
                    "Réservations",
                    statistiques['stats']?['bookings']?['total']?.toString() ?? '0',
                    Icons.calendar_today,
                    Colors.blue),
                buildStatCard(
                    "Propriétés",
                    statistiques['stats']?['properties']?['total']?.toString() ?? '0',
                    Icons.home,
                    Colors.orange),
                buildStatCard(
                    "Note Moyenne",
                    statistiques['stats']?['rating']?['average']?.toStringAsFixed(1) ?? '0.0',
                    Icons.star,
                    Colors.amber),
                buildStatCard(
                    "Vues Totales",
                    statistiques['stats']?['views']?['total']?.toString() ?? '0',
                    Icons.remove_red_eye,
                    Colors.purple),
                buildStatCard(
                    "Taux d'Occupation",
                    "${statistiques['stats']?['occupancy']?['rate']?.toString() ?? '0'}%",
                    Icons.percent,
                    Colors.teal),
              ],
            ),
            const SizedBox(height: 30),
            const Text(
              'Évolution des Revenus',
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildRevenueChart(),
            const SizedBox(height: 30),
            const Text(
              'Répartition par Type',
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildTypeChart(),
            const SizedBox(height: 30),
            const Text(
              'Activité Récente',
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Container(
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(10),
              ),
              child: _buildRecentActivity(),
            ),
            const SizedBox(height: 30),
            const Text(
              'Top Propriétés',
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Container(
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(10),
              ),
              child: _buildTopProperties(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}
