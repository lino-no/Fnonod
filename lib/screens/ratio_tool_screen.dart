import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class RatioToolScreen extends StatefulWidget {
  const RatioToolScreen({super.key});

  @override
  State<RatioToolScreen> createState() => _RatioToolScreenState();
}

class _RatioToolScreenState extends State<RatioToolScreen> {
  int _toolIdx = 0;
  double _sauceTotal = 150;
  double _coffeeBeans = 15;
  double _coffeeRatio = 15;
  double _doughFlour = 300;
  double _doughHydration = 65;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('⚖️ 万能比例尺', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('自由调节风味与干湿配比', style: TextStyle(fontSize: 12, color: AppColors.textSub)),
        const SizedBox(height: 16),
        Row(
          children: [
            _ToolTab(label: '🥢 糖醋汁', active: _toolIdx == 0, onTap: () => setState(() => _toolIdx = 0)),
            const SizedBox(width: 8),
            _ToolTab(label: '☕ 手冲咖啡', active: _toolIdx == 1, onTap: () => setState(() => _toolIdx = 1)),
            const SizedBox(width: 8),
            _ToolTab(label: '🍞 水粉比', active: _toolIdx == 2, onTap: () => setState(() => _toolIdx = 2)),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
          ),
          child: _buildToolBody(),
        ),
      ],
    );
  }

  Widget _buildToolBody() {
    if (_toolIdx == 0) {
      final u = _sauceTotal / 10;
      return Column(
        children: [
          _SliderRow(label: '糖醋汁总重', valueText: '${_sauceTotal.round()} g/ml', value: _sauceTotal, min: 50, max: 400, onChanged: (v) => setState(() => _sauceTotal = v)),
          const SizedBox(height: 12),
          _ResultBox(rows: {
            '料酒 (1份)': '${(u * 1).round()} ml',
            '生抽 (2份)': '${(u * 2).round()} ml',
            '冰糖/白糖 (3份)': '${(u * 3).round()} g',
            '陈醋/香醋 (4份)': '${(u * 4).round()} ml',
          }),
        ],
      );
    } else if (_toolIdx == 1) {
      final water = (_coffeeBeans * _coffeeRatio).round();
      return Column(
        children: [
          _SliderRow(label: '咖啡粉重', valueText: '${_coffeeBeans.round()} g', value: _coffeeBeans, min: 10, max: 40, onChanged: (v) => setState(() => _coffeeBeans = v)),
          _SliderRow(label: '粉水比', valueText: '1 : ${_coffeeRatio.round()}', value: _coffeeRatio, min: 12, max: 18, onChanged: (v) => setState(() => _coffeeRatio = v)),
          const SizedBox(height: 12),
          _ResultBox(rows: {
            '总注水量': '$water ml',
            '30秒焖蒸水量': '${(_coffeeBeans * 2).round()} ml',
            '预计出品液重': '${(water * 0.87).round()} ml',
          }),
        ],
      );
    } else {
      final water = (_doughFlour * _doughHydration / 100).round();
      return Column(
        children: [
          _SliderRow(label: '高筋面粉', valueText: '${_doughFlour.round()} g', value: _doughFlour, min: 100, max: 1000, onChanged: (v) => setState(() => _doughFlour = v)),
          _SliderRow(label: '含水量', valueText: '${_doughHydration.round()}%', value: _doughHydration, min: 55, max: 80, onChanged: (v) => setState(() => _doughHydration = v)),
          const SizedBox(height: 12),
          _ResultBox(rows: {
            '水/牛奶 (${_doughHydration.round()}%)': '$water g',
            '干酵母 (1%)': '${(_doughFlour * 0.01).toStringAsFixed(1)} g',
            '食用盐 (1.5%)': '${(_doughFlour * 0.015).toStringAsFixed(1)} g',
          }),
        ],
      );
    }
  }
}

class _ToolTab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _ToolTab({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.textMain : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: active ? null : Border.all(color: AppColors.border),
          ),
          child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: active ? Colors.white : AppColors.textSub)),
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  const _SliderRow({required this.label, required this.valueText, required this.value, required this.min, required this.max, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 14)),
            Text(valueText, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primary)),
          ],
        ),
        Slider(value: value, min: min, max: max, activeColor: AppColors.primary, onChanged: onChanged),
      ],
    );
  }
}

class _ResultBox extends StatelessWidget {
  final Map<String, String> rows;
  const _ResultBox({required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: rows.entries.map((e) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(e.key, style: const TextStyle(fontSize: 14)),
              Text(e.value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ],
          ),
        )).toList(),
      ),
    );
  }
}
