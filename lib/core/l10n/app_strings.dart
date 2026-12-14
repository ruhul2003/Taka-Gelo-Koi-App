import '../../models/finance_mode.dart';

class AppStrings {
  const AppStrings(this.isBn);

  final bool isBn;

  String get appName => isBn ? 'টাকা গেল কই ?' : 'Taka Gelo Koi';
  String get appSubtitle =>
      isBn ? 'স্মার্ট পার্সোনাল ফাইন্যান্স ম্যানেজার' : 'Smart Personal Finance Manager';

  // Bottom navigation tabs
  String get navDashboard => isBn ? 'হোম' : 'Home';
  String get navLedger => isBn ? 'লেজার' : 'Ledger';
  String get navAnalytics => isBn ? 'বিশ্লেষণ' : 'Analytics';
  String get navSettings => isBn ? 'সেটিংস' : 'Settings';

  // Mode names & descriptions
  String modeLabel(FinanceMode mode) {
    switch (mode) {
      case FinanceMode.daily:
        return isBn ? 'দৈনন্দিন' : 'Daily';
      case FinanceMode.business:
        return isBn ? 'ব্যবসা' : 'Business';
      case FinanceMode.study:
        return isBn ? 'পড়াশোনা' : 'Study';
    }
  }

  String modeFullTitle(FinanceMode mode) {
    switch (mode) {
      case FinanceMode.daily:
        return isBn ? 'দৈনন্দিন জীবন ড্যাশবোর্ড' : 'Daily Life Dashboard';
      case FinanceMode.business:
        return isBn ? 'ব্যবসায়িক হিসাব ড্যাশবোর্ড' : 'Business Accounting';
      case FinanceMode.study:
        return isBn ? 'শিক্ষার্থীদের বাজেট মোড' : 'Student Budget Mode';
    }
  }

  String modeDescription(FinanceMode mode) {
    switch (mode) {
      case FinanceMode.daily:
        return isBn
            ? 'বাজার, বাসা ভাড়া, বিল ও নিয়মিত খরচ ট্র্যাক করুন'
            : 'Track groceries, rent, bills & daily spending';
      case FinanceMode.business:
        return isBn
            ? 'মোট বিক্রয়, পরিচালন ব্যয় ও লাভ-ক্ষতির হিসাব'
            : 'Monitor sales, operating costs & profit margin';
      case FinanceMode.study:
        return isBn
            ? 'পড়াশোনা ও হাতখরচ বিভাজন এবং বাজেট প্রগ্রেস'
            : 'Split academic vs pocket costs with budget caps';
    }
  }

  // Summary metrics
  String get currentBalance => isBn ? 'বর্তমান ব্যালেন্স' : 'Current Balance';
  String get allModesBalance => isBn ? 'সর্বমোট' : 'All Modes';
  String get remainingBalance => isBn ? 'অবশিষ্ট ব্যালেন্স' : 'Remaining Balance';
  String get netProfitLoss => isBn ? 'নিট লাভ / ক্ষতি' : 'Net Profit / Loss';
  String get totalIncome => isBn ? 'মোট আয়' : 'Total Income';
  String get totalExpense => isBn ? 'মোট ব্যয়' : 'Total Expense';
  String get totalSales => isBn ? 'মোট বিক্রয় ও আয়' : 'Total Revenue';
  String get operatingExpenses => isBn ? 'পরিচালন ব্যয়' : 'Operating Costs';
  String get profitMargin => isBn ? 'লাভের মার্জিন' : 'Profit Margin';
  String get savingsRate => isBn ? 'সঞ্চয়ের হার' : 'Savings Rate';
  String get recentTransactions => isBn ? 'সাম্প্রতিক হিসাব' : 'Recent Entries';
  String get seeAll => isBn ? 'সব দেখুন' : 'See all';
  String get quickAdd => isBn ? 'দ্রুত এন্ট্রি' : 'Quick Entry';

  // Period filters
  String get periodToday => isBn ? 'আজ' : 'Today';
  String get periodWeek => isBn ? 'এই সপ্তাহ' : 'This Week';
  String get periodMonth => isBn ? 'এই মাস' : 'This Month';
  String get periodAll => isBn ? 'সব সময়' : 'All Time';

  // Transaction types
  String get expense => isBn ? 'ব্যয় (খরচ)' : 'Expense';
  String get income => isBn ? 'আয়' : 'Income';
  String get all => isBn ? 'সব' : 'All';

  // Business revenue filter
  String get businessFilterAll => isBn ? 'সব হিসাব' : 'All Entries';
  String get businessFilterSales => isBn ? 'বিক্রয়' : 'Sales';
  String get businessFilterCustomer => isBn ? 'কাস্টমার পেমেন্ট' : 'Customer Pay';
  String get businessFilterOperating => isBn ? 'পরিচালন ব্যয়' : 'Operating';

  // Study specific
  String get studySplitTitle =>
      isBn ? 'পড়াশোনা বনাম হাতখরচ বিভাজন' : 'Academic vs Pocket Split';
  String get academicExpenses => isBn ? 'পড়াশোনা খরচ' : 'Academic';
  String get pocketExpenses => isBn ? 'হাতখরচ ও মেস' : 'Pocket & Living';
  String get monthlyBudgetTitle =>
      isBn ? 'মাসিক বাজেট প্রগ্রেস' : 'Monthly Budget Progress';
  String get budgetRemaining => isBn ? 'বাজেট বাকি' : 'Remaining';
  String get budgetExceeded => isBn ? 'বাজেট অতিক্রম করেছে' : 'Over budget';
  String get editBudget => isBn ? 'বাজেট সেট করুন' : 'Set Budget';

  // Entry form
  String get addTransactionTitle => isBn ? 'নতুন হিসাব যোগ করুন' : 'Add Entry';
  String get editTransactionTitle => isBn ? 'হিসাব সম্পাদনা করুন' : 'Edit Entry';
  String get amountLabel => isBn ? 'টাকার পরিমাণ' : 'Amount';
  String get titleLabel => isBn ? 'বিবরণ / শিরোনাম' : 'Title / Description';
  String get titleHint =>
      isBn ? 'যেমন: সাপ্তাহিক বাজার বা টিউশনি' : 'e.g. Weekly groceries or Tuition';
  String get categoryLabel => isBn ? 'ক্যাটাগরি' : 'Category';
  String get paymentMethodLabel => isBn ? 'পেমেন্ট মাধ্যম' : 'Payment Method';
  String get dateLabel => isBn ? 'তারিখ' : 'Date';
  String get counterpartyLabel =>
      isBn ? 'কাস্টমার / সরবরাহকারী (ঐচ্ছিক)' : 'Customer / Party (Optional)';
  String get noteLabel => isBn ? 'নোট (ঐচ্ছিক)' : 'Note (Optional)';
  String get saveEntry => isBn ? 'হিসাবে সংরক্ষণ করুন' : 'Save Entry';
  String get updateEntry => isBn ? 'আপডেট করুন' : 'Update Entry';
  String get deleteEntry => isBn ? 'মুছে ফেলুন' : 'Delete';
  String get undo => isBn ? 'ফিরিয়ে আনুন' : 'Undo';
  String get entryDeleted => isBn ? 'হিসাব মুছে ফেলা হয়েছে' : 'Entry deleted';
  String get invalidAmount =>
      isBn ? 'সঠিক টাকার পরিমাণ লিখুন' : 'Enter a valid amount';
  String get emptyTitleError =>
      isBn ? 'সংক্ষিপ্ত বিবরণ লিখুন' : 'Please enter a title';

  // Ledger & search
  String get searchHint =>
      isBn ? 'শিরোনাম, নোট বা কাস্টমার খুঁজুন...' : 'Search title, note or party...';
  String get noTransactionsTitle =>
      isBn ? 'কোনো হিসাব পাওয়া যায়নি' : 'No entries yet';
  String get noTransactionsSubtitle => isBn
      ? 'নিচের + বাটনে ট্যাপ করে আপনার প্রথম আয় বা খরচ যোগ করুন।'
      : 'Tap the + button below to record your first income or expense.';

  // Analytics
  String get cashflowTitle => isBn ? '৭ দিনের আয় বনাম ব্যয়' : '7-Day Cashflow';
  String get categoryBreakdown =>
      isBn ? 'ক্যাটাগরি অনুযায়ী খরচ' : 'Expense Breakdown';
  String get insightsTitle => isBn ? 'মূল বিশ্লেষণ' : 'Key Insights';
  String get topCategory => isBn ? 'সর্বোচ্চ ব্যয়ের খাত' : 'Top Spending Category';
  String get avgDailySpend => isBn ? 'গড় দৈনিক ব্যয়' : 'Avg. Daily Spend';
  String get entryCount => isBn ? 'মোট এন্ট্রি' : 'Total Entries';
  String get noExpenseChart =>
      isBn ? 'চার্ট দেখানোর জন্য কোনো ব্যয়ের তথ্য নেই' : 'Add expenses to view breakdown';

  // Settings & Data
  String get appearance => isBn ? 'থিম ও প্রদর্শন' : 'Appearance & Language';
  String get themeMode => isBn ? 'থিম মোড' : 'Theme Mode';
  String get themeDark => isBn ? 'ডার্ক' : 'Dark';
  String get themeLight => isBn ? 'লাইট' : 'Light';
  String get themeSystem => isBn ? 'সিস্টেম' : 'System';
  String get language => isBn ? 'ভাষা' : 'Language';
  String get currency => isBn ? 'মুদ্রা' : 'Currency';
  String get budgetPreferences => isBn ? 'মোডভিত্তিক মাসিক বাজেট' : 'Monthly Mode Budgets';
  String get dataManagement => isBn ? 'ডাটা ও ব্যাকআপ' : 'Data & Backup';
  String get loadSampleData => isBn ? 'ডেমো ডাটা লোড করুন' : 'Load Demo Data';
  String get loadSampleSubtitle => isBn
      ? 'দৈনন্দিন, ব্যবসা ও পড়াশোনার নমুনা হিসাব যোগ করুন'
      : 'Populate Daily, Business & Study sample entries';
  String get exportJson => isBn ? 'JSON এক্সপোর্ট / কপি' : 'Export JSON Backup';
  String get exportCsv => isBn ? 'CSV এক্সপোর্ট / কপি' : 'Export CSV Report';
  String get clearAllData => isBn ? 'সব ডাটা মুছুন' : 'Reset All Data';
  String get clearConfirmTitle =>
      isBn ? 'সব হিসাব মুছে ফেলবেন?' : 'Clear all transactions?';
  String get clearConfirmBody => isBn
      ? 'এতে আপনার সংরক্ষিত সব আয় ও ব্যয়ের তালিকা মুছে যাবে।'
      : 'This will permanently remove all locally stored transactions.';
  String get cancel => isBn ? 'বাতিল' : 'Cancel';
  String get confirm => isBn ? 'নিশ্চিত করুন' : 'Confirm';
  String get change => isBn ? 'পরিবর্তন' : 'Change';
  String get selectMode => isBn ? 'হিসাবের ধরন নির্বাচন করুন' : 'Select Finance Mode';
  String get copiedToClipboard =>
      isBn ? 'ক্লিপবোর্ডে কপি করা হয়েছে' : 'Copied to clipboard';
  String get demoLoadedMsg =>
      isBn ? 'ডেমো ডাটা লোড করা হয়েছে' : 'Sample demo data loaded';
  String get profileName => isBn ? 'ব্যবহারকারীর নাম' : 'Display Name';

  // Dues & Savings Goals
  String get navDuesGoals => isBn ? 'বাকি ও লক্ষ্য' : 'Dues & Goals';
  String get duesTitle => isBn ? 'পাওনা ও দেনা' : 'Dues & Loans';
  String get goalsTitle => isBn ? 'সঞ্চয় লক্ষ্য' : 'Savings Goals';
  String get receivableLabel => isBn ? 'পাবো (পাওনা)' : 'Receivable';
  String get payableLabel => isBn ? 'দিবো (দেনা)' : 'Payable';
  String get settledLabel => isBn ? 'পরিশোধিত' : 'Settled';
  String get openLabel => isBn ? 'বাকি' : 'open';
  String get addDue => isBn ? 'নতুন বাকি যোগ' : 'Add Due';
  String get personNameLabel => isBn ? 'ব্যক্তি / কাস্টমার নাম' : 'Person / Party';
  String get personNameHint =>
      isBn ? 'যেমন: রাহিম বা করিম স্টোর' : 'e.g. Rahim or Karim Store';
  String get dueDateOptional => isBn ? 'পরিশোধের তারিখ (ঐচ্ছিক)' : 'Due Date (Optional)';
  String get settleDue => isBn ? 'পরিশোধ' : 'Settle';
  String get settleConfirmTitle => isBn ? 'বাকি পরিশোধ নিশ্চিত করুন' : 'Settle Due';
  String get recordInLedger =>
      isBn ? 'লেজারে আয়/ব্যয় হিসেবে যোগ করুন' : 'Also record in ledger';
  String get noDuesTitle => isBn ? 'কোনো পাওনা বা দেনা নেই' : 'No dues recorded';
  String get noDuesSubtitle => isBn
      ? 'বন্ধু, মেস বা ব্যবসার বাকি হিসাব রাখতে নতুন যোগ করুন।'
      : 'Track money lent, borrowed, or customer baki here.';

  String get addGoal => isBn ? 'নতুন লক্ষ্য' : 'New Goal';
  String get goalTitleLabel => isBn ? 'লক্ষ্যের নাম' : 'Goal Title';
  String get goalTitleHint =>
      isBn ? 'যেমন: জরুরি তহবিল বা ল্যাপটপ' : 'e.g. Emergency Fund or Laptop';
  String get targetAmountLabel => isBn ? 'লক্ষ্যমাত্রা (টাকা)' : 'Target Amount';
  String get savedAmountLabel => isBn ? 'জমাকৃত টাকা' : 'Saved So Far';
  String get totalSavedLabel => isBn ? 'মোট সঞ্চয়' : 'Total Saved';
  String get targetDateOptional =>
      isBn ? 'টার্গেট তারিখ (ঐচ্ছিক)' : 'Target Date (Optional)';
  String get addFunds => isBn ? 'টাকা জমা' : 'Add Funds';
  String get goalCompleted => isBn ? 'সম্পন্ন' : 'Completed';
  String get noGoalsTitle => isBn ? 'কোনো সঞ্চয় লক্ষ্য নেই' : 'No savings goals yet';
  String get noGoalsSubtitle => isBn
      ? 'জরুরি ফান্ড বা পছন্দের কিছুর জন্য সঞ্চয় লক্ষ্য তৈরি করুন।'
      : 'Create a savings jar for emergencies, gear, or capital.';

  // Alerts & Quick Actions
  String get addIncomeShort => isBn ? 'আয় যোগ' : 'Add Income';
  String get addExpenseShort => isBn ? 'ব্যয় যোগ' : 'Add Expense';
  String get backupShort => isBn ? 'ব্যাকআপ' : 'Backup';
  String get alertsTitle => isBn ? 'সতর্কতা' : 'Alerts';
  String get alertsEmptyTitle =>
      isBn ? 'কোনো সতর্কতা নেই' : 'All caught up';
  String get alertsEmptySubtitle => isBn
      ? 'আগামী ৩ দিনের মধ্যে কোনো দেনা বাকি নেই এবং ব্যালেন্স ঠিক আছে।'
      : 'No payables due within 3 days and balance looks healthy.';
  String get lowBalanceLimit =>
      isBn ? 'কম ব্যালেন্স সতর্কতা সীমা' : 'Low Balance Alert Limit';
  String get alertsOff => isBn ? 'বন্ধ' : 'Off';

  // Auth / Sign Up & Sign In
  String get signOutLabel => isBn ? 'সাইন আউট' : 'Sign Out';
  String get createAccountTitle => isBn ? 'নতুন অ্যাকাউন্ট' : 'Create Account';
  String get createAccountSubtitle =>
      isBn ? 'হিসাব শুরু করতে সাইন আপ করুন' : 'Sign up to get started';
  String get welcomeBackTitle => isBn ? 'আবার স্বাগতম' : 'Welcome Back';
  String get welcomeBackSubtitle =>
      isBn ? 'চালিয়ে যেতে সাইন ইন করুন' : 'Sign in to continue';
  String get fullNameHint => isBn ? 'পূর্ণ নাম' : 'Full Name';
  String get usernameOrEmailHint =>
      isBn ? 'ইউজারনেম বা ইমেইল' : 'Username or Email';
  String get passwordHint => isBn ? 'পাসওয়ার্ড' : 'Password';
  String get rememberMeLabel => isBn ? 'মনে রাখুন' : 'Remember Me';
  String get forgotPasswordLabel =>
      isBn ? 'পাসওয়ার্ড ভুলে গেছেন?' : 'Forgot Password?';
  String get signUpButton => isBn ? 'সাইন আপ' : 'Sign Up';
  String get loginButton => isBn ? 'লগইন' : 'Login';
  String get orContinueWith =>
      isBn ? 'অথবা এর মাধ্যমে চালিয়ে যান' : 'OR CONTINUE WITH';
  String get alreadyHaveAccount =>
      isBn ? 'আগে থেকেই অ্যাকাউন্ট আছে? সাইন ইন' : 'Already have an account? Sign In';
  String get needAccount =>
      isBn ? 'অ্যাকাউন্ট নেই? সাইন আপ করুন' : "Don't have an account? Sign Up";
  String get authTagline =>
      isBn ? 'হিসাব • সঞ্চয় • একসাথে এগিয়ে চলা' : 'TRACK • SAVE • GROW TOGETHER';

  // Checklist
  String get checklistTitle => isBn ? 'চেকলিস্ট' : 'Checklist';
  String get addChecklistItem => isBn ? 'আইটেম যোগ' : 'Add Item';
  String get checklistTitleHint =>
      isBn ? 'যেমন: বাজার বা ওয়াই-ফাই বিল' : 'e.g. Groceries or Wi-Fi Bill';
  String get estimatedCostOptional =>
      isBn ? 'সম্ভাব্য খরচ (ঐচ্ছিক)' : 'Estimated Cost (Optional)';
  String get pendingLabel => isBn ? 'বাকি' : 'Pending';
  String get completedLabel => isBn ? 'সম্পন্ন' : 'Done';
  String get clearDoneLabel => isBn ? 'সম্পন্ন মুছুন' : 'Clear Done';
  String get logExpenseLabel => isBn ? 'খরচে যোগ' : 'Log Expense';
  String get remainingEstimateLabel =>
      isBn ? 'বাকি আনুমানিক খরচ' : 'Remaining Estimate';
  String get totalPlannedLabel => isBn ? 'মোট তালিকা' : 'Total Planned';
  String get noChecklistTitle =>
      isBn ? 'কোনো চেকলিস্ট আইটেম নেই' : 'No checklist items';
  String get noChecklistSubtitle => isBn
      ? 'বাজার, বিল বা দরকারি কাজের তালিকা এখানে যোগ করুন।'
      : 'Track shopping lists, bills to pay, or quick money to-dos.';

  // PDF Reports & Start New Month
  String get exportPdf => isBn ? 'PDF রিপোর্ট এক্সপোর্ট' : 'Export PDF Report';
  String get pdfReportTitle => isBn ? 'PDF আর্থিক রিপোর্ট' : 'PDF Finance Report';
  String get monthlyReport => isBn ? 'মাসিক' : 'Monthly';
  String get yearlyReport => isBn ? 'বার্ষিক' : 'Yearly';
  String get selectMonth => isBn ? 'মাস নির্বাচন' : 'Select Month';
  String get selectYear => isBn ? 'বছর নির্বাচন' : 'Select Year';
  String get reportScope => isBn ? 'হিসাবের পরিসর' : 'Report Scope';
  String get allModesLabel => isBn ? 'সব মোড' : 'All Modes';
  String get shareOrSavePdf => isBn ? 'শেয়ার / সেভ PDF' : 'Share / Save PDF';
  String get previewOrPrintPdf => isBn ? 'প্রিভিউ / প্রিন্ট' : 'Preview / Print';
  String get noEntriesInPeriod => isBn
      ? 'এই সময়ে কোনো লেনদেন পাওয়া যায়নি'
      : 'No transactions found for this period';

  String get startNewMonth => isBn ? 'নতুন মাস শুরু' : 'Start New Month';
  String get startNewMonthSubtitle => isBn
      ? 'বর্তমান ব্যালেন্স সাথে রেখে বা শূন্য থেকে নতুন মাসের হিসাব শুরু করুন'
      : 'Begin a fresh monthly cycle with or without carrying balance forward';
  String get carryForwardBalance =>
      isBn ? 'আগের ব্যালেন্স জের হিসেবে রাখুন' : 'Carry forward closing balance';
  String get closingBalanceLabel =>
      isBn ? 'সমাপনী ব্যালেন্স' : 'Closing Balance';
  String get newMonthStartedMsg =>
      isBn ? 'নতুন মাসের হিসাব শুরু হয়েছে' : 'New month started successfully';
  String get exportClosingPdfFirst =>
      isBn ? 'আগে চলতি মাসের PDF রিপোর্ট নিন' : 'Export Closing PDF First';
}
