import 'package:flutter/material.dart';
import 'package:store_hive/models/category.dart';
import 'package:store_hive/services/api/category_api_service.dart';

import '../../utils/category_icon_helper.dart';
import 'category_detail.dart';

class CategoryToggle extends StatefulWidget {
  const CategoryToggle({
    super.key,
  });

  @override
  State<CategoryToggle> createState() => _CategoryToggleState();
}

class _CategoryToggleState extends State<CategoryToggle> {
  List categoryList = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    try {
      final response = await CategoryApiService.getParentCategories();
      if (response.success && response.data != null) {
        setState(() {
          categoryList = response.data!;
          loading = false;
        });
      } else {
        setState(() => loading = false);
      }
    } catch (e) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(
          categoryList.length,
          (index) {
            final category = categoryList[index];
            return Padding(
              padding: const EdgeInsets.only(right: 10.0),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) {
                        return CategoryDetail(category: category);
                      },
                    ),
                  );
                },
                child: Chip(
                  label: Text(
                    category.name,
                    style: TextStyle(
                      color: Colors.blue.shade400,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  avatar: CategoryIconHelper.buildIconWidget(
                    category.icon ?? category.name,
                    size: 28,
                    color: Colors.white,
                    backgroundColor: Colors.blue.shade400,
                    iconSize: 16,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
