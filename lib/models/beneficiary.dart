class Beneficiary {
  const Beneficiary({required this.name, this.allocation = 0});

  factory Beneficiary.fromJson(Map<String, dynamic> json) => Beneficiary(
        name: json['name'] as String,
        allocation: (json['allocation'] as num? ?? 0).toDouble(),
      );

  final String name;

  /// المبلغ المخصص للمستفيد (يُحسب منه المتبقي ونسبة الصرف).
  final double allocation;

  Beneficiary copyWith({double? allocation}) =>
      Beneficiary(name: name, allocation: allocation ?? this.allocation);

  Map<String, dynamic> toJson() => {'name': name, 'allocation': allocation};
}
