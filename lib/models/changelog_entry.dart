class ChangelogEntry {
  const ChangelogEntry({
    required this.date,
    required this.version,
    required this.kind,
    required this.title,
    required this.items,
  });

  final String date;
  final int version;
  final String kind; // major / new / improve / fix
  final String title;
  final List<String> items;
}

const List<ChangelogEntry> kChangelogEntries = [
  ChangelogEntry(
    date: '2026-12-09',
    version: 104,
    kind: 'major',
    title: '原生 Flutter 客户端起步 + Claude 温润纸感视觉',
    items: [
      '浅色模式采用温润米白纸面（#FAF9F5），深色模式采用暖炭黑（#1A1918），默认赤陶强调色并保留 6 色切换',
      '页头与展示标题启用编辑部衬线字体，序号与版本标签改用等宽数字',
      '首页保留 6 张核心磁贴直达首屏，其余校园功能收进可展开抽屉',
      '论坛未登录展示轻量引导卡，帖子支持 3 行摘要截断与点击展开、16:10 图片卡与双指全屏缩放',
      '更新日志按日期折叠，默认展开最近两条记录组',
    ],
  ),
  ChangelogEntry(
    date: '2026-11-15',
    version: 103,
    kind: 'fix',
    title: '软键盘弹出时底部导航不再被顶上去',
    items: [
      '输入框聚焦、切换与收起时，底部导航位置保持稳定',
      '小幅度地址栏变化不误触发位移补偿',
    ],
  ),
  ChangelogEntry(
    date: '2026-11-15',
    version: 102,
    kind: 'improve',
    title: '设置页整体美化与分组整理',
    items: [
      '精简设置页顶部层级，账号与更多功能分块更清晰',
    ],
  ),
  ChangelogEntry(
    date: '2026-11-13',
    version: 81,
    kind: 'new',
    title: '发布可见范围、帖子点赞与提醒邮件',
    items: [
      '发帖支持「公开 / 仅同学 / 私密」三档可见范围',
      '支持帖子点赞并触发站内系统邮件提醒',
    ],
  ),
];
