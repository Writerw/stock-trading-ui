import 'package:flutter/material.dart';
import '../theme/kite_text.dart';
import '../data/dummy_data.dart';
import '../theme/app_theme.dart';

/// A single watchlist row. Height ~59.3dp (incl. divider).
/// Left: symbol (F14.5) over INDICES/exchange (F12.5 #9D9DB1).
/// Right: colored LTP (F15) over neutral-dark change (F13), the change split
/// into absolute value + 8dp gap + bracketed percent.
class StockTile extends StatelessWidget {
  final Stock stock;
  final VoidCallback? onTap;

  const StockTile({super.key, required this.stock, this.onTap});

  @override
  Widget build(BuildContext context) {
    final priceColor = stock.isPositive ? AppTheme.green : AppTheme.red;

    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 58.7,
        child: Padding(
          padding: const EdgeInsets.only(left: 11.4, right: 11.8, top: 11.5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stock.symbol,
                      style: inter(
                        fontSize: 12.3, // F14.5 × 0.85
                        fontWeight: FontWeight.w400,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      stock.exchange,
                      style: inter(
                        fontSize: 10.6, // F12.5 × 0.85
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.3,
                        color: AppTheme.indicesGrey,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    stock.ltpDisplay,
                    style: inter(
                      fontSize: 12.75, // F15 × 0.85
                      fontWeight: FontWeight.w400,
                      color: priceColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        stock.changeAbsStr,
                        style: inter(
                          fontSize: 11.05, // F13 × 0.85
                          fontWeight: FontWeight.w400,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        stock.changePctStr,
                        style: inter(
                          fontSize: 11.05,
                          fontWeight: FontWeight.w400,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
