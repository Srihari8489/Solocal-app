import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/product_provider.dart';
import 'order_confirmed_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController(text: 'Brie Larson');
  final _phoneController = TextEditingController(text: '+91 98765 43210');
  final _addressController = TextEditingController(text: '33 York Road, RS Puram, Coimbatore');
  final _landmarkController = TextEditingController(text: 'Near Flower Market');
  final _instructionsController = TextEditingController(text: 'Leave at front door');

  String _selectedDeliveryOption = 'Delivered to you';
  String _selectedPaymentMethod = 'Cash on Delivery'; // 'Cash on Delivery' or 'Online Payment'
  String _onlineSubMode = 'UPI'; // 'UPI', 'Cards', 'NetBanking', 'Wallets'
  String _selectedUPIApp = 'Google Pay';
  String _selectedBank = 'HDFC Bank';
  String _selectedWallet = 'Paytm Wallet';

  final _upiIdController = TextEditingController(text: 'brie.larson@okaxis');
  final _cardNumberController = TextEditingController(text: '4532 8921 4012 4242');
  final _cardExpiryController = TextEditingController(text: '08/29');
  final _cardCvvController = TextEditingController(text: '821');
  bool _isProcessing = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _landmarkController.dispose();
    _instructionsController.dispose();
    _upiIdController.dispose();
    _cardNumberController.dispose();
    _cardExpiryController.dispose();
    _cardCvvController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();
    final store = cartProvider.currentStore;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Checkout', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Delivery Details Section (Section 17)
              _buildSectionCard(
                title: 'Delivery Address',
                icon: Icons.location_on_outlined,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Customer Name',
                        prefixIcon: Icon(Icons.person_outline, size: 20),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty ? 'Please enter customer name' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        prefixIcon: Icon(Icons.phone_outlined, size: 20),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty ? 'Please enter phone number' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _addressController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Delivery Address',
                        prefixIcon: Icon(Icons.home_outlined, size: 20),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty ? 'Please enter delivery address' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _landmarkController,
                      decoration: const InputDecoration(
                        labelText: 'Landmark (Optional)',
                        prefixIcon: Icon(Icons.flag_outlined, size: 20),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _instructionsController,
                      decoration: const InputDecoration(
                        labelText: 'Delivery Instructions (Optional)',
                        prefixIcon: Icon(Icons.speaker_notes_outlined, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Delivery Options (Matches screenshot: "Meet at vehicle", "Delivered to you")
              _buildSectionCard(
                title: 'Delivery Option',
                icon: Icons.delivery_dining_outlined,
                child: Column(
                  children: [
                    _buildRadioTile(
                      title: 'Delivered to your door',
                      subtitle: '33 York Road, Coimbatore',
                      value: 'Delivered to you',
                      groupValue: _selectedDeliveryOption,
                      onChanged: (v) => setState(() => _selectedDeliveryOption = v!),
                    ),
                    const SizedBox(height: 8),
                    _buildRadioTile(
                      title: 'Meet at vehicle / Gate pickup',
                      subtitle: 'Save delivery partner parking time',
                      value: 'Meet at vehicle',
                      groupValue: _selectedDeliveryOption,
                      onChanged: (v) => setState(() => _selectedDeliveryOption = v!),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Payment Methods Section (Section 17: COD or Online Payment)
              _buildSectionCard(
                title: 'Payment Method',
                icon: Icons.payment_outlined,
                child: Column(
                  children: [
                    _buildRadioTile(
                      title: 'Cash on Delivery (COD)',
                      subtitle: 'Pay with cash or scan QR at your doorstep',
                      value: 'Cash on Delivery',
                      groupValue: _selectedPaymentMethod,
                      onChanged: (v) => setState(() => _selectedPaymentMethod = v!),
                      leadingEmoji: '💵',
                    ),
                    const SizedBox(height: 10),
                    _buildRadioTile(
                      title: 'Online Payment (Instant)',
                      subtitle: 'UPI, Credit/Debit Card, Netbanking, Wallets',
                      value: 'Online Payment',
                      groupValue: _selectedPaymentMethod,
                      onChanged: (v) => setState(() => _selectedPaymentMethod = v!),
                      leadingEmoji: '💳',
                    ),

                    // Online Payment Sub-Modes Selector
                    if (_selectedPaymentMethod == 'Online Payment') ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Select Online Payment Mode',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Sub-mode tabs
                            Row(
                              children: [
                                _buildOnlineTab('UPI', '📱'),
                                const SizedBox(width: 8),
                                _buildOnlineTab('Cards', '💳'),
                                const SizedBox(width: 8),
                                _buildOnlineTab('NetBanking', '🏦'),
                                const SizedBox(width: 8),
                                _buildOnlineTab('Wallets', '👛'),
                              ],
                            ),
                            const SizedBox(height: 14),

                            // Sub-mode content
                            _buildOnlineModeContent(),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Order Summary Card
              _buildSectionCard(
                title: 'Order Summary (${cartProvider.totalItemCount} items)',
                icon: Icons.receipt_outlined,
                child: Column(
                  children: [
                    if (store != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Store: ${store.name}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text(store.deliveryTime, style: const TextStyle(color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    const Divider(height: 1, color: AppColors.borderLight),
                    const SizedBox(height: 8),
                    ...cartProvider.items.map((item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${item.quantity} × ${item.product.name}', style: const TextStyle(fontSize: 13)),
                          Text(Formatters.formatCurrency(item.totalItemPrice), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        ],
                      ),
                    )),
                    const Divider(height: 14, color: AppColors.borderLight),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Final Total', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                        Text(
                          Formatters.formatCurrency(cartProvider.finalTotal),
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),

      // Bottom Place Order Bar (Section 18)
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _isProcessing ? null : () => _handlePlaceOrder(context, cartProvider),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
              ),
              child: _isProcessing
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                    )
                  : Text(
                      'Place Order • ${Formatters.formatCurrency(cartProvider.finalTotal)}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildOnlineTab(String mode, String emoji) {
    final isSelected = _onlineSubMode == mode;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _onlineSubMode = mode),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 2),
              Text(
                mode,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOnlineModeContent() {
    switch (_onlineSubMode) {
      case 'UPI':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Popular UPI Apps', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildUPIOption('Google Pay', '⚡'),
                const SizedBox(width: 8),
                _buildUPIOption('PhonePe', '💜'),
                const SizedBox(width: 8),
                _buildUPIOption('Paytm', '💙'),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _upiIdController,
              decoration: const InputDecoration(
                labelText: 'UPI ID / VPA',
                hintText: 'username@upi',
                prefixIcon: Icon(Icons.alternate_email, size: 18),
              ),
            ),
          ],
        );

      case 'Cards':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _cardNumberController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Card Number',
                hintText: 'XXXX XXXX XXXX XXXX',
                prefixIcon: Icon(Icons.credit_card, size: 18),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cardExpiryController,
                    decoration: const InputDecoration(
                      labelText: 'Valid Thru',
                      hintText: 'MM/YY',
                      prefixIcon: Icon(Icons.calendar_today_outlined, size: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _cardCvvController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'CVV',
                      hintText: '•••',
                      prefixIcon: Icon(Icons.lock_outline, size: 16),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );

      case 'NetBanking':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Your Bank', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildBankOption('HDFC Bank', '🏦'),
                _buildBankOption('State Bank of India', '🏛️'),
                _buildBankOption('ICICI Bank', '🏢'),
                _buildBankOption('Axis Bank', '🏧'),
              ],
            ),
          ],
        );

      case 'Wallets':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Wallet', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildWalletOption('Paytm Wallet', '👛'),
                const SizedBox(width: 8),
                _buildWalletOption('Amazon Pay', '🛍️'),
                const SizedBox(width: 8),
                _buildWalletOption('PhonePe Wallet', '💰'),
              ],
            ),
          ],
        );

      default:
        return const SizedBox();
    }
  }

  Widget _buildUPIOption(String name, String iconText) {
    final isSelected = _selectedUPIApp == name;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedUPIApp = name),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryLight : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Column(
            children: [
              Text(iconText, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 2),
              Text(
                name,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? AppColors.primary : AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBankOption(String name, String iconText) {
    final isSelected = _selectedBank == name;
    return InkWell(
      onTap: () => setState(() => _selectedBank = name),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(iconText, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 6),
            Text(
              name,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWalletOption(String name, String iconText) {
    final isSelected = _selectedWallet == name;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedWallet = name),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryLight : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Column(
            children: [
              Text(iconText, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 2),
              Text(
                name,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? AppColors.primary : AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadioTile({
    required String title,
    required String subtitle,
    required String value,
    required String groupValue,
    required ValueChanged<String?> onChanged,
    String? leadingEmoji,
  }) {
    final isSelected = value == groupValue;

    return InkWell(
      onTap: () => onChanged(value),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            if (leadingEmoji != null) ...[
              Text(leadingEmoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: isSelected ? AppColors.primary : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? AppColors.primary : AppColors.textTertiary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  String _getFinalPaymentMethodString() {
    if (_selectedPaymentMethod == 'Cash on Delivery') {
      return 'Cash on Delivery';
    }
    switch (_onlineSubMode) {
      case 'UPI':
        return 'Online (UPI - $_selectedUPIApp)';
      case 'Cards':
        final last4 = _cardNumberController.text.length >= 4
            ? _cardNumberController.text.substring(_cardNumberController.text.length - 4)
            : '4242';
        return 'Online (Card •••• $last4)';
      case 'NetBanking':
        return 'Online (NetBanking - $_selectedBank)';
      case 'Wallets':
        return 'Online (Wallet - $_selectedWallet)';
      default:
        return 'Online Payment';
    }
  }

  Future<void> _handlePlaceOrder(BuildContext context, CartProvider cartProvider) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (cartProvider.isEmpty || cartProvider.currentStore == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your cart is empty.')),
      );
      return;
    }

    if (!cartProvider.isMinOrderSatisfied) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Minimum order amount of ${Formatters.formatCurrency(cartProvider.currentStore!.minOrderAmount)} not reached.'),
          backgroundColor: AppColors.closedRed,
        ),
      );
      return;
    }

    final navigator = Navigator.of(context);
    final store = cartProvider.currentStore!;
    final orderProvider = context.read<OrderProvider>();
    final productProvider = context.read<ProductProvider>();

    setState(() => _isProcessing = true);

    try {
      // Simulate brief network delay for realism
      await Future.delayed(const Duration(milliseconds: 600));

      // Update product inventory quantities (Section 42)
      for (final item in cartProvider.items) {
        productProvider.updateStock(item.product.id, item.quantity);
      }

      // Create snapshot order
      final newOrder = await orderProvider.placeOrder(
        customerName: _nameController.text.trim(),
        customerPhone: _phoneController.text.trim(),
        deliveryAddress: _addressController.text.trim(),
        landmark: _landmarkController.text.trim(),
        deliveryInstructions: _instructionsController.text.trim(),
        paymentMethod: _getFinalPaymentMethodString(),
        storeId: store.id,
        storeName: store.name,
        items: cartProvider.items,
        subtotal: cartProvider.subtotal,
        productDiscount: cartProvider.productDiscount,
        couponCode: cartProvider.appliedCoupon?.code ?? '',
        couponDiscount: cartProvider.couponDiscount,
        deliveryCharge: cartProvider.deliveryCharge,
        deliveryTip: cartProvider.deliveryTip,
        finalTotal: cartProvider.finalTotal,
        expectedDelivery: store.deliveryTime,
      );

      // Clear cart
      cartProvider.clearCart();

      if (!mounted) return;

      // Navigate to Order Confirmed Screen
      navigator.pushReplacement(
        MaterialPageRoute(
          builder: (_) => OrderConfirmedScreen(order: newOrder),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }
}
