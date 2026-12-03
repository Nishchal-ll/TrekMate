import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../data/booking_repository.dart';
import '../data/models/booking_item.dart';
import 'booking_summary_screen.dart';

/// My Trips screen (Image 6) displaying Upcoming vs Past & cancelled bookings.
class MyTripsScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback onOpenLogin;
  final VoidCallback onOpenContact;

  const MyTripsScreen({
    super.key,
    this.onBack,
    required this.onOpenLogin,
    required this.onOpenContact,
  });

  @override
  State<MyTripsScreen> createState() => _MyTripsScreenState();
}

class _MyTripsScreenState extends State<MyTripsScreen> {
  final _repo = BookingRepository();
  bool _showUpcoming = true;
  List<BookingItem> _bookings = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    AppSession().addListener(_onSessionChange);
    if (AppSession().isLoggedIn) {
      _load();
    }
  }

  @override
  void dispose() {
    AppSession().removeListener(_onSessionChange);
    super.dispose();
  }

  void _onSessionChange() {
    if (!mounted) return;
    if (AppSession().isLoggedIn) {
      _load();
    } else {
      setState(() => _bookings = []);
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await _repo.fetchMyBookings();
      if (!mounted) return;
      setState(() {
        _bookings = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AppSession().isFrench
            ? 'Impossible de charger vos réservations.'
            : 'Unable to load your bookings.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = AppSession();
    final isFrench = session.isFrench;
    final filtered = _bookings
        .where((b) => _showUpcoming ? b.isUpcoming : !b.isUpcoming)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primaryBlue,
          onRefresh: session.isLoggedIn ? _load : () async {},
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              Row(
                children: [
                  if (widget.onBack != null) ...[
                    AppBackButton(onTap: widget.onBack),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: Text(
                      isFrench ? 'Mes voyages' : 'My trips',
                      style: AppTextStyles.pageTitle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                isFrench ? 'Le prochain chapitre.' : 'The next chapter.',
                style: AppTextStyles.displayHero.copyWith(fontSize: 28),
              ),
              const SizedBox(height: 6),
              Text(
                isFrench
                    ? 'Vos voyages réunis au même endroit.'
                    : 'Your journeys, all in one place.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 18),

              if (!session.isLoggedIn) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppTextStyles.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isFrench
                            ? 'Connectez-vous pour voir vos réservations'
                            : 'Sign in to view your bookings',
                        style: AppTextStyles.cardTitle,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isFrench
                            ? 'Retrouvez vos départs confirmés et vos demandes privées.'
                            : 'Track your confirmed departures and custom trek requests.',
                        style: AppTextStyles.body,
                      ),
                      const SizedBox(height: 18),
                      AppPrimaryButton(
                        label: isFrench ? 'Se connecter' : 'Sign in',
                        onPressed: widget.onOpenLogin,
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    AppFilterPill(
                      label: isFrench ? 'À venir' : 'Upcoming',
                      selected: _showUpcoming,
                      onTap: () => setState(() => _showUpcoming = true),
                    ),
                    AppFilterPill(
                      label: isFrench ? 'Passés & annulés' : 'Past & cancelled',
                      selected: !_showUpcoming,
                      onTap: () => setState(() => _showUpcoming = false),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  )
                else if (_error != null)
                  Column(
                    children: [
                      Text(_error!, style: AppTextStyles.subtitle),
                      const SizedBox(height: 12),
                      AppSecondaryButton(
                        label: isFrench ? 'Réessayer' : 'Retry',
                        onPressed: _load,
                      ),
                    ],
                  )
                else if (filtered.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _showUpcoming
                              ? (isFrench
                                  ? 'Aucun voyage à venir'
                                  : 'No upcoming trips yet')
                              : (isFrench
                                  ? 'Aucun voyage passé ou annulé'
                                  : 'No past or cancelled trips'),
                          style: AppTextStyles.cardTitle,
                        ),
                        const SizedBox(height: 8),
                        AppSecondaryButton(
                          label: isFrench
                              ? 'Contacter l\'équipe'
                              : 'Contact our team',
                          onPressed: widget.onOpenContact,
                        ),
                      ],
                    ),
                  )
                else
                  ...filtered.map(
                    (b) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => BookingSummaryScreen(
                                booking: b,
                                onContactTeam: widget.onOpenContact,
                                onBookingUpdated: _load,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                            boxShadow: AppTextStyles.cardShadow,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (b.imageUrl.isNotEmpty)
                                SizedBox(
                                  height: 138,
                                  width: double.infinity,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      AppNetworkImage(imageUrl: b.imageUrl),
                                      Positioned(
                                        top: 12,
                                        left: 12,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryBlueLight,
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            b.displayStatus,
                                            style: const TextStyle(
                                              color: AppColors.primaryBlue,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      b.trekName,
                                      style: AppTextStyles.cardTitle
                                          .copyWith(fontSize: 18),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${b.dateRange} · ${b.persons} trekkers',
                                      style: AppTextStyles.subtitle,
                                    ),
                                    if (b.bookingReference.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        b.bookingReference,
                                        style: AppTextStyles.subtitle
                                            .copyWith(fontSize: 12),
                                      ),
                                    ],
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Text(
                                          isFrench
                                              ? 'Voir la réservation'
                                              : 'View booking',
                                          style: const TextStyle(
                                            color: AppColors.primaryBlue,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.arrow_forward_rounded,
                                          color: AppColors.primaryBlue,
                                          size: 16,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
