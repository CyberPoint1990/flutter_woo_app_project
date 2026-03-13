class CategoryModel {
  final int id;
  final String name;
  final String slug;
  final String image;

  CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.image,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {

    String imageUrl = "";

    if (json["image"] != null) {
      imageUrl = json["image"]["src"] ?? "";
    }

    return CategoryModel(
      id: json["id"] ?? 0,
      name: json["name"] ?? "",
      slug: json["slug"] ?? "",
      image: imageUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "slug": slug,
      "image": image,
    };
  }
}