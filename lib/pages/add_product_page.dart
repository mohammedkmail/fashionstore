import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_service.dart';

class AddProductPage extends StatefulWidget {
  final Product? product;

  const AddProductPage({
    super.key,
    this.product,
  });

  @override
  State<AddProductPage> createState() =>
      _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final nameController = TextEditingController();
  final imageController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final oldPriceController = TextEditingController();
  final colorsController = TextEditingController();

  final List<String> categories = [
    'Shoes',
    'T-Shirts',
    'Jackets',
    'Pants',
    'Hoodies',
  ];

  final List<String> availableSizes = [
    'S',
    'M',
    'L',
    'XL',
    'XXL',
  ];

  String selectedCategory = 'Shoes';
  List<String> selectedSizes = [];

  bool isNew = true;
  bool isPopular = false;
  bool hasDiscount = false;

  @override
  void initState() {
    super.initState();

    final p = widget.product;

    if (p != null) {
      nameController.text = p.name;
      selectedCategory = p.category;
      imageController.text = p.image;
      descriptionController.text = p.description;
      priceController.text = p.price.toString();
      oldPriceController.text = p.oldPrice.toString();
      colorsController.text = p.colors.join(', ');
      selectedSizes = List<String>.from(p.sizes);
      isNew = p.isNew;
      isPopular = p.isPopular;
      hasDiscount = p.oldPrice > 0;
    }
  }

  Future<void> saveProduct() async {
    final name = nameController.text.trim();
    final image = imageController.text.trim();
    final description = descriptionController.text.trim();

    final price =
        double.tryParse(priceController.text.trim()) ?? 0;

    final oldPrice = hasDiscount
        ? double.tryParse(oldPriceController.text.trim()) ?? 0
        : 0.0;

    if (name.isEmpty ||
        image.isEmpty ||
        price <= 0 ||
        selectedSizes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please fill name, image, price and sizes',
          ),
        ),
      );
      return;
    }

    if (hasDiscount && oldPrice <= price) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Old price must be greater than current price',
          ),
        ),
      );
      return;
    }

    final product = Product(
      docId: widget.product?.docId ?? '',
      id: widget.product?.id ??
          DateTime.now().millisecondsSinceEpoch,
      name: name,
      category: selectedCategory,
      image: image,
      description: description,
      price: price,
      oldPrice: oldPrice,
      sizes: selectedSizes,
      colors: colorsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      isNew: isNew,
      isPopular: isPopular,
    );

    if (widget.product == null) {
      await ProductService().addProduct(product);
    } else {
      await ProductService().updateProduct(product);
    }

    if (!mounted) return;

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.product == null
              ? 'Product added successfully'
              : 'Product updated successfully',
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    imageController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    oldPriceController.dispose();
    colorsController.dispose();
    super.dispose();
  }

  Widget field(
      TextEditingController controller,
      String label, {
        bool isNumber = false,
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType:
        isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEdit ? 'Edit Product' : 'Add Product',
        ),
        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          field(
            nameController,
            'Product Name',
          ),

          DropdownButtonFormField<String>(
            value: selectedCategory,
            decoration: const InputDecoration(
              labelText: 'Category',
            ),
            items: categories.map((category) {
              return DropdownMenuItem(
                value: category,
                child: Text(category),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedCategory = value!;
              });
            },
          ),

          const SizedBox(height: 14),

          field(
            imageController,
            'Image URL',
          ),

          field(
            descriptionController,
            'Description',
            maxLines: 3,
          ),

          field(
            priceController,
            'Price',
            isNumber: true,
          ),

          SwitchListTile(
            title: const Text('Has Discount'),
            value: hasDiscount,
            onChanged: (value) {
              setState(() {
                hasDiscount = value;

                if (!hasDiscount) {
                  oldPriceController.clear();
                }
              });
            },
          ),

          if (hasDiscount)
            field(
              oldPriceController,
              'Old Price',
              isNumber: true,
            ),

          const Text(
            'Sizes',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Wrap(
            spacing: 8,
            children: availableSizes.map((size) {
              final selected =
              selectedSizes.contains(size);

              return FilterChip(
                label: Text(size),
                selected: selected,
                onSelected: (value) {
                  setState(() {
                    if (value) {
                      selectedSizes.add(size);
                    } else {
                      selectedSizes.remove(size);
                    }
                  });
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 14),

          field(
            colorsController,
            'Colors example: Black, White, Blue',
          ),

          SwitchListTile(
            title: const Text('New Arrival'),
            value: isNew,
            onChanged: (value) {
              setState(() {
                isNew = value;
              });
            },
          ),

          SwitchListTile(
            title: const Text('Popular Product'),
            value: isPopular,
            onChanged: (value) {
              setState(() {
                isPopular = value;
              });
            },
          ),

          const SizedBox(height: 18),

          ElevatedButton(
            onPressed: saveProduct,
            child: Text(
              isEdit ? 'Update Product' : 'Add Product',
            ),
          ),
        ],
      ),
    );
  }
}