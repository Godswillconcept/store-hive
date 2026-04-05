// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import '../../../models/category.dart';
import '../../utils/category_icon_helper.dart';

class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({
    super.key,
    required this.category,
  });

  final Category category;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        // Navigator.of(context).push(
        //   MaterialPageRoute(
        //     builder: (context) {
        //       return CategoryDetail(category: child);
        //     },
        //   ),
        // );
      },
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: CategoryIconHelper.buildIconWidget(
                    category.icon ?? category.name,
                    size: 50,
                    color: Colors.blue.shade700,
                  ),
                ),
              ),
            ),
          ),
          Container(
            alignment: Alignment.center,
            width: 100,
            child: Text(
              category.name,
              overflow: TextOverflow.clip,
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
