import Foundation

enum SampleDataProvider {
    static func initialPosts() -> [JandanPost] {
        boringPicsPosts() + snapPosts() + treeholePosts() + qaPosts()
    }

    // MARK: - 无聊图

    static func boringPicsPosts() -> [JandanPost] {
        let now = Date()
        return [
            JandanPost(
                id: "bp-101",
                channel: .boringPics,
                author: "苹果雪梨",
                relativeTime: "@2小时前",
                createdAt: now.addingTimeInterval(-7200),
                textContent: "刚煮好的溏心荷包蛋，猫主子全程配合演出。",
                mediaItems: [
                    MediaItem(id: "m-101", assetName: "pic_cat_egg", kind: .photo, aspectRatio: 600.0 / 740.0)
                ],
                ooCount: 330,
                xxCount: 15,
                comments: [
                    CommentItem(id: "c-101-1", author: "福尔摩斯", content: "这颗橘子放上去瞬间有煎蛋内味儿了。", relativeTime: "1小时前", ooCount: 42, xxCount: 1),
                    CommentItem(id: "c-101-2", author: "摸鱼冠军", content: "@福尔摩斯 老板刚才路过问我在看什么美食，我说在研究公司LOGO。", relativeTime: "48分钟前", ooCount: 28, xxCount: 0, replyToCommentId: "c-101-1", replyToAuthor: "福尔摩斯"),
                    CommentItem(id: "c-101-3", author: "阿喵不熬夜", content: "猫：我就睡个午觉，怎么头上长橘子了？", relativeTime: "20分钟前", ooCount: 19, xxCount: 0)
                ],
                isHot24H: true,
                isWeeklyTop: true
            ),
            JandanPost(
                id: "bp-102",
                channel: .boringPics,
                author: "Kafuka",
                relativeTime: "@3小时前",
                createdAt: now.addingTimeInterval(-10800),
                textContent: "周一早上的我本人，连耳朵都在打盹。",
                mediaItems: [
                    MediaItem(id: "m-102", assetName: "gif_sleeping_puppy", gifResourceName: "gif_sleeping_puppy", kind: .gif, aspectRatio: 1.0)
                ],
                ooCount: 101,
                xxCount: 5,
                comments: [
                    CommentItem(id: "c-102-1", author: "咸鱼翻身失败", content: "高刷屏看这只小狗打呼噜太治愈了。", relativeTime: "2小时前", ooCount: 15, xxCount: 0),
                    CommentItem(id: "c-102-2", author: "Tony老师", content: "@咸鱼翻身失败 2.4.0 修完高刷屏 GIF 之后丝滑多了。", relativeTime: "1小时前", ooCount: 22, xxCount: 0, replyToCommentId: "c-102-1", replyToAuthor: "咸鱼翻身失败")
                ],
                isHot24H: true,
                isWeeklyTop: false
            ),
            JandanPost(
                id: "bp-103",
                channel: .boringPics,
                author: "mimax75",
                relativeTime: "@4小时前",
                createdAt: now.addingTimeInterval(-14400),
                textContent: "一路扶摇直上，点开看完整发射尾迹长图！",
                mediaItems: [
                    MediaItem(id: "m-103", assetName: "pic_rocket_long", kind: .longImage, aspectRatio: 540.0 / 1960.0)
                ],
                ooCount: 186,
                xxCount: 3,
                comments: [
                    CommentItem(id: "c-103-1", author: "航天迷小李", content: "点开长图滑到底居然还藏着云海，好评！", relativeTime: "3小时前", ooCount: 17, xxCount: 0),
                    CommentItem(id: "c-103-2", author: "量子速读", content: "@航天迷小李 长图浏览能上下滚动缩放，终于不会糊成一团了。", relativeTime: "2小时前", ooCount: 9, xxCount: 0, replyToCommentId: "c-103-1", replyToAuthor: "航天迷小李")
                ],
                isHot24H: true,
                isWeeklyTop: true
            ),
            JandanPost(
                id: "bp-104",
                channel: .boringPics,
                author: "tommy997",
                relativeTime: "@5小时前",
                createdAt: now.addingTimeInterval(-18000),
                textContent: "试图假装在看季度增长柱状图，实际在等下班。",
                mediaItems: [
                    MediaItem(id: "m-104", assetName: "pic_office_meme", kind: .photo, aspectRatio: 600.0 / 520.0)
                ],
                ooCount: 245,
                xxCount: 8,
                comments: [
                    CommentItem(id: "c-104-1", author: "工位观察员", content: "第四根黄色柱子代表今天的摸鱼时长。", relativeTime: "4小时前", ooCount: 31, xxCount: 1),
                    CommentItem(id: "c-104-2", author: "咖啡续命", content: "@工位观察员 别说了，监控器里全是我自己。", relativeTime: "3小时前", ooCount: 14, xxCount: 0, replyToCommentId: "c-104-1", replyToAuthor: "工位观察员")
                ],
                isHot24H: true,
                isWeeklyTop: true
            ),
            JandanPost(
                id: "bp-105",
                channel: .boringPics,
                author: "方丈的小弟",
                relativeTime: "@6小时前",
                createdAt: now.addingTimeInterval(-21600),
                textContent: "煎蛋小鸡原地起飞动图，祝蛋友们周末愉快。",
                mediaItems: [
                    MediaItem(id: "m-105", assetName: "gif_jandan_chick", gifResourceName: "gif_jandan_chick", kind: .gif, aspectRatio: 480.0 / 560.0)
                ],
                ooCount: 412,
                xxCount: 6,
                comments: [
                    CommentItem(id: "c-105-1", author: "老蛋友", content: "经典永不过时，坚持更新，专注摸鱼！", relativeTime: "5小时前", ooCount: 54, xxCount: 0)
                ],
                isHot24H: true,
                isWeeklyTop: true
            ),
            JandanPost(
                id: "bp-106",
                channel: .boringPics,
                author: "柴犬饲养员",
                relativeTime: "@8小时前",
                createdAt: now.addingTimeInterval(-28800),
                textContent: "戴上红领巾之后突然觉得自己是全小区最体面的狗。",
                mediaItems: [
                    MediaItem(id: "m-106", assetName: "pic_shiba_dog", kind: .photo, aspectRatio: 600.0 / 680.0)
                ],
                ooCount: 274,
                xxCount: 9,
                comments: [
                    CommentItem(id: "c-106-1", author: "汪星外交官", content: "这俩小眉毛点得太灵魂了。", relativeTime: "6小时前", ooCount: 21, xxCount: 0)
                ],
                isHot24H: false,
                isWeeklyTop: true
            ),
            JandanPost(
                id: "bp-107",
                channel: .boringPics,
                author: "橘猫压键盘",
                relativeTime: "@1天前",
                createdAt: now.addingTimeInterval(-86400),
                textContent: "帮我提交了一段全是 aaaaaaa 的 PR，同事竟然点了 Approve。",
                mediaItems: [
                    MediaItem(id: "m-107", assetName: "pic_desk_cat", kind: .photo, aspectRatio: 600.0 / 620.0)
                ],
                ooCount: 519,
                xxCount: 11,
                comments: [
                    CommentItem(id: "c-107-1", author: "编译不通过", content: "一看就是资深代码审查官，眼神里满是不屑。", relativeTime: "20小时前", ooCount: 63, xxCount: 2),
                    CommentItem(id: "c-107-2", author: "橘猫压键盘", content: "@编译不通过 它只关心键盘热不热，不关心 CI 绿不绿。", relativeTime: "18小时前", ooCount: 37, xxCount: 0, replyToCommentId: "c-107-1", replyToAuthor: "编译不通过")
                ],
                isHot24H: false,
                isWeeklyTop: true
            ),
            JandanPost(
                id: "bp-108",
                channel: .boringPics,
                author: "像素复古机",
                relativeTime: "@2天前",
                createdAt: now.addingTimeInterval(-172800),
                textContent: "下班回家路上脑内自动播放 8-bit BGM。",
                mediaItems: [
                    MediaItem(id: "m-108", assetName: "pic_pixel_game", kind: .photo, aspectRatio: 600.0 / 540.0)
                ],
                ooCount: 164,
                xxCount: 4,
                comments: [
                    CommentItem(id: "c-108-1", author: "红白机玩家", content: "想顶一下那个黄色问号砖块看看掉不掉蘑菇。", relativeTime: "1天前", ooCount: 18, xxCount: 0)
                ],
                isHot24H: false,
                isWeeklyTop: false
            )
        ]
    }

    // MARK: - 随手拍

    static func snapPosts() -> [JandanPost] {
        let now = Date()
        return [
            JandanPost(
                id: "sp-201",
                channel: .snap,
                author: "霓虹雨夜",
                relativeTime: "@1小时前",
                createdAt: now.addingTimeInterval(-3600),
                textContent: "刚下过雨的街口，地面的反光比招牌还亮。",
                mediaItems: [
                    MediaItem(id: "ms-201", assetName: "pic_night_city", kind: .photo, aspectRatio: 600.0 / 800.0)
                ],
                ooCount: 218,
                xxCount: 4,
                comments: [
                    CommentItem(id: "cs-201-1", author: "胶片党", content: "构图很稳，有点赛博夜行的味道。", relativeTime: "40分钟前", ooCount: 19, xxCount: 0)
                ],
                isHot24H: true,
                isWeeklyTop: true
            ),
            JandanPost(
                id: "sp-202",
                channel: .snap,
                author: "海岸线散步",
                relativeTime: "@3小时前",
                createdAt: now.addingTimeInterval(-10800),
                textContent: "下班顺路绕去海边，正好赶上橘子海落日。",
                mediaItems: [
                    MediaItem(id: "ms-202", assetName: "pic_sunset_coast", kind: .photo, aspectRatio: 640.0 / 480.0)
                ],
                ooCount: 304,
                xxCount: 2,
                comments: [
                    CommentItem(id: "cs-202-1", author: "加班狗", content: "慕了，我这边下班只赶得上地铁晚高峰。", relativeTime: "2小时前", ooCount: 34, xxCount: 0)
                ],
                isHot24H: true,
                isWeeklyTop: true
            ),
            JandanPost(
                id: "sp-203",
                channel: .snap,
                author: "深夜放毒选手",
                relativeTime: "@5小时前",
                createdAt: now.addingTimeInterval(-18000),
                textContent: "巷子口新开的豚骨拉面，溏心蛋火候刚好。",
                mediaItems: [
                    MediaItem(id: "ms-203", assetName: "pic_ramen_bowl", kind: .photo, aspectRatio: 1.0)
                ],
                ooCount: 192,
                xxCount: 18,
                comments: [
                    CommentItem(id: "cs-203-1", author: "半夜饿醒", content: "大晚上发这个，XX 伺候（含泪点了个 OO）。", relativeTime: "4小时前", ooCount: 41, xxCount: 1)
                ],
                isHot24H: true,
                isWeeklyTop: false
            ),
            JandanPost(
                id: "sp-204",
                channel: .snap,
                author: "手冲爱好者",
                relativeTime: "@7小时前",
                createdAt: now.addingTimeInterval(-25200),
                textContent: "在家练了半个月的拉花，今天终于像一颗心了！",
                mediaItems: [
                    MediaItem(id: "ms-204", assetName: "pic_coffee_latte", kind: .photo, aspectRatio: 600.0 / 760.0)
                ],
                ooCount: 147,
                xxCount: 3,
                comments: [
                    CommentItem(id: "cs-204-1", author: "奶泡翻车王", content: "我拉出来永远像一团棉花糖，请问奶温多少度合适？", relativeTime: "5小时前", ooCount: 12, xxCount: 0),
                    CommentItem(id: "cs-204-2", author: "手冲爱好者", content: "@奶泡翻车王 大概 55-60 度停蒸汽，旋涡别太猛就行。", relativeTime: "4小时前", ooCount: 16, xxCount: 0, replyToCommentId: "cs-204-1", replyToAuthor: "奶泡翻车王")
                ],
                isHot24H: false,
                isWeeklyTop: true
            ),
            JandanPost(
                id: "sp-205",
                channel: .snap,
                author: "云海徒步者",
                relativeTime: "@1天前",
                createdAt: now.addingTimeInterval(-86400),
                textContent: "清晨六点登顶，山岚把远峰晕成了水墨画。",
                mediaItems: [
                    MediaItem(id: "ms-205", assetName: "pic_mountain_mist", kind: .photo, aspectRatio: 600.0 / 500.0)
                ],
                ooCount: 289,
                xxCount: 5,
                comments: [
                    CommentItem(id: "cs-205-1", author: "平躺选手", content: "感谢替我早起爬山，我躺在被窝里欣赏完啦。", relativeTime: "19小时前", ooCount: 29, xxCount: 0)
                ],
                isHot24H: false,
                isWeeklyTop: true
            ),
            JandanPost(
                id: "sp-206",
                channel: .snap,
                author: "风吹过樱花路",
                relativeTime: "@2天前",
                createdAt: now.addingTimeInterval(-172800),
                textContent: "老街两侧的早樱开了，路过的时候一阵花雨。",
                mediaItems: [
                    MediaItem(id: "ms-206", assetName: "pic_sakura_street", kind: .photo, aspectRatio: 600.0 / 720.0)
                ],
                ooCount: 356,
                xxCount: 6,
                comments: [
                    CommentItem(id: "cs-206-1", author: "春日来信", content: "好干净的配色，拿去做锁屏壁纸了。", relativeTime: "1天前", ooCount: 24, xxCount: 0)
                ],
                isHot24H: false,
                isWeeklyTop: true
            )
        ]
    }

    // MARK: - 树洞

    static func treeholePosts() -> [JandanPost] {
        let now = Date()
        return [
            JandanPost(
                id: "th-301",
                channel: .treehole,
                author: "深夜煮面人",
                relativeTime: "@35分钟前",
                createdAt: now.addingTimeInterval(-2100),
                textContent: "突然意识到，成年后最稳定的小确幸，居然是周五晚上不设闹钟，煮一碗加了双份青菜和荷包蛋的面，慢慢刷完一页煎蛋。",
                ooCount: 168,
                xxCount: 3,
                comments: [
                    CommentItem(id: "ct-301-1", author: "蛋友甲", content: "加一勺猪油和几滴香油，幸福感直接拉满。", relativeTime: "22分钟前", ooCount: 31, xxCount: 0),
                    CommentItem(id: "ct-301-2", author: "深夜煮面人", content: "@蛋友甲 懂行！明天就去买瓶葱油备着。", relativeTime: "15分钟前", ooCount: 14, xxCount: 0, replyToCommentId: "ct-301-1", replyToAuthor: "蛋友甲")
                ],
                isHot24H: true,
                isWeeklyTop: true
            ),
            JandanPost(
                id: "th-302",
                channel: .treehole,
                author: "工位盆栽",
                relativeTime: "@1小时前",
                createdAt: now.addingTimeInterval(-4200),
                textContent: "在公司养了三年的绿萝终于爬过隔板去邻座打招呼了，感觉它比我更擅长跨部门沟通。",
                ooCount: 243,
                xxCount: 2,
                comments: [
                    CommentItem(id: "ct-302-1", author: "HR小透明", content: "建议给绿萝发一个年度最佳协作奖。", relativeTime: "45分钟前", ooCount: 27, xxCount: 0)
                ],
                isHot24H: true,
                isWeeklyTop: true
            ),
            JandanPost(
                id: "th-303",
                channel: .treehole,
                author: "雨天听广播",
                relativeTime: "@2小时前",
                createdAt: now.addingTimeInterval(-7800),
                textContent: "整理旧书架翻出一张十年前的电影票根，字迹已经淡得快看不清了，但居然还记得那天下着大雨，散场后在屋檐下躲了二十分钟。",
                ooCount: 129,
                xxCount: 4,
                comments: [
                    CommentItem(id: "ct-303-1", author: "时光胶囊", content: "热敏纸能撑十年已经很厉害了，赶紧拍张照留档。", relativeTime: "1小时前", ooCount: 18, xxCount: 0)
                ],
                isHot24H: false,
                isWeeklyTop: true
            ),
            JandanPost(
                id: "th-304",
                channel: .treehole,
                author: "地铁末班车",
                relativeTime: "@4小时前",
                createdAt: now.addingTimeInterval(-14400),
                textContent: "学会拒绝不合理需求之后，世界并没有塌下来，对方只是平静地说了一句“好的，那我们下个迭代再看”。早知道前两年何必那么内耗。",
                ooCount: 412,
                xxCount: 5,
                comments: [
                    CommentItem(id: "ct-304-1", author: "产品经理路过", content: "其实我们提的时候也没指望这个版本一定能排进去。", relativeTime: "3小时前", ooCount: 89, xxCount: 4),
                    CommentItem(id: "ct-304-2", author: "写代码的手", content: "@产品经理路过 哈哈哈，大实话了属于是！", relativeTime: "2小时前", ooCount: 44, xxCount: 0, replyToCommentId: "ct-304-1", replyToAuthor: "产品经理路过")
                ],
                isHot24H: true,
                isWeeklyTop: true
            ),
            JandanPost(
                id: "th-305",
                channel: .treehole,
                author: "冰箱门开关器",
                relativeTime: "@6小时前",
                createdAt: now.addingTimeInterval(-21600),
                textContent: "每次明知道冰箱里没有新零食，还是会每隔半小时拉开看一眼，仿佛它会在我转身的时候自动刷新库存。",
                ooCount: 196,
                xxCount: 2,
                comments: [],
                isHot24H: false,
                isWeeklyTop: false
            ),
            JandanPost(
                id: "th-306",
                channel: .treehole,
                author: "南方冬日",
                relativeTime: "@1天前",
                createdAt: now.addingTimeInterval(-86400),
                textContent: "今天阳光太好了，把被子抱到阳台晒了四个小时，晚上钻进去全是太阳晒过的蓬松味道。",
                ooCount: 318,
                xxCount: 1,
                comments: [
                    CommentItem(id: "ct-306-1", author: "科学怪人", content: "温馨提示，其实那是纤维光氧化产生的温暖气味，安心睡吧！", relativeTime: "20小时前", ooCount: 52, xxCount: 0)
                ],
                isHot24H: false,
                isWeeklyTop: true
            )
        ]
    }

    // MARK: - 问答

    static func qaPosts() -> [JandanPost] {
        let now = Date()
        return [
            JandanPost(
                id: "qa-401",
                channel: .qa,
                author: "鱼唇的两脚兽",
                relativeTime: "@57分钟前",
                createdAt: now.addingTimeInterval(-3420),
                textContent: "预算四千左右换主力机，更看重拍照手感和系统流畅度，大家更推荐小屏旗舰还是大屏续航款？",
                ooCount: 48,
                xxCount: 3,
                comments: [
                    CommentItem(id: "cq-401-1", author: "手持小屏党", content: "每天通勤单手刷煎蛋的话，小屏真的回不去了。", relativeTime: "40分钟前", ooCount: 19, xxCount: 1),
                    CommentItem(id: "cq-401-2", author: "重度续航焦虑", content: "@手持小屏党 别听他的，电量撑不过晚饭的时候就想念大电池了。", relativeTime: "25分钟前", ooCount: 15, xxCount: 2, replyToCommentId: "cq-401-1", replyToAuthor: "手持小屏党")
                ],
                isHot24H: true,
                isWeeklyTop: true
            ),
            JandanPost(
                id: "qa-402",
                channel: .qa,
                author: "浊仁",
                relativeTime: "@1小时前",
                createdAt: now.addingTimeInterval(-4800),
                textContent: "有群星（Stellaris）高手吗？中期科研已经拉开差距，但合金产能一直被天灾按着打，星球特化应该怎么规划更省心？",
                ooCount: 73,
                xxCount: 2,
                comments: [
                    CommentItem(id: "cq-402-1", author: "第四天灾", content: "尽早拍理想城专门做铸造球，矿球找遗落世界或者上星环基地补。", relativeTime: "50分钟前", ooCount: 36, xxCount: 0),
                    CommentItem(id: "cq-402-2", author: "星海摸鱼", content: "@第四天灾 补充一句，后期帧数才是真正的大天灾。", relativeTime: "38分钟前", ooCount: 47, xxCount: 0, replyToCommentId: "cq-402-1", replyToAuthor: "第四天灾")
                ],
                isHot24H: true,
                isWeeklyTop: true
            ),
            JandanPost(
                id: "qa-403",
                channel: .qa,
                author: "BlackRule",
                relativeTime: "@2小时前",
                createdAt: now.addingTimeInterval(-7200),
                textContent: "想给家里老人配一台放在客厅看照片和视频的平板，字体清晰、不需要折腾广告弹窗，选基础款 iPad 够用吗？",
                ooCount: 64,
                xxCount: 1,
                comments: [
                    CommentItem(id: "cq-403-1", author: "家庭运维工程师", content: "基础款完全够用，记得把自动更新打开，再把常用图标放大放第一屏。", relativeTime: "1小时前", ooCount: 28, xxCount: 0)
                ],
                isHot24H: true,
                isWeeklyTop: true
            ),
            JandanPost(
                id: "qa-404",
                channel: .qa,
                author: "厨房新人",
                relativeTime: "@3小时前",
                createdAt: now.addingTimeInterval(-10800),
                textContent: "铁锅开锅之后炒蛋还是有点粘，是油温不够高还是火候没掌握好？求蛋友们传授不粘秘诀。",
                ooCount: 95,
                xxCount: 2,
                comments: [
                    CommentItem(id: "cq-404-1", author: "中华小当家", content: "热锅凉油：空锅烧到微微冒烟，关小火润一遍油倒出，再加凉油下蛋，丝滑得像溜冰场。", relativeTime: "2小时前", ooCount: 61, xxCount: 0),
                    CommentItem(id: "cq-404-2", author: "厨房新人", content: "@中华小当家 晚上回家立刻实战！谢谢大佬！", relativeTime: "1小时前", ooCount: 12, xxCount: 0, replyToCommentId: "cq-404-1", replyToAuthor: "中华小当家")
                ],
                isHot24H: true,
                isWeeklyTop: true
            ),
            JandanPost(
                id: "qa-405",
                channel: .qa,
                author: "独立开发练习生",
                relativeTime: "@5小时前",
                createdAt: now.addingTimeInterval(-18000),
                textContent: "第一次用 Xcode 27 和 SwiftUI 写个人 iOS App，瀑布流列表大家更推荐用双列 LazyVStack 还是自定义 Layout？",
                ooCount: 112,
                xxCount: 1,
                comments: [
                    CommentItem(id: "cq-405-1", author: "SwiftUI老鸟", content: "数据量适中且要按高度均衡排布的话，按预估高度分双列再放 LazyVStack 最省心，滚动帧率也稳。", relativeTime: "4小时前", ooCount: 39, xxCount: 0)
                ],
                isHot24H: false,
                isWeeklyTop: true
            ),
            JandanPost(
                id: "qa-406",
                channel: .qa,
                author: "耳机纠结症",
                relativeTime: "@8小时前",
                createdAt: now.addingTimeInterval(-28800),
                textContent: "办公室同事敲机械键盘声音像发电报，求推荐一款佩戴舒适、午休也能戴着听白噪音的降噪耳机。",
                ooCount: 83,
                xxCount: 4,
                comments: [
                    CommentItem(id: "cq-406-1", author: "静音工位", content: "入耳式看 AirPods Pro，头戴式看大法 XM 系列，别忘了给同事送一包静音垫圈。", relativeTime: "6小时前", ooCount: 25, xxCount: 0)
                ],
                isHot24H: false,
                isWeeklyTop: false
            )
        ]
    }

    // MARK: - 新鲜事

    static func initialNewsArticles() -> [NewsArticle] {
        [
            NewsArticle(
                id: "news-1",
                title: "OpenAI创造出目前最智能的文本生成器",
                author: "majer",
                topic: "人工智能",
                publishedTime: "2小时前",
                summary: "新一代大语言模型在长程推理、多轮上下文一致性与代码协同任务中刷新多项基准测试，引发开发者社区热议。",
                paragraphs: [
                    "在最新一轮公开技术评估中，新一代语言模型在复杂数学推导、长文档摘要以及跨文件代码重构任务上表现出了前所未有的连贯性。",
                    "研究人员指出，模型不仅在参数效率上做了深度蒸馏，还通过强化学习大幅减少了“一本正经胡说八道”的幻觉比例。",
                    "不过学界也提醒，评估基准高分并不等于完全自主可靠，在关键生产与科研场景中，人类审核与可验证工具链依然不可或缺。"
                ],
                coverAsset: "news_ai_orb",
                ooCount: 158,
                xxCount: 12,
                comments: [
                    CommentItem(id: "cn-1-1", author: "图灵测试员", content: "只要它能帮我把周报写得像干了十倍的活，我就认它是最智能的。", relativeTime: "1小时前", ooCount: 47, xxCount: 1),
                    CommentItem(id: "cn-1-2", author: "码农小周", content: "@图灵测试员 然后老板用另一个 AI 把你的周报总结成“摸鱼一周”。", relativeTime: "42分钟前", ooCount: 68, xxCount: 0, replyToCommentId: "cn-1-1", replyToAuthor: "图灵测试员")
                ],
                userVote: nil,
                isBookmarked: false,
                displayCommentCount: 25
            ),
            NewsArticle(
                id: "news-2",
                title: "量子隐形传送是可能的吗？是",
                author: "kingvac",
                topic: "物理",
                publishedTime: "3小时前",
                summary: "物理学家在城市商用光纤网络中成功实现了高保真度量子态隐形传态，为未来量子互联网迈出关键一步。",
                paragraphs: [
                    "很多人听到“量子隐形传送”都会联想到科幻电影里的瞬间移动，但实际上它传输的并非物质本身，而是粒子的量子态信息。",
                    "实验团队利用纠缠光子对与贝尔态测量，在常规通信光缆的噪声背景下依然保持了超过 90% 的态保真度。",
                    "这意味着未来的量子加密通信或许无需完全重铺专用线路，可以直接复用现有城市骨干光纤设施。"
                ],
                coverAsset: "news_blue_fireball",
                ooCount: 132,
                xxCount: 7,
                comments: [
                    CommentItem(id: "cn-2-1", author: "薛定谔的猫", content: "先别管量子态了，什么时候能把我早高峰的肉身传送到工位？", relativeTime: "2小时前", ooCount: 53, xxCount: 0)
                ],
                userVote: nil,
                isBookmarked: false,
                displayCommentCount: 18
            ),
            NewsArticle(
                id: "news-3",
                title: "澳洲上空出现一个惊人明亮的蓝色大火球",
                author: "kingvac",
                topic: "天文",
                publishedTime: "5小时前",
                summary: "澳大利亚西北部夜空划过一颗耀眼的蓝绿色火流星，数个州的行车记录仪与天文监测站均拍下了壮观画面。",
                paragraphs: [
                    "当地时间凌晨一点左右，许多夜班工人和天文爱好者目击到一道明亮的蓝白色光束划破夜空，持续时间超过三秒。",
                    "天文学家分析光谱特征后认为，这颗流星体富含镁元素，在高速冲入大气层剧烈燃烧时释放出了标志性的蓝绿光芒。",
                    "初步轨道测算表明它是一颗自然小天体，而非再入大气层的航天器残骸，目前研究团队正在估算可能的陨石落区。"
                ],
                coverAsset: "news_blue_fireball",
                ooCount: 114,
                xxCount: 4,
                comments: [
                    CommentItem(id: "cn-3-1", author: "观星者", content: "每次大流星都精准避开我所在的城市，或者正好赶上阴天。", relativeTime: "3小时前", ooCount: 29, xxCount: 0)
                ],
                userVote: nil,
                isBookmarked: false,
                displayCommentCount: 12
            ),
            NewsArticle(
                id: "news-4",
                title: "为什么猫总是精准挑选你最忙的时候踩键盘",
                author: "sein",
                topic: "动物",
                publishedTime: "6小时前",
                summary: "动物行为学者观察发现，猫咪对发热平面与主人视线焦点的双重偏好，让笔记本电脑成为了天然“吸猫磁铁”。",
                paragraphs: [
                    "当你全神贯注盯着屏幕敲代码时，家里的猫往往会优雅地跨过桌面，精准坐在回车键与触控板之间。",
                    "研究者指出，一方面笔记本键盘区常年维持在 35 到 40 摄氏度，对偏爱温暖表面的猫咪极具吸引力；另一方面，猫咪早已学会观察人类注意力集中的物体。",
                    "如果想优雅地保住正在编辑的文档，在旁边放一个尺寸刚好、垫着旧毛衣的浅纸盒，成功率通常会超过八成。"
                ],
                coverAsset: "pic_desk_cat",
                ooCount: 205,
                xxCount: 3,
                comments: [
                    CommentItem(id: "cn-4-1", author: "铲屎官一号", content: "试过在旁边放纸盒，结果它前半身在纸盒里，两条后腿继续踩我的 F5。", relativeTime: "4小时前", ooCount: 64, xxCount: 0)
                ],
                userVote: nil,
                isBookmarked: false,
                displayCommentCount: 31
            ),
            NewsArticle(
                id: "news-5",
                title: "深海热液口旁发现全新透明章鱼种群",
                author: "majer",
                topic: "生物",
                publishedTime: "8小时前",
                summary: "遥控深潜器在太平洋 2800 米深处记录下罕见的“玻璃章鱼”育幼场景，其几乎透明的身体令人叹为观止。",
                paragraphs: [
                    "科考船在近期一次海底山脉测绘任务中，意外捕捉到了多只近乎全透明的深海章鱼在热液口边缘静静孵化卵群的珍贵影像。",
                    "除了视神经、眼球和消化道外，这种章鱼全身几乎完全透光，能在漆黑的深海环境中有效躲避具备生物荧光探测能力的捕食者。",
                    "由于深海低温导致新陈代谢极慢，科学家推测雌性章鱼守候这批卵孵化的时间可能长达数年。"
                ],
                coverAsset: nil,
                ooCount: 98,
                xxCount: 2,
                comments: [],
                userVote: nil,
                isBookmarked: false,
                displayCommentCount: 14
            ),
            NewsArticle(
                id: "news-6",
                title: "科学家终于解释了为何午睡超过30分钟反而更困",
                author: "邻家老王",
                topic: "健康",
                publishedTime: "10小时前",
                summary: "睡眠实验室通过脑电图追踪发现，20分钟左右的浅睡能清除腺苷堆积，而一旦滑入慢波深睡则会触发强烈的睡眠惯性。",
                paragraphs: [
                    "很多人都有过这样的体验：本来只想趴在桌上小憩一会儿，结果一觉醒来头昏脑胀，比没睡之前还要难受。",
                    "睡眠医学研究表明，入睡后大约 25 到 30 分钟大脑就会开始进入深度慢波睡眠阶段，此时被闹钟强行唤醒，前额叶皮层需要长达半小时才能恢复正常血流与清醒度。",
                    "因此最理想的职场“能量小睡”时长是 15 至 20 分钟；如果在午睡前喝半杯黑咖啡，还能恰好在醒来时迎来咖啡因起效的“咖啡盹”效果。"
                ],
                coverAsset: nil,
                ooCount: 276,
                xxCount: 5,
                comments: [
                    CommentItem(id: "cn-6-1", author: "午休大师", content: "道理我都懂，但每次定 20 分钟闹钟，醒来手比脑子快直接按掉了。", relativeTime: "7小时前", ooCount: 41, xxCount: 0)
                ],
                userVote: nil,
                isBookmarked: false,
                displayCommentCount: 42
            ),
            NewsArticle(
                id: "news-7",
                title: "欧洲航天局计划在月球南极测试太阳能熔岩砖打印",
                author: "kingvac",
                topic: "航天",
                publishedTime: "12小时前",
                summary: "利用聚光镜将月壤直接烧结成高强度互锁建材，有望把未来月球基地的地球发射成本削减九成以上。",
                paragraphs: [
                    "把一公斤建筑材料从地球运往月球表面需要耗费数十万美元，因此“就地取材”一直是月球科研站建设的核心思路。",
                    "最新地面模拟测试中，工程师使用菲涅尔透镜汇聚太阳光，将模拟月壤粉末逐层烧结成了类似乐高积木的互锁砖块，其抗压强度已接近常规混凝土。",
                    "下一步团队将在真空低重力模拟舱中验证自动化机械臂的连续砌筑能力。"
                ],
                coverAsset: nil,
                ooCount: 89,
                xxCount: 3,
                comments: [],
                userVote: nil,
                isBookmarked: false,
                displayCommentCount: 9
            ),
            NewsArticle(
                id: "news-8",
                title: "研究显示每天散步20分钟可显著改善夜间睡眠深度",
                author: "sein",
                topic: "生活",
                publishedTime: "1天前",
                summary: "一项覆盖两万名上班族的追踪调查指出，傍晚前的温和步行不仅降低皮质醇水平，还能让入睡潜伏期缩短近三分之一。",
                paragraphs: [
                    "相比睡前高强度运动可能导致的交感神经兴奋，在日落前后进行 20 至 30 分钟的轻松散步被证明对昼夜节律更加友好。",
                    "研究人员发现，自然光线的渐暗信号与温和节律性的步频结合，有助于松果体在夜间按时分泌褪黑素。",
                    "哪怕只是提前一站下地铁慢慢走回家，坚持两周后受试者的主观睡眠质量评分也出现了明显提升。"
                ],
                coverAsset: nil,
                ooCount: 163,
                xxCount: 6,
                comments: [],
                userVote: nil,
                isBookmarked: false,
                displayCommentCount: 19
            ),
            NewsArticle(
                id: "news-9",
                title: "古罗马混凝土为何历经两千年海水冲刷依然越泡越硬",
                author: "majer",
                topic: "历史",
                publishedTime: "1天前",
                summary: "材料学家发现古罗马工匠使用的“热拌生石灰”工艺在结构内部留下了自愈微晶，遇到裂缝渗水会自动重新结晶封口。",
                paragraphs: [
                    "现代钢筋混凝土码头在海水中通常几十年就会出现侵蚀剥落，但两千年前的古罗马港口防波堤至今依然屹立不倒。",
                    "通过高分辨率拉曼光谱扫描，研究团队发现古罗马灰浆中白色的石灰碎屑并非搅拌不均的瑕疵，而是高温拌合留下的“活性储备”。",
                    "每当微小裂纹出现并渗入海水，这些富钙颗粒便会溶解并与火山灰反应生成新的晶体，自动把裂缝重新焊死。"
                ],
                coverAsset: nil,
                ooCount: 221,
                xxCount: 4,
                comments: [],
                userVote: nil,
                isBookmarked: false,
                displayCommentCount: 27
            ),
            NewsArticle(
                id: "news-10",
                title: "日本工程师开发出可回收的“纸质”电子墨水标签",
                author: "邻家老王",
                topic: "科技",
                publishedTime: "2天前",
                summary: "基于纤维素基底与超薄导电油墨的新型低功耗显示膜，能够在断电状态下保持文字显示数月，并支持常规造纸工艺回收。",
                paragraphs: [
                    "商超货架与物流包裹每年消耗大量塑料标签与一次性热敏纸，新型纸基电子墨水希望在不牺牲可读性的前提下解决电子垃圾难题。",
                    "该显示膜厚度与普通明信片相近，借助 NFC 无线近场能量即可在一秒内刷新价格或物流条码，无需内置电池。",
                    "团队正在优化防潮涂层，预计明年率先在部分冷链与书店场景试点。"
                ],
                coverAsset: nil,
                ooCount: 109,
                xxCount: 3,
                comments: [],
                userVote: nil,
                isBookmarked: false,
                displayCommentCount: 11
            )
        ]
    }
}
