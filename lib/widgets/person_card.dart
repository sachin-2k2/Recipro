import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/app_theme.dart';
import '../models/person_model.dart';
import '../viewmodels/detail_viewmodel.dart';

class PersonCard extends ConsumerWidget {
  const PersonCard({
    super.key,
    required this.person,
    this.onDelete,
    this.onTap,
  });

  final PersonModel person;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(balanceProvider(person.id!));

    final initials = _getInitials(person.name);
    final houseInitials = _getInitials(person.houseName);
    final hue = (person.name.hashCode % 360).abs().toDouble();
    final avatarColor = HSLColor.fromAHSL(1, hue, 0.55, 0.45).toColor();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            // ── Top section ─────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Row(
                children: [
                  // Avatar
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: avatarColor,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Name
                  Expanded(
                    child: Text(
                      person.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  // Balance badge
                  balanceAsync.when(
                    data: (balance) {
                      final isSettled = balance.balance == 0;
                      final isReceive =
                          balance.balanceType == TransactionType.receive;
                      final color = isSettled
                          ? AppTheme.primary
                          : isReceive
                          ? AppTheme.green
                          : Colors.redAccent;
                      final label = isSettled
                          ? 'Settled'
                          : isReceive
                          ? 'Receive'
                          : 'Pay';
                      final icon = isSettled
                          ? Icons.check_circle_outline
                          : isReceive
                          ? Icons.arrow_downward_rounded
                          : Icons.arrow_upward_rounded;

                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(icon, size: 12, color: color),
                            const SizedBox(width: 4),
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    loading: () => const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppTheme.primary,
                      ),
                    ),
                    error: (_, __) => const SizedBox.shrink(),
                  ),

                  const SizedBox(width: 10),

                  // Balance amount
                  balanceAsync.when(
                    data: (balance) {
                      final isSettled = balance.balance == 0;
                      final isReceive =
                          balance.balanceType == TransactionType.receive;
                      final color = isSettled
                          ? AppTheme.primary
                          : isReceive
                          ? AppTheme.green
                          : Colors.redAccent;

                      return Text(
                        '₹${balance.balance.abs().toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      );
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),

            // ── Middle — phone with dots ─────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  // Left — phone + initials
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        person.phoneNumber ?? 'N/A',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        initials,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textGrey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),

                  // Dotted line
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: balanceAsync.when(
                        data: (balance) {
                          final isSettled = balance.balance == 0;
                          final isReceive =
                              balance.balanceType == TransactionType.receive;
                          final color = isSettled
                              ? AppTheme.primary
                              : isReceive
                              ? AppTheme.green
                              : Colors.redAccent;
                          final icon = isSettled
                              ? Icons.check_rounded
                              : isReceive
                              ? Icons.arrow_downward_rounded
                              : Icons.arrow_upward_rounded;

                          return Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Expanded(
                                child: CustomPaint(
                                  painter: _DashedLinePainter(color: color),
                                  child: const SizedBox(height: 1),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(icon, size: 14, color: color),
                              ),
                              Expanded(
                                child: CustomPaint(
                                  painter: _DashedLinePainter(color: color),
                                  child: const SizedBox(height: 1),
                                ),
                              ),
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          );
                        },
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                    ),
                  ),

                  // Right — house initials + balance
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      balanceAsync.when(
                        data: (balance) {
                          final isSettled = balance.balance == 0;
                          final isReceive =
                              balance.balanceType == TransactionType.receive;
                          final color = isSettled
                              ? AppTheme.primary
                              : isReceive
                              ? AppTheme.green
                              : Colors.redAccent;
                          return Text(
                            '₹${balance.balance.abs().toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          );
                        },
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        houseInitials,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textGrey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── Ticket cut divider ──────────────────────────────
            Row(
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: AppTheme.bgStart,
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: CustomPaint(
                    painter: _DashedLinePainter(color: AppTheme.divider),
                    child: const SizedBox(height: 1),
                  ),
                ),
                Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: AppTheme.bgStart,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),

            // ── Bottom — house name + date + delete ─────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // House name
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'House Name',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.textGrey,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0F4FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: SizedBox(
                              width: 100,
                              
                              child: Text(

                                person.houseName,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textDark,
                                ),
                                maxLines: 2,
                                overflow: .ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Date
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Date',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.textGrey,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0F4FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _formatDate(person.createdAt),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Delete button
                  if (onDelete != null)
                    GestureDetector(
                      onTap: onDelete,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.delete_outline,
                              size: 14,
                              color: Colors.redAccent,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Delete Record',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.redAccent,
                                fontWeight: FontWeight.w600,
                              ),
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
      ),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────
  String _getInitials(String text) {
    if (text.trim().isEmpty) return '?';
    return text.trim().split(' ').map((e) => e[0]).take(2).join().toUpperCase();
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]}, ${date.year}';
  }
}

// ── Dashed line painter ──────────────────────────────────────
class _DashedLinePainter extends CustomPainter {
  final Color color;
  const _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;

    double startX = 0;
    const dashWidth = 5.0;
    const dashSpace = 4.0;

    while (startX < size.width) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
