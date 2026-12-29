import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/recipe_models.dart';

class CookingModeScreen extends StatefulWidget {
  final Recipe recipe;
  final double multiplier;
  final ValueChanged<KitchenNote> onSaveNote;

  const CookingModeScreen({super.key, required this.recipe, required this.multiplier, required this.onSaveNote});

  @override
  State<CookingModeScreen> createState() => _CookingModeScreenState();
}

class _CookingModeScreenState extends State<CookingModeScreen> {
  int _stepIndex = 0;
  int _secondsLeft = 0;
  bool _running = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _initStepTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _initStepTimer() {
    _timer?.cancel();
    _running = false;
    _secondsLeft = widget.recipe.steps[_stepIndex].timerSeconds;
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else {
      setState(() => _running = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_secondsLeft > 0) {
          setState(() => _secondsLeft--);
        } else {
          _timer?.cancel();
          setState(() => _running = false);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('⏰ 本步计时结束！')));
        }
      });
    }
  }

  String _formatTime(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final sec = (s % 60).toString().padLeft(2, '0');
    return '$m:$sec';
  }

  void _showFinishDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('🎉 制作完成！', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: '记录本次比例的口感反馈（如：甜度正好）...',
            filled: true,
            fillColor: AppColors.bg,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () { Navigator.pop(context); Navigator.pop(context); }, child: const Text('直接退出')),
          ElevatedButton(
            onPressed: () {
              widget.onSaveNote(
                KitchenNote(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  recipeId: widget.recipe.id,
                  title: widget.recipe.title,
                  multiplier: double.parse(widget.multiplier.toStringAsFixed(2)),
                  unitLabel: widget.recipe.unitLabel,
                  note: controller.text.trim().isEmpty ? '按精准比例完成制作！' : controller.text.trim(),
                  date: '${DateTime.now().month}/${DateTime.now().day}',
                ),
              );
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            child: const Text('保存笔记'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final steps = widget.recipe.steps;
    final step = steps[_stepIndex];
    final stepIngredients = widget.recipe.ingredients.where((i) => i.stepIndex == _stepIndex).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
        title: Text('步骤 ${_stepIndex + 1} / ${steps.length}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: AppColors.secondaryLight, borderRadius: BorderRadius.circular(20)),
            child: const Text('🔆 烹饪中', style: TextStyle(fontSize: 11, color: AppColors.secondary, fontWeight: FontWeight.bold)),
          )
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (_stepIndex + 1) / steps.length,
            backgroundColor: AppColors.border,
            color: AppColors.primary,
            minHeight: 5,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Container(
                  height: 150,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2ECE1),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Center(child: Icon(widget.recipe.icon, size: 64, color: AppColors.primary)),
                ),
                const SizedBox(height: 16),
                const Text('📌 本步所需食材（已按比例算好）：', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSub)),
                const SizedBox(height: 8),
                if (stepIngredients.isEmpty)
                  const Text('本步无需额外称重食材', style: TextStyle(fontSize: 12, color: AppColors.textSub))
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: stepIngredients.map((ing) {
                      final w = (ing.base * widget.multiplier).round();
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primary),
                        ),
                        child: Text('${ing.name}  $w${ing.unit}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(step.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      const SizedBox(height: 8),
                      Text(step.desc, style: const TextStyle(fontSize: 15, height: 1.6)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (step.timerSeconds > 0)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppColors.textMain, borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('⏱️ 本步建议计时', style: TextStyle(color: Colors.white70, fontSize: 11)),
                            Text(_formatTime(_secondsLeft), style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Row(
                          children: [
                            ElevatedButton(
                              onPressed: _toggleTimer,
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                              child: Text(_running ? '⏸ 暂停' : '▶ 开始'),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () => setState(_initStepTimer),
                              icon: const Icon(Icons.refresh, color: Colors.white),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 54,
                    child: OutlinedButton(
                      onPressed: _stepIndex == 0 ? null : () => setState(() { _stepIndex--; _initStepTimer(); }),
                      style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                      child: const Text('⬅️ 上一步', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_stepIndex < steps.length - 1) {
                          setState(() { _stepIndex++; _initStepTimer(); });
                        } else {
                          _timer?.cancel();
                          _showFinishDialog();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(_stepIndex == steps.length - 1 ? '🎉 完成制作' : '下一步 ➡️', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
