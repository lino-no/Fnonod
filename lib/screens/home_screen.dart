import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/recipe_models.dart';
import '../data/recipes_db.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<Recipe> onOpenRecipe;
  final VoidCallback onGoRatioTool;

  const HomeScreen({super.key, required this.onOpenRecipe, required this.onGoRatioTool});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCat = '全部';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final cats = ['全部', '烘焙', '酱汁', '饮品'];
    final filtered = recipesDB.where((r) {
      final matchCat = _selectedCat == '全部' || r.category == _selectedCat;
      final matchQ = _query.isEmpty ||
          r.title.contains(_query) ||
          r.ingredients.any((i) => i.name.contains(_query));
      return matchCat && matchQ;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v.trim()),
                  decoration: const InputDecoration(
                    icon: Icon(Icons.search, color: AppColors.textSub, size: 20),
                    hintText: '搜索菜谱、食材或比例...',
                    hintStyle: TextStyle(fontSize: 13, color: AppColors.textSub),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            InkWell(
              onTap: widget.onGoRatioTool,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text('⚖️ 比例尺', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: cats.map((c) {
              final active = c == _selectedCat;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(c),
                  selected: active,
                  onSelected: (_) => setState(() => _selectedCat = c),
                  selectedColor: AppColors.textMain,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : AppColors.textSub,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AppColors.border)),
                  showCheckmark: false,
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('🔥 万能黄金比例库', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            GestureDetector(
              onTap: widget.onGoRatioTool,
              child: const Text('全部工具 →', style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: recipesDB.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, idx) {
              final r = recipesDB[idx];
              final isFirst = idx == 0;
              return GestureDetector(
                onTap: () => widget.onOpenRecipe(r),
                child: Container(
                  width: 170,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isFirst ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: isFirst ? null : Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(r.category, style: TextStyle(fontSize: 11, color: isFirst ? Colors.white70 : AppColors.secondary, fontWeight: FontWeight.bold)),
                      Text(r.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isFirst ? Colors.white : AppColors.textMain)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isFirst ? Colors.white24 : AppColors.bg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('点击调配比例 →', style: TextStyle(fontSize: 10, color: isFirst ? Colors.white : AppColors.textSub)),
                      )
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        const Text('🍳 精选分步食谱', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: Text('没有找到相关食谱', style: TextStyle(color: AppColors.textSub))),
          )
        else
          ...filtered.map((r) => _RecipeCard(recipe: r, onTap: () => widget.onOpenRecipe(r))),
      ],
    );
  }
}

class _RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;

  const _RecipeCard({required this.recipe, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 130,
              decoration: const BoxDecoration(
                color: Color(0xFFF2ECE1),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Stack(
                children: [
                  Center(child: Icon(recipe.icon, size: 54, color: AppColors.primary)),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
                      child: Text(recipe.category, style: const TextStyle(color: Colors.white, fontSize: 11)),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(recipe.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(recipe.subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSub)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text('⏱️ ${recipe.time}', style: const TextStyle(fontSize: 12, color: AppColors.textSub)),
                      const SizedBox(width: 14),
                      Text('📊 ${recipe.difficulty}', style: const TextStyle(fontSize: 12, color: AppColors.textSub)),
                      const Spacer(),
                      const Text('调配比例 →', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
