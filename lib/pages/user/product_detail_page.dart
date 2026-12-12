import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../view_model/product_viewmodel.dart';
import '../../model/product_model.dart';

class ProductDetailPage extends StatelessWidget {
  final int? productId;

  const ProductDetailPage({super.key, this.productId});

  @override
  Widget build(BuildContext context) {
    final id = productId ??
        (ModalRoute.of(context)?.settings.arguments as int?);

    if (id == null) {
      return const Scaffold(
        body: Center(child: Text('Invalid product')),
      );
    }

    return ChangeNotifierProvider(
      create: (_) => ProductViewModel()..fetchProductById(id),
      child: Consumer<ProductViewModel>(
        builder: (context, productVm, _) {
          if (productVm.isDetailLoading) {
            return Scaffold(
              backgroundColor: Colors.grey[50],
              appBar: AppBar(title: const Text('Product Details')),
              body: const Center(child: CircularProgressIndicator()),
            );
          }

          if (productVm.detailError != null) {
            return Scaffold(
              backgroundColor: Colors.grey[50],
              appBar: AppBar(title: const Text('Product Details')),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Failed to load product',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      productVm.detailError!,
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => productVm.fetchProductById(id),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final product = productVm.selectedProduct;
          if (product == null) {
            return Scaffold(
              backgroundColor: Colors.grey[50],
              body: const Center(child: Text('Product not found')),
            );
          }

          return Scaffold(
            backgroundColor: Colors.grey[50],
            body: _ProductDetailBody(product: product),
          );
        },
      ),
    );
  }
}

class _ProductDetailBody extends StatelessWidget {
  final ProductModel product;

  const _ProductDetailBody({required this.product});

  @override
  Widget build(BuildContext context) {
    final discount = product.discountPercentage;
    final discountedPrice = product.price * (1 - discount / 100);
    final savings = product.price - discountedPrice;
    final statusColor = product.availabilityStatus == 'In Stock'
        ? Colors.green
        : Colors.orange;
    final primaryImage = product.images.isNotEmpty
        ? product.images.first
        : product.thumbnail;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 300,
          floating: false,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: CachedNetworkImage(
              imageUrl: primaryImage,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: Colors.grey[200],
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (context, url, error) => Container(
                color: Colors.grey[200],
                child: const Center(
                  child: Icon(Icons.broken_image_outlined, size: 64),
                ),
              ),
            ),
          ),
          actions: [
            IconButton(icon: const Icon(Icons.share), onPressed: () {}),
            IconButton(
              icon: const Icon(Icons.favorite_border),
              onPressed: () {},
            ),
          ],
        ),
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.title,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusColor.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      product.availabilityStatus,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: statusColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blue[50],
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      product.category,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.blue[700],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '\$${discountedPrice.toStringAsFixed(2)}',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green[700],
                                  ),
                            ),
                            if (discount > 0) ...[
                              const SizedBox(height: 4),
                              Text(
                                '\$${product.price.toStringAsFixed(2)}',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      decoration: TextDecoration.lineThrough,
                                      color: Colors.grey,
                                    ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green[50],
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '${discount.toStringAsFixed(0)}% OFF',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.green[700],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Save \$${savings.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.green[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoChip(
                            context,
                            icon: Icons.store,
                            label: product.brand,
                          ),
                        ),
                        Expanded(
                          child: _buildInfoChip(
                            context,
                            icon: Icons.inventory,
                            label: 'SKU: ${product.sku}',
                          ),
                        ),
                        Expanded(
                          child: _buildInfoChip(
                            context,
                            icon: Icons.star,
                            label: '${product.rating.toStringAsFixed(1)} ⭐',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Text(
                          'Quantity',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove),
                                onPressed: () {},
                                constraints: const BoxConstraints(),
                                padding: EdgeInsets.zero,
                              ),
                              const Text('1'),
                              IconButton(
                                icon: const Icon(Icons.add),
                                onPressed: () {},
                                constraints: const BoxConstraints(),
                                padding: EdgeInsets.zero,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.shopping_cart_outlined),
                        label: const Text('Add to Cart'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[700],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.badge_outlined),
                        label: const Text('Buy Now'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.green[700],
                          side: BorderSide(color: Colors.green[700]!),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _buildSectionTitle(context, 'Product Details'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildDetailRow(
                  context,
                  label: 'Description',
                  value: product.description,
                  multiline: true,
                ),
              ),
              _buildSectionTitle(context, 'Specifications'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _buildDetailRow(
                      context,
                      label: 'Brand',
                      value: product.brand,
                    ),
                    _buildDetailRow(context, label: 'SKU', value: product.sku),
                    _buildDetailRow(
                      context,
                      label: 'Weight',
                      value: '${product.weight} kg',
                    ),
                    _buildDetailRow(
                      context,
                      label: 'Stock',
                      value: '${product.stock} units',
                    ),
                    _buildDetailRow(
                      context,
                      label: 'Minimum Order Qty',
                      value: '${product.minimumOrderQuantity}',
                    ),
                    _buildDetailRow(
                      context,
                      label: 'Rating',
                      value: '${product.rating.toStringAsFixed(1)} / 5',
                    ),
                    _buildDetailRow(
                      context,
                      label: 'Warranty',
                      value: product.warrantyInformation,
                    ),
                    _buildDetailRow(
                      context,
                      label: 'Shipping',
                      value: product.shippingInformation,
                    ),
                    _buildDetailRow(
                      context,
                      label: 'Return Policy',
                      value: product.returnPolicy,
                    ),
                    _buildDetailRow(
                      context,
                      label: 'Category',
                      value: product.category,
                    ),
                    _buildDetailRow(
                      context,
                      label: 'Availability',
                      value: product.availabilityStatus,
                    ),
                    _buildDetailRow(
                      context,
                      label: 'Discount',
                      value: '${discount.toStringAsFixed(0)}%',
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              _buildSectionTitle(context, 'Dimensions'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _buildDetailRow(
                      context,
                      label: 'Width',
                      value: '${product.dimensions.width}',
                    ),
                    _buildDetailRow(
                      context,
                      label: 'Height',
                      value: '${product.dimensions.height}',
                    ),
                    _buildDetailRow(
                      context,
                      label: 'Depth',
                      value: '${product.dimensions.depth}',
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              _buildSectionTitle(context, 'Reviews'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: product.reviews.map((review) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _buildStars(review.rating),
                              const Spacer(),
                              Text(
                                review.rating.toString(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            review.comment,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                review.reviewerName,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              const Spacer(),
                              Text(
                                _formatDate(review.date),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChip(
    BuildContext context, {
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required String label,
    required String value,
    bool multiline = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: multiline
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: Colors.grey[850]),
              softWrap: true,
              overflow: multiline
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
              maxLines: multiline ? null : 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStars(int rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating ? Icons.star : Icons.star_border,
          color: Colors.amber,
          size: 16,
        );
      }),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return dateString;
    }
  }
}
