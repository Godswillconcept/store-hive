// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/category_notifier.dart';
import '../../../models/category.dart';
import '../../utils/category_icon_helper.dart';
import 'category_detail.dart';

class NestedExpansionTile extends StatelessWidget {
  const NestedExpansionTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CategoryNotifier>(
      builder: (context, categoryNotifier, child) {
        final categories = categoryNotifier.categoryList;
        return ListView.builder(
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            return buildExpansionTiles(category, context);
          },
        );
      },
    );
  }
}

Widget buildExpansionTiles(Category category, BuildContext context) {
  return ExpansionTile(
    leading: CategoryIconHelper.buildIconWidget(
      category.icon ?? category.name,
      size: 40,
      color: Colors.white,
      backgroundColor: Colors.blue.shade400,
      iconSize: 24,
    ),
    title: Text(category.name),
    subtitle: Text(category.description),
    children: category.children.map<Widget>((child) {
      if (child.children.isNotEmpty) {
        return buildExpansionTiles(child, context);
      } else {
        return ListTile(
          leading: CategoryIconHelper.buildIconWidget(
            child.icon ?? child.name,
            size: 36,
            color: Colors.white,
            backgroundColor: Colors.grey.shade600,
            iconSize: 20,
          ),
          title: Text(child.name),
          subtitle: Text(child.description),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return CategoryDetail(category: child);
                },
              ),
            );
          },
          // Add any other properties you want for the leaf nodes
        );
      }
    }).toList(),
  );
}
