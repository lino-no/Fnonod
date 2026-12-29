import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/recipe_models.dart';
import 'cooking_mode_screen.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;
  final double initialMultiplier;
  final ValueChanged<KitchenNote> onSaveNote;

  const RecipeDetailScreen({
    super.key,
    required this.recipe,
    this.initialMultiplier = 1.0,
    required this.onSaveNote,
  });

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  bool _byIngredientMode = false;
  late double _servings;
  late double _multiplier;
  late String _anchorId;
  bool _householdUnit = false;
  final Set<String> _checkedIds = {};

  @override
  void initState() {
    super.initState();
    _servings = widget.initialMultiplier;
    _multiplier = widget.initialMultiplier;
    _anchorId = widget.recipe.ingredients.first.id;
  }

  Ingredient get _anchorIng => widget.recipe.ingredients.firstWhere((i) => i.id == _anchorId);

  String _formatAmount(Ingredient ing) {
    final val = ing.base * _multiplier;
    if (!_householdUnit) return '${val.round()} ${ing.unit}';
    if (ing.customUnit != null && ing.customG != null) {
      return '约 ${(val / ing.customG!).toStringAsFixed(1)} ${ing.customUnit}';
    }
    if (ing.spoonG < 100) {
      return '约 ${(val / ing.spoonG).toStringAsFixed(1)} 勺';
    }
    return '${val.round()} ${ing.unit}';
  }

  void _saveRatio() {
    widget.onSaveNote(
      KitchenNote(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        recipeId: widget.recipe.id,
        title: widget.recipe.title,
        multiplier: double.parse(_multiplier.toStringAsFixed(2)),
        unitLabel: widget.recipe.unitLabel,
        note: '收藏比例：${_multiplier.toStringAsFixed(1)} ${widget.recipe.unitLabel}',
        date: '${DateTime.now().month}/${DateTime.now().day}',
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('⭐ 已永久存入「我的厨房」'), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalWeight = widget.recipe.ingredients.fold<int>(0, (sum, i) => sum + (i.base * _multiplier).round());
    final anchorMin = (_anchorIng.base * 0.3).round().clamp(1, 9999).toDouble();
    final anchorMax = max(anchorMin + 1, (_anchorIng.base * 3.0).roundToDouble());
    final anchorVal = (_anchorIng.base * _multiplier).clamp(anchorMin, anchorMax);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        title: const Text('配方比例与备菜', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _saveRatio,
            child: const Text('⭐ 存比例', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
        children: [
          Text(widget.recipe.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('⏱️ 共${widget.recipe.steps.length}步 · ${widget.recipe.time} · 难度：${widget.recipe.difficulty}',
              style: const TextStyle(fontSize: 12, color: AppColors.textSub)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('⚖️ 动态比例调节', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSub)),
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          _ModeBtn(label: '按份数', active: !_byIngredientMode, onTap: () => setState(() { _byIngredientMode = false; _multiplier = _servings; })),
                          _ModeBtn(label: '按主料反推', active: _byIngredientMode, onTap: () => setState(() => _byIngredientMode = true)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (!_byIngredientMode)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(14)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('制作份量', style: TextStyle(fontWeight: FontWeight.w500)),
                        Row(
                          children: [
                            _CircleStepBtn(icon: Icons.remove, onTap: () => setState(() {
                              _servings = (_servings - 0.5).clamp(0.5, 5.0);
                              _multiplier = _servings;
                            })),
                            SizedBox(
                              width: 90,
                              child: Center(child: Text('${_servings.toStringAsFixed(1)} ${widget.recipe.unitLabel}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                            ),
                            _CircleStepBtn(icon: Icons.add, onTap: () => setState(() {
                              _servings = (_servings + 0.5).clamp(0.5, 5.0);
                              _multiplier = _servings;
                            })),
                          ],
                        )
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text.rich(TextSpan(children: [
                              const TextSpan(text: '当前基准：'),
                              TextSpan(text: _anchorIng.name, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                            ])),
                            Text('${anchorVal.round()} ${_anchorIng.unit}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                        Slider(
                          value: anchorVal,
                          min: anchorMin,
                          max: anchorMax,
                          activeColor: AppColors.primary,
                          onChanged: (v) => setState(() => _multiplier = v / _anchorIng.base),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('${anchorMin.round()}${_anchorIng.unit}', style: const TextStyle(fontSize: 11, color: AppColors.textSub)),
                            const Text('拖动滑块，其余材料实时重算', style: TextStyle(fontSize: 11, color: AppColors.textSub)),
                            Text('${anchorMax.round()}${_anchorIng.unit}', style: const TextStyle(fontSize: 11, color: AppColors.textSub)),
                          ],
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('成分重量占比', style: TextStyle(fontSize: 11, color: AppColors.textSub)),
                    Text('总重 $totalWeight g/ml', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 10,
                    child: Row(
                      children: widget.recipe.ingredients.map((ing) {
                        final w = (ing.base * _multiplier).round().clamp(1, 99999);
                        return Expanded(flex: w, child: Container(color: ing.color));
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('📝 备菜称重清单', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              OutlinedButton(
                onPressed: () => setState(() => _householdUnit = !_householdUnit),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.border),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                ),
                child: Text(_householdUnit ? '单位：家用估算 ⇄' : '单位：精准(g/ml) ⇄', style: const TextStyle(fontSize: 11, color: AppColors.textMain)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...widget.recipe.ingredients.map((ing) {
            final checked = _checkedIds.contains(ing.id);
            final isAnchor = _byIngredientMode && _anchorId == ing.id;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isAnchor ? AppColors.primaryLight : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isAnchor ? AppColors.primary : AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        if (checked) {
                          _checkedIds.remove(ing.id);
                        } else {
                          _checkedIds.add(ing.id);
                        }
                      }),
                      child: Row(
                        children: [
                          Icon(checked ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                              color: checked ? AppColors.secondary : AppColors.textSub, size: 22),
                          const SizedBox(width: 10),
                          Text(ing.name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, decoration: checked ? TextDecoration.lineThrough : null, color: checked ? AppColors.textSub : AppColors.textMain)),
                          if (isAnchor) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(6)),
                              child: const Text('基准', style: TextStyle(color: Colors.white, fontSize: 10)),
                            )
                          ]
                        ],
                      ),
                    ),
                  ),
                  Text(_formatAmount(ing), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: checked ? AppColors.textSub : AppColors.textMain)),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => setState(() {
                      _anchorId = ing.id;
                      _byIngredientMode = true;
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.border)),
                      child: const Text('反推', style: TextStyle(fontSize: 11, color: AppColors.textSub)),
                    ),
                  )
                ],
              ),
            );
          }),
        ],
      ),
      bottomSheet: Container(
        color: AppColors.bg,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CookingModeScreen(
                    recipe: widget.recipe,
                    multiplier: _multiplier,
                    onSaveNote: widget.onSaveNote,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            child: Text('▶ 开始沉浸式分步制作 (共${widget.recipe.steps.length}步)', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }
}

class _ModeBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _ModeBtn({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? AppColors.textMain : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: active ? Colors.white : AppColors.textSub)),
      ),
    );
  }
}

class _CircleStepBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleStepBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: Icon(icon, size: 18, color: AppColors.textMain),
      ),
    );
  }
}
