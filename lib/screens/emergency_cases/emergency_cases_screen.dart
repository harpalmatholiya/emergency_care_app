import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../features/emergency_cases/providers/emergency_cases_provider.dart';
import '../../features/emergency_cases/models/emergency_case.dart';
import '../../features/messaging/providers/user_provider.dart';
import '../../services/notification_service.dart';
import 'emergency_case_detail_screen.dart';
import 'create_emergency_case_screen.dart';

class EmergencyCasesScreen extends StatefulWidget {
  const EmergencyCasesScreen({super.key});

  @override
  State<EmergencyCasesScreen> createState() => _EmergencyCasesScreenState();
}

class _EmergencyCasesScreenState extends State<EmergencyCasesScreen> {
  EmergencyType? _selectedType;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EmergencyCasesProvider>().loadEmergencyCases();
    });
  }

  List<EmergencyCase> get _filteredCases {
    final provider = context.read<EmergencyCasesProvider>();
    var cases = provider.emergencyCases;

    // Filter by type
    if (_selectedType != null) {
      cases =
          cases.where((case_) => case_.emergencyType == _selectedType).toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      cases = cases
          .where((case_) =>
              case_.patientName
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ||
              case_.location
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ||
              case_.description
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()))
          .toList();
    }

    return cases;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Search and filter section
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            child: Column(
              children: [
                // Search bar
                TextField(
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search cases...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),

                // Emergency type filter
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: _selectedType == null,
                        onSelected: (selected) {
                          setState(() {
                            _selectedType = null;
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      ...EmergencyType.values.map((type) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(type.displayName),
                              selected: _selectedType == type,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedType = selected ? type : null;
                                });
                              },
                            ),
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Cases list
          Expanded(
            child: Consumer<EmergencyCasesProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error, size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(
                          'Error loading cases',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(provider.error!),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => provider.loadEmergencyCases(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final filteredCases = _filteredCases;

                if (filteredCases.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.emergency,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isNotEmpty || _selectedType != null
                              ? 'No cases match your filters'
                              : 'No emergency cases yet',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _searchQuery.isNotEmpty || _selectedType != null
                              ? 'Try adjusting your search or filters'
                              : 'Tap the + button to create your first case',
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => provider.loadEmergencyCases(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredCases.length,
                    itemBuilder: (context, index) {
                      final emergencyCase = filteredCases[index];
                      return _EmergencyCaseCard(
                        emergencyCase: emergencyCase,
                        onTap: () => _navigateToDetail(emergencyCase),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToDetail(EmergencyCase emergencyCase) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EmergencyCaseDetailScreen(
          emergencyCase: emergencyCase,
        ),
      ),
    );
  }
}

class _EmergencyCaseCard extends StatelessWidget {
  final EmergencyCase emergencyCase;
  final VoidCallback onTap;

  const _EmergencyCaseCard({
    required this.emergencyCase,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color:
                          _getEmergencyTypeColor(emergencyCase.emergencyType),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      emergencyCase.emergencyType.displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (!emergencyCase.isSynced)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Pending Sync',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                emergencyCase.patientName,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      emergencyCase.location,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                emergencyCase.description,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    DateFormat('MMM dd, yyyy • HH:mm')
                        .format(emergencyCase.createdAt),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  const Spacer(),
                  Text(
                    'by ${emergencyCase.createdBy}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getEmergencyTypeColor(EmergencyType type) {
    switch (type) {
      case EmergencyType.cardiacArrest:
        return Colors.red;
      case EmergencyType.trauma:
        return Colors.deepOrange;
      case EmergencyType.respiratoryDistress:
        return Colors.blue;
      case EmergencyType.stroke:
        return Colors.purple;
      case EmergencyType.seizure:
        return Colors.amber;
      case EmergencyType.allergicReaction:
        return Colors.pink;
      case EmergencyType.drugOverdose:
        return Colors.brown;
      case EmergencyType.bleeding:
        return Colors.redAccent;
      case EmergencyType.burn:
        return Colors.orange;
      case EmergencyType.other:
        return Colors.grey;
    }
  }
}
