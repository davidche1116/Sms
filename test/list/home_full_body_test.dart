import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/mock_sms_channel.dart';

/// 几百字、多行的正文。结尾标记用来确认滚动后仍是同一段全文。
String longBody({required String ending}) {
  return [for (var i = 1; i <= 12; i++) '第$i行 ${'甲' * 40}', ending].join('\n');
}

Map<String, dynamic> _row({
  required int id,
  required String body,
  int isMms = 0,
}) {
  return {
    '_id': id,
    'thread_id': 1,
    'address': '10010',
    'body': body,
    'date': sampleToday.millisecondsSinceEpoch,
    'read': 1,
    'type': 1,
    'sub_id': 1,
    'is_mms': isMms,
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpHomeHarness();

  testWidgets('短短信完整显示，不出现「查看全文」', (tester) async {
    await pumpHome(tester);

    expect(find.text('查看全文'), findsNothing);
    final preview = tester.widget<Text>(find.text('【流量提醒】测试短信'));
    expect(preview.maxLines, 3);
    expect(preview.overflow, TextOverflow.ellipsis);
    expect(preview.data, '【流量提醒】测试短信');
  });

  testWidgets('长短信：列表预览截断，点按可滚动读完并复制全文', (tester) async {
    const ending = '全文结尾标记-END';
    final body = longBody(ending: ending);
    expect(body.length, greaterThan(400));
    expect(body.split('\n').length, greaterThan(3));
    mockHomeChannel(
      queryResult: {
        'messages': [_row(id: 7, body: body)],
        'error': null,
      },
    );
    await pumpHome(tester);

    final preview = tester.widget<Text>(find.text(body));
    expect(preview.maxLines, 3);
    expect(preview.overflow, TextOverflow.ellipsis);
    expect(find.text('查看全文'), findsOneWidget);
    expect(find.byKey(const Key('sms-full-body')), findsNothing);

    await tester.tap(find.text('查看全文'));
    await tester.pumpAndSettle();

    final full = tester.widget<SelectableText>(
      find.byKey(const Key('sms-full-body')),
    );
    expect(full.data, body);
    expect(full.maxLines, isNull);
    expect(full.data, contains(ending));
    await _scrollBodyEndIntoView(tester);

    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          final args = call.arguments;
          if (args is Map) copied = args['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });

    await tester.scrollUntilVisible(
      find.text('复制正文'),
      400,
      scrollable: find.byWidget(_sheetScroll(tester).widget),
    );
    await tester.tap(find.text('复制正文'));
    await tester.pump();
    expect(copied, body);
  });

  testWidgets('长彩信正文同样可在操作表读完', (tester) async {
    const ending = '彩信结尾标记-MMS';
    final body = longBody(ending: ending);
    mockHomeChannel(
      queryResult: {
        'messages': [_row(id: 8, body: body, isMms: 1)],
        'error': null,
      },
    );
    await pumpHome(tester);

    expect(find.text('彩信'), findsOneWidget);
    expect(find.text('查看全文'), findsOneWidget);

    await tester.tap(find.text('查看全文'));
    await tester.pumpAndSettle();

    final full = tester.widget<SelectableText>(
      find.byKey(const Key('sms-full-body')),
    );
    expect(full.data, body);
    expect(full.maxLines, isNull);
    expect(full.data, contains(ending));
    await _scrollBodyEndIntoView(tester);
  });
}

/// 操作表里的正文 [SelectableText] 自己也会挂一个 [Scrollable]，取滚动范围最大的那个。
ScrollableState _sheetScroll(WidgetTester tester) {
  final states = tester
      .stateList<ScrollableState>(
        find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ),
      )
      .toList();
  expect(states, isNotEmpty);
  states.sort(
    (a, b) => b.position.maxScrollExtent.compareTo(a.position.maxScrollExtent),
  );
  return states.first;
}

/// 把可选中正文的末行滚进操作表视口，确认不是画了却滑不到。
Future<void> _scrollBodyEndIntoView(WidgetTester tester) async {
  final listFinder = find.byType(ListView);
  final position = _sheetScroll(tester).position;
  final textFinder = find.byKey(const Key('sms-full-body'));

  double bottomDy() {
    final box = tester.renderObject<RenderBox>(textFinder);
    return box.localToGlobal(Offset(0, box.size.height)).dy;
  }

  double viewportTop() {
    final box = tester.renderObject<RenderBox>(listFinder);
    return box.localToGlobal(Offset.zero).dy;
  }

  double viewportBottom() {
    final box = tester.renderObject<RenderBox>(listFinder);
    return box.localToGlobal(Offset(0, box.size.height)).dy;
  }

  expect(position.maxScrollExtent, greaterThan(0));
  final overflow = bottomDy() - (viewportBottom() - 8);
  if (overflow > 0) {
    final target = (position.pixels + overflow).clamp(
      0.0,
      position.maxScrollExtent,
    );
    position.jumpTo(target);
    await tester.pump();
  }

  final bottom = bottomDy();
  expect(bottom, greaterThan(viewportTop()));
  expect(bottom, lessThanOrEqualTo(viewportBottom() + 1));
}
