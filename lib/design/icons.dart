import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import 'colors.dart';

/// Semantic icon concepts mapped to Iconsax.
/// Always go through AppIcons / AppIcon — never use Iconsax directly in features.
abstract final class AppIcons {
  static const IconData home = Iconsax.home_2;
  static const IconData roadmap = Iconsax.route_square;
  static const IconData workshops = Iconsax.brush_1;
  static const IconData documents = Iconsax.document_text;
  static const IconData journal = Iconsax.book_1;
  static const IconData team = Iconsax.people;
  static const IconData finances = Iconsax.wallet_3;
  static const IconData task = Iconsax.task_square;
  static const IconData check = Iconsax.tick_circle;
  static const IconData add = Iconsax.add;
  static const IconData search = Iconsax.search_normal_1;
  static const IconData settings = Iconsax.setting_2;
  static const IconData notification = Iconsax.notification;
  static const IconData trash = Iconsax.trash;
  static const IconData edit = Iconsax.edit_2;
  static const IconData export = Iconsax.export_1;
  static const IconData download = Iconsax.document_download;
  static const IconData print = Iconsax.printer;
  static const IconData link = Iconsax.link_21;
  static const IconData calendar = Iconsax.calendar_1;
  static const IconData clock = Iconsax.clock;
  static const IconData flag = Iconsax.flag;
  static const IconData chart = Iconsax.chart_2;
  static const IconData idea = Iconsax.lamp_on;
  static const IconData briefcase = Iconsax.briefcase;
  static const IconData money = Iconsax.money_recive;
  static const IconData message = Iconsax.message;
  static const IconData attach = Iconsax.attach_circle;
  static const IconData camera = Iconsax.camera;
  static const IconData chevronRight = Iconsax.arrow_right_3;
  static const IconData chevronDown = Iconsax.arrow_down_1;
  static const IconData more = Iconsax.more;
  static const IconData filter = Iconsax.filter;
  static const IconData info = Iconsax.info_circle;
  static const IconData lock = Iconsax.lock;
  static const IconData eye = Iconsax.eye;
  static const IconData copy = Iconsax.copy;
  static const IconData close = Iconsax.close_circle;
  static const IconData drag = Iconsax.grid_8;
  static const IconData pause = Iconsax.pause;
  static const IconData play = Iconsax.play;
  static const IconData bell = Iconsax.notification;
  static const IconData user = Iconsax.user;
  static const IconData users = Iconsax.people;
  static const IconData star = Iconsax.star_1;
  static const IconData warning = Iconsax.warning_2;
  static const IconData window = Iconsax.maximize_3;
  static const IconData split = Iconsax.row_horizontal;
  static const IconData tab = Iconsax.slider_horizontal_1;
}

/// Sized Iconsax icon with correct default color.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size = 16,
    this.color,
  });

  final IconData icon;
  final double size;
  final Color? color;

  /// Common sizes from design system
  static const double size16 = 16;
  static const double size20 = 20;
  static const double size24 = 24;

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: size,
      color: color ?? AppColors.ink700,
    );
  }
}
