import 'package:flutter/material.dart';

import 'package:tlbbtoolkit/app/theme/design_tokens.dart';
import 'package:tlbbtoolkit/core/responsive/breakpoints.dart';

/// 通用下拉筛选（对应原型 `pm-f-item select` 的 Flutter 实现）。
///
/// 自绘「标签 + 弹出菜单」组合：固定宽下拉框 · 9px 圆角 · 底部三角箭头
/// （内联自绘），供各类列表/筛选页复用：
/// - `value` 为当前选中文本，为空时显示 `hint`；
/// - `options` 为 `(value, label)` 元组列表，弹出项点击回传 `value`；
/// - 首项固定为 `hint`（value 为空串），与「未选择」语义一致。
class TgSelect extends StatefulWidget {
  const TgSelect({
    super.key,
    required this.label,
    required this.value,
    required this.hint,
    required this.options,
    required this.onChanged,
    this.width = 150,
  });

  final String label;

  /// 当前选中值（显示文本）；为空显示 hint。
  final String value;
  final String hint;

  /// (value, label)。
  final List<(String, String)> options;
  final ValueChanged<String> onChanged;

  /// 下拉框固定宽（对齐原生 select 稳定宽度）。
  final double width;

  @override
  State<TgSelect> createState() => _TgSelectState();
}

class _TgSelectState extends State<TgSelect> {
  /// 锚定下拉框本身，用于计算弹出菜单可用高度（避开底部悬浮 tabbar）。
  final GlobalKey _anchorKey = GlobalKey();

  /// 弹出菜单默认最小宽度（2 × 56），与 [PopupMenuButton] 默认一致。
  static const double _menuMinWidth = 112;

  /// 弹出菜单默认最大宽度（5 × 56），与 [PopupMenuButton] 默认一致。
  static const double _menuMaxWidth = 280;

  /// 菜单与屏幕边缘的默认留白。
  static const double _screenPadding = 8;

  Future<void> _showMenu() async {
    final anchorContext = _anchorKey.currentContext;
    final overlay = Navigator.of(context).overlay?.context.findRenderObject();
    if (anchorContext == null || overlay is! RenderBox || !overlay.hasSize) {
      return;
    }
    final anchor = anchorContext.findRenderObject() as RenderBox;

    final tg = context.tg;
    final media = MediaQuery.of(context);

    // 移动端底栏是悬浮在内容之上的（不占 Scaffold 底栏插槽），弹出菜单默认
    // 只避开屏幕底缘，内容多时会伸到 tabbar 背后被遮住且滚不到。这里按
    // 「屏幕底部 - tabbar 高度 - 安全区 - 留白」算出菜单可用的最大高度，
    // 让菜单在 tabbar 上方滚动完整露出。
    final mobile =
        Breakpoints.layoutOf(media.size.width) == DeviceLayout.mobile;
    final bottomInset =
        (mobile ? Breakpoints.tabbarOverlayHeight : 0.0) +
        media.padding.bottom +
        _screenPadding;

    final anchorRect = Rect.fromPoints(
      anchor.localToGlobal(Offset.zero, ancestor: overlay),
      anchor.localToGlobal(
        anchor.size.bottomRight(Offset.zero),
        ancestor: overlay,
      ),
    );
    final availableHeight =
        overlay.size.height - anchorRect.bottom - bottomInset;

    final selected = await showMenu<String>(
      context: context,
      positionBuilder: (context, constraints) => RelativeRect.fromRect(
        Rect.fromPoints(
          anchor.localToGlobal(
            Offset(0, anchor.size.height),
            ancestor: overlay,
          ),
          anchor.localToGlobal(
            anchor.size.bottomRight(Offset.zero),
            ancestor: overlay,
          ),
        ),
        Offset.zero & overlay.size,
      ),
      color: tg.inset2,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(9),
        side: BorderSide(color: tg.borderHi),
      ),
      constraints: BoxConstraints(
        minWidth: _menuMinWidth,
        maxWidth: _menuMaxWidth,
        maxHeight: availableHeight > 0 ? availableHeight : 0,
      ),
      items: [
        PopupMenuItem<String>(
          value: '',
          height: 34,
          child: Text(
            widget.hint,
            style: TextStyle(fontSize: 12.5, color: tg.t2),
          ),
        ),
        for (final (v, l) in widget.options)
          PopupMenuItem<String>(
            value: v,
            height: 34,
            child: Text(l, style: TextStyle(fontSize: 12.5, color: tg.t1)),
          ),
      ],
    );
    if (selected != null) {
      widget.onChanged(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    final text = widget.value.isEmpty ? widget.hint : widget.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(fontSize: 10.5, color: tg.t3, letterSpacing: 1.5),
        ),
        const SizedBox(height: 6),
        InkWell(
          key: _anchorKey,
          borderRadius: BorderRadius.circular(9),
          onTap: _showMenu,
          child: Container(
            key: ValueKey('tg-select-${widget.label}'),
            width: widget.width,
            height: 34,
            padding: const EdgeInsets.only(left: 12, right: 10),
            decoration: BoxDecoration(
              color: tg.inset,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: tg.border, width: 1),
            ),
            child: Row(
              children: [
                // 文本占满中间空间（左对齐），箭头固定贴右缘。
                Expanded(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.5, color: tg.t1),
                  ),
                ),
                const SizedBox(width: 8),
                _Chevron(color: tg.t3),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 下拉右箭头（内联三角，对应原型 select 的箭头 SVG）。
class _Chevron extends StatelessWidget {
  const _Chevron({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(10, 6),
      painter: _ChevronPainter(color),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  _ChevronPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final p = Path()
      ..moveTo(1, 1)
      ..lineTo(size.width / 2, size.height - 1)
      ..lineTo(size.width - 1, 1);
    canvas.drawPath(p, paint);
  }

  @override
  bool shouldRepaint(_ChevronPainter old) => old.color != color;
}
