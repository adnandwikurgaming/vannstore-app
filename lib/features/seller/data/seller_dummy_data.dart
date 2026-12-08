import 'package:vannstore_app/core/constants/vann_icons.dart';
import 'package:vannstore_app/features/seller/domain/models/seller_category.dart';
import 'package:vannstore_app/features/seller/domain/models/seller_order.dart';
import 'package:vannstore_app/features/seller/domain/models/seller_product.dart';

/// Initial dummy data mirroring the Seller screens (`S1`-`S4`) in Figma.
abstract final class SellerDummyData {
  static const String storeName = 'Rajut Rina';

  static const List<SellerCategory> categories = [
    SellerCategory(
      id: 1,
      name: 'Rajutan',
      slug: 'rajutan',
      iconAsset: VannIcons.yarn,
    ),
    SellerCategory(
      id: 2,
      name: 'Anyaman',
      slug: 'anyaman',
      iconAsset: VannIcons.basket,
    ),
    SellerCategory(
      id: 3,
      name: 'Kerajinan Kayu',
      slug: 'kerajinan-kayu',
      iconAsset: VannIcons.wood,
    ),
    SellerCategory(
      id: 4,
      name: 'Perhiasan',
      slug: 'perhiasan',
      iconAsset: VannIcons.gem,
    ),
    SellerCategory(
      id: 5,
      name: 'Lukisan',
      slug: 'lukisan',
      iconAsset: VannIcons.palette,
    ),
  ];

  static List<SellerProduct> initialProducts() => const [
        SellerProduct(
          id: 1,
          name: 'Tas Rajut Totebag',
          categoryId: 1,
          categoryName: 'Rajutan',
          price: 185000,
          stock: 8,
          description: 'Tas rajut benang katun, muat laptop 14 inci.',
          isActive: true,
        ),
        SellerProduct(
          id: 2,
          name: 'Syal Rajut Wol',
          categoryId: 1,
          categoryName: 'Rajutan',
          price: 95000,
          stock: 15,
          description: 'Syal rajut hangat berbahan wol lembut.',
          isActive: true,
        ),
        SellerProduct(
          id: 3,
          name: 'Boneka Amigurumi Kucing',
          categoryId: 1,
          categoryName: 'Rajutan',
          price: 120000,
          stock: 5,
          description: 'Boneka rajut handmade karakter kucing.',
          isActive: false,
        ),
        SellerProduct(
          id: 4,
          name: 'Keranjang Anyaman Pandan',
          categoryId: 2,
          categoryName: 'Anyaman',
          price: 75000,
          stock: 12,
          description: 'Keranjang serbaguna dari anyaman pandan alami.',
          isActive: true,
        ),
        SellerProduct(
          id: 5,
          name: 'Gelang Manik Etnik',
          categoryId: 4,
          categoryName: 'Perhiasan',
          price: 45000,
          stock: 1,
          description: 'Gelang manik-manik handmade gaya etnik.',
          isActive: true,
        ),
      ];

  static List<SellerOrder> initialOrders() => const [
        SellerOrder(
          id: 11,
          orderCode: 'ORD-20261203-0011',
          buyerName: 'Sari Wulandari',
          status: SellerOrderStatus.waiting,
          items: [
            SellerOrderItem(
              productName: 'Boneka Amigurumi Kucing',
              quantity: 1,
              price: 120000,
            ),
          ],
          totalAmount: 120000,
          shippingAddress: 'Jl. Diponegoro 21, Semarang',
          allowedNextStatuses: [
            SellerOrderStatus.processing,
            SellerOrderStatus.cancelled,
          ],
        ),
        SellerOrder(
          id: 10,
          orderCode: 'ORD-20261203-0010',
          buyerName: 'Andi Saputra',
          status: SellerOrderStatus.waiting,
          items: [
            SellerOrderItem(
              productName: 'Syal Rajut Wol',
              quantity: 2,
              price: 95000,
            ),
          ],
          totalAmount: 190000,
          shippingAddress: 'Jl. Merdeka No. 10, Bandung',
          allowedNextStatuses: [
            SellerOrderStatus.processing,
            SellerOrderStatus.cancelled,
          ],
        ),
        SellerOrder(
          id: 9,
          orderCode: 'ORD-20261203-0009',
          buyerName: 'Nadia Kusuma',
          status: SellerOrderStatus.waiting,
          items: [
            SellerOrderItem(
              productName: 'Keranjang Anyaman Pandan',
              quantity: 1,
              price: 75000,
            ),
          ],
          totalAmount: 75000,
          shippingAddress: 'Jl. Kaliurang KM 6, Yogyakarta',
          allowedNextStatuses: [
            SellerOrderStatus.processing,
            SellerOrderStatus.cancelled,
          ],
        ),
        SellerOrder(
          id: 8,
          orderCode: 'ORD-20261202-0008',
          buyerName: 'Andi Saputra',
          status: SellerOrderStatus.processing,
          items: [
            SellerOrderItem(
              productName: 'Syal Rajut Wol',
              quantity: 2,
              price: 95000,
            ),
          ],
          totalAmount: 190000,
          shippingAddress: 'Jl. Merdeka No. 10, Bandung',
          allowedNextStatuses: [
            SellerOrderStatus.shipped,
            SellerOrderStatus.cancelled,
          ],
        ),
        SellerOrder(
          id: 7,
          orderCode: 'ORD-20261202-0007',
          buyerName: 'Dewi Lestari',
          status: SellerOrderStatus.processing,
          items: [
            SellerOrderItem(
              productName: 'Gelang Manik Etnik',
              quantity: 1,
              price: 45000,
            ),
          ],
          totalAmount: 45000,
          shippingAddress: 'Jl. Sudirman No. 45, Surabaya',
          allowedNextStatuses: [
            SellerOrderStatus.shipped,
            SellerOrderStatus.cancelled,
          ],
        ),
        SellerOrder(
          id: 5,
          orderCode: 'ORD-20261201-0005',
          buyerName: 'Andi Saputra',
          status: SellerOrderStatus.shipped,
          items: [
            SellerOrderItem(
              productName: 'Tas Rajut Totebag',
              quantity: 1,
              price: 185000,
            ),
          ],
          totalAmount: 185000,
          shippingAddress: 'Jl. Merdeka No. 10, Bandung',
          allowedNextStatuses: [SellerOrderStatus.completed],
        ),
      ];
}

