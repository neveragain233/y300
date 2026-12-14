// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get messageChannelDisable => '关闭消息提醒通道';

  @override
  String get messageChannelDisableHint => '隐藏消息和私信入口，停止检查未读消息。';

  @override
  String get messageChannelClosed => '消息提醒通道已关闭';

  @override
  String get messageNotificationsHidden => '当前提醒均来自黑名单用户';

  @override
  String get messageNotificationsHiddenMore => '可加载下一页查看其他提醒。';

  @override
  String get cacheOnlyReadMiss => '缓存中没有这项内容，请恢复连接后重试';

  @override
  String get cacheOnlyWriteBlocked => '当前正在离线或缓存浏览，恢复连接后可提交';

  @override
  String get externalBrowserPreference => '外部链接打开方式';

  @override
  String get externalBrowserInApp => '浏览器自定义标签页';

  @override
  String get externalBrowserStandalone => '外部浏览器';

  @override
  String get restoreActiveReader => '启动时恢复上次打开的阅读器';

  @override
  String get networkOffline => '离线浏览，已隐藏论坛';

  @override
  String get networkMaintenance => '站点暂不可用，正在使用本地缓存';

  @override
  String get networkMaintenanceShort => '站点异常，正在使用本地缓存';

  @override
  String get networkCacheBrowsing => '缓存浏览，已暂停远端请求';

  @override
  String get networkForceCache => '使用本地缓存浏览';

  @override
  String get networkRetry => '重试连接';

  @override
  String get networkLeave => '退出缓存模式';

  @override
  String get comicInteractionLoadFailed => '互动信息加载失败，点击评分或回复重试';

  @override
  String get comicInteractionUnavailable => '当前帖子暂不支持评分和回复';

  @override
  String get comicRatingUnavailable => '当前帖子暂不支持评分';

  @override
  String get comicReplyUnavailable => '当前帖子暂不支持回复';

  @override
  String get comicCommentRefreshFailed => '评论刷新失败，已保留原有评论';

  @override
  String get navigationStartupPage => '启动页面';

  @override
  String get clipboardLinkFoundThread => '发现百合会帖子链接';

  @override
  String get clipboardLinkFoundPost => '发现百合会楼层链接';

  @override
  String get clipboardLinkFoundForum => '发现百合会版块链接';

  @override
  String get clipboardLinkFoundBlog => '发现百合会日志链接';

  @override
  String get clipboardLinkOpen => '打开';

  @override
  String get appLanguageSectionTitle => '简繁转换';

  @override
  String get appLanguageSystem => '保持原状';

  @override
  String get appLanguageSimplifiedChinese => '繁转简';

  @override
  String get appLanguageTraditionalChinese => '简转繁';

  @override
  String appLanguageSaveFailed(String error) {
    return '简繁转换设置保存失败：$error';
  }

  @override
  String get messageAttentionAvailable => '有新消息或提醒';

  @override
  String get messageNew => '发私信';

  @override
  String get messageSend => '发送';

  @override
  String get messageSending => '正在发送…';

  @override
  String get messageSent => '消息已发送';

  @override
  String get messageRecipient => '收件人用户名';

  @override
  String get messageRecipientHint => '输入一位用户的完整用户名';

  @override
  String get messageRecipientInvalid => '请填写一位用户的完整用户名，不支持逗号分隔的多个收件人';

  @override
  String get messageRecipientAdd => '添加收件人';

  @override
  String get messageRecipientChooseFriends => '从好友中选择';

  @override
  String get messageRecipients => '收件人';

  @override
  String get messageChooseRecipients => '请选择收件人';

  @override
  String get messageRecipientSearchHint => '搜索好友或输入完整用户名';

  @override
  String messageRecipientCountCompact(int count) {
    return '$count/20';
  }

  @override
  String get messageComposeEmptyHint => '从上方选择收件人，在下方输入私信';

  @override
  String get messageComposeSelectedHint => '私信会分别发送给所选收件人';

  @override
  String messageRecipientSelectedCount(int count) {
    return '已选 $count/20 人';
  }

  @override
  String get messageRecipientAlreadySelected => '该收件人已添加';

  @override
  String get messageRecipientLimitReached => '最多选择 20 位收件人';

  @override
  String get messageFriendSearch => '搜索好友用户名';

  @override
  String get messageFriendEmpty => '没有可选择的好友';

  @override
  String get messageFriendNoMatches => '没有匹配的好友';

  @override
  String get messageFriendLoadFailed => '暂时无法加载好友，可重试或手动添加用户名';

  @override
  String get messageBatchResultTitle => '发送结果';

  @override
  String get messageBatchOnlyFriends => '当前账号只能向好友群发私信，请从好友中选择收件人';

  @override
  String messageBatchReportedAccepted(int count) {
    return '论坛报告已受理 $count 位收件人';
  }

  @override
  String get messageBatchExcluded => '明确未提交的收件人';

  @override
  String get messageBatchUnproven => '送达未逐一证实的收件人';

  @override
  String get messageBatchSubmittedMessage => '已提交的消息';

  @override
  String get messageBatchResultCaution => '群发回执不能证明每位收件人都已收到。请到对应对话核实';

  @override
  String get messageBatchSendAgain => '再次发送给这组收件人';

  @override
  String get messageBatchRepeatTitle => '确认再次发送？';

  @override
  String get messageBatchRepeatBody => '这组收件人可能已收到消息，再次发送可能造成重复。请先到对应对话核实。';

  @override
  String get messageBatchDone => '完成';

  @override
  String get messageInput => '输入消息';

  @override
  String get messageUnknownOutcome => '暂时无法确认消息是否送达。请先查看对话，确认未送达后再发送，避免重复';

  @override
  String get messageSendAgain => '仍要再次发送？';

  @override
  String get messageLeaveTitle => '离开当前消息？';

  @override
  String get messageLeaveBody => '未发送的输入不会保存。';

  @override
  String get messageLeavePending => '消息正在发送，离开后仍可能送达。未发送的输入不会保存。';

  @override
  String get messageLeave => '离开';

  @override
  String get messageRefresh => '刷新消息';

  @override
  String get messageOlder => '加载更早的消息';

  @override
  String get messageLatest => '查看最新消息';

  @override
  String messageYesterdayTime(String time) {
    return '昨天 $time';
  }

  @override
  String get messageDetails => '消息详情与复制';

  @override
  String get messageTimeUnknown => '发送时间未知';

  @override
  String messageOpenProfile(String name) {
    return '查看$name的资料';
  }

  @override
  String get messageHistoryChanged => '对话历史发生变化，请刷新后继续查看';

  @override
  String get messageGroup => '群组对话';

  @override
  String get messageLoginRequired => '登录后查看消息和提醒';

  @override
  String get messageLinkFailed => '暂时无法打开此链接';

  @override
  String get linkCopied => '链接已复制';

  @override
  String get linkCopyFailed => '链接复制失败，请重试';

  @override
  String get messageOnlyFriends => '对方只接收好友发送的私信';

  @override
  String get messageRecipientUnavailable => '收件人不存在或暂时不可用，请检查收件人信息';

  @override
  String get messageCannotSendToSelf => '不能给自己发送私信';

  @override
  String get messageSendDenied => '当前账号或对方的隐私设置不允许发送这条私信';

  @override
  String get messageSendTooFast => '发送过于频繁，请稍后再试';

  @override
  String get messageDailyLimit => '已达到论坛 24 小时内的消息或会话上限，请稍后再试';

  @override
  String get messageConversationUnavailable => '这段对话已不可用，请刷新消息列表后重试';

  @override
  String get appNavigationMessages => '消息';

  @override
  String get messageMessagesTab => '我的消息';

  @override
  String get messageNotificationsTab => '我的提醒';

  @override
  String get messageLoadMore => '加载更多';

  @override
  String get messageLoadingPrivate => '正在读取私信…';

  @override
  String get messageLoadingNotifications => '正在读取提醒…';

  @override
  String get messageLoadingMore => '正在读取更多…';

  @override
  String get messageIgnore => '屏蔽此类提醒';

  @override
  String get messageIgnoreExplanation => '仅影响今后同类提醒，不删除现有提醒，也不屏蔽私信。';

  @override
  String get messageIgnoreAuthor => '仅这位用户';

  @override
  String get messageIgnoreEveryone => '所有用户';

  @override
  String get messageIgnoreApplied => '已屏蔽今后的此类提醒';

  @override
  String get messageIgnoreUnknown => '暂时无法确认屏蔽设置是否已生效，未自动重试';

  @override
  String get messageIgnoreSaving => '正在保存…';

  @override
  String get messageNoPreview => '打开对话查看消息';

  @override
  String messageRepeatedNotifications(int count) {
    return '另有 $count 条相同提醒未重复展示';
  }

  @override
  String get contentFilterEntry => '内容屏蔽';

  @override
  String get contentFilterTitle => '内容屏蔽';

  @override
  String get contentFilterThreadsSection => '已屏蔽帖子';

  @override
  String contentFilterCount(int count) {
    return '共 $count 条';
  }

  @override
  String get contentFilterThreadsEmpty =>
      '还没有屏蔽任何帖子。在版块、搜索或标签页的帖子菜单中可以选择「屏蔽此帖」。';

  @override
  String get contentFilterLoadFailed => '屏蔽列表读取失败';

  @override
  String get contentFilterUnblock => '解除屏蔽';

  @override
  String contentFilterUnblocked(String subject) {
    return '已恢复「$subject」';
  }

  @override
  String contentFilterBlocked(String subject) {
    return '已屏蔽「$subject」';
  }

  @override
  String contentFilterAlreadyBlocked(String subject) {
    return '「$subject」已在屏蔽列表';
  }

  @override
  String get contentFilterSaveFailed => '屏蔽设置保存失败';

  @override
  String get contentFilterUndo => '撤销';

  @override
  String get contentFilterBlockAction => '屏蔽此帖';

  @override
  String get contentFilterMenuTooltip => '帖子操作';

  @override
  String get contentFilterHiddenOnPage => '本页帖子均已被屏蔽';

  @override
  String get contentFilterHiddenOnPageHint => '服务器还有下一页，可继续加载。';

  @override
  String get contentFilterDirectTitle => '帖子已屏蔽';

  @override
  String get contentFilterDirectMessage => '这个帖子在本机的屏蔽列表中，正文尚未载入。';

  @override
  String get contentFilterViewOnce => '本次查看';

  @override
  String get contentFilterUnblockAndView => '解除屏蔽并查看';

  @override
  String get contentFilterWebBlacklistSection => '网页版黑名单';

  @override
  String get contentFilterWebBlacklistLoginRequired => '登录后可同步网页版黑名单';

  @override
  String get contentFilterWebBlacklistNotSynced => '尚未同步名单';

  @override
  String get contentFilterWebBlacklistEmpty => '名单为空';

  @override
  String contentFilterWebBlacklistLastSync(String time) {
    return '最近同步：$time';
  }

  @override
  String get contentFilterWebBlacklistRefresh => '刷新名单';

  @override
  String get contentFilterWebBlacklistRefreshing => '正在同步…';

  @override
  String get contentFilterWebBlacklistSyncFailed => '名单同步失败，已保留上次成功的名单';

  @override
  String contentFilterWebBlacklistCount(int count) {
    return '$count 人';
  }

  @override
  String get contentFilterWebBlacklistNote =>
      '可在帖子与楼层菜单屏蔽用户，也可直接在此移除；网络不稳时将先在本地生效并在后续联网后同步';

  @override
  String get contentFilterHideBlacklistedThreads => '屏蔽黑名单用户发起的帖子';

  @override
  String get contentFilterHideBlacklistedThreadsDetail =>
      '关闭时与原站一致：帖子照常显示，作者的全部楼层折叠；打开后从版块、搜索和标签列表隐藏，直链先显示整帖拦截。';

  @override
  String get blacklistBlockUser => '屏蔽此用户';

  @override
  String get blacklistBlockAuthor => '屏蔽该作者';

  @override
  String blacklistBlockApplied(String name) {
    return '已屏蔽「$name」';
  }

  @override
  String blacklistBlockAlready(String name) {
    return '「$name」已在黑名单';
  }

  @override
  String get blacklistBlockLogIn => '登录后可屏蔽用户';

  @override
  String get blacklistBlockInvalidTarget => '无法确认该作者身份，未执行屏蔽';

  @override
  String get blacklistBlockSelf => '不能屏蔽自己';

  @override
  String get blacklistBlockUnsupported => '当前论坛客户端不支持屏蔽用户';

  @override
  String get blacklistBlockFailed => '屏蔽失败，请稍后重试';

  @override
  String get blacklistBlockUnknown => '暂时无法确认屏蔽是否生效，未自动重试';

  @override
  String get blacklistReviewList => '查看名单';

  @override
  String get contentFilterWebBlacklistOpen => '打开网页名单';

  @override
  String contentFilterWebBlacklistMemberUid(String uid) {
    return 'UID：$uid';
  }

  @override
  String get recentSearchTitle => '最近搜索';

  @override
  String get recentSearchDelete => '删除记录';

  @override
  String searchScopeSummary(String scope) {
    return '搜索范围：$scope';
  }

  @override
  String get searchScopeAllForums => '全站';

  @override
  String get searchScopeCurrentForum => '本版';

  @override
  String get commonCancel => '取消';

  @override
  String get commonConfirm => '确定';

  @override
  String get commonClose => '关闭';

  @override
  String get commonClear => '清空';

  @override
  String get commonRetry => '重试';

  @override
  String get commonLoading => '正在加载';

  @override
  String get commonApply => '应用';

  @override
  String get commonSave => '保存';

  @override
  String get commonDelete => '删除';

  @override
  String get commonRemove => '移除';

  @override
  String get commonUnknownError => '未知错误';

  @override
  String get networkSecurityVerificationTitle => '安全验证';

  @override
  String get networkSecurityVerificationPreparing => '正在完成站点安全验证…';

  @override
  String get networkSecurityVerificationFailed => '安全验证未完成，请重试';

  @override
  String get forumHomeTitle => '论坛首页';

  @override
  String get forumHomeSearch => '搜索论坛';

  @override
  String get forumHomeRefresh => '刷新论坛首页';

  @override
  String get forumHomeEmpty => '暂无论坛版块';

  @override
  String forumHomeLoadFailed(String error) {
    return '论坛首页加载失败：$error';
  }

  @override
  String forumHomeRefreshFailed(String error) {
    return '刷新论坛首页失败：$error';
  }

  @override
  String get forumHomeFavoriteForums => '我收藏的版块';

  @override
  String get forumHomeUncategorized => '未分类';

  @override
  String get forumDisplayTitle => '帖子列表';

  @override
  String get forumDisplaySearch => '搜索本版';

  @override
  String get forumDisplayCreateThread => '发帖';

  @override
  String get forumDisplayToday => '今日';

  @override
  String get forumDisplayThreads => '主题';

  @override
  String get forumDisplayRank => '排名';

  @override
  String get forumDisplaySubForum => '子版块';

  @override
  String get forumDisplayAnnouncements => '公告';

  @override
  String get forumDisplayPinned => '置顶';

  @override
  String get forumDisplayAnonymous => '匿名';

  @override
  String get forumDisplayPreviousPage => '上一页';

  @override
  String get forumDisplayNextPage => '下一页';

  @override
  String get forumDisplayNoMore => '没有更多';

  @override
  String forumDisplayPage(int page) {
    return '第$page页';
  }

  @override
  String get forumDisplayEmpty => '暂无帖子';

  @override
  String forumDisplayLoadFailed(String error) {
    return '帖子列表加载失败：$error';
  }

  @override
  String get forumDisplayCopiedLink => '已复制帖子链接';

  @override
  String get forumWebViewLoading => '正在加载论坛页面';

  @override
  String forumWebViewLoadFailed(String error) {
    return '论坛页面加载失败：$error';
  }

  @override
  String get forumWebViewRetry => '重试加载';

  @override
  String get forumWebViewOpenExternal => '在外部打开';

  @override
  String get forumWebViewOpenExternalFailed => '打开外部链接失败';

  @override
  String get forumWebViewClose => '关闭论坛页面';

  @override
  String get forumWebViewReplyThread => '回复帖子';

  @override
  String get forumRefreshPage => '刷新页面';

  @override
  String get forumWebViewBackHome => '返回首页';

  @override
  String get forumWebViewFeatureInProgress => '功能开发中';

  @override
  String get forumProcessing => '处理中';

  @override
  String get forumFavoriteForum => '收藏本版';

  @override
  String get forumUnfavoriteForum => '取消收藏';

  @override
  String get forumFavoriteSuccess => '已收藏本版';

  @override
  String get forumUnfavoriteSuccess => '已取消收藏本版';

  @override
  String forumActionFailed(String error) {
    return '操作失败，请稍后重试：$error';
  }

  @override
  String get forumFavoriteForumsTitle => '取消收藏';

  @override
  String forumFavoriteForumsLoadFailed(String error) {
    return '加载收藏版块失败：$error';
  }

  @override
  String get forumNoFavoriteForums => '暂无收藏版块';

  @override
  String get forumWebViewAuthorOnly => '只看楼主';

  @override
  String get forumWebViewAllPosts => '看全部';

  @override
  String get forumWebViewNormalOrder => '正序浏览';

  @override
  String get forumWebViewReverseOrder => '倒序浏览';

  @override
  String get forumWebViewLocationFallback => '楼层定位失败，已打开帖子';

  @override
  String get forumWebViewPostLinkFallback => '帖子链接解析失败，已在网页中打开';

  @override
  String get forumWebViewReplySuccess => '回复成功';

  @override
  String get forumWebViewPostSuccess => '发布成功';

  @override
  String forumWebViewForumSearch(String board) {
    return '$board搜索';
  }

  @override
  String get forumWebViewSearchForum => '论坛搜索';

  @override
  String forumForumByFid(String fid) {
    return 'fid=$fid';
  }

  @override
  String get historyTitle => '记录';

  @override
  String get historySearchHint => '搜索记录';

  @override
  String get historySearchOpen => '搜索记录';

  @override
  String get historySearchClose => '退出搜索';

  @override
  String get historySearchClear => '清除搜索';

  @override
  String get historyClearAll => '清空记录';

  @override
  String get historyDelete => '删除记录';

  @override
  String get historyOpenSourceThread => '打开原帖';

  @override
  String get historyOpenFailed => '打开失败，请稍后重试';

  @override
  String historyOpenFailedDetail(String error) {
    return '打开失败：$error';
  }

  @override
  String get historyDeleteFailed => '删除记录失败';

  @override
  String get historyDeleted => '已删除记录';

  @override
  String get historyUndoDelete => '撤销';

  @override
  String get historyRestoreFailed => '恢复记录失败';

  @override
  String get historyClearAllFailed => '清空记录失败';

  @override
  String get historyClearAllTitle => '清空全部记录';

  @override
  String get historyClearAllBody => '浏览记录将被清空，但不会删除收藏、书架作品或离线内容。';

  @override
  String get historyNoResults => '没有搜索结果';

  @override
  String get historyEmpty => '还没有浏览记录';

  @override
  String get historyLoadFailed => '记录加载失败';

  @override
  String get historyLoadMoreFailed => '加载失败，点击重试';

  @override
  String get historyLoading => '正在读取浏览记录…';

  @override
  String get historyLoadingMore => '正在读取更多记录…';

  @override
  String get historyTypeThread => '帖子';

  @override
  String get historyTypeComic => '漫画';

  @override
  String get historyTypeNovel => '小说';

  @override
  String get historyTypeBlog => '日志';

  @override
  String historyBlogAuthor(String author) {
    return '日志 · $author';
  }

  @override
  String get historySourceThread => '来源原帖';

  @override
  String get historyToday => '今天';

  @override
  String historyDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天前',
      one: '1 天前',
    );
    return '$_temp0';
  }

  @override
  String get historyTargetInvalid => '记录目标无效';

  @override
  String get historyPageClosed => '当前页面已关闭';

  @override
  String get historyThreadExpired => '帖子记录已失效';

  @override
  String historyWorkUnavailable(String type) {
    return '该$type作品已从本地移除';
  }

  @override
  String get historyNativeUnavailable => '当前无法打开原生页面';

  @override
  String get historyLoginRequired => '请先登录后再打开此记录';

  @override
  String get appNavigationForum => '论坛';

  @override
  String get appNavigationFavorites => '收藏';

  @override
  String get appNavigationComic => '漫画';

  @override
  String get appNavigationNovel => '小说';

  @override
  String get appNavigationHistory => '记录';

  @override
  String get appNavigationMore => '更多';

  @override
  String librarySelectionSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选 $count 项',
      zero: '未选择项目',
    );
    return '$_temp0';
  }

  @override
  String get librarySelectionExit => '退出多选';

  @override
  String get librarySelectionSelectAll => '全选当前分类';

  @override
  String get librarySelectionInvert => '反选当前分类';

  @override
  String get librarySelectionActionAssignCategory => '设置分类';

  @override
  String get librarySelectionActionMarkAllRead => '全部已读';

  @override
  String get librarySelectionActionMarkAllUnread => '全部未读';

  @override
  String get librarySelectionActionDownload => '缓存';

  @override
  String get librarySelectionActionUnfavorite => '取消收藏';

  @override
  String get librarySelectionActionGeneric => '执行操作';

  @override
  String librarySelectionActionFailed(String error) {
    return '批量操作失败：$error';
  }

  @override
  String get librarySelectionConfirmUnfavoriteTitle => '确认取消收藏';

  @override
  String get librarySelectionConfirmActionTitle => '确认执行操作';

  @override
  String librarySelectionConfirmUnfavoriteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项',
      zero: '0 项',
    );
    return '将取消已选 $_temp0收藏。若作品已无其它活跃收藏来源，相关本地作品、章节、封面缓存和离线缓存也会被清除。是否继续？';
  }

  @override
  String librarySelectionConfirmActionBody(int count, String action) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项',
      zero: '0 项',
    );
    return '将对已选 $_temp0执行“$action”，是否继续？';
  }

  @override
  String get librarySelectionSelectCategory => '选择分类';

  @override
  String get librarySelectionCreateCategory => '新建分类';

  @override
  String get librarySelectionCategoryNameHint => '请输入分类名称';

  @override
  String get librarySelectionKeepCurrentCategory => '保持不变';

  @override
  String get librarySelectionMixedSourceHint =>
      '所选作品包含漫画和小说，请分别为每个来源选择目标分类；未选择来源的作品保持原分类。';

  @override
  String librarySelectionSourceSection(String source, int count) {
    return '$source作品（$count 项）';
  }

  @override
  String librarySelectionCategoryAssigned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已为 $count 项设置分类',
      zero: '没有项目设置分类',
    );
    return '$_temp0';
  }

  @override
  String librarySelectionCategoryAssignedPartial(
    int succeededCount,
    int failedCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      succeededCount,
      locale: localeName,
      other: '已为 $succeededCount 项设置分类',
      zero: '没有项目设置分类',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failedCount,
      locale: localeName,
      other: '失败 $failedCount 项',
      zero: '没有失败项目',
    );
    return '$_temp0；$_temp1';
  }

  @override
  String librarySelectionCategoryRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 项移出分类',
      zero: '没有项目移出分类',
    );
    return '$_temp0';
  }

  @override
  String librarySelectionCategoryRemovedPartial(
    int succeededCount,
    int failedCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      succeededCount,
      locale: localeName,
      other: '已将 $succeededCount 项移出分类',
      zero: '没有项目移出分类',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failedCount,
      locale: localeName,
      other: '失败 $failedCount 项',
      zero: '没有失败项目',
    );
    return '$_temp0；$_temp1';
  }

  @override
  String librarySelectionReadStateChanged(int count, String state) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项',
      zero: '0 项',
    );
    return '已将 $_temp0标记为$state';
  }

  @override
  String librarySelectionReadStateChangedPartial(
    int succeededCount,
    int failedCount,
    String state,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      succeededCount,
      locale: localeName,
      other: '$succeededCount 项',
      zero: '0 项',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failedCount,
      locale: localeName,
      other: '失败 $failedCount 项',
      zero: '没有失败项目',
    );
    return '已将 $_temp0标记为$state；$_temp1';
  }

  @override
  String get librarySelectionRead => '已读';

  @override
  String get librarySelectionUnread => '未读';

  @override
  String librarySelectionDownloadQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个章节',
      zero: '0 个章节',
    );
    return '已将 $_temp0加入缓存队列';
  }

  @override
  String librarySelectionDownloadQueuedPartial(int count, int failedCount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个章节',
      zero: '0 个章节',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failedCount,
      locale: localeName,
      other: '失败 $failedCount 项',
      zero: '没有失败项目',
    );
    return '已将 $_temp0加入缓存队列；$_temp1';
  }

  @override
  String get librarySelectionDownloadAlreadyQueued => '所选章节已在缓存队列中';

  @override
  String get librarySelectionNothingToDownload => '没有需要缓存的章节';

  @override
  String librarySelectionUnfavorite(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项',
      zero: '0 项',
    );
    return '已取消 $_temp0收藏';
  }

  @override
  String librarySelectionUnfavoritePartial(
    int succeededCount,
    int failedCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      succeededCount,
      locale: localeName,
      other: '$succeededCount 项',
      zero: '0 项',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failedCount,
      locale: localeName,
      other: '失败 $failedCount 项',
      zero: '没有失败项目',
    );
    return '已取消 $_temp0收藏；$_temp1';
  }

  @override
  String librarySelectionUnsupported(String action) {
    return '当前不支持批量$action';
  }

  @override
  String get librarySelectionMissingTargetCategory => '请选择目标分类';

  @override
  String get librarySelectionNoValidItems => '没有可处理的项目';

  @override
  String librarySelectionNoChange(String action) {
    return '没有可执行的$action';
  }

  @override
  String libraryShelfTitle(String module) {
    String _temp0 = intl.Intl.selectLogic(module, {
      'comic': '漫画',
      'novel': '小说',
      'favorite': '收藏',
      'other': '书架',
    });
    return '$_temp0';
  }

  @override
  String libraryShelfLoadFailed(String error) {
    return '加载书架失败：$error';
  }

  @override
  String get libraryShelfEmpty => '书架为空';

  @override
  String get libraryShelfLoading => '正在读取书架…';

  @override
  String get libraryShelfSearch => '搜索书架';

  @override
  String get libraryShelfSearchHint => '搜索作品';

  @override
  String get libraryShelfFilterAndSort => '筛选与排序';

  @override
  String get libraryShelfCreateCategory => '新建分类';

  @override
  String get libraryShelfRenameCategory => '重命名当前分类';

  @override
  String get libraryShelfRenameCategoryTitle => '重命名分类';

  @override
  String get libraryShelfDeleteCategory => '删除当前分类';

  @override
  String get libraryShelfDeleteCategoryTitle => '删除分类';

  @override
  String get libraryShelfDeleteCategoryBody =>
      '删除后，该分类中的作品会回到漫画／小说视图，不再属于该分类。是否继续？';

  @override
  String get libraryShelfAllWorks => '全部';

  @override
  String get libraryShelfComicBadge => '漫';

  @override
  String get libraryShelfNovelBadge => '文';

  @override
  String libraryShelfUnreadBadgeSemantics(int count) {
    return '未读 $count 章';
  }

  @override
  String get libraryShelfCategoryOperationFailed => '分类操作失败';

  @override
  String get libraryShelfCreateCategoryNeedsSource => '请先切换到漫画或小说分类，再新建分类';

  @override
  String get libraryShelfRemoveFromCategory => '移出分类';

  @override
  String get libraryShelfSystemCategoryCannotRename => '系统分类不支持重命名';

  @override
  String get libraryShelfSystemCategoryCannotDelete => '系统分类不支持删除';

  @override
  String get libraryShelfCategoryNameHint => '请输入分类名称';

  @override
  String libraryShelfCategoryMatchCount(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      zero: '0',
    );
    return '$name $_temp0';
  }

  @override
  String get libraryShelfUpdate => '更新书架';

  @override
  String get libraryShelfRandomOpen => '随机打开作品';

  @override
  String get libraryShelfContinueReading => '继续上次阅读';

  @override
  String get libraryShelfNoRecentReading => '暂无最近阅读记录';

  @override
  String get libraryShelfNoRandomWork => '当前分类没有可打开的作品';

  @override
  String get libraryShelfFilter => '筛选';

  @override
  String get libraryShelfSort => '排序';

  @override
  String get libraryShelfDisplayMode => '显示';

  @override
  String get libraryShelfGrid => '网格';

  @override
  String get libraryShelfList => '列表';

  @override
  String get libraryShelfColumnsPerRow => '每行个数';

  @override
  String get libraryShelfFilterDownloaded => '已缓存';

  @override
  String get libraryShelfFilterUnread => '未读';

  @override
  String get libraryShelfFilterRead => '阅读过';

  @override
  String get libraryShelfFilterBookmarked => '有书签';

  @override
  String get libraryShelfSortName => '名称';

  @override
  String get libraryShelfSortChapterCount => '章节数';

  @override
  String get libraryShelfSortLastReadAt => '最近阅读';

  @override
  String get libraryShelfSortLastCheckedAt => '最近检查';

  @override
  String get libraryShelfSortUnreadCount => '未读章节数';

  @override
  String get libraryShelfSortWorkUpdatedAt => '作品更新时间';

  @override
  String get libraryShelfSortFetchedAt => '获取时间';

  @override
  String get libraryShelfSortFavoriteAddedAt => '收藏日期';

  @override
  String get libraryShelfMergeDuplicates => '合并重复';

  @override
  String libraryShelfMergeDuplicatesSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个重复作品',
      zero: '0 个重复作品',
    );
    return '已合并 $_temp0';
  }

  @override
  String get libraryShelfMergeDuplicatesNoChange => '没有可合并的重复作品';

  @override
  String get libraryShelfActionUnsupported => '当前书架不支持此操作';

  @override
  String get libraryTaskCoverWarmup => '正在准备封面';

  @override
  String get libraryTaskFavoriteSyncFetching => '正在获取收藏列表';

  @override
  String get libraryTaskFavoriteSyncSaving => '正在保存收藏数据';

  @override
  String get libraryTaskFavoriteSyncLoadingDetails => '正在读取收藏详情';

  @override
  String libraryTaskFavoriteSyncLoadingDetailsSubject(String subject) {
    return '正在读取《$subject》';
  }

  @override
  String get libraryTaskFavoriteSyncFinishing => '正在完成收藏同步';

  @override
  String get libraryTaskFavoriteParseQueued => '收藏解析正在排队';

  @override
  String get libraryTaskFavoriteParseRetry => '部分帖子解析失败，可长按帖子选择“解析”重试';

  @override
  String get libraryTaskFavoriteDirectoryRetry => '收藏列表仍需核对，可下拉同步重试';

  @override
  String libraryTaskFavoriteQueueSummary(
    int foreground,
    int automatic,
    int failed,
  ) {
    return '前台等待 $foreground · 自动剩余 $automatic · 失败 $failed';
  }

  @override
  String get libraryTaskComicSearchWaiting => '漫画搜索正在等待';

  @override
  String libraryTaskComicSearchWaitingSubject(String subject) {
    return '《$subject》正在等待搜索';
  }

  @override
  String libraryTaskComicSearchWaitingDuration(
    String subject,
    String duration,
  ) {
    return '《$subject》正在等待搜索，预计 $duration';
  }

  @override
  String libraryTaskDurationSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 秒',
      one: '1 秒',
    );
    return '$_temp0';
  }

  @override
  String libraryTaskDurationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分钟',
      one: '1 分钟',
    );
    return '$_temp0';
  }

  @override
  String get libraryTaskFavoriteSyncNotificationTitle => '收藏同步';

  @override
  String get libraryTaskComicSearchNotificationTitle => '漫画搜索';

  @override
  String get libraryTaskNotificationTitle => '书架任务';

  @override
  String get libraryDetailDownload => '缓存';

  @override
  String get libraryDetailFilterAndSort => '筛选与排序';

  @override
  String get libraryDetailRefresh => '刷新';

  @override
  String get libraryDetailChangeCategory => '修改分类';

  @override
  String get libraryDetailEditMetadata => '编辑作品信息';

  @override
  String get libraryDetailConfigureCatalog => '配置目录';

  @override
  String get libraryDetailSourceTags => '查看原帖标签';

  @override
  String get libraryDetailSourceTagsEmpty => '原帖没有可用的主题标签';

  @override
  String get libraryDetailSourceTagsLoadFailed => '原帖标签读取失败';

  @override
  String get libraryDetailUseTagAsCatalog => '设为目录';

  @override
  String get libraryDetailUseTagAsCatalogTitle => '设为作品目录';

  @override
  String libraryDetailUseTagAsCatalogMessage(String tag) {
    return '将「$tag」设为目录并刷新章节？该标签可能包含讨论、番外或其他作品。';
  }

  @override
  String get libraryDetailUseTagAsCatalogFailed => '设置目录失败';

  @override
  String get libraryDetailManageChapters => '管理章节';

  @override
  String get libraryDetailSetCustomCover => '从相册选择封面';

  @override
  String get libraryDetailSetCoverFromPost => '从帖子图片选择';

  @override
  String get libraryDetailCoverCandidatesTitle => '从帖子图片选择封面';

  @override
  String get libraryDetailCoverCandidatesEmpty => '这个帖子里没有可用作封面的图片';

  @override
  String get libraryDetailCoverCandidatesLoadFailed => '帖子图片读取失败';

  @override
  String libraryDetailCoverCandidateSemantics(int index) {
    return '第 $index 张图片，用作封面';
  }

  @override
  String libraryDetailCoverCandidateImportFailed(String error) {
    return '读取封面图片失败：$error';
  }

  @override
  String get libraryDetailRemoveCustomCover => '取消封面';

  @override
  String get libraryDetailEditIntro => '编辑简介';

  @override
  String get libraryDetailIntroHint => '请输入简介';

  @override
  String get libraryDetailNoIntro => '暂无简介';

  @override
  String get libraryDetailOpeningTitle => '作品详情';

  @override
  String get libraryDetailOpeningStatus => '正在读取作品详情…';

  @override
  String get libraryDetailContinue => '继续';

  @override
  String get libraryDetailIntro => '简介';

  @override
  String libraryDetailLoadFailed(String error) {
    return '加载详情失败：$error';
  }

  @override
  String get libraryDetailInShelf => '在书架中';

  @override
  String get libraryDetailAddToShelf => '添加到书架';

  @override
  String get libraryDetailUpdate => '更新';

  @override
  String get libraryDetailSourceThread => '原帖';

  @override
  String get libraryDetailNoNovelCover => '小说无封面';

  @override
  String get libraryDetailAuthor => '作者';

  @override
  String get libraryDetailTranslator => '译者';

  @override
  String get libraryDetailTranslationGroup => '汉化组';

  @override
  String get libraryDetailOriginalWork => '原作';

  @override
  String get libraryDetailOriginalWorkHint => '同人作品可填写原作名称，留空不显示';

  @override
  String get libraryDetailMetadataSourceTranslator => '发帖人（默认译者）';

  @override
  String libraryDetailTranslatorHelperWithDefault(String value) {
    return '默认译者（发帖人）：$value；清空可不显示译者';
  }

  @override
  String get libraryDetailRestoreDefault => '恢复默认';

  @override
  String get libraryDetailWorkInfoSection => '基本信息';

  @override
  String get libraryDetailIntroSection => '作品简介';

  @override
  String get libraryDetailChaptersSection => '章节';

  @override
  String libraryDetailChapterCountSummary(int count) {
    return '共 $count 章';
  }

  @override
  String get libraryDetailPublisher => '发布者';

  @override
  String libraryDetailMetadataSemantics(String label, String value) {
    return '$label：$value';
  }

  @override
  String get libraryDetailDownloadUnread => '缓存未读章节';

  @override
  String get libraryDetailDownloadAll => '缓存全部章节';

  @override
  String libraryDetailDeleteDownloadFailed(String error) {
    return '删除缓存失败：$error';
  }

  @override
  String libraryDetailDownloadFailed(String error) {
    return '缓存失败：$error';
  }

  @override
  String get libraryDetailReadStateUpdateFailed => '阅读状态更新失败';

  @override
  String get libraryDetailAllChapters => '全部章节';

  @override
  String get libraryDetailDownloaded => '已缓存';

  @override
  String get libraryDetailUnread => '未读';

  @override
  String get libraryDetailBookmarked => '已加书签';

  @override
  String libraryDetailExcludeFilter(String label) {
    return '排除$label';
  }

  @override
  String get libraryDetailFilter => '筛选';

  @override
  String get libraryDetailSort => '排序';

  @override
  String get libraryDetailSortBySource => '按来源';

  @override
  String get libraryDetailAddBookmark => '添加书签';

  @override
  String get libraryDetailRemoveBookmark => '移除书签';

  @override
  String get libraryDetailResetWorkReading => '重置本作品阅读';

  @override
  String get libraryDetailDeleteChapterDownload => '删除该章节缓存';

  @override
  String get libraryDetailResetReadingTitle => '重置本作品阅读？';

  @override
  String get libraryDetailResetReadingBody =>
      '全部章节将变为未读，所有阅读进度和上次阅读位置都会被清除。书签和离线缓存不会受影响。';

  @override
  String get libraryDetailResetReadingConfirm => '重置';

  @override
  String get libraryDetailResetReadingFailed => '重置作品阅读失败';

  @override
  String libraryDetailRefreshFailed(String error) {
    return '更新失败：$error';
  }

  @override
  String get libraryDetailRefreshUpdated => '已更新';

  @override
  String libraryDetailRefreshChaptersChanged(
    int insertedCount,
    int updatedCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      insertedCount,
      locale: localeName,
      other: '已新增 $insertedCount 章',
      zero: '未新增章节',
    );
    String _temp1 = intl.Intl.pluralLogic(
      updatedCount,
      locale: localeName,
      other: '更新 $updatedCount 章',
      zero: '未更新章节',
    );
    return '$_temp0，$_temp1';
  }

  @override
  String get libraryDetailRefreshAlreadyCurrent => '已是最新章节';

  @override
  String get libraryDetailRefreshNoUpdates => '未发现新的章节';

  @override
  String libraryDetailRefreshQueued(String duration) {
    return '已加入更新队列，预计 $duration';
  }

  @override
  String libraryDetailRefreshQueuedAtPosition(int position, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      position,
      locale: localeName,
      other: '有 $position 个任务',
      zero: '没有等待任务',
    );
    return '已加入更新队列，前方 $_temp0，预计 $duration';
  }

  @override
  String get libraryDetailRefreshUnavailable => '暂无可更新内容';

  @override
  String libraryDetailCatalogLoadFailed(String error) {
    return '读取目录配置失败：$error';
  }

  @override
  String get libraryDetailMetadataTitle => '标题';

  @override
  String get libraryDetailMetadataSearchTitle => '更新搜索关键词';

  @override
  String get libraryDetailMetadataSearchHelp => '留空时优先使用自定义标题，否则使用当前作品标题';

  @override
  String get libraryDetailMetadataSourceTitle => '来源标题';

  @override
  String get libraryDetailMetadataSourceAuthor => '来源作者';

  @override
  String get libraryDetailMetadataSourceTranslationGroup => '来源汉化组';

  @override
  String libraryDetailSourceValue(String label, String value) {
    return '$label：$value';
  }

  @override
  String libraryDetailSourceEmpty(String label) {
    return '$label：无';
  }

  @override
  String get libraryDetailCatalogUrl => '目录 URL';

  @override
  String libraryDetailCatalogSource(String url) {
    return '来源目录：$url';
  }

  @override
  String get libraryDetailCatalogSourceEmpty => '来源目录：无';

  @override
  String libraryDetailCatalogSaveFailed(String error) {
    return '保存失败：$error';
  }

  @override
  String get libraryDetailCatalogInvalidUrl => '请输入有效的目录 URL';

  @override
  String get libraryDetailCatalogIncompleteUrl => '目录 URL 不完整';

  @override
  String get libraryDetailCatalogUnsupportedScheme => '目录 URL 仅支持 HTTP 或 HTTPS';

  @override
  String libraryDetailCatalogUnexpectedHost(String host) {
    return '目录 URL 必须来自 $host';
  }

  @override
  String get libraryDetailCatalogNotTagCatalog => '请输入标签目录页面的 URL';

  @override
  String libraryDetailCoverUpdateFailed(String error) {
    return '封面更新失败：$error';
  }

  @override
  String get libraryDetailCoverUpdated => '封面已更新';

  @override
  String libraryDetailCoverRemoveFailed(String error) {
    return '取消封面失败：$error';
  }

  @override
  String get libraryDetailCoverRemoved => '已取消封面';

  @override
  String libraryChapterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '共 $count 章',
      zero: '共 0 章',
    );
    return '$_temp0';
  }

  @override
  String libraryChapterFallbackTitle(String tid) {
    return '章节 $tid';
  }

  @override
  String get libraryChapterBookmarkSemantics => '已添加书签';

  @override
  String get libraryChapterDownloading => '正在缓存';

  @override
  String get libraryChapterDownloadedDelete => '已缓存，点击删除缓存';

  @override
  String get libraryChapterDownload => '缓存该章节';

  @override
  String get libraryChapterClearReadState => '清除阅读状态';

  @override
  String get libraryChapterMarkRead => '标记已读';

  @override
  String get libraryChapterMarkReadThrough => '标记已读到此';

  @override
  String get libraryChapterMarkReadThroughScope => '本章及阅读顺序中更早的章节';

  @override
  String get libraryChapterMarkReadThroughDone => '已将本章及之前的章节标为已读';

  @override
  String get libraryChapterMarkReadThroughUndo => '撤销';

  @override
  String libraryChapterCurrentPage(int page) {
    return '第 $page 页';
  }

  @override
  String get libraryChapterLastRead => '上次阅读';

  @override
  String libraryChapterProgressPercent(int percent) {
    return '$percent%';
  }

  @override
  String libraryChapterLastReadPercent(int percent) {
    return '上次阅读 $percent%';
  }

  @override
  String get libraryDetailStartFromBeginning => '从头阅读';

  @override
  String libraryChapterProgressSemantics(String subtitle, String progress) {
    return '$subtitle，$progress';
  }

  @override
  String get libraryChapterFilterAny => '不限';

  @override
  String libraryChapterFilterOnly(String label) {
    return '只看$label';
  }

  @override
  String libraryChapterFilterExclude(String label) {
    return '排除$label';
  }

  @override
  String get libraryChapterManagementLoading => '正在读取章节';

  @override
  String libraryChapterManagementSummary(
    int total,
    int parsed,
    int manual,
    int hidden,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '共 $total 章',
      zero: '共 0 章',
    );
    String _temp1 = intl.Intl.pluralLogic(
      parsed,
      locale: localeName,
      other: '解析 $parsed 章',
      zero: '解析 0 章',
    );
    String _temp2 = intl.Intl.pluralLogic(
      manual,
      locale: localeName,
      other: '手动 $manual 章',
      zero: '手动 0 章',
    );
    String _temp3 = intl.Intl.pluralLogic(
      hidden,
      locale: localeName,
      other: '隐藏 $hidden 章',
      zero: '隐藏 0 章',
    );
    return '$_temp0 · $_temp1 · $_temp2 · $_temp3';
  }

  @override
  String get libraryChapterFilterLabel => '筛选章节';

  @override
  String get libraryChapterFilterHint => '按标题或 TID 搜索';

  @override
  String get libraryChapterClearFilter => '清除筛选';

  @override
  String get libraryChapterAdd => '添加章节';

  @override
  String get libraryChapterAddHint => '粘贴帖子链接或直接输入 TID';

  @override
  String get libraryChapterAddHelp =>
      '支持 forum.php、thread-xxx.html、api/mobile 等链接形式';

  @override
  String get libraryChapterManagementEmpty => '暂无章节，可在上方粘贴帖子链接手动添加';

  @override
  String get libraryChapterManagementNoMatches => '没有匹配的章节';

  @override
  String get libraryChapterShow => '显示该章节';

  @override
  String get libraryChapterHide => '隐藏该章节';

  @override
  String get libraryChapterHidden => '已隐藏';

  @override
  String get libraryChapterKeepOneVisible => '至少保留一个可见章节';

  @override
  String get libraryChapterRename => '重命名该章节';

  @override
  String get libraryChapterRemove => '移除该章节';

  @override
  String get libraryChapterAdded => '已添加章节';

  @override
  String get libraryChapterDuplicate => '该章节已存在';

  @override
  String libraryChapterAddFailed(String error) {
    return '添加失败：$error';
  }

  @override
  String get libraryChapterInputEmpty => '请输入帖子链接或 TID';

  @override
  String get libraryChapterInputInvalidUrl => '请输入有效的帖子链接或 TID';

  @override
  String get libraryChapterInputUnsupportedScheme => '帖子链接仅支持 HTTP 或 HTTPS';

  @override
  String libraryChapterInputUnexpectedHost(String host) {
    return '帖子链接必须来自 $host';
  }

  @override
  String get libraryChapterInputUnsupportedThreadUrl => '不支持此帖子链接形式';

  @override
  String get libraryChapterInputMissingTid => '帖子链接中缺少有效的 TID';

  @override
  String libraryChapterVisibilityUpdateFailed(String error) {
    return '更新显示状态失败：$error';
  }

  @override
  String get libraryChapterRestoredSourceTitle => '已恢复来源章节名';

  @override
  String get libraryChapterRenamed => '已重命名章节';

  @override
  String libraryChapterRenameFailed(String error) {
    return '重命名失败：$error';
  }

  @override
  String get libraryChapterRemoveTitle => '移除该章节？';

  @override
  String libraryChapterRemoveBody(String title) {
    return '将删除手动添加的“$title”及其阅读记录与缓存任务，此操作不可撤销。';
  }

  @override
  String get libraryChapterParsedCannotRemove => '解析章节不可移除，可改为隐藏';

  @override
  String get libraryChapterRemoved => '已移除章节';

  @override
  String libraryChapterRemovedWithWarnings(String warnings) {
    return '章节已移除，但$warnings';
  }

  @override
  String get libraryChapterDownloadTaskCleanupFailed => '缓存任务清理失败';

  @override
  String get libraryChapterDownloadFileCleanupFailed => '章节缓存文件清理失败';

  @override
  String libraryChapterRemoveFailed(String error) {
    return '移除失败：$error';
  }

  @override
  String get libraryChapterRenameTitle => '重命名章节';

  @override
  String get libraryChapterName => '章节名';

  @override
  String get libraryChapterRestoreDefaultTitleHelp => '留空恢复默认章节名';

  @override
  String libraryChapterRestoreSourceTitleHelp(String title) {
    return '留空恢复来源章节名：$title';
  }

  @override
  String get libraryChapterManual => '手动';

  @override
  String get libraryChapterParsed => '解析';

  @override
  String libraryChapterLoadFailed(String error) {
    return '读取章节失败：$error';
  }

  @override
  String get libraryCoverFocalTitle => '调整封面焦点';

  @override
  String get libraryCoverFocalHelp => '拖动选框选择封面取景区域，原图不会被裁剪';

  @override
  String get libraryCoverImageLoadFailed => '图片加载失败';

  @override
  String get libraryCoverRetry => '重试';

  @override
  String get libraryCoverLoadFailed => '封面加载失败，点按重试';

  @override
  String get libraryCoverCenter => '居中';

  @override
  String get libraryErrorRedactedLink => '[链接已隐藏]';

  @override
  String get libraryErrorRedactedSecret => '[敏感信息已隐藏]';

  @override
  String get readerBack => '返回';

  @override
  String get readerPrevious => '上一章';

  @override
  String get readerNext => '下一章';

  @override
  String readerSelectedSemantics(String label) {
    return '$label，已选择';
  }

  @override
  String readerProgressSemantics(String current, String total) {
    return '阅读进度：$current / $total';
  }

  @override
  String get readerModeVertical => '垂直';

  @override
  String get readerModeLtr => '左到右';

  @override
  String get readerModeRtl => '右到左';

  @override
  String get readerModeVerticalContinuous => '垂直连续';

  @override
  String get readerModeSingleLtr => '单页 左到右';

  @override
  String get readerModeSingleRtl => '单页 右到左';

  @override
  String get readerDisplaySettings => '显示设置';

  @override
  String get readerReadingMode => '阅读模式';

  @override
  String get readerPageFit => '页面适配';

  @override
  String get readerPageFitWidth => '宽度';

  @override
  String get readerPageFitHeight => '高度';

  @override
  String get readerPageFitContain => '屏幕';

  @override
  String get readerBackground => '背景色';

  @override
  String get readerBackgroundTheme => '主题';

  @override
  String get readerBackgroundBlack => '黑';

  @override
  String get readerBackgroundWhite => '白';

  @override
  String get readerBackgroundGray => '灰';

  @override
  String get readerBackgroundNightView => '夜览';

  @override
  String get readerPageSpacing => '页间距';

  @override
  String get readerPageIndicator => '页码浮层';

  @override
  String get readerPagedBackgroundBlackNote => '翻页模式固定黑色背景；背景选择在滚动模式生效。';

  @override
  String readerThumbnailPageSemantics(int current, int total) {
    return '第 $current 页，共 $total 页';
  }

  @override
  String get readerNoImages => '没有可阅读图片';

  @override
  String get readerImageLoadFailed => '图片加载失败';

  @override
  String get readerTailContent => '末尾内容';

  @override
  String get readerContinue => '继续';

  @override
  String get readerDownloadUnsupported => '当前图片不支持下载';

  @override
  String get readerExportSaving => '正在保存当前图片';

  @override
  String readerExportSaved(String destination) {
    return '已保存到$destination';
  }

  @override
  String get readerExportDefaultDestination => '系统照片';

  @override
  String get readerExportCacheUnavailable => '图片暂不可用，请重试';

  @override
  String get readerExportPermissionDenied => '没有照片库写入权限，请在系统设置中允许';

  @override
  String get readerExportPermissionRestricted => '照片库权限受系统限制';

  @override
  String get readerExportUnsupportedPlatform => '当前平台不支持保存图片';

  @override
  String get readerExportUnsupportedFormat => '当前图片格式不支持保存';

  @override
  String get readerExportFailed => '保存图片失败，请重试';

  @override
  String comicUntitledWork(String workId) {
    return '未命名漫画（$workId）';
  }

  @override
  String comicChapterFallbackTitle(String sourceTid) {
    return '章节 $sourceTid';
  }

  @override
  String get comicAddToShelf => '加入书架';

  @override
  String get comicAlreadyInShelf => '已在书架';

  @override
  String get comicNoImages => '当前章节没有可阅读图片';

  @override
  String comicReaderLoadFailed(String error) {
    return '加载阅读器失败：$error';
  }

  @override
  String get comicReaderNetworkFailure => '网络异常，请检查后重试';

  @override
  String get comicReaderAuthFailure => '登录态已失效，请重新登录后重试';

  @override
  String get comicReaderServerFailure => '服务暂时不可用，请稍后重试';

  @override
  String get comicReaderParseFailure => '页面结构异常，无法解析章节内容';

  @override
  String get comicReaderUnknownFailure => '加载章节失败';

  @override
  String get comicReaderEpisodeUnavailable => '章节不存在或已被移除';

  @override
  String get comicBookmarkAdd => '添加书签';

  @override
  String get comicBookmarkRemove => '取消书签';

  @override
  String get comicBookmarkAdded => '已添加书签';

  @override
  String get comicBookmarkRemoved => '已移除书签';

  @override
  String get comicOpenSourceThread => '打开原帖';

  @override
  String get comicSourceThreadUnavailable => '暂时无法定位原帖';

  @override
  String get comicMoreActions => '更多操作';

  @override
  String get comicReaderRefreshEpisode => '刷新章节';

  @override
  String get comicReaderEpisodeRefreshed => '章节已刷新';

  @override
  String get comicReaderRefreshFailed => '刷新章节失败，已保留当前内容';

  @override
  String get comicReaderRefreshNoImages => '未解析到图片，已保留当前章节';

  @override
  String get comicMore => '更多';

  @override
  String get comicChapterList => '章节列表';

  @override
  String get comicChapterAction => '章节';

  @override
  String get comicCurrentChapter => '当前';

  @override
  String get comicDisplay => '显示';

  @override
  String get comicDownloadCurrentImage => '下载当前图片';

  @override
  String get comicPreviousEpisode => '上一话';

  @override
  String get comicNextEpisode => '下一话';

  @override
  String get comicFirstEpisode => '已是第一话';

  @override
  String get comicLastEpisode => '已是最后一话';

  @override
  String get comicMarkEpisodeRead => '标记本章已读';

  @override
  String get comicMarkEpisodeUnread => '标记本章未读';

  @override
  String get comicEpisodeMarkedRead => '已标记本章已读';

  @override
  String get comicEpisodeMarkedUnread => '已标记本章未读';

  @override
  String get comicSetCurrentPageCover => '将当前页设为封面';

  @override
  String get comicCoverImageUnavailable => '当前页图片暂不可用，无法设为封面';

  @override
  String get comicCoverUpdateFailed => '封面更新失败';

  @override
  String get comicCoverUpdated => '封面已更新';

  @override
  String get comicEpisodeSwitchFailed => '章节切换失败，已保留当前章节';

  @override
  String get comicSetCoverFocus => '调整封面焦点';

  @override
  String comicNextChapterTitle(String title) {
    return '下一章：$title';
  }

  @override
  String get comicSwitchingEpisode => '正在切换章节';

  @override
  String get comicOpenNextEpisode => '点击进入下一章';

  @override
  String get comicOpeningEpisode => '正在打开章节';

  @override
  String get comicRefreshNoNewLinks => '未提取到新的章节链接';

  @override
  String comicRefreshCompleted(int insertedCount, int updatedCount) {
    String _temp0 = intl.Intl.pluralLogic(
      insertedCount,
      locale: localeName,
      other: '$insertedCount',
      zero: '0',
    );
    String _temp1 = intl.Intl.pluralLogic(
      updatedCount,
      locale: localeName,
      other: '$updatedCount',
      zero: '0',
    );
    return '章节刷新完成：新增 $_temp0，更新 $_temp1';
  }

  @override
  String comicRefreshFailed(String error) {
    return '刷新章节失败：$error';
  }

  @override
  String get comicComment => '评论';

  @override
  String get comicCommentLoading => '评论加载中';

  @override
  String get comicCommentEmpty => '暂无评论';

  @override
  String get comicCommentUnavailable => '评论暂不可用';

  @override
  String get comicCommentOpen => '查看评论';

  @override
  String get comicCommentUnavailableFeedback => '无法查看评论';

  @override
  String get comicCommentContinue => '继续滑动进入下一章';

  @override
  String get comicChapterCommentDockSetting => '显示章尾评论悬浮按钮';

  @override
  String get comicChapterCommentDockSemantics => '查看本章评论';

  @override
  String comicCommentContinueTo(String title) {
    return '继续滑动进入：$title';
  }

  @override
  String get comicDownloadQueue => '缓存队列';

  @override
  String get comicDownloadQueueEmpty => '暂无缓存任务';

  @override
  String get comicDownloadActive => '正在缓存';

  @override
  String get comicDownloadPending => '等待缓存';

  @override
  String get comicDownloadFailedSection => '缓存失败';

  @override
  String get comicDownloadCanceling => '正在取消';

  @override
  String get comicDownloadCancel => '取消缓存';

  @override
  String get comicDownloadRemove => '移除任务';

  @override
  String get comicDownloadRetry => '重试';

  @override
  String comicDownloadQueuePosition(String episodeTitle, int position) {
    return '$episodeTitle · 第 $position 位';
  }

  @override
  String comicDownloadFailureDetail(String episodeTitle, String error) {
    return '$episodeTitle · $error';
  }

  @override
  String get comicDownloadResolvingImages => '正在解析图片';

  @override
  String comicDownloadProgress(int completed, int total) {
    return '$completed/$total';
  }

  @override
  String comicDownloadCancelFailed(String error) {
    return '取消缓存失败：$error';
  }

  @override
  String comicDownloadRemoveFailed(String error) {
    return '移除任务失败：$error';
  }

  @override
  String comicDownloadRetryFailed(String error) {
    return '重试失败：$error';
  }

  @override
  String get comicDownloadWorkUnavailable => '漫画作品不存在或已被移除';

  @override
  String get comicDownloadEpisodeUnavailable => '漫画章节不存在或已被移除';

  @override
  String get comicDownloadNoImages => '章节没有可缓存图片';

  @override
  String get comicDownloadImageFailed => '部分图片缓存失败';

  @override
  String get comicDownloadStorageFailed => '缓存文件保存失败';

  @override
  String get comicDownloadUnknownFailure => '缓存失败，请重试';

  @override
  String novelUntitledWork(String novelId) {
    return '未命名小说（$novelId）';
  }

  @override
  String novelChapterFallbackTitle(String sourceTid) {
    return '章节 $sourceTid';
  }

  @override
  String get novelOriginalBadge => '原创';

  @override
  String get novelOpenInReader => '阅读器';

  @override
  String get novelOpenSourcePost => '原帖';

  @override
  String novelSaveOpenModeFailed(String error) {
    return '保存章节打开方式失败：$error';
  }

  @override
  String get novelSourceRouteDialogTitle => '无法定位原帖楼层';

  @override
  String get novelOpenThreadHome => '打开帖子首页';

  @override
  String get novelSourceRouteInvalidTid => '章节缺少有效的来源 TID';

  @override
  String get novelSourceRouteInvalidPid => '章节缺少有效的来源 PID';

  @override
  String novelSourceRouteLocatorFailed(String error) {
    return '原帖楼层定位失败：$error';
  }

  @override
  String get novelSourceRouteEmptyResult => '原帖楼层定位结果为空';

  @override
  String get novelSourceRouteMismatchedResult => '原帖楼层定位结果与章节来源不一致';

  @override
  String get novelSourceRouteInvalidPage => '原帖楼层页码无效';

  @override
  String get novelHydrationRecoveringMetadata => '正在恢复小说来源信息';

  @override
  String get novelHydrationPreparing => '正在准备章节';

  @override
  String novelHydrationCommitting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个章节',
      zero: '0 个章节',
    );
    return '正在保存 $_temp0';
  }

  @override
  String novelHydrationLoadingPage(int currentPage, int acceptedCount) {
    String _temp0 = intl.Intl.pluralLogic(
      acceptedCount,
      locale: localeName,
      other: '$acceptedCount 章',
      zero: '0 章',
    );
    return '正在加载第 $currentPage 页 · 已发现 $_temp0';
  }

  @override
  String novelHydrationLoadingPageOfTotal(
    int currentPage,
    int totalPages,
    int acceptedCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      acceptedCount,
      locale: localeName,
      other: '$acceptedCount 章',
      zero: '0 章',
    );
    return '正在加载第 $currentPage/$totalPages 页 · 已发现 $_temp0';
  }

  @override
  String get novelHydrationMissingSource => '缺少小说来源信息，无法加载章节';

  @override
  String get novelHydrationMissingPublisher => '来源帖子缺少有效的发布者 ID';

  @override
  String get novelHydrationMissingTid => '小说缺少来源帖子 ID';

  @override
  String get novelHydrationMissingCheckpoint => '章节同步检查点缺失，无法安全更新';

  @override
  String get novelHydrationInterrupted => '章节同步已中断，请重试';

  @override
  String novelChapterLoadFailed(String error) {
    return '章节加载失败：$error';
  }

  @override
  String get novelChapterLoadUnknown => '章节加载失败，请重试';

  @override
  String get novelReaderNoChapters => '小说没有可阅读章节';

  @override
  String get novelReaderContentMissing => '章节正文暂不可用';

  @override
  String get novelReaderChapterUnavailable => '上次阅读的章节已不可用，请从作品详情重新选择章节';

  @override
  String novelReaderLoadFailed(String error) {
    return '加载阅读器失败：$error';
  }

  @override
  String get novelDisplaySettings => '显示设置';

  @override
  String get novelTypography => '排版';

  @override
  String get novelFontSize => '字号';

  @override
  String get novelLineSpacing => '间隔';

  @override
  String get novelPagePadding => '页边距';

  @override
  String get novelPageEffect => '翻页动效';

  @override
  String get novelPageEffectSlide => '平移';

  @override
  String get novelPageEffectPaper => '纸页翻动';

  @override
  String get novelPageEffectFade => '渐隐';

  @override
  String get novelPageEffectCover => '覆盖';

  @override
  String get novelPageEffectStaggered => '段落接续';

  @override
  String get novelPageSpeed => '翻页速度';

  @override
  String get novelPageSpeedRelaxed => '舒缓';

  @override
  String get novelPageSpeedStandard => '标准';

  @override
  String get novelPageSpeedBrisk => '利落';

  @override
  String get novelTheme => '主题';

  @override
  String get novelThemeLight => '浅色';

  @override
  String get novelThemeSepia => '护眼';

  @override
  String get novelThemeDark => '深色';

  @override
  String get novelThemeFollowApp => '跟随应用';

  @override
  String get novelThemePaperWhite => '纸白';

  @override
  String get novelThemeCream => '米黄';

  @override
  String get novelThemeSage => '浅绿';

  @override
  String get novelThemeGray => '灰色';

  @override
  String get novelThemeCharcoal => '深灰';

  @override
  String get novelThemeNightView => '夜览';

  @override
  String get novelThemeInk => '黑色';

  @override
  String get novelBodyColor => '正文颜色';

  @override
  String get novelBodyColorFollowReadingTheme => '跟随阅读配色';

  @override
  String get novelBodyColorPreserveAuthor => '保留原帖颜色';

  @override
  String get novelBodyBrightness => '正文亮度';

  @override
  String get novelBackgroundTexture => '背景纹理';

  @override
  String get novelTextureSolid => '纯色';

  @override
  String get novelTexturePaper => '纸纹';

  @override
  String get novelTextureGrain => '细颗粒';

  @override
  String get novelParagraphIndent => '段落缩进';

  @override
  String get novelParagraphIndentIncrease => '增加段落缩进';

  @override
  String get novelParagraphIndentKeep => '保持原状';

  @override
  String get novelParagraphIndentRemove => '去除段落缩进';

  @override
  String get novelReading => '阅读';

  @override
  String get novelReadingMode => '阅读模式';

  @override
  String get novelConversionMode => '简繁';

  @override
  String get novelSafeContent => '安全显示正文';

  @override
  String get novelChapterInteractionsDockSetting => '显示章末互动悬浮按钮';

  @override
  String get novelChapterInteractionsSettingSaveFailed => '按钮设置保存失败，已恢复之前的设置';

  @override
  String get novelConversionOriginal => '原文';

  @override
  String get novelConversionSimplified => '简体';

  @override
  String get novelConversionTraditional => '繁体';

  @override
  String get novelFlowScroll => '滚动';

  @override
  String get novelFlowPagedLtr => '分页 LTR';

  @override
  String get novelFlowPagedRtl => '分页 RTL';

  @override
  String get novelBookmarkAdd => '添加章节书签';

  @override
  String get novelBookmarkRemove => '移除章节书签';

  @override
  String get novelBookmarkAdded => '已添加书签';

  @override
  String get novelBookmarkRemoved => '已移除书签';

  @override
  String get novelOpenSourceThread => '打开原帖';

  @override
  String get novelViewChapterInteractions => '查看本章点评与评分';

  @override
  String get novelViewChapterInteractionsSemantics => '查看本章正文后的点评与评分';

  @override
  String get novelOpeningChapterInteractions => '正在打开本章点评与评分…';

  @override
  String get novelSaveReadingProgressFailed => '保存阅读进度失败，请重试';

  @override
  String get novelCatalog => '目录';

  @override
  String get novelDisplay => '显示';

  @override
  String get novelPageCountPending => '计算中';

  @override
  String get novelPositionChanged => '位置已变化，已保留当前页';

  @override
  String get novelChapterSwitchFailed => '章节切换失败，已保留当前章节';

  @override
  String get novelReturnToScrollFailed => '切回滚动模式失败';

  @override
  String get novelSaveDisplaySettingsFailed => '显示设置保存失败';

  @override
  String get novelLinkOpenFailed => '链接打开失败';

  @override
  String get novelImageLinkCopied => '图片链接已复制';

  @override
  String get novelWorkUpdateFailed => '作品更新失败，已保留当前章节';

  @override
  String get novelSearchChapters => '搜索章节';

  @override
  String get novelNoMatchingChapters => '没有匹配的章节';

  @override
  String get novelBookmark => '书签';

  @override
  String get novelCurrent => '当前';

  @override
  String get novelLastRead => '上次阅读';

  @override
  String novelNextChapter(String title) {
    return '下一章：$title';
  }

  @override
  String get novelChapterUnavailable => '章节暂时无法显示';

  @override
  String get novelUpdateWork => '更新作品';

  @override
  String get novelPagedWindowUnavailable => '当前窗口无法生成分页布局';

  @override
  String get novelPagedPreparing => '正在准备分页正文';

  @override
  String get novelPagedCalculating => '正在计算分页布局';

  @override
  String get novelPagedNoContent => '本章没有可显示的正文';

  @override
  String get novelPagedRestoringPosition => '正在恢复阅读位置';

  @override
  String get novelPagedLayoutFailed => '分页布局失败';

  @override
  String get novelPagedWaitingForPage => '正在准备目标页…';

  @override
  String get novelPagedWaitTimedOut => '目标页尚未准备好，请重试';

  @override
  String get novelPagedBackgroundPaused => '后续分页已暂停，当前页面仍可阅读';

  @override
  String get novelReturnToScroll => '回到滚动';

  @override
  String novelPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 页',
      zero: '0 页',
    );
    return '$_temp0';
  }

  @override
  String novelPageSemantics(
    String chapterTitle,
    int currentPage,
    String totalPages,
  ) {
    return '$chapterTitle，第 $currentPage 页，共 $totalPages';
  }

  @override
  String novelPageValue(int currentPage, String totalPages) {
    return '第 $currentPage 页，共 $totalPages';
  }

  @override
  String novelNextPageSemantics(int page) {
    return '下一页，第 $page 页';
  }

  @override
  String novelPreviousPageSemantics(int page) {
    return '上一页，第 $page 页';
  }

  @override
  String novelPageIndicator(int currentPage, String totalPages) {
    return '$currentPage / $totalPages';
  }

  @override
  String novelReadingStatusChapter(int current, int total) {
    return '第 $current / $total 章';
  }

  @override
  String novelReadingStatusVertical(int percent, int count) {
    return '本章 $percent% · 剩 $count 页';
  }

  @override
  String novelReadingStatusVerticalApprox(int percent, int count) {
    return '本章 $percent% · 约剩 $count 页';
  }

  @override
  String novelReadingStatusVerticalEnd(int percent) {
    return '本章 $percent% · 本章完';
  }

  @override
  String novelReadingStatusPaged(int current, int total) {
    return '第 $current / $total 页';
  }

  @override
  String novelReadingStatusPagedPending(int current) {
    return '第 $current 页 · 计算中';
  }

  @override
  String novelChapterTurnContinue(String direction) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'next': '继续滑动进入下一章',
      'previous': '继续滑动进入上一章',
      'other': '继续滑动切换章节',
    });
    return '$_temp0';
  }

  @override
  String novelChapterTurnRelease(String direction, String title) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'next': '松手进入下一章 · $title',
      'previous': '松手进入上一章 · $title',
      'other': '松手切换章节 · $title',
    });
    return '$_temp0';
  }

  @override
  String novelPageOfTotalSemantics(int page, int total) {
    return '第 $page 页，共 $total 页';
  }

  @override
  String get libraryOperationWorkNotFound => '作品不存在或已被移除';

  @override
  String get libraryOperationChapterNotFound => '章节不存在或已被移除';

  @override
  String get libraryOperationUnsupported => '当前模块不支持此操作';

  @override
  String get libraryOperationCacheWriteFailed => '缓存写入失败，请重试';

  @override
  String get libraryOperationDefaultCategoryImmutable => '系统分类不能修改或删除';

  @override
  String get moreTitle => '更多';

  @override
  String get moreMyProfile => '我的资料';

  @override
  String get moreMyMessages => '我的消息';

  @override
  String get profileOpenNative => '打开原生资料页';

  @override
  String get moreMyProfileSignedOutSubtitle => '登录后查看个人资料、消息提醒';

  @override
  String moreMyProfileSubtitle(String username) {
    return '$username 的资料与消息提醒';
  }

  @override
  String get moreUnusedImages => '未使用图片管理';

  @override
  String get moreUnusedImagesSubtitle => '查看并删除尚未用于帖子的上传图片';

  @override
  String get moreLogin => '登录';

  @override
  String get moreAccountSignedOut => '未登录';

  @override
  String get moreAccountSignedIn => '已登录';

  @override
  String get moreAccountChecking => '正在确认登录状态…';

  @override
  String moreAccountCredits(String value) {
    return '总积分：$value';
  }

  @override
  String get moreAccountThreads => '主题';

  @override
  String get moreAccountReplies => '回复';

  @override
  String get moreAccountCreditLabel => '积分';

  @override
  String moreAccountStatistic(String label, String value) {
    return '$label：$value';
  }

  @override
  String get moreAccountUnavailable => '—';

  @override
  String moreAccountGroup(String name) {
    return '用户组：$name';
  }

  @override
  String moreAccountAvatar(String name) {
    return '$name的头像';
  }

  @override
  String moreAccountOpenProfile(String name) {
    return '查看$name的资料';
  }

  @override
  String get moreAccountLoadFailed => '资料暂时无法加载';

  @override
  String get moreLoginSubtitle => '登录论坛账号并同步登录状态';

  @override
  String get moreLogout => '退出登录';

  @override
  String get moreLogoutSubtitle => '退出当前论坛账号';

  @override
  String moreLogoutSubtitleUsername(String username) {
    return '当前账号：$username';
  }

  @override
  String get moreLogoutConfirmTitle => '退出登录';

  @override
  String get moreLogoutConfirmBody => '退出后会清除本地论坛登录状态。';

  @override
  String get moreLogoutSuccess => '已退出登录';

  @override
  String moreLogoutFailed(String error) {
    return '退出登录失败：$error';
  }

  @override
  String moreForumCurrentMode(String mode) {
    return '当前：$mode';
  }

  @override
  String get moreAppearance => '外观与文字';

  @override
  String moreCurrentTheme(String theme) {
    return '当前：$theme';
  }

  @override
  String get moreColorThemeSectionTitle => '配色主题';

  @override
  String get moreAppearanceModeSectionTitle => '外观模式';

  @override
  String get moreNavigationSectionTitle => '导航与底栏';

  @override
  String get moreNavigationStyleImmersive => '沉浸式';

  @override
  String get moreNavigationStyleLegacy => '旧式';

  @override
  String get moreNavigationStyleImmersiveDescription => '正文延伸到悬浮底栏后方，底栏以覆盖层显示。';

  @override
  String get moreNavigationStyleLegacyDescription =>
      '底栏占用页面底部空间，切换样式保留当前页面和滚动位置。';

  @override
  String get moreNavigationSwipeTitle => '底栏滑动切换';

  @override
  String get moreNavigationSwipeDescription => '在底栏左右拖动切换入口，松手后切页。';

  @override
  String get moreNavigationSwipeUnavailable => '仅沉浸式底栏支持滑动切换。';

  @override
  String get moreGlassSectionTitle => '玻璃效果';

  @override
  String get moreGlassLevelOff => '关闭';

  @override
  String get moreGlassLevelStandard => '标准';

  @override
  String get moreGlassLevelEnhanced => '增强';

  @override
  String get moreGlassDescription =>
      '标准档为底栏提供有色磨砂和边缘高光，增强档叠加色散与更强的边缘光学；关闭时使用主题实色。';

  @override
  String get moreThemeFamilyWarmPaper => '暖纸';

  @override
  String get moreThemeFamilyMoonWhite => '月白';

  @override
  String get moreThemeFamilyPlumPurple => '梅紫';

  @override
  String get moreThemeFamilyWarmPaperDescription => '温暖柔和的米色与褐色配色';

  @override
  String get moreThemeFamilyMoonWhiteDescription => '清冷克制的月白与蓝灰配色';

  @override
  String get moreThemeFamilyPlumPurpleDescription => '温润沉静的烟粉与梅紫配色';

  @override
  String moreThemeSummary(String family, String mode) {
    return '$family · $mode';
  }

  @override
  String get moreThemeLight => '日间';

  @override
  String get moreThemeDark => '夜间';

  @override
  String get moreThemeSystem => '跟随系统';

  @override
  String get moreThemeDescriptionLight => '始终使用日间外观';

  @override
  String get moreThemeDescriptionDark => '始终使用夜间外观';

  @override
  String get moreThemeDescriptionSystem => '根据系统设置切换日间或夜间外观';

  @override
  String moreThemeSaveFailed(String error) {
    return '主题设置保存失败：$error';
  }

  @override
  String get moreNavigationManagement => '导航栏管理';

  @override
  String moreVisibleNavigationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项',
      zero: '0 项',
    );
    return '已显示 $_temp0';
  }

  @override
  String get moreNavigationRestoreDefault => '恢复默认';

  @override
  String get moreNavigationRetry => '重试';

  @override
  String get moreNavigationDragToReorder => '拖动排序';

  @override
  String get moreNavigationMinimumOneRequired => '至少保留一个导航项';

  @override
  String get moreNavigationSaveFailed => '导航栏设置保存失败';

  @override
  String get moreDataAndStorage => '数据与存储';

  @override
  String get moreDataAndStorageSubtitle => '管理缓存与离线内容';

  @override
  String get moreDownloadQueue => '缓存队列';

  @override
  String get moreDownloadParsingImages => '正在解析图片';

  @override
  String moreDownloadActiveProgress(
    String comicTitle,
    String episodeTitle,
    String progress,
    int waitingCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      waitingCount,
      locale: localeName,
      other: ' · 等待 $waitingCount',
      zero: '',
    );
    return '正在缓存《$comicTitle》 $episodeTitle · $progress$_temp0';
  }

  @override
  String moreDownloadWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个任务',
      zero: '0 个任务',
    );
    return '等待缓存 · $_temp0';
  }

  @override
  String moreDownloadFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个任务缓存失败',
      zero: '0 个任务缓存失败',
    );
    return '$_temp0';
  }

  @override
  String get moreDownloadEmpty => '暂无缓存任务';

  @override
  String get moreAbout => '关于';

  @override
  String get moreAboutSubtitle => '应用信息';

  @override
  String moreAboutVersion(String version) {
    return '版本 $version';
  }

  @override
  String moreAboutVersionWithBuild(String version, String buildNumber) {
    return '版本 $version ($buildNumber)';
  }

  @override
  String get moreAboutVersionLoading => '版本读取中';

  @override
  String get moreAboutVersionSection => '版本';

  @override
  String get moreAboutReleaseNotes => '更新日志';

  @override
  String get moreAboutProjectSection => '项目';

  @override
  String get moreAboutGitHub => 'GitHub 仓库';

  @override
  String get moreAboutOpenGitHubFailed => '无法打开 GitHub 仓库';

  @override
  String get moreDebugQuillComposer => 'Quill Composer 原型';

  @override
  String get moreDebugQuillComposerSubtitle => '验证所见即所得的 Discuz BBCode 转换';

  @override
  String get moreDebugHtmlRenderer => 'HTML 正文渲染原型';

  @override
  String get moreDebugHtmlRendererSubtitle => '验证复杂正文 HTML 的原生渲染';

  @override
  String moreStorageLoadFailed(String error) {
    return '加载数据与存储设置失败：$error';
  }

  @override
  String get moreStorageClearCache => '清理缓存';

  @override
  String get moreStorageClear => '清理';

  @override
  String get moreStorageCacheDescription =>
      '清理 HTML、解析快照与常规图片缓存；长期缓存、封面、离线内容和用户数据会保留。';

  @override
  String get moreStorageLocation => '存储位置';

  @override
  String get moreStorageDefaultLocation => '默认位置';

  @override
  String get moreStorageCustomLocation => '自定义位置';

  @override
  String get moreStorageChooseDirectory => '选择自定义目录';

  @override
  String get moreStorageRestoreDefault => '恢复默认';

  @override
  String get moreStorageMigrationTitle => '存储位置迁移';

  @override
  String get moreStorageMigrationInProgress => '正在将离线内容迁移到默认存储位置';

  @override
  String get moreStorageMigrationDataSafe => '迁移完成前仍会保留并使用原位置的数据，请勿移动相关文件。';

  @override
  String get moreStorageMigrationInsufficientSpace =>
      '默认存储位置空间不足。原位置的数据仍然可用，请释放空间后重试';

  @override
  String get moreStorageMigrationLocationUnavailable =>
      '无法访问原位置或默认存储位置。原位置的数据仍然保留，请检查存储权限后重试';

  @override
  String get moreStorageMigrationConflict =>
      '默认存储位置存在冲突内容或目录结构无法安全迁移。原位置的数据仍然可用，请处理冲突后重试';

  @override
  String get moreStorageMigrationFailed => '存储位置迁移未完成。原位置的数据仍然可用，请稍后重试';

  @override
  String get moreStorageMigrationCleanupPending =>
      '默认存储位置已经生效，但原位置的已验证副本尚未清理完成。缓存功能可正常使用';

  @override
  String get moreStorageMigrationRetry => '重试迁移';

  @override
  String moreStorageMaximumCache(String size) {
    return '最大缓存：$size';
  }

  @override
  String get moreStorageNoticeCachePartiallyCleared => '部分缓存清理失败，请稍后重试';

  @override
  String get moreStorageNoticeCacheCleared => '已清理常规缓存，长期缓存、离线内容与用户数据已保留';

  @override
  String get moreStorageNoticeCacheLimitUpdated => '最大缓存已更新';

  @override
  String get moreStorageNoticeDirectoryNotSelected => '未选择目录';

  @override
  String get moreStorageNoticeLocationUpdated => '存储位置已更新';

  @override
  String get moreStorageNoticeDefaultRestored => '已恢复默认存储位置';

  @override
  String get moreStorageNoticeUsageReloaded => '存储统计已刷新';

  @override
  String moreStorageNoticeDiagnosticsExported(String path) {
    return '缓存诊断已导出：$path';
  }

  @override
  String get moreStorageUsageOverview => '缓存与数据总览';

  @override
  String moreStorageUsageTotal(String size) {
    return '应用数据总计：$size';
  }

  @override
  String get moreStorageReloadUsage => '重新统计';

  @override
  String get moreStorageExportDiagnostics => '缓存诊断导出';

  @override
  String get moreStorageBucketImageCache => '图片缓存';

  @override
  String get moreStorageBucketLibraryCover => '书架封面资产';

  @override
  String get moreStorageBucketPageCache => '页面缓存';

  @override
  String get moreStorageBucketLibraryMetadata => '书架数据';

  @override
  String get moreStorageBucketHistory => '浏览记录';

  @override
  String get moreStorageBucketComposerDraft => '草稿';

  @override
  String get moreStorageBucketDownload => '离线内容';

  @override
  String get moreStorageBucketFontLibrary => '导入字体';

  @override
  String get moreStorageBucketAppSettings => '应用设置';

  @override
  String get moreStorageCategoryClearable => '可清缓存';

  @override
  String get moreStorageCategorySticky => '长期缓存';

  @override
  String get moreStorageCategoryProtected => '受保护/离线内容';

  @override
  String moreStorageImageRole(String role, String qualifier) {
    return '$role$qualifier';
  }

  @override
  String get moreStorageImageQualifierRecentReader => '（最近阅读）';

  @override
  String get moreStorageImageQualifierSticky => '（低淘汰）';

  @override
  String get moreStorageImageQualifierProtected => '（受保护）';

  @override
  String get moreStorageImageQualifierDownloaded => '（已缓存）';

  @override
  String get moreStorageImageCover => '封面';

  @override
  String get moreStorageImageCustomCover => '自定义封面';

  @override
  String get moreStorageImageComicPage => '漫画页';

  @override
  String get moreStorageImageNovelInline => '小说正文图';

  @override
  String get moreStorageImageThreadInline => '帖子图片';

  @override
  String get moreStorageImageThreadAttachment => '帖子附件图';

  @override
  String get moreStorageImageAvatar => '头像';

  @override
  String get moreStorageImageRemoteSmiley => '表情图片';

  @override
  String get moreStorageImageForumHead => '论坛头图';

  @override
  String get moreStorageImageForumIcon => '论坛图标';

  @override
  String get moreStorageImageBlogInline => '日志图片';

  @override
  String get moreStorageImageComposerUnusedAttachment => '未使用上传图片';

  @override
  String get moreStorageImageUnknown => '未分类图片';

  @override
  String get moreStorageDocumentForum => '论坛首页';

  @override
  String get moreStorageDocumentForumDisplay => '帖子列表';

  @override
  String get moreStorageDocumentThread => '帖子详情';

  @override
  String get moreStorageDocumentTag => '标签页';

  @override
  String get moreStorageDocumentProfile => '个人资料';

  @override
  String get moreStorageDocumentBlog => '日志';

  @override
  String get moreStorageDocumentUnknown => '页面';

  @override
  String moreStorageDocumentHtml(String owner, int count) {
    return '$owner HTML（$count）';
  }

  @override
  String moreStorageSnapshot(String snapshotType, int count) {
    return '$snapshotType快照（$count）';
  }

  @override
  String get moreStorageSnapshotForumHome => '论坛首页';

  @override
  String get moreStorageSnapshotForumDisplay => '帖子列表';

  @override
  String get moreStorageSnapshotThreadDetail => '帖子详情';

  @override
  String get moreStorageSnapshotUnknown => '页面解析';

  @override
  String moreStorageComposerDraft(int count) {
    return '发帖/回复草稿（$count）';
  }

  @override
  String get moreStorageDownloadComics => '漫画离线缓存';

  @override
  String get moreStorageDownloadNovels => '小说离线内容';

  @override
  String get moreStorageDownloadFavorites => '收藏快照';

  @override
  String get moreStorageDatabase => '本地数据库';

  @override
  String moreStorageLibraryCount(String kind, int count) {
    return '$kind：$count';
  }

  @override
  String get moreStorageLibraryComics => '漫画作品';

  @override
  String get moreStorageLibraryComicEpisodes => '漫画章节';

  @override
  String get moreStorageLibraryNovels => '小说作品';

  @override
  String get moreStorageLibraryNovelEpisodes => '小说章节';

  @override
  String get moreStorageLibraryFavorites => '收藏帖子';

  @override
  String get moreStorageLibraryWorkState => '作品状态';

  @override
  String get moreStorageLibraryEpisodeState => '章节状态';

  @override
  String get moreStorageHistoryDatabase => '记录数据库';

  @override
  String moreStorageHistoryEntries(int count) {
    return '浏览记录：$count';
  }

  @override
  String get threadControlsTitle => '帖子悬浮操作';

  @override
  String get threadControlsCompact => '紧凑操作栏';

  @override
  String get threadControlsSide => '紧凑栏停靠位置';

  @override
  String get threadControlsLeft => '左侧';

  @override
  String get threadControlsRight => '右侧';

  @override
  String get threadControlsFavorite => '紧凑栏显示收藏';

  @override
  String get threadControlsNavigation => '显示翻楼导航';

  @override
  String get threadControlsSingleNavigation => '使用单键翻楼';

  @override
  String get threadControlsHoldToFirst => '单键长按回到首楼';

  @override
  String get threadControlsHoldToFirstHint => '关闭时长按切换翻楼方向';

  @override
  String get threadControlsHideOnScroll => '向下滚动时隐藏操作栏';

  @override
  String get threadControlsHideOnScrollHint => '向上滚动时恢复，默认关闭';

  @override
  String get threadExpandRatingsByDefault => '默认展开帖子评分';

  @override
  String get threadExpandRatingsByDefaultHint => '关闭后评分默认折叠为摘要，点击可展开详情';

  @override
  String get threadControlsSaveFailed => '保存失败，已恢复上次设置';

  @override
  String get threadControlsJumpPage => '跳页';

  @override
  String get threadControlsPreviousPost => '上一楼';

  @override
  String get threadControlsNextPost => '下一楼';

  @override
  String get threadControlsFirstPost => '回到首楼';

  @override
  String threadControlsPageSummary(int page, int total) {
    return '第 $page / $total 页';
  }

  @override
  String threadControlsPageUnknown(int page) {
    return '第 $page 页，总页数未知';
  }

  @override
  String get threadControlsPageInput => '输入页码';

  @override
  String get threadControlsInvalidPage => '请输入有效页码';

  @override
  String get threadControlsReplyPrompt => '说点什么…';

  @override
  String get threadDetailTitle => '帖子详情';

  @override
  String get threadDetailLoading => '正在读取帖子';

  @override
  String get threadDetailPageLoading => '加载中…';

  @override
  String get threadDetailRefresh => '刷新帖子详情';

  @override
  String get threadDetailOnlyAuthor => '只看该作者';

  @override
  String get threadDetailAllPosts => '显示全部楼层';

  @override
  String get threadDetailReverseOrder => '倒序浏览';

  @override
  String get threadDetailNormalOrder => '正序浏览';

  @override
  String threadDetailReplyCount(int count) {
    return '回复 $count';
  }

  @override
  String get threadDetailReplyOrder => '回复顺序';

  @override
  String get threadDetailAscendingOrder => '正序';

  @override
  String get threadDetailDescendingOrder => '倒序';

  @override
  String get threadDetailPreviousPage => '上一页';

  @override
  String get threadDetailNextPage => '下一页';

  @override
  String get threadDetailNoMore => '没有更多';

  @override
  String threadDetailPage(int page) {
    return '第$page页';
  }

  @override
  String get threadDetailReply => '回复';

  @override
  String get threadDetailReplyPost => '回复帖子';

  @override
  String get threadDetailEdit => '编辑';

  @override
  String get threadDetailShare => '分享';

  @override
  String get threadDetailCopyLink => '复制链接';

  @override
  String get threadDetailPostLink => '帖子链接';

  @override
  String get threadDetailFloorLink => '楼层链接';

  @override
  String get threadDetailCopyFloorLink => '复制楼层链接';

  @override
  String get threadDetailCopyFloorLinkFailed => '楼层链接复制失败';

  @override
  String get threadDetailExternalLink => '外部链接';

  @override
  String get threadDetailHomeLink => '首页链接';

  @override
  String get threadDetailReplyLink => '楼层回复链接';

  @override
  String threadDetailCopySuccess(String target) {
    return '$target已复制';
  }

  @override
  String get threadDetailFavorite => '收藏帖子';

  @override
  String get threadDetailUnfavorite => '已收藏';

  @override
  String get threadDetailOpenSource => '打开原帖';

  @override
  String get threadDetailMore => '更多';

  @override
  String get threadDetailDisplaySettings => '显示设置';

  @override
  String get threadTopicTagFallback => '标签';

  @override
  String threadBlacklistCollapsed(String name) {
    return '已屏蔽用户「$name」的楼层';
  }

  @override
  String threadBlacklistCollapsedFloor(int number) {
    return '#$number 楼层';
  }

  @override
  String get threadBlacklistExpandOnce => '本次展开';

  @override
  String get blacklistAuthorGateTitle => '主题作者已屏蔽';

  @override
  String get blacklistAuthorGateMessage =>
      '该主题的作者在你的网页版黑名单中。可在内容屏蔽中核对，解除仍在网页版名单完成。';

  @override
  String get blacklistAuthorGateViewOnce => '本次查看';

  @override
  String get threadDetailBackHome => '返回首页';

  @override
  String get threadDetailSelectCopy => '选择复制';

  @override
  String get threadDetailCopyAll => '全部复制';

  @override
  String threadDetailLoadFailed(String error) {
    return '帖子详情加载失败：$error';
  }

  @override
  String threadDetailRefreshFailed(String error) {
    return '刷新帖子详情失败：$error';
  }

  @override
  String threadDetailPageLoadFailed(String error) {
    return '页面加载失败：$error';
  }

  @override
  String get threadDetailFloorLocatorFailed => '楼层定位失败，已打开帖子';

  @override
  String get threadDetailUidMissing => '用户 UID 缺失';

  @override
  String get threadFavoriteSuccess => '收藏成功';

  @override
  String get threadFavoriteSuccessSyncFailed => '收藏成功，但收藏书架同步失败';

  @override
  String threadFavoriteFailed(String error) {
    return '收藏操作失败：$error';
  }

  @override
  String get threadLoginRequired => '请先登录后再操作';

  @override
  String get threadPermissionDenied => '没有执行此操作的权限';

  @override
  String get threadUnsupported => '当前暂不支持此操作';

  @override
  String get threadDetailAnonymous => '匿名';

  @override
  String get threadDetailImageLink => '图片链接';

  @override
  String get threadDetailPostBody => '正文';

  @override
  String get threadPollVote => '投票';

  @override
  String get threadPollCopyOptionText => '复制选项文字';

  @override
  String get threadPollOptionText => '选项文字';

  @override
  String get threadPollOptionActions => '显示选项操作';

  @override
  String get threadPollCopyOptionFailed => '选项文字复制失败，请重试';

  @override
  String get threadPollMultipleChoice => '可多选';

  @override
  String get threadPollDeadline => '截止时间';

  @override
  String get threadPollResults => '投票结果';

  @override
  String get threadPollSubmit => '提交';

  @override
  String get threadPollSubmitting => '投票中…';

  @override
  String threadPollSelectedCount(int count) {
    return '已选 $count 项';
  }

  @override
  String threadPollParticipants(int count) {
    return '$count 人参与';
  }

  @override
  String threadPollMaxChoices(int count) {
    return '最多可选 $count 项';
  }

  @override
  String get threadPollSelectOption => '请选择投票选项';

  @override
  String get threadPollVoteSuccess => '投票成功';

  @override
  String get threadPollVoteAlreadyVoted => '已经投过票';

  @override
  String get threadPollVoteClosed => '投票已关闭';

  @override
  String get threadPollVoteExpired => '投票已过期';

  @override
  String get threadPollVoteTooMany => '选择的选项超过投票上限';

  @override
  String get threadPollVoteUnavailable => '当前投票不可用';

  @override
  String get threadPollVoteInvalidSelection => '投票选项无效，请重新选择';

  @override
  String get threadPollVoteSessionExpired => '会话已过期，请刷新后重试';

  @override
  String get threadPollVoteOutcomeUnknown => '无法确认投票结果，请刷新帖子后再决定是否重试';

  @override
  String threadPollVoteFailed(String error) {
    return '投票失败：$error';
  }

  @override
  String threadPollVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 票',
      zero: '0 票',
    );
    return '$_temp0';
  }

  @override
  String get threadRatingTitle => '评分';

  @override
  String get threadRatingSubmit => '确定';

  @override
  String get threadRatingScore => '积分';

  @override
  String get threadRatingReasonHint => '评分理由';

  @override
  String get threadRatingNotifyAuthor => '通知作者';

  @override
  String threadRatingRange(int min, int max) {
    return '范围 $min~$max';
  }

  @override
  String threadRatingRangeWithRemaining(String range, int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining',
      zero: '0',
    );
    return '$range，今日剩余 $_temp0';
  }

  @override
  String threadRatingRemaining(int count) {
    return '今日剩余 $count';
  }

  @override
  String get threadRatingParticipants => '参与人数';

  @override
  String threadRatingParticipantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '参与人数 $count',
      zero: '参与人数 0',
    );
    return '$_temp0';
  }

  @override
  String get threadRatingPoints => '积分';

  @override
  String get threadRatingReason => '理由';

  @override
  String get threadRatingLoadFailed => '完整评分加载失败';

  @override
  String get threadRatingRetry => '重试加载完整评分';

  @override
  String get threadRatingExpand => '展开完整评分';

  @override
  String get threadRatingUnknownUser => '用户';

  @override
  String get threadRatingSuccess => '评分成功';

  @override
  String get threadRatingOutcomeUnknown => '评分结果暂时无法确认，请刷新后查看';

  @override
  String threadRatingFailed(String error) {
    return '评分失败：$error';
  }

  @override
  String get threadCommentTitle => '点评';

  @override
  String get threadCommentLoadMore => '加载更多点评';

  @override
  String get threadCommentLoadingMore => '正在加载点评…';

  @override
  String get threadCommentLoadFailed => '点评加载失败，可重试';

  @override
  String get threadCommentLoginRequired => '请先登录后查看后续点评';

  @override
  String get threadCommentPermissionDenied => '当前账号无法查看后续点评';

  @override
  String get threadCommentRetry => '重试加载点评';

  @override
  String get threadInteractionsEmpty => '暂无可显示的点评与评分';

  @override
  String get threadCommentSubmit => '发布';

  @override
  String get threadCommentContent => '点评内容';

  @override
  String get threadCommentSuccess => '点评成功';

  @override
  String get threadCommentOutcomeUnknown => '点评结果暂时无法确认，请刷新后查看';

  @override
  String threadCommentFailed(String error) {
    return '点评失败：$error';
  }

  @override
  String get threadReplyContentRequired => '请输入回复内容';

  @override
  String get threadReplySuccess => '回复成功';

  @override
  String threadReplyFailed(String error) {
    return '回复失败：$error';
  }

  @override
  String get threadAttachmentOpen => '打开附件';

  @override
  String get threadImageSave => '保存图片';

  @override
  String get threadImageDownload => '下载当前图片';

  @override
  String get threadImageReaderTitle => '图片阅读';

  @override
  String get threadImageDisplay => '显示';

  @override
  String get imageLightboxClose => '关闭';

  @override
  String get imageLightboxFitWidth => '适合宽度';

  @override
  String get imageLightboxResetZoom => '还原全览';

  @override
  String get imageLightboxCopyLink => '复制图片链接';

  @override
  String get threadHtmlConversionOriginal => '原文';

  @override
  String get threadHtmlConversionSimplified => '简体';

  @override
  String get threadHtmlConversionTraditional => '繁体';

  @override
  String get threadHtmlConversionSettings => '阅读设置';

  @override
  String get threadHtmlFontSize => '字号';

  @override
  String get threadHtmlLineSpacing => '间隔';

  @override
  String get threadHtmlPreserveAuthorFontSize => '保留作者字号';

  @override
  String get threadHtmlReset => '恢复默认';

  @override
  String get threadHtmlCollapseContent => '折叠内容';

  @override
  String get threadHtmlCollapseExpanded => '收起折叠内容';

  @override
  String get threadHtmlCollapseCollapsed => '展开折叠内容';

  @override
  String get threadHtmlRenderFailed => '正文渲染失败，可长按楼层复制正文或打开原帖查看';

  @override
  String get threadSelectionCopyTitle => '选择复制';

  @override
  String get selectionOpenForumLink => '打开链接';

  @override
  String get threadDetailScrollTop => '滚动到顶部';

  @override
  String get threadQuickScrollDragHint => '长按拖动，松手后吸附到左下角或右下角';

  @override
  String get threadQuickScrollMoveLeft => '移动到左下角';

  @override
  String get threadQuickScrollMoveRight => '移动到右下角';

  @override
  String get threadQuickScrollPositionSaveFailed => '按钮位置保存失败，已恢复之前的位置';

  @override
  String get threadDetailScrollBottom => '滚动到底部';

  @override
  String get commonUse => '使用';

  @override
  String get commonReset => '重置';

  @override
  String get composerBold => '加粗';

  @override
  String get composerItalic => '斜体';

  @override
  String get composerUnderline => '下划线';

  @override
  String get composerStrikethrough => '删除线';

  @override
  String get composerTextColor => '字体色';

  @override
  String get composerBackgroundColor => '背景色';

  @override
  String get composerLink => '链接';

  @override
  String get composerFontSize => '字号';

  @override
  String get composerAlignment => '对齐';

  @override
  String get composerQuote => '引用';

  @override
  String get composerImage => '图片';

  @override
  String get composerSticker => '表情';

  @override
  String get composerCollapse => '折叠';

  @override
  String get composerCollapseTitleHint => '输入折叠标题';

  @override
  String get composerCollapseCreateTitle => '新建折叠';

  @override
  String get composerCollapseEditTitle => '编辑折叠';

  @override
  String get composerCollapseBodyHint => '输入折叠正文';

  @override
  String get composerCollapseDiscardTitle => '放弃折叠修改？';

  @override
  String get composerCollapseDiscardBody => '标题和正文的修改将不会保存。';

  @override
  String get composerCollapseDiscardConfirm => '放弃修改';

  @override
  String get composerCollapseDeleteTitle => '删除这个折叠？';

  @override
  String get composerCollapseDeleteBody => '折叠标题和正文将从帖子内容中删除。';

  @override
  String get composerCollapseConflict => '帖子正文已更新，无法应用本次折叠修改。请复制内容后重新打开';

  @override
  String get composerFormat => '格式';

  @override
  String get composerPreview => '预览';

  @override
  String get composerSourceMode => '源码';

  @override
  String get composerVisualMode => '返回编辑';

  @override
  String get composerMore => '更多';

  @override
  String get composerMoreSettings => '更多设置';

  @override
  String get composerUseSignature => '使用个人签名';

  @override
  String get composerResetDraft => '重置草稿';

  @override
  String get composerResetDraftTitle => '重置草稿？';

  @override
  String get composerResetDraftBody => '当前编辑内容和已选图片将被清空，且无法恢复。';

  @override
  String get composerContinueEditing => '继续编辑';

  @override
  String get composerSaveDraftAndLeave => '保存草稿并离开';

  @override
  String get composerRestoredDraft => '已恢复未发送草稿';

  @override
  String get postingRestoredDraftWithTags => '已恢复未发送的草稿，请注意已恢复的主题标签';

  @override
  String composerPendingAttachment(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 张图片已上传，请选择位置后点击图片按钮重新插入',
      zero: '图片已上传，请选择位置后点击图片按钮重新插入',
    );
    return '$_temp0';
  }

  @override
  String get composerPendingAttachmentSelectionExpired => '当前选区无法安全恢复，请重新选择位置';

  @override
  String composerUploadingImages(int current, int total) {
    return '正在上传图片 $current/$total';
  }

  @override
  String composerImageUploaded(String fileName) {
    return '$fileName 已上传';
  }

  @override
  String composerImageUploadFailed(String fileName) {
    return '$fileName 上传失败，请重试';
  }

  @override
  String composerImageUploadFailedWithReason(String fileName, String reason) {
    return '$fileName 上传失败：$reason';
  }

  @override
  String get composerImagePickerFailed => '选择图片失败，请重试';

  @override
  String get composerImageFileMissing => '图片文件不存在，无法上传';

  @override
  String get composerImageInvalidFileType => '只能上传图片文件';

  @override
  String get composerImageExtensionNotAllowed => '当前版块不允许上传该类型图片';

  @override
  String get composerImagePermissionExpired => '上传权限已失效，请重新登录';

  @override
  String get composerImageQuotaExceeded => '附件额度不足，无法上传图片';

  @override
  String get composerImageFileTooLarge => '图片超过当前用户组或文件类型的大小限制';

  @override
  String get composerImagePermissionDenied => '当前账号没有上传图片的权限';

  @override
  String get composerImageInvalidContent => '服务器未能识别该图片，请检查文件后重试';

  @override
  String get composerImageSaveFailed => '服务器保存图片失败，请稍后重试';

  @override
  String get composerImageFileNameRejected => '图片文件名包含不允许的内容，请重命名后重试';

  @override
  String get composerImageDimensionsExceeded => '图片宽高超过服务器限制，请缩小后重试';

  @override
  String get composerImageUploadOutcomeUnknown =>
      '无法确认图片是否上传成功，请先检查未使用图片，避免重复上传';

  @override
  String get composerImageUploadTimeout => '图片上传超时，请重试';

  @override
  String get composerImageUploadNetwork => '网络异常，图片上传失败';

  @override
  String get composerImageUploadServer => '上传服务异常，请稍后重试';

  @override
  String get composerImageUploadUnknown => '图片上传失败，请重试';

  @override
  String composerLoadDraftFailed(String error) {
    return '加载草稿失败：$error';
  }

  @override
  String composerStickerLoadFailed(String error) {
    return '表情加载失败：$error';
  }

  @override
  String get composerStickerNetworkRequired => '需要联网加载表情包';

  @override
  String get composerStickerAllGroup => '表情';

  @override
  String get composerStickerDefaultGroup => '默认表情';

  @override
  String get composerStartTypingHint => '请开始输入';

  @override
  String get composerImageRetentionHint => '草稿图片本地副本最多保留 14 天，打开草稿时会联网校验';

  @override
  String get composerDraftImageVerificationFailed =>
      '草稿图片校验失败，图片预览已暂时隐藏。你仍可编辑和发送，联网后可重试';

  @override
  String composerDraftImagesInvalidated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '发现 $count 张已失效的草稿图片，正文代码已保留',
      zero: '没有失效的草稿图片',
    );
    return '$_temp0';
  }

  @override
  String get unusedImagesPageTitle => '未使用图片管理';

  @override
  String get unusedImagesEmpty => '没有尚未用于帖子的上传图片';

  @override
  String get unusedImagesLoadFailed => '未能读取未使用图片，请检查网络或登录状态后重试';

  @override
  String get unusedImagesDeleteTooltip => '删除图片';

  @override
  String get unusedImagesDeleteTitle => '删除这张未使用图片？';

  @override
  String get unusedImagesDeleteBody => '图片将从服务器删除，草稿中的正文代码会保留。此操作不可撤销。';

  @override
  String get unusedImagesDeleteFailed => '图片删除未成功，图片仍保留';

  @override
  String get composerLinkTitle => '添加链接';

  @override
  String get composerLinkUrl => '链接';

  @override
  String get composerLinkText => '链接文字';

  @override
  String get composerLinkTextHint => '显示给别人看的文字';

  @override
  String get composerLinkUrlRequired => '请输入链接';

  @override
  String get composerLinkTextRequired => '请输入链接文字';

  @override
  String get composerAlignLeft => '左对齐';

  @override
  String get composerAlignCenter => '居中';

  @override
  String get composerAlignRight => '右对齐';

  @override
  String get composerClearFormatting => '清除状态';

  @override
  String get composerClearFontSize => '清除字号';

  @override
  String get composerClearTextColor => '清除颜色';

  @override
  String get composerClearBackgroundColor => '清除背景';

  @override
  String get composerAuthenticationRequired => '登录状态已失效，请重新登录后再试';

  @override
  String composerCredentialExpired(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'newThread': '发帖凭证已失效，请刷新登录态后重试',
      'reply': '回复凭证已失效，请刷新登录态后重试',
      'other': '提交凭证已失效，请刷新登录态后重试',
    });
    return '$_temp0';
  }

  @override
  String composerRateLimited(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'newThread': '发帖过于频繁，请稍后再试',
      'reply': '回复太频繁了，请稍后再试',
      'other': '操作过于频繁，请稍后再试',
    });
    return '$_temp0';
  }

  @override
  String composerPermissionDenied(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'newThread': '当前账号权限不足，无法发帖',
      'reply': '当前账号权限不足，无法发送回复',
      'other': '当前账号权限不足',
    });
    return '$_temp0';
  }

  @override
  String get composerSubmissionTypeRequired => '该版块要求选择主题分类，请先选择';

  @override
  String get composerSubmissionSubjectTooShort => '标题过短，请补充后重试';

  @override
  String get composerSubmissionSubjectTooLong => '标题过长，请缩短后重试';

  @override
  String composerSubmissionContentTooShort(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'newThread': '正文内容过短，请补充后重试',
      'reply': '回复内容过短，请补充后重试',
      'other': '提交内容过短，请补充后重试',
    });
    return '$_temp0';
  }

  @override
  String composerSubmissionContentTooLong(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'newThread': '正文内容过长，请缩短后重试',
      'reply': '回复内容过长，请缩短后重试',
      'other': '提交内容过长，请缩短后重试',
    });
    return '$_temp0';
  }

  @override
  String composerSubmissionTargetUnavailable(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'newThread': '目标版块不可用，请刷新后重试',
      'reply': '目标帖子或楼层不可用，请刷新后重试',
      'other': '提交目标不可用，请刷新后重试',
    });
    return '$_temp0';
  }

  @override
  String get composerSubmissionThreadClosed => '该帖子已关闭，无法继续回复';

  @override
  String get composerCaptchaRequired => '需要验证码，请暂时改用网页发布';

  @override
  String get composerPollInvalid => '投票配置无效，请检查选项与截止时间';

  @override
  String get composerPollOptionCountInvalid => '投票选项数量不合法';

  @override
  String get composerPollFieldsInvalid => '请正确填写投票相关字段';

  @override
  String get composerNetworkTimeout => '网络超时，请稍后重试';

  @override
  String get composerNetworkFailure => '网络异常，请稍后重试';

  @override
  String get composerServerFailure => '服务异常，请稍后重试';

  @override
  String composerUnknownFailure(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'newThread': '发帖失败，请稍后重试',
      'reply': '发送回复失败，请稍后重试',
      'other': '提交失败，请稍后重试',
    });
    return '$_temp0';
  }

  @override
  String composerOutcomeUnknown(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'newThread': '发帖结果无法确认，请先检查版块，避免重复发送',
      'reply': '回复结果无法确认，请先检查帖子，避免重复发送',
      'other': '提交结果无法确认，请先检查目标内容，避免重复发送',
    });
    return '$_temp0';
  }

  @override
  String get postingTitle => '发帖';

  @override
  String postingTitleWithForum(String forumName) {
    return '发帖 — $forumName';
  }

  @override
  String get postingSend => '发布';

  @override
  String get postingSubjectHint => '输入标题';

  @override
  String get postingBodyHint => '请输入正文';

  @override
  String get postingFormLoading => '正在加载发帖表单';

  @override
  String postingFormLoadFailed(String error) {
    return '加载发帖表单失败：$error';
  }

  @override
  String get postingType => '主题分类';

  @override
  String get postingTypeRequired => '主题分类（必选）';

  @override
  String get postingTypeNone => '无分类';

  @override
  String get postingTypeUnselected => '未选择';

  @override
  String get postingTags => '主题标签';

  @override
  String get postingTagsHint => '输入标签，回车或英文逗号确认';

  @override
  String get postingTagDelete => '删除标签';

  @override
  String postingTagsLimit(int maxTags, int maxLength) {
    return '最多 $maxTags 个；单个标签 ≤ $maxLength 字符';
  }

  @override
  String get postingNormalThread => '普通帖';

  @override
  String get postingPoll => '投票';

  @override
  String get postingPollConfig => '投票配置';

  @override
  String get postingThreadKind => '帖子类型';

  @override
  String postingPollConstraints(int min, int max, int maxLength) {
    return '至少 $min 个选项；最多 $max 个，单项 ≤ $maxLength 字符';
  }

  @override
  String postingPollSummary(int count, String mode) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已填 $count 项 / $mode',
      zero: '尚未填写选项 / $mode',
    );
    return '$_temp0';
  }

  @override
  String get postingPollSingle => '单选';

  @override
  String get postingPollMultipleMode => '多选';

  @override
  String postingPollOption(int index) {
    return '选项 $index';
  }

  @override
  String get postingPollAddOption => '添加选项';

  @override
  String get postingPollRemoveOption => '删除选项';

  @override
  String get postingPollMultiple => '允许多选';

  @override
  String postingPollMaxChoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '最多可选 $count 项',
      zero: '不可选择选项',
    );
    return '$_temp0';
  }

  @override
  String get postingPollDeadline => '截止天数';

  @override
  String get postingPollNeverExpires => '不限期';

  @override
  String postingPollDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
      zero: '不限期',
    );
    return '$_temp0';
  }

  @override
  String get postingPollPublicVoters => '公开投票人';

  @override
  String get postingPollPublicVotersDescription => '开启后所有人可看到谁投了哪一项';

  @override
  String get postingPollShowResultsAfterVote => '投票后才显示结果';

  @override
  String get postingAllowNoticeAuthor => '允许通知作者';

  @override
  String get postingDisableBbCode => '关闭 BBCode 解析';

  @override
  String get postingDisableSmiley => '关闭表情解析';

  @override
  String get postingDisableUrl => '关闭 URL 解析';

  @override
  String get postingLeaveTitle => '保存草稿并离开？';

  @override
  String get postingLeaveBody => '当前帖子还没有发送，离开前会保存为草稿。';

  @override
  String get postingSubjectRequired => '请输入标题';

  @override
  String get postingBodyRequired => '请输入正文';

  @override
  String get postingFormStillLoading => '发帖表单还在加载，请稍候再试';

  @override
  String postingSubjectTooLong(int limit) {
    return '标题超出版块上限（最多 $limit 字符）';
  }

  @override
  String postingBodyTooLong(int limit) {
    return '正文超出版块上限（最多 $limit 字符）';
  }

  @override
  String get postingPollMissing => '投票配置缺失，请添加选项';

  @override
  String postingPollTooFewOptions(int limit) {
    return '投票至少需要 $limit 个非空选项';
  }

  @override
  String postingPollOptionTooLong(int limit) {
    return '单个投票选项不能超过 $limit 字符';
  }

  @override
  String postingPollMultipleInvalid(int limit) {
    return '多选投票的最大选择数至少为 $limit';
  }

  @override
  String get postingSubmitSuccess => '发布成功';

  @override
  String postingSubmitSuccessWithDetail(String detail) {
    return '发布成功：$detail';
  }

  @override
  String get replyThreadTitle => '回复帖子';

  @override
  String get replyFloorTitle => '回复楼层';

  @override
  String get replySubmit => '发送';

  @override
  String get replyMessageHint => '输入回复内容';

  @override
  String get replyPreparingQuote => '正在准备楼层引用';

  @override
  String replyPreparationFailed(String error) {
    return '楼层回复引用准备失败：$error';
  }

  @override
  String get replyLeaveTitle => '保存草稿并离开？';

  @override
  String get replyLeaveBody => '当前回复还没有发送，离开前会保存为草稿。';

  @override
  String get replyContentRequired => '请输入回复内容';

  @override
  String get replyReferenceUnavailable => '楼层回复引用准备失败，请重试';

  @override
  String get replySubmitSuccess => '回复成功';

  @override
  String replySubmitSuccessWithDetail(String detail) {
    return '回复成功：$detail';
  }

  @override
  String get composerPrototypeTitle => 'Quill Composer 原型';

  @override
  String get composerPrototypeSourceTitle => '源码微调';

  @override
  String composerPrototypeAttachmentInserted(String aid) {
    return '已插入测试附件 $aid';
  }

  @override
  String composerAttachmentFallback(String aid) {
    return '图片 $aid';
  }

  @override
  String get composerLinkUrlHint => 'https://example.com';

  @override
  String get commonSearch => '搜索';

  @override
  String get commonMenu => '菜单';

  @override
  String get commonPreviousPage => '上一页';

  @override
  String get commonNextPage => '下一页';

  @override
  String get commonNoMore => '没有更多';

  @override
  String commonPage(int page) {
    return '第$page页';
  }

  @override
  String commonPageOf(int page, int total) {
    return '第 $page / $total 页';
  }

  @override
  String get commonJumpToPage => '跳转页码';

  @override
  String commonJumpToPageHint(int total) {
    return '请输入 1 - $total 的页码';
  }

  @override
  String commonJumpToPageInvalid(int total) {
    return '请输入 1 到 $total 之间的整数';
  }

  @override
  String get commonImageLoading => '图片加载中';

  @override
  String get commonNetworkError => '网络连接失败';

  @override
  String get commonTimeoutError => '请求超时';

  @override
  String get commonUnauthorizedError => '登录状态已失效';

  @override
  String get commonServerError => '服务器暂时不可用';

  @override
  String get commonParseError => '内容解析失败';

  @override
  String get commonRequestError => '请求失败';

  @override
  String get authLoginTitle => '登录';

  @override
  String get authUsername => '用户名';

  @override
  String get authUsernameHint => '请输入论坛账号';

  @override
  String get authPassword => '密码';

  @override
  String get authLoginSuccess => '登录成功';

  @override
  String get authCredentialsRequired => '请输入用户名和密码';

  @override
  String get authLoginTimeout => '登录超时，请检查网络后重试';

  @override
  String get authLoginRejected => '账号或密码错误';

  @override
  String authLoginFailed(String error) {
    return '登录失败：$error';
  }

  @override
  String authLoginWelcome(String username) {
    return '欢迎回来，$username';
  }

  @override
  String authWebViewVerificationFailed(String error) {
    return '登录校验失败：$error';
  }

  @override
  String get appUpdateDialogTitle => '发现新版本';

  @override
  String appUpdateDialogBody(
    String appName,
    String latestVersion,
    String installedVersion,
  ) {
    return '$appName v$latestVersion 已发布，当前版本为 v$installedVersion';
  }

  @override
  String get appUpdateDialogPrompt => '是否立即更新？';

  @override
  String get appUpdateDialogReleaseNotes => '更新说明';

  @override
  String get appUpdateDialogIgnore => '忽略';

  @override
  String get appUpdateDialogLater => '关闭';

  @override
  String get appUpdateDialogUpdate => '更新';

  @override
  String get appUpdateCheck => '检查更新';

  @override
  String get appUpdateVersionLoading => '当前版本：读取中';

  @override
  String appUpdateCurrentVersion(String version) {
    return '当前版本：$version';
  }

  @override
  String get appUpdateUpToDate => '已是最新版本';

  @override
  String get appUpdateReleaseNotesEmpty => '当前版本暂无更新日志';

  @override
  String get appUpdateReleaseNotesUnavailable => '更新日志暂不可用';

  @override
  String get appUpdateDownloadNetworkUnavailable => '网络不可用，无法开始下载更新';

  @override
  String get appUpdateDownloadTimeout => '更新检查超时，请稍后重试';

  @override
  String get appUpdateDownloadInvalid => '当前更新信息无效，请稍后重试';

  @override
  String get appUpdateDownloadInProgress => '更新下载正在进行中，请稍候';

  @override
  String get appUpdateDownloadFailed => '无法开始更新下载，请稍后重试';

  @override
  String get appUpdateCheckNetworkUnavailable => '网络不可用，检查更新失败';

  @override
  String get appUpdateCheckTimeout => '检查更新超时，请稍后重试';

  @override
  String get appUpdateCheckRateLimited => '检查更新过于频繁，请稍后重试';

  @override
  String get appUpdateInstalledVersionUnavailable => '无法读取当前应用版本';

  @override
  String get appUpdateCheckFailed => '检查更新失败，请稍后重试';

  @override
  String get appUpdateInvalidUrl => '更新下载地址无效，请稍后重试';

  @override
  String get appUpdateBrowserUnavailable => '无法打开下载链接，请确认设备已安装浏览器';

  @override
  String get appUpdateOpenUrlFailed => '打开下载链接失败，请稍后重试';

  @override
  String get appUpdateLaunchFailed => '打开更新下载链接失败，请稍后重试';

  @override
  String get searchTitle => '搜索';

  @override
  String get searchInputHint => '输入关键词';

  @override
  String get searchLoadMore => '查看更多';

  @override
  String searchRetryAfter(int seconds) {
    return '请 $seconds 秒后重试';
  }

  @override
  String get searchNoResults => '未找到结果';

  @override
  String searchFailed(String error) {
    return '搜索失败：$error';
  }

  @override
  String searchLoadMoreFailed(String error) {
    return '加载更多失败：$error';
  }

  @override
  String get searchForumFallback => '论坛搜索';

  @override
  String searchQueueWaiting(String subject, String seconds) {
    return '$subject 正在等待搜索，预计 $seconds 秒';
  }

  @override
  String searchResultTid(String tid) {
    return 'TID：$tid';
  }

  @override
  String get tagTitleFallback => '标签';

  @override
  String tagLoadFailed(String error) {
    return '标签页加载失败：$error';
  }

  @override
  String tagRelatedThreads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个相关帖子',
      zero: '暂无相关帖子',
    );
    return '$_temp0';
  }

  @override
  String tagReplies(int count) {
    return '回复 $count';
  }

  @override
  String tagViews(int count) {
    return '查看 $count';
  }

  @override
  String tagLastPost(String value) {
    return '最后发表 $value';
  }

  @override
  String get tagMore => '更多';

  @override
  String get tagEmpty => '暂无相关帖子';

  @override
  String get profileMyContent => '我的内容';

  @override
  String get profileUserContent => '发表的内容';

  @override
  String get profileAccountTools => '账号与工具';

  @override
  String get profileCreditOverview => '积分与资产';

  @override
  String get profileMyReplies => '我的回复';

  @override
  String get profileLoginToInteract => '登录后发私信或加好友';

  @override
  String get profileOnline => '在线';

  @override
  String profileUid(String uid) {
    return 'UID $uid';
  }

  @override
  String get profileCopyUid => '复制 UID';

  @override
  String get profileUidCopied => 'UID 已复制';

  @override
  String get profileSendMessage => '发私信';

  @override
  String get profileAddFriend => '加好友';

  @override
  String get profileRemoveFriend => '解除好友';

  @override
  String get profileFriendRequest => '申请好友';

  @override
  String get profileFriendApprove => '接受好友申请';

  @override
  String get profileFriendRemove => '解除好友关系';

  @override
  String get profileFriendNote => '验证消息';

  @override
  String get profileFriendNoteHint => '向对方介绍一下自己（可选）';

  @override
  String get profileFriendGroup => '好友分组';

  @override
  String get profileFriendRequestExplanation => '发送申请后，等待对方确认。';

  @override
  String get profileFriendApproveExplanation => '确认接受这位用户的好友申请。';

  @override
  String get profileFriendRemoveExplanation => '解除后，你们将不再是好友。';

  @override
  String get profileFriendOperationUnknown => '操作结果暂未确认，请关闭并核对好友状态后再操作';

  @override
  String get profileFriendRequestSent => '好友申请已发送，等待对方确认';

  @override
  String get profileFriendApproved => '已接受申请，你们现在是好友了';

  @override
  String get profileFriendRemoved => '已解除好友关系';

  @override
  String get profileTitle => '个人资料';

  @override
  String get profileMyTitle => '我的资料';

  @override
  String profileUserTitle(String username) {
    return '$username的资料';
  }

  @override
  String get profileHome => '首页';

  @override
  String get profileLoginRequired => '请先登录后查看个人资料';

  @override
  String get profileMyBlogs => '我的日志';

  @override
  String get profileMessages => '消息提醒';

  @override
  String get profileMyThreads => '我的主题';

  @override
  String get profileMyThreadsTitle => '我的主题';

  @override
  String get profileUserThreadsTitle => 'Ta 的主题';

  @override
  String get profileUserThreadsLoginRequired => '登录后查看主题和回复';

  @override
  String get profileMyThreadsTab => '主题';

  @override
  String get profileMyRepliesTab => '回复';

  @override
  String get profileNoThreads => '暂无主题';

  @override
  String get profileNoReplies => '暂无回复';

  @override
  String get profileThreadsLoginRequired => '登录后查看我的主题和回复';

  @override
  String get profileThreadsReadFailed => '主题和回复加载失败';

  @override
  String profileThreadViews(int count) {
    return '浏览 $count';
  }

  @override
  String profileThreadReplies(int count) {
    return '回复 $count';
  }

  @override
  String get profileForumFavorites => '论坛收藏';

  @override
  String get profileFriends => '好友';

  @override
  String get profileSettings => '资料设置';

  @override
  String get profileCreditHistory => '积分明细';

  @override
  String get profileNoAdditionalDetails => '暂无其他资料';

  @override
  String get profileSignature => '个人签名';

  @override
  String get profileDetails => '个人资料';

  @override
  String get profileLoading => '正在读取资料';

  @override
  String profileLoadFailed(String error) {
    return '资料加载失败：$error';
  }

  @override
  String get forumWebViewAccountChanged => '账号已变更，请关闭此页面后重新打开';

  @override
  String get profileBlogOpenWeb => '在网页中打开';

  @override
  String get profileBlogWebInputNotice => '当前输入不会自动带入网页。你可以取消并先复制内容，再打开网页继续操作。';

  @override
  String get profileBlogReadPasswordRequired => '这篇日志需要密码，可在网页中输入后阅读';

  @override
  String get profileBlogPrivate => '作者限制了这篇日志的访问范围';

  @override
  String get profileBlogUnavailable => '日志暂时无法访问，可能已删除、尚未审核或没有查看权限';

  @override
  String get profileOpenForumPage => '打开论坛资料页';

  @override
  String get profileBlogTitle => '日志';

  @override
  String get profileBlogWrite => '写日志';

  @override
  String get profileBlogEmpty => '还没有相关的日志';

  @override
  String get profileBlogFriends => '好友的日志';

  @override
  String get profileBlogMine => '我的日志';

  @override
  String get profileBlogExplore => '随便看看';

  @override
  String get profileBlogLatest => '最新发表的日志';

  @override
  String get profileBlogRecommended => '推荐阅读的日志';

  @override
  String get profileBlogLatestShort => '最新';

  @override
  String get profileBlogRecommendedShort => '推荐';

  @override
  String get profileBlogComments => '日志评论';

  @override
  String get profileBlogCommentsEmpty => '暂无评论';

  @override
  String get profileBlogAllCategories => '全部分类';

  @override
  String get profileBlogAllComments => '全部评论';

  @override
  String get profileBlogMoreComments => '更多评论';

  @override
  String get profileBlogLoadingList => '正在读取日志…';

  @override
  String get profileBlogLoadingBody => '正在读取正文…';

  @override
  String get profileBlogLoadingPage => '正在读取该页…';

  @override
  String profileBlogRetryPage(int page) {
    return '重试第 $page 页';
  }

  @override
  String get profileBlogLoadingComments => '正在读取评论…';

  @override
  String get profileBlogRetryComments => '评论加载失败，重试';

  @override
  String get profileBlogReplyComment => '回复评论';

  @override
  String get profileBlogEditComment => '编辑评论';

  @override
  String get profileBlogDeleteComment => '删除评论';

  @override
  String get profileBlogDeleteCommentBody => '确定删除这条评论吗？删除后无法恢复。';

  @override
  String get profileBlogCommentInputRequired => '请填写评论内容';

  @override
  String get profileBlogCommentTooShort => '评论内容太短，请补充后再提交';

  @override
  String get profileBlogCommentSubmitted => '评论已提交；如需审核，显示可能延迟';

  @override
  String get profileBlogCommentSaved => '评论已保存';

  @override
  String get profileBlogCommentDeleted => '评论已删除';

  @override
  String get profileBlogCommentContent => '评论内容';

  @override
  String profileBlogCommentReplyTo(String author) {
    return '回复 $author';
  }

  @override
  String profileBlogCommentSmileyLabel(int index) {
    return '表情 $index';
  }

  @override
  String get profileBlogSubmitComment => '发布';

  @override
  String get profileBlogPreparingComment => '正在准备评论…';

  @override
  String get profileBlogSubmittingComment => '正在提交…';

  @override
  String get profileBlogCommentSessionChanged => '账号已变更，请返回日志后重新操作';

  @override
  String get profileBlogCommentOutcomeUnknown =>
      '无法确认这次操作是否成功，请先返回日志核对。为避免重复提交，本页不会再次发送；输入内容可以复制';

  @override
  String get profileBlogLeaveCommentTitle => '离开评论页面？';

  @override
  String get profileBlogLeaveCommentBody => '尚未提交的修改会丢失，不会保存为草稿。';

  @override
  String get profileBlogLeavePendingCommentBody =>
      '操作可能已送达服务器，离开不会撤回。请返回日志核对后再操作，避免重复提交。';

  @override
  String get profileBlogComment => '评论';

  @override
  String get profileBlogReply => '回复日志';

  @override
  String profileBlogViews(int count) {
    return '浏览 $count';
  }

  @override
  String profileBlogCommentCount(int count) {
    return '评论 $count';
  }

  @override
  String profileBlogLoadFailed(String error) {
    return '日志加载失败：$error';
  }

  @override
  String get profileMessageCenterTitle => '消息提醒';

  @override
  String profileNotificationsTab(int count) {
    return '提醒 $count';
  }

  @override
  String profileMessagesTab(int count) {
    return '消息 $count';
  }

  @override
  String get profileNoNotifications => '暂无提醒';

  @override
  String get profileSystemNotification => '系统提醒';

  @override
  String get profileNoMessages => '暂无消息';

  @override
  String get profilePrivateMessage => '私信';

  @override
  String profileMessageTo(String name) {
    return '发给 $name';
  }

  @override
  String get profileNewBadge => '新';

  @override
  String profileMessagesLoadFailed(String error) {
    return '消息加载失败：$error';
  }

  @override
  String get threadPrototypeTitle => 'HTML 正文渲染原型';

  @override
  String threadPrototypeLoadFailed(String error) {
    return '样例加载失败：$error';
  }

  @override
  String get threadPrototypeEmptyResult => '样例加载失败：结果为空';

  @override
  String threadPrototypeMissingAsset(String sourcePath, String assetPath) {
    return '本地样例未找到，请从 $sourcePath 复制到 $assetPath';
  }

  @override
  String threadPrototypeLink(String url) {
    return '链接：$url';
  }

  @override
  String get threadPrototypeThemeLight => '浅色';

  @override
  String get threadPrototypeThemeDark => '深色';

  @override
  String threadPrototypeJitterCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已复制 $count 条抖动日志',
      zero: '未复制抖动日志',
    );
    return '$_temp0';
  }

  @override
  String threadPrototypeImageOpened(int postNumber, int index) {
    return '$postNumber# 图片：$index';
  }

  @override
  String get threadPrototypeActionUnsupported => '原型页暂不执行该帖子操作';

  @override
  String get threadPrototypeJitterTitle => '记录抖动日志';

  @override
  String get threadPrototypeJitterRecording => '记录中，关闭后复制日志';

  @override
  String threadPrototypeJitterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已记录 $count 条',
      zero: '尚未记录',
    );
    return '$_temp0';
  }

  @override
  String get threadPrototypeCopyLog => '复制日志';

  @override
  String get threadPrototypeThreadSummarySemantics => 'HTML 原型帖子样例摘要';

  @override
  String get threadPrototypeSummarySemantics => 'HTML 原型样例摘要';

  @override
  String threadPrototypeSample(String sample) {
    return '样例：$sample';
  }

  @override
  String threadPrototypeThread(String subject) {
    return '帖子：$subject';
  }

  @override
  String threadPrototypePage(int page, String total) {
    return '页码：$page/$total';
  }

  @override
  String threadPrototypePosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '楼层：$count 个',
      zero: '楼层：0 个',
    );
    return '$_temp0';
  }

  @override
  String threadPrototypeConversionMode(String mode) {
    return '转换模式：$mode';
  }

  @override
  String threadPrototypeConverter(String converterId) {
    return '转换器：$converterId';
  }

  @override
  String threadPrototypeConvertedNodes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '转换文本节点：$count 个',
      zero: '转换文本节点：0 个',
    );
    return '$_temp0';
  }

  @override
  String threadPrototypePreviewTheme(String theme) {
    return '预览主题：$theme';
  }

  @override
  String threadPrototypeTypography(int fontScale, String lineHeight) {
    return '字号 $fontScale% / 间隔 $lineHeight×';
  }

  @override
  String threadPrototypeThemeAdaptation(String authorFontMode) {
    String _temp0 = intl.Intl.selectLogic(authorFontMode, {
      'preserved': '主题适配：始终启用 / 作者字号保留',
      'unified': '主题适配：始终启用 / 作者字号统一',
      'other': '主题适配：始终启用',
    });
    return '$_temp0';
  }

  @override
  String threadPrototypeRawHtmlLength(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '原 HTML：$count 字符',
      zero: '原 HTML：0 字符',
    );
    return '$_temp0';
  }

  @override
  String threadPrototypeFragmentLength(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正文 fragment：$count 字符',
      zero: '正文 fragment：0 字符',
    );
    return '$_temp0';
  }

  @override
  String threadPrototypeAdaptedColors(
    int remappedForeground,
    int explicitForeground,
    int remappedBackground,
    int explicitBackground,
  ) {
    return '适配前景：$remappedForeground/$explicitForeground · 适配背景：$remappedBackground/$explicitBackground';
  }

  @override
  String threadPrototypeAdaptationFallbacks(
    int semanticFallback,
    int unsupported,
    int concealed,
  ) {
    return '语义回退：$semanticFallback · 不支持：$unsupported · 隐藏：$concealed';
  }

  @override
  String threadPrototypeMinimumContrast(String value) {
    return '最低可见对比度：$value';
  }

  @override
  String get postEditTitle => '编辑帖子';

  @override
  String get postEditMessageHint => '帖子内容';

  @override
  String get postEditSave => '保存';

  @override
  String get postEditSwitchToNative => '返回原生编辑';

  @override
  String get postEditConflictTitle => '服务器内容已变化';

  @override
  String get postEditConflictBody => '网页编辑或其他设备已经修改了这条帖子，请选择要保留的版本';

  @override
  String get postEditUseServer => '使用服务器版本';

  @override
  String get postEditKeepLocal => '保留本地版本';

  @override
  String get postEditVerificationFailed => '无法确认网页编辑后的服务器状态，原生保存暂不可用';

  @override
  String get postEditNativeSubmitUnavailable => '原生保存将在后续版本开放';

  @override
  String get postEditManageImages => '管理图片';

  @override
  String get postEditNoImages => '当前编辑没有图片';

  @override
  String get postEditDeleteImage => '删除图片';

  @override
  String get postEditDeleteImageTitle => '删除这张图片？';

  @override
  String get postEditDeleteImageBody => '这会删除服务器上的图片，但不会删除正文中的图片代码。';

  @override
  String get postEditDeleteImageConfirm => '确认删除';

  @override
  String get postEditDeleteImageFailed => '图片删除未成功，图片仍保留';

  @override
  String get postEditDeleteImageUnconfirmed => '无法确认图片删除状态，请稍后重试';

  @override
  String get postEditAttachmentDeleting => '正在删除图片';

  @override
  String get postEditDeletedImageReferenceWarning => '正文仍包含已删除图片代码';

  @override
  String get postEditSubmitInProgress => '正在保存帖子内容…';

  @override
  String get postEditDanglingAttachmentTitle => '正文包含无法确认的图片引用';

  @override
  String get postEditDanglingAttachmentBody =>
      '部分图片引用无法关联到当前可用附件，仍要继续保存吗？正文不会被自动修改。';

  @override
  String get postEditDanglingAttachmentConfirm => '继续保存';

  @override
  String get postEditPartialSuccess => '正文已保存，但部分新图片未能确认关联，请检查后再试';

  @override
  String get postEditSubmitUnconfirmed => '保存结果未确认，已暂时停用原生保存。请重新验证服务器版本';

  @override
  String get postEditRetryVerification => '重新验证';

  @override
  String get postEditFormExpired => '编辑表单已过期，正在重新获取后重试一次';

  @override
  String get postEditPermissionDenied => '没有权限保存此帖子';

  @override
  String get postEditAuthenticationRequired => '登录状态已失效，请重新登录后再试';

  @override
  String get postEditSubmitFailed => '帖子保存失败，当前内容已保留';

  @override
  String postEditLoadFailed(String error) {
    return '读取帖子编辑表单失败：$error';
  }

  @override
  String get postEditServerVersion => '服务器版本';

  @override
  String get postEditLocalVersion => '本地版本';

  @override
  String get profileBlogEdit => '编辑日志';

  @override
  String get profileBlogDelete => '删除日志';

  @override
  String get profileBlogPin => '置顶日志';

  @override
  String get profileBlogUnpin => '取消置顶';

  @override
  String get profileBlogDeleteBody => '删除后将无法恢复这篇日志及其评论。请确认是否继续。';

  @override
  String get profileBlogPinBody => '将这篇日志置顶到作者的日志列表。';

  @override
  String get profileBlogUnpinBody => '取消这篇日志在作者日志列表中的置顶。';

  @override
  String get profileBlogPreparingAction => '正在读取确认信息…';

  @override
  String get profileBlogSubmittingAction => '正在提交，离开不会撤回操作。离开后请刷新日志核对结果';

  @override
  String get profileBlogActionOutcomeUnknown => '暂时无法确认操作结果。请返回并刷新日志核对，避免重复提交';

  @override
  String get profileBlogBody => '正文';

  @override
  String get profileBlogImageUploadUnknown => '无法确认图片是否上传成功，已停止本次上传。请在网页相册中核实';

  @override
  String get profileBlogStartWriting => '写下想记录的事…';

  @override
  String get profileBlogPublishSettings => '发布设置';

  @override
  String get profileBlogSubject => '标题';

  @override
  String get profileBlogSiteCategory => '站点分类';

  @override
  String get profileBlogPersonalCategory => '个人分类';

  @override
  String get profileBlogNewCategoryName => '新分类名称';

  @override
  String get profileBlogNewCategoryNameRequired => '请填写新分类名称';

  @override
  String get profileBlogTags => '标签';

  @override
  String get profileBlogPublishFeed => '发布到动态';

  @override
  String profileBlogAccessPolicy(String value) {
    return '访问范围：$value';
  }

  @override
  String get profileBlogCommentsAllowed => '允许评论';

  @override
  String get profileBlogCommentsClosed => '不允许评论';

  @override
  String get profileBlogAccessScope => '访问范围';

  @override
  String get profileBlogPassword => '访问密码';

  @override
  String get profileBlogKeepPassword => '留空保留原密码';

  @override
  String get profileBlogPasswordRequired => '请设置访问密码';

  @override
  String get profileBlogTargetNames => '指定好友';

  @override
  String get profileBlogTargetNamesHint => '填写用户名，用空格或换行分隔。';

  @override
  String get profileBlogTargetNamesRequired => '请填写至少一个用户名';

  @override
  String get profileBlogVisibilityUnavailable => '当前访问范围不可用，请重新选择';

  @override
  String get profileBlogCommentsUnavailable => '当前无法更改评论设置，请重新进入编辑';

  @override
  String get profileBlogNoCategory => '未分类';

  @override
  String get profileBlogNewCategory => '新建个人分类';

  @override
  String get profileBlogChooseCategory => '请选择分类';

  @override
  String profileBlogServerCategories(String site, String personal) {
    return '站点分类：$site\n个人分类：$personal';
  }

  @override
  String profileBlogServerTags(String tags) {
    return '标签：$tags';
  }

  @override
  String get profileBlogVisibilityPublic => '公开';

  @override
  String get profileBlogVisibilityFriends => '好友可见';

  @override
  String get profileBlogVisibilitySelected => '指定好友可见';

  @override
  String get profileBlogVisibilityPrivate => '仅自己可见';

  @override
  String get profileBlogVisibilityPassword => '密码保护';

  @override
  String get profileBlogBackToEditor => '返回编辑';

  @override
  String get profileBlogPublish => '发布日志';

  @override
  String get profileBlogPreparingEditor => '正在读取编辑表单…';

  @override
  String get profileBlogSubmittingEditor => '正在保存日志…';

  @override
  String get profileBlogEditorOutcomeUnknown =>
      '暂时无法确认是否保存成功。请返回核对，避免重复提交。当前输入可以复制';

  @override
  String get profileBlogLeaveEditorTitle => '离开编辑？';

  @override
  String get profileBlogLeaveEditorBody => '当前修改不会保留，确定离开吗？';

  @override
  String get profileBlogLeavePendingEditor =>
      '请求可能已经送达，离开不会撤回。当前输入不会保留，返回后请先检查日志。';

  @override
  String get profileBlogServerChanged =>
      '服务器上的日志内容或设置已变化。请查看服务器版本，再选择保留修改或采用新版本';

  @override
  String get profileBlogUseServer => '采用服务器版本';

  @override
  String get profileBlogKeepLocal => '保留我的修改';

  @override
  String get profileBlogSubjectRequired => '请填写标题';

  @override
  String get profileBlogBodyRequired => '请填写正文';

  @override
  String get profileBlogSiteCategoryRequired => '请选择站点分类';

  @override
  String get profileBlogCategoryUnavailable => '所选分类已不可用，请重新选择';

  @override
  String get profileBlogNewCategoryUnavailable => '当前无法创建个人分类，请选择已有分类';

  @override
  String get profileBlogCategoryConflict => '请选择已有分类或新建分类，不能同时使用';

  @override
  String get profileBlogFeedUnavailable => '当前无法发布动态，请关闭此选项后重试';

  @override
  String get profileBlogDraftLoadFailed => '草稿加载失败，已有内容未被覆盖。请重试或重置草稿';

  @override
  String get profileBlogDraftSaveFailed => '草稿保存失败，请重试后再离开';

  @override
  String get profileBlogDraftPasswordRestored => '已恢复日志草稿，请重新输入访问密码';

  @override
  String get profileBlogDraftPending => '上次发布结果尚未确认。请先检查我的日志，避免重复发布';

  @override
  String get profileBlogDraftResume => '确认未发布，继续编辑';

  @override
  String get profileBlogDraftResumeConfirm => '请确认已检查我的日志，且上次内容尚未发布。继续后可再次提交。';

  @override
  String get profileBlogDraftImagesChecking => '正在校验草稿图片…';

  @override
  String get profileBlogDraftImagesUnavailable =>
      '部分草稿图片未能确认可用。请重试校验，或移除并替换这些图片后发布';

  @override
  String moreStorageBlogDraft(int count) {
    return '日志草稿（$count）';
  }

  @override
  String get profileBlogDraftSettingsChanged =>
      '分类或发布权限已变化，请调整发布设置。已保留你的内容和原有选择';

  @override
  String get profileBlogDraftCleanupFailed =>
      '日志已发布，但本地草稿清理失败。再次打开时请先检查“我的日志”，避免重复发布';

  @override
  String get composerReadAccess => '阅读权限';

  @override
  String get composerReadAccessUnlimited => '不限';

  @override
  String get composerReadAccessHighest => '最高权限';

  @override
  String get composerReadAccessUnavailable => '当前无法修改阅读权限';

  @override
  String get composerReadAccessUnknown => '当前权限未确认';

  @override
  String get composerReadAccessInvalid => '原阅读权限已不可选，请重新选择';

  @override
  String composerReadAccessLevel(int value) {
    return '阅读权限 $value';
  }

  @override
  String composerReadAccessKeep(int value) {
    return '保留当前权限（$value）';
  }

  @override
  String composerReadAccessAdjusted(int requested, int actual) {
    return '已保存，但阅读权限由 $requested 调整为 $actual，请检查帖子设置';
  }

  @override
  String composerReadAccessUnverified(int value) {
    return '已保存，但暂时无法确认阅读权限是否为 $value，请检查帖子设置';
  }

  @override
  String postingPollMinimumOptions(int count) {
    return '至少填写 $count 个选项';
  }

  @override
  String postingPollMaximumOptions(int count) {
    return '最多 $count 个选项';
  }

  @override
  String postingPollMaximumOptionLength(int count) {
    return '每个选项最多 $count 个字符';
  }

  @override
  String postingPollTooManyOptions(int count) {
    return '投票选项超过 $count 个，请调整后再发布';
  }

  @override
  String get comicPostCommentUnavailable => '当前无法点评';

  @override
  String get threadPostLocationFailedTitle => '无法定位楼层';

  @override
  String get threadPostTargetUnconfirmed => '无法确认目标楼层。你可以重试，或打开主题首页';

  @override
  String get threadPostLocationNetworkFailed => '读取目标楼层失败，请检查网络后重试';

  @override
  String get threadPostOpenHome => '打开主题首页';

  @override
  String get dailyAutoSignInToggle => '自动签到';

  @override
  String get dailyAutoSignInDescription =>
      '每次启动应用后自动核验签到状态，符合条件时尝试签到；切回前台不会重复触发。';

  @override
  String get dailyAutoSignInSaving => '正在保存自动签到设置…';

  @override
  String get dailyAutoSignInStorageUnavailable =>
      '无法安全读取或保存签到记录，当前不能提交签到。请稍后重试';

  @override
  String get profileMyFriendsTitle => '我的好友';

  @override
  String get profileFriendsTab => '好友';

  @override
  String get profileFriendsOnlineTab => '在线会员';

  @override
  String get profileFriendsVisitorsTab => '最近访客';

  @override
  String get profileFriendsFootprintsTab => '我的足迹';

  @override
  String get profileFriendsLoginRequired => '请先登录后查看我的好友';

  @override
  String get profileFriendsEmpty => '暂无好友';

  @override
  String get profileFriendsOnlineEmpty => '暂无在线会员';

  @override
  String get profileFriendsVisitorsEmpty => '暂无最近访客';

  @override
  String get profileFriendsFootprintsEmpty => '暂无访问足迹';

  @override
  String get profileFriendsLoadFailed => '好友列表暂时无法加载，请稍后重试';

  @override
  String get profileFriendsAnonymous => '匿名访客';

  @override
  String get profileFriendsOnlineStatus => '在线';

  @override
  String profileFriendsVisitedAt(String time) {
    return '访问于 $time';
  }

  @override
  String get profileFriendsRemove => '删除好友';

  @override
  String get profileFriendRemoveTitle => '确认删除好友？';

  @override
  String profileFriendRemoveBody(String username) {
    return '删除 $username 后，对方将从你的好友列表中移除。';
  }

  @override
  String get profileFriendsRemoved => '好友已删除';

  @override
  String get profileFriendRemovalUnknown => '删除结果无法确认，请刷新好友列表核对后再操作';

  @override
  String get profileFriendRemovalVerify => '刷新核对';

  @override
  String get profileFriendRemoving => '正在删除…';

  @override
  String get forumThreadBadgeClosed => '关闭';

  @override
  String get forumThreadBadgePoll => '投票';

  @override
  String get forumThreadBadgeTrade => '商品';

  @override
  String get forumThreadBadgeReward => '悬赏';

  @override
  String get forumThreadBadgeActivity => '活动';

  @override
  String get forumThreadBadgeDebate => '辩论';

  @override
  String get forumThreadBadgeImage => '图';

  @override
  String get forumThreadBadgeSticky => '置顶';

  @override
  String get forumThreadBadgeDigest => '精华';

  @override
  String get fontSelectorTitle => '字体';

  @override
  String get fontSelectorCustomFont => '自定义字体';

  @override
  String get novelCustomFont => '自定义字体';

  @override
  String get fontSelectorImport => '导入字体';

  @override
  String get fontSelectorSystemDefault => '系统默认';

  @override
  String get fontSelectorPreview => '预览';

  @override
  String get fontSelectorSample => '正文字体预览';

  @override
  String get fontSelectorGlyphSample => '简体中文 · 繁體中文 · Aa 0123';

  @override
  String get fontSelectorLoading => '正在读取字体…';

  @override
  String get fontSelectorUnsupportedFormat => '请选择 TTF 或 OTF 字体文件';

  @override
  String get fontSelectorInvalidFont => '字体文件损坏或无法识别';

  @override
  String get fontSelectorTooLarge => '字体文件过大，请选择较小的文件';

  @override
  String get fontSelectorNotFound => '字体文件已不存在，请重新选择字体';

  @override
  String get fontSelectorStorageFailure => '字体操作失败，请重试';

  @override
  String get fontSelectorCorruptLibrary => '字体列表无法读取，请重试';

  @override
  String get fontSelectorUnsupportedLibraryVersion => '字体库版本暂不支持，请更新应用';

  @override
  String get fontSelectorLoadFailed => '字体无法加载，请选择其他字体';

  @override
  String get fontSelectorWeight => '字重';

  @override
  String get fontSelectorWeightReset => '恢复默认';

  @override
  String get librarySelectionActionParse => '解析';

  @override
  String librarySelectionParseQueued(int enqueued, int existing, int failed) {
    return '新增 $enqueued 项，已在队列 $existing 项，未能加入 $failed 项';
  }

  @override
  String get threadFavoriteParseQueued => '收藏成功，已加入解析队列';

  @override
  String get threadFavoriteParseQueueFailed => '收藏成功，但未能加入解析队列，可在收藏页手动解析';

  @override
  String get libraryChapterSearchHint => '搜索章节标题或章号';

  @override
  String libraryChapterSearchCount(int count) {
    return '$count 章';
  }

  @override
  String get libraryChapterLocateFirst => '定位第一章';

  @override
  String get libraryChapterLocateLast => '定位最后一章';

  @override
  String get libraryChapterLocateCurrent => '定位当前章';

  @override
  String get moreThemeDynamic => '跟随系统';

  @override
  String get moreThemeDynamicDescription =>
      '使用系统动态配色，安卓 12 及以上支持。不可用时沿用上次选择的预设。';

  @override
  String moreThemeDynamicUnavailable(String family) {
    return '系统动态配色当前不可用，正在使用「$family」。';
  }

  @override
  String get layoutExpandDetail => '展开详情';

  @override
  String get layoutRestorePanes => '恢复双栏';

  @override
  String get appNavigationBookshelf => '书架';

  @override
  String get appNavigationMy => '我的';

  @override
  String get moreSectionContent => '内容';

  @override
  String get moreSectionManagement => '管理';

  @override
  String get moreSectionSettings => '设置';

  @override
  String get moreNavigationGroupingDescription =>
      '漫画和小说合并为“书架”，位置由顺序中第一个可见书架入口决定；记录和日志列在“我的”中。隐藏设置继续作用于对应入口。';

  @override
  String get readerCatalog => '目录';

  @override
  String get readerBookmarks => '书签';

  @override
  String get readerBookmarksEmpty => '还没有书签章节';

  @override
  String get appPrismClearSearch => '清除搜索';

  @override
  String get appPrismNoSearchResults => '没有找到匹配结果';

  @override
  String get appPrismSelect => '选择';

  @override
  String get appPrismShowLess => '收起';

  @override
  String get appPrismShowMore => '展开更多';

  @override
  String get appPrismHidePassword => '隐藏密码';

  @override
  String get appPrismShowPassword => '显示密码';

  @override
  String get appPrismSort => '排序';

  @override
  String get appPrismSubmit => '提交';

  @override
  String get appPrismDialog => '对话框';

  @override
  String get appearanceTitle => '外观';

  @override
  String get appearanceThemeModeSectionTitle => '主题模式';

  @override
  String get appearancePreviewSemanticsLabel => '外观预览';

  @override
  String get appearancePreviewCaption => '预览随当前设置即时更新';

  @override
  String get appearanceDynamicColorLabel => '跟随系统动态色';

  @override
  String get appearanceLensFollowTitle => '透镜跟随方式';

  @override
  String get appearanceLensFollowPressDescription =>
      '按下即跟随：透镜先移动到按下的入口，再从按压点继续跟手。';

  @override
  String get appearanceLensFromSelectionDescription =>
      '从当前入口拖动：透镜停在当前选中项，从该项按相对位移跟手。';

  @override
  String get appearanceManageBarEntry => '管理底栏入口';

  @override
  String get appearanceResetAction => '恢复默认外观';

  @override
  String get appearanceResetConfirmTitle => '恢复默认外观';

  @override
  String get appearanceResetConfirmBody =>
      '将重置主题、配色、明暗、玻璃、底栏样式、滑动和透镜跟随方式；语言、墨水屏设置与账号数据保持不变。';

  @override
  String get appearanceResetConfirmAction => '恢复';

  @override
  String get appearanceResetDone => '已恢复默认外观';

  @override
  String appearanceResetFailed(String error) {
    return '恢复默认外观失败：$error';
  }

  @override
  String get settingsSearchTooltip => '搜索设置';

  @override
  String get settingsSearchHint => '搜索设置';

  @override
  String get settingsSearchRecommendedTitle => '常用设置';

  @override
  String get settingsSearchNoResults => '没有找到匹配的设置';

  @override
  String get settingsSearchNoResultsHint => '试试主题、外观、玻璃、底栏、缓存、更新或黑名单';

  @override
  String get settingsSearchSummaryAppearanceNavigation => '外观入口与底栏入口管理';

  @override
  String get settingsSearchKeywordsAppearanceNavigation => '设置主页、外观、导航管理、分组';

  @override
  String get settingsSearchSummaryAppearance => '主题模式、配色、玻璃、导航与底栏、语言';

  @override
  String get settingsSearchKeywordsAppearance =>
      '主题、外观、浅色、深色、玻璃、底栏、透镜、配色、动态色、语言、简繁';

  @override
  String get settingsSearchSummaryNavigationManagement => '底栏入口排序、显隐与启动页';

  @override
  String get settingsSearchKeywordsNavigationManagement => '底栏、入口、排序、显隐、启动页、导航';

  @override
  String get settingsSearchSummaryBrowsingPosts => '内容屏蔽、帖子评分折叠与悬浮操作';

  @override
  String get settingsSearchKeywordsBrowsingPosts => '设置主页、浏览、帖子、屏蔽、评分、折叠、分组';

  @override
  String get settingsSearchSummaryContentFilter => '黑名单作者、关键词屏蔽、屏蔽帖子与过滤规则';

  @override
  String get settingsSearchKeywordsContentFilter => '黑名单、关键词、屏蔽、过滤、隐藏、帖子、用户';

  @override
  String get settingsSearchSummaryThreadControls => '帖子悬浮按钮的触区、导航与滚动';

  @override
  String get settingsSearchKeywordsThreadControls => '帖子、悬浮、控件、触区、手势、滚动、导航';

  @override
  String get settingsSearchSummaryStorageAbout => '数据与存储、关于与更新检查';

  @override
  String get settingsSearchKeywordsStorageAbout => '设置主页、存储、数据、关于、更新、分组';

  @override
  String get settingsSearchSummaryDataStorage => '缓存、下载与本地数据管理';

  @override
  String get settingsSearchKeywordsDataStorage => '缓存、存储、数据、清理、下载、占用';

  @override
  String get settingsSearchSummaryAbout => '版本、更新检查与开源信息';

  @override
  String get settingsSearchKeywordsAbout => '关于、版本、更新、检查更新、开源、许可证';

  @override
  String get settingsSearchSummaryDebug => '调试构建中的预览与渲染工具';

  @override
  String get settingsSearchKeywordsDebug => '调试、开发、预览、渲染、工具';

  @override
  String get settingsSearchSummaryThemeMode => '跟随系统、浅色或深色';

  @override
  String get settingsSearchKeywordsThemeMode => '主题、模式、浅色、深色、暗色、明暗、跟随系统';

  @override
  String get settingsSearchSummaryColorTheme => '暖纸、月白、绛紫与系统动态色';

  @override
  String get settingsSearchKeywordsColorTheme => '配色、颜色、主题色、暖纸、月白、绛紫、动态色、取色';

  @override
  String get settingsSearchSummaryGlass => '关闭、标准或增强的玻璃质感';

  @override
  String get settingsSearchKeywordsGlass => '玻璃、材质、透明、模糊、毛玻璃、质感';

  @override
  String get settingsSearchSummaryNavigation => '底栏样式、滑动切换、透镜跟随与入口管理';

  @override
  String get settingsSearchKeywordsNavigation => '底栏、导航、沉浸式、旧式、滑动、透镜、跟随、入口';

  @override
  String get settingsSearchSummaryLanguage => '保持原状、繁转简与简转繁（同步切换界面与正文）';

  @override
  String get settingsSearchKeywordsLanguage =>
      '简繁转换、繁转简、简转繁、保持原状、语言、中文、简体、繁体、简繁、跟随系统';

  @override
  String get settingsSearchSummaryReset => '恢复默认主题、配色、玻璃与导航设置';

  @override
  String get settingsSearchKeywordsReset => '恢复、默认、重置、还原';

  @override
  String get settingsSectionAppearanceNavigation => '外观与导航';

  @override
  String get settingsSectionBrowsingPosts => '浏览与帖子';

  @override
  String get settingsSectionStorageAbout => '存储与关于';

  @override
  String get settingsSectionDebug => '调试';

  @override
  String get threadControlsGroupDisplay => '显示';

  @override
  String get threadControlsGroupNavigation => '导航';

  @override
  String get threadControlsGroupScrolling => '滚动';

  @override
  String get readerHardwarePageKeys => '硬件键翻页';

  @override
  String get readerHardwarePageKeysSubtitle => '使用音量键或侧边翻页键翻页，仅在阅读器与看帖页生效';

  @override
  String get readerHardwarePageKeyDirection => '翻页键方向';

  @override
  String get readerHardwarePageKeyDirectionFixed => '保持不变';

  @override
  String get readerHardwarePageKeyDirectionFollowMode => '随模式变化';

  @override
  String get readerHardwarePageKeyDirectionFixedSubtitle => '保持不变（上键上一页，下键下一页）';

  @override
  String get readerHardwarePageKeyDirectionFollowModeSubtitle =>
      '随模式变化（从右到左时上键下一页，下键上一页）';

  @override
  String get readerImmersiveFullscreen => '沉浸全屏阅读';

  @override
  String get readerImmersiveFullscreenSubtitle => '隐藏状态栏与底部导航条，仅在阅读器内生效';

  @override
  String get appearanceTextSectionTitle => '文字';

  @override
  String get appearanceBoldFontTitle => '加粗字体';

  @override
  String get appearanceBoldFontSubtitle => '整体提升一档字重，墨水屏和户外更易辨认';

  @override
  String get settingsSearchSummaryBoldFont => '全应用加粗字体';

  @override
  String get settingsSearchKeywordsBoldFont => '加粗 字体 字重 bold font';

  @override
  String get appearanceEInkSectionTitle => '墨水屏';

  @override
  String get appearanceEInkModeTitle => '墨水屏模式';

  @override
  String get appearanceEInkModeSubtitle => '关闭动画、玻璃与彩色表面，列表改用翻页按钮与硬件键浏览';

  @override
  String get appearanceEInkModeCaption => '切换立即生效；阅读器内仍保留翻页动画，硬件键翻页继续由阅读偏好控制。';

  @override
  String get appearanceEInkEdgeTapTitle => '边缘点击翻页';

  @override
  String get appearanceEInkEdgeTapSubtitle => '在列表左右边缘轻点翻动；含横向手势的页面不启用';

  @override
  String get settingsSectionDisplayInterface => '显示与界面';

  @override
  String get settingsSectionReadingPosts => '阅读与帖子';

  @override
  String get settingsSectionGeneralNetwork => '通用与网络';

  @override
  String get settingsSectionGeneral => '通用';

  @override
  String get settingsSectionNetworkStorage => '网络与存储';

  @override
  String get settingsSearchSummaryGeneral => '简繁转换、外部链接与消息提醒通道';

  @override
  String get settingsSearchKeywordsGeneral =>
      '设置主页、通用、简繁转换、语言、浏览器、外部链接、消息、提醒、分组';

  @override
  String get settingsSearchSummaryNetworkStorage => '本地缓存浏览、缓存上限与离线数据管理';

  @override
  String get settingsSearchKeywordsNetworkStorage =>
      '设置主页、网络、存储、缓存、离线、数据、备份、分组';

  @override
  String get settingsSearchSummaryDisplayInterface => '外观样式、墨水屏模式与导航栏管理';

  @override
  String get settingsSearchKeywordsDisplayInterface =>
      '设置主页、显示、界面、外观、墨水屏、导航管理、分组';

  @override
  String get settingsSearchSummaryReadingPosts => '帖子悬浮操作、评分折叠与恢复阅读器';

  @override
  String get settingsSearchKeywordsReadingPosts =>
      '设置主页、阅读、帖子、评分、折叠、悬浮操作、恢复阅读器、分组';

  @override
  String get settingsSearchSummaryGeneralNetwork => '界面语言、外部链接、消息提醒与本地缓存浏览';

  @override
  String get settingsSearchKeywordsGeneralNetwork =>
      '设置主页、通用、网络、语言、浏览器、消息、缓存、离线、分组';

  @override
  String get eInkStatusEnabled => '已开启';

  @override
  String get eInkStatusDisabled => '已关闭';

  @override
  String get eInkPagingSectionTitle => '列表与看帖翻页';

  @override
  String get eInkCornerButtonsTitle => '右下角翻页按钮';

  @override
  String get eInkCornerButtonsSubtitle => '在列表与看帖页右下角显示上/下翻页键；带实体翻页键的设备可关闭';

  @override
  String get eInkVerticalSwipeTitle => '纵向轻划离散翻页';

  @override
  String get eInkVerticalSwipeSubtitle => '在列表中上下轻划直接整屏翻页，减少低刷屏拖影；顶部下拉仍可刷新';

  @override
  String get settingsSearchSummaryEInk => '墨水屏模式、翻页按钮、边缘点击、纵向轻划、硬件键与翻页键方向';

  @override
  String get settingsSearchKeywordsEInk =>
      '墨水屏 eink 电子书 电纸书 翻页按钮 右下角 边缘点击 纵向轻划 离散 硬件键 音量键 翻页键方向 随模式变化 从右到左 反转 动画 玻璃 灰度';

  @override
  String readerStepperDecrease(String label) {
    return '减小$label';
  }

  @override
  String readerStepperIncrease(String label) {
    return '增大$label';
  }

  @override
  String readerStepperValueSemantics(String label, String value) {
    return '$label，当前$value';
  }

  @override
  String readerStepperRangeHint(String min, String max) {
    return '范围：$min – $max';
  }

  @override
  String get readerUnitPoint => '磅';

  @override
  String get readerUnitMultiple => '倍';

  @override
  String get readerUnitPixel => '像素';

  @override
  String get readerUnitPercent => '%';

  @override
  String readerBookmarkDelete(String title) {
    return '删除书签：$title';
  }

  @override
  String get readerContentTitle => '内容';

  @override
  String threadKeywordCollapsed(String keyword) {
    return '已屏蔽命中关键词「$keyword」的楼层';
  }

  @override
  String threadBlacklistAndKeywordCollapsed(String name, String keyword) {
    return '已屏蔽用户「$name」（命中关键词「$keyword」）的楼层';
  }

  @override
  String threadFilteredTailExpand(int count) {
    return '已隐藏 $count 条被屏蔽的回复 · 点击展开';
  }

  @override
  String threadFilteredTailCollapse(int count) {
    return '收起已隐藏的 $count 条回复';
  }

  @override
  String get threadFilteredTailScanning => '正在整理前序页的被屏蔽回复…';

  @override
  String get threadFilteredTailCollecting => '正在检查前序页的被屏蔽回复…';

  @override
  String get threadFilteredTailFailed => '部分前序页未能检查，已显示当前结果';

  @override
  String get threadFilteredTailBudgetReached => '前序页较多，已暂停继续检查';

  @override
  String get threadFilteredTailLoadMore => '继续检查';

  @override
  String get threadKeywordHiddenQuote => '引用发言因为关键词屏蔽被隐藏';

  @override
  String get keywordThreadGateTitle => '已屏蔽的关键词帖子';

  @override
  String keywordThreadGateMessage(String keyword) {
    return '此主题标题或首楼正文命中关键词「$keyword」，已按本地关键词规则拦截。';
  }

  @override
  String get keywordThreadGateViewOnce => '本次继续查看';

  @override
  String get contentFilterKeywordsSection => '关键词屏蔽';

  @override
  String contentFilterKeywordsCount(int count) {
    return '$count 条本地规则';
  }

  @override
  String get contentFilterKeywordsEmpty => '还没有本地关键词规则，点击右上角添加。';

  @override
  String get contentFilterKeywordAdd => '添加关键词';

  @override
  String get contentFilterKeywordEdit => '编辑关键词';

  @override
  String get contentFilterKeywordLabel => '关键词';

  @override
  String get contentFilterKeywordHint => '输入要屏蔽的词或短语（不区分大小写）';

  @override
  String get contentFilterKeywordEmptyError => '请输入关键词';

  @override
  String get contentFilterKeywordDuplicateError => '该关键词规则已存在';

  @override
  String get contentFilterKeywordScopeLabel => '屏蔽范围';

  @override
  String get contentFilterKeywordScopeRepliesOnly => '仅回复';

  @override
  String get contentFilterKeywordScopeRepliesOnlyDetail =>
      '命中回复移入全帖末尾折叠栏；正常楼层内引用块命中时仅隐藏引用内容';

  @override
  String get contentFilterKeywordScopeIncludeBody => '包括正文';

  @override
  String get contentFilterKeywordScopeIncludeBodyDetail =>
      '同时拦截标题或首楼正文命中的主题，并隐藏回复';

  @override
  String get contentFilterHideKeywordThreadsInLists => '在列表中隐藏标题命中关键词的帖子';

  @override
  String get contentFilterHideKeywordThreadsInListsDetail =>
      '仅对作用域为“包括正文”的关键词生效；关闭后列表中仍显示标题，进帖时再提示';

  @override
  String get contentFilterKeywordDelete => '删除';

  @override
  String contentFilterKeywordDeleted(String keyword) {
    return '已删除关键词「$keyword」';
  }

  @override
  String blacklistBlockQueued(String name) {
    return '已在本地屏蔽「$name」，联网后自动同步到网页黑名单';
  }

  @override
  String get contentFilterWebBlacklistRemove => '移除';

  @override
  String get contentFilterWebBlacklistRemoveTitle => '移除黑名单成员';

  @override
  String contentFilterWebBlacklistRemoveBody(String name) {
    return '确定将「$name」从网页版黑名单移除吗？';
  }

  @override
  String contentFilterWebBlacklistRemoveApplied(String name) {
    return '已移除「$name」';
  }

  @override
  String contentFilterWebBlacklistRemoveQueued(String name) {
    return '已在本地移除「$name」，联网后自动同步到网页';
  }

  @override
  String contentFilterWebBlacklistRemoveNotListed(String name) {
    return '「$name」已不在网页黑名单中';
  }

  @override
  String get contentFilterWebBlacklistRemoveFailed => '移除失败，请稍后重试';

  @override
  String get contentFilterWebBlacklistRemoveUnknown => '暂时无法确认是否已移除，未自动重试';

  @override
  String contentFilterWebBlacklistPendingAddQueued(String uid) {
    return 'UID：$uid · 本地已屏蔽，等待联网同步';
  }

  @override
  String contentFilterWebBlacklistPendingAddVerify(String uid) {
    return 'UID：$uid · 屏蔽结果待核对，请刷新或重试';
  }

  @override
  String contentFilterWebBlacklistPendingRemoveQueued(String uid) {
    return 'UID：$uid · 本地已移除，等待联网同步';
  }

  @override
  String contentFilterWebBlacklistPendingRemoveVerify(String uid) {
    return 'UID：$uid · 移除结果待核对，请刷新或重试';
  }

  @override
  String get contentFilterWebBlacklistRetry => '重试';

  @override
  String get contentFilterWebBlacklistUndoPending => '撤销';

  @override
  String get threadBlacklistExpandedNotice => '已临时显示此屏蔽楼层';

  @override
  String get threadBlacklistHideAgain => '隐藏';

  @override
  String get threadKeywordCollapsedGeneric => '由于你的屏蔽设置，该楼层已被屏蔽';

  @override
  String get keywordThreadGateGenericMessage => '由于你的屏蔽设置，此主题已被屏蔽。';

  @override
  String get keywordThreadGateManageRules => '管理屏蔽规则';

  @override
  String get contentFilterListThreadHidden => '由于你的屏蔽设置，该帖已被隐藏';

  @override
  String get contentFilterRevealOnce => '本次显示';

  @override
  String get contentFilterRevealedNotice => '已临时显示此隐藏帖子';

  @override
  String get contentFilterHideBlockedCompletely => '彻底隐藏被屏蔽的内容';

  @override
  String get contentFilterHideBlockedCompletelyDetail =>
      '关闭时在版块、搜索和标签列表中显示已隐藏提示，打开后直接从列表移除';

  @override
  String get contentFilterTabBlock => '屏蔽词';

  @override
  String get contentFilterTabAllow => '白名单';

  @override
  String get contentFilterWhitelistHint => '命中白名单的内容不会被关键词规则屏蔽，优先级高于屏蔽词';

  @override
  String get contentFilterRuleKindLabel => '规则类型';

  @override
  String get contentFilterRuleKindBlock => '屏蔽词';

  @override
  String get contentFilterRuleKindAllow => '白名单';

  @override
  String get contentFilterRuleMatchTypeLabel => '匹配方式';

  @override
  String get contentFilterRuleMatchPlain => '普通关键词';

  @override
  String get contentFilterRuleMatchRegex => '正则表达式';

  @override
  String get contentFilterRuleDisabled => '已停用';

  @override
  String get contentFilterKeywordRegexHint => '输入正则表达式（可切换大小写敏感）';

  @override
  String get contentFilterKeywordRegexError => '正则表达式格式不正确';

  @override
  String get contentFilterKeywordRegexTooLongError => '正则表达式过长（最多 160 个字符）';

  @override
  String get contentFilterWhitelistEmpty => '还没有白名单规则，点击右上角添加。';

  @override
  String threadKeywordExpandedDiagnostic(String keyword, String snippet) {
    return '临时展开：命中规则「$keyword」（片段：$snippet）';
  }

  @override
  String threadKeywordExpandedRule(String keyword) {
    return '临时展开：命中规则「$keyword」';
  }

  @override
  String get contentFilterWholeWordLabel => '拉丁字母整词匹配';

  @override
  String get contentFilterWholeWordDetail =>
      '开启后，英文词边界需为非字母（例如屏蔽 AI 不会误伤 all in 或 daily）';

  @override
  String get contentFilterCaseSensitiveLabel => '区分大小写';

  @override
  String get contentFilterCaseSensitiveDetail => '开启后严格区分英文字母大小写';

  @override
  String get contentFilterRuleWholeWordTag => '整词';

  @override
  String get contentFilterRuleCaseSensitiveTag => '区分大小写';

  @override
  String get contentFilterTesterTitle => '规则即时测试';

  @override
  String get contentFilterTesterHint => '输入测试文本，即时查看是否会被当前规则命中';

  @override
  String contentFilterTesterBlocked(String keyword, String snippet) {
    return '将被屏蔽：命中「$keyword」（$snippet）';
  }

  @override
  String contentFilterTesterExempted(String allowKeyword, String blockKeyword) {
    return '白名单豁免：命中「$allowKeyword」（原命中屏蔽词「$blockKeyword」）';
  }

  @override
  String contentFilterTesterAllowedOnly(String keyword) {
    return '不会被屏蔽：命中白名单「$keyword」';
  }

  @override
  String get contentFilterTesterNoMatch => '不会被屏蔽：未命中任何屏蔽规则';

  @override
  String get contentFilterWhitelistedUsersSection => '可信用户白名单';

  @override
  String contentFilterWhitelistedUsersCount(int count) {
    return '$count 位用户';
  }

  @override
  String get contentFilterWhitelistedUsersHint => '白名单用户的主题帖和回复不会触发关键词屏蔽';

  @override
  String get contentFilterWhitelistedUsersEmpty => '还没有可信用户，点击右上角添加用户 UID。';

  @override
  String get contentFilterWhitelistedUserAdd => '添加可信用户';

  @override
  String get contentFilterWhitelistedUserUidLabel => '用户 UID';

  @override
  String get contentFilterWhitelistedUserUidHint => '输入数字 UID（例如 12345）';

  @override
  String get contentFilterWhitelistedUserNameLabel => '备注名称（可选）';

  @override
  String get contentFilterWhitelistedUserNameHint => '方便识别的用户名或备注';

  @override
  String get contentFilterWhitelistedUserUidInvalid => '请输入有效的纯数字 UID';

  @override
  String get contentFilterWhitelistedUserDuplicate => '该用户已在白名单中';

  @override
  String get contentFilterBackupSectionTitle => '规则备份与恢复';

  @override
  String get contentFilterBackupExport => '导出规则备份';

  @override
  String get contentFilterBackupExportDetail => '导出关键词规则、屏蔽主题与用户白名单为 JSON 文件';

  @override
  String get contentFilterBackupImport => '导入规则备份';

  @override
  String get contentFilterBackupImportDetail => '从 JSON 备份文件合并或替换现有规则';

  @override
  String get contentFilterBackupExportSuccess => '已导出规则备份';

  @override
  String get contentFilterBackupExportFailed => '导出失败，请重试';

  @override
  String get contentFilterBackupInvalidFile => '备份文件格式无效或已损坏';

  @override
  String get contentFilterBackupUnsupportedVersion => '不支持的备份版本';

  @override
  String get contentFilterBackupFileTooLarge => '备份文件过大';

  @override
  String get contentFilterBackupEmpty => '备份文件中没有可导入的内容';

  @override
  String get contentFilterBackupPreviewTitle => '确认导入备份';

  @override
  String contentFilterBackupPreviewSummary(
    int total,
    int keywords,
    int threads,
    int users,
  ) {
    return '共识别 $total 条记录：关键词规则 $keywords 条、屏蔽主题 $threads 条、白名单用户 $users 位。';
  }

  @override
  String get contentFilterBackupImportMerge => '合并导入';

  @override
  String get contentFilterBackupImportReplace => '覆盖替换';

  @override
  String contentFilterBackupImportSuccess(int imported, int skipped) {
    return '导入完成：新增 $imported 条，跳过 $skipped 条';
  }

  @override
  String get contentFilterBackupImportFailed => '导入失败，请重试';

  @override
  String get contentFilterBuiltInExemptionTitle => '系统内置豁免';

  @override
  String get contentFilterBuiltInExemptionDetail =>
      '所有板块的置顶/公告内容以及各子版块内的全部内容永久豁免所有本地屏蔽拦截';

  @override
  String get contentFilterBuiltInExemptionLocked => '不可关闭';

  @override
  String get contentFilterAddToWhitelistAction => '加入白名单';

  @override
  String get contentFilterWhitelistTopicAuthorAction => '将作者加入白名单';

  @override
  String contentFilterWhitelistAuthorAdded(String name) {
    return '已将 $name 加入白名单';
  }

  @override
  String get contentFilterWhitelistedUserBlacklistedError =>
      '该用户已在网页黑名单中，请先移出黑名单后再加入白名单';

  @override
  String get comicDownloadRateLimited => '触发原站限流或安全校验，已自动冷却等待';

  @override
  String get comicDownloadAccessDenied => '原站拒绝访问，队列已暂停';

  @override
  String get comicDownloadNetworkTransient => '网络波动，将自动重试';

  @override
  String get comicProgressiveDownloadNextFive => '渐进缓存接下来 5 话';

  @override
  String get comicProgressiveDownloadUnread => '渐进缓存全部未读';

  @override
  String get comicProgressiveDownloadAll => '渐进缓存全部章节';

  @override
  String comicProgressiveDownloadEnqueued(int count) {
    return '已加入 $count 话到渐进缓存队列';
  }

  @override
  String get comicProgressiveDownloadNoneAvailable => '没有需要缓存的章节';

  @override
  String get comicProgressiveQueueTitle => '渐进缓存控制';

  @override
  String get comicProgressivePaceTitle => '缓存节奏';

  @override
  String get comicProgressivePaceSteady => '稳妥（默认）';

  @override
  String get comicProgressivePaceSteadyHint => '单图间隔 3–5 秒，每 40 张休整约 50 秒';

  @override
  String get comicProgressivePaceGentle => '极缓';

  @override
  String get comicProgressivePaceGentleHint => '单图间隔 5–8 秒，每 25 张休整约 90 秒';

  @override
  String get comicProgressiveResume => '继续';

  @override
  String get comicProgressivePause => '暂停';

  @override
  String comicProgressiveRetryAllFailed(int count) {
    return '重试全部失败任务（$count）';
  }

  @override
  String get comicProgressiveStatusIdle => '队列空闲';

  @override
  String comicProgressiveStatusRunning(int completed, int limit) {
    return '渐进缓存中 · 本批 $completed/$limit 张';
  }

  @override
  String get comicProgressiveStatusBatchResting => '本批完成，休整中';

  @override
  String get comicProgressiveStatusRateLimitCooling => '触发原站限流，冷却中';

  @override
  String get comicProgressiveStatusPausedByUser => '已手动暂停';

  @override
  String get comicProgressiveStatusPausedByAccessDenied => '原站拒绝访问，已暂停';

  @override
  String get comicProgressiveStatusPausedInBackground => '后台暂缓中';

  @override
  String get comicProgressiveStatusPausedOffline => '离线模式已暂停';

  @override
  String comicProgressiveResumeAt(String time) {
    return '预计 $time 自动继续';
  }

  @override
  String get comicProgressivePausedInBackgroundHint =>
      '回到应用前台亮屏后自动继续（过检需要前台环境）';

  @override
  String get comicProgressivePausedByAccessDeniedHint => '请稍后手动点击继续，或检查登录态';

  @override
  String get moreStorageCacheSectionTitle => '缓存管理';

  @override
  String get backupSectionTitle => '本地备份与恢复';

  @override
  String get backupSectionDescription =>
      '导出或恢复书架、阅读进度、书签、浏览记录与外观/阅读偏好；不包含可再生缓存、草稿与登录凭据。';

  @override
  String get backupExportAction => '导出备份';

  @override
  String get backupImportAction => '导入恢复';

  @override
  String get backupExportInProgress => '正在导出备份…';

  @override
  String get backupInspectInProgress => '正在校验备份文件…';

  @override
  String get backupRestoreInProgress => '正在恢复本地数据…';

  @override
  String backupExportSuccess(String fileName) {
    return '备份已导出：$fileName';
  }

  @override
  String get backupRestoreConfirmTitle => '确认恢复本地备份';

  @override
  String get backupRestoreConfirmMessage =>
      '恢复将覆盖当前设备的书架、阅读进度、书签、浏览记录以及外观/阅读偏好，但不会影响登录状态与本地缓存。';

  @override
  String get backupRestoreConfirmButton => '确认恢复';

  @override
  String backupPreviewFileName(String fileName) {
    return '文件：$fileName';
  }

  @override
  String backupPreviewExportedAt(String time) {
    return '备份时间：$time';
  }

  @override
  String backupPreviewAppVersion(String version) {
    return '来源版本：$version';
  }

  @override
  String backupPreviewSummary(
    int comics,
    int novels,
    int favorites,
    int bookmarks,
    int history,
    int preferences,
  ) {
    return '漫画 $comics · 小说 $novels · 收藏 $favorites · 书签 $bookmarks · 记录 $history · 偏好 $preferences';
  }

  @override
  String get backupRestoreSuccess => '本地备份已恢复，相关页面与设置已同步更新';

  @override
  String get backupErrorFileTooLarge => '备份文件过大，无法读取';

  @override
  String get backupErrorInvalidArchive => '无法读取备份文件，请确认文件完整有效';

  @override
  String get backupErrorUnsupportedFormat => '所选文件不是 Y300 本地备份包';

  @override
  String get backupErrorUnsupportedVersion => '该备份由更新版本创建，请先更新应用后再恢复';

  @override
  String get backupErrorChecksumMismatch => '备份文件校验失败，内容可能已损坏或被修改';

  @override
  String get backupErrorCorruptedPayload => '备份数据结构异常，无法恢复';

  @override
  String get backupErrorIntegrityViolation => '备份数据关联校验未通过，已保留当前本地数据';

  @override
  String get backupErrorStorageIo => '读写备份文件失败，请检查存储空间与权限后重试';

  @override
  String get backupErrorRestoreRolledBack => '恢复未完成，已自动回滚并保留当前本地数据';

  @override
  String get backupErrorRestoreRollbackFailed => '恢复失败且回滚未完全成功，建议重启应用并检查本地数据';

  @override
  String get backupErrorBackgroundTasksBusy => '当前有下载或同步任务正在进行，请等待完成后再恢复备份';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get messageChannelDisable => '關閉訊息提醒通道';

  @override
  String get messageChannelDisableHint => '隱藏訊息和私訊入口，停止檢查未讀訊息。';

  @override
  String get messageChannelClosed => '訊息提醒通道已關閉';

  @override
  String get messageNotificationsHidden => '目前提醒均來自黑名單使用者';

  @override
  String get messageNotificationsHiddenMore => '可載入下一頁查看其他提醒。';

  @override
  String get cacheOnlyReadMiss => '快取中沒有這項內容，請恢復連線後重試';

  @override
  String get cacheOnlyWriteBlocked => '目前正在離線或快取瀏覽，恢復連線後可提交';

  @override
  String get externalBrowserPreference => '外部連結開啟方式';

  @override
  String get externalBrowserInApp => '瀏覽器自訂分頁';

  @override
  String get externalBrowserStandalone => '外部瀏覽器';

  @override
  String get restoreActiveReader => '啟動時恢復上次開啟的閱讀器';

  @override
  String get networkOffline => '離線瀏覽，已隱藏論壇';

  @override
  String get networkMaintenance => '站點暫時無法使用，正在使用本機快取';

  @override
  String get networkMaintenanceShort => '站點異常，正在使用本機快取';

  @override
  String get networkCacheBrowsing => '快取瀏覽，已暫停遠端請求';

  @override
  String get networkForceCache => '使用本機快取瀏覽';

  @override
  String get networkRetry => '重試連線';

  @override
  String get networkLeave => '離開快取模式';

  @override
  String get comicInteractionLoadFailed => '互動資訊載入失敗，點擊評分或回覆重試';

  @override
  String get comicInteractionUnavailable => '目前帖子暫不支援評分和回覆';

  @override
  String get comicRatingUnavailable => '目前帖子暫不支援評分';

  @override
  String get comicReplyUnavailable => '目前帖子暫不支援回覆';

  @override
  String get comicCommentRefreshFailed => '評論重新整理失敗，已保留原有評論';

  @override
  String get navigationStartupPage => '啟動頁面';

  @override
  String get clipboardLinkFoundThread => '發現百合會帖子連結';

  @override
  String get clipboardLinkFoundPost => '發現百合會樓層連結';

  @override
  String get clipboardLinkFoundForum => '發現百合會版塊連結';

  @override
  String get clipboardLinkFoundBlog => '發現百合會日誌連結';

  @override
  String get clipboardLinkOpen => '開啟';

  @override
  String get appLanguageSectionTitle => '簡繁轉換';

  @override
  String get appLanguageSystem => '保持原狀';

  @override
  String get appLanguageSimplifiedChinese => '繁轉簡';

  @override
  String get appLanguageTraditionalChinese => '簡轉繁';

  @override
  String appLanguageSaveFailed(String error) {
    return '簡繁轉換設定儲存失敗：$error';
  }

  @override
  String get messageAttentionAvailable => '有新訊息或提醒';

  @override
  String get messageNew => '發私訊';

  @override
  String get messageSend => '傳送';

  @override
  String get messageSending => '正在傳送…';

  @override
  String get messageSent => '訊息已傳送';

  @override
  String get messageRecipient => '收件人使用者名稱';

  @override
  String get messageRecipientHint => '輸入一位使用者的完整使用者名稱';

  @override
  String get messageRecipientInvalid => '請填寫一位使用者的完整使用者名稱，不支援逗號分隔的多個收件人';

  @override
  String get messageRecipientAdd => '新增收件人';

  @override
  String get messageRecipientChooseFriends => '從好友中選擇';

  @override
  String get messageRecipients => '收件人';

  @override
  String get messageChooseRecipients => '請選擇收件人';

  @override
  String get messageRecipientSearchHint => '搜尋好友或輸入完整使用者名稱';

  @override
  String messageRecipientCountCompact(int count) {
    return '$count/20';
  }

  @override
  String get messageComposeEmptyHint => '從上方選擇收件人，在下方輸入私訊';

  @override
  String get messageComposeSelectedHint => '私訊會分別傳送給所選收件人';

  @override
  String messageRecipientSelectedCount(int count) {
    return '已選 $count/20 人';
  }

  @override
  String get messageRecipientAlreadySelected => '此收件人已新增';

  @override
  String get messageRecipientLimitReached => '最多選擇 20 位收件人';

  @override
  String get messageFriendSearch => '搜尋好友使用者名稱';

  @override
  String get messageFriendEmpty => '沒有可選擇的好友';

  @override
  String get messageFriendNoMatches => '沒有符合的好友';

  @override
  String get messageFriendLoadFailed => '暫時無法載入好友，可重試或手動新增使用者名稱';

  @override
  String get messageBatchResultTitle => '傳送結果';

  @override
  String get messageBatchOnlyFriends => '目前帳號只能向好友群發私訊，請從好友中選擇收件人';

  @override
  String messageBatchReportedAccepted(int count) {
    return '論壇回報已受理 $count 位收件人';
  }

  @override
  String get messageBatchExcluded => '明確未提交的收件人';

  @override
  String get messageBatchUnproven => '送達未逐一證實的收件人';

  @override
  String get messageBatchSubmittedMessage => '已提交的訊息';

  @override
  String get messageBatchResultCaution => '群發回執不能證明每位收件人都已收到。請到對應對話確認';

  @override
  String get messageBatchSendAgain => '再次傳送給這組收件人';

  @override
  String get messageBatchRepeatTitle => '確認再次傳送？';

  @override
  String get messageBatchRepeatBody => '這組收件人可能已收到訊息，再次傳送可能造成重複。請先到對應對話確認。';

  @override
  String get messageBatchDone => '完成';

  @override
  String get messageInput => '輸入訊息';

  @override
  String get messageUnknownOutcome => '暫時無法確認訊息是否送達。請先查看對話，確認未送達後再傳送，避免重複';

  @override
  String get messageSendAgain => '仍要再次傳送？';

  @override
  String get messageLeaveTitle => '離開目前訊息？';

  @override
  String get messageLeaveBody => '未傳送的輸入不會儲存。';

  @override
  String get messageLeavePending => '訊息正在傳送，離開後仍可能送達。未傳送的輸入不會儲存。';

  @override
  String get messageLeave => '離開';

  @override
  String get messageRefresh => '重新整理訊息';

  @override
  String get messageOlder => '載入更早的訊息';

  @override
  String get messageLatest => '查看最新訊息';

  @override
  String messageYesterdayTime(String time) {
    return '昨天 $time';
  }

  @override
  String get messageDetails => '訊息詳情與複製';

  @override
  String get messageTimeUnknown => '傳送時間未知';

  @override
  String messageOpenProfile(String name) {
    return '查看$name的資料';
  }

  @override
  String get messageHistoryChanged => '對話歷史發生變化，請重新整理後繼續查看';

  @override
  String get messageGroup => '群組對話';

  @override
  String get messageLoginRequired => '登入後查看訊息與提醒';

  @override
  String get messageLinkFailed => '暫時無法開啟此連結';

  @override
  String get linkCopied => '連結已複製';

  @override
  String get linkCopyFailed => '連結複製失敗，請重試';

  @override
  String get messageOnlyFriends => '對方只接收好友傳送的私訊';

  @override
  String get messageRecipientUnavailable => '收件人不存在或暫時無法使用，請檢查收件人資訊';

  @override
  String get messageCannotSendToSelf => '不能傳送私訊給自己';

  @override
  String get messageSendDenied => '目前帳號或對方的隱私設定不允許傳送這則私訊';

  @override
  String get messageSendTooFast => '傳送過於頻繁，請稍後再試';

  @override
  String get messageDailyLimit => '已達到論壇 24 小時內的訊息或對話上限，請稍後再試';

  @override
  String get messageConversationUnavailable => '這段對話已無法使用，請重新整理訊息列表後再試';

  @override
  String get appNavigationMessages => '訊息';

  @override
  String get messageMessagesTab => '我的訊息';

  @override
  String get messageNotificationsTab => '我的提醒';

  @override
  String get messageLoadMore => '載入更多';

  @override
  String get messageLoadingPrivate => '正在讀取私訊…';

  @override
  String get messageLoadingNotifications => '正在讀取提醒…';

  @override
  String get messageLoadingMore => '正在讀取更多…';

  @override
  String get messageIgnore => '屏蔽此類提醒';

  @override
  String get messageIgnoreExplanation => '僅影響今後同類提醒，不刪除現有提醒，也不屏蔽私訊。';

  @override
  String get messageIgnoreAuthor => '僅這位使用者';

  @override
  String get messageIgnoreEveryone => '所有使用者';

  @override
  String get messageIgnoreApplied => '已屏蔽今後的此類提醒';

  @override
  String get messageIgnoreUnknown => '暫時無法確認屏蔽設定是否已生效，未自動重試';

  @override
  String get messageIgnoreSaving => '正在儲存…';

  @override
  String get messageNoPreview => '開啟對話查看訊息';

  @override
  String messageRepeatedNotifications(int count) {
    return '另有 $count 則相同提醒未重複顯示';
  }

  @override
  String get contentFilterEntry => '內容屏蔽';

  @override
  String get contentFilterTitle => '內容屏蔽';

  @override
  String get contentFilterThreadsSection => '已屏蔽帖子';

  @override
  String contentFilterCount(int count) {
    return '共 $count 條';
  }

  @override
  String get contentFilterThreadsEmpty =>
      '還沒有屏蔽任何帖子。在版塊、搜尋或標籤頁的帖子選單中可以選擇「屏蔽此帖」。';

  @override
  String get contentFilterLoadFailed => '屏蔽列表讀取失敗';

  @override
  String get contentFilterUnblock => '解除屏蔽';

  @override
  String contentFilterUnblocked(String subject) {
    return '已恢復「$subject」';
  }

  @override
  String contentFilterBlocked(String subject) {
    return '已屏蔽「$subject」';
  }

  @override
  String contentFilterAlreadyBlocked(String subject) {
    return '「$subject」已在屏蔽列表';
  }

  @override
  String get contentFilterSaveFailed => '屏蔽設定儲存失敗';

  @override
  String get contentFilterUndo => '復原';

  @override
  String get contentFilterBlockAction => '屏蔽此帖';

  @override
  String get contentFilterMenuTooltip => '帖子操作';

  @override
  String get contentFilterHiddenOnPage => '本頁帖子均已被屏蔽';

  @override
  String get contentFilterHiddenOnPageHint => '伺服器還有下一頁，可繼續載入。';

  @override
  String get contentFilterDirectTitle => '帖子已屏蔽';

  @override
  String get contentFilterDirectMessage => '這個帖子在本機的屏蔽列表中，正文尚未載入。';

  @override
  String get contentFilterViewOnce => '本次查看';

  @override
  String get contentFilterUnblockAndView => '解除屏蔽並查看';

  @override
  String get contentFilterWebBlacklistSection => '網頁版黑名單';

  @override
  String get contentFilterWebBlacklistLoginRequired => '登入後可同步網頁版黑名單';

  @override
  String get contentFilterWebBlacklistNotSynced => '尚未同步名單';

  @override
  String get contentFilterWebBlacklistEmpty => '名單為空';

  @override
  String contentFilterWebBlacklistLastSync(String time) {
    return '最近同步：$time';
  }

  @override
  String get contentFilterWebBlacklistRefresh => '重新整理名單';

  @override
  String get contentFilterWebBlacklistRefreshing => '正在同步…';

  @override
  String get contentFilterWebBlacklistSyncFailed => '名單同步失敗，已保留上次成功的名單';

  @override
  String contentFilterWebBlacklistCount(int count) {
    return '$count 人';
  }

  @override
  String get contentFilterWebBlacklistNote =>
      '可在帖子與樓層選單封鎖用戶，也可直接在此移除；網路不穩時將先在本地生效並在後續聯網後同步';

  @override
  String get contentFilterHideBlacklistedThreads => '封鎖黑名單用戶發起的主題';

  @override
  String get contentFilterHideBlacklistedThreadsDetail =>
      '關閉時與原站一致：主題照常顯示，作者的全部樓層折疊；開啟後從版塊、搜尋和標籤列表隱藏，直連先顯示整帖攔截。';

  @override
  String get blacklistBlockUser => '封鎖此用戶';

  @override
  String get blacklistBlockAuthor => '封鎖該作者';

  @override
  String blacklistBlockApplied(String name) {
    return '已封鎖「$name」';
  }

  @override
  String blacklistBlockAlready(String name) {
    return '「$name」已在黑名單';
  }

  @override
  String get blacklistBlockLogIn => '登入後可封鎖用戶';

  @override
  String get blacklistBlockInvalidTarget => '無法確認該作者身分，未執行封鎖';

  @override
  String get blacklistBlockSelf => '不能封鎖自己';

  @override
  String get blacklistBlockUnsupported => '目前論壇用戶端不支援封鎖用戶';

  @override
  String get blacklistBlockFailed => '封鎖失敗，請稍後重試';

  @override
  String get blacklistBlockUnknown => '暫時無法確認封鎖是否生效，未自動重試';

  @override
  String get blacklistReviewList => '查看名單';

  @override
  String get contentFilterWebBlacklistOpen => '開啟網頁名單';

  @override
  String contentFilterWebBlacklistMemberUid(String uid) {
    return 'UID：$uid';
  }

  @override
  String get recentSearchTitle => '最近搜尋';

  @override
  String get recentSearchDelete => '刪除記錄';

  @override
  String searchScopeSummary(String scope) {
    return '搜尋範圍：$scope';
  }

  @override
  String get searchScopeAllForums => '全站';

  @override
  String get searchScopeCurrentForum => '本版';

  @override
  String get commonCancel => '取消';

  @override
  String get commonConfirm => '確定';

  @override
  String get commonClose => '關閉';

  @override
  String get commonClear => '清空';

  @override
  String get commonRetry => '重試';

  @override
  String get commonLoading => '正在載入';

  @override
  String get commonApply => '套用';

  @override
  String get commonSave => '儲存';

  @override
  String get commonDelete => '刪除';

  @override
  String get commonRemove => '移除';

  @override
  String get commonUnknownError => '未知錯誤';

  @override
  String get networkSecurityVerificationTitle => '安全驗證';

  @override
  String get networkSecurityVerificationPreparing => '正在完成網站安全驗證…';

  @override
  String get networkSecurityVerificationFailed => '安全驗證未完成，請重試';

  @override
  String get forumHomeTitle => '論壇首頁';

  @override
  String get forumHomeSearch => '搜尋論壇';

  @override
  String get forumHomeRefresh => '重新整理論壇首頁';

  @override
  String get forumHomeEmpty => '目前沒有論壇版塊';

  @override
  String forumHomeLoadFailed(String error) {
    return '論壇首頁載入失敗：$error';
  }

  @override
  String forumHomeRefreshFailed(String error) {
    return '重新整理論壇首頁失敗：$error';
  }

  @override
  String get forumHomeFavoriteForums => '我收藏的版塊';

  @override
  String get forumHomeUncategorized => '未分類';

  @override
  String get forumDisplayTitle => '帖子列表';

  @override
  String get forumDisplaySearch => '搜尋本版';

  @override
  String get forumDisplayCreateThread => '發帖';

  @override
  String get forumDisplayToday => '今日';

  @override
  String get forumDisplayThreads => '主題';

  @override
  String get forumDisplayRank => '排名';

  @override
  String get forumDisplaySubForum => '子版塊';

  @override
  String get forumDisplayAnnouncements => '公告';

  @override
  String get forumDisplayPinned => '置頂';

  @override
  String get forumDisplayAnonymous => '匿名';

  @override
  String get forumDisplayPreviousPage => '上一頁';

  @override
  String get forumDisplayNextPage => '下一頁';

  @override
  String get forumDisplayNoMore => '沒有更多';

  @override
  String forumDisplayPage(int page) {
    return '第$page頁';
  }

  @override
  String get forumDisplayEmpty => '目前沒有帖子';

  @override
  String forumDisplayLoadFailed(String error) {
    return '帖子列表載入失敗：$error';
  }

  @override
  String get forumDisplayCopiedLink => '已複製帖子連結';

  @override
  String get forumWebViewLoading => '正在載入論壇頁面';

  @override
  String forumWebViewLoadFailed(String error) {
    return '論壇頁面載入失敗：$error';
  }

  @override
  String get forumWebViewRetry => '重試載入';

  @override
  String get forumWebViewOpenExternal => '在外部開啟';

  @override
  String get forumWebViewOpenExternalFailed => '開啟外部連結失敗';

  @override
  String get forumWebViewClose => '關閉論壇頁面';

  @override
  String get forumWebViewReplyThread => '回覆帖子';

  @override
  String get forumRefreshPage => '重新整理頁面';

  @override
  String get forumWebViewBackHome => '返回首頁';

  @override
  String get forumWebViewFeatureInProgress => '功能開發中';

  @override
  String get forumProcessing => '處理中';

  @override
  String get forumFavoriteForum => '收藏本版';

  @override
  String get forumUnfavoriteForum => '取消收藏';

  @override
  String get forumFavoriteSuccess => '已收藏本版';

  @override
  String get forumUnfavoriteSuccess => '已取消收藏本版';

  @override
  String forumActionFailed(String error) {
    return '操作失敗，請稍後重試：$error';
  }

  @override
  String get forumFavoriteForumsTitle => '取消收藏';

  @override
  String forumFavoriteForumsLoadFailed(String error) {
    return '載入收藏版塊失敗：$error';
  }

  @override
  String get forumNoFavoriteForums => '目前沒有收藏版塊';

  @override
  String get forumWebViewAuthorOnly => '只看樓主';

  @override
  String get forumWebViewAllPosts => '看全部';

  @override
  String get forumWebViewNormalOrder => '正序瀏覽';

  @override
  String get forumWebViewReverseOrder => '倒序瀏覽';

  @override
  String get forumWebViewLocationFallback => '樓層定位失敗，已開啟帖子';

  @override
  String get forumWebViewPostLinkFallback => '帖子連結解析失敗，已在網頁中開啟';

  @override
  String get forumWebViewReplySuccess => '回覆成功';

  @override
  String get forumWebViewPostSuccess => '發布成功';

  @override
  String forumWebViewForumSearch(String board) {
    return '$board搜尋';
  }

  @override
  String get forumWebViewSearchForum => '論壇搜尋';

  @override
  String forumForumByFid(String fid) {
    return 'fid=$fid';
  }

  @override
  String get historyTitle => '記錄';

  @override
  String get historySearchHint => '搜尋記錄';

  @override
  String get historySearchOpen => '搜尋記錄';

  @override
  String get historySearchClose => '退出搜尋';

  @override
  String get historySearchClear => '清除搜尋';

  @override
  String get historyClearAll => '清空記錄';

  @override
  String get historyDelete => '刪除記錄';

  @override
  String get historyOpenSourceThread => '開啟原帖';

  @override
  String get historyOpenFailed => '開啟失敗，請稍後重試';

  @override
  String historyOpenFailedDetail(String error) {
    return '開啟失敗：$error';
  }

  @override
  String get historyDeleteFailed => '刪除記錄失敗';

  @override
  String get historyDeleted => '已刪除記錄';

  @override
  String get historyUndoDelete => '復原';

  @override
  String get historyRestoreFailed => '還原記錄失敗';

  @override
  String get historyClearAllFailed => '清空記錄失敗';

  @override
  String get historyClearAllTitle => '清空全部記錄';

  @override
  String get historyClearAllBody => '瀏覽記錄將被清空，但不會刪除收藏、書架作品或離線內容。';

  @override
  String get historyNoResults => '沒有搜尋結果';

  @override
  String get historyEmpty => '還沒有瀏覽記錄';

  @override
  String get historyLoadFailed => '記錄載入失敗';

  @override
  String get historyLoadMoreFailed => '載入失敗，點擊重試';

  @override
  String get historyLoading => '正在讀取瀏覽記錄…';

  @override
  String get historyLoadingMore => '正在讀取更多記錄…';

  @override
  String get historyTypeThread => '帖子';

  @override
  String get historyTypeComic => '漫畫';

  @override
  String get historyTypeNovel => '小說';

  @override
  String get historyTypeBlog => '日誌';

  @override
  String historyBlogAuthor(String author) {
    return '日誌 · $author';
  }

  @override
  String get historySourceThread => '來源原帖';

  @override
  String get historyToday => '今天';

  @override
  String historyDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天前',
      one: '1 天前',
    );
    return '$_temp0';
  }

  @override
  String get historyTargetInvalid => '記錄目標無效';

  @override
  String get historyPageClosed => '目前頁面已關閉';

  @override
  String get historyThreadExpired => '帖子記錄已失效';

  @override
  String historyWorkUnavailable(String type) {
    return '該$type作品已從本機移除';
  }

  @override
  String get historyNativeUnavailable => '目前無法開啟原生頁面';

  @override
  String get historyLoginRequired => '請先登入後再開啟此記錄';

  @override
  String get appNavigationForum => '論壇';

  @override
  String get appNavigationFavorites => '收藏';

  @override
  String get appNavigationComic => '漫畫';

  @override
  String get appNavigationNovel => '小說';

  @override
  String get appNavigationHistory => '記錄';

  @override
  String get appNavigationMore => '更多';

  @override
  String librarySelectionSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已選 $count 項',
      zero: '未選擇項目',
    );
    return '$_temp0';
  }

  @override
  String get librarySelectionExit => '退出多選';

  @override
  String get librarySelectionSelectAll => '全選目前分類';

  @override
  String get librarySelectionInvert => '反選目前分類';

  @override
  String get librarySelectionActionAssignCategory => '設定分類';

  @override
  String get librarySelectionActionMarkAllRead => '全部已讀';

  @override
  String get librarySelectionActionMarkAllUnread => '全部未讀';

  @override
  String get librarySelectionActionDownload => '快取';

  @override
  String get librarySelectionActionUnfavorite => '取消收藏';

  @override
  String get librarySelectionActionGeneric => '執行操作';

  @override
  String librarySelectionActionFailed(String error) {
    return '批次操作失敗：$error';
  }

  @override
  String get librarySelectionConfirmUnfavoriteTitle => '確認取消收藏';

  @override
  String get librarySelectionConfirmActionTitle => '確認執行操作';

  @override
  String librarySelectionConfirmUnfavoriteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項',
      zero: '0 項',
    );
    return '將取消已選 $_temp0收藏。若作品已無其他活躍收藏來源，相關本機作品、章節、封面快取和離線快取也會被清除。是否繼續？';
  }

  @override
  String librarySelectionConfirmActionBody(int count, String action) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項',
      zero: '0 項',
    );
    return '將對已選 $_temp0執行「$action」，是否繼續？';
  }

  @override
  String get librarySelectionSelectCategory => '選擇分類';

  @override
  String get librarySelectionCreateCategory => '新增分類';

  @override
  String get librarySelectionCategoryNameHint => '請輸入分類名稱';

  @override
  String get librarySelectionKeepCurrentCategory => '保持不變';

  @override
  String get librarySelectionMixedSourceHint =>
      '所選作品包含漫畫和小說，請分別為每個來源選擇目標分類；未選擇來源的作品保持原分類。';

  @override
  String librarySelectionSourceSection(String source, int count) {
    return '$source作品（$count 項）';
  }

  @override
  String librarySelectionCategoryAssigned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已為 $count 項設定分類',
      zero: '沒有項目設定分類',
    );
    return '$_temp0';
  }

  @override
  String librarySelectionCategoryAssignedPartial(
    int succeededCount,
    int failedCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      succeededCount,
      locale: localeName,
      other: '已為 $succeededCount 項設定分類',
      zero: '沒有項目設定分類',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failedCount,
      locale: localeName,
      other: '失敗 $failedCount 項',
      zero: '沒有失敗項目',
    );
    return '$_temp0；$_temp1';
  }

  @override
  String librarySelectionCategoryRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 項移出分類',
      zero: '沒有項目移出分類',
    );
    return '$_temp0';
  }

  @override
  String librarySelectionCategoryRemovedPartial(
    int succeededCount,
    int failedCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      succeededCount,
      locale: localeName,
      other: '已將 $succeededCount 項移出分類',
      zero: '沒有項目移出分類',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failedCount,
      locale: localeName,
      other: '失敗 $failedCount 項',
      zero: '沒有失敗項目',
    );
    return '$_temp0；$_temp1';
  }

  @override
  String librarySelectionReadStateChanged(int count, String state) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項',
      zero: '0 項',
    );
    return '已將 $_temp0標記為$state';
  }

  @override
  String librarySelectionReadStateChangedPartial(
    int succeededCount,
    int failedCount,
    String state,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      succeededCount,
      locale: localeName,
      other: '$succeededCount 項',
      zero: '0 項',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failedCount,
      locale: localeName,
      other: '失敗 $failedCount 項',
      zero: '沒有失敗項目',
    );
    return '已將 $_temp0標記為$state；$_temp1';
  }

  @override
  String get librarySelectionRead => '已讀';

  @override
  String get librarySelectionUnread => '未讀';

  @override
  String librarySelectionDownloadQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個章節',
      zero: '0 個章節',
    );
    return '已將 $_temp0加入快取佇列';
  }

  @override
  String librarySelectionDownloadQueuedPartial(int count, int failedCount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個章節',
      zero: '0 個章節',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failedCount,
      locale: localeName,
      other: '失敗 $failedCount 項',
      zero: '沒有失敗項目',
    );
    return '已將 $_temp0加入快取佇列；$_temp1';
  }

  @override
  String get librarySelectionDownloadAlreadyQueued => '所選章節已在快取佇列中';

  @override
  String get librarySelectionNothingToDownload => '沒有需要快取的章節';

  @override
  String librarySelectionUnfavorite(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項',
      zero: '0 項',
    );
    return '已取消 $_temp0收藏';
  }

  @override
  String librarySelectionUnfavoritePartial(
    int succeededCount,
    int failedCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      succeededCount,
      locale: localeName,
      other: '$succeededCount 項',
      zero: '0 項',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failedCount,
      locale: localeName,
      other: '失敗 $failedCount 項',
      zero: '沒有失敗項目',
    );
    return '已取消 $_temp0收藏；$_temp1';
  }

  @override
  String librarySelectionUnsupported(String action) {
    return '目前不支援批次$action';
  }

  @override
  String get librarySelectionMissingTargetCategory => '請選擇目標分類';

  @override
  String get librarySelectionNoValidItems => '沒有可處理的項目';

  @override
  String librarySelectionNoChange(String action) {
    return '沒有可執行的$action';
  }

  @override
  String libraryShelfTitle(String module) {
    String _temp0 = intl.Intl.selectLogic(module, {
      'comic': '漫畫',
      'novel': '小說',
      'favorite': '收藏',
      'other': '書架',
    });
    return '$_temp0';
  }

  @override
  String libraryShelfLoadFailed(String error) {
    return '載入書架失敗：$error';
  }

  @override
  String get libraryShelfEmpty => '書架為空';

  @override
  String get libraryShelfLoading => '正在讀取書架…';

  @override
  String get libraryShelfSearch => '搜尋書架';

  @override
  String get libraryShelfSearchHint => '搜尋作品';

  @override
  String get libraryShelfFilterAndSort => '篩選與排序';

  @override
  String get libraryShelfCreateCategory => '新增分類';

  @override
  String get libraryShelfRenameCategory => '重新命名目前分類';

  @override
  String get libraryShelfRenameCategoryTitle => '重新命名分類';

  @override
  String get libraryShelfDeleteCategory => '刪除目前分類';

  @override
  String get libraryShelfDeleteCategoryTitle => '刪除分類';

  @override
  String get libraryShelfDeleteCategoryBody =>
      '刪除後，此分類中的作品會回到漫畫／小說視圖，不再屬於此分類。是否繼續？';

  @override
  String get libraryShelfAllWorks => '全部';

  @override
  String get libraryShelfComicBadge => '漫';

  @override
  String get libraryShelfNovelBadge => '文';

  @override
  String libraryShelfUnreadBadgeSemantics(int count) {
    return '未讀 $count 章';
  }

  @override
  String get libraryShelfCategoryOperationFailed => '分類操作失敗';

  @override
  String get libraryShelfCreateCategoryNeedsSource => '請先切換到漫畫或小說分類，再新增分類';

  @override
  String get libraryShelfRemoveFromCategory => '移出分類';

  @override
  String get libraryShelfSystemCategoryCannotRename => '系統分類不支援重新命名';

  @override
  String get libraryShelfSystemCategoryCannotDelete => '系統分類不支援刪除';

  @override
  String get libraryShelfCategoryNameHint => '請輸入分類名稱';

  @override
  String libraryShelfCategoryMatchCount(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      zero: '0',
    );
    return '$name $_temp0';
  }

  @override
  String get libraryShelfUpdate => '更新書架';

  @override
  String get libraryShelfRandomOpen => '隨機開啟作品';

  @override
  String get libraryShelfContinueReading => '繼續上次閱讀';

  @override
  String get libraryShelfNoRecentReading => '暫無最近閱讀記錄';

  @override
  String get libraryShelfNoRandomWork => '目前分類沒有可開啟的作品';

  @override
  String get libraryShelfFilter => '篩選';

  @override
  String get libraryShelfSort => '排序';

  @override
  String get libraryShelfDisplayMode => '顯示';

  @override
  String get libraryShelfGrid => '網格';

  @override
  String get libraryShelfList => '列表';

  @override
  String get libraryShelfColumnsPerRow => '每列數量';

  @override
  String get libraryShelfFilterDownloaded => '已快取';

  @override
  String get libraryShelfFilterUnread => '未讀';

  @override
  String get libraryShelfFilterRead => '讀過';

  @override
  String get libraryShelfFilterBookmarked => '有書籤';

  @override
  String get libraryShelfSortName => '名稱';

  @override
  String get libraryShelfSortChapterCount => '章節數';

  @override
  String get libraryShelfSortLastReadAt => '最近閱讀';

  @override
  String get libraryShelfSortLastCheckedAt => '最近檢查';

  @override
  String get libraryShelfSortUnreadCount => '未讀章節數';

  @override
  String get libraryShelfSortWorkUpdatedAt => '作品更新時間';

  @override
  String get libraryShelfSortFetchedAt => '取得時間';

  @override
  String get libraryShelfSortFavoriteAddedAt => '收藏日期';

  @override
  String get libraryShelfMergeDuplicates => '合併重複項目';

  @override
  String libraryShelfMergeDuplicatesSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個重複作品',
      zero: '0 個重複作品',
    );
    return '已合併 $_temp0';
  }

  @override
  String get libraryShelfMergeDuplicatesNoChange => '沒有可合併的重複作品';

  @override
  String get libraryShelfActionUnsupported => '目前書架不支援此操作';

  @override
  String get libraryTaskCoverWarmup => '正在準備封面';

  @override
  String get libraryTaskFavoriteSyncFetching => '正在取得收藏列表';

  @override
  String get libraryTaskFavoriteSyncSaving => '正在儲存收藏資料';

  @override
  String get libraryTaskFavoriteSyncLoadingDetails => '正在讀取收藏詳情';

  @override
  String libraryTaskFavoriteSyncLoadingDetailsSubject(String subject) {
    return '正在讀取《$subject》';
  }

  @override
  String get libraryTaskFavoriteSyncFinishing => '正在完成收藏同步';

  @override
  String get libraryTaskFavoriteParseQueued => '收藏解析正在排隊';

  @override
  String get libraryTaskFavoriteParseRetry => '部分帖子解析失敗，可長按帖子選擇「解析」重試';

  @override
  String get libraryTaskFavoriteDirectoryRetry => '收藏列表仍需核對，可下拉同步重試';

  @override
  String libraryTaskFavoriteQueueSummary(
    int foreground,
    int automatic,
    int failed,
  ) {
    return '前臺等待 $foreground · 自動剩餘 $automatic · 失敗 $failed';
  }

  @override
  String get libraryTaskComicSearchWaiting => '漫畫搜尋正在等待';

  @override
  String libraryTaskComicSearchWaitingSubject(String subject) {
    return '《$subject》正在等待搜尋';
  }

  @override
  String libraryTaskComicSearchWaitingDuration(
    String subject,
    String duration,
  ) {
    return '《$subject》正在等待搜尋，預計 $duration';
  }

  @override
  String libraryTaskDurationSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 秒',
      one: '1 秒',
    );
    return '$_temp0';
  }

  @override
  String libraryTaskDurationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分鐘',
      one: '1 分鐘',
    );
    return '$_temp0';
  }

  @override
  String get libraryTaskFavoriteSyncNotificationTitle => '收藏同步';

  @override
  String get libraryTaskComicSearchNotificationTitle => '漫畫搜尋';

  @override
  String get libraryTaskNotificationTitle => '書架工作';

  @override
  String get libraryDetailDownload => '快取';

  @override
  String get libraryDetailFilterAndSort => '篩選與排序';

  @override
  String get libraryDetailRefresh => '重新整理';

  @override
  String get libraryDetailChangeCategory => '修改分類';

  @override
  String get libraryDetailEditMetadata => '編輯作品資訊';

  @override
  String get libraryDetailConfigureCatalog => '設定目錄';

  @override
  String get libraryDetailSourceTags => '檢視原帖標籤';

  @override
  String get libraryDetailSourceTagsEmpty => '原帖沒有可用的主題標籤';

  @override
  String get libraryDetailSourceTagsLoadFailed => '原帖標籤讀取失敗';

  @override
  String get libraryDetailUseTagAsCatalog => '設為目錄';

  @override
  String get libraryDetailUseTagAsCatalogTitle => '設為作品目錄';

  @override
  String libraryDetailUseTagAsCatalogMessage(String tag) {
    return '將「$tag」設為目錄並重新整理章節？該標籤可能包含討論、番外或其他作品。';
  }

  @override
  String get libraryDetailUseTagAsCatalogFailed => '設定目錄失敗';

  @override
  String get libraryDetailManageChapters => '管理章節';

  @override
  String get libraryDetailSetCustomCover => '從相冊選擇封面';

  @override
  String get libraryDetailSetCoverFromPost => '從帖子圖片選擇';

  @override
  String get libraryDetailCoverCandidatesTitle => '從帖子圖片選擇封面';

  @override
  String get libraryDetailCoverCandidatesEmpty => '這個帖子裡沒有可用作封面的圖片';

  @override
  String get libraryDetailCoverCandidatesLoadFailed => '帖子圖片讀取失敗';

  @override
  String libraryDetailCoverCandidateSemantics(int index) {
    return '第 $index 張圖片，用作封面';
  }

  @override
  String libraryDetailCoverCandidateImportFailed(String error) {
    return '讀取封面圖片失敗：$error';
  }

  @override
  String get libraryDetailRemoveCustomCover => '取消封面';

  @override
  String get libraryDetailEditIntro => '編輯簡介';

  @override
  String get libraryDetailIntroHint => '請輸入簡介';

  @override
  String get libraryDetailNoIntro => '目前沒有簡介';

  @override
  String get libraryDetailOpeningTitle => '作品詳情';

  @override
  String get libraryDetailOpeningStatus => '正在讀取作品詳情…';

  @override
  String get libraryDetailContinue => '繼續';

  @override
  String get libraryDetailIntro => '簡介';

  @override
  String libraryDetailLoadFailed(String error) {
    return '載入詳情失敗：$error';
  }

  @override
  String get libraryDetailInShelf => '已在書架中';

  @override
  String get libraryDetailAddToShelf => '加入書架';

  @override
  String get libraryDetailUpdate => '更新';

  @override
  String get libraryDetailSourceThread => '原帖';

  @override
  String get libraryDetailNoNovelCover => '小說無封面';

  @override
  String get libraryDetailAuthor => '作者';

  @override
  String get libraryDetailTranslator => '譯者';

  @override
  String get libraryDetailTranslationGroup => '漢化組';

  @override
  String get libraryDetailOriginalWork => '原作';

  @override
  String get libraryDetailOriginalWorkHint => '同人作品可填寫原作名稱，留空不顯示';

  @override
  String get libraryDetailMetadataSourceTranslator => '發帖人（預設譯者）';

  @override
  String libraryDetailTranslatorHelperWithDefault(String value) {
    return '預設譯者（發帖人）：$value；清空可不顯示譯者';
  }

  @override
  String get libraryDetailRestoreDefault => '恢復預設';

  @override
  String get libraryDetailWorkInfoSection => '基本資訊';

  @override
  String get libraryDetailIntroSection => '作品簡介';

  @override
  String get libraryDetailChaptersSection => '章節';

  @override
  String libraryDetailChapterCountSummary(int count) {
    return '共 $count 章';
  }

  @override
  String get libraryDetailPublisher => '發布者';

  @override
  String libraryDetailMetadataSemantics(String label, String value) {
    return '$label：$value';
  }

  @override
  String get libraryDetailDownloadUnread => '快取未讀章節';

  @override
  String get libraryDetailDownloadAll => '快取全部章節';

  @override
  String libraryDetailDeleteDownloadFailed(String error) {
    return '刪除快取失敗：$error';
  }

  @override
  String libraryDetailDownloadFailed(String error) {
    return '快取失敗：$error';
  }

  @override
  String get libraryDetailReadStateUpdateFailed => '閱讀狀態更新失敗';

  @override
  String get libraryDetailAllChapters => '全部章節';

  @override
  String get libraryDetailDownloaded => '已快取';

  @override
  String get libraryDetailUnread => '未讀';

  @override
  String get libraryDetailBookmarked => '已加書籤';

  @override
  String libraryDetailExcludeFilter(String label) {
    return '排除$label';
  }

  @override
  String get libraryDetailFilter => '篩選';

  @override
  String get libraryDetailSort => '排序';

  @override
  String get libraryDetailSortBySource => '依來源';

  @override
  String get libraryDetailAddBookmark => '加入書籤';

  @override
  String get libraryDetailRemoveBookmark => '移除書籤';

  @override
  String get libraryDetailResetWorkReading => '重設本作品閱讀狀態';

  @override
  String get libraryDetailDeleteChapterDownload => '刪除此章節快取';

  @override
  String get libraryDetailResetReadingTitle => '重設本作品閱讀狀態？';

  @override
  String get libraryDetailResetReadingBody =>
      '全部章節將變為未讀，所有閱讀進度和上次閱讀位置都會被清除。書籤和離線快取不受影響。';

  @override
  String get libraryDetailResetReadingConfirm => '重設';

  @override
  String get libraryDetailResetReadingFailed => '重設作品閱讀狀態失敗';

  @override
  String libraryDetailRefreshFailed(String error) {
    return '更新失敗：$error';
  }

  @override
  String get libraryDetailRefreshUpdated => '已更新';

  @override
  String libraryDetailRefreshChaptersChanged(
    int insertedCount,
    int updatedCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      insertedCount,
      locale: localeName,
      other: '已新增 $insertedCount 章',
      zero: '未新增章節',
    );
    String _temp1 = intl.Intl.pluralLogic(
      updatedCount,
      locale: localeName,
      other: '更新 $updatedCount 章',
      zero: '未更新章節',
    );
    return '$_temp0，$_temp1';
  }

  @override
  String get libraryDetailRefreshAlreadyCurrent => '已是最新章節';

  @override
  String get libraryDetailRefreshNoUpdates => '未發現新章節';

  @override
  String libraryDetailRefreshQueued(String duration) {
    return '已加入更新佇列，預計 $duration';
  }

  @override
  String libraryDetailRefreshQueuedAtPosition(int position, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      position,
      locale: localeName,
      other: '有 $position 個工作',
      zero: '沒有等待工作',
    );
    return '已加入更新佇列，前方 $_temp0，預計 $duration';
  }

  @override
  String get libraryDetailRefreshUnavailable => '目前沒有可更新的內容';

  @override
  String libraryDetailCatalogLoadFailed(String error) {
    return '讀取目錄設定失敗：$error';
  }

  @override
  String get libraryDetailMetadataTitle => '標題';

  @override
  String get libraryDetailMetadataSearchTitle => '更新搜尋關鍵字';

  @override
  String get libraryDetailMetadataSearchHelp => '留空時優先使用自訂標題，否則使用目前作品標題';

  @override
  String get libraryDetailMetadataSourceTitle => '來源標題';

  @override
  String get libraryDetailMetadataSourceAuthor => '來源作者';

  @override
  String get libraryDetailMetadataSourceTranslationGroup => '來源漢化組';

  @override
  String libraryDetailSourceValue(String label, String value) {
    return '$label：$value';
  }

  @override
  String libraryDetailSourceEmpty(String label) {
    return '$label：無';
  }

  @override
  String get libraryDetailCatalogUrl => '目錄 URL';

  @override
  String libraryDetailCatalogSource(String url) {
    return '來源目錄：$url';
  }

  @override
  String get libraryDetailCatalogSourceEmpty => '來源目錄：無';

  @override
  String libraryDetailCatalogSaveFailed(String error) {
    return '儲存失敗：$error';
  }

  @override
  String get libraryDetailCatalogInvalidUrl => '請輸入有效的目錄 URL';

  @override
  String get libraryDetailCatalogIncompleteUrl => '目錄 URL 不完整';

  @override
  String get libraryDetailCatalogUnsupportedScheme => '目錄 URL 僅支援 HTTP 或 HTTPS';

  @override
  String libraryDetailCatalogUnexpectedHost(String host) {
    return '目錄 URL 必須來自 $host';
  }

  @override
  String get libraryDetailCatalogNotTagCatalog => '請輸入標籤目錄頁面的 URL';

  @override
  String libraryDetailCoverUpdateFailed(String error) {
    return '封面更新失敗：$error';
  }

  @override
  String get libraryDetailCoverUpdated => '封面已更新';

  @override
  String libraryDetailCoverRemoveFailed(String error) {
    return '取消封面失敗：$error';
  }

  @override
  String get libraryDetailCoverRemoved => '已取消封面';

  @override
  String libraryChapterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '共 $count 章',
      zero: '共 0 章',
    );
    return '$_temp0';
  }

  @override
  String libraryChapterFallbackTitle(String tid) {
    return '章節 $tid';
  }

  @override
  String get libraryChapterBookmarkSemantics => '已加入書籤';

  @override
  String get libraryChapterDownloading => '正在快取';

  @override
  String get libraryChapterDownloadedDelete => '已快取，點擊刪除快取';

  @override
  String get libraryChapterDownload => '快取此章節';

  @override
  String get libraryChapterClearReadState => '清除閱讀狀態';

  @override
  String get libraryChapterMarkRead => '標記為已讀';

  @override
  String get libraryChapterMarkReadThrough => '標記為已讀到此';

  @override
  String get libraryChapterMarkReadThroughScope => '本章及閱讀順序中更早的章節';

  @override
  String get libraryChapterMarkReadThroughDone => '已將本章及之前的章節標記為已讀';

  @override
  String get libraryChapterMarkReadThroughUndo => '復原';

  @override
  String libraryChapterCurrentPage(int page) {
    return '第 $page 頁';
  }

  @override
  String get libraryChapterLastRead => '上次閱讀';

  @override
  String libraryChapterProgressPercent(int percent) {
    return '$percent%';
  }

  @override
  String libraryChapterLastReadPercent(int percent) {
    return '上次閱讀 $percent%';
  }

  @override
  String get libraryDetailStartFromBeginning => '從頭閱讀';

  @override
  String libraryChapterProgressSemantics(String subtitle, String progress) {
    return '$subtitle，$progress';
  }

  @override
  String get libraryChapterFilterAny => '不限';

  @override
  String libraryChapterFilterOnly(String label) {
    return '只看$label';
  }

  @override
  String libraryChapterFilterExclude(String label) {
    return '排除$label';
  }

  @override
  String get libraryChapterManagementLoading => '正在讀取章節';

  @override
  String libraryChapterManagementSummary(
    int total,
    int parsed,
    int manual,
    int hidden,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '共 $total 章',
      zero: '共 0 章',
    );
    String _temp1 = intl.Intl.pluralLogic(
      parsed,
      locale: localeName,
      other: '解析 $parsed 章',
      zero: '解析 0 章',
    );
    String _temp2 = intl.Intl.pluralLogic(
      manual,
      locale: localeName,
      other: '手動 $manual 章',
      zero: '手動 0 章',
    );
    String _temp3 = intl.Intl.pluralLogic(
      hidden,
      locale: localeName,
      other: '隱藏 $hidden 章',
      zero: '隱藏 0 章',
    );
    return '$_temp0 · $_temp1 · $_temp2 · $_temp3';
  }

  @override
  String get libraryChapterFilterLabel => '篩選章節';

  @override
  String get libraryChapterFilterHint => '依標題或 TID 搜尋';

  @override
  String get libraryChapterClearFilter => '清除篩選';

  @override
  String get libraryChapterAdd => '新增章節';

  @override
  String get libraryChapterAddHint => '貼上帖子連結或直接輸入 TID';

  @override
  String get libraryChapterAddHelp =>
      '支援 forum.php、thread-xxx.html、api/mobile 等連結形式';

  @override
  String get libraryChapterManagementEmpty => '目前沒有章節，可在上方貼上帖子連結手動新增';

  @override
  String get libraryChapterManagementNoMatches => '沒有符合的章節';

  @override
  String get libraryChapterShow => '顯示此章節';

  @override
  String get libraryChapterHide => '隱藏此章節';

  @override
  String get libraryChapterHidden => '已隱藏';

  @override
  String get libraryChapterKeepOneVisible => '至少保留一個可見章節';

  @override
  String get libraryChapterRename => '重新命名此章節';

  @override
  String get libraryChapterRemove => '移除此章節';

  @override
  String get libraryChapterAdded => '已新增章節';

  @override
  String get libraryChapterDuplicate => '此章節已存在';

  @override
  String libraryChapterAddFailed(String error) {
    return '新增失敗：$error';
  }

  @override
  String get libraryChapterInputEmpty => '請輸入帖子連結或 TID';

  @override
  String get libraryChapterInputInvalidUrl => '請輸入有效的帖子連結或 TID';

  @override
  String get libraryChapterInputUnsupportedScheme => '帖子連結僅支援 HTTP 或 HTTPS';

  @override
  String libraryChapterInputUnexpectedHost(String host) {
    return '帖子連結必須來自 $host';
  }

  @override
  String get libraryChapterInputUnsupportedThreadUrl => '不支援此帖子連結形式';

  @override
  String get libraryChapterInputMissingTid => '帖子連結中缺少有效的 TID';

  @override
  String libraryChapterVisibilityUpdateFailed(String error) {
    return '更新顯示狀態失敗：$error';
  }

  @override
  String get libraryChapterRestoredSourceTitle => '已恢復來源章節名';

  @override
  String get libraryChapterRenamed => '已重新命名章節';

  @override
  String libraryChapterRenameFailed(String error) {
    return '重新命名失敗：$error';
  }

  @override
  String get libraryChapterRemoveTitle => '移除此章節？';

  @override
  String libraryChapterRemoveBody(String title) {
    return '將刪除手動新增的「$title」及其閱讀記錄與快取工作，此操作無法復原。';
  }

  @override
  String get libraryChapterParsedCannotRemove => '解析章節不可移除，可改為隱藏';

  @override
  String get libraryChapterRemoved => '已移除章節';

  @override
  String libraryChapterRemovedWithWarnings(String warnings) {
    return '章節已移除，但$warnings';
  }

  @override
  String get libraryChapterDownloadTaskCleanupFailed => '快取工作清理失敗';

  @override
  String get libraryChapterDownloadFileCleanupFailed => '章節快取檔案清理失敗';

  @override
  String libraryChapterRemoveFailed(String error) {
    return '移除失敗：$error';
  }

  @override
  String get libraryChapterRenameTitle => '重新命名章節';

  @override
  String get libraryChapterName => '章節名';

  @override
  String get libraryChapterRestoreDefaultTitleHelp => '留空以恢復預設章節名';

  @override
  String libraryChapterRestoreSourceTitleHelp(String title) {
    return '留空以恢復來源章節名：$title';
  }

  @override
  String get libraryChapterManual => '手動';

  @override
  String get libraryChapterParsed => '解析';

  @override
  String libraryChapterLoadFailed(String error) {
    return '讀取章節失敗：$error';
  }

  @override
  String get libraryCoverFocalTitle => '調整封面焦點';

  @override
  String get libraryCoverFocalHelp => '拖曳選框以選擇封面取景區域，原圖不會被裁切';

  @override
  String get libraryCoverImageLoadFailed => '圖片載入失敗';

  @override
  String get libraryCoverRetry => '重試';

  @override
  String get libraryCoverLoadFailed => '封面載入失敗，點按重試';

  @override
  String get libraryCoverCenter => '置中';

  @override
  String get libraryErrorRedactedLink => '[連結已隱藏]';

  @override
  String get libraryErrorRedactedSecret => '[敏感資訊已隱藏]';

  @override
  String get readerBack => '返回';

  @override
  String get readerPrevious => '上一章';

  @override
  String get readerNext => '下一章';

  @override
  String readerSelectedSemantics(String label) {
    return '$label，已選取';
  }

  @override
  String readerProgressSemantics(String current, String total) {
    return '閱讀進度：$current / $total';
  }

  @override
  String get readerModeVertical => '垂直';

  @override
  String get readerModeLtr => '由左至右';

  @override
  String get readerModeRtl => '由右至左';

  @override
  String get readerModeVerticalContinuous => '垂直連續';

  @override
  String get readerModeSingleLtr => '單頁 由左至右';

  @override
  String get readerModeSingleRtl => '單頁 由右至左';

  @override
  String get readerDisplaySettings => '顯示設定';

  @override
  String get readerReadingMode => '閱讀模式';

  @override
  String get readerPageFit => '頁面適配';

  @override
  String get readerPageFitWidth => '寬度';

  @override
  String get readerPageFitHeight => '高度';

  @override
  String get readerPageFitContain => '螢幕';

  @override
  String get readerBackground => '背景色';

  @override
  String get readerBackgroundTheme => '主題';

  @override
  String get readerBackgroundBlack => '黑';

  @override
  String get readerBackgroundWhite => '白';

  @override
  String get readerBackgroundGray => '灰';

  @override
  String get readerBackgroundNightView => '夜覽';

  @override
  String get readerPageSpacing => '頁間距';

  @override
  String get readerPageIndicator => '頁碼浮層';

  @override
  String get readerPagedBackgroundBlackNote => '翻頁模式固定黑色背景；背景選擇在捲動模式生效。';

  @override
  String readerThumbnailPageSemantics(int current, int total) {
    return '第 $current 頁，共 $total 頁';
  }

  @override
  String get readerNoImages => '沒有可閱讀圖片';

  @override
  String get readerImageLoadFailed => '圖片載入失敗';

  @override
  String get readerTailContent => '末尾內容';

  @override
  String get readerContinue => '繼續';

  @override
  String get readerDownloadUnsupported => '目前圖片不支援下載';

  @override
  String get readerExportSaving => '正在儲存目前圖片';

  @override
  String readerExportSaved(String destination) {
    return '已儲存到$destination';
  }

  @override
  String get readerExportDefaultDestination => '系統照片';

  @override
  String get readerExportCacheUnavailable => '圖片暫不可用，請重試';

  @override
  String get readerExportPermissionDenied => '沒有照片圖庫寫入權限，請在系統設定中允許';

  @override
  String get readerExportPermissionRestricted => '照片圖庫權限受系統限制';

  @override
  String get readerExportUnsupportedPlatform => '目前平台不支援儲存圖片';

  @override
  String get readerExportUnsupportedFormat => '目前圖片格式不支援儲存';

  @override
  String get readerExportFailed => '儲存圖片失敗，請重試';

  @override
  String comicUntitledWork(String workId) {
    return '未命名漫畫（$workId）';
  }

  @override
  String comicChapterFallbackTitle(String sourceTid) {
    return '章節 $sourceTid';
  }

  @override
  String get comicAddToShelf => '加入書架';

  @override
  String get comicAlreadyInShelf => '已在書架';

  @override
  String get comicNoImages => '目前章節沒有可閱讀圖片';

  @override
  String comicReaderLoadFailed(String error) {
    return '載入閱讀器失敗：$error';
  }

  @override
  String get comicReaderNetworkFailure => '網路異常，請檢查後重試';

  @override
  String get comicReaderAuthFailure => '登入狀態已失效，請重新登入後重試';

  @override
  String get comicReaderServerFailure => '服務暫時不可用，請稍後重試';

  @override
  String get comicReaderParseFailure => '頁面結構異常，無法解析章節內容';

  @override
  String get comicReaderUnknownFailure => '載入章節失敗';

  @override
  String get comicReaderEpisodeUnavailable => '章節不存在或已被移除';

  @override
  String get comicBookmarkAdd => '新增書籤';

  @override
  String get comicBookmarkRemove => '取消書籤';

  @override
  String get comicBookmarkAdded => '已新增書籤';

  @override
  String get comicBookmarkRemoved => '已移除書籤';

  @override
  String get comicOpenSourceThread => '開啟原帖';

  @override
  String get comicSourceThreadUnavailable => '暫時無法定位原帖';

  @override
  String get comicMoreActions => '更多操作';

  @override
  String get comicReaderRefreshEpisode => '重新整理章節';

  @override
  String get comicReaderEpisodeRefreshed => '章節已重新整理';

  @override
  String get comicReaderRefreshFailed => '重新整理章節失敗，已保留目前內容';

  @override
  String get comicReaderRefreshNoImages => '未解析到圖片，已保留目前章節';

  @override
  String get comicMore => '更多';

  @override
  String get comicChapterList => '章節列表';

  @override
  String get comicChapterAction => '章節';

  @override
  String get comicCurrentChapter => '目前';

  @override
  String get comicDisplay => '顯示';

  @override
  String get comicDownloadCurrentImage => '下載目前圖片';

  @override
  String get comicPreviousEpisode => '上一話';

  @override
  String get comicNextEpisode => '下一話';

  @override
  String get comicFirstEpisode => '已是第一話';

  @override
  String get comicLastEpisode => '已是最後一話';

  @override
  String get comicMarkEpisodeRead => '標記本章已讀';

  @override
  String get comicMarkEpisodeUnread => '標記本章未讀';

  @override
  String get comicEpisodeMarkedRead => '已標記本章已讀';

  @override
  String get comicEpisodeMarkedUnread => '已標記本章未讀';

  @override
  String get comicSetCurrentPageCover => '將目前頁設為封面';

  @override
  String get comicCoverImageUnavailable => '目前頁圖片暫不可用，無法設為封面';

  @override
  String get comicCoverUpdateFailed => '封面更新失敗';

  @override
  String get comicCoverUpdated => '封面已更新';

  @override
  String get comicEpisodeSwitchFailed => '章節切換失敗，已保留目前章節';

  @override
  String get comicSetCoverFocus => '調整封面焦點';

  @override
  String comicNextChapterTitle(String title) {
    return '下一章：$title';
  }

  @override
  String get comicSwitchingEpisode => '正在切換章節';

  @override
  String get comicOpenNextEpisode => '點擊進入下一章';

  @override
  String get comicOpeningEpisode => '正在開啟章節';

  @override
  String get comicRefreshNoNewLinks => '未提取到新的章節連結';

  @override
  String comicRefreshCompleted(int insertedCount, int updatedCount) {
    String _temp0 = intl.Intl.pluralLogic(
      insertedCount,
      locale: localeName,
      other: '$insertedCount',
      zero: '0',
    );
    String _temp1 = intl.Intl.pluralLogic(
      updatedCount,
      locale: localeName,
      other: '$updatedCount',
      zero: '0',
    );
    return '章節重新整理完成：新增 $_temp0，更新 $_temp1';
  }

  @override
  String comicRefreshFailed(String error) {
    return '重新整理章節失敗：$error';
  }

  @override
  String get comicComment => '評論';

  @override
  String get comicCommentLoading => '評論載入中';

  @override
  String get comicCommentEmpty => '暫無評論';

  @override
  String get comicCommentUnavailable => '評論暫不可用';

  @override
  String get comicCommentOpen => '查看評論';

  @override
  String get comicCommentUnavailableFeedback => '無法查看評論';

  @override
  String get comicCommentContinue => '繼續滑動進入下一章';

  @override
  String get comicChapterCommentDockSetting => '顯示章尾評論懸浮按鈕';

  @override
  String get comicChapterCommentDockSemantics => '查看本章評論';

  @override
  String comicCommentContinueTo(String title) {
    return '繼續滑動進入：$title';
  }

  @override
  String get comicDownloadQueue => '快取佇列';

  @override
  String get comicDownloadQueueEmpty => '暫無快取工作';

  @override
  String get comicDownloadActive => '正在快取';

  @override
  String get comicDownloadPending => '等待快取';

  @override
  String get comicDownloadFailedSection => '快取失敗';

  @override
  String get comicDownloadCanceling => '正在取消';

  @override
  String get comicDownloadCancel => '取消快取';

  @override
  String get comicDownloadRemove => '移除任務';

  @override
  String get comicDownloadRetry => '重試';

  @override
  String comicDownloadQueuePosition(String episodeTitle, int position) {
    return '$episodeTitle · 第 $position 位';
  }

  @override
  String comicDownloadFailureDetail(String episodeTitle, String error) {
    return '$episodeTitle · $error';
  }

  @override
  String get comicDownloadResolvingImages => '正在解析圖片';

  @override
  String comicDownloadProgress(int completed, int total) {
    return '$completed/$total';
  }

  @override
  String comicDownloadCancelFailed(String error) {
    return '取消快取失敗：$error';
  }

  @override
  String comicDownloadRemoveFailed(String error) {
    return '移除任務失敗：$error';
  }

  @override
  String comicDownloadRetryFailed(String error) {
    return '重試失敗：$error';
  }

  @override
  String get comicDownloadWorkUnavailable => '漫畫作品不存在或已被移除';

  @override
  String get comicDownloadEpisodeUnavailable => '漫畫章節不存在或已被移除';

  @override
  String get comicDownloadNoImages => '章節沒有可快取圖片';

  @override
  String get comicDownloadImageFailed => '部分圖片快取失敗';

  @override
  String get comicDownloadStorageFailed => '快取檔案儲存失敗';

  @override
  String get comicDownloadUnknownFailure => '快取失敗，請重試';

  @override
  String novelUntitledWork(String novelId) {
    return '未命名小說（$novelId）';
  }

  @override
  String novelChapterFallbackTitle(String sourceTid) {
    return '章節 $sourceTid';
  }

  @override
  String get novelOriginalBadge => '原創';

  @override
  String get novelOpenInReader => '閱讀器';

  @override
  String get novelOpenSourcePost => '原帖';

  @override
  String novelSaveOpenModeFailed(String error) {
    return '儲存章節開啟方式失敗：$error';
  }

  @override
  String get novelSourceRouteDialogTitle => '無法定位原帖樓層';

  @override
  String get novelOpenThreadHome => '開啟帖子首頁';

  @override
  String get novelSourceRouteInvalidTid => '章節缺少有效的來源 TID';

  @override
  String get novelSourceRouteInvalidPid => '章節缺少有效的來源 PID';

  @override
  String novelSourceRouteLocatorFailed(String error) {
    return '原帖樓層定位失敗：$error';
  }

  @override
  String get novelSourceRouteEmptyResult => '原帖樓層定位結果為空';

  @override
  String get novelSourceRouteMismatchedResult => '原帖樓層定位結果與章節來源不一致';

  @override
  String get novelSourceRouteInvalidPage => '原帖樓層頁碼無效';

  @override
  String get novelHydrationRecoveringMetadata => '正在恢復小說來源資訊';

  @override
  String get novelHydrationPreparing => '正在準備章節';

  @override
  String novelHydrationCommitting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個章節',
      zero: '0 個章節',
    );
    return '正在儲存 $_temp0';
  }

  @override
  String novelHydrationLoadingPage(int currentPage, int acceptedCount) {
    String _temp0 = intl.Intl.pluralLogic(
      acceptedCount,
      locale: localeName,
      other: '$acceptedCount 章',
      zero: '0 章',
    );
    return '正在載入第 $currentPage 頁 · 已發現 $_temp0';
  }

  @override
  String novelHydrationLoadingPageOfTotal(
    int currentPage,
    int totalPages,
    int acceptedCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      acceptedCount,
      locale: localeName,
      other: '$acceptedCount 章',
      zero: '0 章',
    );
    return '正在載入第 $currentPage/$totalPages 頁 · 已發現 $_temp0';
  }

  @override
  String get novelHydrationMissingSource => '缺少小說來源資訊，無法載入章節';

  @override
  String get novelHydrationMissingPublisher => '來源帖子缺少有效的發佈者 ID';

  @override
  String get novelHydrationMissingTid => '小說缺少來源帖子 ID';

  @override
  String get novelHydrationMissingCheckpoint => '章節同步檢查點缺失，無法安全更新';

  @override
  String get novelHydrationInterrupted => '章節同步已中斷，請重試';

  @override
  String novelChapterLoadFailed(String error) {
    return '章節載入失敗：$error';
  }

  @override
  String get novelChapterLoadUnknown => '章節載入失敗，請重試';

  @override
  String get novelReaderNoChapters => '小說沒有可閱讀章節';

  @override
  String get novelReaderContentMissing => '章節正文暫不可用';

  @override
  String get novelReaderChapterUnavailable => '上次閱讀的章節已不可用，請從作品詳情重新選擇章節';

  @override
  String novelReaderLoadFailed(String error) {
    return '載入閱讀器失敗：$error';
  }

  @override
  String get novelDisplaySettings => '顯示設定';

  @override
  String get novelTypography => '排版';

  @override
  String get novelFontSize => '字號';

  @override
  String get novelLineSpacing => '間隔';

  @override
  String get novelPagePadding => '頁邊距';

  @override
  String get novelPageEffect => '翻頁動效';

  @override
  String get novelPageEffectSlide => '平移';

  @override
  String get novelPageEffectPaper => '紙頁翻動';

  @override
  String get novelPageEffectFade => '漸隱';

  @override
  String get novelPageEffectCover => '覆蓋';

  @override
  String get novelPageEffectStaggered => '段落接續';

  @override
  String get novelPageSpeed => '翻頁速度';

  @override
  String get novelPageSpeedRelaxed => '舒緩';

  @override
  String get novelPageSpeedStandard => '標準';

  @override
  String get novelPageSpeedBrisk => '俐落';

  @override
  String get novelTheme => '主題';

  @override
  String get novelThemeLight => '淺色';

  @override
  String get novelThemeSepia => '護眼';

  @override
  String get novelThemeDark => '深色';

  @override
  String get novelThemeFollowApp => '跟隨應用程式';

  @override
  String get novelThemePaperWhite => '紙白';

  @override
  String get novelThemeCream => '米黃';

  @override
  String get novelThemeSage => '淺綠';

  @override
  String get novelThemeGray => '灰色';

  @override
  String get novelThemeCharcoal => '深灰';

  @override
  String get novelThemeNightView => '夜覽';

  @override
  String get novelThemeInk => '黑色';

  @override
  String get novelBodyColor => '正文顏色';

  @override
  String get novelBodyColorFollowReadingTheme => '跟隨閱讀配色';

  @override
  String get novelBodyColorPreserveAuthor => '保留原帖顏色';

  @override
  String get novelBodyBrightness => '正文亮度';

  @override
  String get novelBackgroundTexture => '背景紋理';

  @override
  String get novelTextureSolid => '純色';

  @override
  String get novelTexturePaper => '紙紋';

  @override
  String get novelTextureGrain => '細顆粒';

  @override
  String get novelParagraphIndent => '段落縮進';

  @override
  String get novelParagraphIndentIncrease => '增加段落縮進';

  @override
  String get novelParagraphIndentKeep => '保持原狀';

  @override
  String get novelParagraphIndentRemove => '去除段落縮進';

  @override
  String get novelReading => '閱讀';

  @override
  String get novelReadingMode => '閱讀模式';

  @override
  String get novelConversionMode => '簡繁';

  @override
  String get novelSafeContent => '安全顯示正文';

  @override
  String get novelChapterInteractionsDockSetting => '顯示章末互動懸浮按鈕';

  @override
  String get novelChapterInteractionsSettingSaveFailed => '按鈕設定儲存失敗，已還原先前設定';

  @override
  String get novelConversionOriginal => '原文';

  @override
  String get novelConversionSimplified => '簡體';

  @override
  String get novelConversionTraditional => '繁體';

  @override
  String get novelFlowScroll => '滾動';

  @override
  String get novelFlowPagedLtr => '分頁 LTR';

  @override
  String get novelFlowPagedRtl => '分頁 RTL';

  @override
  String get novelBookmarkAdd => '新增章節書籤';

  @override
  String get novelBookmarkRemove => '移除章節書籤';

  @override
  String get novelBookmarkAdded => '已新增書籤';

  @override
  String get novelBookmarkRemoved => '已移除書籤';

  @override
  String get novelOpenSourceThread => '開啟原帖';

  @override
  String get novelViewChapterInteractions => '查看本章點評與評分';

  @override
  String get novelViewChapterInteractionsSemantics => '查看本章正文後的點評與評分';

  @override
  String get novelOpeningChapterInteractions => '正在開啟本章點評與評分…';

  @override
  String get novelSaveReadingProgressFailed => '儲存閱讀進度失敗，請重試';

  @override
  String get novelCatalog => '目錄';

  @override
  String get novelDisplay => '顯示';

  @override
  String get novelPageCountPending => '計算中';

  @override
  String get novelPositionChanged => '位置已變更，已保留目前頁';

  @override
  String get novelChapterSwitchFailed => '章節切換失敗，已保留目前章節';

  @override
  String get novelReturnToScrollFailed => '切回滾動模式失敗';

  @override
  String get novelSaveDisplaySettingsFailed => '顯示設定儲存失敗';

  @override
  String get novelLinkOpenFailed => '連結開啟失敗';

  @override
  String get novelImageLinkCopied => '圖片連結已複製';

  @override
  String get novelWorkUpdateFailed => '作品更新失敗，已保留目前章節';

  @override
  String get novelSearchChapters => '搜尋章節';

  @override
  String get novelNoMatchingChapters => '沒有符合的章節';

  @override
  String get novelBookmark => '書籤';

  @override
  String get novelCurrent => '目前';

  @override
  String get novelLastRead => '上次閱讀';

  @override
  String novelNextChapter(String title) {
    return '下一章：$title';
  }

  @override
  String get novelChapterUnavailable => '章節暫時無法顯示';

  @override
  String get novelUpdateWork => '更新作品';

  @override
  String get novelPagedWindowUnavailable => '目前視窗無法產生分頁版面';

  @override
  String get novelPagedPreparing => '正在準備分頁正文';

  @override
  String get novelPagedCalculating => '正在計算分頁版面';

  @override
  String get novelPagedNoContent => '本章沒有可顯示的正文';

  @override
  String get novelPagedRestoringPosition => '正在恢復閱讀位置';

  @override
  String get novelPagedLayoutFailed => '分頁版面失敗';

  @override
  String get novelPagedWaitingForPage => '正在準備目標頁…';

  @override
  String get novelPagedWaitTimedOut => '目標頁尚未準備好，請重試';

  @override
  String get novelPagedBackgroundPaused => '後續分頁已暫停，目前頁面仍可閱讀';

  @override
  String get novelReturnToScroll => '回到滾動';

  @override
  String novelPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 頁',
      zero: '0 頁',
    );
    return '$_temp0';
  }

  @override
  String novelPageSemantics(
    String chapterTitle,
    int currentPage,
    String totalPages,
  ) {
    return '$chapterTitle，第 $currentPage 頁，共 $totalPages';
  }

  @override
  String novelPageValue(int currentPage, String totalPages) {
    return '第 $currentPage 頁，共 $totalPages';
  }

  @override
  String novelNextPageSemantics(int page) {
    return '下一頁，第 $page 頁';
  }

  @override
  String novelPreviousPageSemantics(int page) {
    return '上一頁，第 $page 頁';
  }

  @override
  String novelPageIndicator(int currentPage, String totalPages) {
    return '$currentPage / $totalPages';
  }

  @override
  String novelReadingStatusChapter(int current, int total) {
    return '第 $current / $total 章';
  }

  @override
  String novelReadingStatusVertical(int percent, int count) {
    return '本章 $percent% · 剩 $count 頁';
  }

  @override
  String novelReadingStatusVerticalApprox(int percent, int count) {
    return '本章 $percent% · 約剩 $count 頁';
  }

  @override
  String novelReadingStatusVerticalEnd(int percent) {
    return '本章 $percent% · 本章完';
  }

  @override
  String novelReadingStatusPaged(int current, int total) {
    return '第 $current / $total 頁';
  }

  @override
  String novelReadingStatusPagedPending(int current) {
    return '第 $current 頁 · 計算中';
  }

  @override
  String novelChapterTurnContinue(String direction) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'next': '繼續滑動進入下一章',
      'previous': '繼續滑動進入上一章',
      'other': '繼續滑動切換章節',
    });
    return '$_temp0';
  }

  @override
  String novelChapterTurnRelease(String direction, String title) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'next': '鬆手進入下一章 · $title',
      'previous': '鬆手進入上一章 · $title',
      'other': '鬆手切換章節 · $title',
    });
    return '$_temp0';
  }

  @override
  String novelPageOfTotalSemantics(int page, int total) {
    return '第 $page 頁，共 $total 頁';
  }

  @override
  String get libraryOperationWorkNotFound => '作品不存在或已被移除';

  @override
  String get libraryOperationChapterNotFound => '章節不存在或已被移除';

  @override
  String get libraryOperationUnsupported => '目前模組不支援此操作';

  @override
  String get libraryOperationCacheWriteFailed => '快取寫入失敗，請重試';

  @override
  String get libraryOperationDefaultCategoryImmutable => '系統分類不能修改或刪除';

  @override
  String get moreTitle => '更多';

  @override
  String get moreMyProfile => '我的資料';

  @override
  String get moreMyMessages => '我的訊息';

  @override
  String get profileOpenNative => '開啟原生資料頁';

  @override
  String get moreMyProfileSignedOutSubtitle => '登入後查看個人資料、訊息提醒';

  @override
  String moreMyProfileSubtitle(String username) {
    return '$username 的資料與訊息提醒';
  }

  @override
  String get moreUnusedImages => '未使用圖片管理';

  @override
  String get moreUnusedImagesSubtitle => '查看並刪除尚未用於帖子的上傳圖片';

  @override
  String get moreLogin => '登入';

  @override
  String get moreAccountSignedOut => '未登入';

  @override
  String get moreAccountSignedIn => '已登入';

  @override
  String get moreAccountChecking => '正在確認登入狀態…';

  @override
  String moreAccountCredits(String value) {
    return '總積分：$value';
  }

  @override
  String get moreAccountThreads => '主題';

  @override
  String get moreAccountReplies => '回覆';

  @override
  String get moreAccountCreditLabel => '積分';

  @override
  String moreAccountStatistic(String label, String value) {
    return '$label：$value';
  }

  @override
  String get moreAccountUnavailable => '—';

  @override
  String moreAccountGroup(String name) {
    return '使用者群組：$name';
  }

  @override
  String moreAccountAvatar(String name) {
    return '$name的頭像';
  }

  @override
  String moreAccountOpenProfile(String name) {
    return '查看$name的資料';
  }

  @override
  String get moreAccountLoadFailed => '資料暫時無法載入';

  @override
  String get moreLoginSubtitle => '登入論壇帳號並同步登入狀態';

  @override
  String get moreLogout => '登出';

  @override
  String get moreLogoutSubtitle => '登出目前論壇帳號';

  @override
  String moreLogoutSubtitleUsername(String username) {
    return '目前帳號：$username';
  }

  @override
  String get moreLogoutConfirmTitle => '登出';

  @override
  String get moreLogoutConfirmBody => '登出後會清除本地論壇登入狀態。';

  @override
  String get moreLogoutSuccess => '已登出';

  @override
  String moreLogoutFailed(String error) {
    return '登出失敗：$error';
  }

  @override
  String moreForumCurrentMode(String mode) {
    return '目前：$mode';
  }

  @override
  String get moreAppearance => '外觀與文字';

  @override
  String moreCurrentTheme(String theme) {
    return '目前：$theme';
  }

  @override
  String get moreColorThemeSectionTitle => '配色主題';

  @override
  String get moreAppearanceModeSectionTitle => '外觀模式';

  @override
  String get moreNavigationSectionTitle => '導覽與底欄';

  @override
  String get moreNavigationStyleImmersive => '沉浸式';

  @override
  String get moreNavigationStyleLegacy => '舊式';

  @override
  String get moreNavigationStyleImmersiveDescription => '正文延伸到懸浮底欄後方，底欄以覆蓋層顯示。';

  @override
  String get moreNavigationStyleLegacyDescription =>
      '底欄佔用頁面底部空間，切換樣式保留目前頁面與捲動位置。';

  @override
  String get moreNavigationSwipeTitle => '底欄滑動切換';

  @override
  String get moreNavigationSwipeDescription => '在底欄左右拖曳切換入口，放開後切頁。';

  @override
  String get moreNavigationSwipeUnavailable => '僅沉浸式底欄支援滑動切換。';

  @override
  String get moreGlassSectionTitle => '玻璃效果';

  @override
  String get moreGlassLevelOff => '關閉';

  @override
  String get moreGlassLevelStandard => '標準';

  @override
  String get moreGlassLevelEnhanced => '增強';

  @override
  String get moreGlassDescription =>
      '標準檔為底欄提供有色磨砂和邊緣高光，增強檔疊加色散與更強的邊緣光學；關閉時使用主題實色。';

  @override
  String get moreThemeFamilyWarmPaper => '暖紙';

  @override
  String get moreThemeFamilyMoonWhite => '月白';

  @override
  String get moreThemeFamilyPlumPurple => '梅紫';

  @override
  String get moreThemeFamilyWarmPaperDescription => '溫暖柔和的米色與褐色配色';

  @override
  String get moreThemeFamilyMoonWhiteDescription => '清冷克制的月白與藍灰配色';

  @override
  String get moreThemeFamilyPlumPurpleDescription => '溫潤沉靜的煙粉與梅紫配色';

  @override
  String moreThemeSummary(String family, String mode) {
    return '$family · $mode';
  }

  @override
  String get moreThemeLight => '日間';

  @override
  String get moreThemeDark => '夜間';

  @override
  String get moreThemeSystem => '跟隨系統';

  @override
  String get moreThemeDescriptionLight => '始終使用日間外觀';

  @override
  String get moreThemeDescriptionDark => '始終使用夜間外觀';

  @override
  String get moreThemeDescriptionSystem => '根據系統設定切換日間或夜間外觀';

  @override
  String moreThemeSaveFailed(String error) {
    return '主題設定儲存失敗：$error';
  }

  @override
  String get moreNavigationManagement => '導覽列管理';

  @override
  String moreVisibleNavigationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項',
      zero: '0 項',
    );
    return '已顯示 $_temp0';
  }

  @override
  String get moreNavigationRestoreDefault => '恢復預設';

  @override
  String get moreNavigationRetry => '重試';

  @override
  String get moreNavigationDragToReorder => '拖曳排序';

  @override
  String get moreNavigationMinimumOneRequired => '至少保留一個導覽項目';

  @override
  String get moreNavigationSaveFailed => '導覽列設定儲存失敗';

  @override
  String get moreDataAndStorage => '資料與儲存空間';

  @override
  String get moreDataAndStorageSubtitle => '管理快取與離線內容';

  @override
  String get moreDownloadQueue => '快取佇列';

  @override
  String get moreDownloadParsingImages => '正在解析圖片';

  @override
  String moreDownloadActiveProgress(
    String comicTitle,
    String episodeTitle,
    String progress,
    int waitingCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      waitingCount,
      locale: localeName,
      other: ' · 等待 $waitingCount',
      zero: '',
    );
    return '正在快取《$comicTitle》 $episodeTitle · $progress$_temp0';
  }

  @override
  String moreDownloadWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個工作',
      zero: '0 個工作',
    );
    return '等待快取 · $_temp0';
  }

  @override
  String moreDownloadFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個工作快取失敗',
      zero: '0 個工作快取失敗',
    );
    return '$_temp0';
  }

  @override
  String get moreDownloadEmpty => '目前沒有快取工作';

  @override
  String get moreAbout => '關於';

  @override
  String get moreAboutSubtitle => '應用程式資訊';

  @override
  String moreAboutVersion(String version) {
    return '版本 $version';
  }

  @override
  String moreAboutVersionWithBuild(String version, String buildNumber) {
    return '版本 $version ($buildNumber)';
  }

  @override
  String get moreAboutVersionLoading => '版本讀取中';

  @override
  String get moreAboutVersionSection => '版本';

  @override
  String get moreAboutReleaseNotes => '更新日誌';

  @override
  String get moreAboutProjectSection => '專案';

  @override
  String get moreAboutGitHub => 'GitHub 儲存庫';

  @override
  String get moreAboutOpenGitHubFailed => '無法開啟 GitHub 儲存庫';

  @override
  String get moreDebugQuillComposer => 'Quill Composer 原型';

  @override
  String get moreDebugQuillComposerSubtitle => '驗證所見即所得的 Discuz BBCode 轉換';

  @override
  String get moreDebugHtmlRenderer => 'HTML 正文渲染原型';

  @override
  String get moreDebugHtmlRendererSubtitle => '驗證複雜正文 HTML 的原生渲染';

  @override
  String moreStorageLoadFailed(String error) {
    return '載入資料與儲存設定失敗：$error';
  }

  @override
  String get moreStorageClearCache => '清理快取';

  @override
  String get moreStorageClear => '清理';

  @override
  String get moreStorageCacheDescription =>
      '清理 HTML、解析快照與一般圖片快取；長期快取、封面、離線內容和使用者資料會保留。';

  @override
  String get moreStorageLocation => '儲存位置';

  @override
  String get moreStorageDefaultLocation => '預設位置';

  @override
  String get moreStorageCustomLocation => '自訂位置';

  @override
  String get moreStorageChooseDirectory => '選擇自訂目錄';

  @override
  String get moreStorageRestoreDefault => '恢復預設';

  @override
  String get moreStorageMigrationTitle => '儲存位置遷移';

  @override
  String get moreStorageMigrationInProgress => '正在將離線內容遷移到預設儲存位置';

  @override
  String get moreStorageMigrationDataSafe => '遷移完成前仍會保留並使用原位置的資料，請勿移動相關檔案。';

  @override
  String get moreStorageMigrationInsufficientSpace =>
      '預設儲存位置空間不足。原位置的資料仍然可用，請釋放空間後重試';

  @override
  String get moreStorageMigrationLocationUnavailable =>
      '無法存取原位置或預設儲存位置。原位置的資料仍然保留，請檢查儲存權限後重試';

  @override
  String get moreStorageMigrationConflict =>
      '預設儲存位置存在衝突內容或目錄結構無法安全遷移。原位置的資料仍然可用，請處理衝突後重試';

  @override
  String get moreStorageMigrationFailed => '儲存位置遷移尚未完成。原位置的資料仍然可用，請稍後重試';

  @override
  String get moreStorageMigrationCleanupPending =>
      '預設儲存位置已經生效，但原位置的已驗證副本尚未清理完成。快取功能可正常使用';

  @override
  String get moreStorageMigrationRetry => '重試遷移';

  @override
  String moreStorageMaximumCache(String size) {
    return '最大快取：$size';
  }

  @override
  String get moreStorageNoticeCachePartiallyCleared => '部分快取清理失敗，請稍後重試';

  @override
  String get moreStorageNoticeCacheCleared => '已清理一般快取，長期快取、離線內容與使用者資料已保留';

  @override
  String get moreStorageNoticeCacheLimitUpdated => '最大快取已更新';

  @override
  String get moreStorageNoticeDirectoryNotSelected => '未選擇目錄';

  @override
  String get moreStorageNoticeLocationUpdated => '儲存位置已更新';

  @override
  String get moreStorageNoticeDefaultRestored => '已恢復預設儲存位置';

  @override
  String get moreStorageNoticeUsageReloaded => '儲存統計已重新整理';

  @override
  String moreStorageNoticeDiagnosticsExported(String path) {
    return '快取診斷已匯出：$path';
  }

  @override
  String get moreStorageUsageOverview => '快取與資料總覽';

  @override
  String moreStorageUsageTotal(String size) {
    return '應用程式資料總計：$size';
  }

  @override
  String get moreStorageReloadUsage => '重新統計';

  @override
  String get moreStorageExportDiagnostics => '快取診斷匯出';

  @override
  String get moreStorageBucketImageCache => '圖片快取';

  @override
  String get moreStorageBucketLibraryCover => '書架封面資產';

  @override
  String get moreStorageBucketPageCache => '頁面快取';

  @override
  String get moreStorageBucketLibraryMetadata => '書架資料';

  @override
  String get moreStorageBucketHistory => '瀏覽記錄';

  @override
  String get moreStorageBucketComposerDraft => '草稿';

  @override
  String get moreStorageBucketDownload => '離線內容';

  @override
  String get moreStorageBucketFontLibrary => '匯入字型';

  @override
  String get moreStorageBucketAppSettings => '應用程式設定';

  @override
  String get moreStorageCategoryClearable => '可清理快取';

  @override
  String get moreStorageCategorySticky => '長期快取';

  @override
  String get moreStorageCategoryProtected => '受保護/離線內容';

  @override
  String moreStorageImageRole(String role, String qualifier) {
    return '$role$qualifier';
  }

  @override
  String get moreStorageImageQualifierRecentReader => '（最近閱讀）';

  @override
  String get moreStorageImageQualifierSticky => '（低淘汰）';

  @override
  String get moreStorageImageQualifierProtected => '（受保護）';

  @override
  String get moreStorageImageQualifierDownloaded => '（已快取）';

  @override
  String get moreStorageImageCover => '封面';

  @override
  String get moreStorageImageCustomCover => '自訂封面';

  @override
  String get moreStorageImageComicPage => '漫畫頁';

  @override
  String get moreStorageImageNovelInline => '小說正文圖';

  @override
  String get moreStorageImageThreadInline => '帖子圖片';

  @override
  String get moreStorageImageThreadAttachment => '帖子附件圖';

  @override
  String get moreStorageImageAvatar => '頭像';

  @override
  String get moreStorageImageRemoteSmiley => '表情圖片';

  @override
  String get moreStorageImageForumHead => '論壇頭圖';

  @override
  String get moreStorageImageForumIcon => '論壇圖示';

  @override
  String get moreStorageImageBlogInline => '日誌圖片';

  @override
  String get moreStorageImageComposerUnusedAttachment => '未使用上傳圖片';

  @override
  String get moreStorageImageUnknown => '未分類圖片';

  @override
  String get moreStorageDocumentForum => '論壇首頁';

  @override
  String get moreStorageDocumentForumDisplay => '帖子列表';

  @override
  String get moreStorageDocumentThread => '帖子詳情';

  @override
  String get moreStorageDocumentTag => '標籤頁';

  @override
  String get moreStorageDocumentProfile => '個人資料';

  @override
  String get moreStorageDocumentBlog => '日誌';

  @override
  String get moreStorageDocumentUnknown => '頁面';

  @override
  String moreStorageDocumentHtml(String owner, int count) {
    return '$owner HTML（$count）';
  }

  @override
  String moreStorageSnapshot(String snapshotType, int count) {
    return '$snapshotType快照（$count）';
  }

  @override
  String get moreStorageSnapshotForumHome => '論壇首頁';

  @override
  String get moreStorageSnapshotForumDisplay => '帖子列表';

  @override
  String get moreStorageSnapshotThreadDetail => '帖子詳情';

  @override
  String get moreStorageSnapshotUnknown => '頁面解析';

  @override
  String moreStorageComposerDraft(int count) {
    return '發文/回覆草稿（$count）';
  }

  @override
  String get moreStorageDownloadComics => '漫畫離線快取';

  @override
  String get moreStorageDownloadNovels => '小說離線內容';

  @override
  String get moreStorageDownloadFavorites => '收藏快照';

  @override
  String get moreStorageDatabase => '本機資料庫';

  @override
  String moreStorageLibraryCount(String kind, int count) {
    return '$kind：$count';
  }

  @override
  String get moreStorageLibraryComics => '漫畫作品';

  @override
  String get moreStorageLibraryComicEpisodes => '漫畫章節';

  @override
  String get moreStorageLibraryNovels => '小說作品';

  @override
  String get moreStorageLibraryNovelEpisodes => '小說章節';

  @override
  String get moreStorageLibraryFavorites => '收藏帖子';

  @override
  String get moreStorageLibraryWorkState => '作品狀態';

  @override
  String get moreStorageLibraryEpisodeState => '章節狀態';

  @override
  String get moreStorageHistoryDatabase => '記錄資料庫';

  @override
  String moreStorageHistoryEntries(int count) {
    return '瀏覽記錄：$count';
  }

  @override
  String get threadControlsTitle => '帖子懸浮操作';

  @override
  String get threadControlsCompact => '精簡操作列';

  @override
  String get threadControlsSide => '精簡列停靠位置';

  @override
  String get threadControlsLeft => '左側';

  @override
  String get threadControlsRight => '右側';

  @override
  String get threadControlsFavorite => '精簡列顯示收藏';

  @override
  String get threadControlsNavigation => '顯示樓層導覽';

  @override
  String get threadControlsSingleNavigation => '使用單鍵切換樓層';

  @override
  String get threadControlsHoldToFirst => '單鍵長按回到首樓';

  @override
  String get threadControlsHoldToFirstHint => '關閉時長按切換樓層方向';

  @override
  String get threadControlsHideOnScroll => '向下捲動時隱藏操作列';

  @override
  String get threadControlsHideOnScrollHint => '向上捲動時恢復，預設關閉';

  @override
  String get threadExpandRatingsByDefault => '預設展開帖子評分';

  @override
  String get threadExpandRatingsByDefaultHint => '關閉後評分預設折疊為摘要，點擊可展開詳情';

  @override
  String get threadControlsSaveFailed => '儲存失敗，已恢復上次設定';

  @override
  String get threadControlsJumpPage => '跳頁';

  @override
  String get threadControlsPreviousPost => '上一樓';

  @override
  String get threadControlsNextPost => '下一樓';

  @override
  String get threadControlsFirstPost => '回到首樓';

  @override
  String threadControlsPageSummary(int page, int total) {
    return '第 $page / $total 頁';
  }

  @override
  String threadControlsPageUnknown(int page) {
    return '第 $page 頁，總頁數未知';
  }

  @override
  String get threadControlsPageInput => '輸入頁碼';

  @override
  String get threadControlsInvalidPage => '請輸入有效頁碼';

  @override
  String get threadControlsReplyPrompt => '說點什麼…';

  @override
  String get threadDetailTitle => '帖子詳情';

  @override
  String get threadDetailLoading => '正在讀取帖子';

  @override
  String get threadDetailPageLoading => '載入中…';

  @override
  String get threadDetailRefresh => '重新整理帖子詳情';

  @override
  String get threadDetailOnlyAuthor => '只看該作者';

  @override
  String get threadDetailAllPosts => '顯示全部樓層';

  @override
  String get threadDetailReverseOrder => '倒序瀏覽';

  @override
  String get threadDetailNormalOrder => '正序瀏覽';

  @override
  String threadDetailReplyCount(int count) {
    return '回覆 $count';
  }

  @override
  String get threadDetailReplyOrder => '回覆順序';

  @override
  String get threadDetailAscendingOrder => '正序';

  @override
  String get threadDetailDescendingOrder => '倒序';

  @override
  String get threadDetailPreviousPage => '上一頁';

  @override
  String get threadDetailNextPage => '下一頁';

  @override
  String get threadDetailNoMore => '沒有更多';

  @override
  String threadDetailPage(int page) {
    return '第$page頁';
  }

  @override
  String get threadDetailReply => '回覆';

  @override
  String get threadDetailReplyPost => '回覆帖子';

  @override
  String get threadDetailEdit => '編輯';

  @override
  String get threadDetailShare => '分享';

  @override
  String get threadDetailCopyLink => '複製連結';

  @override
  String get threadDetailPostLink => '帖子連結';

  @override
  String get threadDetailFloorLink => '樓層連結';

  @override
  String get threadDetailCopyFloorLink => '複製樓層連結';

  @override
  String get threadDetailCopyFloorLinkFailed => '樓層連結複製失敗';

  @override
  String get threadDetailExternalLink => '外部連結';

  @override
  String get threadDetailHomeLink => '首頁連結';

  @override
  String get threadDetailReplyLink => '樓層回覆連結';

  @override
  String threadDetailCopySuccess(String target) {
    return '$target已複製';
  }

  @override
  String get threadDetailFavorite => '收藏帖子';

  @override
  String get threadDetailUnfavorite => '已收藏';

  @override
  String get threadDetailOpenSource => '開啟原帖';

  @override
  String get threadDetailMore => '更多';

  @override
  String get threadDetailDisplaySettings => '顯示設定';

  @override
  String get threadTopicTagFallback => '標籤';

  @override
  String threadBlacklistCollapsed(String name) {
    return '已屏蔽使用者「$name」的樓層';
  }

  @override
  String threadBlacklistCollapsedFloor(int number) {
    return '#$number 樓層';
  }

  @override
  String get threadBlacklistExpandOnce => '本次展開';

  @override
  String get blacklistAuthorGateTitle => '主題作者已屏蔽';

  @override
  String get blacklistAuthorGateMessage =>
      '該主題的作者在你的網頁版黑名單中。可在內容屏蔽中核對，解除仍在網頁版名單完成。';

  @override
  String get blacklistAuthorGateViewOnce => '本次查看';

  @override
  String get threadDetailBackHome => '返回首頁';

  @override
  String get threadDetailSelectCopy => '選擇複製';

  @override
  String get threadDetailCopyAll => '全部複製';

  @override
  String threadDetailLoadFailed(String error) {
    return '帖子詳情載入失敗：$error';
  }

  @override
  String threadDetailRefreshFailed(String error) {
    return '重新整理帖子詳情失敗：$error';
  }

  @override
  String threadDetailPageLoadFailed(String error) {
    return '頁面載入失敗：$error';
  }

  @override
  String get threadDetailFloorLocatorFailed => '樓層定位失敗，已開啟帖子';

  @override
  String get threadDetailUidMissing => '使用者 UID 缺失';

  @override
  String get threadFavoriteSuccess => '收藏成功';

  @override
  String get threadFavoriteSuccessSyncFailed => '收藏成功，但收藏書架同步失敗';

  @override
  String threadFavoriteFailed(String error) {
    return '收藏操作失敗：$error';
  }

  @override
  String get threadLoginRequired => '請先登入後再操作';

  @override
  String get threadPermissionDenied => '沒有執行此操作的權限';

  @override
  String get threadUnsupported => '目前暫不支援此操作';

  @override
  String get threadDetailAnonymous => '匿名';

  @override
  String get threadDetailImageLink => '圖片連結';

  @override
  String get threadDetailPostBody => '正文';

  @override
  String get threadPollVote => '投票';

  @override
  String get threadPollCopyOptionText => '複製選項文字';

  @override
  String get threadPollOptionText => '選項文字';

  @override
  String get threadPollOptionActions => '顯示選項操作';

  @override
  String get threadPollCopyOptionFailed => '選項文字複製失敗，請重試';

  @override
  String get threadPollMultipleChoice => '可複選';

  @override
  String get threadPollDeadline => '截止時間';

  @override
  String get threadPollResults => '投票結果';

  @override
  String get threadPollSubmit => '提交';

  @override
  String get threadPollSubmitting => '投票中…';

  @override
  String threadPollSelectedCount(int count) {
    return '已選 $count 項';
  }

  @override
  String threadPollParticipants(int count) {
    return '$count 人參與';
  }

  @override
  String threadPollMaxChoices(int count) {
    return '最多可選 $count 項';
  }

  @override
  String get threadPollSelectOption => '請選擇投票選項';

  @override
  String get threadPollVoteSuccess => '投票成功';

  @override
  String get threadPollVoteAlreadyVoted => '已經投過票';

  @override
  String get threadPollVoteClosed => '投票已關閉';

  @override
  String get threadPollVoteExpired => '投票已過期';

  @override
  String get threadPollVoteTooMany => '選擇的選項超過投票上限';

  @override
  String get threadPollVoteUnavailable => '目前投票不可用';

  @override
  String get threadPollVoteInvalidSelection => '投票選項無效，請重新選擇';

  @override
  String get threadPollVoteSessionExpired => '工作階段已過期，請重新整理後再試';

  @override
  String get threadPollVoteOutcomeUnknown => '無法確認投票結果，請重新整理帖子後再決定是否重試';

  @override
  String threadPollVoteFailed(String error) {
    return '投票失敗：$error';
  }

  @override
  String threadPollVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 票',
      zero: '0 票',
    );
    return '$_temp0';
  }

  @override
  String get threadRatingTitle => '評分';

  @override
  String get threadRatingSubmit => '確定';

  @override
  String get threadRatingScore => '積分';

  @override
  String get threadRatingReasonHint => '評分理由';

  @override
  String get threadRatingNotifyAuthor => '通知作者';

  @override
  String threadRatingRange(int min, int max) {
    return '範圍 $min~$max';
  }

  @override
  String threadRatingRangeWithRemaining(String range, int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining',
      zero: '0',
    );
    return '$range，今日剩餘 $_temp0';
  }

  @override
  String threadRatingRemaining(int count) {
    return '今日剩餘 $count';
  }

  @override
  String get threadRatingParticipants => '參與人數';

  @override
  String threadRatingParticipantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '參與人數 $count',
      zero: '參與人數 0',
    );
    return '$_temp0';
  }

  @override
  String get threadRatingPoints => '積分';

  @override
  String get threadRatingReason => '理由';

  @override
  String get threadRatingLoadFailed => '完整評分載入失敗';

  @override
  String get threadRatingRetry => '重試載入完整評分';

  @override
  String get threadRatingExpand => '展開完整評分';

  @override
  String get threadRatingUnknownUser => '使用者';

  @override
  String get threadRatingSuccess => '評分成功';

  @override
  String get threadRatingOutcomeUnknown => '評分結果暫時無法確認，請重新整理後查看';

  @override
  String threadRatingFailed(String error) {
    return '評分失敗：$error';
  }

  @override
  String get threadCommentTitle => '點評';

  @override
  String get threadCommentLoadMore => '載入更多點評';

  @override
  String get threadCommentLoadingMore => '正在載入點評…';

  @override
  String get threadCommentLoadFailed => '點評載入失敗，可重試';

  @override
  String get threadCommentLoginRequired => '請先登入後查看後續點評';

  @override
  String get threadCommentPermissionDenied => '目前帳號無法查看後續點評';

  @override
  String get threadCommentRetry => '重試載入點評';

  @override
  String get threadInteractionsEmpty => '暫無可顯示的點評與評分';

  @override
  String get threadCommentSubmit => '發佈';

  @override
  String get threadCommentContent => '點評內容';

  @override
  String get threadCommentSuccess => '點評成功';

  @override
  String get threadCommentOutcomeUnknown => '點評結果暫時無法確認，請重新整理後查看';

  @override
  String threadCommentFailed(String error) {
    return '點評失敗：$error';
  }

  @override
  String get threadReplyContentRequired => '請輸入回覆內容';

  @override
  String get threadReplySuccess => '回覆成功';

  @override
  String threadReplyFailed(String error) {
    return '回覆失敗：$error';
  }

  @override
  String get threadAttachmentOpen => '開啟附件';

  @override
  String get threadImageSave => '儲存圖片';

  @override
  String get threadImageDownload => '下載目前圖片';

  @override
  String get threadImageReaderTitle => '圖片閱讀';

  @override
  String get threadImageDisplay => '顯示';

  @override
  String get imageLightboxClose => '關閉';

  @override
  String get imageLightboxFitWidth => '適合寬度';

  @override
  String get imageLightboxResetZoom => '還原全覽';

  @override
  String get imageLightboxCopyLink => '複製圖片連結';

  @override
  String get threadHtmlConversionOriginal => '原文';

  @override
  String get threadHtmlConversionSimplified => '簡體';

  @override
  String get threadHtmlConversionTraditional => '繁體';

  @override
  String get threadHtmlConversionSettings => '閱讀設定';

  @override
  String get threadHtmlFontSize => '字號';

  @override
  String get threadHtmlLineSpacing => '間隔';

  @override
  String get threadHtmlPreserveAuthorFontSize => '保留作者字號';

  @override
  String get threadHtmlReset => '恢復預設';

  @override
  String get threadHtmlCollapseContent => '摺疊內容';

  @override
  String get threadHtmlCollapseExpanded => '收起摺疊內容';

  @override
  String get threadHtmlCollapseCollapsed => '展開摺疊內容';

  @override
  String get threadHtmlRenderFailed => '正文渲染失敗，可長按樓層複製正文或開啟原帖查看';

  @override
  String get threadSelectionCopyTitle => '選擇複製';

  @override
  String get selectionOpenForumLink => '開啟連結';

  @override
  String get threadDetailScrollTop => '滾動到頂部';

  @override
  String get threadQuickScrollDragHint => '長按拖曳，放開後吸附到左下角或右下角';

  @override
  String get threadQuickScrollMoveLeft => '移動到左下角';

  @override
  String get threadQuickScrollMoveRight => '移動到右下角';

  @override
  String get threadQuickScrollPositionSaveFailed => '按鈕位置儲存失敗，已恢復先前的位置';

  @override
  String get threadDetailScrollBottom => '滾動到底部';

  @override
  String get commonUse => '使用';

  @override
  String get commonReset => '重置';

  @override
  String get composerBold => '粗體';

  @override
  String get composerItalic => '斜體';

  @override
  String get composerUnderline => '底線';

  @override
  String get composerStrikethrough => '刪除線';

  @override
  String get composerTextColor => '字體色';

  @override
  String get composerBackgroundColor => '背景色';

  @override
  String get composerLink => '連結';

  @override
  String get composerFontSize => '字號';

  @override
  String get composerAlignment => '對齊';

  @override
  String get composerQuote => '引用';

  @override
  String get composerImage => '圖片';

  @override
  String get composerSticker => '表情';

  @override
  String get composerCollapse => '摺疊';

  @override
  String get composerCollapseTitleHint => '輸入摺疊標題';

  @override
  String get composerCollapseCreateTitle => '新增摺疊';

  @override
  String get composerCollapseEditTitle => '編輯摺疊';

  @override
  String get composerCollapseBodyHint => '輸入摺疊正文';

  @override
  String get composerCollapseDiscardTitle => '放棄摺疊修改？';

  @override
  String get composerCollapseDiscardBody => '標題和正文的修改將不會儲存。';

  @override
  String get composerCollapseDiscardConfirm => '放棄修改';

  @override
  String get composerCollapseDeleteTitle => '刪除這個摺疊？';

  @override
  String get composerCollapseDeleteBody => '摺疊標題和正文將從帖子內容中刪除。';

  @override
  String get composerCollapseConflict => '帖子正文已更新，無法套用本次摺疊修改。請複製內容後重新開啟';

  @override
  String get composerFormat => '格式';

  @override
  String get composerPreview => '預覽';

  @override
  String get composerSourceMode => '原始碼';

  @override
  String get composerVisualMode => '返回編輯';

  @override
  String get composerMore => '更多';

  @override
  String get composerMoreSettings => '更多設定';

  @override
  String get composerUseSignature => '使用個人簽名';

  @override
  String get composerResetDraft => '重置草稿';

  @override
  String get composerResetDraftTitle => '重置草稿？';

  @override
  String get composerResetDraftBody => '目前編輯內容和已選圖片將被清空，且無法復原。';

  @override
  String get composerContinueEditing => '繼續編輯';

  @override
  String get composerSaveDraftAndLeave => '儲存草稿並離開';

  @override
  String get composerRestoredDraft => '已復原未送出草稿';

  @override
  String get postingRestoredDraftWithTags => '已復原未送出的草稿，請注意已復原的主題標籤';

  @override
  String composerPendingAttachment(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張圖片已上傳，請選擇位置後點選圖片按鈕重新插入',
      zero: '圖片已上傳，請選擇位置後點選圖片按鈕重新插入',
    );
    return '$_temp0';
  }

  @override
  String get composerPendingAttachmentSelectionExpired =>
      '目前選取範圍無法安全復原，請重新選擇位置';

  @override
  String composerUploadingImages(int current, int total) {
    return '正在上傳圖片 $current/$total';
  }

  @override
  String composerImageUploaded(String fileName) {
    return '$fileName 已上傳';
  }

  @override
  String composerImageUploadFailed(String fileName) {
    return '$fileName 上傳失敗，請重試';
  }

  @override
  String composerImageUploadFailedWithReason(String fileName, String reason) {
    return '$fileName 上傳失敗：$reason';
  }

  @override
  String get composerImagePickerFailed => '選擇圖片失敗，請重試';

  @override
  String get composerImageFileMissing => '圖片檔案不存在，無法上傳';

  @override
  String get composerImageInvalidFileType => '只能上傳圖片檔案';

  @override
  String get composerImageExtensionNotAllowed => '目前看板不允許上傳該類型圖片';

  @override
  String get composerImagePermissionExpired => '上傳權限已失效，請重新登入';

  @override
  String get composerImageQuotaExceeded => '附件額度不足，無法上傳圖片';

  @override
  String get composerImageFileTooLarge => '圖片超過目前使用者群組或檔案類型的大小限制';

  @override
  String get composerImagePermissionDenied => '目前帳號沒有上傳圖片的權限';

  @override
  String get composerImageInvalidContent => '伺服器無法識別該圖片，請檢查檔案後重試';

  @override
  String get composerImageSaveFailed => '伺服器儲存圖片失敗，請稍後重試';

  @override
  String get composerImageFileNameRejected => '圖片檔名包含不允許的內容，請重新命名後再試';

  @override
  String get composerImageDimensionsExceeded => '圖片寬高超過伺服器限制，請縮小後再試';

  @override
  String get composerImageUploadOutcomeUnknown =>
      '無法確認圖片是否上傳成功，請先檢查未使用圖片，避免重複上傳';

  @override
  String get composerImageUploadTimeout => '圖片上傳逾時，請重試';

  @override
  String get composerImageUploadNetwork => '網路異常，圖片上傳失敗';

  @override
  String get composerImageUploadServer => '上傳服務異常，請稍後重試';

  @override
  String get composerImageUploadUnknown => '圖片上傳失敗，請重試';

  @override
  String composerLoadDraftFailed(String error) {
    return '載入草稿失敗：$error';
  }

  @override
  String composerStickerLoadFailed(String error) {
    return '表情載入失敗：$error';
  }

  @override
  String get composerStickerNetworkRequired => '需要連線載入表情包';

  @override
  String get composerStickerAllGroup => '表情';

  @override
  String get composerStickerDefaultGroup => '預設表情';

  @override
  String get composerStartTypingHint => '請開始輸入';

  @override
  String get composerImageRetentionHint => '草稿圖片本機副本最多保留 14 天，開啟草稿時會連線驗證';

  @override
  String get composerDraftImageVerificationFailed =>
      '草稿圖片驗證失敗，圖片預覽已暫時隱藏。你仍可編輯和送出，連線後可重試';

  @override
  String composerDraftImagesInvalidated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '發現 $count 張已失效的草稿圖片，正文代碼已保留',
      zero: '沒有失效的草稿圖片',
    );
    return '$_temp0';
  }

  @override
  String get unusedImagesPageTitle => '未使用圖片管理';

  @override
  String get unusedImagesEmpty => '沒有尚未用於帖子的上傳圖片';

  @override
  String get unusedImagesLoadFailed => '無法讀取未使用圖片，請檢查網路或登入狀態後重試';

  @override
  String get unusedImagesDeleteTooltip => '刪除圖片';

  @override
  String get unusedImagesDeleteTitle => '刪除這張未使用圖片？';

  @override
  String get unusedImagesDeleteBody => '圖片將從伺服器刪除，草稿中的正文代碼會保留。此操作無法復原。';

  @override
  String get unusedImagesDeleteFailed => '圖片刪除未成功，圖片仍保留';

  @override
  String get composerLinkTitle => '新增連結';

  @override
  String get composerLinkUrl => '連結';

  @override
  String get composerLinkText => '連結文字';

  @override
  String get composerLinkTextHint => '顯示給別人看的文字';

  @override
  String get composerLinkUrlRequired => '請輸入連結';

  @override
  String get composerLinkTextRequired => '請輸入連結文字';

  @override
  String get composerAlignLeft => '靠左對齊';

  @override
  String get composerAlignCenter => '置中';

  @override
  String get composerAlignRight => '靠右對齊';

  @override
  String get composerClearFormatting => '清除狀態';

  @override
  String get composerClearFontSize => '清除字號';

  @override
  String get composerClearTextColor => '清除顏色';

  @override
  String get composerClearBackgroundColor => '清除背景';

  @override
  String get composerAuthenticationRequired => '登入狀態已失效，請重新登入後再試';

  @override
  String composerCredentialExpired(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'newThread': '發帖憑證已失效，請重新整理登入狀態後重試',
      'reply': '回覆憑證已失效，請重新整理登入狀態後重試',
      'other': '送出憑證已失效，請重新整理登入狀態後重試',
    });
    return '$_temp0';
  }

  @override
  String composerRateLimited(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'newThread': '發帖過於頻繁，請稍後再試',
      'reply': '回覆太頻繁，請稍後再試',
      'other': '操作過於頻繁，請稍後再試',
    });
    return '$_temp0';
  }

  @override
  String composerPermissionDenied(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'newThread': '目前帳號權限不足，無法發帖',
      'reply': '目前帳號權限不足，無法送出回覆',
      'other': '目前帳號權限不足',
    });
    return '$_temp0';
  }

  @override
  String get composerSubmissionTypeRequired => '該看板要求選擇主題分類，請先選擇';

  @override
  String get composerSubmissionSubjectTooShort => '標題過短，請補充後重試';

  @override
  String get composerSubmissionSubjectTooLong => '標題過長，請縮短後重試';

  @override
  String composerSubmissionContentTooShort(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'newThread': '正文內容過短，請補充後重試',
      'reply': '回覆內容過短，請補充後重試',
      'other': '送出內容過短，請補充後重試',
    });
    return '$_temp0';
  }

  @override
  String composerSubmissionContentTooLong(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'newThread': '正文內容過長，請縮短後重試',
      'reply': '回覆內容過長，請縮短後重試',
      'other': '送出內容過長，請縮短後重試',
    });
    return '$_temp0';
  }

  @override
  String composerSubmissionTargetUnavailable(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'newThread': '目標看板無法使用，請重新整理後再試',
      'reply': '目標帖子或樓層無法使用，請重新整理後再試',
      'other': '送出目標無法使用，請重新整理後再試',
    });
    return '$_temp0';
  }

  @override
  String get composerSubmissionThreadClosed => '該帖子已關閉，無法繼續回覆';

  @override
  String get composerCaptchaRequired => '需要驗證碼，請暫時改用網頁發佈';

  @override
  String get composerPollInvalid => '投票設定無效，請檢查選項與截止時間';

  @override
  String get composerPollOptionCountInvalid => '投票選項數量不合法';

  @override
  String get composerPollFieldsInvalid => '請正確填寫投票相關欄位';

  @override
  String get composerNetworkTimeout => '網路逾時，請稍後重試';

  @override
  String get composerNetworkFailure => '網路異常，請稍後重試';

  @override
  String get composerServerFailure => '服務異常，請稍後重試';

  @override
  String composerUnknownFailure(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'newThread': '發帖失敗，請稍後重試',
      'reply': '送出回覆失敗，請稍後重試',
      'other': '送出失敗，請稍後重試',
    });
    return '$_temp0';
  }

  @override
  String composerOutcomeUnknown(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'newThread': '發帖結果無法確認，請先檢查版塊，避免重複送出',
      'reply': '回覆結果無法確認，請先檢查帖子，避免重複送出',
      'other': '送出結果無法確認，請先檢查目標內容，避免重複送出',
    });
    return '$_temp0';
  }

  @override
  String get postingTitle => '發帖';

  @override
  String postingTitleWithForum(String forumName) {
    return '發帖 — $forumName';
  }

  @override
  String get postingSend => '發佈';

  @override
  String get postingSubjectHint => '輸入標題';

  @override
  String get postingBodyHint => '請輸入正文';

  @override
  String get postingFormLoading => '正在載入發帖表單';

  @override
  String postingFormLoadFailed(String error) {
    return '載入發帖表單失敗：$error';
  }

  @override
  String get postingType => '主題分類';

  @override
  String get postingTypeRequired => '主題分類（必選）';

  @override
  String get postingTypeNone => '無分類';

  @override
  String get postingTypeUnselected => '未選擇';

  @override
  String get postingTags => '主題標籤';

  @override
  String get postingTagsHint => '輸入標籤，按 Enter 或英文逗號確認';

  @override
  String get postingTagDelete => '刪除標籤';

  @override
  String postingTagsLimit(int maxTags, int maxLength) {
    return '最多 $maxTags 個；單個標籤 ≤ $maxLength 個字';
  }

  @override
  String get postingNormalThread => '一般帖';

  @override
  String get postingPoll => '投票';

  @override
  String get postingPollConfig => '投票設定';

  @override
  String get postingThreadKind => '帖子類型';

  @override
  String postingPollConstraints(int min, int max, int maxLength) {
    return '至少 $min 個選項；最多 $max 個，單項 ≤ $maxLength 個字';
  }

  @override
  String postingPollSummary(int count, String mode) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已填 $count 項 / $mode',
      zero: '尚未填寫選項 / $mode',
    );
    return '$_temp0';
  }

  @override
  String get postingPollSingle => '單選';

  @override
  String get postingPollMultipleMode => '複選';

  @override
  String postingPollOption(int index) {
    return '選項 $index';
  }

  @override
  String get postingPollAddOption => '新增選項';

  @override
  String get postingPollRemoveOption => '刪除選項';

  @override
  String get postingPollMultiple => '允許複選';

  @override
  String postingPollMaxChoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '最多可選 $count 項',
      zero: '不可選擇選項',
    );
    return '$_temp0';
  }

  @override
  String get postingPollDeadline => '截止天數';

  @override
  String get postingPollNeverExpires => '不限期';

  @override
  String postingPollDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
      zero: '不限期',
    );
    return '$_temp0';
  }

  @override
  String get postingPollPublicVoters => '公開投票人';

  @override
  String get postingPollPublicVotersDescription => '開啟後所有人可看到誰投了哪一項';

  @override
  String get postingPollShowResultsAfterVote => '投票後才顯示結果';

  @override
  String get postingAllowNoticeAuthor => '允許通知作者';

  @override
  String get postingDisableBbCode => '關閉 BBCode 解析';

  @override
  String get postingDisableSmiley => '關閉表情解析';

  @override
  String get postingDisableUrl => '關閉 URL 解析';

  @override
  String get postingLeaveTitle => '儲存草稿並離開？';

  @override
  String get postingLeaveBody => '目前帖子還沒有送出，離開前會儲存為草稿。';

  @override
  String get postingSubjectRequired => '請輸入標題';

  @override
  String get postingBodyRequired => '請輸入正文';

  @override
  String get postingFormStillLoading => '發帖表單還在載入，請稍候再試';

  @override
  String postingSubjectTooLong(int limit) {
    return '標題超出看板上限（最多 $limit 個字）';
  }

  @override
  String postingBodyTooLong(int limit) {
    return '正文超出看板上限（最多 $limit 個字）';
  }

  @override
  String get postingPollMissing => '缺少投票設定，請新增選項';

  @override
  String postingPollTooFewOptions(int limit) {
    return '投票至少需要 $limit 個非空選項';
  }

  @override
  String postingPollOptionTooLong(int limit) {
    return '單個投票選項不能超過 $limit 個字';
  }

  @override
  String postingPollMultipleInvalid(int limit) {
    return '複選投票的最大選擇數至少為 $limit';
  }

  @override
  String get postingSubmitSuccess => '發佈成功';

  @override
  String postingSubmitSuccessWithDetail(String detail) {
    return '發佈成功：$detail';
  }

  @override
  String get replyThreadTitle => '回覆帖子';

  @override
  String get replyFloorTitle => '回覆樓層';

  @override
  String get replySubmit => '送出';

  @override
  String get replyMessageHint => '輸入回覆內容';

  @override
  String get replyPreparingQuote => '正在準備樓層引用';

  @override
  String replyPreparationFailed(String error) {
    return '樓層回覆引用準備失敗：$error';
  }

  @override
  String get replyLeaveTitle => '儲存草稿並離開？';

  @override
  String get replyLeaveBody => '目前回覆還沒有送出，離開前會儲存為草稿。';

  @override
  String get replyContentRequired => '請輸入回覆內容';

  @override
  String get replyReferenceUnavailable => '樓層回覆引用準備失敗，請重試';

  @override
  String get replySubmitSuccess => '回覆成功';

  @override
  String replySubmitSuccessWithDetail(String detail) {
    return '回覆成功：$detail';
  }

  @override
  String get composerPrototypeTitle => 'Quill Composer 原型';

  @override
  String get composerPrototypeSourceTitle => '原始碼微調';

  @override
  String composerPrototypeAttachmentInserted(String aid) {
    return '已插入測試附件 $aid';
  }

  @override
  String composerAttachmentFallback(String aid) {
    return '圖片 $aid';
  }

  @override
  String get composerLinkUrlHint => 'https://example.com';

  @override
  String get commonSearch => '搜尋';

  @override
  String get commonMenu => '選單';

  @override
  String get commonPreviousPage => '上一頁';

  @override
  String get commonNextPage => '下一頁';

  @override
  String get commonNoMore => '沒有更多';

  @override
  String commonPage(int page) {
    return '第$page頁';
  }

  @override
  String commonPageOf(int page, int total) {
    return '第 $page / $total 頁';
  }

  @override
  String get commonJumpToPage => '跳轉頁碼';

  @override
  String commonJumpToPageHint(int total) {
    return '請輸入 1 - $total 的頁碼';
  }

  @override
  String commonJumpToPageInvalid(int total) {
    return '請輸入 1 到 $total 之間的整數';
  }

  @override
  String get commonImageLoading => '圖片載入中';

  @override
  String get commonNetworkError => '網路連線失敗';

  @override
  String get commonTimeoutError => '請求逾時';

  @override
  String get commonUnauthorizedError => '登入狀態已失效';

  @override
  String get commonServerError => '伺服器目前無法使用';

  @override
  String get commonParseError => '內容解析失敗';

  @override
  String get commonRequestError => '請求失敗';

  @override
  String get authLoginTitle => '登入';

  @override
  String get authUsername => '使用者名稱';

  @override
  String get authUsernameHint => '請輸入論壇帳號';

  @override
  String get authPassword => '密碼';

  @override
  String get authLoginSuccess => '登入成功';

  @override
  String get authCredentialsRequired => '請輸入使用者名稱和密碼';

  @override
  String get authLoginTimeout => '登入逾時，請檢查網路後重試';

  @override
  String get authLoginRejected => '帳號或密碼錯誤';

  @override
  String authLoginFailed(String error) {
    return '登入失敗：$error';
  }

  @override
  String authLoginWelcome(String username) {
    return '歡迎回來，$username';
  }

  @override
  String authWebViewVerificationFailed(String error) {
    return '登入驗證失敗：$error';
  }

  @override
  String get appUpdateDialogTitle => '發現新版本';

  @override
  String appUpdateDialogBody(
    String appName,
    String latestVersion,
    String installedVersion,
  ) {
    return '$appName v$latestVersion 已發佈，目前版本為 v$installedVersion';
  }

  @override
  String get appUpdateDialogPrompt => '是否立即更新？';

  @override
  String get appUpdateDialogReleaseNotes => '更新說明';

  @override
  String get appUpdateDialogIgnore => '忽略';

  @override
  String get appUpdateDialogLater => '關閉';

  @override
  String get appUpdateDialogUpdate => '更新';

  @override
  String get appUpdateCheck => '檢查更新';

  @override
  String get appUpdateVersionLoading => '目前版本：讀取中';

  @override
  String appUpdateCurrentVersion(String version) {
    return '目前版本：$version';
  }

  @override
  String get appUpdateUpToDate => '已是最新版本';

  @override
  String get appUpdateReleaseNotesEmpty => '目前版本沒有更新日誌';

  @override
  String get appUpdateReleaseNotesUnavailable => '更新日誌目前無法使用';

  @override
  String get appUpdateDownloadNetworkUnavailable => '網路無法使用，無法開始下載更新';

  @override
  String get appUpdateDownloadTimeout => '更新檢查逾時，請稍後重試';

  @override
  String get appUpdateDownloadInvalid => '目前更新資訊無效，請稍後重試';

  @override
  String get appUpdateDownloadInProgress => '更新正在下載，請稍候';

  @override
  String get appUpdateDownloadFailed => '無法開始下載更新，請稍後重試';

  @override
  String get appUpdateCheckNetworkUnavailable => '網路無法使用，檢查更新失敗';

  @override
  String get appUpdateCheckTimeout => '檢查更新逾時，請稍後重試';

  @override
  String get appUpdateCheckRateLimited => '檢查更新過於頻繁，請稍後重試';

  @override
  String get appUpdateInstalledVersionUnavailable => '無法讀取目前應用程式版本';

  @override
  String get appUpdateCheckFailed => '檢查更新失敗，請稍後重試';

  @override
  String get appUpdateInvalidUrl => '更新下載網址無效，請稍後重試';

  @override
  String get appUpdateBrowserUnavailable => '無法開啟下載連結，請確認裝置已安裝瀏覽器';

  @override
  String get appUpdateOpenUrlFailed => '開啟下載連結失敗，請稍後重試';

  @override
  String get appUpdateLaunchFailed => '開啟更新下載連結失敗，請稍後重試';

  @override
  String get searchTitle => '搜尋';

  @override
  String get searchInputHint => '輸入關鍵字';

  @override
  String get searchLoadMore => '查看更多';

  @override
  String searchRetryAfter(int seconds) {
    return '請在 $seconds 秒後重試';
  }

  @override
  String get searchNoResults => '找不到結果';

  @override
  String searchFailed(String error) {
    return '搜尋失敗：$error';
  }

  @override
  String searchLoadMoreFailed(String error) {
    return '載入更多失敗：$error';
  }

  @override
  String get searchForumFallback => '論壇搜尋';

  @override
  String searchQueueWaiting(String subject, String seconds) {
    return '$subject 正在等待搜尋，預計 $seconds 秒';
  }

  @override
  String searchResultTid(String tid) {
    return 'TID：$tid';
  }

  @override
  String get tagTitleFallback => '標籤';

  @override
  String tagLoadFailed(String error) {
    return '標籤頁載入失敗：$error';
  }

  @override
  String tagRelatedThreads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個相關帖子',
      zero: '目前沒有相關帖子',
    );
    return '$_temp0';
  }

  @override
  String tagReplies(int count) {
    return '回覆 $count';
  }

  @override
  String tagViews(int count) {
    return '瀏覽 $count';
  }

  @override
  String tagLastPost(String value) {
    return '最後發表 $value';
  }

  @override
  String get tagMore => '更多';

  @override
  String get tagEmpty => '目前沒有相關帖子';

  @override
  String get profileMyContent => '我的內容';

  @override
  String get profileUserContent => '發表的內容';

  @override
  String get profileAccountTools => '帳號與工具';

  @override
  String get profileCreditOverview => '積分與資產';

  @override
  String get profileMyReplies => '我的回覆';

  @override
  String get profileLoginToInteract => '登入後發私訊或加好友';

  @override
  String get profileOnline => '在線';

  @override
  String profileUid(String uid) {
    return 'UID $uid';
  }

  @override
  String get profileCopyUid => '複製 UID';

  @override
  String get profileUidCopied => 'UID 已複製';

  @override
  String get profileSendMessage => '發私訊';

  @override
  String get profileAddFriend => '加好友';

  @override
  String get profileRemoveFriend => '解除好友';

  @override
  String get profileFriendRequest => '申請好友';

  @override
  String get profileFriendApprove => '接受好友申請';

  @override
  String get profileFriendRemove => '解除好友關係';

  @override
  String get profileFriendNote => '驗證訊息';

  @override
  String get profileFriendNoteHint => '向對方介紹一下自己（可選）';

  @override
  String get profileFriendGroup => '好友分組';

  @override
  String get profileFriendRequestExplanation => '送出申請後，等待對方確認。';

  @override
  String get profileFriendApproveExplanation => '確認接受這位使用者的好友申請。';

  @override
  String get profileFriendRemoveExplanation => '解除後，你們將不再是好友。';

  @override
  String get profileFriendOperationUnknown => '操作結果暫未確認，請關閉並核對好友狀態後再操作';

  @override
  String get profileFriendRequestSent => '好友申請已送出，等待對方確認';

  @override
  String get profileFriendApproved => '已接受申請，你們現在是好友了';

  @override
  String get profileFriendRemoved => '已解除好友關係';

  @override
  String get profileTitle => '個人資料';

  @override
  String get profileMyTitle => '我的資料';

  @override
  String profileUserTitle(String username) {
    return '$username 的資料';
  }

  @override
  String get profileHome => '首頁';

  @override
  String get profileLoginRequired => '請先登入後查看個人資料';

  @override
  String get profileMyBlogs => '我的日誌';

  @override
  String get profileMessages => '訊息提醒';

  @override
  String get profileMyThreads => '我的主題';

  @override
  String get profileMyThreadsTitle => '我的主題';

  @override
  String get profileUserThreadsTitle => 'Ta 的主題';

  @override
  String get profileUserThreadsLoginRequired => '登入後查看主題和回覆';

  @override
  String get profileMyThreadsTab => '主題';

  @override
  String get profileMyRepliesTab => '回覆';

  @override
  String get profileNoThreads => '暫無主題';

  @override
  String get profileNoReplies => '暫無回覆';

  @override
  String get profileThreadsLoginRequired => '登入後查看我的主題和回覆';

  @override
  String get profileThreadsReadFailed => '主題和回覆載入失敗';

  @override
  String profileThreadViews(int count) {
    return '瀏覽 $count';
  }

  @override
  String profileThreadReplies(int count) {
    return '回覆 $count';
  }

  @override
  String get profileForumFavorites => '論壇收藏';

  @override
  String get profileFriends => '好友';

  @override
  String get profileSettings => '資料設定';

  @override
  String get profileCreditHistory => '積分明細';

  @override
  String get profileNoAdditionalDetails => '暫無其他資料';

  @override
  String get profileSignature => '個人簽名';

  @override
  String get profileDetails => '個人資料';

  @override
  String get profileLoading => '正在讀取資料';

  @override
  String profileLoadFailed(String error) {
    return '資料載入失敗：$error';
  }

  @override
  String get forumWebViewAccountChanged => '帳號已變更，請關閉此頁面後重新開啟';

  @override
  String get profileBlogOpenWeb => '在網頁中開啟';

  @override
  String get profileBlogWebInputNotice => '目前輸入不會自動帶入網頁。你可以取消並先複製內容，再開啟網頁繼續操作。';

  @override
  String get profileBlogReadPasswordRequired => '這篇日誌需要密碼，可在網頁中輸入後閱讀';

  @override
  String get profileBlogPrivate => '作者限制了這篇日誌的存取範圍';

  @override
  String get profileBlogUnavailable => '日誌暫時無法存取，可能已刪除、尚未審核或沒有查看權限';

  @override
  String get profileOpenForumPage => '開啟論壇資料頁';

  @override
  String get profileBlogTitle => '日誌';

  @override
  String get profileBlogWrite => '寫日誌';

  @override
  String get profileBlogEmpty => '還沒有相關日誌';

  @override
  String get profileBlogFriends => '好友的日誌';

  @override
  String get profileBlogMine => '我的日誌';

  @override
  String get profileBlogExplore => '隨便看看';

  @override
  String get profileBlogLatest => '最新發表的日誌';

  @override
  String get profileBlogRecommended => '推薦閱讀的日誌';

  @override
  String get profileBlogLatestShort => '最新';

  @override
  String get profileBlogRecommendedShort => '推薦';

  @override
  String get profileBlogComments => '日誌留言';

  @override
  String get profileBlogCommentsEmpty => '暫無留言';

  @override
  String get profileBlogAllCategories => '全部分類';

  @override
  String get profileBlogAllComments => '全部留言';

  @override
  String get profileBlogMoreComments => '更多留言';

  @override
  String get profileBlogLoadingList => '正在讀取日誌…';

  @override
  String get profileBlogLoadingBody => '正在讀取正文…';

  @override
  String get profileBlogLoadingPage => '正在讀取該頁…';

  @override
  String profileBlogRetryPage(int page) {
    return '重試第 $page 頁';
  }

  @override
  String get profileBlogLoadingComments => '正在讀取留言…';

  @override
  String get profileBlogRetryComments => '留言載入失敗，重試';

  @override
  String get profileBlogReplyComment => '回覆留言';

  @override
  String get profileBlogEditComment => '編輯留言';

  @override
  String get profileBlogDeleteComment => '刪除留言';

  @override
  String get profileBlogDeleteCommentBody => '確定刪除這則留言嗎？刪除後無法復原。';

  @override
  String get profileBlogCommentInputRequired => '請填寫留言內容';

  @override
  String get profileBlogCommentTooShort => '留言內容太短，請補充後再提交';

  @override
  String get profileBlogCommentSubmitted => '留言已提交；如需審核，顯示可能延遲';

  @override
  String get profileBlogCommentSaved => '留言已儲存';

  @override
  String get profileBlogCommentDeleted => '留言已刪除';

  @override
  String get profileBlogCommentContent => '留言內容';

  @override
  String profileBlogCommentReplyTo(String author) {
    return '回覆 $author';
  }

  @override
  String profileBlogCommentSmileyLabel(int index) {
    return '表情 $index';
  }

  @override
  String get profileBlogSubmitComment => '發佈';

  @override
  String get profileBlogPreparingComment => '正在準備留言…';

  @override
  String get profileBlogSubmittingComment => '正在提交…';

  @override
  String get profileBlogCommentSessionChanged => '帳號已變更，請返回日誌後重新操作';

  @override
  String get profileBlogCommentOutcomeUnknown =>
      '無法確認這次操作是否成功，請先返回日誌核對。為避免重複提交，本頁不會再次傳送；輸入內容可以複製';

  @override
  String get profileBlogLeaveCommentTitle => '離開留言頁面？';

  @override
  String get profileBlogLeaveCommentBody => '尚未提交的修改會遺失，不會儲存為草稿。';

  @override
  String get profileBlogLeavePendingCommentBody =>
      '操作可能已送達伺服器，離開不會撤回。請返回日誌核對後再操作，避免重複提交。';

  @override
  String get profileBlogComment => '留言';

  @override
  String get profileBlogReply => '回覆日誌';

  @override
  String profileBlogViews(int count) {
    return '瀏覽 $count';
  }

  @override
  String profileBlogCommentCount(int count) {
    return '留言 $count';
  }

  @override
  String profileBlogLoadFailed(String error) {
    return '日誌載入失敗：$error';
  }

  @override
  String get profileMessageCenterTitle => '訊息提醒';

  @override
  String profileNotificationsTab(int count) {
    return '提醒 $count';
  }

  @override
  String profileMessagesTab(int count) {
    return '訊息 $count';
  }

  @override
  String get profileNoNotifications => '目前沒有提醒';

  @override
  String get profileSystemNotification => '系統提醒';

  @override
  String get profileNoMessages => '目前沒有訊息';

  @override
  String get profilePrivateMessage => '私人訊息';

  @override
  String profileMessageTo(String name) {
    return '傳送給 $name';
  }

  @override
  String get profileNewBadge => '新';

  @override
  String profileMessagesLoadFailed(String error) {
    return '訊息載入失敗：$error';
  }

  @override
  String get threadPrototypeTitle => 'HTML 正文渲染原型';

  @override
  String threadPrototypeLoadFailed(String error) {
    return '範例載入失敗：$error';
  }

  @override
  String get threadPrototypeEmptyResult => '範例載入失敗：結果為空';

  @override
  String threadPrototypeMissingAsset(String sourcePath, String assetPath) {
    return '找不到本機範例，請從 $sourcePath 複製到 $assetPath';
  }

  @override
  String threadPrototypeLink(String url) {
    return '連結：$url';
  }

  @override
  String get threadPrototypeThemeLight => '淺色';

  @override
  String get threadPrototypeThemeDark => '深色';

  @override
  String threadPrototypeJitterCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已複製 $count 筆抖動記錄',
      zero: '未複製抖動記錄',
    );
    return '$_temp0';
  }

  @override
  String threadPrototypeImageOpened(int postNumber, int index) {
    return '$postNumber# 圖片：$index';
  }

  @override
  String get threadPrototypeActionUnsupported => '原型頁目前不執行該帖子操作';

  @override
  String get threadPrototypeJitterTitle => '記錄抖動資訊';

  @override
  String get threadPrototypeJitterRecording => '記錄中，關閉後可複製記錄';

  @override
  String threadPrototypeJitterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已記錄 $count 筆',
      zero: '尚未記錄',
    );
    return '$_temp0';
  }

  @override
  String get threadPrototypeCopyLog => '複製記錄';

  @override
  String get threadPrototypeThreadSummarySemantics => 'HTML 原型帖子範例摘要';

  @override
  String get threadPrototypeSummarySemantics => 'HTML 原型範例摘要';

  @override
  String threadPrototypeSample(String sample) {
    return '範例：$sample';
  }

  @override
  String threadPrototypeThread(String subject) {
    return '帖子：$subject';
  }

  @override
  String threadPrototypePage(int page, String total) {
    return '頁碼：$page/$total';
  }

  @override
  String threadPrototypePosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '樓層：$count 個',
      zero: '樓層：0 個',
    );
    return '$_temp0';
  }

  @override
  String threadPrototypeConversionMode(String mode) {
    return '轉換模式：$mode';
  }

  @override
  String threadPrototypeConverter(String converterId) {
    return '轉換器：$converterId';
  }

  @override
  String threadPrototypeConvertedNodes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '轉換文字節點：$count 個',
      zero: '轉換文字節點：0 個',
    );
    return '$_temp0';
  }

  @override
  String threadPrototypePreviewTheme(String theme) {
    return '預覽主題：$theme';
  }

  @override
  String threadPrototypeTypography(int fontScale, String lineHeight) {
    return '字型大小 $fontScale% / 行距 $lineHeight×';
  }

  @override
  String threadPrototypeThemeAdaptation(String authorFontMode) {
    String _temp0 = intl.Intl.selectLogic(authorFontMode, {
      'preserved': '主題調整：一律啟用 / 保留作者字型大小',
      'unified': '主題調整：一律啟用 / 統一作者字型大小',
      'other': '主題調整：一律啟用',
    });
    return '$_temp0';
  }

  @override
  String threadPrototypeRawHtmlLength(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '原始 HTML：$count 個字元',
      zero: '原始 HTML：0 個字元',
    );
    return '$_temp0';
  }

  @override
  String threadPrototypeFragmentLength(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正文 fragment：$count 個字元',
      zero: '正文 fragment：0 個字元',
    );
    return '$_temp0';
  }

  @override
  String threadPrototypeAdaptedColors(
    int remappedForeground,
    int explicitForeground,
    int remappedBackground,
    int explicitBackground,
  ) {
    return '調整前景：$remappedForeground/$explicitForeground · 調整背景：$remappedBackground/$explicitBackground';
  }

  @override
  String threadPrototypeAdaptationFallbacks(
    int semanticFallback,
    int unsupported,
    int concealed,
  ) {
    return '語意回退：$semanticFallback · 不支援：$unsupported · 隱藏：$concealed';
  }

  @override
  String threadPrototypeMinimumContrast(String value) {
    return '最低可見對比度：$value';
  }

  @override
  String get postEditTitle => '編輯帖子';

  @override
  String get postEditMessageHint => '帖子內容';

  @override
  String get postEditSave => '儲存';

  @override
  String get postEditSwitchToNative => '返回原生編輯';

  @override
  String get postEditConflictTitle => '伺服器內容已變更';

  @override
  String get postEditConflictBody => '網頁編輯或其他裝置已修改這則帖子，請選擇要保留的版本';

  @override
  String get postEditUseServer => '使用伺服器版本';

  @override
  String get postEditKeepLocal => '保留本地版本';

  @override
  String get postEditVerificationFailed => '無法確認網頁編輯後的伺服器狀態，原生儲存暫不可用';

  @override
  String get postEditNativeSubmitUnavailable => '原生儲存將在後續版本開放';

  @override
  String get postEditManageImages => '管理圖片';

  @override
  String get postEditNoImages => '目前編輯沒有圖片';

  @override
  String get postEditDeleteImage => '刪除圖片';

  @override
  String get postEditDeleteImageTitle => '刪除這張圖片？';

  @override
  String get postEditDeleteImageBody => '這會刪除伺服器上的圖片，但不會刪除正文中的圖片代碼。';

  @override
  String get postEditDeleteImageConfirm => '確認刪除';

  @override
  String get postEditDeleteImageFailed => '圖片刪除未成功，圖片仍保留';

  @override
  String get postEditDeleteImageUnconfirmed => '無法確認圖片刪除狀態，請稍後重試';

  @override
  String get postEditAttachmentDeleting => '正在刪除圖片';

  @override
  String get postEditDeletedImageReferenceWarning => '正文仍包含已刪除圖片代碼';

  @override
  String get postEditSubmitInProgress => '正在儲存帖子內容…';

  @override
  String get postEditDanglingAttachmentTitle => '正文包含無法確認的圖片引用';

  @override
  String get postEditDanglingAttachmentBody =>
      '部分圖片引用無法關聯到目前可用附件，仍要繼續儲存嗎？正文不會被自動修改。';

  @override
  String get postEditDanglingAttachmentConfirm => '繼續儲存';

  @override
  String get postEditPartialSuccess => '正文已儲存，但部分新圖片未能確認關聯，請檢查後再試';

  @override
  String get postEditSubmitUnconfirmed => '儲存結果未確認，已暫時停用原生儲存。請重新驗證伺服器版本';

  @override
  String get postEditRetryVerification => '重新驗證';

  @override
  String get postEditFormExpired => '編輯表單已過期，正在重新取得後重試一次';

  @override
  String get postEditPermissionDenied => '沒有權限儲存此帖子';

  @override
  String get postEditAuthenticationRequired => '登入狀態已失效，請重新登入後再試';

  @override
  String get postEditSubmitFailed => '帖子儲存失敗，目前內容已保留';

  @override
  String postEditLoadFailed(String error) {
    return '讀取帖子編輯表單失敗：$error';
  }

  @override
  String get postEditServerVersion => '伺服器版本';

  @override
  String get postEditLocalVersion => '本地版本';

  @override
  String get profileBlogEdit => '編輯日誌';

  @override
  String get profileBlogDelete => '刪除日誌';

  @override
  String get profileBlogPin => '置頂日誌';

  @override
  String get profileBlogUnpin => '取消置頂';

  @override
  String get profileBlogDeleteBody => '刪除後將無法恢復這篇日誌及其評論。請確認是否繼續。';

  @override
  String get profileBlogPinBody => '將這篇日誌置頂到作者的日誌列表。';

  @override
  String get profileBlogUnpinBody => '取消這篇日誌在作者日誌列表中的置頂。';

  @override
  String get profileBlogPreparingAction => '正在讀取確認資訊…';

  @override
  String get profileBlogSubmittingAction => '正在提交，離開不會撤回操作。離開後請重新整理日誌核對結果';

  @override
  String get profileBlogActionOutcomeUnknown =>
      '暫時無法確認操作結果。請返回並重新整理日誌核對，避免重複提交';

  @override
  String get profileBlogBody => '內文';

  @override
  String get profileBlogImageUploadUnknown => '無法確認圖片是否上傳成功，已停止本次上傳。請在網頁相簿中確認';

  @override
  String get profileBlogStartWriting => '寫下想記錄的事…';

  @override
  String get profileBlogPublishSettings => '發佈設定';

  @override
  String get profileBlogSubject => '標題';

  @override
  String get profileBlogSiteCategory => '網站分類';

  @override
  String get profileBlogPersonalCategory => '個人分類';

  @override
  String get profileBlogNewCategoryName => '新分類名稱';

  @override
  String get profileBlogNewCategoryNameRequired => '請填寫新分類名稱';

  @override
  String get profileBlogTags => '標籤';

  @override
  String get profileBlogPublishFeed => '發佈到動態';

  @override
  String profileBlogAccessPolicy(String value) {
    return '存取範圍：$value';
  }

  @override
  String get profileBlogCommentsAllowed => '允許評論';

  @override
  String get profileBlogCommentsClosed => '不允許評論';

  @override
  String get profileBlogAccessScope => '存取範圍';

  @override
  String get profileBlogPassword => '存取密碼';

  @override
  String get profileBlogKeepPassword => '留空保留原密碼';

  @override
  String get profileBlogPasswordRequired => '請設定存取密碼';

  @override
  String get profileBlogTargetNames => '指定好友';

  @override
  String get profileBlogTargetNamesHint => '填寫使用者名稱，以空格或換行分隔。';

  @override
  String get profileBlogTargetNamesRequired => '請填寫至少一個使用者名稱';

  @override
  String get profileBlogVisibilityUnavailable => '目前存取範圍無法使用，請重新選擇';

  @override
  String get profileBlogCommentsUnavailable => '目前無法更改評論設定，請重新進入編輯';

  @override
  String get profileBlogNoCategory => '未分類';

  @override
  String get profileBlogNewCategory => '新增個人分類';

  @override
  String get profileBlogChooseCategory => '請選擇分類';

  @override
  String profileBlogServerCategories(String site, String personal) {
    return '網站分類：$site\n個人分類：$personal';
  }

  @override
  String profileBlogServerTags(String tags) {
    return '標籤：$tags';
  }

  @override
  String get profileBlogVisibilityPublic => '公開';

  @override
  String get profileBlogVisibilityFriends => '好友可見';

  @override
  String get profileBlogVisibilitySelected => '指定好友可見';

  @override
  String get profileBlogVisibilityPrivate => '僅自己可見';

  @override
  String get profileBlogVisibilityPassword => '密碼保護';

  @override
  String get profileBlogBackToEditor => '返回編輯';

  @override
  String get profileBlogPublish => '發佈日誌';

  @override
  String get profileBlogPreparingEditor => '正在讀取編輯表單…';

  @override
  String get profileBlogSubmittingEditor => '正在儲存日誌…';

  @override
  String get profileBlogEditorOutcomeUnknown =>
      '暫時無法確認是否儲存成功。請返回核對，避免重複提交。目前輸入可以複製';

  @override
  String get profileBlogLeaveEditorTitle => '離開編輯？';

  @override
  String get profileBlogLeaveEditorBody => '目前修改不會保留，確定離開嗎？';

  @override
  String get profileBlogLeavePendingEditor =>
      '請求可能已經送達，離開不會撤回。目前輸入不會保留，返回後請先檢查日誌。';

  @override
  String get profileBlogServerChanged =>
      '伺服器上的日誌內容或設定已變化。請查看伺服器版本，再選擇保留修改或採用新版本';

  @override
  String get profileBlogUseServer => '採用伺服器版本';

  @override
  String get profileBlogKeepLocal => '保留我的修改';

  @override
  String get profileBlogSubjectRequired => '請填寫標題';

  @override
  String get profileBlogBodyRequired => '請填寫內文';

  @override
  String get profileBlogSiteCategoryRequired => '請選擇網站分類';

  @override
  String get profileBlogCategoryUnavailable => '所選分類已無法使用，請重新選擇';

  @override
  String get profileBlogNewCategoryUnavailable => '目前無法新增個人分類，請選擇既有分類';

  @override
  String get profileBlogCategoryConflict => '請選擇既有分類或新增分類，不能同時使用';

  @override
  String get profileBlogFeedUnavailable => '目前無法發佈動態，請關閉此選項後重試';

  @override
  String get profileBlogDraftLoadFailed => '草稿載入失敗，已有內容未被覆蓋。請重試或重設草稿';

  @override
  String get profileBlogDraftSaveFailed => '草稿儲存失敗，請重試後再離開';

  @override
  String get profileBlogDraftPasswordRestored => '已恢復日誌草稿，請重新輸入存取密碼';

  @override
  String get profileBlogDraftPending => '上次發佈結果尚未確認。請先檢查我的日誌，避免重複發佈';

  @override
  String get profileBlogDraftResume => '確認未發佈，繼續編輯';

  @override
  String get profileBlogDraftResumeConfirm => '請確認已檢查我的日誌，且上次內容尚未發佈。繼續後可再次提交。';

  @override
  String get profileBlogDraftImagesChecking => '正在驗證草稿圖片…';

  @override
  String get profileBlogDraftImagesUnavailable =>
      '部分草稿圖片未能確認可用。請重試驗證，或移除並替換這些圖片後發佈';

  @override
  String moreStorageBlogDraft(int count) {
    return '日誌草稿（$count）';
  }

  @override
  String get profileBlogDraftSettingsChanged =>
      '分類或發佈權限已變化，請調整發佈設定。已保留你的內容和原有選擇';

  @override
  String get profileBlogDraftCleanupFailed =>
      '日誌已發佈，但本機草稿清理失敗。再次開啟時請先檢查「我的日誌」，避免重複發佈';

  @override
  String get composerReadAccess => '閱讀權限';

  @override
  String get composerReadAccessUnlimited => '不限';

  @override
  String get composerReadAccessHighest => '最高權限';

  @override
  String get composerReadAccessUnavailable => '目前無法修改閱讀權限';

  @override
  String get composerReadAccessUnknown => '目前權限未確認';

  @override
  String get composerReadAccessInvalid => '原閱讀權限已不可選，請重新選擇';

  @override
  String composerReadAccessLevel(int value) {
    return '閱讀權限 $value';
  }

  @override
  String composerReadAccessKeep(int value) {
    return '保留目前權限（$value）';
  }

  @override
  String composerReadAccessAdjusted(int requested, int actual) {
    return '已儲存，但閱讀權限由 $requested 調整為 $actual，請檢查帖子設定';
  }

  @override
  String composerReadAccessUnverified(int value) {
    return '已儲存，但暫時無法確認閱讀權限是否為 $value，請檢查帖子設定';
  }

  @override
  String postingPollMinimumOptions(int count) {
    return '至少填寫 $count 個選項';
  }

  @override
  String postingPollMaximumOptions(int count) {
    return '最多 $count 個選項';
  }

  @override
  String postingPollMaximumOptionLength(int count) {
    return '每個選項最多 $count 個字元';
  }

  @override
  String postingPollTooManyOptions(int count) {
    return '投票選項超過 $count 個，請調整後再發佈';
  }

  @override
  String get comicPostCommentUnavailable => '目前無法點評';

  @override
  String get threadPostLocationFailedTitle => '無法定位樓層';

  @override
  String get threadPostTargetUnconfirmed => '無法確認目標樓層。你可以重試，或開啟主題首頁';

  @override
  String get threadPostLocationNetworkFailed => '讀取目標樓層失敗，請檢查網路後重試';

  @override
  String get threadPostOpenHome => '開啟主題首頁';

  @override
  String get dailyAutoSignInToggle => '自動簽到';

  @override
  String get dailyAutoSignInDescription =>
      '每次啟動應用後自動核對簽到狀態，符合條件時嘗試簽到；切回前景不會重複觸發。';

  @override
  String get dailyAutoSignInSaving => '正在儲存自動簽到設定…';

  @override
  String get dailyAutoSignInStorageUnavailable =>
      '無法安全讀取或儲存簽到記錄，目前無法提交簽到。請稍後重試';

  @override
  String get profileMyFriendsTitle => '我的好友';

  @override
  String get profileFriendsTab => '好友';

  @override
  String get profileFriendsOnlineTab => '線上會員';

  @override
  String get profileFriendsVisitorsTab => '最近訪客';

  @override
  String get profileFriendsFootprintsTab => '我的足跡';

  @override
  String get profileFriendsLoginRequired => '請先登入後查看我的好友';

  @override
  String get profileFriendsEmpty => '暫無好友';

  @override
  String get profileFriendsOnlineEmpty => '暫無線上會員';

  @override
  String get profileFriendsVisitorsEmpty => '暫無最近訪客';

  @override
  String get profileFriendsFootprintsEmpty => '暫無造訪足跡';

  @override
  String get profileFriendsLoadFailed => '好友列表暫時無法載入，請稍後重試';

  @override
  String get profileFriendsAnonymous => '匿名訪客';

  @override
  String get profileFriendsOnlineStatus => '線上';

  @override
  String profileFriendsVisitedAt(String time) {
    return '造訪於 $time';
  }

  @override
  String get profileFriendsRemove => '刪除好友';

  @override
  String get profileFriendRemoveTitle => '確認刪除好友？';

  @override
  String profileFriendRemoveBody(String username) {
    return '刪除 $username 後，對方將從你的好友列表中移除。';
  }

  @override
  String get profileFriendsRemoved => '好友已刪除';

  @override
  String get profileFriendRemovalUnknown => '刪除結果無法確認，請重新整理好友列表核對後再操作';

  @override
  String get profileFriendRemovalVerify => '重新整理核對';

  @override
  String get profileFriendRemoving => '正在刪除…';

  @override
  String get forumThreadBadgeClosed => '關閉';

  @override
  String get forumThreadBadgePoll => '投票';

  @override
  String get forumThreadBadgeTrade => '商品';

  @override
  String get forumThreadBadgeReward => '懸賞';

  @override
  String get forumThreadBadgeActivity => '活動';

  @override
  String get forumThreadBadgeDebate => '辯論';

  @override
  String get forumThreadBadgeImage => '圖';

  @override
  String get forumThreadBadgeSticky => '置頂';

  @override
  String get forumThreadBadgeDigest => '精華';

  @override
  String get fontSelectorTitle => '字型';

  @override
  String get fontSelectorCustomFont => '自訂字型';

  @override
  String get novelCustomFont => '自訂字型';

  @override
  String get fontSelectorImport => '匯入字型';

  @override
  String get fontSelectorSystemDefault => '系統預設';

  @override
  String get fontSelectorPreview => '預覽';

  @override
  String get fontSelectorSample => '正文字型預覽';

  @override
  String get fontSelectorGlyphSample => '简体中文 · 繁體中文 · Aa 0123';

  @override
  String get fontSelectorLoading => '正在讀取字型…';

  @override
  String get fontSelectorUnsupportedFormat => '請選擇 TTF 或 OTF 字型檔案';

  @override
  String get fontSelectorInvalidFont => '字型檔案損壞或無法辨識';

  @override
  String get fontSelectorTooLarge => '字型檔案過大，請選擇較小的檔案';

  @override
  String get fontSelectorNotFound => '字型檔案已不存在，請重新選擇字型';

  @override
  String get fontSelectorStorageFailure => '字型操作失敗，請重試';

  @override
  String get fontSelectorCorruptLibrary => '字型清單無法讀取，請重試';

  @override
  String get fontSelectorUnsupportedLibraryVersion => '字型庫版本暫不支援，請更新應用程式';

  @override
  String get fontSelectorLoadFailed => '字型無法載入，請選擇其他字型';

  @override
  String get fontSelectorWeight => '字重';

  @override
  String get fontSelectorWeightReset => '恢復預設';

  @override
  String get librarySelectionActionParse => '解析';

  @override
  String librarySelectionParseQueued(int enqueued, int existing, int failed) {
    return '新增 $enqueued 項，已在佇列 $existing 項，未能加入 $failed 項';
  }

  @override
  String get threadFavoriteParseQueued => '收藏成功，已加入解析佇列';

  @override
  String get threadFavoriteParseQueueFailed => '收藏成功，但未能加入解析佇列，可在收藏頁手動解析';

  @override
  String get libraryChapterSearchHint => '搜尋章節標題或章號';

  @override
  String libraryChapterSearchCount(int count) {
    return '$count 章';
  }

  @override
  String get libraryChapterLocateFirst => '定位第一章';

  @override
  String get libraryChapterLocateLast => '定位最後一章';

  @override
  String get libraryChapterLocateCurrent => '定位目前章節';

  @override
  String get moreThemeDynamic => '跟隨系統';

  @override
  String get moreThemeDynamicDescription =>
      '使用系統動態配色，安卓 12 及以上支援。無法使用時沿用上次選擇的預設。';

  @override
  String moreThemeDynamicUnavailable(String family) {
    return '系統動態配色目前無法使用，正在使用「$family」。';
  }

  @override
  String get layoutExpandDetail => '展開詳情';

  @override
  String get layoutRestorePanes => '恢復雙欄';

  @override
  String get appNavigationBookshelf => '書架';

  @override
  String get appNavigationMy => '我的';

  @override
  String get moreSectionContent => '內容';

  @override
  String get moreSectionManagement => '管理';

  @override
  String get moreSectionSettings => '設定';

  @override
  String get moreNavigationGroupingDescription =>
      '漫畫和小說合併為「書架」，位置由順序中第一個可見書架入口決定；紀錄和日誌列在「我的」中。隱藏設定繼續作用於對應入口。';

  @override
  String get readerCatalog => '目錄';

  @override
  String get readerBookmarks => '書籤';

  @override
  String get readerBookmarksEmpty => '還沒有書籤章節';

  @override
  String get appPrismClearSearch => '清除搜尋';

  @override
  String get appPrismNoSearchResults => '找不到符合的結果';

  @override
  String get appPrismSelect => '選取';

  @override
  String get appPrismShowLess => '收合';

  @override
  String get appPrismShowMore => '展開更多';

  @override
  String get appPrismHidePassword => '隱藏密碼';

  @override
  String get appPrismShowPassword => '顯示密碼';

  @override
  String get appPrismSort => '排序';

  @override
  String get appPrismSubmit => '送出';

  @override
  String get appPrismDialog => '對話框';

  @override
  String get appearanceTitle => '外觀';

  @override
  String get appearanceThemeModeSectionTitle => '主題模式';

  @override
  String get appearancePreviewSemanticsLabel => '外觀預覽';

  @override
  String get appearancePreviewCaption => '預覽隨目前設定即時更新';

  @override
  String get appearanceDynamicColorLabel => '跟隨系統動態色';

  @override
  String get appearanceLensFollowTitle => '透鏡跟隨方式';

  @override
  String get appearanceLensFollowPressDescription =>
      '按下即跟隨：透鏡先移動到按下的入口，再從按壓點繼續跟手。';

  @override
  String get appearanceLensFromSelectionDescription =>
      '從目前入口拖動：透鏡停在目前選取項，從該項按相對位移跟手。';

  @override
  String get appearanceManageBarEntry => '管理底欄入口';

  @override
  String get appearanceResetAction => '恢復預設外觀';

  @override
  String get appearanceResetConfirmTitle => '恢復預設外觀';

  @override
  String get appearanceResetConfirmBody =>
      '將重設主題、配色、明暗、玻璃、底欄樣式、滑動和透鏡跟隨方式；語言、墨水屏設定與帳號資料保持不變。';

  @override
  String get appearanceResetConfirmAction => '恢復';

  @override
  String get appearanceResetDone => '已恢復預設外觀';

  @override
  String appearanceResetFailed(String error) {
    return '恢復預設外觀失敗：$error';
  }

  @override
  String get settingsSearchTooltip => '搜尋設定';

  @override
  String get settingsSearchHint => '搜尋設定';

  @override
  String get settingsSearchRecommendedTitle => '常用設定';

  @override
  String get settingsSearchNoResults => '找不到符合的設定';

  @override
  String get settingsSearchNoResultsHint => '試試主題、外觀、玻璃、底欄、快取、更新或黑名單';

  @override
  String get settingsSearchSummaryAppearanceNavigation => '外觀入口與底欄入口管理';

  @override
  String get settingsSearchKeywordsAppearanceNavigation => '設定主頁、外觀、導覽列管理、分組';

  @override
  String get settingsSearchSummaryAppearance => '主題模式、配色、玻璃、導覽與底欄、語言';

  @override
  String get settingsSearchKeywordsAppearance =>
      '主題、外觀、淺色、深色、玻璃、底欄、透鏡、配色、動態色、語言、簡繁';

  @override
  String get settingsSearchSummaryNavigationManagement => '底欄入口排序、顯示隱藏與啟動頁';

  @override
  String get settingsSearchKeywordsNavigationManagement =>
      '底欄、入口、排序、顯示隱藏、啟動頁、導覽';

  @override
  String get settingsSearchSummaryBrowsingPosts => '內容屏蔽、帖子評分折疊與懸浮操作';

  @override
  String get settingsSearchKeywordsBrowsingPosts => '設定主頁、瀏覽、帖子、屏蔽、評分、折疊、分組';

  @override
  String get settingsSearchSummaryContentFilter => '黑名單作者、關鍵詞屏蔽、屏蔽帖子與過濾規則';

  @override
  String get settingsSearchKeywordsContentFilter => '黑名單、關鍵詞、屏蔽、過濾、隱藏、帖子、使用者';

  @override
  String get settingsSearchSummaryThreadControls => '帖子懸浮按鈕的觸控區、導覽與捲動';

  @override
  String get settingsSearchKeywordsThreadControls => '帖子、懸浮、控制項、觸控區、手勢、捲動、導覽';

  @override
  String get settingsSearchSummaryStorageAbout => '資料與儲存空間、關於與更新檢查';

  @override
  String get settingsSearchKeywordsStorageAbout => '設定主頁、儲存、資料、關於、更新、分組';

  @override
  String get settingsSearchSummaryDataStorage => '快取、下載與本機資料管理';

  @override
  String get settingsSearchKeywordsDataStorage => '快取、儲存、資料、清理、下載、佔用';

  @override
  String get settingsSearchSummaryAbout => '版本、更新檢查與開源資訊';

  @override
  String get settingsSearchKeywordsAbout => '關於、版本、更新、檢查更新、開源、授權條款';

  @override
  String get settingsSearchSummaryDebug => '偵錯建置中的預覽與轉譯工具';

  @override
  String get settingsSearchKeywordsDebug => '偵錯、開發、預覽、轉譯、工具';

  @override
  String get settingsSearchSummaryThemeMode => '跟隨系統、淺色或深色';

  @override
  String get settingsSearchKeywordsThemeMode => '主題、模式、淺色、深色、暗色、明暗、跟隨系統';

  @override
  String get settingsSearchSummaryColorTheme => '暖紙、月白、絳紫與系統動態色';

  @override
  String get settingsSearchKeywordsColorTheme => '配色、顏色、主題色、暖紙、月白、絳紫、動態色、取色';

  @override
  String get settingsSearchSummaryGlass => '關閉、標準或增強的玻璃質感';

  @override
  String get settingsSearchKeywordsGlass => '玻璃、材質、透明、模糊、毛玻璃、質感';

  @override
  String get settingsSearchSummaryNavigation => '底欄樣式、滑動切換、透鏡跟隨與入口管理';

  @override
  String get settingsSearchKeywordsNavigation => '底欄、導覽、沉浸式、舊式、滑動、透鏡、跟隨、入口';

  @override
  String get settingsSearchSummaryLanguage => '保持原狀、繁轉簡與簡轉繁（同步切換介面與內文）';

  @override
  String get settingsSearchKeywordsLanguage =>
      '簡繁轉換、繁轉簡、簡轉繁、保持原狀、語言、中文、簡體、繁體、簡繁、跟隨系統';

  @override
  String get settingsSearchSummaryReset => '恢復預設主題、配色、玻璃與導覽設定';

  @override
  String get settingsSearchKeywordsReset => '恢復、預設、重設、還原';

  @override
  String get settingsSectionAppearanceNavigation => '外觀與導覽';

  @override
  String get settingsSectionBrowsingPosts => '瀏覽與帖子';

  @override
  String get settingsSectionStorageAbout => '儲存與關於';

  @override
  String get settingsSectionDebug => '偵錯';

  @override
  String get threadControlsGroupDisplay => '顯示';

  @override
  String get threadControlsGroupNavigation => '導覽';

  @override
  String get threadControlsGroupScrolling => '捲動';

  @override
  String get readerHardwarePageKeys => '硬體鍵翻頁';

  @override
  String get readerHardwarePageKeysSubtitle => '使用音量鍵或側邊翻頁鍵翻頁，僅在閱讀器與看帖頁生效';

  @override
  String get readerHardwarePageKeyDirection => '翻頁鍵方向';

  @override
  String get readerHardwarePageKeyDirectionFixed => '保持不變';

  @override
  String get readerHardwarePageKeyDirectionFollowMode => '隨模式變化';

  @override
  String get readerHardwarePageKeyDirectionFixedSubtitle => '保持不變（上鍵上一頁，下鍵下一頁）';

  @override
  String get readerHardwarePageKeyDirectionFollowModeSubtitle =>
      '隨模式變化（從右到左時上鍵下一頁，下鍵上一頁）';

  @override
  String get readerImmersiveFullscreen => '沉浸全屏閱讀';

  @override
  String get readerImmersiveFullscreenSubtitle => '隱藏狀態列與底部導覽列，僅在閱讀器內生效';

  @override
  String get appearanceTextSectionTitle => '文字';

  @override
  String get appearanceBoldFontTitle => '加粗字體';

  @override
  String get appearanceBoldFontSubtitle => '整體提升一檔字重，墨水屏和戶外更易辨認';

  @override
  String get settingsSearchSummaryBoldFont => '全應用加粗字體';

  @override
  String get settingsSearchKeywordsBoldFont => '加粗 字體 字重 bold font';

  @override
  String get appearanceEInkSectionTitle => '墨水屏';

  @override
  String get appearanceEInkModeTitle => '墨水屏模式';

  @override
  String get appearanceEInkModeSubtitle => '關閉動畫、玻璃與彩色表面，列表改用翻頁按鈕與硬體鍵瀏覽';

  @override
  String get appearanceEInkModeCaption => '切換立即生效；閱讀器內仍保留翻頁動畫，硬體鍵翻頁繼續由閱讀偏好控制。';

  @override
  String get appearanceEInkEdgeTapTitle => '邊緣點擊翻頁';

  @override
  String get appearanceEInkEdgeTapSubtitle => '在列表左右邊緣輕點翻動；含橫向手勢的頁面不啟用';

  @override
  String get settingsSectionDisplayInterface => '顯示與介面';

  @override
  String get settingsSectionReadingPosts => '閱讀與帖子';

  @override
  String get settingsSectionGeneralNetwork => '通用與網路';

  @override
  String get settingsSectionGeneral => '通用';

  @override
  String get settingsSectionNetworkStorage => '網路與儲存';

  @override
  String get settingsSearchSummaryGeneral => '簡繁轉換、外部連結與訊息提醒通道';

  @override
  String get settingsSearchKeywordsGeneral =>
      '設定主頁、通用、簡繁轉換、語言、瀏覽器、外部連結、訊息、提醒、分組';

  @override
  String get settingsSearchSummaryNetworkStorage => '本機快取瀏覽、快取上限與離線資料管理';

  @override
  String get settingsSearchKeywordsNetworkStorage =>
      '設定主頁、網路、儲存、快取、離線、資料、備份、分組';

  @override
  String get settingsSearchSummaryDisplayInterface => '外觀樣式、墨水屏模式與導覽列管理';

  @override
  String get settingsSearchKeywordsDisplayInterface =>
      '設定主頁、顯示、介面、外觀、墨水屏、導覽列管理、分組';

  @override
  String get settingsSearchSummaryReadingPosts => '帖子懸浮操作、評分折疊與恢復閱讀器';

  @override
  String get settingsSearchKeywordsReadingPosts =>
      '設定主頁、閱讀、帖子、評分、折疊、懸浮操作、恢復閱讀器、分組';

  @override
  String get settingsSearchSummaryGeneralNetwork => '介面語言、外部連結、訊息提醒與本機快取瀏覽';

  @override
  String get settingsSearchKeywordsGeneralNetwork =>
      '設定主頁、通用、網路、語言、瀏覽器、訊息、快取、離線、分組';

  @override
  String get eInkStatusEnabled => '已開啟';

  @override
  String get eInkStatusDisabled => '已關閉';

  @override
  String get eInkPagingSectionTitle => '列表與看帖翻頁';

  @override
  String get eInkCornerButtonsTitle => '右下角翻頁按鈕';

  @override
  String get eInkCornerButtonsSubtitle => '在列表與看帖頁右下角顯示上/下翻頁鍵；帶實體翻頁鍵的裝置可關閉';

  @override
  String get eInkVerticalSwipeTitle => '縱向輕劃離散翻頁';

  @override
  String get eInkVerticalSwipeSubtitle => '在列表中上下輕劃直接整屏翻頁，減少低刷屏拖影；頂部下拉仍可重新整理';

  @override
  String get settingsSearchSummaryEInk => '墨水屏模式、翻頁按鈕、邊緣點擊、縱向輕劃、硬體鍵與翻頁鍵方向';

  @override
  String get settingsSearchKeywordsEInk =>
      '墨水屏 eink 電子書 電紙書 翻頁按鈕 右下角 邊緣點擊 縱向輕劃 離散 硬體鍵 音量鍵 翻頁鍵方向 隨模式變化 從右到左 反轉 動畫 玻璃 灰階';

  @override
  String readerStepperDecrease(String label) {
    return '減小$label';
  }

  @override
  String readerStepperIncrease(String label) {
    return '增大$label';
  }

  @override
  String readerStepperValueSemantics(String label, String value) {
    return '$label，目前$value';
  }

  @override
  String readerStepperRangeHint(String min, String max) {
    return '範圍：$min – $max';
  }

  @override
  String get readerUnitPoint => '點';

  @override
  String get readerUnitMultiple => '倍';

  @override
  String get readerUnitPixel => '像素';

  @override
  String get readerUnitPercent => '%';

  @override
  String readerBookmarkDelete(String title) {
    return '刪除書籤：$title';
  }

  @override
  String get readerContentTitle => '內容';

  @override
  String threadKeywordCollapsed(String keyword) {
    return '已屏蔽命中關鍵詞「$keyword」的樓層';
  }

  @override
  String threadBlacklistAndKeywordCollapsed(String name, String keyword) {
    return '已屏蔽使用者「$name」（命中關鍵詞「$keyword」）的樓層';
  }

  @override
  String threadFilteredTailExpand(int count) {
    return '已隱藏 $count 則被屏蔽的回覆 · 點擊展開';
  }

  @override
  String threadFilteredTailCollapse(int count) {
    return '收起已隱藏的 $count 則回覆';
  }

  @override
  String get threadFilteredTailScanning => '正在整理前序頁的被屏蔽回覆…';

  @override
  String get threadFilteredTailCollecting => '正在檢查前序頁的被屏蔽回覆…';

  @override
  String get threadFilteredTailFailed => '部分前序頁未能檢查，已顯示目前結果';

  @override
  String get threadFilteredTailBudgetReached => '前序頁較多，已暫停繼續檢查';

  @override
  String get threadFilteredTailLoadMore => '繼續檢查';

  @override
  String get threadKeywordHiddenQuote => '引用發言因為關鍵詞屏蔽被隱藏';

  @override
  String get keywordThreadGateTitle => '已屏蔽的關鍵詞帖子';

  @override
  String keywordThreadGateMessage(String keyword) {
    return '此主題標題或首樓正文命中關鍵詞「$keyword」，已依本機關鍵詞規則攔截。';
  }

  @override
  String get keywordThreadGateViewOnce => '本次繼續查看';

  @override
  String get contentFilterKeywordsSection => '關鍵詞屏蔽';

  @override
  String contentFilterKeywordsCount(int count) {
    return '$count 條本機規則';
  }

  @override
  String get contentFilterKeywordsEmpty => '還沒有本機關鍵詞規則，點擊右上角新增。';

  @override
  String get contentFilterKeywordAdd => '新增關鍵詞';

  @override
  String get contentFilterKeywordEdit => '編輯關鍵詞';

  @override
  String get contentFilterKeywordLabel => '關鍵詞';

  @override
  String get contentFilterKeywordHint => '輸入要屏蔽的詞或短語（不區分大小寫）';

  @override
  String get contentFilterKeywordEmptyError => '請輸入關鍵詞';

  @override
  String get contentFilterKeywordDuplicateError => '該關鍵詞規則已存在';

  @override
  String get contentFilterKeywordScopeLabel => '屏蔽範圍';

  @override
  String get contentFilterKeywordScopeRepliesOnly => '僅回覆';

  @override
  String get contentFilterKeywordScopeRepliesOnlyDetail =>
      '命中回覆移入全帖末尾折疊欄；正常樓層內引用區塊命中時僅隱藏引用內容';

  @override
  String get contentFilterKeywordScopeIncludeBody => '包括正文';

  @override
  String get contentFilterKeywordScopeIncludeBodyDetail =>
      '同時攔截標題或首樓正文命中的主題，並隱藏回覆';

  @override
  String get contentFilterHideKeywordThreadsInLists => '在列表中隱藏標題命中關鍵詞的帖子';

  @override
  String get contentFilterHideKeywordThreadsInListsDetail =>
      '僅對作用域為「包括正文」的關鍵詞生效；關閉後列表中仍顯示標題，進帖時再提示';

  @override
  String get contentFilterKeywordDelete => '刪除';

  @override
  String contentFilterKeywordDeleted(String keyword) {
    return '已刪除關鍵詞「$keyword」';
  }

  @override
  String blacklistBlockQueued(String name) {
    return '已在本地封鎖「$name」，聯網後自動同步到網頁黑名單';
  }

  @override
  String get contentFilterWebBlacklistRemove => '移除';

  @override
  String get contentFilterWebBlacklistRemoveTitle => '移除黑名單成員';

  @override
  String contentFilterWebBlacklistRemoveBody(String name) {
    return '確定將「$name」從網頁版黑名單移除嗎？';
  }

  @override
  String contentFilterWebBlacklistRemoveApplied(String name) {
    return '已移除「$name」';
  }

  @override
  String contentFilterWebBlacklistRemoveQueued(String name) {
    return '已在本地移除「$name」，聯網後自動同步到網頁';
  }

  @override
  String contentFilterWebBlacklistRemoveNotListed(String name) {
    return '「$name」已不在網頁黑名單中';
  }

  @override
  String get contentFilterWebBlacklistRemoveFailed => '移除失敗，請稍後重試';

  @override
  String get contentFilterWebBlacklistRemoveUnknown => '暫時無法確認是否已移除，未自動重試';

  @override
  String contentFilterWebBlacklistPendingAddQueued(String uid) {
    return 'UID：$uid · 本地已封鎖，等待聯網同步';
  }

  @override
  String contentFilterWebBlacklistPendingAddVerify(String uid) {
    return 'UID：$uid · 封鎖結果待核對，請重新整理或重試';
  }

  @override
  String contentFilterWebBlacklistPendingRemoveQueued(String uid) {
    return 'UID：$uid · 本地已移除，等待聯網同步';
  }

  @override
  String contentFilterWebBlacklistPendingRemoveVerify(String uid) {
    return 'UID：$uid · 移除結果待核對，請重新整理或重試';
  }

  @override
  String get contentFilterWebBlacklistRetry => '重試';

  @override
  String get contentFilterWebBlacklistUndoPending => '撤銷';

  @override
  String get threadBlacklistExpandedNotice => '已臨時顯示此屏蔽樓層';

  @override
  String get threadBlacklistHideAgain => '隱藏';

  @override
  String get threadKeywordCollapsedGeneric => '由於你的屏蔽設定，該樓層已被屏蔽';

  @override
  String get keywordThreadGateGenericMessage => '由於你的屏蔽設定，此主題已被屏蔽。';

  @override
  String get keywordThreadGateManageRules => '管理屏蔽規則';

  @override
  String get contentFilterListThreadHidden => '由於你的屏蔽設定，該帖已被隱藏';

  @override
  String get contentFilterRevealOnce => '本次顯示';

  @override
  String get contentFilterRevealedNotice => '已臨時顯示此隱藏帖子';

  @override
  String get contentFilterHideBlockedCompletely => '徹底隱藏被屏蔽的內容';

  @override
  String get contentFilterHideBlockedCompletelyDetail =>
      '關閉時在版塊、搜尋和標籤列表中顯示已隱藏提示，打開後直接從列表移除';

  @override
  String get contentFilterTabBlock => '屏蔽詞';

  @override
  String get contentFilterTabAllow => '白名單';

  @override
  String get contentFilterWhitelistHint => '命中白名單的內容不會被關鍵詞規則屏蔽，優先順序高於屏蔽詞';

  @override
  String get contentFilterRuleKindLabel => '規則類型';

  @override
  String get contentFilterRuleKindBlock => '屏蔽詞';

  @override
  String get contentFilterRuleKindAllow => '白名單';

  @override
  String get contentFilterRuleMatchTypeLabel => '比對方式';

  @override
  String get contentFilterRuleMatchPlain => '普通關鍵詞';

  @override
  String get contentFilterRuleMatchRegex => '正則運算式';

  @override
  String get contentFilterRuleDisabled => '已停用';

  @override
  String get contentFilterKeywordRegexHint => '輸入正則運算式（可切換大小寫敏感）';

  @override
  String get contentFilterKeywordRegexError => '正則運算式格式不正確';

  @override
  String get contentFilterKeywordRegexTooLongError => '正則運算式過長（最多 160 個字元）';

  @override
  String get contentFilterWhitelistEmpty => '還沒有白名單規則，點擊右上角新增。';

  @override
  String threadKeywordExpandedDiagnostic(String keyword, String snippet) {
    return '臨時展開：命中規則「$keyword」（片段：$snippet）';
  }

  @override
  String threadKeywordExpandedRule(String keyword) {
    return '臨時展開：命中規則「$keyword」';
  }

  @override
  String get contentFilterWholeWordLabel => '拉丁字母整詞比對';

  @override
  String get contentFilterWholeWordDetail =>
      '開啟後，英文詞邊界需為非字母（例如屏蔽 AI 不會誤傷 all in 或 daily）';

  @override
  String get contentFilterCaseSensitiveLabel => '區分大小寫';

  @override
  String get contentFilterCaseSensitiveDetail => '開啟後嚴格區分英文字母大小寫';

  @override
  String get contentFilterRuleWholeWordTag => '整詞';

  @override
  String get contentFilterRuleCaseSensitiveTag => '區分大小寫';

  @override
  String get contentFilterTesterTitle => '規則即時測試';

  @override
  String get contentFilterTesterHint => '輸入測試文本，即時查看是否會被當前規則命中';

  @override
  String contentFilterTesterBlocked(String keyword, String snippet) {
    return '將被屏蔽：命中「$keyword」（$snippet）';
  }

  @override
  String contentFilterTesterExempted(String allowKeyword, String blockKeyword) {
    return '白名單豁免：命中「$allowKeyword」（原命中屏蔽詞「$blockKeyword」）';
  }

  @override
  String contentFilterTesterAllowedOnly(String keyword) {
    return '不會被屏蔽：命中白名單「$keyword」';
  }

  @override
  String get contentFilterTesterNoMatch => '不會被屏蔽：未命中任何屏蔽規則';

  @override
  String get contentFilterWhitelistedUsersSection => '可信使用者白名單';

  @override
  String contentFilterWhitelistedUsersCount(int count) {
    return '$count 位使用者';
  }

  @override
  String get contentFilterWhitelistedUsersHint => '白名單使用者的主題帖和回覆不會觸發關鍵詞屏蔽';

  @override
  String get contentFilterWhitelistedUsersEmpty => '還沒有可信使用者，點擊右上角新增使用者 UID。';

  @override
  String get contentFilterWhitelistedUserAdd => '新增可信使用者';

  @override
  String get contentFilterWhitelistedUserUidLabel => '使用者 UID';

  @override
  String get contentFilterWhitelistedUserUidHint => '輸入數字 UID（例如 12345）';

  @override
  String get contentFilterWhitelistedUserNameLabel => '備註名稱（可選）';

  @override
  String get contentFilterWhitelistedUserNameHint => '方便識別的使用者名稱或備註';

  @override
  String get contentFilterWhitelistedUserUidInvalid => '請輸入有效的純數字 UID';

  @override
  String get contentFilterWhitelistedUserDuplicate => '該使用者已在白名單中';

  @override
  String get contentFilterBackupSectionTitle => '規則備份與恢復';

  @override
  String get contentFilterBackupExport => '匯出規則備份';

  @override
  String get contentFilterBackupExportDetail => '匯出關鍵詞規則、屏蔽主題與使用者白名單為 JSON 檔案';

  @override
  String get contentFilterBackupImport => '匯入規則備份';

  @override
  String get contentFilterBackupImportDetail => '從 JSON 備份檔案合併或替換現有規則';

  @override
  String get contentFilterBackupExportSuccess => '已匯出規則備份';

  @override
  String get contentFilterBackupExportFailed => '匯出失敗，請重試';

  @override
  String get contentFilterBackupInvalidFile => '備份檔案格式無效或已損壞';

  @override
  String get contentFilterBackupUnsupportedVersion => '不支援的備份版本';

  @override
  String get contentFilterBackupFileTooLarge => '備份檔案過大';

  @override
  String get contentFilterBackupEmpty => '備份檔案中沒有可匯入的內容';

  @override
  String get contentFilterBackupPreviewTitle => '確認匯入備份';

  @override
  String contentFilterBackupPreviewSummary(
    int total,
    int keywords,
    int threads,
    int users,
  ) {
    return '共識別 $total 條記錄：關鍵詞規則 $keywords 條、屏蔽主題 $threads 條、白名單使用者 $users 位。';
  }

  @override
  String get contentFilterBackupImportMerge => '合併匯入';

  @override
  String get contentFilterBackupImportReplace => '覆蓋替換';

  @override
  String contentFilterBackupImportSuccess(int imported, int skipped) {
    return '匯入完成：新增 $imported 條，跳過 $skipped 條';
  }

  @override
  String get contentFilterBackupImportFailed => '匯入失敗，請重試';

  @override
  String get contentFilterBuiltInExemptionTitle => '系統內建豁免';

  @override
  String get contentFilterBuiltInExemptionDetail =>
      '所有版塊的置頂/公告內容以及各子版塊內的全部內容永久豁免所有本地屏蔽攔截';

  @override
  String get contentFilterBuiltInExemptionLocked => '不可關閉';

  @override
  String get contentFilterAddToWhitelistAction => '加入白名單';

  @override
  String get contentFilterWhitelistTopicAuthorAction => '將作者加入白名單';

  @override
  String contentFilterWhitelistAuthorAdded(String name) {
    return '已將 $name 加入白名單';
  }

  @override
  String get contentFilterWhitelistedUserBlacklistedError =>
      '該使用者已在網頁黑名單中，請先移出黑名單後再加入白名單';

  @override
  String get comicDownloadRateLimited => '觸發原站限流或安全校驗，已自動冷卻等待';

  @override
  String get comicDownloadAccessDenied => '原站拒絕存取，佇列已暫停';

  @override
  String get comicDownloadNetworkTransient => '網路波動，將自動重試';

  @override
  String get comicProgressiveDownloadNextFive => '漸進快取接下來 5 話';

  @override
  String get comicProgressiveDownloadUnread => '漸進快取全部未讀';

  @override
  String get comicProgressiveDownloadAll => '漸進快取全部章節';

  @override
  String comicProgressiveDownloadEnqueued(int count) {
    return '已加入 $count 話到漸進快取佇列';
  }

  @override
  String get comicProgressiveDownloadNoneAvailable => '沒有需要快取的章節';

  @override
  String get comicProgressiveQueueTitle => '漸進快取控制';

  @override
  String get comicProgressivePaceTitle => '快取節奏';

  @override
  String get comicProgressivePaceSteady => '穩妥（預設）';

  @override
  String get comicProgressivePaceSteadyHint => '單圖間隔 3–5 秒，每 40 張休整約 50 秒';

  @override
  String get comicProgressivePaceGentle => '極緩';

  @override
  String get comicProgressivePaceGentleHint => '單圖間隔 5–8 秒，每 25 張休整約 90 秒';

  @override
  String get comicProgressiveResume => '繼續';

  @override
  String get comicProgressivePause => '暫停';

  @override
  String comicProgressiveRetryAllFailed(int count) {
    return '重試全部失敗任務（$count）';
  }

  @override
  String get comicProgressiveStatusIdle => '佇列空閒';

  @override
  String comicProgressiveStatusRunning(int completed, int limit) {
    return '漸進快取中 · 本批 $completed/$limit 張';
  }

  @override
  String get comicProgressiveStatusBatchResting => '本批完成，休整中';

  @override
  String get comicProgressiveStatusRateLimitCooling => '觸發原站限流，冷卻中';

  @override
  String get comicProgressiveStatusPausedByUser => '已手動暫停';

  @override
  String get comicProgressiveStatusPausedByAccessDenied => '原站拒絕存取，已暫停';

  @override
  String get comicProgressiveStatusPausedInBackground => '背景暫緩中';

  @override
  String get comicProgressiveStatusPausedOffline => '離線模式已暫停';

  @override
  String comicProgressiveResumeAt(String time) {
    return '預計 $time 自動繼續';
  }

  @override
  String get comicProgressivePausedInBackgroundHint =>
      '回到應用程式前景亮屏後自動繼續（過檢需要前景環境）';

  @override
  String get comicProgressivePausedByAccessDeniedHint => '請稍後手動點擊繼續，或檢查登入狀態';

  @override
  String get moreStorageCacheSectionTitle => '快取管理';

  @override
  String get backupSectionTitle => '本機備份與還原';

  @override
  String get backupSectionDescription =>
      '匯出或還原書架、閱讀進度、書籤、瀏覽紀錄與外觀／閱讀偏好；不包含可再生快取、草稿與登入憑證。';

  @override
  String get backupExportAction => '匯出備份';

  @override
  String get backupImportAction => '匯入還原';

  @override
  String get backupExportInProgress => '正在匯出備份…';

  @override
  String get backupInspectInProgress => '正在驗證備份檔案…';

  @override
  String get backupRestoreInProgress => '正在還原本機資料…';

  @override
  String backupExportSuccess(String fileName) {
    return '備份已匯出：$fileName';
  }

  @override
  String get backupRestoreConfirmTitle => '確認還原本機備份';

  @override
  String get backupRestoreConfirmMessage =>
      '還原將覆蓋目前裝置的書架、閱讀進度、書籤、瀏覽紀錄以及外觀／閱讀偏好，但不會影響登入狀態與本機快取。';

  @override
  String get backupRestoreConfirmButton => '確認還原';

  @override
  String backupPreviewFileName(String fileName) {
    return '檔案：$fileName';
  }

  @override
  String backupPreviewExportedAt(String time) {
    return '備份時間：$time';
  }

  @override
  String backupPreviewAppVersion(String version) {
    return '來源版本：$version';
  }

  @override
  String backupPreviewSummary(
    int comics,
    int novels,
    int favorites,
    int bookmarks,
    int history,
    int preferences,
  ) {
    return '漫畫 $comics · 小說 $novels · 收藏 $favorites · 書籤 $bookmarks · 紀錄 $history · 偏好 $preferences';
  }

  @override
  String get backupRestoreSuccess => '本機備份已還原，相關頁面與設定已同步更新';

  @override
  String get backupErrorFileTooLarge => '備份檔案過大，無法讀取';

  @override
  String get backupErrorInvalidArchive => '無法讀取備份檔案，請確認檔案完整有效';

  @override
  String get backupErrorUnsupportedFormat => '所選檔案不是 Y300 本機備份檔';

  @override
  String get backupErrorUnsupportedVersion => '此備份由較新版本建立，請先更新應用程式後再還原';

  @override
  String get backupErrorChecksumMismatch => '備份檔案驗證失敗，內容可能已損壞或遭修改';

  @override
  String get backupErrorCorruptedPayload => '備份資料結構異常，無法還原';

  @override
  String get backupErrorIntegrityViolation => '備份資料關聯驗證未通過，已保留目前本機資料';

  @override
  String get backupErrorStorageIo => '讀寫備份檔案失敗，請檢查儲存空間與權限後重試';

  @override
  String get backupErrorRestoreRolledBack => '還原未完成，已自動回滾並保留目前本機資料';

  @override
  String get backupErrorRestoreRollbackFailed => '還原失敗且回滾未完全成功，建議重啟應用程式並檢查本機資料';

  @override
  String get backupErrorBackgroundTasksBusy => '目前有下載或同步任務正在進行，請等待完成後再還原備份';
}
