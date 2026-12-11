import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'models/enums.dart';
import 'screens/bagi_hasil_screen.dart';
import 'screens/beranda_screen.dart';
import 'screens/data_screen.dart';
import 'screens/detail_musim_screen.dart';
import 'screens/form_biaya_screen.dart';
import 'screens/form_lahan_screen.dart';
import 'screens/form_musim_screen.dart';
import 'screens/form_orang_screen.dart';
import 'screens/form_panen_screen.dart';
import 'screens/grafik_screen.dart';
import 'screens/musim_list_screen.dart';
import 'screens/shell_screen.dart';

final _rootKey = GlobalKey<NavigatorState>();

int? _id(GoRouterState s, String key) => int.tryParse(s.pathParameters[key] ?? '');

final appRouter = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: '/beranda',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => ShellScreen(shell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/beranda', builder: (_, _) => const BerandaScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/musim', builder: (_, _) => const MusimListScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/data', builder: (_, _) => const DataScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/grafik', builder: (_, _) => const GrafikScreen()),
        ]),
      ],
    ),
    // Layar penuh (di atas bottom navigation)
    GoRoute(
      parentNavigatorKey: _rootKey,
      path: '/musim-baru',
      builder: (_, _) => const FormMusimScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootKey,
      path: '/m/:id',
      builder: (_, s) => DetailMusimScreen(musimId: _id(s, 'id')!),
      routes: [
        GoRoute(
            parentNavigatorKey: _rootKey,
            path: 'edit',
            builder: (_, s) => FormMusimScreen(musimId: _id(s, 'id'))),
        GoRoute(
            parentNavigatorKey: _rootKey,
            path: 'bagi-hasil',
            builder: (_, s) => BagiHasilScreen(musimId: _id(s, 'id')!)),
        GoRoute(
            parentNavigatorKey: _rootKey,
            path: 'panen/:pid',
            builder: (_, s) =>
                FormPanenScreen(musimId: _id(s, 'id')!, panenId: _id(s, 'pid'))),
        GoRoute(
            parentNavigatorKey: _rootKey,
            path: 'biaya/:bid',
            builder: (_, s) =>
                FormBiayaScreen(musimId: _id(s, 'id')!, biayaId: _id(s, 'bid'))),
      ],
    ),
    GoRoute(
      parentNavigatorKey: _rootKey,
      path: '/orang/:peran/:oid',
      builder: (_, s) => FormOrangScreen(
          peran: Peran.fromName(s.pathParameters['peran']!), orangId: _id(s, 'oid')),
    ),
    GoRoute(
      parentNavigatorKey: _rootKey,
      path: '/lahan/:lid',
      builder: (_, s) => FormLahanScreen(lahanId: _id(s, 'lid')),
    ),
  ],
);

/// Path helper. id "baru" = tambah data.
class Routes {
  Routes._();
  static String detailMusim(int id) => '/m/$id';
  static String editMusim(int id) => '/m/$id/edit';
  static String bagiHasil(int id) => '/m/$id/bagi-hasil';
  static String panen(int musimId, [int? id]) => '/m/$musimId/panen/${id ?? 'baru'}';
  static String biaya(int musimId, [int? id]) => '/m/$musimId/biaya/${id ?? 'baru'}';
  static String orang(Peran p, [int? id]) => '/orang/${p.name}/${id ?? 'baru'}';
  static String lahan([int? id]) => '/lahan/${id ?? 'baru'}';
}
