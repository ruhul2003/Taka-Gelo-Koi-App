import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'finance_mode.dart';
import 'transaction_item.dart';

class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.mode,
    required this.type,
    required this.nameEn,
    required this.nameBn,
    required this.icon,
    required this.color,
    this.isAcademic = false,
  });

  final String id;
  final FinanceMode mode;
  final TransactionType type;
  final String nameEn;
  final String nameBn;
  final IconData icon;
  final Color color;

  /// Distinguishes academic expenses from pocket/living expenses in Study mode.
  final bool isAcademic;

  String localizedName(bool isBengali) => isBengali ? nameBn : nameEn;
}

class AppCategories {
  AppCategories._();

  static const List<CategoryItem> all = [
    // ---------------- DAILY MODE ----------------
    CategoryItem(
      id: 'daily_salary',
      mode: FinanceMode.daily,
      type: TransactionType.income,
      nameEn: 'Salary',
      nameBn: 'বেতন',
      icon: Icons.payments_outlined,
      color: AppColors.slateTeal,
    ),
    CategoryItem(
      id: 'daily_tuition',
      mode: FinanceMode.daily,
      type: TransactionType.income,
      nameEn: 'Tuition',
      nameBn: 'টিউশনি',
      icon: Icons.school_outlined,
      color: AppColors.sageAqua,
    ),
    CategoryItem(
      id: 'daily_freelance',
      mode: FinanceMode.daily,
      type: TransactionType.income,
      nameEn: 'Freelance & Bonus',
      nameBn: 'ফ্রিল্যান্স ও বোনাস',
      icon: Icons.work_outline_rounded,
      color: AppColors.slateTeal,
    ),
    CategoryItem(
      id: 'daily_other_in',
      mode: FinanceMode.daily,
      type: TransactionType.income,
      nameEn: 'Other Income',
      nameBn: 'অন্যান্য আয়',
      icon: Icons.add_card_outlined,
      color: AppColors.sageAqua,
    ),
    CategoryItem(
      id: 'daily_groceries',
      mode: FinanceMode.daily,
      type: TransactionType.expense,
      nameEn: 'Groceries',
      nameBn: 'বাজার',
      icon: Icons.shopping_basket_outlined,
      color: AppColors.slateTeal,
    ),
    CategoryItem(
      id: 'daily_rent',
      mode: FinanceMode.daily,
      type: TransactionType.expense,
      nameEn: 'House Rent',
      nameBn: 'বাসা ভাড়া',
      icon: Icons.home_outlined,
      color: AppColors.sageAqua,
    ),
    CategoryItem(
      id: 'daily_utilities',
      mode: FinanceMode.daily,
      type: TransactionType.expense,
      nameEn: 'Electricity & Bills',
      nameBn: 'বিদ্যুৎ ও বিল',
      icon: Icons.bolt_outlined,
      color: AppColors.blushPink,
    ),
    CategoryItem(
      id: 'daily_transport',
      mode: FinanceMode.daily,
      type: TransactionType.expense,
      nameEn: 'Transport',
      nameBn: 'যাতায়াত',
      icon: Icons.directions_bus_outlined,
      color: AppColors.warmTaupe,
    ),
    CategoryItem(
      id: 'daily_food',
      mode: FinanceMode.daily,
      type: TransactionType.expense,
      nameEn: 'Food & Dining',
      nameBn: 'খাবার',
      icon: Icons.restaurant_outlined,
      color: AppColors.blushPink,
    ),
    CategoryItem(
      id: 'daily_health',
      mode: FinanceMode.daily,
      type: TransactionType.expense,
      nameEn: 'Health',
      nameBn: 'স্বাস্থ্য',
      icon: Icons.medical_services_outlined,
      color: AppColors.slateTeal,
    ),
    CategoryItem(
      id: 'daily_other_out',
      mode: FinanceMode.daily,
      type: TransactionType.expense,
      nameEn: 'Other',
      nameBn: 'অন্যান্য',
      icon: Icons.category_outlined,
      color: AppColors.warmTaupe,
    ),

    // ---------------- BUSINESS MODE ----------------
    CategoryItem(
      id: 'biz_sales',
      mode: FinanceMode.business,
      type: TransactionType.income,
      nameEn: 'Product Sales',
      nameBn: 'পণ্য বিক্রয়',
      icon: Icons.storefront_outlined,
      color: AppColors.slateTeal,
    ),
    CategoryItem(
      id: 'biz_customer_pay',
      mode: FinanceMode.business,
      type: TransactionType.income,
      nameEn: 'Customer Payment',
      nameBn: 'কাস্টমার পেমেন্ট',
      icon: Icons.account_balance_wallet_outlined,
      color: AppColors.sageAqua,
    ),
    CategoryItem(
      id: 'biz_service',
      mode: FinanceMode.business,
      type: TransactionType.income,
      nameEn: 'Service Revenue',
      nameBn: 'সার্ভিস আয়',
      icon: Icons.design_services_outlined,
      color: AppColors.slateTeal,
    ),
    CategoryItem(
      id: 'biz_inventory',
      mode: FinanceMode.business,
      type: TransactionType.expense,
      nameEn: 'Inventory / Stock',
      nameBn: 'পণ্য ক্রয়',
      icon: Icons.inventory_2_outlined,
      color: AppColors.slateTeal,
    ),
    CategoryItem(
      id: 'biz_operating',
      mode: FinanceMode.business,
      type: TransactionType.expense,
      nameEn: 'Operating Cost',
      nameBn: 'পরিচালন ব্যয়',
      icon: Icons.settings_suggest_outlined,
      color: AppColors.blushPink,
    ),
    CategoryItem(
      id: 'biz_staff',
      mode: FinanceMode.business,
      type: TransactionType.expense,
      nameEn: 'Staff & Payroll',
      nameBn: 'কর্মচারী বেতন',
      icon: Icons.groups_outlined,
      color: AppColors.sageAqua,
    ),
    CategoryItem(
      id: 'biz_marketing',
      mode: FinanceMode.business,
      type: TransactionType.expense,
      nameEn: 'Marketing & Ads',
      nameBn: 'মার্কেটিং',
      icon: Icons.campaign_outlined,
      color: AppColors.warmTaupe,
    ),
    CategoryItem(
      id: 'biz_delivery',
      mode: FinanceMode.business,
      type: TransactionType.expense,
      nameEn: 'Delivery & Rent',
      nameBn: 'ডেলিভারি ও ভাড়া',
      icon: Icons.local_shipping_outlined,
      color: AppColors.slateTeal,
    ),

    // ---------------- STUDY MODE ----------------
    CategoryItem(
      id: 'study_pocket_in',
      mode: FinanceMode.study,
      type: TransactionType.income,
      nameEn: 'Pocket Money',
      nameBn: 'হাতখরচ (প্রাপ্ত)',
      icon: Icons.savings_outlined,
      color: AppColors.sageAqua,
    ),
    CategoryItem(
      id: 'study_tuition_in',
      mode: FinanceMode.study,
      type: TransactionType.income,
      nameEn: 'Tuition Income',
      nameBn: 'টিউশনি আয়',
      icon: Icons.cast_for_education_outlined,
      color: AppColors.slateTeal,
    ),
    CategoryItem(
      id: 'study_scholarship',
      mode: FinanceMode.study,
      type: TransactionType.income,
      nameEn: 'Scholarship / Grant',
      nameBn: 'বৃত্তি / অনুদান',
      icon: Icons.workspace_premium_outlined,
      color: AppColors.sageAqua,
    ),
    CategoryItem(
      id: 'study_semester',
      mode: FinanceMode.study,
      type: TransactionType.expense,
      nameEn: 'Semester Fee',
      nameBn: 'সেমিস্টার ফি',
      icon: Icons.account_balance_outlined,
      color: AppColors.slateTeal,
      isAcademic: true,
    ),
    CategoryItem(
      id: 'study_books',
      mode: FinanceMode.study,
      type: TransactionType.expense,
      nameEn: 'Books & Notes',
      nameBn: 'বই ও খাতা',
      icon: Icons.menu_book_outlined,
      color: AppColors.sageAqua,
      isAcademic: true,
    ),
    CategoryItem(
      id: 'study_course',
      mode: FinanceMode.study,
      type: TransactionType.expense,
      nameEn: 'Exam & Courses',
      nameBn: 'পরীক্ষা ও কোর্স',
      icon: Icons.fact_check_outlined,
      color: AppColors.warmTaupe,
      isAcademic: true,
    ),
    CategoryItem(
      id: 'study_mess',
      mode: FinanceMode.study,
      type: TransactionType.expense,
      nameEn: 'Mess / Hostel Rent',
      nameBn: 'মেস / হোস্টেল ভাড়া',
      icon: Icons.bed_outlined,
      color: AppColors.blushPink,
      isAcademic: false,
    ),
    CategoryItem(
      id: 'study_meals',
      mode: FinanceMode.study,
      type: TransactionType.expense,
      nameEn: 'Meals & Snacks',
      nameBn: 'খাওয়া ও নাশতা',
      icon: Icons.lunch_dining_outlined,
      color: AppColors.blushPink,
      isAcademic: false,
    ),
    CategoryItem(
      id: 'study_pocket_out',
      mode: FinanceMode.study,
      type: TransactionType.expense,
      nameEn: 'Pocket & Transport',
      nameBn: 'যাতায়াত ও হাতখরচ',
      icon: Icons.directions_transit_outlined,
      color: AppColors.slateTeal,
      isAcademic: false,
    ),
  ];

  static List<CategoryItem> forModeAndType(
    FinanceMode mode,
    TransactionType type,
  ) {
    return all
        .where((item) => item.mode == mode && item.type == type)
        .toList(growable: false);
  }

  static CategoryItem byId(String id, FinanceMode fallbackMode, TransactionType fallbackType) {
    for (final item in all) {
      if (item.id == id) return item;
    }
    return forModeAndType(fallbackMode, fallbackType).first;
  }
}
