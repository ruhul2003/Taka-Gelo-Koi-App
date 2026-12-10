import '../models/finance_mode.dart';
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
}
