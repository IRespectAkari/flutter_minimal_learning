import 'package:material_ui/material_ui.dart';

import 'package:flutter_minimal_learning/app_page.dart';
import 'package:flutter_minimal_learning/option/settings_api.dart';

enum DrawerMode {
  swipe(
    "スワイプで開く",
    "画面端からスワイプして開閉する。Androidではシステム操作と競合する可能性がある。iPhoneでは推奨",
    Icons.swipe_left_alt_outlined,
  ),
  button(
      "ボタンで開く",
      "AppBar等に開閉ボタンを設置する。Android・iOSで安定する。",
      Icons.square
  ),
  both(
      "両方",
      "スワイプとボタンを併用する。Androidでは画面端の操作に制約がある。",
      Icons.square_foot
  );

  final String title;
  final String subtitle;
  final IconData iconData;

  const DrawerMode(this.title, this.subtitle, this.iconData);
}

class OptionPage extends StatefulWidget {
  const OptionPage({
    super.key,
    required this.onResetDatabase,
    required this.onLoadInitialData,
  });

  final Future<void> Function() onResetDatabase;
  final Future<bool> Function() onLoadInitialData;

  @override
  State<OptionPage> createState() => _OptionPageState();
}

class _OptionPageState extends State<OptionPage> {
  DrawerMode? _drawerMode = DrawerMode.button;
  AppPage? _initialPage = AppPage.calendar;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    AppPage loadedPage = await getInitialPage();

    setState(() {
      _initialPage = loadedPage;
      _isLoading = false;
    });
  }

  // SnackBar表示
  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // DBリセット確認
  Future<void> _resetDatabase(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('データベースのリセット'),
        content: const Text(
          'すべてのタスクを削除します。\n'
              'この操作は取り消せません。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'リセット',
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await widget.onResetDatabase();

      if (!context.mounted) return;

      _showMessage(context, 'データベースをリセットしました。');
    } catch (e) {
      if (!context.mounted) return;

      _showMessage(context, 'リセットに失敗しました: $e');
    }
  }

  // サンプルデータ読み込み確認
  Future<void> _loadInitialData(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('サンプルデータの読み込み'),
        content: const Text(
          'サンプルデータを読み込みます。\n'
              '既存のタスクは削除されません。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('読み込む'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final inserted = await widget.onLoadInitialData();

      if (!context.mounted) return;

      _showMessage(
        context,
        inserted
            ? 'サンプルデータを読み込みました。'
            : 'サンプルデータは既に読み込み済みです。',
      );
    } catch (e) {
      if (!context.mounted) return;

      _showMessage(context, '読み込みに失敗しました: $e');
    }
  }

  void _changeDrawerMode(DrawerMode? mode) {
    setState(() {
      _drawerMode = mode;
    });
  }

  void _changeInitialPage(AppPage? page) {
    if (page == null) return;

    setState(() {
      _initialPage = page;
      setInitialPage(page);
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('設定'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),

        children: [

          // データ管理
          Text(
            'データ管理',
            style: Theme.of(context).textTheme.titleMedium,
          ),

          const SizedBox(height: 8),

          Card(
            child: Column(
              children: [

                ListTile(
                  leading: const Icon(Icons.download),
                  title: const Text('サンプルデータを読み込む'),
                  subtitle: const Text('サンプルのタスク・予定を登録'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _loadInitialData(context),
                ),

                const Divider(height: 1),

                ListTile(
                  leading: Icon(
                    Icons.delete_forever,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: const Text('データベースをリセット'),
                  subtitle: const Text('すべてのタスクを削除'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _resetDatabase(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // 外部連携
          Text(
            '外部連携',
            style: Theme.of(context).textTheme.titleMedium,
          ),

          const SizedBox(height: 8),

          Card(
            child: Column(
              children: const [

                ListTile(
                  leading: Icon(Icons.calendar_month),
                  title: Text('Google カレンダー'),
                  subtitle: Text('準備中'),
                  enabled: false,
                ),

                Divider(height: 1),

                ListTile(
                  leading: Icon(Icons.file_open),
                  title: Text('カレンダーファイル（.ics）'),
                  subtitle: Text('準備中'),
                  enabled: false,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // 初期表示ページ設定
          Text(
            '初期表示ページ設定',
            style: Theme.of(context).textTheme.titleMedium,
          ),

          const SizedBox(height: 8),

          Card(
            child: RadioGroup<AppPage>(
              groupValue: _initialPage,
              onChanged: _changeInitialPage,
              child: Column(
                children: AppPage.values
                    .map((page) {
                      return RadioListTile(
                        secondary: Icon(page.icon),
                        activeColor: Colors.blue,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(page.title),
                        value: page,
                      );
                    }).toList(),
                // children: [
                //   // スワイプで開く
                //   RadioListTile(
                //     secondary: Icon(DrawerMode.swipe.iconData),
                //     activeColor: Colors.blue,
                //     controlAffinity: ListTileControlAffinity.leading,
                //     title: Text(DrawerMode.swipe.title),
                //     subtitle: Text(DrawerMode.swipe.subtitle),
                //     value: AppPage.calendar,
                //     enabled: false,
                //   ),
                //
                //   Divider(height: 1),
                //
                //   // ボタンで開く
                //   RadioListTile(
                //     secondary: Icon(DrawerMode.button.iconData),
                //     activeColor: Colors.blue,
                //     controlAffinity: ListTileControlAffinity.leading,
                //     title: Text(DrawerMode.button.title),
                //     subtitle: Text(DrawerMode.button.subtitle),
                //     value: DrawerMode.button,
                //     enabled: false,
                //   ),
                //
                //   Divider(height: 1),
                //
                //   // 両方
                //   RadioListTile(
                //     secondary: Icon(DrawerMode.both.iconData),
                //     activeColor: Colors.blue,
                //     controlAffinity: ListTileControlAffinity.leading,
                //     title: Text(DrawerMode.both.title),
                //     subtitle: Text(DrawerMode.both.subtitle),
                //     value: DrawerMode.both,
                //     enabled: false,
                //   ),
                // ],
              ),
            ),
          ),

          // ドロワー表示設定
          Text(
            'ドロワー表示設定',
            style: Theme.of(context).textTheme.titleMedium,
          ),

          const SizedBox(height: 8),

          Card(
            child: RadioGroup<DrawerMode>(
              groupValue: _drawerMode,
              onChanged: _changeDrawerMode,
              child: Column(
                children: [
                  // スワイプで開く
                  RadioListTile(
                    secondary: Icon(DrawerMode.swipe.iconData),
                    activeColor: Colors.blue,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(DrawerMode.swipe.title),
                    subtitle: Text(DrawerMode.swipe.subtitle),
                    value: DrawerMode.swipe,
                    enabled: false,
                  ),

                  Divider(height: 1),

                  // ボタンで開く
                  RadioListTile(
                    secondary: Icon(DrawerMode.button.iconData),
                    activeColor: Colors.blue,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(DrawerMode.button.title),
                    subtitle: Text(DrawerMode.button.subtitle),
                    value: DrawerMode.button,
                    enabled: false,
                  ),

                  Divider(height: 1),

                  // 両方
                  RadioListTile(
                    secondary: Icon(DrawerMode.both.iconData),
                    activeColor: Colors.blue,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(DrawerMode.both.title),
                    subtitle: Text(DrawerMode.both.subtitle),
                    value: DrawerMode.both,
                    enabled: false,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

