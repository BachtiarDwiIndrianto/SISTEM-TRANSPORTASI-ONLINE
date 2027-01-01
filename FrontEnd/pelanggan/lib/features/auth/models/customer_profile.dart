/// Represents the signed-in customer shown by the app.
class CustomerProfile {
  const CustomerProfile({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
    this.isDemo = false,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final bool isDemo;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'PL';
    if (parts.length == 1) {
      return parts.first.length >= 2
          ? parts.first.substring(0, 2).toUpperCase()
          : parts.first.toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  String get displayPhone {
    if (phone.length < 9) return phone;
    final prefix = phone.substring(0, 4);
    final middle = phone.substring(4, 8);
    final tail = phone.substring(8);
    return '$prefix-$middle-$tail';
  }

  CustomerProfile copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    bool? isDemo,
  }) {
    return CustomerProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      isDemo: isDemo ?? this.isDemo,
    );
  }
}
