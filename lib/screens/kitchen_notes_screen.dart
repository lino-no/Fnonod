import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/recipe_models.dart';

class KitchenNotesScreen extends StatelessWidget {
  final List<KitchenNote> notes;
  final ValueChanged<String> onDelete;
  final ValueChanged<KitchenNote> onReopenRecipe;

  const KitchenNotesScreen({super.key, required this.notes, required this.onDelete, required this.onReopenRecipe});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('📖 我的厨房笔记', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('记录每次调整比例后的真实口感反馈（本地永久保存）', style: TextStyle(fontSize: 12, color: AppColors.textSub)),
        const SizedBox(height: 16),
        if (notes.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.border)),
            child: const Column(
              children: [
                Text('🥄', style: TextStyle(fontSize: 32)),
                SizedBox(height: 8),
                Text('还没有比例记录', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('在食谱页点击「存比例」或完成制作后即可保存', style: TextStyle(fontSize: 12, color: AppColors.textSub)),
              ],
            ),
          )
        else
          ...notes.map((n) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(n.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text('配比：${n.multiplier} ${n.unitLabel} · ${n.date}', style: const TextStyle(fontSize: 11, color: AppColors.primary)),
                      ],
                    ),
                    IconButton(onPressed: () => onDelete(n.id), icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.textSub)),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(12)),
                  child: Text(n.note, style: const TextStyle(fontSize: 13)),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => onReopenRecipe(n),
                    style: TextButton.styleFrom(backgroundColor: AppColors.primaryLight, foregroundColor: AppColors.primary),
                    child: const Text('一键载入该比例重做 →', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ),
              ],
            ),
          )),
      ],
    );
  }
}
