enum LeadStatus {
  newLead('New', 'new'),
  contacted('Contacted', 'contacted'),
  interested('Interested', 'interested'),
  converted('Converted', 'converted'),
  lost('Lost', 'lost');

  const LeadStatus(this.label, this.apiValue);

  final String label;
  final String apiValue;

  static LeadStatus fromApi(String? value) {
    return LeadStatus.values.firstWhere(
      (s) => s.apiValue == value || s.name == value || s.label == value,
      orElse: () => LeadStatus.newLead,
    );
  }
}
