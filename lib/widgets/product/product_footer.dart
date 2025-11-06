import 'package:flutter/material.dart';

class ProductFooter extends StatefulWidget {
  final String price;
  final String? discount;

  // Optional controls for the quantity stepper
  final int initialQuantity;
  final int minQuantity;
  final int maxQuantity;
  final ValueChanged<int>? onQuantityChanged;

  const ProductFooter({
    super.key,
    required this.price,
    this.discount,
    this.initialQuantity = 1,
    this.minQuantity = 1,
    this.maxQuantity = 99,
    this.onQuantityChanged,
  });

  @override
  State<ProductFooter> createState() => _ProductFooterState();
}

class _ProductFooterState extends State<ProductFooter> {
  late int _qty;

  @override
  void initState() {
    super.initState();
    _qty = widget.initialQuantity.clamp(widget.minQuantity, widget.maxQuantity);
  }

  void _decrement() {
    setState(() {
      _qty = (_qty - 1).clamp(widget.minQuantity, widget.maxQuantity);
    });
    widget.onQuantityChanged?.call(_qty);
  }

  void _increment() {
    setState(() {
      _qty = (_qty + 1).clamp(widget.minQuantity, widget.maxQuantity);
    });
    widget.onQuantityChanged?.call(_qty);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFE6E9EF))),
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, -2),
          ),
        ],
        color: Colors.white,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              top: 12,
              left: 16,
              right: 16,
              bottom: 8,
            ),
            child: Row(
              children: [
                // Price and discount
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        widget.price,
                        style: const TextStyle(
                          color: Color(0xFFFF7900),
                          fontSize: 20,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (widget.discount != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF2E6),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Text(
                            '${widget.discount}%',
                            style: const TextStyle(
                              color: Color(0xFFFF7900),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Quantity stepper on the right
                _QuantityStepper(
                  value: _qty,
                  onDecrement: _decrement,
                  onIncrement: _increment,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
              top: 8,
              left: 16,
              right: 16,
              bottom: 12,
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFE7EAEF)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Batal',
                      style: TextStyle(color: Color(0xFF020C1F)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF7900),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {},
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Tambah',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(
                          Icons.add_shopping_cart_outlined,
                          size: 18,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final int value;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _QuantityStepper({
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    const borderColor = Color(0xFFE7EAEF);
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SquareIconButton(
            icon: Icons.remove,
            onPressed: onDecrement,
          ),
          const SizedBox(width: 6),
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF020C1F),
            ),
          ),
          const SizedBox(width: 6),
          _SquareIconButton(
            icon: Icons.add,
            onPressed: onIncrement,
          ),
        ],
      ),
    );
  }
}

class _SquareIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _SquareIconButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 28,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          side: const BorderSide(color: Color(0xFFE7EAEF)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          foregroundColor: const Color(0xFF020C1F),
        ),
        onPressed: onPressed,
        child: Icon(icon, size: 16),
      ),
    );
  }
}
