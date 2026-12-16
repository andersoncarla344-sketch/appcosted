import 'package:flutter/material.dart';

void main() {
  runApp(const FuelCostApp());
}

class FuelCostApp extends StatelessWidget {
  const FuelCostApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF166534);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fuel Cost Calculator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F8F5),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE2E8E0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: seed, width: 1.5),
          ),
        ),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const pages = [
    FuelCalculatorPage(),
    CompareVehiclesPage(),
    AboutPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(['Fuel Cost', 'Compare Vehicles', 'About'][_index]),
        centerTitle: false,
        backgroundColor: Colors.transparent,
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.local_gas_station_outlined),
            selectedIcon: Icon(Icons.local_gas_station),
            label: 'Calculator',
          ),
          NavigationDestination(
            icon: Icon(Icons.compare_arrows_outlined),
            selectedIcon: Icon(Icons.compare_arrows),
            label: 'Compare',
          ),
          NavigationDestination(
            icon: Icon(Icons.info_outline),
            selectedIcon: Icon(Icons.info),
            label: 'About',
          ),
        ],
      ),
    );
  }
}

class FuelCalculatorPage extends StatefulWidget {
  const FuelCalculatorPage({super.key});

  @override
  State<FuelCalculatorPage> createState() => _FuelCalculatorPageState();
}

class _FuelCalculatorPageState extends State<FuelCalculatorPage> {
  final distance = TextEditingController(text: '250');
  final efficiency = TextEditingController(text: '12');
  final price = TextEditingController(text: '280');
  final people = TextEditingController(text: '1');

  double? fuelNeeded;
  double? totalCost;
  double? perPerson;
  String? error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _calculate());
  }

  @override
  void dispose() {
    distance.dispose();
    efficiency.dispose();
    price.dispose();
    people.dispose();
    super.dispose();
  }

  double? _value(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.'));

  void _calculate() {
    final d = _value(distance);
    final e = _value(efficiency);
    final p = _value(price);
    final n = _value(people);

    if (d == null || e == null || p == null || n == null) {
      setState(() => error = 'Enter valid numbers in all fields.');
      return;
    }
    if (d < 0 || e <= 0 || p < 0 || n < 1) {
      setState(() => error =
          'Distance and price cannot be negative. Efficiency must be above 0 and people at least 1.');
      return;
    }

    final fuel = d / e;
    final cost = fuel * p;
    setState(() {
      error = null;
      fuelNeeded = fuel;
      totalCost = cost;
      perPerson = cost / n;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        const _IntroCard(
          icon: Icons.route,
          title: 'Plan your trip fuel cost',
          subtitle:
              'Enter trip distance, vehicle mileage, fuel price and passengers.',
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _NumberField(
                controller: distance,
                label: 'Distance',
                suffix: 'km',
                icon: Icons.route_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _NumberField(
                controller: efficiency,
                label: 'Efficiency',
                suffix: 'km/L',
                icon: Icons.speed_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _NumberField(
                controller: price,
                label: 'Fuel price',
                suffix: '/L',
                icon: Icons.payments_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _NumberField(
                controller: people,
                label: 'People',
                suffix: '',
                icon: Icons.people_outline,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            onPressed: _calculate,
            icon: const Icon(Icons.calculate_outlined),
            label: const Text('Calculate Fuel Cost'),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 12),
          Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
        if (totalCost != null) ...[
          const SizedBox(height: 20),
          _ResultCard(
            totalCost: totalCost!,
            fuelNeeded: fuelNeeded!,
            perPerson: perPerson!,
          ),
        ],
        const SizedBox(height: 18),
        const _FormulaCard(),
      ],
    );
  }
}

class CompareVehiclesPage extends StatefulWidget {
  const CompareVehiclesPage({super.key});

  @override
  State<CompareVehiclesPage> createState() => _CompareVehiclesPageState();
}

class _CompareVehiclesPageState extends State<CompareVehiclesPage> {
  final distance = TextEditingController(text: '300');
  final price = TextEditingController(text: '280');
  final vehicleA = TextEditingController(text: '10');
  final vehicleB = TextEditingController(text: '15');
  double? costA;
  double? costB;
  String? error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _compare());
  }

  @override
  void dispose() {
    distance.dispose();
    price.dispose();
    vehicleA.dispose();
    vehicleB.dispose();
    super.dispose();
  }

  double? _num(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.'));

  void _compare() {
    final d = _num(distance);
    final p = _num(price);
    final a = _num(vehicleA);
    final b = _num(vehicleB);
    if ([d, p, a, b].contains(null)) {
      setState(() => error = 'Enter valid numbers in all fields.');
      return;
    }
    if (d! < 0 || p! < 0 || a! <= 0 || b! <= 0) {
      setState(() => error = 'Use non-negative distance/price and mileage above 0.');
      return;
    }
    setState(() {
      error = null;
      costA = d / a * p;
      costB = d / b * p;
    });
  }

  @override
  Widget build(BuildContext context) {
    final saving = costA == null || costB == null ? null : (costA! - costB!).abs();
    final winner = costA == null || costB == null
        ? ''
        : costA! == costB!
            ? 'Both vehicles cost the same'
            : costA! < costB!
                ? 'Vehicle A is cheaper'
                : 'Vehicle B is cheaper';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        const _IntroCard(
          icon: Icons.directions_car_filled_outlined,
          title: 'Compare two vehicles',
          subtitle: 'See which vehicle will cost less for the same journey.',
        ),
        const SizedBox(height: 16),
        _NumberField(controller: distance, label: 'Trip distance', suffix: 'km', icon: Icons.route),
        const SizedBox(height: 12),
        _NumberField(controller: price, label: 'Fuel price', suffix: '/L', icon: Icons.local_gas_station_outlined),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _NumberField(controller: vehicleA, label: 'Vehicle A', suffix: 'km/L', icon: Icons.directions_car_outlined)),
            const SizedBox(width: 12),
            Expanded(child: _NumberField(controller: vehicleB, label: 'Vehicle B', suffix: 'km/L', icon: Icons.directions_car_filled_outlined)),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            onPressed: _compare,
            icon: const Icon(Icons.compare_arrows),
            label: const Text('Compare Cost'),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 12),
          Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
        if (costA != null && costB != null) ...[
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(winner, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 16),
                  _MetricRow(label: 'Vehicle A cost', value: _money(costA!)),
                  _MetricRow(label: 'Vehicle B cost', value: _money(costB!)),
                  const Divider(height: 24),
                  _MetricRow(label: 'Difference', value: _money(saving!)),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        const _IntroCard(
          icon: Icons.local_gas_station,
          title: 'Fuel Cost Calculator',
          subtitle: 'A lightweight tool for estimating road-trip fuel expenses.',
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('How it works', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                const Text('1. Enter the trip distance in kilometres.'),
                const SizedBox(height: 8),
                const Text('2. Enter vehicle fuel efficiency in kilometres per litre.'),
                const SizedBox(height: 8),
                const Text('3. Enter the current fuel price per litre.'),
                const SizedBox(height: 8),
                const Text('4. Calculate the total fuel needed and estimated trip cost.'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Privacy', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                const Text('The calculator works locally on your device. The calculation fields are not uploaded or stored by this app.'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Center(child: Text('Version 1.0.0')),
      ],
    );
  }
}

class _NumberField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String suffix;
  final IconData icon;

  const _NumberField({required this.controller, required this.label, required this.suffix, required this.icon});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix.isEmpty ? null : suffix,
        prefixIcon: Icon(icon),
      ),
    );
  }
}

class _IntroCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _IntroCard({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Theme.of(context).colorScheme.surface,
            child: Icon(icon, size: 30, color: Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final double totalCost;
  final double fuelNeeded;
  final double perPerson;
  const _ResultCard({required this.totalCost, required this.fuelNeeded, required this.perPerson});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Estimated trip cost', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(_money(totalCost), style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
            const Divider(height: 28),
            _MetricRow(label: 'Fuel required', value: '${fuelNeeded.toStringAsFixed(2)} L'),
            _MetricRow(label: 'Cost per person', value: _money(perPerson)),
          ],
        ),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  final String label;
  final String value;
  const _MetricRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _FormulaCard extends StatelessWidget {
  const _FormulaCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Formula', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('Fuel needed = distance ÷ efficiency'),
            const SizedBox(height: 4),
            const Text('Fuel cost = fuel needed × fuel price'),
          ],
        ),
      ),
    );
  }
}

String _money(double value) {
  final fixed = value.abs() >= 1000 ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
  return fixed;
}
