import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../data/booking_repository.dart';
import '../data/models/booking_item.dart';

/// Booking summary screen (Image 7) with cancel flow & contact action.
class BookingSummaryScreen extends StatefulWidget {
  final BookingItem booking;
  final VoidCallback onContactTeam;
  final VoidCallback onBookingUpdated;

  const BookingSummaryScreen({
    super.key,
    required this.booking,
    required this.onContactTeam,
    required this.onBookingUpdated,
  });

  @override
  State<BookingSummaryScreen> createState() => _BookingSummaryScreenState();
}

class _BookingSummaryScreenState extends State<BookingSummaryScreen> {
  final _repo = BookingRepository();
  late BookingItem _booking;
  bool _cancelling = false;

  @override
  void initState() {
    super.initState();
    _booking = widget.booking;
  }

  Future<void> _confirmCancel() async {
    final isFrench = AppSession().isFrench;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          isFrench ? 'Annuler la demande ?' : 'Cancel booking request?',
          style: AppTextStyles.cardTitle,
        ),
        content: Text(
          isFrench
              ? 'Voulez-vous vraiment annuler cette réservation ?'
              : 'Are you sure you want to cancel this booking request?',
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(isFrench ? 'Non' : 'Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              isFrench ? 'Oui, annuler' : 'Yes, cancel',
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _cancelling = true);
    final res = await _repo.cancelBooking(_booking.id);
    if (!mounted) return;

    setState(() => _cancelling = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res.message)),
    );
    if (res.success) {
      widget.onBookingUpdated();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFrench = AppSession().isFrench;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Row(
              children: [
                const AppBackButton(),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    isFrench ? 'Résumé de réservation' : 'Booking summary',
                    style: AppTextStyles.pageTitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlueLight,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _booking.displayStatus,
                  style: const TextStyle(
                    color: AppColors.primaryBlue,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Mini trek card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
                boxShadow: AppTextStyles.cardShadow,
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 82,
                      height: 76,
                      child: _booking.imageUrl.isNotEmpty
                          ? AppNetworkImage(
                              imageUrl: _booking.imageUrl,
                              memCacheWidth: 300,
                            )
                          : Container(color: AppColors.navy),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_booking.trekName, style: AppTextStyles.cardTitle),
                        const SizedBox(height: 4),
                        Text(
                          '${_booking.isFixedDeparture ? 'Fixed departure' : 'Private trek'}${_booking.destinationName.isNotEmpty ? ' · ${_booking.destinationName}' : ''}',
                          style: AppTextStyles.subtitle,
                        ),
                        if (_booking.dateRange.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            _booking.dateRange,
                            style: const TextStyle(
                              color: AppColors.primaryBlue,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            if (_booking.bookingReference.isNotEmpty) ...[
              Text(
                _booking.bookingReference,
                style: AppTextStyles.sectionTitle.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 14),
            ],

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
                boxShadow: AppTextStyles.cardShadow,
              ),
              child: Column(
                children: [
                  _KvRow(
                    label: isFrench ? 'Participants' : 'Trekkers',
                    value: isFrench
                        ? '${_booking.persons} ${_booking.persons == 1 ? 'personne' : 'personnes'}'
                        : '${_booking.persons} ${_booking.persons == 1 ? 'person' : 'people'}',
                  ),
                  const SizedBox(height: 12),
                  _KvRow(
                    label: isFrench ? 'Tarif total' : 'Total price',
                    value: _booking.totalPrice != null
                        ? '${_booking.currency} ${_booking.totalPrice!.toStringAsFixed(0)}'
                        : (isFrench ? 'Sur demande' : 'On request'),
                  ),
                  const SizedBox(height: 12),
                  _KvRow(
                    label: isFrench ? 'Paiement' : 'Payment status',
                    value: _capitalize(_booking.paymentStatus),
                  ),
                  const SizedBox(height: 12),
                  _KvRow(
                    label: isFrench ? 'Type' : 'Booking type',
                    value: _booking.isFixedDeparture
                        ? (isFrench ? 'Départ fixe' : 'Fixed departure')
                        : (isFrench ? 'Dates privées' : 'Private dates'),
                  ),
                ],
              ),
            ),

            if (_booking.emergencyContact.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(
                isFrench ? 'Contact d\'urgence' : 'Emergency contact',
                style: AppTextStyles.subtitle,
              ),
              const SizedBox(height: 4),
              Text(
                _booking.emergencyContact,
                style: AppTextStyles.cardTitle.copyWith(fontSize: 14.5),
              ),
            ],

            if (_booking.specialRequests.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                isFrench ? 'Demandes spéciales' : 'Special requests',
                style: AppTextStyles.subtitle,
              ),
              const SizedBox(height: 4),
              Text(
                _booking.specialRequests,
                style: AppTextStyles.cardTitle.copyWith(fontSize: 14.5),
              ),
            ],

            const SizedBox(height: 24),

            AppPrimaryButton(
              label: isFrench ? 'Contacter l\'équipe' : 'Contact the team',
              showArrow: false,
              onPressed: widget.onContactTeam,
            ),

            if (_booking.isCancellable) ...[
              const SizedBox(height: 14),
              Center(
                child: TextButton(
                  onPressed: _cancelling ? null : _confirmCancel,
                  child: Text(
                    _cancelling
                        ? (isFrench ? 'Annulation...' : 'Cancelling...')
                        : (isFrench
                            ? 'Annuler la demande'
                            : 'Cancel booking request'),
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _KvRow extends StatelessWidget {
  final String label;
  final String value;

  const _KvRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(label, style: AppTextStyles.subtitle)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppTextStyles.cardTitle.copyWith(fontSize: 14.5),
          ),
        ),
      ],
    );
  }
}

String _capitalize(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return '';
  return trimmed[0].toUpperCase() + trimmed.substring(1);
}
