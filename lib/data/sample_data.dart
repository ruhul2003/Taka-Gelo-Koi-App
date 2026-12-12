import '../models/checklist_item.dart';
import '../models/due_item.dart';
import '../models/finance_mode.dart';
import '../models/savings_goal.dart';
import '../models/transaction_item.dart';

class SampleData {
  SampleData._();

  static List<TransactionItem> buildInitial({bool isBengali = true}) {
    final now = DateTime.now();
    DateTime daysAgo(int days, [int hour = 10]) =>
        DateTime(now.year, now.month, now.day - days, hour, 30);

    return [
      // ---------------- DAILY ----------------
      TransactionItem(
        id: 'sample_d_1',
        mode: FinanceMode.daily,
        type: TransactionType.income,
        title: isBengali ? 'টিউশনি পেমেন্ট' : 'Part-time Tuition',
        amount: 15000,
        categoryId: 'daily_tuition',
        paymentMethod: PaymentMethod.bkash,
        date: daysAgo(0, 11),
        note: isBengali ? 'মাসিক বেতন' : 'Monthly tuition fee',
      ),
      TransactionItem(
        id: 'sample_d_2',
        mode: FinanceMode.daily,
        type: TransactionType.expense,
        title: isBengali ? 'সাপ্তাহিক বাজার' : 'Weekly Groceries',
        amount: 1200,
        categoryId: 'daily_groceries',
        paymentMethod: PaymentMethod.cash,
        date: daysAgo(0, 18),
        note: isBengali ? 'চাল, ডাল ও সবজি' : 'Vegetables & essentials',
      ),
      TransactionItem(
        id: 'sample_d_3',
        mode: FinanceMode.daily,
        type: TransactionType.expense,
        title: isBengali ? 'বাসা ভাড়া' : 'House Rent',
        amount: 8500,
        categoryId: 'daily_rent',
        paymentMethod: PaymentMethod.bankCard,
        date: daysAgo(2, 9),
      ),
      TransactionItem(
        id: 'sample_d_4',
        mode: FinanceMode.daily,
        type: TransactionType.expense,
        title: isBengali ? 'বিদ্যুৎ ও ইন্টারনেট বিল' : 'Electricity & Wi-Fi',
        amount: 1450,
        categoryId: 'daily_utilities',
        paymentMethod: PaymentMethod.nagad,
        date: daysAgo(3, 14),
      ),
      TransactionItem(
        id: 'sample_d_5',
        mode: FinanceMode.daily,
        type: TransactionType.expense,
        title: isBengali ? 'মেট্রো ও রিকশা ভাড়া' : 'Metro & Rickshaw',
        amount: 320,
        categoryId: 'daily_transport',
        paymentMethod: PaymentMethod.cash,
        date: daysAgo(4, 17),
      ),

      // ---------------- BUSINESS ----------------
      TransactionItem(
        id: 'sample_b_1',
        mode: FinanceMode.business,
        type: TransactionType.income,
        title: isBengali ? 'অনলাইন অর্ডার বিক্রয়' : 'Online Store Sales',
        amount: 32500,
        categoryId: 'biz_sales',
        paymentMethod: PaymentMethod.bkash,
        date: daysAgo(0, 15),
        counterparty: isBengali ? 'রিটেইল কাস্টমার' : 'Retail Customers',
      ),
      TransactionItem(
        id: 'sample_b_2',
        mode: FinanceMode.business,
        type: TransactionType.income,
        title: isBengali ? 'ইনভয়েস পেমেন্ট #104' : 'Invoice Payment #104',
        amount: 18000,
        categoryId: 'biz_customer_pay',
        paymentMethod: PaymentMethod.bankCard,
        date: daysAgo(1, 13),
        counterparty: isBengali ? 'ফারিহা বুটিকস' : 'Fariha Boutiques',
      ),
      TransactionItem(
        id: 'sample_b_3',
        mode: FinanceMode.business,
        type: TransactionType.expense,
        title: isBengali ? 'পাইকারি পণ্য ক্রয়' : 'Wholesale Inventory',
        amount: 21000,
        categoryId: 'biz_inventory',
        paymentMethod: PaymentMethod.bankCard,
        date: daysAgo(2, 11),
        counterparty: isBengali ? 'ইসলামপুর ট্রেডার্স' : 'Islampur Traders',
      ),
      TransactionItem(
        id: 'sample_b_4',
        mode: FinanceMode.business,
        type: TransactionType.expense,
        title: isBengali ? 'ফেসবুক অ্যাডস ও প্রচার' : 'Social Media Ads',
        amount: 3500,
        categoryId: 'biz_marketing',
        paymentMethod: PaymentMethod.bankCard,
        date: daysAgo(3, 19),
      ),
      TransactionItem(
        id: 'sample_b_5',
        mode: FinanceMode.business,
        type: TransactionType.expense,
        title: isBengali ? 'কুরিয়ার ও প্যাকেজিং' : 'Courier & Packaging',
        amount: 2200,
        categoryId: 'biz_delivery',
        paymentMethod: PaymentMethod.nagad,
        date: daysAgo(4, 16),
      ),

      // ---------------- STUDY ----------------
      TransactionItem(
        id: 'sample_s_1',
        mode: FinanceMode.study,
        type: TransactionType.income,
        title: isBengali ? 'মাসিক হাতখরচ' : 'Monthly Pocket Money',
        amount: 8000,
        categoryId: 'study_pocket_in',
        paymentMethod: PaymentMethod.bkash,
        date: daysAgo(1, 10),
      ),
      TransactionItem(
        id: 'sample_s_2',
        mode: FinanceMode.study,
        type: TransactionType.income,
        title: isBengali ? 'হোম টিউশনি' : 'Home Tutoring',
        amount: 6000,
        categoryId: 'study_tuition_in',
        paymentMethod: PaymentMethod.cash,
        date: daysAgo(2, 18),
      ),
      TransactionItem(
        id: 'sample_s_3',
        mode: FinanceMode.study,
        type: TransactionType.expense,
        title: isBengali ? 'মেস ও মিল বিল' : 'Mess & Meal Bill',
        amount: 4200,
        categoryId: 'study_mess',
        paymentMethod: PaymentMethod.cash,
        date: daysAgo(0, 12),
      ),
      TransactionItem(
        id: 'sample_s_4',
        mode: FinanceMode.study,
        type: TransactionType.expense,
        title: isBengali ? 'সেমিস্টার রেজিস্ট্রেশন ফি' : 'Semester Registration Fee',
        amount: 3500,
        categoryId: 'study_semester',
        paymentMethod: PaymentMethod.bankCard,
        date: daysAgo(3, 11),
      ),
      TransactionItem(
        id: 'sample_s_5',
        mode: FinanceMode.study,
        type: TransactionType.expense,
        title: isBengali ? 'রেফারেন্স বই ও ফটোকপি' : 'Reference Books & Print',
        amount: 950,
        categoryId: 'study_books',
        paymentMethod: PaymentMethod.cash,
        date: daysAgo(4, 15),
      ),
    ];
  }

  static List<DueItem> buildInitialDues({bool isBengali = true}) {
    final now = DateTime.now();
    DateTime daysAgo(int days) => DateTime(now.year, now.month, now.day - days, 11);
    DateTime daysAhead(int days) => DateTime(now.year, now.month, now.day + days);

    return [
      DueItem(
        id: 'sample_due_d_1',
        mode: FinanceMode.daily,
        type: DueType.receivable,
        personName: isBengali ? 'রাহিম (বন্ধু)' : 'Rahim (Friend)',
        amount: 1500,
        createdAt: daysAgo(3),
        dueDate: daysAhead(4),
        note: isBengali ? 'ডিনার বিল শেয়ার' : 'Dinner bill share',
      ),
      DueItem(
        id: 'sample_due_d_2',
        mode: FinanceMode.daily,
        type: DueType.payable,
        personName: isBengali ? 'বাসার মালিক (গ্যাস বিল)' : 'Landlord (Gas Bill)',
        amount: 1080,
        createdAt: daysAgo(1),
        dueDate: daysAhead(2),
        note: isBengali ? 'চলতি মাসের বিল' : 'This month utility',
      ),
      DueItem(
        id: 'sample_due_b_1',
        mode: FinanceMode.business,
        type: DueType.receivable,
        personName: isBengali ? 'করিম ট্রেডার্স (বাকি)' : 'Karim Traders (Baki)',
        amount: 4500,
        createdAt: daysAgo(2),
        dueDate: daysAhead(7),
        note: isBengali ? 'ইনভয়েস #১০৪২ বাকি' : 'Invoice #1042 balance',
      ),
      DueItem(
        id: 'sample_due_b_2',
        mode: FinanceMode.business,
        type: DueType.payable,
        personName: isBengali ? 'ইসলামপুর পাইকারি স্টোর' : 'Islampur Wholesale',
        amount: 3200,
        createdAt: daysAgo(4),
        dueDate: daysAhead(3),
        note: isBengali ? 'স্টক বাকি' : 'Stock credit due',
      ),
      DueItem(
        id: 'sample_due_s_1',
        mode: FinanceMode.study,
        type: DueType.receivable,
        personName: isBengali ? 'সজীব (মেস)' : 'Sajib (Messmate)',
        amount: 800,
        createdAt: daysAgo(2),
        dueDate: daysAhead(6),
        note: isBengali ? 'বাজার ও ওয়াই-ফাই শেয়ার' : 'Bazaar & Wi-Fi split',
      ),
    ];
  }

  static List<SavingsGoal> buildInitialGoals({bool isBengali = true}) {
    final now = DateTime.now();
    DateTime daysAgo(int days) => DateTime(now.year, now.month, now.day - days, 10);
    DateTime monthsAhead(int months) =>
        DateTime(now.year, now.month + months, now.day);

    return [
      SavingsGoal(
        id: 'sample_goal_d_1',
        mode: FinanceMode.daily,
        title: isBengali ? 'জরুরি তহবিল' : 'Emergency Fund',
        targetAmount: 25000,
        savedAmount: 8500,
        createdAt: daysAgo(10),
        targetDate: monthsAhead(4),
        note: isBengali ? 'অপ্রত্যাশিত খরচের জন্য' : 'Safety buffer for essentials',
      ),
      SavingsGoal(
        id: 'sample_goal_d_2',
        mode: FinanceMode.daily,
        title: isBengali ? 'ঈদ ও পরিবার ফান্ড' : 'Family & Eid Fund',
        targetAmount: 15000,
        savedAmount: 5000,
        createdAt: daysAgo(5),
        targetDate: monthsAhead(2),
      ),
      SavingsGoal(
        id: 'sample_goal_b_1',
        mode: FinanceMode.business,
        title: isBengali ? 'ব্যবসায়িক মূলধন বৃদ্ধি' : 'Business Inventory Buffer',
        targetAmount: 50000,
        savedAmount: 18000,
        createdAt: daysAgo(12),
        targetDate: monthsAhead(3),
      ),
      SavingsGoal(
        id: 'sample_goal_s_1',
        mode: FinanceMode.study,
        title: isBengali ? 'নতুন ল্যাপটপ তহবিল' : 'New Laptop Fund',
        targetAmount: 55000,
        savedAmount: 16500,
        createdAt: daysAgo(14),
        targetDate: monthsAhead(6),
      ),
    ];
  }

  static List<ChecklistItem> buildInitialChecklist({bool isBengali = true}) {
    final now = DateTime.now();
    DateTime hoursAgo(int hours) => now.subtract(Duration(hours: hours));

    return [
      ChecklistItem(
        id: 'sample_chk_d_1',
        mode: FinanceMode.daily,
        title: isBengali ? 'সাপ্তাহিক চাল ও ডাল' : 'Rice & Lentils (5kg)',
        estimatedAmount: 650,
        createdAt: hoursAgo(2),
      ),
      ChecklistItem(
        id: 'sample_chk_d_2',
        mode: FinanceMode.daily,
        title: isBengali ? 'ওয়াই-ফাই ও গ্যাস বিল' : 'Broadband & Gas Bill',
        estimatedAmount: 1200,
        createdAt: hoursAgo(5),
      ),
      ChecklistItem(
        id: 'sample_chk_d_3',
        mode: FinanceMode.daily,
        title: isBengali ? 'বাসা ভাড়া রসিদ সংগ্রহ' : 'Collect Rent Receipt',
        isChecked: true,
        createdAt: hoursAgo(12),
      ),
      ChecklistItem(
        id: 'sample_chk_b_1',
        mode: FinanceMode.business,
        title: isBengali ? 'প্যাকেজিং বক্স অর্ডার' : 'Order Packaging Boxes',
        estimatedAmount: 1800,
        createdAt: hoursAgo(3),
      ),
      ChecklistItem(
        id: 'sample_chk_b_2',
        mode: FinanceMode.business,
        title: isBengali ? 'কুরিয়ার পেমেন্ট মিলানো' : 'Reconcile Courier COD',
        createdAt: hoursAgo(8),
      ),
      ChecklistItem(
        id: 'sample_chk_s_1',
        mode: FinanceMode.study,
        title: isBengali ? 'ল্যাব শিট প্রিন্ট' : 'Print Lab Sheets',
        estimatedAmount: 180,
        createdAt: hoursAgo(4),
      ),
      ChecklistItem(
        id: 'sample_chk_s_2',
        mode: FinanceMode.study,
        title: isBengali ? 'মেস মিল হিসাব পরিশোধ' : 'Pay Mess Meal Balance',
        estimatedAmount: 1500,
        createdAt: hoursAgo(9),
      ),
    ];
  }
}
