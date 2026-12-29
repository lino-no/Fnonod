import 'package:flutter/material.dart';
import '../models/recipe_models.dart';

final List<Recipe> recipesDB = [
  const Recipe(
    id: 'cake',
    category: '烘焙',
    title: '日式轻乳酪蛋糕',
    subtitle: '零失败水浴法配比，绵密入口即化',
    time: '60分钟',
    difficulty: '中等',
    unitLabel: '个(6寸)',
    icon: Icons.cake_rounded,
    ingredients: [
      Ingredient(id: 'cheese', name: '奶油奶酪', base: 150, unit: 'g', stepIndex: 0, color: Color(0xFFE07A5F)),
      Ingredient(id: 'milk', name: '纯牛奶', base: 100, unit: 'ml', stepIndex: 0, color: Color(0xFFF2CC8F)),
      Ingredient(id: 'butter', name: '无盐黄油', base: 30, unit: 'g', stepIndex: 0, color: Color(0xFF81B29A)),
      Ingredient(id: 'yolk', name: '蛋黄', base: 45, unit: 'g', customUnit: '个', customG: 18, stepIndex: 1, color: Color(0xFFF4A261)),
      Ingredient(id: 'flour', name: '低筋面粉', base: 35, unit: 'g', spoonG: 10, stepIndex: 1, color: Color(0xFF2A9D8F)),
      Ingredient(id: 'white', name: '蛋清', base: 85, unit: 'g', customUnit: '个', customG: 32, stepIndex: 2, color: Color(0xFFE9C46A)),
      Ingredient(id: 'sugar', name: '细砂糖', base: 50, unit: 'g', spoonG: 12, stepIndex: 2, color: Color(0xFF3D405B)),
    ],
    steps: [
      CookingStep(title: '1. 隔水融化乳酪糊', desc: '将奶油奶酪、牛奶和黄油放入盆中，隔50°C温水不断搅拌至顺滑无颗粒后离火。', timerSeconds: 180),
      CookingStep(title: '2. 混合蛋黄与过筛面粉', desc: '奶酪糊降温至手温后分次加入蛋黄搅匀；筛入低筋面粉，画“Z”字拌匀至细腻。'),
      CookingStep(title: '3. 打发蛋白霜', desc: '蛋清分三次加入细砂糖，中高速打发至提起打蛋头呈“大弯钩”湿性发泡。', timerSeconds: 240),
      CookingStep(title: '4. 翻拌水浴烘烤', desc: '蛋白霜与蛋黄糊切拌均匀倒入模具；烤盘加温水，150°C 水浴烘烤。', timerSeconds: 3600),
    ],
  ),
  const Recipe(
    id: 'sauce',
    category: '酱汁',
    title: '糖醋排骨万能汁 (1:2:3:4)',
    subtitle: '适用糖醋排骨、糖醋里脊、糖醋荷包蛋',
    time: '25分钟',
    difficulty: '简单',
    unitLabel: '份',
    icon: Icons.soup_kitchen_rounded,
    ingredients: [
      Ingredient(id: 'ribs', name: '猪小排', base: 500, unit: 'g', spoonG: 500, stepIndex: 0, color: Color(0xFF3D405B)),
      Ingredient(id: 'wine', name: '料酒(1)', base: 15, unit: 'ml', stepIndex: 1, color: Color(0xFF81B29A)),
      Ingredient(id: 'soy', name: '生抽(2)', base: 30, unit: 'ml', stepIndex: 1, color: Color(0xFFF2CC8F)),
      Ingredient(id: 'sugar', name: '冰糖(3)', base: 45, unit: 'g', stepIndex: 1, color: Color(0xFFE07A5F)),
      Ingredient(id: 'vinegar', name: '陈醋(4)', base: 60, unit: 'ml', stepIndex: 1, color: Color(0xFFE76F51)),
      Ingredient(id: 'water', name: '开水(5)', base: 75, unit: 'ml', stepIndex: 2, color: Color(0xFF2A9D8F)),
    ],
    steps: [
      CookingStep(title: '1. 排骨煎至金黄', desc: '排骨焯水洗净沥干，少油中火煎至两面微焦出油。', timerSeconds: 300),
      CookingStep(title: '2. 倒入黄金糖醋汁', desc: '将料酒、生抽、冰糖、陈醋按 1:2:3:4 提前兑好倒入锅中翻炒上色。', timerSeconds: 60),
      CookingStep(title: '3. 加水焖煮收汁', desc: '倒入开水没过排骨一半，加盖小火焖煮，最后大火收浓汤汁出锅。', timerSeconds: 900),
    ],
  ),
  const Recipe(
    id: 'coffee',
    category: '饮品',
    title: '手冲精品咖啡 (1:15)',
    subtitle: '三段式注水，还原花果香气与甜感',
    time: '5分钟',
    difficulty: '简单',
    unitLabel: '杯',
    icon: Icons.coffee_rounded,
    ingredients: [
      Ingredient(id: 'beans', name: '中浅烘咖啡粉', base: 15, unit: 'g', spoonG: 10, stepIndex: 0, color: Color(0xFF3D405B)),
      Ingredient(id: 'water', name: '92°C 热水', base: 225, unit: 'ml', stepIndex: 1, color: Color(0xFF81B29A)),
    ],
    steps: [
      CookingStep(title: '1. 润湿滤纸与温杯', desc: '热水淋湿滤纸贴合滤杯，倒掉废水后倒入研磨好的咖啡粉拍平。'),
      CookingStep(title: '2. 焖蒸与三段式注水', desc: '注入2倍粉重热水焖蒸30秒，随后中心画圈注入剩余热水至目标总量。', timerSeconds: 135),
    ],
  ),
];
