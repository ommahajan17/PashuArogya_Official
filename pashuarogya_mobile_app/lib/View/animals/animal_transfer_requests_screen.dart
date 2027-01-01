import 'package:material_ui/material_ui.dart';

import '../../Model/app/brand.dart';
import '../../Services/backend_animal_repository.dart';
import '../../Services/backend_api_client.dart';

class AnimalTransferRequestsScreen extends StatefulWidget {
  const AnimalTransferRequestsScreen({
    super.key,
    this._repository,
  });

  final BackendAnimalRepository? _repository;

  @override
  State<AnimalTransferRequestsScreen> createState() =>
      _AnimalTransferRequestsScreenState();
}

class _AnimalTransferRequestsScreenState
    extends State<AnimalTransferRequestsScreen> {
  late final BackendAnimalRepository _repository =
      widget._repository ?? BackendAnimalRepository();
  List<Map<String, Object?>> _incoming = const [];
  List<Map<String, Object?>> _outgoing = const [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _repository.listTransfers(direction: 'incoming'),
        _repository.listTransfers(direction: 'outgoing'),
      ]);
      if (!mounted) return;
      setState(() {
        _incoming = results[0];
        _outgoing = results[1];
        _isLoading = false;
      });
    } on BackendApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _isLoading = false;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _error = 'Transfer requests could not be loaded. Please try again.';
        _isLoading = false;
      });
    }
  }

  Future<void> _runAction(
    Future<Map<String, Object?>> Function() action,
  ) async {
    try {
      await action();
      await _refresh();
    } on BackendApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        appBar: AppBar(
          title: const Text('Animal transfers'),
          backgroundColor: isDark ? Brand.darkBg : Brand.cream,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Incoming'),
              Tab(text: 'Outgoing'),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: _refresh,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            : TabBarView(
                children: [
                  _buildList(_incoming, incoming: true),
                  _buildList(_outgoing, incoming: false),
                ],
              ),
      ),
    );
  }

  Widget _buildList(
    List<Map<String, Object?>> records, {
    required bool incoming,
  }) {
    if (records.isEmpty) {
      return Center(
        child: Text(incoming ? 'No incoming transfer requests.' : 'No outgoing transfer requests.'),
      );
    }
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: records.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final record = records[index];
          final id = record['id']?.toString() ?? '';
          final status = record['status']?.toString() ?? 'UNKNOWN';
          final animalName = record['animal_name']?.toString() ?? 'Animal';
          final counterparty = record[
            incoming ? 'from_owner_name' : 'to_owner_name'
          ]?.toString();
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(animalName, style: Theme.of(context).textTheme.titleMedium),
                  if (counterparty != null && counterparty.isNotEmpty)
                    Text(incoming ? 'From $counterparty' : 'To $counterparty'),
                  Text('Reference: ${record['transfer_reference'] ?? id}'),
                  Text('Status: $status'),
                  if (record['transfer_reason'] case final String reason
                      when reason.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(reason),
                  ],
                  if (incoming && status == 'PENDING') ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton(
                          onPressed: () => _runAction(
                            () => _repository.respondToTransfer(
                              transferId: id,
                              accept: false,
                            ),
                          ),
                          child: const Text('Decline'),
                        ),
                        ElevatedButton(
                          onPressed: () => _runAction(
                            () => _repository.respondToTransfer(
                              transferId: id,
                              accept: true,
                            ),
                          ),
                          child: const Text('Accept'),
                        ),
                      ],
                    ),
                  ],
                  if (!incoming && status == 'ACCEPTED') ...[
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () => _runAction(
                        () => _repository.completeTransfer(id),
                      ),
                      child: const Text('Finalize ownership transfer'),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
