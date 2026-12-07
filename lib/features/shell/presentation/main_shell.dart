import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../account/presentation/account_screen.dart';
import '../../account/presentation/change_password_screen.dart';
import '../../account/presentation/edit_profile_screen.dart';
import '../../account/presentation/language_screen.dart';
import '../../bookings/presentation/booking_summary_screen.dart';
import '../../bookings/presentation/choose_dates_screen.dart';
import '../../bookings/presentation/my_trips_screen.dart';
import '../../contact/presentation/contact_screen.dart';
import '../../contact/presentation/enquiries_screen.dart';
import '../../home/data/models/trek_item.dart';
import '../../home/presentation/destinations_screen.dart';
import '../../home/presentation/home_screen.dart';
import '../../info/presentation/agency_screen.dart';
import '../../info/presentation/faqs_screen.dart';
import '../../info/presentation/legal_screen.dart';
import '../../reviews/presentation/reviews_screen.dart';
import '../../treks/presentation/explore_treks_screen.dart';
import '../../treks/presentation/trek_detail_screen.dart';

/// Main bottom-navigation shell coordinating all 5 tabs and sub-screen flows.
class MainShell extends StatefulWidget {
  final VoidCallback onOpenLogin;
  final VoidCallback onLoggedOut;

  const MainShell({
    super.key,
    required this.onOpenLogin,
    required this.onLoggedOut,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final _session = AppSession();
  int _tabIndex = 0;
  String? _treksDestinationFilter;

  @override
  void initState() {
    super.initState();
    _session.addListener(_onSessionChanged);
  }

  @override
  void dispose() {
    _session.removeListener(_onSessionChanged);
    super.dispose();
  }

  void _onSessionChanged() {
    if (mounted) setState(() {});
  }

  void _openContactPage() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ContactScreen()),
    );
  }

  void _openReviews({bool publicOnly = false}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReviewsScreen(initialBrowsePublic: publicOnly),
      ),
    );
  }

  void _openAgency() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AgencyScreen(onContactUs: _openContactPage),
      ),
    );
  }

  void _openLanguage() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LanguageScreen(onLocaleChanged: () => setState(() {})),
      ),
    );
  }

  void _openTrekDetail(TrekItem trek) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (detailCtx) => TrekDetailScreen(
          trekSlug: trek.slug.isNotEmpty ? trek.slug : '${trek.id}',
          initialTitle: trek.name,
          onOpenReviews: () => _openReviews(publicOnly: true),
          onChooseDates: (detail) {
            Navigator.of(detailCtx).push(
              MaterialPageRoute<void>(
                builder: (datesCtx) => ChooseDatesScreen(
                  trekDetail: detail,
                  selectedCircuitName: detail.circuits.isNotEmpty
                      ? detail.circuits.first.name
                      : detail.name,
                  onRequireLogin: widget.onOpenLogin,
                  onBookingCreated: (booking) {
                    Navigator.of(datesCtx).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => BookingSummaryScreen(
                          booking: booking,
                          onContactTeam: _openContactPage,
                          onBookingUpdated: () => setState(() {}),
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openDestinationTreks(String slug) {
    setState(() {
      _treksDestinationFilter = slug.isEmpty ? null : slug;
      _tabIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onViewAllPlaces: () => setState(() => _tabIndex = 2),
        onSeeAllTreks: () {
          setState(() {
            _treksDestinationFilter = null;
            _tabIndex = 1;
          });
        },
        onSelectDestinationSlug: _openDestinationTreks,
        onSelectTrek: _openTrekDetail,
        onOpenReviews: () => _openReviews(publicOnly: true),
        onOpenAgency: _openAgency,
        onOpenLanguage: _openLanguage,
      ),
      ExploreTreksScreen(
        onBack: () => setState(() => _tabIndex = 0),
        initialDestinationSlug: _treksDestinationFilter,
        onSelectTrek: _openTrekDetail,
      ),
      DestinationsScreen(
        onBack: () => setState(() => _tabIndex = 0),
        onSelectDestinationSlug: _openDestinationTreks,
      ),
      MyTripsScreen(
        onBack: () => setState(() => _tabIndex = 0),
        onOpenLogin: widget.onOpenLogin,
        onOpenContact: _openContactPage,
      ),
      AccountScreen(
        onBack: () => setState(() => _tabIndex = 0),
        onOpenEditProfile: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const EditProfileScreen()),
          );
        },
        onOpenEnquiries: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const EnquiriesScreen()),
          );
        },
        onOpenReviews: () => _openReviews(),
        onOpenSecurity: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const ChangePasswordScreen(),
            ),
          );
        },
        onOpenLanguage: _openLanguage,
        onOpenFaqs: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const FaqsScreen()),
          );
        },
        onOpenAgency: _openAgency,
        onOpenContact: _openContactPage,
        onOpenLegal: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const LegalScreen()),
          );
        },
        onOpenLogin: widget.onOpenLogin,
        onLoggedOut: widget.onLoggedOut,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _tabIndex,
        children: pages,
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _tabIndex,
        isFrench: _session.isFrench,
        onTap: (index) => setState(() => _tabIndex = index),
      ),
    );
  }
}
