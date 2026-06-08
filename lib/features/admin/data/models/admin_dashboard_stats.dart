class AdminDashboardStats {
  const AdminDashboardStats({
    required this.totalUsers,
    required this.totalLabResults,
    required this.totalMedicalTests,
    required this.criticalResultsCount,
  });

  const AdminDashboardStats.empty()
      : totalUsers = 0,
        totalLabResults = 0,
        totalMedicalTests = 0,
        criticalResultsCount = 0;

  final int totalUsers;
  final int totalLabResults;
  final int totalMedicalTests;
  final int criticalResultsCount;
}
