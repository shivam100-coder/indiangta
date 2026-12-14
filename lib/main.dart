import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(
    const Directionality(textDirection: TextDirection.ltr, child: Drive()),
  );
}

const ink = Color(0xff14243b),
    gold = Color(0xffffc745),
    cream = Color(0xfffff2da);
const stops = [
  Offset(0, 32),
  Offset(32, 32),
  Offset(32, -32),
  Offset(-32, -32),
  Offset(-32, 64),
  Offset(64, 64),
  Offset(64, 0),
  Offset.zero,
];
const names = [
  'Chai Chowk',
  'Rang Bazaar',
  'Suraj Gate',
  'Kesar Lane',
  'Mor Haveli',
  'Amber Road',
  'Jal Market',
  'Auto Stand',
];

class Drive extends StatefulWidget {
  const Drive({super.key});
  @override
  State<Drive> createState() => Game();
}

class Game extends State<Drive>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late Ticker clock;
  double last = 0,
      t = 0,
      x = 0,
      z = 0,
      a = 0,
      v = 0,
      time = 90,
      boost = 1,
      hit = 0,
      flash = 0;
  int mode = 0, n = 0, best = 0;
  bool race = false, night = false, far = false;
  final keys = <String>{};
  Offset get goal => stops[n % stops.length];
  Offset car(int i) => Offset(
    (i % 5 - 2) * 32 + (i < 5 ? 2.7 : -2.7),
    ((i * 47 + t * (i < 5 ? 6 : -7)) % 144) - 72,
  );
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    clock = createTicker(frame)..start();
  }

  @override
  void dispose() {
    clock.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && mode == 1) pause();
  }

  void pause() {
    keys.clear();
    setState(() => mode = 2);
  }

  int ride = 0, cash = 40, stars = 0;
  bool get foot => ride < 0;
  Offset get pos => Offset(x, z);
  final parked = [Offset.zero, const Offset(4, 3), const Offset(-4, 3)];
  final angles = [0.0, 0.0, 0.0];
  static const fleet = ['AUTO', 'CAR', 'BIKE'];
  static const shops = [
    Offset(6, 12),
    Offset(-6, 12),
    Offset(38, 44),
    Offset(-38, -20),
  ];
  final trail = <Offset>[];
  Offset cop = Offset.zero;
  double siren = 0, heading = 0, notice = 0, tea = 0;
  String message = '';
  int near(List<Offset> items, double range, {int skip = -1}) {
    int k = -1;
    for (int i = 0; i < items.length; i++) {
      final d = (pos - items[i]).distance;
      if (i != skip && d < range) {
        k = i;
        range = d;
      }
    }
    return k;
  }

  void say(String s) {
    message = s;
    notice = 2;
  }

  void changeRide() {
    keys.clear();
    v = 0;
    if (!foot) {
      parked[ride] = pos;
      angles[ride] = a;
      ride = -1;
      for (final turn in [pi / 2, -pi / 2, 0.0, pi]) {
        final p = pos + Offset(sin(a + turn), cos(a + turn)) * 2;
        if (road(p.dx, p.dy)) {
          x = p.dx;
          z = p.dy;
          break;
        }
      }
      say('Blue dots = rides');
    } else {
      final k = near(parked, 3.3);
      if (k < 0) {
        say('Blue dots = parked rides');
        return;
      }
      ride = k;
      x = parked[k].dx;
      z = parked[k].dy;
      a = angles[k];
      say(fleet[k]);
    }
  }

  void buy(int i) {
    if (i < 0 || i >= shops.length || (shops[i] - pos).distance >= 4) return;
    final price = i.isEven ? 10 : 20;
    if (cash < price) {
      say('Earn more from deliveries');
      return;
    }
    cash -= price;
    if (i.isEven) {
      tea = 30;
      say('Masala chai • Fast sprint 30s');
    } else {
      boost = 1;
      tea = 45;
      say('Thali • Boost full + sprint 45s');
    }
  }

  void chase(double dt) {
    notice = max(0, notice - dt);
    tea = max(0, tea - dt);
    if (stars == 0) return;
    siren -= dt;
    if (siren <= 0) {
      stars = 0;
      say('Chase over');
      return;
    }
    if ((pos - trail.last).distance > .65) trail.add(pos);
    double step = (5 + stars * 1.6) * dt;
    while (trail.length > 1 && (trail.first - cop).distance <= step) {
      step -= (trail.first - cop).distance;
      cop = trail.removeAt(0);
    }
    final delta = trail.first - cop;
    if (delta.distance > .001) {
      heading = atan2(delta.dx, delta.dy);
      cop += delta * (min(step, delta.distance) / delta.distance);
    }
    if ((cop - pos).distance < 1.9) {
      final fine = min(cash, 25 * stars);
      cash -= fine;
      stars = 0;
      v = 0;
      hit = 1;
      say('Stopped • Fine Rs $fine');
    }
  }

  void start(bool timed) {
    keys.clear();
    parked.setAll(0, [Offset.zero, const Offset(4, 3), const Offset(-4, 3)]);
    angles.fillRange(0, 3, 0);
    stars = ride = 0;
    cash = 40;
    notice = tea = 0;
    trail.clear();
    race = timed;
    mode = 1;
    n = 0;
    x = z = a = v = hit = flash = 0;
    time = 90;
    boost = 1;
    setState(() {});
  }

  bool road(double u, double w) =>
      u.abs() < 70 &&
      w.abs() < 70 &&
      min(
            (u - 32 * (u / 32).round()).abs(),
            (w - 32 * (w / 32).round()).abs(),
          ) <
          5.7;
  void frame(Duration d) {
    final now = d.inMicroseconds / 1e6, dt = min(.05, now - last);
    last = now;
    if (mode > 1) return;
    t += dt;
    if (mode == 1) {
      if (race && (time -= dt) <= 0) {
        time = 0;
        mode = 3;
        best = max(best, n);
        keys.clear();
      }
      chase(dt);
      hit = max(0, hit - dt);
      flash = max(0, flash - dt);
      bool nitro = !foot && keys.contains('BOOST') && boost > 0.02;
      boost = (boost + dt * (nitro ? -.45 : .10)).clamp(0, 1);
      double target = nitro
          ? 25
          : keys.contains('GO')
          ? 14
          : keys.contains('REV')
          ? -7
          : 0;
      if (foot) {
        target = keys.contains('GO')
            ? (keys.contains('BOOST') ? (tea > 0 ? 11 : 7) : 4)
            : keys.contains('REV')
            ? -3
            : 0;
      } else if (ride == 1) {
        target *= 1.26;
      } else if (ride == 2) {
        target *= 1.13;
      }
      v += (target - v) * min(1, dt * (keys.contains('REV') ? 5 : 2.4));
      a +=
          dt *
          (foot
              ? 2.6
              : ride == 2
              ? 2.2
              : 1.78) *
          ((keys.contains('R') ? 1 : 0) - (keys.contains('L') ? 1 : 0));
      double u = x + sin(a) * v * dt, w = z + cos(a) * v * dt;
      if (road(u, w)) {
        x = u;
        z = w;
      } else {
        v *= -.25;
        hit = .15;
      }
      for (int i = 0; i < 10; i++) {
        if (!foot && hit <= 0 && (car(i) - Offset(x, z)).distance < 2.1) {
          if (stars == 0) {
            cop = pos;
            for (final dir in [
              a + pi,
              a,
              a + pi / 2,
              a - pi / 2,
              0.0,
              pi,
              pi / 2,
              -pi / 2,
            ]) {
              final p = pos + Offset(sin(dir), cos(dir)) * 12;
              if (road(p.dx, p.dy) && road((x + p.dx) / 2, (z + p.dy) / 2)) {
                cop = p;
                break;
              }
            }
            trail
              ..clear()
              ..add(pos);
          }
          stars = min(3, stars + 1);
          siren = 14;
          v = -4;
          hit = 1.2;
          if (race) time = max(0, time - 2);
        }
      }
      if ((goal - Offset(x, z)).distance < 4) {
        cash += 80;
        n++;
        flash = 1.5;
        boost = 1;
        HapticFeedback.lightImpact();
        if (race && n == 8) {
          mode = 3;
          best = 8;
          keys.clear();
        }
      }
    }
    setState(() {});
  }

  Widget button(
    String s,
    VoidCallback fn, {
    bool hot = false,
    double w = 100,
  }) => GestureDetector(
    onTap: fn,
    child: Container(
      width: w,
      height: 44,
      decoration: BoxDecoration(
        color: hot ? gold : ink.withAlpha(230),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white24),
      ),
      alignment: Alignment.center,
      child: Text(
        s,
        style: TextStyle(
          color: hot ? ink : cream,
          fontSize: 13,
          fontWeight: FontWeight.w900,
        ),
      ),
    ),
  );
  Widget pad(String k, String label, double w) => Listener(
    onPointerDown: (_) => keys.add(k),
    onPointerUp: (_) => keys.remove(k),
    onPointerCancel: (_) => keys.remove(k),
    child: Container(
      width: w,
      height: 66,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: keys.contains(k)
            ? Colors.white
            : k == 'GO'
            ? gold
            : ink.withAlpha(210),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white38, width: 2),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: k.length == 1 && k != 'G' ? 36 : 16,
          fontWeight: FontWeight.w900,
          color: keys.contains(k) || k == 'GO' ? ink : cream,
        ),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => DefaultTextStyle(
    style: const TextStyle(
      color: cream,
      fontSize: 14,
      fontWeight: FontWeight.w700,
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(painter: City(this)),
        if (mode == 1)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        button(
                          night ? 'DAY' : 'NIGHT',
                          () => night = !night,
                          w: 64,
                        ),
                        button(far ? 'NEAR' : 'FAR', () => far = !far, w: 56),
                        button('II', pause, w: 44),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: ink.withAlpha(235),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${race ? "${time.ceil()}s   •   $n / 8" : "FREE RIDE"}    •    Rs $cash',
                            style: const TextStyle(color: gold),
                          ),
                          Text(
                            notice > 0
                                ? message
                                : stars > 0
                                ? "POLICE  ${"★" * stars}  ${siren.ceil()}s"
                                : flash > 0
                                ? 'Delivered!  +80'
                                : hit > .2
                                ? 'Traffic!  Slow down'
                                : '${names[n % 8]}   ${(goal - Offset(x, z)).distance.ceil()} m',
                          ),
                        ],
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        button(
                          !foot
                              ? 'EXIT'
                              : near(parked, 3.3) < 0
                              ? 'FIND RIDE'
                              : 'GET ${fleet[near(parked, 3.3)]}',
                          changeRide,
                          w: 106,
                        ),
                        if (near(shops, 4) >= 0)
                          button(
                            near(shops, 4).isEven
                                ? 'CHAI  Rs10'
                                : 'THALI  Rs20',
                            () => buy(near(shops, 4)),
                            hot: true,
                            w: 106,
                          ),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        pad('L', '‹', 68),
                        const SizedBox(width: 8),
                        pad('R', '›', 68),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SizedBox(
                          width: 78,
                          child: LinearProgressIndicator(
                            value: boost,
                            color: gold,
                            backgroundColor: ink,
                          ),
                        ),
                        pad('BOOST', foot ? 'RUN' : 'BOOST', 78),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            pad('REV', foot ? 'BACK' : 'REV', 68),
                            const SizedBox(width: 6),
                            pad('GO', foot ? 'WALK' : 'GO', 80),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Text(
                      '${(v.abs() * 3.6).round()} km/h',
                      style: const TextStyle(
                        fontSize: 18,
                        shadows: [Shadow(blurRadius: 6)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (mode != 1)
          DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [ink, Color(0xcc14243b), Color(0x0014243b)],
                stops: [0, .33, .75],
              ),
            ),
            child: SafeArea(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: .48,
                  heightFactor: .88,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'R A J A S T H A N     /     0 1',
                          style: TextStyle(color: gold, fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          mode == 0
                              ? 'GULABI'
                              : mode == 2
                              ? 'PIT STOP'
                              : n == 8
                              ? 'SHABAASH!'
                              : 'TIME UP',
                          style: const TextStyle(
                            fontSize: 53,
                            fontWeight: FontWeight.w900,
                            height: 1,
                          ),
                        ),
                        Text(
                          mode == 0 ? 'DRIVE' : 'Rs $cash',
                          style: const TextStyle(
                            color: gold,
                            fontSize: 52,
                            fontWeight: FontWeight.w900,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          mode == 3
                              ? '$n deliveries   /   Best  $best'
                              : 'Follow the mint gates.  8 drops in 90s.',
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            button(
                              mode == 2 ? 'RESUME' : 'TIMED RUN',
                              () {
                                if (mode == 2) {
                                  setState(() => mode = 1);
                                } else {
                                  start(true);
                                }
                              },
                              hot: true,
                              w: 125,
                            ),
                            const SizedBox(width: 8),
                            button(mode == 2 ? 'MENU' : 'FREE RIDE', () {
                              if (mode == 2) {
                                setState(() {
                                  mode = 0;
                                  x = z = a = 0;
                                  n = 0;
                                });
                              } else {
                                start(false);
                              }
                            }, w: 120),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Hold GO + turn   /   REV brakes & reverses',
                          style: TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

typedef V = (double, double, double);

class City extends CustomPainter {
  City(this.g);
  final Game g;
  late Canvas c;
  late double cx, cz, cy, co, si, f, m, h;
  final faces = <(double, Path, Color)>[];
  final brush = Paint();
  @override
  bool shouldRepaint(City old) => true;
  V view(double x, double y, double z) =>
      ((x - cx) * co - (z - cz) * si, y - cy, (x - cx) * si + (z - cz) * co);
  Offset screen(V p) => Offset(m + p.$1 * f / p.$3, h - p.$2 * f / p.$3);
  void face(List<V> vs, int tint, {double light = 1, bool floor = false}) {
    final points = <Offset>[];
    double d = 0;
    var b = vs.last;
    for (final p in vs) {
      if ((p.$3 > .35) != (b.$3 > .35)) {
        final k = (.35 - b.$3) / (p.$3 - b.$3);
        points.add(
          screen((b.$1 + (p.$1 - b.$1) * k, b.$2 + (p.$2 - b.$2) * k, .35)),
        );
      }
      if (p.$3 > .35) points.add(screen(p));
      d += p.$3;
      b = p;
    }
    if (points.length < 3) return;
    d /= vs.length;
    final path = Path()..addPolygon(points, true);
    if (!path.getBounds().overlaps(c.getLocalClipBounds())) return;
    Color color = Color(0xff000000 | tint);
    if (g.night && tint != 0x55ffcc && tint != 0xffdf73) light *= .59;
    color = Color.lerp(Colors.black, color, light)!;
    if (floor) {
      c.drawPath(path, brush..color = color);
    } else {
      faces.add((
        d,
        path,
        Color.lerp(
          color,
          g.night ? ink : const Color(0xffffd3ae),
          ((d - 30) / 85).clamp(0, .85),
        )!,
      ));
    }
  }

  void tile(
    double x,
    double z,
    double w,
    double l,
    int color, {
    double y = 0,
    bool floor = true,
  }) {
    w /= 2;
    l /= 2;
    face(
      [
        view(x - w, y, z - l),
        view(x + w, y, z - l),
        view(x + w, y, z + l),
        view(x - w, y, z + l),
      ],
      color,
      floor: floor,
    );
  }

  void box(
    double x,
    double z,
    double y,
    double w,
    double l,
    double height,
    int color, {
    double angle = 0,
  }) {
    final center = view(x, y, z);
    if (center.$3 < -w - l ||
        center.$3 > 87 ||
        center.$1.abs() > max(0, center.$3) * m / f + (w + l) * 2)
      return;
    final u = cos(angle), v = sin(angle);
    V p(double i, double j, double k) =>
        view(x + i * u + j * v, k, z + j * u - i * v);
    w /= 2;
    l /= 2;
    final bottom = [p(-w, -l, y), p(w, -l, y), p(w, l, y), p(-w, l, y)];
    final top = [for (final q in bottom) (q.$1, q.$2 + height, q.$3)];
    for (int i = 0; i < 4; i++) {
      int j = (i + 1) % 4;
      final a = bottom[i], b = bottom[j];
      if (a.$1 * b.$3 - a.$3 * b.$1 < 0)
        face([a, b, top[j], top[i]], color, light: i.isEven ? 0.91 : .72);
    }
    if (cy > y + height) face(top, color);
  }

  void flush() {
    faces.sort((a, b) => b.$1.compareTo(a.$1));
    for (final el in faces) {
      c.drawPath(el.$2, brush..color = el.$3);
    }
    faces.clear();
  }

  void person(double x, double z, double a, int color, double swing) {
    void limb(
      double u,
      double v,
      double y,
      double w,
      double l,
      double ht,
      int col,
    ) => box(
      x + u * cos(a) + v * sin(a),
      z - u * sin(a) + v * cos(a),
      y,
      w,
      l,
      ht,
      col,
      angle: a,
    );
    for (double k in [-1, 1]) {
      limb(.145 * k, swing * k, .09, .22, .25, .74, 0x283550);
      limb(.145 * k, swing * k + .05, 0, .23, .39, .14, 0x151828);
      limb(.38 * k, -swing * k, .84, .15, .21, .55, color);
      limb(.38 * k, -swing * k, .72, .15, .19, .16, 0xb56a44);
    }
    limb(0, 0, .78, .62, .39, .71, color);
    limb(0, 0, 1.49, .4, .39, .41, 0xc57a4e);
    limb(0, -.03, 1.81, .45, .45, .17, 0x312036);
    limb(0, -.23, 1.1, .43, .1, .12, 0xffce50);
  }

  void vehicle(int id, Offset p, double a) {
    if (id == 2) {
      for (double k in [-.78, .78])
        box(
          p.dx + k * sin(a),
          p.dy + k * cos(a),
          0,
          .27,
          .62,
          .67,
          0x192132,
          angle: a,
        );
      box(p.dx, p.dy, .46, .55, 1.8, .47, 0xf64c35, angle: a);
      box(p.dx, p.dy, .92, .48, 1, .12, 0x232533, angle: a);
      box(
        p.dx + .75 * sin(a),
        p.dy + .75 * cos(a),
        1,
        1,
        .18,
        .21,
        0xffdf73,
        angle: a,
      );
      if (g.ride == 2 && p == g.pos) person(p.dx, p.dy, a, 0x137cd1, 0);
    } else {
      auto(p.dx, p.dy, a, id == 0, 1);
    }
  }

  void auto(double x, double z, double a, bool player, int i) {
    void piece(
      double r,
      double s,
      double y,
      double w,
      double l,
      double ht,
      int col,
    ) => box(
      x + r * cos(a) + s * sin(a),
      z + s * cos(a) - r * sin(a),
      y,
      w,
      l,
      ht,
      col,
      angle: a,
    );
    int paint = player
        ? 0x00ae81
        : [0xd74e3a, 0x1487ae, 0xf9eed4, 0xf49934][i % 4];
    for (double r in [-.76, .76]) {
      for (double s in [-.91, .91]) {
        piece(r, s, 0, .24, .55, .55, 0x132036);
      }
    }
    piece(0, 0, .33, 1.72, 2.95, .7, paint);
    piece(0, -.14, 1, 1.56, 2.24, player ? 1 : .61, 0x213751);
    piece(
      0,
      -.14,
      player ? 1.93 : 1.56,
      1.74,
      2.45,
      .2,
      player ? 0xffb71a : paint,
    );
    if (player) {
      piece(0, -1.32, 1, 1.7, .12, 1, 0xfba21e);
      piece(0, -1.401, 1.28, 1.28, .06, .48, 0x1b344a);
      piece(0, -1.44, 1.3, 1.1, .03, .08, 0x496784);
      piece(0, -1.51, .72, 1.55, .06, .07, 0xffdf73);
      piece(0, -1.56, .46, .54, .05, .22, 0xffdf73);
      for (double r in [-.71, .71])
        piece(r, -1.55, .53, .23, .1, .27, 0xff3924);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    c = canvas;
    final w = size.width, H = size.height;
    final menu = g.mode == 0;
    final a = menu ? 0.07 * sin(g.t * .6) : g.a;
    co = cos(a);
    si = sin(a);
    double dist = menu
        ? 6
        : g.far
        ? 10
        : 7;
    cx = g.x - dist * si;
    cz = g.z - dist * co;
    cy = menu
        ? 2.65
        : g.far
        ? 6
        : 3.7;
    m = w * (menu ? 0.7 : .5);
    f = H * (menu ? 1.24 : .94);
    h = H * (menu ? 0.42 : .30);
    final sky = Offset.zero & size;
    c.drawRect(
      sky,
      brush
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: g.night
              ? [ink, const Color(0xff71548a)]
              : [const Color(0xff5cbacf), const Color(0xffffdba2)],
          stops: const [0, .42],
        ).createShader(sky),
    );
    brush.shader = null;
    c.drawCircle(
      Offset(w * .78, H * .14),
      H * .078,
      brush..color = g.night ? cream : const Color(0xffffe7a8),
    );
    c.drawRect(
      Rect.fromLTWH(0, h, w, H),
      brush..color = g.night ? ink : const Color(0xffd9ab80),
    );
    for (int k = -2; k <= 2; k++) {
      double r = k * 32;
      tile(r, 0, 14, 144, 0x535467);
      tile(0, r, 144, 14, 0x535467);
    }
    for (int k = -2; k <= 2; k++) {
      double r = k * 32;
      for (double j = -68; j <= 68; j += 4) {
        if ((j - 32 * (j / 32).round()).abs() < 8) continue;
        tile(r, j, .13, 2, 0xffdf73);
        tile(j, r, 2, .13, 0xffdf73);
        for (double s in [-6.1, 6.1]) {
          tile(r + s, j, .12, 4, 0xffefd3);
          tile(j, r + s, 4, .12, 0xffefd3);
        }
      }
    }
    for (int i = -2; i < 2; i++) {
      for (int j = -2; j < 2; j++) {
        double x = 16 + i * 32, z = 16 + j * 32;
        final block = view(x, 0, z);
        if (block.$3 < -15 ||
            block.$3 > 100 ||
            block.$1.abs() > max(m, w - m) / f * (block.$3 + 15) + 15)
          continue;
        final id = (i + 2) * 4 + j + 2;
        tile(x, z, 19, 19, 0xd5946e);
        for (int side = 0; side < 4; side++) {
          bool vertical = side.isEven;
          double sign = side < 2 ? 1 : -1;
          void detail(
            double along,
            double out,
            double y,
            double width,
            double depth,
            double height,
            int color,
          ) => box(
            x + (vertical ? sign * out : along),
            z + (vertical ? along : sign * out),
            y,
            vertical ? depth : width,
            vertical ? width : depth,
            height,
            color,
          );
          for (int q = -1; q <= 1; q++) {
            double b = q * 5.4, ht = 5.8 + ((id + q * 3) % 4) * 1.35;
            int wall = [
              0xf28c72,
              0xffb880,
              0xd96058,
              0xf49c83,
              0xeab05f,
            ][(id + q) % 5];
            detail(b, 6.55, 0, 5.42, 3, ht, wall);
            detail(b, 8.08, 0, 3.5, .15, 2.7, 0x31354a);
            detail(
              b,
              8.5,
              2.67,
              4.6,
              1.18,
              .28,
              [0x009688, 0xe84237, 0xffba2b][(q + id) % 3],
            );
            detail(b, 8, ht - .25, 5.5, .58, .31, 0xffdda6);
            for (double offset in [-1.25, 0, 1.25]) {
              detail(
                b + offset,
                8.12,
                3.68,
                .8,
                .23,
                1.38,
                g.night ? 0xffdf73 : 0x593a50,
              );
              detail(b + offset, 8.13, 5, .54, .23, .32, 0xffdfaa);
            }
            if ((Offset(x, z) - g.pos).distance < 36) {
              detail(b, 8.34, 3.31, 4.2, .88, .19, 0xffd097);
              for (double k in [-1.9, 1.9])
                detail(b + k, 8.35, 0, .26, .4, 2.7, 0xffe4b5);
              for (int k = -2; k <= 2; k++) {
                detail(
                  b + k * .83,
                  8.97,
                  2.39,
                  .8,
                  .16,
                  .34,
                  k.isEven ? 0xffedbb : 0xcd4544,
                );
              }
              detail(b, 8.83, 3.91, 4.1, .12, .1, 0x773531);
              for (int k = -3; k <= 3; k++)
                detail(b + k * .62, 8.83, 3.48, .085, .1, .44, 0x933e36);
            }
            if (q == 0) {
              detail(0, 6.55, ht, 3, 3, 1.15, 0xffd492);
              detail(0, 6.55, ht + 1.15, 2, 2, .72, wall);
              detail(0, 6.55, ht + 1.87, .32, .32, 1.3, 0xffdf73);
            }
          }
          detail(-3, 9, 0, .35, .35, 3.1, 0x754638);
          detail(-3, 9, 2.6, 2.35, 2.35, 1.9, 0x21816a);
          detail(-3, 9, 4.45, 1.45, 1.45, .94, 0x4fab65);
        }
      }
    }
    for (int i = 0; i < 10; i++) {
      final p = g.car(i);
      auto(p.dx, p.dy, i < 5 ? 0 : pi, false, i);
    }
    if (!menu) {
      for (int i = 0; i < 3; i++) {
        if (i != g.ride) vehicle(i, g.parked[i], g.angles[i]);
      }
      for (int i = 0; i < 32; i++) {
        final xx = (i % 8 ~/ 2 - 2) * 32 + (i.isEven ? 6.5 : 25.5);
        final zz = (i ~/ 8 - 2) * 32 + 16 + 8 * sin(g.t * .22 + i * 4.1);
        if ((Offset(xx, zz) - g.pos).distance < 42)
          person(
            xx,
            zz,
            cos(g.t * .22 + i * 4.1) > 0 ? 0 : pi,
            [0xf56c48, 0x23b590, 0x953e91, 0xffb927][(i + i ~/ 8) % 4],
            sin(g.t * 7 + i) * .18,
          );
      }
      for (int i = 0; i < Game.shops.length; i++) {
        final p = Game.shops[i];
        box(p.dx, p.dy, 0, 1.1, 2, .98, 0x008978);
        box(p.dx, p.dy, 2.1, 1.65, 2.6, .23, 0xffdf73);
        for (double k in [-.85, .85])
          box(p.dx, p.dy + k, 1, .09, .09, 1.2, 0x674033);
        box(p.dx, p.dy, 1, .43, .43, .4, 0xf0a650);
      }
      if (g.stars > 0) {
        auto(g.cop.dx, g.cop.dy, g.heading, false, 2);
        box(
          g.cop.dx,
          g.cop.dy,
          1.76,
          1.2,
          .4,
          .28,
          (g.t * 6).floor().isEven ? 0xff2244 : 0x3377ff,
          angle: g.heading,
        );
      }
    }
    final target = g.goal;
    final ang = atan2(target.dx - g.x, target.dy - g.z);
    for (double r in [-2.6, 2.6]) {
      box(
        target.dx + r * cos(ang),
        target.dy - r * sin(ang),
        0,
        .32,
        .32,
        5,
        0x55ffcc,
      );
    }
    box(target.dx, target.dy, 4.8, 5.6, .4, .4, 0x55ffcc, angle: ang);
    box(
      target.dx,
      target.dy,
      2.6 + sin(g.t * 4) * .35,
      1,
      1,
      1,
      0xffdf73,
      angle: g.t * 2,
    );
    flush();
    final pos = screen(view(g.x, 0, g.z));
    c.drawOval(
      Rect.fromCenter(
        center: pos,
        width: 2.65 * f / dist,
        height: .85 * f / dist,
      ),
      brush..color = Colors.black38,
    );
    if (menu) {
      auto(g.x, g.z, g.a, true, 0);
    } else if (g.foot) {
      person(
        g.x,
        g.z,
        g.a,
        0x137cd1,
        sin(g.t * 10) * min(.23, g.v.abs() * .06),
      );
    } else {
      vehicle(g.ride, g.pos, g.a);
    }
    flush();
    void decal(
      String label,
      double height,
      double depth,
      double size,
      Color color,
    ) {
      final scale = f / (dist - depth);
      final text = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: color,
            fontSize: scale * size,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(
        c,
        Offset(m - text.width / 2, h + (cy - height) * scale - text.height / 2),
      );
      text.dispose();
    }

    if (menu || g.ride == 0) {
      decal('G U L A B I', 1.54, 1.44, .136, cream);
      decal('RJ 14', .46, 1.58, .105, ink);
      decal('◆  JAIPUR  ◆', .94, 1.48, .119, cream);
    }
    if (g.mode != 1) return;
    if (g.hit > .99) c.drawRect(sky, brush..color = Colors.red.withAlpha(55));
    c.save();
    c.translate(80, 78);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-58, -58, 116, 116),
        const Radius.circular(16),
      ),
      brush..color = ink.withAlpha(230),
    );
    c.scale(.74, -.74);
    brush
      ..strokeWidth = 5
      ..color = const Color(0xff687482);
    for (double r = -64; r <= 64; r += 32) {
      c.drawLine(Offset(-69, r), Offset(69, r), brush);
      c.drawLine(Offset(r, -69), Offset(r, 69), brush);
    }
    for (final p in Game.shops) c.drawCircle(p, 4, brush..color = gold);
    for (int i = 0; i < 3; i++)
      if (i != g.ride)
        c.drawCircle(g.parked[i], 4, brush..color = const Color(0xff52ceff));
    if (g.stars > 0) c.drawCircle(g.cop, 6, brush..color = Colors.red);
    c.drawCircle(target, 7, brush..color = const Color(0xff55ffcc));
    c.translate(g.x, g.z);
    c.rotate(-g.a);
    c.drawPath(
      Path()
        ..moveTo(0, 11)
        ..lineTo(-7, -7)
        ..lineTo(0, -4)
        ..lineTo(7, -7)
        ..close(),
      brush..color = gold,
    );
    c.restore();
    c.save();
    c.translate(w / 2, 96);
    c.rotate(ang - g.a);
    c.drawCircle(Offset.zero, 19, brush..color = ink);
    c.drawPath(
      Path()
        ..moveTo(0, -14)
        ..lineTo(11, 9)
        ..lineTo(0, 4)
        ..lineTo(-11, 9)
        ..close(),
      brush..color = const Color(0xff55ffcc),
    );
    c.restore();
  }
}
