import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../treks/data/models/trek_detail.dart';
import '../data/booking_repository.dart';
import '../data/models/booking_item.dart';

/// Choose Your Dates screen (Image 4) supporting Fixed Departure and Private Dates bookings.
class ChooseDatesScreen extends StatefulWidget {
  final TrekDetail trekDetail;
  final String? selectedCircuitName;
  final VoidCallback onRequireLogin;
  final ValueChanged<BookingItem> onBookingCreated;

  const ChooseDatesScreen({
    super.key,
    required this.trekDetail,
    this.selectedCircuitName,
    required this.onRequireLogin,
    required this.onBookingCreated,
  });

  @override
  State<ChooseDatesScreen> createState() => _ChooseDatesScreenState();
}

class _ChooseDatesScreenState extends State<ChooseDatesScreen> {
  final _bookingRepo = BookingRepository();
  final _emergencyController = TextEditingController();
  final _requestsController = TextEditingController();

  bool _isFixed = true;
  List<TrekDeparture> _departures = [];
  int? _selectedDepartureId;
  DateTime _privateStartDate = DateTime.now().add(const Duration(days: 14));
  int _persons = 2;
  bool _loadingDeps = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _departures = widget.trekDetail.departures;
    if (_departures.isNotEmpty) {
      _selectedDepartureId = _departures.first.id;
    }
    _refreshDepartures();
  }

  @override
  void dispose() {
    _emergencyController.dispose();
    _requestsController.dispose();
    super.dispose();
  }

  Future<void> _refreshDepartures() async {
    try {
      final list = await _bookingRepo.fetchTrekDepartures(widget.trekDetail.slug);
      if (!mounted) return;
      setState(() {
        if (list.isNotEmpty) {
          _departures = list;
          _selectedDepartureId ??= list.first.id;
        } else if (_departures.isEmpty) {
          _isFixed = false;
        }
        _loadingDeps = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingDeps = false);
    }
  }

  Future<void> _pickPrivateDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _privateStartDate.isBefore(now) ? now : _privateStartDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 730)),
    );
    if (picked != null && mounted) {
      setState(() => _privateStartDate = picked);
    }
  }

  String _formatIsoDate(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }

  Future<void> _submit() async {
    if (!AppSession().isLoggedIn) {
      widget.onRequireLogin();
      return;
    }

    if (_isFixed && _selectedDepartureId == null) {
      setState(() => _error = 'Please choose a fixed departure or switch to Private dates.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    final result = await _bookingRepo.createBooking(
      trekId: widget.trekDetail.id,
      departureId: _isFixed ? _selectedDepartureId : null,
      preferredStartDate: _isFixed ? null : _formatIsoDate(_privateStartDate),
      circuitName: widget.selectedCircuitName,
      persons: _persons,
      emergencyContact: _emergencyController.text,
      specialRequests: _requestsController.text,
    );

    if (!mounted) return;

    if (result.success && result.booking != null) {
      widget.onBookingCreated(result.booking!);
    } else {
      setState(() {
        _submitting = false;
        _error = result.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFrench = AppSession().isFrench;
    final title = widget.selectedCircuitName ?? widget.trekDetail.name;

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
                    isFrench ? 'Choisir vos dates' : 'Choose your dates',
                    style: AppTextStyles.pageTitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              isFrench
                  ? 'Place à l\'aventure.'
                  : 'Make room for adventure.',
              style: AppTextStyles.displayHero.copyWith(fontSize: 28),
            ),
            const SizedBox(height: 6),
            Text(title, style: AppTextStyles.subtitle.copyWith(fontSize: 14)),
            const SizedBox(height: 18),

            // Fixed departure / Private dates toggle
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                AppFilterPill(
                  label: isFrench ? 'Départ fixe' : 'Fixed departure',
                  selected: _isFixed,
                  onTap: () => setState(() => _isFixed = true),
                ),
                AppFilterPill(
                  label: isFrench ? 'Dates privées' : 'Private dates',
                  selected: !_isFixed,
                  onTap: () => setState(() => _isFixed = false),
                ),
              ],
            ),

            const SizedBox(height: 18),

            if (_isFixed) ...[
              if (_loadingDeps && _departures.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                )
              else if (_departures.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    isFrench
                        ? 'Aucun départ fixe disponible pour le moment. Choisissez « Dates privées ».'
                        : 'No fixed departures scheduled right now. Switch to Private dates.',
                    style: AppTextStyles.subtitle,
                  ),
                )
              else
                ..._departures.map((dep) {
                  final selected = dep.id == _selectedDepartureId;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedDepartureId = dep.id),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected
                              ? AppColors.primaryBlue
                              : AppColors.border,
                          width: selected ? 1.6 : 1,
                        ),
                        boxShadow: AppTextStyles.cardShadow,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  dep.formattedDateRange.isNotEmpty
                                      ? dep.formattedDateRange
                                      : dep.departureDate,
                                  style: AppTextStyles.cardTitle
                                      .copyWith(fontSize: 17),
                                ),
                                if (dep.notes.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(dep.notes, style: AppTextStyles.subtitle),
                                ],
                                const SizedBox(height: 8),
                                Text(
                                  '${dep.spotsAvailable} ${isFrench ? 'places disponibles' : 'places available'}',
                                  style: const TextStyle(
                                    color: AppColors.success,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (selected)
                            const Icon(
                              Icons.check_rounded,
                              color: AppColors.primaryBlue,
                              size: 22,
                            ),
                        ],
                      ),
                    ),
                  );
                }),
            ] else ...[
              GestureDetector(
                onTap: _pickPrivateDate,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primaryBlue),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        color: AppColors.primaryBlue,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isFrench
                                  ? 'Date de départ souhaitée'
                                  : 'Preferred start date',
                              style: AppTextStyles.subtitle,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatIsoDate(_privateStartDate),
                              style: AppTextStyles.cardTitle,
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.edit_calendar_outlined,
                        color: AppColors.primaryBlue,
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Trekkers stepper
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isFrench ? 'Participants' : 'Trekkers',
                    style: AppTextStyles.cardTitle,
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: _persons > 1
                            ? () => setState(() => _persons--)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                        color: AppColors.primaryBlue,
                      ),
                      Text('$_persons', style: AppTextStyles.cardTitle),
                      IconButton(
                        onPressed: _persons < 20
                            ? () => setState(() => _persons++)
                            : null,
                        icon: const Icon(Icons.add_circle_outline),
                        color: AppColors.primaryBlue,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: _emergencyController,
              decoration: InputDecoration(
                labelText: isFrench
                    ? 'Contact d\'urgence (optionnel)'
                    : 'Emergency contact (optional)',
                hintText: 'Alex +33 6 00 11 22 33',
                filled: true,
                fillColor: AppColors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: _requestsController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: isFrench
                    ? 'Demandes particulières (optionnel)'
                    : 'Special requests (optional)',
                hintText: 'Vegetarian meals, airport pickup...',
                filled: true,
                fillColor: AppColors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),

            const SizedBox(height: 18),

            // "A journey, not a checkout." info box
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.primaryBlueLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isFrench
                        ? 'Un voyage, pas un paiement en ligne.'
                        : 'A journey, not a checkout.',
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isFrench
                        ? 'Le tarif est sur demande. Notre équipe confirmera le coût et la disponibilité avec vous avant toute validation.'
                        : 'Price is available on request. Our team will confirm the cost and availability with you before your journey is finalised.',
                    style: AppTextStyles.subtitle.copyWith(height: 1.45),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
            Text(
              isFrench
                  ? 'Aucun paiement n\'est effectué dans l\'application.'
                  : 'No payment is taken in the app.',
              style: AppTextStyles.subtitle.copyWith(fontSize: 12.5),
            ),

            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(color: AppColors.error, fontSize: 13.5),
              ),
            ],

            const SizedBox(height: 20),

            AppPrimaryButton(
              label: AppSession().isLoggedIn
                  ? (isFrench
                      ? 'Continuer avec ces dates'
                      : 'Continue with these dates')
                  : (isFrench
                      ? 'Se connecter pour continuer'
                      : 'Sign in to continue'),
              loading: _submitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
