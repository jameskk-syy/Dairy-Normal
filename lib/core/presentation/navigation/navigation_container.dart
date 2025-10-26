import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../feature/collections/presentation/pages/today_collections_history_page.dart';
import '../../../../feature/farmers/presentation/pages/farmers_page.dart';
import '../../../../feature/fieldofficer/farmers/ui/home.dart';
import '../../../../feature/fieldofficer/home/ui/fo_home.dart';
import '../../../../feature/fieldofficer/inventory/ui/inventory_home.dart';
import '../../../../feature/fieldofficer/mccs/ui/mcc.dart';
import '../../../../feature/home/presentation/cubit/home_cubit.dart';
import '../../../../feature/totals/presentation/pages/products/requests.dart';
import '../../../config/theme/colors.dart';
import '../../../feature/auth/presentation/pages/login_page.dart';
import '../../../feature/home/presentation/page/home_page.dart';
import '../../../feature/profile/presentation/pages/profile_page.dart';
import '../../../feature/sales/presentation/pages/sales_page.dart';
import '../../../feature/totals/presentation/pages/totals_collections_page.dart';
import '../../../feature/totals/presentation/pages/totals_collector_page.dart';
import '../../../feature/transporter/pages/trans_requests.dart';
import '../../data/dto/login_response_dto.dart';
import '../../di/injector_container.dart';
import '../../utils/services/autologout.dart';
import '../../utils/user_data.dart';

class BottomNavigationContainer extends StatefulWidget {
  final int index;
  const BottomNavigationContainer({super.key, this.index = 0});

  @override
  State<BottomNavigationContainer> createState() =>
      _BottomNavigationContainerState();
}

class _BottomNavigationContainerState extends State<BottomNavigationContainer>
    with WidgetsBindingObserver {
  int currentIndex = 0;
  String? role;
  String? foRole;
  InactivityService? _inactivityService;
  late bool isLoggedIn = false;
  late BuildContext scaffoldContext; // Add this to store Scaffold context

  List<Widget> _screens = <Widget>[
    TodaysCollectionsPage(),
    const HomePage(),
    // const CollectorsStats(),
    const Requests(),
    const FarmersPage(),
    // const TotalsPage()
  ];

  void _updateIndex(int index) {
    setState(() {
      currentIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();
    currentIndex = widget.index;
    WidgetsBinding.instance.addObserver(this);
    startInactivityService(context);
    loadLoginState();
    fetchUserRole();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void fetchUserRole() {
    final prefs = sl<SharedPreferences>();
    final userData = prefs.getString("userData");
    final user = LoginResponseDto.fromJson(jsonDecode(userData!));
    final roles = user.roles!.map((e) => e.name).toList();
    final role = roles[0];
    foRole = role;
    if (role == "SALES_PERSON") {
      setState(() {
        //_screens.add(const ProfilePage());
        this.role = "SALES_PERSON";
        _screens.removeAt(1);
        _screens.insert(1, const SalesPage());
      });
    } else if (role == "TOTALS_COLLECTOR") {
      setState(() {
        this.role = "TOTALS_COLLECTOR";
        _screens.removeAt(0);
        _screens.insert(0, const TotalsCollectorHomePage());
        _screens.removeAt(1);
        _screens.insert(1, const TotalsCollectionsHistory());
        _screens.removeAt(2);
        //_screens.insert(2, const ProfilePage());
      });
    } else if (foRole == "FIELD_OFFICER") {
      setState(() {
        _screens.removeRange(0, _screens.length - 1);
        _screens.insert(0, const FOHomePage());
        _screens.insert(1, const MccPage());
        _screens.insert(2, const InventoryHome());
        _screens.insert(3, const AllFarmers());
        _screens = const [
          FOHomePage(),
          MccPage(),
          InventoryHome(),
          AllFarmers()
        ];
      });
    } else if (foRole == "TRANSPORTER") {
      setState(() {
        _screens.removeRange(0, _screens.length - 1);
        _screens.insert(0, TodaysCollectionsPage());
        _screens.insert(1, const HomePage());
        _screens.insert(2, const TransporterRequests());
        _screens.insert(3, const FarmersPage());
      });
    } else {
      setState(() {
        _screens.add(const ProfilePage());
        this.role = "MILK_COLLECTOR";
      });
    }
  }

  // void getRoutes() {
  //   BlocProvider.of<RoutesCubit>(context).getCollectorRoutes(getUserData().id!);
  // }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return BlocProvider(
      create: (context) => sl<HomeCubit>()..getMyRoutes(getUserData().id!),
      child: Scaffold(
        body: Builder(builder: (context) {
          scaffoldContext = context;
          return _screens[currentIndex];
        }),
        bottomNavigationBar: NavigationBar(
          surfaceTintColor: isDarkMode
              ? AppColors.darkColorScheme.onSurface
              : AppColors.lightColorScheme.onSurface,
          indicatorColor: AppColors.fadeTeal,
          selectedIndex: currentIndex,
          animationDuration: const Duration(milliseconds: 200),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: _updateIndex,
          destinations: _buildNavigationDestinations(),
          /*[
              role == "Sales Person" ?
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                label: 'Profile',
                selectedIcon: Icon(Icons.person),
              ) : NavigationDestination(
                icon: Icon(Icons.home_outlined),
                label: 'Home',
                selectedIcon: Icon(Icons.home_filled),
              ),
            ],*/
        ),
      ),
    );
  }

  List<Widget> _buildNavigationDestinations() {
    final List<Widget> navigationDestinations = [];
    if (role == "SALES_PERSON") {
      navigationDestinations.add(
        const NavigationDestination(
          icon: Icon(Icons.home_outlined),
          label: 'Home',
          selectedIcon: Icon(Icons.home_filled),
        ),
      );
      navigationDestinations.add(
        const NavigationDestination(
          icon: Icon(Icons.energy_savings_leaf_outlined),
          label: 'Sales',
          selectedIcon: Icon(Icons.energy_savings_leaf_sharp),
        ),
      );
      navigationDestinations.add(
        const NavigationDestination(
          icon: Icon(Icons.trending_down_sharp),
          label: 'Collections',
          selectedIcon: Icon(Icons.trending_down_sharp),
        ),
      );
      /*navigationDestinations.add(
        const NavigationDestination(
          icon: Icon(Icons.person_outline),
          label: 'Profile',
          selectedIcon: Icon(Icons.person),
        ),
      );*/
    } else if (role == "MILK_COLLECTOR") {
      navigationDestinations.add(
        const NavigationDestination(
          icon: Icon(Icons.trending_down_sharp),
          label: 'Collections',
          selectedIcon: Icon(Icons.trending_down_sharp),
        ),
      );
      navigationDestinations.add(
        const NavigationDestination(
          icon: Icon(Icons.query_stats_outlined),
          label: 'Home',
          selectedIcon: Icon(Icons.home_filled),
        ),
      );
      navigationDestinations.add(const NavigationDestination(
          icon: Icon(Icons.inventory), label: "Requests"));
      navigationDestinations.add(
        const NavigationDestination(
          icon: Icon(Icons.people_alt_outlined),
          label: 'Farmers',
          selectedIcon: Icon(Icons.people),
        ),
      );
    } else if (foRole == "FIELD_OFFICER") {
      navigationDestinations.add(const NavigationDestination(
        icon: Icon(Icons.home_outlined),
        label: "home",
        selectedIcon: Icon(Icons.home_filled),
      ));

      navigationDestinations.add(const NavigationDestination(
        icon: Icon(Icons.route_outlined),
        label: "mcc",
        selectedIcon: Icon(Icons.route_rounded),
      ));

      navigationDestinations.add(const NavigationDestination(
        icon: Icon(Icons.inventory_2),
        label: "inventory",
        selectedIcon: Icon(Icons.inventory_2_outlined),
      ));

      navigationDestinations.add(const NavigationDestination(
        icon: Icon(Icons.people_sharp),
        label: "farmers",
        selectedIcon: Icon(Icons.people_rounded),
      ));
    } else if (foRole == "TRANSPORTER") {
      navigationDestinations.add(
        const NavigationDestination(
          icon: Icon(Icons.trending_down_sharp),
          label: 'Collections',
          selectedIcon: Icon(Icons.trending_down_sharp),
        ),
      );
      navigationDestinations.add(
        const NavigationDestination(
          icon: Icon(Icons.query_stats_outlined),
          label: 'Home',
          selectedIcon: Icon(Icons.home_filled),
        ),
      );
      navigationDestinations.add(const NavigationDestination(
          icon: Icon(Icons.inventory), label: "Requests"));
      navigationDestinations.add(
        const NavigationDestination(
          icon: Icon(Icons.people_alt_outlined),
          label: 'Farmers',
          selectedIcon: Icon(Icons.people),
        ),
      );
    } else {
      navigationDestinations.add(
        const NavigationDestination(
          icon: Icon(Icons.home_outlined),
          label: 'Home',
          selectedIcon: Icon(Icons.home_filled),
        ),
      );
      navigationDestinations.add(
        const NavigationDestination(
          icon: Icon(Icons.trending_down_sharp),
          label: 'Collections',
          selectedIcon: Icon(Icons.trending_down_sharp),
        ),
      );
      /*navigationDestinations.add(
        const NavigationDestination(
          icon: Icon(Icons.person_2_outlined),
          label: 'Profile',
          selectedIcon: Icon(Icons.person),
        ),
      );*/
    }
    return navigationDestinations;
  }

  void loadLoginState() async {
    final Logger logger = Logger();
    logger.i("initial delay after login before starting timer");
    // Introduce a delay of 7 seconds

    await Future.delayed(const Duration(seconds: 10));
    if (!mounted) return; // Check if the widget is still mounted

    SharedPreferences sharedPrefs = sl<SharedPreferences>();
    if (!mounted) {
      setState(() {
        isLoggedIn = sharedPrefs.getBool('isLoggedIn') ?? false;
      });
    }

    // Start or stop the timer based on login status
    if (isLoggedIn) {
      _inactivityService?.startTimer();
      logger.i("started timer after login");
      debugPrint('💡 AuthService: Login successful, timer started!');
    } else {
      debugPrint('💡 AuthService: Not logged in, timer stopped.');
    }
  }

  void startInactivityService(BuildContext context) {
    _inactivityService?.startTimer();
    if (isLoggedIn) {
      _inactivityService =
          InactivityService(onTimeoutCallback: () => handleLogout(context));
    }
  }

  handleLogout(BuildContext context) {
    SharedPreferences sharedPrefs = sl<SharedPreferences>();
    sharedPrefs.setBool("isLoggedIn", false);
    debugPrint('💡 AuthService: Timer expired, logged out');

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }
}
