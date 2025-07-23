class MenuModel {
  final int id;
  final String name;
  final String description;
  final String imagePath;
  final double price;

  MenuModel({
    required this.id,
    required this.name,
    this.description = '',
    this.imagePath = '',
    required this.price,
  });

  factory MenuModel.fromJson(Map<String, dynamic> json) {
    return MenuModel(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String,
      imagePath: json['image_path'] as String,
      price: (json['price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'image_path': imagePath,
      'price': price,
    };
  }
}