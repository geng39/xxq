/*
 Navicat Premium Dump SQL

 Source Server         : local
 Source Server Type    : MySQL
 Source Server Version : 80045 (8.0.45)
 Source Host           : localhost:3306
 Source Schema         : exam_plus

 Target Server Type    : MySQL
 Target Server Version : 80045 (8.0.45)
 File Encoding         : 65001

 Date: 10/04/2026 00:45:37
*/

create database if not exists `exam_plus_dingz`  ;
use exam_plus_dingz;
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for ai_generation_log
-- ----------------------------
DROP TABLE IF EXISTS `ai_generation_log`;
CREATE TABLE `ai_generation_log`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '类型: question/grading/qa',
  `model` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '使用的模型',
  `params` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '请求参数快照',
  `prompt` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '提示词',
  `status` tinyint NULL DEFAULT 1 COMMENT '状态: 1-成功 0-失败',
  `error_msg` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '错误信息',
  `teacher_id` bigint NULL DEFAULT NULL COMMENT '操作教师ID',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = 'AI调用日志' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of ai_generation_log
-- ----------------------------
INSERT INTO `ai_generation_log` VALUES (4, 'question', 'default', '{\"subject\":\"Java程序设计\",\"knowledgePoints\":\"集合 列表 \",\"type\":1,\"difficulty\":1,\"count\":3,\"extraRequirement\":\"\"}', '集合 列表 ', 1, NULL, 2, '2026-04-09 21:51:59');

-- ----------------------------
-- Table structure for ai_qa_message
-- ----------------------------
DROP TABLE IF EXISTS `ai_qa_message`;
CREATE TABLE `ai_qa_message`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `session_id` bigint NOT NULL COMMENT '会话ID',
  `role` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '角色: user/assistant',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '消息内容',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_session_id`(`session_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 15 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = 'AI答疑消息' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of ai_qa_message
-- ----------------------------
INSERT INTO `ai_qa_message` VALUES (1, 1, 'user', 'ac', '2026-03-25 19:54:24');
INSERT INTO `ai_qa_message` VALUES (2, 1, 'assistant', '你好！你输入的“ac”可能有多种含义，比如：\n\n- **AC**（Alternating Current）：交流电，物理/电工学中常见；\n- **AC**（Accept）：在编程题或算法题中，常指“Accepted”，即代码通过了所有测试用例；\n- **AC**（Admission Control）：网络或系统中的准入控制；\n- **AC**（Air Conditioning）：空调；\n- **AC**（Autocorrelation）：自相关（统计/信号处理）；\n- 或是某个缩写、课程代号、考试科目（如某校的“AC课程”）？\n\n为了更准确地帮你，请补充一下上下文，例如：\n- 这是在哪门课/考试/题目中看到的？\n- 是选择题？填空题？还是代码题里的提示？\n- 有没有完整题目或选项？\n\n我随时等你补充 😊', '2026-03-25 19:54:29');
INSERT INTO `ai_qa_message` VALUES (3, 8, 'user', '如何分析选择题的干扰项？', '2026-03-28 16:25:24');
INSERT INTO `ai_qa_message` VALUES (4, 8, 'assistant', '分析选择题的干扰项是提升答题准确率和思维深度的关键能力，尤其在中高考、考研、公务员考试等标准化测试中极为重要。以下是系统、实用的干扰项分析方法，分为**识别类型 → 剖析逻辑 → 反向排除 → 主动预判**四个层次：\n\n---\n\n### 一、常见干扰项的6大类型（附典型例子）\n\n| 类型 | 特征 | 举例（物理题） | 设计意图 |\n|------|------|----------------|-----------|\n| **1. 似是而非型** | 表述看似合理，但偷换概念或条件 | 题干：匀速圆周运动的物体受力平衡？<br>干扰项：“合力为零”（×，实际合力提供向心力） | 利用学生对“平衡”“匀速”的直觉误解 |\n| **2. 以偏概全型** | 把局部结论推广到整体 | 题干：关于光的波动性，正确的是？<br>干扰项：“所有光现象都能用波动理论解释”（×，光电效应需粒子性） | 混淆适用范围，考查概念边界 |\n| **3. 数据陷阱型** | 数值计算干扰，单位/数量级/正负号错误 | 题干：某电阻两端电压2V，电流0.5A，求功率？<br>干扰项：**0.25W**（误用 *I²R* 但未先算 *R*）、**4W**（误用 *U/I*） | 考查公式选用与单位意识 |\n| **4. 绝对化表述型** | 含“一定”“必然”“都”“从不”等绝对词 | 干扰项：“温度升高，物体的内能**一定**增加”（×，若同时对外做功且Q<W，可能减少） | 考查物理过程的多因素性 |\n| **5. 张冠李戴型** | 混淆相似概念/人物/定律/实验 | 干扰项：“卢瑟福通过α粒子散射实验发现了**中子**”（×，发现原子核；查德威克发现中子） | 考查基础知识准确性 |\n| **6. 无关信息型** | 添加题干未提及、与解题无关的细节 | 题干问“细胞有丝分裂中期特征”，干扰项：“纺锤丝由中心体发出”（动物细胞对，但植物细胞无中心体——此细节超范围且易误导） | 制造认知负荷，干扰焦点 |\n\n---\n\n### 二、三步干扰项拆解法（实战技巧）\n\n#### ✅ 第一步：**标注关键词**  \n- 圈出题干中的**限定词**（如“主要”“直接”“最可能”“首次”）  \n- 划出选项中的**绝对词、因果词、比较词**（如“因此”“导致”“比……更”）\n\n> 📌 示例：  \n> 题干：“下列**最能体现**孟德尔遗传定律本质的是？”  \n> → 干扰项若说“F₂代出现3:1性状分离”，虽正确但只是**现象**，非“本质”（本质是**等位基因分离与非等位基因自由组合**）\n\n#### ✅ 第二步：**追溯依据**  \n对每个选项问：  \n- 这个说法在教材/课标/权威定义中是否有明确支持？  \n- 是否存在反例？（尤其注意生物学、化学中的例外情况）  \n- 是否混淆了“原因”与“结果”、“必要条件”与“充分条件”？\n\n#### ✅ 第三步：**反向验证**  \n假设该干扰项为正确，是否会导致题干条件矛盾？  \n→ 若矛盾，则排除；若成立但非最佳，则保留对比。\n\n> 💡 小技巧：把干扰项代入题干，读成完整句子，语义是否通顺严谨？  \n> 例：“DNA复制需要RNA引物” ✔️；  \n> “DNA复制需要**DNA引物**” ❌（直接暴露错误）\n\n---\n\n### 三、高阶策略：从命题者视角预判干扰项\n\n| 命题逻辑 | 学生常见误区 | 如何主动防范 |\n|----------|----------------|----------------|\n| **考核心概念辨析**（如：速度vs速率、电动势vs电压） | 模糊术语内涵外延 | ✦ 建立「概念对比表」', '2026-03-28 16:25:50');
INSERT INTO `ai_qa_message` VALUES (5, 10, 'user', '这个知识点怎么理解？', '2026-03-28 16:26:16');
INSERT INTO `ai_qa_message` VALUES (6, 10, 'assistant', '你好！你提到“这个知识点”，但还没有具体说明是哪个知识点 😊  \n为了能更准确、有针对性地帮你理解，麻烦你提供以下任一信息：\n\n- 知识点的名称（例如：“贝叶斯定理”“TCP三次握手”“动量守恒定律”“虚拟内存”等）  \n- 所在学科/课程（如：高中物理、考研英语、Python编程、数据库原理等）  \n- 相关的公式、概念描述、题目截图或你的困惑点（比如：“为什么电流方向与电子移动方向相反？”“softmax函数为什么要减去最大值？”）\n\n只要你告诉我具体内容，我就可以为你：\n\n✅ 拆解核心定义  \n✅ 用生活化例子类比说明  \n✅ 配图/表格/代码辅助理解（如适用）  \n✅ 标注易错点和考试常考点  \n✅ 提供1–2道典型练习题（附解析）\n\n期待你的补充～ 🌟', '2026-03-28 16:26:22');
INSERT INTO `ai_qa_message` VALUES (7, 11, 'user', '我想提问关于数据结构与算法的问题', '2026-03-28 16:45:23');
INSERT INTO `ai_qa_message` VALUES (8, 11, 'assistant', '当然可以！欢迎提问关于**数据结构与算法**（Data Structures & Algorithms, DSA）的任何问题，例如：\n\n- 某种数据结构的原理、实现或适用场景（如：链表 vs 数组、红黑树的性质、跳表如何工作）\n- 经典算法的理解与分析（如：快速排序的分区过程、Dijkstra 算法的贪心策略、KMP 的 next 数组构建）\n- 时间/空间复杂度分析（大 O 分析技巧、递归树/主定理应用）\n- 刷题思路（LeetCode / 牛客网常见题型：双指针、滑动窗口、DFS/BFS、动态规划状态定义等）\n- 实际应用中的权衡（如：哈希表冲突解决方式的选择、何时用堆 vs 优先队列）\n\n📌 **小提示**：如果你有具体的题目、代码片段、或某个卡壳的概念（比如“为什么并查集要路径压缩？”、“AVL 树的四种旋转怎么记？”），直接贴出来，我可以帮你一步步拆解、图解或手推过程！\n\n请随时开始你的问题 👇', '2026-03-28 16:45:30');
INSERT INTO `ai_qa_message` VALUES (9, 12, 'user', '我想提问关于计算机网络的问题', '2026-04-09 16:38:25');
INSERT INTO `ai_qa_message` VALUES (10, 12, 'assistant', '当然可以！请随时提出你的计算机网络相关问题，比如：\n\n- OSI 七层模型与 TCP/IP 四层模型的区别与对应关系  \n- TCP 和 UDP 的核心区别及典型应用场景  \n- 三次握手与四次挥手的过程、原因及常见面试题（如为什么是三次？为什么挥手要四次？）  \n- IP 地址分类、子网划分、CIDR 与路由聚合  \n- HTTP/HTTPS 原理、状态码、缓存机制、TLS 握手过程  \n- DNS 解析流程、DNS 记录类型（A、CNAME、NS、TXT 等）  \n- ARP、ICMP、NAT、DHCP 等协议的作用与工作原理  \n- 网络设备（集线器、交换机、路由器、防火墙）的工作层级与区别  \n- 拥塞控制（慢启动、拥塞避免、快重传、快恢复）或流量控制机制  \n\n🎯 你也可以提供具体题目（选择题、简答题、实验题等），我可以帮你分析、解答并讲解背后的原理。\n\n请告诉我你想了解的具体问题吧！😊', '2026-04-09 16:38:32');
INSERT INTO `ai_qa_message` VALUES (11, 12, 'user', '举个例子说明', '2026-04-09 16:55:50');
INSERT INTO `ai_qa_message` VALUES (12, 12, 'assistant', '好的！我们来举一个**经典且实用的例子**，帮助你理解计算机网络中一个核心概念：\n\n---\n\n### 🌐 例子：当你在浏览器输入 `https://www.baidu.com` 并按下回车后，发生了什么？  \n（从网络协议栈角度，简明梳理关键步骤）\n\n这是一个综合考查 DNS、HTTP/HTTPS、TCP、IP、ARP、TLS 等多层协议协同工作的典型场景。我们分步说明（按时间顺序 + 协议层级）：\n\n---\n\n#### ✅ 步骤 1：域名解析（应用层 → DNS 协议）\n- 浏览器检查本地缓存（DNS 缓存、hosts 文件）→ 若无，则向**本地 DNS 服务器**（如运营商 DNS 或 8.8.8.8）发起 **DNS 查询请求**（UDP 端口 53）。\n- 经过递归查询（可能涉及根域名服务器 → .com 顶级域 → baidu.com 权威服务器），最终获得 `www.baidu.com` 对应的 **IPv4 地址**（例如 `110.242.68.4`）。\n\n🔹 *知识点*：DNS 是应用层协议，通常基于 UDP；若响应超长（>512 字节）或需可靠性，会降级用 TCP。\n\n---\n\n#### ✅ 步骤 2：建立 TCP 连接（传输层 → TCP 协议）\n- 浏览器使用获取到的 IP 和 HTTPS 默认端口 **443**，向服务器发起 **TCP 三次握手**：\n  ```text\n  客户端 → 服务端：SYN (seq=x)  \n  服务端 → 客户端：SYN-ACK (seq=y, ack=x+1)  \n  客户端 → 服务端：ACK (seq=x+1, ack=y+1)\n  ```\n- 握手成功后，TCP 连接建立，进入“ESTABLISHED”状态，为后续加密通信提供可靠通道。\n\n🔹 *知识点*：TCP 提供面向连接、可靠、有序、全双工的数据传输。\n\n---\n\n#### ✅ 步骤 3：TLS 握手（安全层 → TLS 协议，运行在 TCP 之上）\n- 在 TCP 连接基础上，浏览器与百度服务器进行 **TLS 1.2/1.3 握手**（以 TLS 1.2 为例）：\n  1. `ClientHello`：支持的加密套件、随机数、SNI（指明访问的是 `www.baidu.com`）  \n  2. `ServerHello` + 证书（含公钥）、`ServerKeyExchange`（可选）、`ServerHelloDone`  \n  3. 客户端验证证书（由可信 CA 签发，域名匹配，未过期等）→ 生成**预主密钥**，用服务器公钥加密发送（`ClientKeyExchange`）  \n  4. 双方用随机数 + 预主密钥生成**会话密钥**（对称加密密钥）→ 后续 HTTP 数据将用该密钥加密  \n  5. `ChangeCipherSpec` + `Finished`（验证密钥一致性和握手完整性）\n\n🔹 *知识点*：HTTPS = HTTP + TLS；TLS 解决机密性、完整性、身份认证问题。\n\n---\n\n#### ✅ 步骤 4：发送 HTTPS 请求（应用层 → HTTP 协议）\n- TLS 加密通道建立后，浏览器发送加密的 HTTP 请求：\n  ```http\n  GET / HTTP/1.1\n  Host: www.baidu.com\n  User-Agent: Mozilla/5.0 ...\n  Accept: text/html\n  ```\n- 百度服务器解密后处理请求，返回加密的 HTML 响应（状态码 `200 OK`）。\n\n🔹 *知识点*：HTTP 是明文协议，HTTPS 中它被 TLS “封装”，全程加密传输。\n\n---\n\n#### ✅ 步骤 5：（可选）ARP 获取 MAC 地址（网络接口层）\n- 若目标 IP 不在同一子网，数据包会发给默认网关（路由器）；  \n- 若网关 IP 已知但**缺少其 MAC 地址**，主机将发起 **ARP 请求**（广播）：“谁有 192.168.1.1 的 MAC？” → 网关回应 ARP Reply，告知自己的 MAC。\n\n🔹 *知识点*：ARP 是 IPv4 的地址解析协议，工作在数据链路层，无端口号，不跨网段。\n\n---\n\n✅ 最', '2026-04-09 16:56:12');
INSERT INTO `ai_qa_message` VALUES (13, 13, 'user', '进程和线程有什么区别？', '2026-04-09 23:25:15');
INSERT INTO `ai_qa_message` VALUES (14, 13, 'assistant', '进程（Process）和线程（Thread）是操作系统中两个核心的并发执行单元，它们既有联系又有本质区别。以下是它们的主要区别，从多个维度进行对比说明：\n\n---\n\n### ✅ 一、基本定义\n\n| 概念 | 定义 |\n|------|------|\n| **进程** | 是**资源分配的基本单位**，拥有独立的内存空间（代码段、数据段、堆、栈等）、文件描述符、信号处理函数等系统资源。一个程序运行一次就创建一个进程。 |\n| **线程** | 是**CPU调度的基本单位**，是进程内的一个执行流；同一进程内的多个线程**共享进程的资源**（如内存地址空间、打开的文件等），但各自拥有独立的栈、寄存器状态和线程本地存储（TLS）。 |\n\n> 💡 类比：  \n> - 进程 ≈ 一个“公司”（有自己独立的办公室、资产、员工档案）  \n> - 线程 ≈ 公司里的“员工”（共用办公室和资源，但各自有独立的工作台和任务）\n\n---\n\n### ✅ 二、核心区别对比表\n\n| 对比维度         | 进程（Process）                          | 线程（Thread）                              |\n|------------------|------------------------------------------|---------------------------------------------|\n| **资源拥有**     | 拥有独立的内存空间和系统资源             | 共享所属进程的资源，仅私有栈、寄存器等      |\n| **创建/销毁开销** | 开销大（需分配内存、建立页表、初始化 PCB） | 开销小（只需分配栈和线程控制块 TCB）        |\n| **通信方式**     | 复杂（管道、消息队列、共享内存、信号等） | 简单高效（直接读写共享内存，需同步机制保护）|\n| **同步机制**     | 进程间同步较复杂（如信号量、文件锁）     | 线程间同步简单（互斥锁 `mutex`、条件变量等）|\n| **独立性**       | 彼此隔离，一个进程崩溃不影响其他进程     | 同一进程内线程共享地址空间，一个线程崩溃可能导致整个进程终止（如野指针写坏共享数据） |\n| **切换代价**     | 高（需切换页表、刷新 TLB、保存完整上下文）| 低（只需切换栈和寄存器，共享页表）          |\n| **并发粒度**     | 粗粒度并发                               | 细粒度并发，适合高并发 I/O 或计算密集型任务 |\n\n---\n\n### ✅ 三、典型应用场景\n\n- **多进程适用场景**：\n  - 需要高稳定性与隔离性（如 Web 服务器为每个请求 fork 子进程处理）\n  - CPU 密集型 + 多核并行（Python 的 `multiprocessing` 绕过 GIL）\n  - 不同用户/权限隔离（如浏览器每个 Tab 使用独立进程）\n\n- **多线程适用场景**：\n  - I/O 密集型任务（如网络请求、文件读写），利用阻塞等待时间做其他工作\n  - 需要频繁通信与共享数据的协作任务（如 GUI 应用：主线程处理界面，后台线程加载数据）\n  - 轻量级并发（如 Java Web 应用中的 Servlet 容器使用线程池）\n\n---\n\n### ✅ 四、补充说明（常见误区）\n\n- ❌ “线程比进程更‘轻量’，所以一定更好”？  \n  → 不一定。线程缺乏隔离性，bug 更难排查（如竞态、死锁），且无法利用多核绕过语言限制（如 Python 的 GIL 限制 CPython 中多线程无法真正并行 CPU 计算）。\n\n- ❌ “进程不能并发，只有线程能并发”？  \n  → 错。现代 OS 支持多进程并发执行（抢占式调度），且多进程天然可跨 CPU 核心并行。\n\n- ✅ 关系总结：  \n  > **一个进程至少包含一个线程（主线程）；一个进程可拥有多个线程；线程不能脱离进程而存在。**\n\n---\n\n如需进一步理解，我可以为你提供：\n- 🧩 C/C++ 中 `fork()` vs `pthread_create()` 示例代码  \n- 🐍 Python 中 `threading` 和 `multiprocessing` 对比示例  \n- 📊 图解进程/线程内存布局（虚拟地址空间划分', '2026-04-09 23:25:39');

-- ----------------------------
-- Table structure for ai_qa_session
-- ----------------------------
DROP TABLE IF EXISTS `ai_qa_session`;
CREATE TABLE `ai_qa_session`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `student_id` bigint NOT NULL COMMENT '学生ID',
  `question_id` bigint NULL DEFAULT NULL COMMENT '关联题目ID',
  `title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '会话标题',
  `status` tinyint NULL DEFAULT 1 COMMENT '状态: 1-活跃 0-结束',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_student_id`(`student_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 14 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = 'AI答疑会话' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of ai_qa_session
-- ----------------------------
INSERT INTO `ai_qa_session` VALUES (1, 4, NULL, '新对话', 1, '2026-03-25 19:47:28', '2026-03-25 19:47:28');
INSERT INTO `ai_qa_session` VALUES (2, 5, NULL, '新对话', 1, '2026-03-28 12:32:37', '2026-03-28 12:32:37');
INSERT INTO `ai_qa_session` VALUES (3, 5, NULL, '新对话', 1, '2026-03-28 12:32:39', '2026-03-28 12:32:39');
INSERT INTO `ai_qa_session` VALUES (4, 5, NULL, '新对话', 1, '2026-03-28 12:32:40', '2026-03-28 12:32:40');
INSERT INTO `ai_qa_session` VALUES (5, 5, NULL, '新对话', 1, '2026-03-28 12:32:41', '2026-03-28 12:32:41');
INSERT INTO `ai_qa_session` VALUES (6, 5, NULL, '新对话', 1, '2026-03-28 12:32:41', '2026-03-28 12:32:41');
INSERT INTO `ai_qa_session` VALUES (7, 5, NULL, '新对话', 1, '2026-03-28 12:32:41', '2026-03-28 12:32:41');
INSERT INTO `ai_qa_session` VALUES (8, 3, NULL, '新对话', 1, '2026-03-28 16:25:23', '2026-03-28 16:25:23');
INSERT INTO `ai_qa_session` VALUES (9, 3, NULL, '新对话', 1, '2026-03-28 16:25:35', '2026-03-28 16:25:35');
INSERT INTO `ai_qa_session` VALUES (10, 3, NULL, '新对话', 1, '2026-03-28 16:26:07', '2026-03-28 16:26:07');
INSERT INTO `ai_qa_session` VALUES (11, 3, NULL, '新对话', 1, '2026-03-28 16:45:23', '2026-03-28 16:45:23');
INSERT INTO `ai_qa_session` VALUES (12, 3, NULL, '新对话', 1, '2026-04-09 16:38:25', '2026-04-09 16:38:25');
INSERT INTO `ai_qa_session` VALUES (13, 3, NULL, '新对话', 1, '2026-04-09 23:25:15', '2026-04-09 23:25:15');

-- ----------------------------
-- Table structure for class_student
-- ----------------------------
DROP TABLE IF EXISTS `class_student`;
CREATE TABLE `class_student`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `class_id` bigint NOT NULL COMMENT '班级ID',
  `student_id` bigint NOT NULL COMMENT '学生ID',
  `join_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '加入时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_class_student`(`class_id` ASC, `student_id` ASC) USING BTREE,
  INDEX `idx_student_id`(`student_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 19 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '班级学生关联表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of class_student
-- ----------------------------
INSERT INTO `class_student` VALUES (1, 1, 3, '2026-04-09 18:25:00');
INSERT INTO `class_student` VALUES (4, 1, 6, '2026-04-09 18:25:00');
INSERT INTO `class_student` VALUES (5, 1, 7, '2026-04-09 18:25:00');
INSERT INTO `class_student` VALUES (6, 1, 8, '2026-04-09 18:25:00');
INSERT INTO `class_student` VALUES (7, 1, 9, '2026-04-09 18:25:00');
INSERT INTO `class_student` VALUES (8, 1, 10, '2026-04-09 18:25:00');
INSERT INTO `class_student` VALUES (9, 1, 11, '2026-04-09 18:25:00');
INSERT INTO `class_student` VALUES (10, 1, 12, '2026-04-09 18:25:00');
INSERT INTO `class_student` VALUES (11, 1, 13, '2026-04-09 18:25:00');
INSERT INTO `class_student` VALUES (12, 1, 14, '2026-04-09 18:25:00');
INSERT INTO `class_student` VALUES (14, 2, 5, '2026-04-10 00:23:45');
INSERT INTO `class_student` VALUES (15, 2, 6, '2026-04-10 00:23:45');
INSERT INTO `class_student` VALUES (16, 2, 7, '2026-04-10 00:23:45');
INSERT INTO `class_student` VALUES (17, 2, 8, '2026-04-10 00:23:45');
INSERT INTO `class_student` VALUES (18, 2, 9, '2026-04-10 00:23:55');

-- ----------------------------
-- Table structure for edu_class
-- ----------------------------
DROP TABLE IF EXISTS `edu_class`;
CREATE TABLE `edu_class`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '班级ID',
  `class_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '班级名称',
  `class_code` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '班级代码',
  `teacher_id` bigint NOT NULL COMMENT '班主任ID',
  `grade` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '年级',
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '描述',
  `student_count` int NULL DEFAULT 0 COMMENT '学生人数',
  `deleted` tinyint NOT NULL DEFAULT 0,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `class_code`(`class_code` ASC) USING BTREE,
  INDEX `idx_teacher_id`(`teacher_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '班级表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of edu_class
-- ----------------------------
INSERT INTO `edu_class` VALUES (1, '24软件01班', 'CLS-1775722000586', 2, '2024', '24软件01班', 10, 0, '2026-04-09 16:06:41', '2026-04-09 18:25:00');
INSERT INTO `edu_class` VALUES (2, '24软件02班', 'CLS-1775751780326', 2, '2024', '24软件02班', 5, 0, '2026-04-10 00:23:00', '2026-04-10 00:23:00');

-- ----------------------------
-- Table structure for exam
-- ----------------------------
DROP TABLE IF EXISTS `exam`;
CREATE TABLE `exam`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '考试ID',
  `title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '考试名称',
  `paper_id` bigint NOT NULL COMMENT '试卷ID',
  `class_id` bigint NULL DEFAULT NULL COMMENT '班级ID (null=不限班级)',
  `teacher_id` bigint NOT NULL COMMENT '发布教师ID',
  `start_time` datetime NOT NULL COMMENT '开始时间',
  `end_time` datetime NOT NULL COMMENT '结束时间',
  `duration` int NOT NULL COMMENT '考试时长(分钟)',
  `status` tinyint NULL DEFAULT 0 COMMENT '状态: 0-未开始 1-进行中 2-已结束',
  `anti_cheat` tinyint NULL DEFAULT 1 COMMENT '防作弊 0-关闭 1-开启',
  `shuffle_question` tinyint NULL DEFAULT 0 COMMENT '随机题目顺序',
  `shuffle_option` tinyint NULL DEFAULT 0 COMMENT '随机选项顺序',
  `scope_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'class' COMMENT '考试范围: class/import',
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '考试说明',
  `deleted` tinyint NOT NULL DEFAULT 0,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_paper_id`(`paper_id` ASC) USING BTREE,
  INDEX `idx_teacher_id`(`teacher_id` ASC) USING BTREE,
  INDEX `idx_class_id`(`class_id` ASC) USING BTREE,
  INDEX `idx_start_time`(`start_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '考试表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of exam
-- ----------------------------
INSERT INTO `exam` VALUES (2, '2026年操作系统期末考试', 2, 1, 2, '2026-04-10 00:04:08', '2026-04-13 00:00:00', 90, 1, 1, 0, 0, 'class', '', 0, '2026-04-10 00:04:23', '2026-04-10 00:04:23');

-- ----------------------------
-- Table structure for exam_answer_detail
-- ----------------------------
DROP TABLE IF EXISTS `exam_answer_detail`;
CREATE TABLE `exam_answer_detail`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `record_id` bigint NOT NULL COMMENT '答卷记录ID',
  `question_id` bigint NOT NULL COMMENT '题目ID',
  `student_answer` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '学生答案',
  `score` decimal(5, 1) NULL DEFAULT NULL COMMENT '得分',
  `is_correct` tinyint NULL DEFAULT NULL COMMENT '是否正确 0-错误 1-正确 2-部分正确',
  `ai_comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT 'AI批改评语',
  `teacher_comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '教师评语',
  `grading_status` tinyint NULL DEFAULT 0 COMMENT '批改状态: 0-未批改 1-AI批改 2-教师批改',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_record_id`(`record_id` ASC) USING BTREE,
  INDEX `idx_question_id`(`question_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 44 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '答题详情表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of exam_answer_detail
-- ----------------------------
INSERT INTO `exam_answer_detail` VALUES (1, 1, 2, 'B', 0.0, 0, NULL, NULL, 1, '2026-03-28 16:44:23', '2026-03-28 16:44:54');
INSERT INTO `exam_answer_detail` VALUES (2, 1, 3, 'A', 0.0, 0, NULL, NULL, 1, '2026-03-28 16:44:23', '2026-03-28 16:44:54');
INSERT INTO `exam_answer_detail` VALUES (3, 1, 5, 'A', 0.0, 0, NULL, NULL, 1, '2026-03-28 16:44:23', '2026-03-28 16:44:54');
INSERT INTO `exam_answer_detail` VALUES (4, 1, 6, 'A', 0.0, 0, NULL, NULL, 1, '2026-03-28 16:44:23', '2026-03-28 16:44:54');
INSERT INTO `exam_answer_detail` VALUES (5, 1, 7, 'C', 0.0, 0, NULL, NULL, 1, '2026-03-28 16:44:23', '2026-03-28 16:44:54');
INSERT INTO `exam_answer_detail` VALUES (6, 1, 19, 'A', 0.0, 0, NULL, NULL, 1, '2026-03-28 16:44:23', '2026-03-28 16:44:54');
INSERT INTO `exam_answer_detail` VALUES (7, 1, 22, 'B', 0.0, 0, NULL, NULL, 1, '2026-03-28 16:44:23', '2026-03-28 16:44:54');
INSERT INTO `exam_answer_detail` VALUES (8, 1, 29, '错误', 0.0, 0, NULL, NULL, 1, '2026-03-28 16:44:23', '2026-03-28 16:44:54');
INSERT INTO `exam_answer_detail` VALUES (9, 1, 30, '错误', 0.0, 0, NULL, NULL, 1, '2026-03-28 16:44:23', '2026-03-28 16:44:55');
INSERT INTO `exam_answer_detail` VALUES (10, 1, 37, 'aa', 0.0, 0, NULL, NULL, 1, '2026-03-28 16:44:23', '2026-03-28 16:44:55');
INSERT INTO `exam_answer_detail` VALUES (11, 1, 39, 'aaa', 0.0, 0, NULL, NULL, 1, '2026-03-28 16:44:23', '2026-03-28 16:44:55');
INSERT INTO `exam_answer_detail` VALUES (12, 1, 40, 'sss', 0.0, 0, NULL, NULL, 1, '2026-03-28 16:44:23', '2026-03-28 16:44:55');
INSERT INTO `exam_answer_detail` VALUES (13, 1, 45, 'xasx', 0.0, 0, '答案为无意义字符\'xasx\'，未回答任何关于HashMap工作原理的内容，完全不符合题目要求，无法体现对底层结构、put流程、扩容机制、null键处理或线程安全性的任何理解。', NULL, 1, '2026-03-28 16:44:23', '2026-03-29 12:42:34');
INSERT INTO `exam_answer_detail` VALUES (14, 1, 46, 'xsax', 0.0, 0, '答案为空或无效（\'xsax\'无实际内容），未回答Java内存模型（JMM）的定义，也未说明volatile如何保证可见性，完全不符合题目要求，得0分。', NULL, 1, '2026-03-28 16:44:23', '2026-03-29 12:42:36');
INSERT INTO `exam_answer_detail` VALUES (15, 1, 47, 'xsa', 0.0, 0, '学生答案为无意义字符\'xsa\'，未回答题目中关于Java四种引用类型及其应用场景的任何内容，完全不符合答题要求，得0分。', NULL, 1, '2026-03-28 16:44:23', '2026-03-29 12:42:38');
INSERT INTO `exam_answer_detail` VALUES (16, 2, 145, 'B', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (17, 2, 152, 'B', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (18, 2, 156, 'A', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (19, 2, 149, 'C', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (20, 2, 148, 'A', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (21, 2, 150, 'A', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (22, 2, 147, 'A', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (23, 2, 154, 'B', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (24, 2, 151, 'B', 2.0, 1, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (25, 2, 155, 'D', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (26, 2, 163, 'C', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (27, 2, 161, 'D', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (28, 2, 159, 'D', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (29, 2, 165, 'C', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (30, 2, 162, 'C', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (31, 2, 168, '正确', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (32, 2, 171, '正确', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (33, 2, 174, '正确', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (34, 2, 170, '正确', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (35, 2, 167, '正确', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (36, 2, 179, '', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (37, 2, 176, '', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (38, 2, 177, '', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (39, 2, 181, '', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (40, 2, 182, '', 0.0, 0, NULL, NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:05:44');
INSERT INTO `exam_answer_detail` VALUES (41, 2, 184, '', 8.5, 1, '答案基本完整，准确列出了死锁的四个必要条件（互斥、请求并保持、不可剥夺、循环等待），表述清晰；预防方法部分也对应四个条件给出了破坏策略，如一次性申请、资源有序分配等，方向正确。但存在两处不足：（1）将‘死锁避免’和‘死锁检测+恢复’作为预防方法混入，而题目明确要求‘预防方法’（即通过破坏必要条件来防止死锁发生），银行家算法属于避免而非预防，检测与恢复属于事后处理，不应归类为预防，此属概念混淆，扣0.5分；（2）对‘破坏互斥’和‘破坏不可剥夺’的适用场景说明较简略（如未强调‘仅适用于可共享/可抢占资源’），缺乏关键限制条件，影响严谨性，扣1.0分。整体逻辑清楚、术语规范，具备良好理解基础。', NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:06:18');
INSERT INTO `exam_answer_detail` VALUES (42, 2, 185, '', 8.5, 1, '答案内容基本完整，涵盖了进程与线程在定义、资源、调度、切换开销、通信和独立性等方面的核心区别，并简要说明了多线程的优缺点。但存在两处不足：1）未以清晰结构（如表格或分点）呈现对比，影响条理性与可读性；2）多线程缺点中未明确提及‘调试困难’这一关键点（仅隐含在‘非确定性’中），且对‘线程安全问题’未展开典型例子（如竞态条件、死锁）；优点部分缺少‘提升I/O等待期间CPU利用率’等常见要点。整体表述准确，但深度与规范性略逊于参考答案。', NULL, 1, '2026-04-10 00:04:47', '2026-04-10 00:06:23');
INSERT INTO `exam_answer_detail` VALUES (43, 2, 188, '', 10.0, 2, '学生未提供任何答案内容，完全空白，无法判断其对分页和分段存储管理区别的理解，故得0分。', '', 2, '2026-04-10 00:04:47', '2026-04-10 00:14:31');

-- ----------------------------
-- Table structure for exam_paper
-- ----------------------------
DROP TABLE IF EXISTS `exam_paper`;
CREATE TABLE `exam_paper`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '试卷ID',
  `title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '试卷名称',
  `subject` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '学科',
  `total_score` decimal(6, 1) NOT NULL COMMENT '总分',
  `duration` int NOT NULL COMMENT '考试时长(分钟)',
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '描述',
  `compose_type` tinyint NULL DEFAULT 1 COMMENT '组卷方式: 1-手动 2-遗传算法',
  `generate_mode` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'manual' COMMENT '生成模式: manual/ai',
  `quality_score` decimal(5, 2) NULL DEFAULT NULL COMMENT '质量评分(0~100)',
  `quality_report_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '质量报告JSON',
  `knowledge_points` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '组卷目标知识点(JSON数组)',
  `difficulty_avg` decimal(3, 2) NULL DEFAULT NULL COMMENT '平均难度',
  `status` tinyint NULL DEFAULT 0 COMMENT '状态: 0-草稿 1-已发布',
  `teacher_id` bigint NOT NULL COMMENT '创建教师ID',
  `deleted` tinyint NOT NULL DEFAULT 0,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_teacher_id`(`teacher_id` ASC) USING BTREE,
  INDEX `idx_subject`(`subject` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '试卷表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of exam_paper
-- ----------------------------
INSERT INTO `exam_paper` VALUES (1, 'Java期末考试', 'Java', 66.0, 90, NULL, 1, 'manual', 100.00, '{\"paperId\":1,\"totalScore\":66.0,\"avgDifficulty\":2.13,\"difficultyDistribution\":{\"1\":3,\"2\":7,\"3\":5},\"typeDistribution\":{\"1\":5,\"2\":2,\"3\":2,\"4\":3,\"5\":3},\"typeScoreDistribution\":{\"1\":10.0,\"2\":8.0,\"3\":2.0,\"4\":11.0,\"5\":35.0},\"subjectCoverage\":1,\"knowledgeCoverage\":1.0000,\"duplicateRate\":0.0000,\"qualityScore\":100.0}', NULL, 2.13, 1, 2, 0, '2026-03-28 16:42:38', '2026-03-28 16:42:38');
INSERT INTO `exam_paper` VALUES (2, '2026年操作系统期末考试', '操作系统', 90.0, 90, NULL, 2, 'ai', 100.00, '{\"paperId\":2,\"totalScore\":90.0,\"avgDifficulty\":2.29,\"difficultyDistribution\":{\"1\":2,\"2\":16,\"3\":10},\"typeDistribution\":{\"1\":10,\"2\":5,\"3\":5,\"4\":5,\"5\":3},\"typeScoreDistribution\":{\"1\":20.0,\"2\":15.0,\"3\":10.0,\"4\":15.0,\"5\":30.0},\"subjectCoverage\":1,\"knowledgeCoverage\":1.0000,\"duplicateRate\":0.0000,\"qualityScore\":100.0}', NULL, 2.29, 1, 2, 0, '2026-04-09 21:34:32', '2026-04-09 21:34:32');

-- ----------------------------
-- Table structure for exam_record
-- ----------------------------
DROP TABLE IF EXISTS `exam_record`;
CREATE TABLE `exam_record`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '记录ID',
  `exam_id` bigint NOT NULL COMMENT '考试ID',
  `student_id` bigint NOT NULL COMMENT '学生ID',
  `paper_id` bigint NOT NULL COMMENT '试卷ID',
  `start_time` datetime NULL DEFAULT NULL COMMENT '开始答题时间',
  `submit_time` datetime NULL DEFAULT NULL COMMENT '提交时间',
  `status` tinyint NULL DEFAULT 0 COMMENT '状态: 0-未开始 1-答题中 2-已提交 3-已批改',
  `score` decimal(6, 1) NULL DEFAULT NULL COMMENT '总得分',
  `objective_score` decimal(6, 1) NULL DEFAULT NULL COMMENT '客观题得分',
  `subjective_score` decimal(6, 1) NULL DEFAULT NULL COMMENT '主观题得分',
  `cheat_count` int NULL DEFAULT 0 COMMENT '切屏次数',
  `ip_address` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT 'IP地址',
  `deleted` tinyint NOT NULL DEFAULT 0,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_exam_student`(`exam_id` ASC, `student_id` ASC) USING BTREE,
  INDEX `idx_student_id`(`student_id` ASC) USING BTREE,
  INDEX `idx_exam_id`(`exam_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '考试记录表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of exam_record
-- ----------------------------
INSERT INTO `exam_record` VALUES (1, 1, 3, 1, '2026-03-28 16:44:23', '2026-03-28 16:44:55', 3, 0.0, 0.0, 0.0, 0, '0:0:0:0:0:0:0:1', 0, '2026-03-28 16:44:23', '2026-03-28 16:44:23');
INSERT INTO `exam_record` VALUES (2, 2, 3, 2, '2026-04-10 00:04:47', '2026-04-10 00:05:44', 3, 29.0, 2.0, 27.0, 0, '0:0:0:0:0:0:0:1', 0, '2026-04-10 00:04:47', '2026-04-10 00:04:47');

-- ----------------------------
-- Table structure for exam_student
-- ----------------------------
DROP TABLE IF EXISTS `exam_student`;
CREATE TABLE `exam_student`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `exam_id` bigint NOT NULL COMMENT '考试ID',
  `student_id` bigint NOT NULL COMMENT '学生ID',
  `student_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '学生姓名快照',
  `student_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '学号快照',
  `status` tinyint NULL DEFAULT 0 COMMENT '状态: 0-未开始 1-进行中 2-已提交 3-缺考',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_exam_student_id`(`exam_id` ASC, `student_id` ASC) USING BTREE,
  INDEX `idx_exam_id`(`exam_id` ASC) USING BTREE,
  INDEX `idx_student_id`(`student_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '考试-学生关联表（import类型考试）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of exam_student
-- ----------------------------
INSERT INTO `exam_student` VALUES (1, 2, 3, '李同学', 'student01', 0, '2026-04-10 00:04:23');
INSERT INTO `exam_student` VALUES (2, 2, 6, '王晨', 'student02', 0, '2026-04-10 00:04:23');
INSERT INTO `exam_student` VALUES (3, 2, 7, '赵晴', 'student03', 0, '2026-04-10 00:04:23');
INSERT INTO `exam_student` VALUES (4, 2, 8, '陈浩', 'student04', 0, '2026-04-10 00:04:23');
INSERT INTO `exam_student` VALUES (5, 2, 9, '刘敏', 'student05', 0, '2026-04-10 00:04:23');
INSERT INTO `exam_student` VALUES (6, 2, 10, '周凯', 'student06', 0, '2026-04-10 00:04:23');
INSERT INTO `exam_student` VALUES (7, 2, 11, '吴彤', 'student07', 0, '2026-04-10 00:04:23');
INSERT INTO `exam_student` VALUES (8, 2, 12, '郑宇', 'student08', 0, '2026-04-10 00:04:23');
INSERT INTO `exam_student` VALUES (9, 2, 13, '孙悦', 'student09', 0, '2026-04-10 00:04:23');
INSERT INTO `exam_student` VALUES (10, 2, 14, '马俊', 'student10', 0, '2026-04-10 00:04:23');

-- ----------------------------
-- Table structure for knowledge_point
-- ----------------------------
DROP TABLE IF EXISTS `knowledge_point`;
CREATE TABLE `knowledge_point`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '知识点ID',
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '知识点名称',
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '描述',
  `status` tinyint NULL DEFAULT 1 COMMENT '状态: 1-启用 0-停用',
  `creator_id` bigint NULL DEFAULT NULL COMMENT '创建人ID',
  `subject` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '学科',
  `parent_id` bigint NULL DEFAULT 0 COMMENT '父级ID，0为顶级',
  `level` int NULL DEFAULT 1 COMMENT '层级',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序',
  `teacher_id` bigint NULL DEFAULT NULL COMMENT '创建教师ID',
  `deleted` tinyint NOT NULL DEFAULT 0,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_subject`(`subject` ASC) USING BTREE,
  INDEX `idx_parent_id`(`parent_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 37 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '知识点表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of knowledge_point
-- ----------------------------
INSERT INTO `knowledge_point` VALUES (1, '平面向量', '向量', 1, 2, '数学', 0, 1, 0, NULL, 0, '2026-04-09 15:40:01', '2026-04-09 15:40:01');
INSERT INTO `knowledge_point` VALUES (2, '二次函数', '', 0, 2, '数学', 0, 1, 0, NULL, 0, '2026-04-09 15:40:17', '2026-04-09 15:40:17');
INSERT INTO `knowledge_point` VALUES (3, '集合', '', 1, 2, '数学', 0, 1, 0, NULL, 0, '2026-04-09 15:40:32', '2026-04-09 15:40:32');
INSERT INTO `knowledge_point` VALUES (4, '导数', '', 1, 2, '数学', 0, 1, 0, NULL, 0, '2026-04-09 15:40:48', '2026-04-09 15:40:48');
INSERT INTO `knowledge_point` VALUES (5, '角速度', '', 1, 2, '物理', 0, 1, 0, NULL, 0, '2026-04-09 15:41:14', '2026-04-09 15:41:14');
INSERT INTO `knowledge_point` VALUES (6, '牛顿第二定律', '', 1, 2, '物理', 0, 1, 0, NULL, 0, '2026-04-09 15:41:29', '2026-04-09 15:41:29');
INSERT INTO `knowledge_point` VALUES (7, 'Java基础语法', 'Java关键字、基本类型、类与对象基础', 1, 2, 'Java程序设计', 0, 1, 1, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (8, '面向对象编程', '封装、继承、多态、接口与抽象类', 1, 2, 'Java程序设计', 0, 1, 2, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (9, 'Java集合框架', 'List、Map、Set及常见实现', 1, 2, 'Java程序设计', 0, 1, 3, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (10, 'Java异常机制', '异常捕获、抛出与finally执行机制', 1, 2, 'Java程序设计', 0, 1, 4, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (11, 'Java并发编程', '线程、volatile、并发基础', 1, 2, 'Java程序设计', 0, 1, 5, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (12, 'JVM与内存模型', 'JVM运行时内存、JMM、引用类型', 1, 2, 'Java程序设计', 0, 1, 6, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (13, '线性表与链表', '顺序表、链表及基本操作', 1, 2, '数据结构', 0, 1, 1, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (14, '栈和队列', '栈、队列及其典型应用', 1, 2, '数据结构', 0, 1, 2, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (15, '树与二叉树', '二叉树、BST、AVL、堆等树结构', 1, 2, '数据结构', 0, 1, 3, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (16, '排序算法', '冒泡、快排、归并、堆排等算法', 1, 2, '数据结构', 0, 1, 4, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (17, '图与搜索', '图存储、BFS、DFS、最短路径', 1, 2, '数据结构', 0, 1, 5, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (18, '哈希表与查找', '哈希冲突、散列表、查找算法', 1, 2, '数据结构', 0, 1, 6, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (19, '网络分层模型', 'OSI、TCP/IP分层及设备工作层次', 1, 2, '计算机网络', 0, 1, 1, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (20, 'TCP连接管理', '三次握手、四次挥手、连接状态', 1, 2, '计算机网络', 0, 1, 2, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (21, 'TCP可靠传输与拥塞控制', '序号确认、流量控制、拥塞控制', 1, 2, '计算机网络', 0, 1, 3, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (22, 'HTTP与HTTPS', 'HTTP协议、状态码、TLS与安全传输', 1, 2, '计算机网络', 0, 1, 4, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (23, 'IP编址与路由', 'IP地址、子网划分、NAT与路由转发', 1, 2, '计算机网络', 0, 1, 5, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (24, '应用层协议与DNS', 'DNS、邮件协议及常见应用层协议', 1, 2, '计算机网络', 0, 1, 6, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (25, '进程与线程', '进程线程概念、PCB、上下文切换', 1, 2, '操作系统', 0, 1, 1, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (26, '进程调度', 'FCFS、时间片轮转、多级反馈队列', 1, 2, '操作系统', 0, 1, 2, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (27, '内存管理', '分页、分段、虚拟内存与页面置换', 1, 2, '操作系统', 0, 1, 3, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (28, '文件系统与I/O管理', '文件系统、设备管理与I/O', 1, 2, '操作系统', 0, 1, 4, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (29, '同步与互斥', 'PV操作、信号量、临界区问题', 1, 2, '操作系统', 0, 1, 5, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (30, '死锁处理', '死锁条件、预防、避免与恢复', 1, 2, '操作系统', 0, 1, 6, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (31, '数据库范式与关系模型', '关系模型、主键、范式设计', 1, 2, '数据库原理', 0, 1, 1, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (32, 'SQL查询基础', 'SELECT、WHERE、JOIN、GROUP BY', 1, 2, '数据库原理', 0, 1, 2, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (33, '索引与事务', '索引结构、事务ACID与隔离级别', 1, 2, '数据库原理', 0, 1, 3, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (34, 'Python基础语法', '变量、语句、函数定义等基础语法', 1, 2, 'Python程序设计', 0, 1, 1, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (35, 'Python函数与常用容器', 'list、tuple、dict、生成器等', 1, 2, 'Python程序设计', 0, 1, 2, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');
INSERT INTO `knowledge_point` VALUES (36, 'Python面向对象与模块化', '类、模块、包、多继承与初始化方法', 1, 2, 'Python程序设计', 0, 1, 3, 2, 0, '2026-04-09 18:00:00', '2026-04-09 18:00:00');

-- ----------------------------
-- Table structure for mistake_book
-- ----------------------------
DROP TABLE IF EXISTS `mistake_book`;
CREATE TABLE `mistake_book`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `student_id` bigint NOT NULL COMMENT '学生ID',
  `question_id` bigint NOT NULL COMMENT '题目ID',
  `exam_id` bigint NULL DEFAULT NULL COMMENT '来源考试ID',
  `error_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '错误类型: concept_confusion/calc_error/misread/blind_spot',
  `mastery_status` tinyint NULL DEFAULT 0 COMMENT '掌握状态: 0-未掌握 1-模糊 2-已掌握',
  `redo_count` int NULL DEFAULT 0 COMMENT '重做次数',
  `last_redo_time` datetime NULL DEFAULT NULL COMMENT '最近重做时间',
  `deleted` tinyint NOT NULL DEFAULT 0,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_student_question`(`student_id` ASC, `question_id` ASC) USING BTREE,
  INDEX `idx_student_id`(`student_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 41 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '错题本' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of mistake_book
-- ----------------------------
INSERT INTO `mistake_book` VALUES (1, 3, 2, 1, NULL, 0, 0, NULL, 0, '2026-03-29 12:42:38', '2026-03-29 12:42:38');
INSERT INTO `mistake_book` VALUES (2, 3, 3, 1, NULL, 2, 0, NULL, 0, '2026-03-29 12:42:38', '2026-03-29 12:42:38');
INSERT INTO `mistake_book` VALUES (3, 3, 5, 1, NULL, 0, 0, NULL, 0, '2026-03-29 12:42:38', '2026-03-29 12:42:38');
INSERT INTO `mistake_book` VALUES (4, 3, 6, 1, NULL, 0, 0, NULL, 0, '2026-03-29 12:42:38', '2026-03-29 12:42:38');
INSERT INTO `mistake_book` VALUES (5, 3, 7, 1, NULL, 0, 0, NULL, 0, '2026-03-29 12:42:38', '2026-03-29 12:42:38');
INSERT INTO `mistake_book` VALUES (6, 3, 19, 1, NULL, 1, 0, NULL, 0, '2026-03-29 12:42:38', '2026-03-29 12:42:38');
INSERT INTO `mistake_book` VALUES (7, 3, 22, 1, NULL, 1, 0, NULL, 0, '2026-03-29 12:42:38', '2026-03-29 12:42:38');
INSERT INTO `mistake_book` VALUES (8, 3, 29, 1, NULL, 1, 0, NULL, 0, '2026-03-29 12:42:38', '2026-03-29 12:42:38');
INSERT INTO `mistake_book` VALUES (9, 3, 30, 1, NULL, 2, 0, NULL, 0, '2026-03-29 12:42:38', '2026-03-29 12:42:38');
INSERT INTO `mistake_book` VALUES (10, 3, 37, 1, NULL, 0, 0, NULL, 0, '2026-03-29 12:42:38', '2026-03-29 12:42:38');
INSERT INTO `mistake_book` VALUES (11, 3, 39, 1, NULL, 1, 0, NULL, 0, '2026-03-29 12:42:38', '2026-03-29 12:42:38');
INSERT INTO `mistake_book` VALUES (12, 3, 40, 1, NULL, 1, 0, NULL, 0, '2026-03-29 12:42:38', '2026-03-29 12:42:38');
INSERT INTO `mistake_book` VALUES (13, 3, 45, 1, NULL, 0, 0, NULL, 0, '2026-03-29 12:42:38', '2026-03-29 12:42:38');
INSERT INTO `mistake_book` VALUES (14, 3, 46, 1, NULL, 0, 0, NULL, 0, '2026-03-29 12:42:38', '2026-03-29 12:42:38');
INSERT INTO `mistake_book` VALUES (15, 3, 47, 1, NULL, 0, 0, NULL, 0, '2026-03-29 12:42:38', '2026-03-29 12:42:38');
INSERT INTO `mistake_book` VALUES (16, 3, 145, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (17, 3, 152, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (18, 3, 156, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (19, 3, 149, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (20, 3, 148, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (21, 3, 150, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (22, 3, 147, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (23, 3, 154, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (24, 3, 155, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (25, 3, 163, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (26, 3, 161, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (27, 3, 159, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (28, 3, 165, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (29, 3, 162, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (30, 3, 168, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (31, 3, 171, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (32, 3, 174, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (33, 3, 170, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (34, 3, 167, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (35, 3, 179, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (36, 3, 176, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (37, 3, 177, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (38, 3, 181, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (39, 3, 182, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:05:44', '2026-04-10 00:05:44');
INSERT INTO `mistake_book` VALUES (40, 3, 188, 2, NULL, 0, 0, NULL, 0, '2026-04-10 00:06:25', '2026-04-10 00:06:25');

-- ----------------------------
-- Table structure for paper_question
-- ----------------------------
DROP TABLE IF EXISTS `paper_question`;
CREATE TABLE `paper_question`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `paper_id` bigint NOT NULL COMMENT '试卷ID',
  `question_id` bigint NOT NULL COMMENT '题目ID',
  `score` decimal(5, 1) NOT NULL COMMENT '该题分值',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序',
  `section` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '大题分组',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_paper_question`(`paper_id` ASC, `question_id` ASC) USING BTREE,
  INDEX `idx_paper_id`(`paper_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 60 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '试卷题目关联表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of paper_question
-- ----------------------------
INSERT INTO `paper_question` VALUES (17, 1, 2, 2.0, 1, NULL);
INSERT INTO `paper_question` VALUES (18, 1, 4, 2.0, 2, NULL);
INSERT INTO `paper_question` VALUES (19, 1, 5, 2.0, 3, NULL);
INSERT INTO `paper_question` VALUES (20, 1, 6, 2.0, 4, NULL);
INSERT INTO `paper_question` VALUES (21, 1, 7, 2.0, 5, NULL);
INSERT INTO `paper_question` VALUES (22, 1, 19, 4.0, 6, NULL);
INSERT INTO `paper_question` VALUES (23, 1, 22, 4.0, 7, NULL);
INSERT INTO `paper_question` VALUES (24, 1, 29, 1.0, 8, NULL);
INSERT INTO `paper_question` VALUES (25, 1, 30, 1.0, 9, NULL);
INSERT INTO `paper_question` VALUES (26, 1, 37, 3.0, 10, NULL);
INSERT INTO `paper_question` VALUES (27, 1, 39, 4.0, 11, NULL);
INSERT INTO `paper_question` VALUES (28, 1, 40, 4.0, 12, NULL);
INSERT INTO `paper_question` VALUES (29, 1, 45, 10.0, 13, NULL);
INSERT INTO `paper_question` VALUES (30, 1, 46, 10.0, 14, NULL);
INSERT INTO `paper_question` VALUES (31, 1, 47, 15.0, 15, NULL);
INSERT INTO `paper_question` VALUES (32, 2, 145, 2.0, 1, NULL);
INSERT INTO `paper_question` VALUES (33, 2, 152, 2.0, 2, NULL);
INSERT INTO `paper_question` VALUES (34, 2, 156, 2.0, 3, NULL);
INSERT INTO `paper_question` VALUES (35, 2, 149, 2.0, 4, NULL);
INSERT INTO `paper_question` VALUES (36, 2, 148, 2.0, 5, NULL);
INSERT INTO `paper_question` VALUES (37, 2, 150, 2.0, 6, NULL);
INSERT INTO `paper_question` VALUES (38, 2, 147, 2.0, 7, NULL);
INSERT INTO `paper_question` VALUES (39, 2, 154, 2.0, 8, NULL);
INSERT INTO `paper_question` VALUES (40, 2, 151, 2.0, 9, NULL);
INSERT INTO `paper_question` VALUES (41, 2, 155, 2.0, 10, NULL);
INSERT INTO `paper_question` VALUES (42, 2, 163, 3.0, 11, NULL);
INSERT INTO `paper_question` VALUES (43, 2, 161, 3.0, 12, NULL);
INSERT INTO `paper_question` VALUES (44, 2, 159, 3.0, 13, NULL);
INSERT INTO `paper_question` VALUES (45, 2, 165, 3.0, 14, NULL);
INSERT INTO `paper_question` VALUES (46, 2, 162, 3.0, 15, NULL);
INSERT INTO `paper_question` VALUES (47, 2, 168, 2.0, 16, NULL);
INSERT INTO `paper_question` VALUES (48, 2, 171, 2.0, 17, NULL);
INSERT INTO `paper_question` VALUES (49, 2, 174, 2.0, 18, NULL);
INSERT INTO `paper_question` VALUES (50, 2, 170, 2.0, 19, NULL);
INSERT INTO `paper_question` VALUES (51, 2, 167, 2.0, 20, NULL);
INSERT INTO `paper_question` VALUES (52, 2, 179, 3.0, 21, NULL);
INSERT INTO `paper_question` VALUES (53, 2, 176, 3.0, 22, NULL);
INSERT INTO `paper_question` VALUES (54, 2, 177, 3.0, 23, NULL);
INSERT INTO `paper_question` VALUES (55, 2, 181, 3.0, 24, NULL);
INSERT INTO `paper_question` VALUES (56, 2, 182, 3.0, 25, NULL);
INSERT INTO `paper_question` VALUES (57, 2, 184, 10.0, 26, NULL);
INSERT INTO `paper_question` VALUES (58, 2, 185, 10.0, 27, NULL);
INSERT INTO `paper_question` VALUES (59, 2, 188, 10.0, 28, NULL);

-- ----------------------------
-- Table structure for question
-- ----------------------------
DROP TABLE IF EXISTS `question`;
CREATE TABLE `question`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '题目ID',
  `title` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '题目内容',
  `type` tinyint NOT NULL COMMENT '题型: 1-单选 2-多选 3-判断 4-填空 5-简答',
  `subject` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '学科',
  `difficulty` tinyint NOT NULL DEFAULT 2 COMMENT '难度: 1-容易 2-中等 3-困难',
  `score` decimal(5, 1) NOT NULL DEFAULT 5.0 COMMENT '默认分值',
  `options` json NULL COMMENT '选项列表 (JSON数组)',
  `answer` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '正确答案',
  `explanation` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '解析',
  `source` tinyint NULL DEFAULT 1 COMMENT '来源: 1-手动 2-AI生成',
  `ai_confidence` decimal(3, 2) NULL DEFAULT NULL COMMENT 'AI生成置信度',
  `teacher_id` bigint NOT NULL COMMENT '创建教师ID',
  `use_count` int NULL DEFAULT 0 COMMENT '使用次数',
  `correct_rate` decimal(5, 2) NULL DEFAULT NULL COMMENT '正确率',
  `review_status` tinyint NULL DEFAULT 1 COMMENT '审核状态: 0-待审核 1-通过 2-驳回',
  `reviewer_id` bigint NULL DEFAULT NULL COMMENT '审核人ID',
  `review_time` datetime NULL DEFAULT NULL COMMENT '审核时间',
  `reject_reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '驳回原因',
  `deleted` tinyint NOT NULL DEFAULT 0,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_type`(`type` ASC) USING BTREE,
  INDEX `idx_subject`(`subject` ASC) USING BTREE,
  INDEX `idx_difficulty`(`difficulty` ASC) USING BTREE,
  INDEX `idx_teacher_id`(`teacher_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 207 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '题目表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question
-- ----------------------------
INSERT INTO `question` VALUES (1, '以下哪个关键字用于定义接口？', 1, 'Java程序设计', 1, 2.0, '[{\"key\": \"A\", \"value\": \"class\"}, {\"key\": \"B\", \"value\": \"interface\"}, {\"key\": \"C\", \"value\": \"abstract\"}, {\"key\": \"D\", \"value\": \"extends\"}]', 'B', 'interface关键字用于定义接口，class定义类，abstract定义抽象类，extends用于继承。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:54', '2026-03-27 10:58:54');
INSERT INTO `question` VALUES (2, 'Java中int类型占用的字节数是？', 1, 'Java程序设计', 1, 2.0, '[{\"key\": \"A\", \"value\": \"1字节\"}, {\"key\": \"B\", \"value\": \"2字节\"}, {\"key\": \"C\", \"value\": \"4字节\"}, {\"key\": \"D\", \"value\": \"8字节\"}]', 'C', 'Java int是32位，占4字节，取值范围-2^31 ~ 2^31-1。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (3, '以下哪个不是Java的基本数据类型？', 1, 'Java程序设计', 1, 2.0, '[{\"key\": \"A\", \"value\": \"int\"}, {\"key\": \"B\", \"value\": \"double\"}, {\"key\": \"C\", \"value\": \"String\"}, {\"key\": \"D\", \"value\": \"boolean\"}]', 'C', 'String是引用类型（类），不是基本类型。8种基本类型：byte/short/int/long/float/double/char/boolean。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (4, '实现接口使用的关键字是？', 1, 'Java程序设计', 1, 2.0, '[{\"key\": \"A\", \"value\": \"extends\"}, {\"key\": \"B\", \"value\": \"implements\"}, {\"key\": \"C\", \"value\": \"interface\"}, {\"key\": \"D\", \"value\": \"abstract\"}]', 'B', 'implements用于类实现接口，extends用于类继承类或接口继承接口。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (5, '以下哪个方法属于Object类？', 1, 'Java程序设计', 1, 2.0, '[{\"key\": \"A\", \"value\": \"main()\"}, {\"key\": \"B\", \"value\": \"print()\"}, {\"key\": \"C\", \"value\": \"toString()\"}, {\"key\": \"D\", \"value\": \"scan()\"}]', 'C', 'Object类提供toString()、equals()、hashCode()、getClass()等公共方法。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (6, '关于final关键字，以下描述错误的是？', 1, 'Java程序设计', 2, 2.0, '[{\"key\": \"A\", \"value\": \"final类不可被继承\"}, {\"key\": \"B\", \"value\": \"final方法不可被重写\"}, {\"key\": \"C\", \"value\": \"final变量初始化后不可修改\"}, {\"key\": \"D\", \"value\": \"final修饰的对象内部状态也不可修改\"}]', 'D', 'final修饰的引用变量不能重新指向新对象，但对象本身的字段仍可修改（除非字段也是final）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (7, '==运算符比较两个对象时，比较的是？', 1, 'Java程序设计', 2, 2.0, '[{\"key\": \"A\", \"value\": \"对象内容\"}, {\"key\": \"B\", \"value\": \"对象引用地址\"}, {\"key\": \"C\", \"value\": \"对象哈希值\"}, {\"key\": \"D\", \"value\": \"对象类型\"}]', 'B', '对于引用类型，==比较内存地址（引用）；比较内容应使用equals()。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (8, 'HashMap（JDK 8+）的底层数据结构是？', 1, 'Java程序设计', 2, 2.0, '[{\"key\": \"A\", \"value\": \"数组+链表\"}, {\"key\": \"B\", \"value\": \"红黑树\"}, {\"key\": \"C\", \"value\": \"数组+链表+红黑树\"}, {\"key\": \"D\", \"value\": \"哈希表\"}]', 'C', 'JDK8中HashMap = 数组+链表+红黑树；链表长度>8且数组长度>=64时链表转红黑树。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (9, '以下哪个集合是线程安全的？', 1, 'Java程序设计', 2, 2.0, '[{\"key\": \"A\", \"value\": \"ArrayList\"}, {\"key\": \"B\", \"value\": \"HashMap\"}, {\"key\": \"C\", \"value\": \"HashSet\"}, {\"key\": \"D\", \"value\": \"ConcurrentHashMap\"}]', 'D', 'ConcurrentHashMap是线程安全的Map实现（JDK8用CAS+synchronized分段锁）；其余三个非线程安全。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (10, 'try-catch-finally中，finally块何时不执行？', 1, 'Java程序设计', 2, 3.0, '[{\"key\": \"A\", \"value\": \"方法中有return语句\"}, {\"key\": \"B\", \"value\": \"抛出异常时\"}, {\"key\": \"C\", \"value\": \"调用System.exit(0)时\"}, {\"key\": \"D\", \"value\": \"catch块抛出新异常时\"}]', 'C', 'System.exit()终止JVM进程，finally不会执行。其他情况下（包括有return、抛出异常等）finally一定执行。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (11, '以下关于Java多态描述正确的是？', 1, 'Java程序设计', 2, 2.0, '[{\"key\": \"A\", \"value\": \"多态只有编译时多态\"}, {\"key\": \"B\", \"value\": \"运行时多态通过方法重写+父类引用实现\"}, {\"key\": \"C\", \"value\": \"方法重载是运行时多态\"}, {\"key\": \"D\", \"value\": \"Java不支持多态\"}]', 'B', '运行时多态：继承+方法重写+父类引用指向子类对象；编译时多态：方法重载（相同方法名，不同参数）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (12, 'Java GC主要回收哪块内存区域的对象？', 1, 'Java程序设计', 2, 2.0, '[{\"key\": \"A\", \"value\": \"栈内存\"}, {\"key\": \"B\", \"value\": \"堆内存\"}, {\"key\": \"C\", \"value\": \"方法区\"}, {\"key\": \"D\", \"value\": \"程序计数器\"}]', 'B', 'GC回收堆内存中不再被引用的对象；栈帧随方法执行结束自动弹出；方法区由GC管理元数据。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (13, '以下代码输出结果是？\nString a=new String(\"hi\");\nString b=new String(\"hi\");\nSystem.out.println(a==b);', 1, 'Java程序设计', 3, 3.0, '[{\"key\": \"A\", \"value\": \"true\"}, {\"key\": \"B\", \"value\": \"false\"}, {\"key\": \"C\", \"value\": \"编译错误\"}, {\"key\": \"D\", \"value\": \"hi\"}]', 'B', 'new String()在堆中创建新对象，==比较引用地址，两个不同对象地址不同，输出false。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (14, 'static修饰成员变量意味着该变量？', 1, 'Java程序设计', 3, 2.0, '[{\"key\": \"A\", \"value\": \"不可修改\"}, {\"key\": \"B\", \"value\": \"属于类而非实例\"}, {\"key\": \"C\", \"value\": \"只能在本类使用\"}, {\"key\": \"D\", \"value\": \"自动初始化为null\"}]', 'B', 'static变量属于类，被所有实例共享，类加载时初始化，通过类名直接访问。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (15, 'volatile关键字不能保证？', 1, 'Java程序设计', 3, 3.0, '[{\"key\": \"A\", \"value\": \"变量可见性\"}, {\"key\": \"B\", \"value\": \"禁止指令重排\"}, {\"key\": \"C\", \"value\": \"操作原子性\"}, {\"key\": \"D\", \"value\": \"多线程间及时通知\"}]', 'C', 'volatile保证可见性（修改立即刷新主内存）和有序性（禁止指令重排），但不保证原子性，如i++仍非原子。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (16, '以下哪种设计模式确保一个类只有一个实例？', 1, 'Java程序设计', 3, 4.0, '[{\"key\": \"A\", \"value\": \"工厂模式\"}, {\"key\": \"B\", \"value\": \"观察者模式\"}, {\"key\": \"C\", \"value\": \"单例模式\"}, {\"key\": \"D\", \"value\": \"装饰器模式\"}]', 'C', '单例模式（Singleton）保证全局唯一实例，常见实现：饿汉式、懒汉式（DCL双检锁）、枚举单例。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (17, '以下哪些是Java的访问修饰符？（多选）', 2, 'Java程序设计', 2, 4.0, '[{\"key\": \"A\", \"value\": \"public\"}, {\"key\": \"B\", \"value\": \"protected\"}, {\"key\": \"C\", \"value\": \"final\"}, {\"key\": \"D\", \"value\": \"private\"}]', 'ABD', '访问修饰符4种：public、protected、default（无修饰）、private；final是修饰符但不是访问修饰符。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (18, '以下哪些属于引用数据类型？（多选）', 2, 'Java程序设计', 2, 4.0, '[{\"key\": \"A\", \"value\": \"String\"}, {\"key\": \"B\", \"value\": \"int[]\"}, {\"key\": \"C\", \"value\": \"double\"}, {\"key\": \"D\", \"value\": \"ArrayList\"}]', 'ABD', 'String、数组（int[]）、ArrayList都是引用类型；double是基本数据类型。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (19, '关于Java接口，正确的是？（多选）', 2, 'Java程序设计', 2, 4.0, '[{\"key\": \"A\", \"value\": \"可以有默认方法（default）\"}, {\"key\": \"B\", \"value\": \"可以继承多个接口\"}, {\"key\": \"C\", \"value\": \"不能被实例化\"}, {\"key\": \"D\", \"value\": \"方法默认是public abstract\"}]', 'ABCD', 'Java8+接口可有default/static方法；接口支持多继承；接口不能实例化；方法默认public abstract。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (20, '以下哪些是JVM内存区域？（多选）', 2, 'Java程序设计', 3, 4.0, '[{\"key\": \"A\", \"value\": \"堆（Heap）\"}, {\"key\": \"B\", \"value\": \"虚拟机栈（Stack）\"}, {\"key\": \"C\", \"value\": \"方法区（MetaSpace）\"}, {\"key\": \"D\", \"value\": \"程序计数器\"}]', 'ABCD', 'JVM运行时数据区：程序计数器、虚拟机栈、本地方法栈、堆、方法区（JDK8后为元空间）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (21, '以下哪些类实现了List接口？（多选）', 2, 'Java程序设计', 2, 4.0, '[{\"key\": \"A\", \"value\": \"ArrayList\"}, {\"key\": \"B\", \"value\": \"LinkedList\"}, {\"key\": \"C\", \"value\": \"HashMap\"}, {\"key\": \"D\", \"value\": \"Vector\"}]', 'ABD', 'ArrayList、LinkedList、Vector均实现List接口；HashMap实现Map接口。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (22, 'Java创建线程的方式有？（多选）', 2, 'Java程序设计', 3, 4.0, '[{\"key\": \"A\", \"value\": \"继承Thread类\"}, {\"key\": \"B\", \"value\": \"实现Runnable接口\"}, {\"key\": \"C\", \"value\": \"实现Callable接口\"}, {\"key\": \"D\", \"value\": \"继承Runnable类\"}]', 'ABC', '三种方式：继承Thread、实现Runnable（无返回值）、实现Callable（有返回值，配合FutureTask）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (23, '关于HashMap描述正确的是？（多选）', 2, 'Java程序设计', 3, 5.0, '[{\"key\": \"A\", \"value\": \"键不允许重复\"}, {\"key\": \"B\", \"value\": \"允许一个null键\"}, {\"key\": \"C\", \"value\": \"非线程安全\"}, {\"key\": \"D\", \"value\": \"JDK8底层数组+链表+红黑树\"}]', 'ABCD', 'HashMap：键唯一、允许null键（存index=0）、非线程安全（用ConcurrentHashMap）、JDK8底层结构。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (24, '以下哪些是Java异常处理关键字？（多选）', 2, 'Java程序设计', 2, 4.0, '[{\"key\": \"A\", \"value\": \"try\"}, {\"key\": \"B\", \"value\": \"catch\"}, {\"key\": \"C\", \"value\": \"throw\"}, {\"key\": \"D\", \"value\": \"throws\"}]', 'ABCD', 'Java异常关键字：try（监控块）、catch（捕获）、finally（必执行）、throw（抛出异常）、throws（声明异常）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (25, 'Java是纯面向对象的编程语言。', 3, 'Java程序设计', 1, 1.0, NULL, 'false', 'Java有8种基本数据类型（int/double等）不是对象，因此不是纯面向对象语言；Smalltalk才是纯OO语言。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (26, '子类可以直接访问父类的private成员变量。', 3, 'Java程序设计', 1, 1.0, NULL, 'false', 'private成员只能在本类中访问；子类继承父类但不能直接访问private成员，需通过getter/setter。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (27, 'abstract抽象类可以被实例化。', 3, 'Java程序设计', 1, 1.0, NULL, 'false', '抽象类不能直接实例化，只能被继承；子类必须实现所有抽象方法，否则子类也是抽象类。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (28, 'Java中的String对象是不可变的（immutable）。', 3, 'Java程序设计', 2, 1.0, NULL, 'true', 'String对象内容创建后不可修改；每次修改String都会生成新的String对象；频繁修改应使用StringBuilder。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (29, '接口中定义的变量默认是public static final的。', 3, 'Java程序设计', 2, 1.0, NULL, 'true', '接口变量默认：public static final（常量）；方法默认：public abstract（JDK8前）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (30, 'ArrayList的查询效率低于LinkedList。', 3, 'Java程序设计', 2, 1.0, NULL, 'false', 'ArrayList基于数组，随机访问O(1)效率高；LinkedList查询需遍历O(n)。LinkedList在头尾插删有优势。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (31, 'finally块中的代码一定会被执行。', 3, 'Java程序设计', 2, 1.0, NULL, 'false', '当JVM退出（System.exit()）或发生致命错误时finally不执行；正常情况下（包括异常抛出、return）finally一定执行。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (32, '==运算符比较两个String对象时比较的是字符串内容。', 3, 'Java程序设计', 3, 1.0, NULL, 'false', '==对引用类型比较内存地址；String内容比较应使用equals()。字符串字面量可能因常量池优化使==成立，但这是特殊情况。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (33, 'Java中一个类可以同时继承多个类。', 3, 'Java程序设计', 1, 1.0, NULL, 'false', 'Java只支持单继承（一个类只能extends一个父类），但可以implements多个接口，通过接口模拟多继承。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (34, 'static方法中可以直接调用非static的实例方法。', 3, 'Java程序设计', 2, 1.0, NULL, 'false', '静态方法属于类，不依赖实例，不能直接调用实例方法；需先创建对象，通过对象引用调用实例方法。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (35, 'Java中实现接口使用关键字______。', 4, 'Java程序设计', 1, 3.0, NULL, 'implements', 'implements关键字，如：class Dog implements Animal；一个类可同时实现多个接口，用逗号分隔。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (36, 'Java所有类的祖先类（根类）是______。', 4, 'Java程序设计', 1, 3.0, NULL, 'Object', 'java.lang.Object是所有类的超类，提供equals()、hashCode()、toString()、clone()等方法。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (37, '比较两个字符串内容是否相等，应调用______方法。', 4, 'Java程序设计', 2, 3.0, NULL, 'equals()', 'String的equals()比较内容，equalsIgnoreCase()忽略大小写比较；==比较引用地址。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (38, 'ArrayList默认初始容量是______，扩容时新容量约为原容量的______倍。', 4, 'Java程序设计', 2, 3.0, NULL, '10；1.5', 'ArrayList默认初始容量10；扩容：newCapacity = oldCapacity + (oldCapacity>>1)，即约1.5倍。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (39, 'HashMap中，链表长度超过______且数组长度≥______时，链表转为红黑树。', 4, 'Java程序设计', 3, 4.0, NULL, '8；64', 'JDK8优化：链表长度>8且数组长度>=64才树化；若数组<64则先扩容，不直接树化。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (40, 'Java线程的五种状态是：新建、______、______、______、终止。', 4, 'Java程序设计', 3, 4.0, NULL, '就绪；运行；阻塞', '线程生命周期：NEW→RUNNABLE（就绪+运行）→BLOCKED/WAITING/TIMED_WAITING→TERMINATED。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (41, 'Java中，用于强制子类实现某方法，应在父类中将该方法声明为______方法。', 4, 'Java程序设计', 2, 3.0, NULL, 'abstract', 'abstract关键字声明抽象方法；含抽象方法的类必须声明为抽象类；子类必须实现所有抽象方法。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (42, 'volatile关键字能保证变量的______性，但不能保证______性。', 4, 'Java程序设计', 3, 4.0, NULL, '可见；原子', 'volatile保证可见性（每次读写都操作主内存）和有序性（禁止指令重排），但不能保证原子性，如i++非原子。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (43, '简述Java中重载（Overload）和重写（Override）的区别。', 5, 'Java程序设计', 2, 10.0, NULL, '重载（Overload）：\n- 发生在同一类中\n- 方法名相同，参数列表不同（个数/类型/顺序）\n- 返回值类型可以不同\n- 编译时多态（静态绑定）\n\n重写（Override）：\n- 发生在父子类之间\n- 方法名、参数列表、返回值类型完全相同\n- 子类权限不能低于父类，不能抛出更宽泛的受检异常\n- 运行时多态（动态绑定）\n\n核心区别：重载是参数不同，重写是方法完全相同但子类提供新实现。', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (44, '简述ArrayList和LinkedList的区别及适用场景。', 5, 'Java程序设计', 2, 10.0, NULL, 'ArrayList：\n- 底层：动态数组\n- 随机访问：O(1)\n- 头部/中间插删：O(n)（需移动元素）\n- 尾部插删：O(1)（均摊）\n\nLinkedList：\n- 底层：双向链表\n- 随机访问：O(n)（需遍历）\n- 已知节点的插删：O(1)\n- 额外内存：每个节点存前后指针\n\n适用场景：\n- 频繁查询 → ArrayList\n- 频繁头尾插删 → LinkedList', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (45, '简述HashMap的工作原理（JDK8）。', 5, 'Java程序设计', 3, 10.0, NULL, '1. 底层结构：数组 + 链表 + 红黑树\n2. put流程：\n   - 计算key的hashCode，经扰动函数得hash\n   - index = hash & (n-1) 确定数组槽位\n   - 槽位为空：直接存入\n   - 槽位非空：链表尾插，长度>8且数组>=64时转红黑树\n3. 扩容：默认负载因子0.75，size > capacity*0.75时扩容2倍，重新哈希\n4. null键：允许，存在index=0位置\n5. 线程不安全：并发修改需使用ConcurrentHashMap', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (46, '什么是Java内存模型（JMM）？volatile如何保证可见性？', 5, 'Java程序设计', 2, 10.0, NULL, 'Java内存模型（JMM）：\n- 规定多线程中变量的访问规则\n- 每个线程有私有工作内存（CPU缓存），主内存共享\n- 线程对变量的操作在工作内存中进行，再同步到主内存\n\nvolatile保证可见性：\n1. 写操作：写入volatile变量时，立即刷新到主内存\n2. 读操作：读取前先使工作内存中的副本失效，强制从主内存读\n3. 底层：通过内存屏障（Memory Barrier/Fence）实现\n\n注意：volatile只保证可见性，不保证原子性（i++非原子），适合单写多读场景。', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (47, '简述Java中的四种引用类型及其应用场景。', 5, 'Java程序设计', 3, 15.0, NULL, '1. 强引用（StrongReference）：\n   - 最常见，如 Object obj = new Object()\n   - 只要引用存在，GC永远不回收\n\n2. 软引用（SoftReference）：\n   - 内存充足时不回收，OOM前回收\n   - 应用：内存敏感的缓存（图片缓存）\n\n3. 弱引用（WeakReference）：\n   - GC运行时无论内存是否充足都会被回收\n   - 应用：WeakHashMap、ThreadLocal\n\n4. 虚引用（PhantomReference）：\n   - 最弱的引用，无法通过虚引用获取对象\n   - 必须与引用队列（ReferenceQueue）配合使用\n   - 应用：监控对象被GC的时机、管理直接内存（NIO）', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (48, '栈的操作特点是？', 1, '数据结构', 1, 2.0, '[{\"key\": \"A\", \"value\": \"先进先出\"}, {\"key\": \"B\", \"value\": \"后进先出\"}, {\"key\": \"C\", \"value\": \"随机访问\"}, {\"key\": \"D\", \"value\": \"优先级出队\"}]', 'B', '栈（Stack）：后进先出（LIFO）；队列（Queue）：先进先出（FIFO）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (49, '队列的操作特点是？', 1, '数据结构', 1, 2.0, '[{\"key\": \"A\", \"value\": \"后进先出\"}, {\"key\": \"B\", \"value\": \"先进先出\"}, {\"key\": \"C\", \"value\": \"只能在一端操作\"}, {\"key\": \"D\", \"value\": \"随机删除\"}]', 'B', '队列FIFO，从队尾插入（enqueue），从队头删除（dequeue）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (50, '在长度为n的顺序表中插入一个元素，平均需要移动元素个数约为？', 1, '数据结构', 1, 2.0, '[{\"key\": \"A\", \"value\": \"n\"}, {\"key\": \"B\", \"value\": \"n/2\"}, {\"key\": \"C\", \"value\": \"1\"}, {\"key\": \"D\", \"value\": \"n-1\"}]', 'B', '顺序表插入：最坏移动n个，最好移动0个（尾部），平均n/2个。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (51, '二叉树的前序遍历顺序是？', 1, '数据结构', 2, 2.0, '[{\"key\": \"A\", \"value\": \"左-根-右\"}, {\"key\": \"B\", \"value\": \"根-左-右\"}, {\"key\": \"C\", \"value\": \"左-右-根\"}, {\"key\": \"D\", \"value\": \"右-根-左\"}]', 'B', '前序：根→左→右；中序：左→根→右（BST中序有序）；后序：左→右→根。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (52, 'n个节点的完全二叉树，其高度为？（高度从1计）', 1, '数据结构', 2, 2.0, '[{\"key\": \"A\", \"value\": \"n\"}, {\"key\": \"B\", \"value\": \"n/2\"}, {\"key\": \"C\", \"value\": \"⌊log₂n⌋+1\"}, {\"key\": \"D\", \"value\": \"2n\"}]', 'C', '完全二叉树高度=⌊log₂n⌋+1，例如7个节点高度=3，8个节点高度=4。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (53, '以下哪种排序算法平均时间复杂度为O(n log n)？', 1, '数据结构', 2, 2.0, '[{\"key\": \"A\", \"value\": \"冒泡排序\"}, {\"key\": \"B\", \"value\": \"选择排序\"}, {\"key\": \"C\", \"value\": \"插入排序\"}, {\"key\": \"D\", \"value\": \"快速排序\"}]', 'D', '快速排序、归并排序、堆排序平均O(nlogn)；冒泡/选择/插入排序O(n²)。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (54, '哈希表（散列表）的平均查找时间复杂度为？', 1, '数据结构', 2, 2.0, '[{\"key\": \"A\", \"value\": \"O(n)\"}, {\"key\": \"B\", \"value\": \"O(log n)\"}, {\"key\": \"C\", \"value\": \"O(1)\"}, {\"key\": \"D\", \"value\": \"O(n²)\"}]', 'C', '哈希表通过哈希函数直接定位，理想情况增删改查均O(1)；最坏情况（全部冲突退化链表）O(n)。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (55, '以下哪种树是自平衡二叉搜索树？', 1, '数据结构', 3, 2.0, '[{\"key\": \"A\", \"value\": \"完全二叉树\"}, {\"key\": \"B\", \"value\": \"满二叉树\"}, {\"key\": \"C\", \"value\": \"AVL树\"}, {\"key\": \"D\", \"value\": \"哈夫曼树\"}]', 'C', 'AVL树：任意节点左右子树高度差≤1，通过旋转保持平衡，查找O(logn)；红黑树也是自平衡BST。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (56, '图的深度优先搜索（DFS）使用的辅助数据结构是？', 1, '数据结构', 3, 3.0, '[{\"key\": \"A\", \"value\": \"队列\"}, {\"key\": \"B\", \"value\": \"优先队列\"}, {\"key\": \"C\", \"value\": \"栈\"}, {\"key\": \"D\", \"value\": \"散列表\"}]', 'C', 'DFS用栈（或递归隐式栈）；BFS用队列；Dijkstra最短路径用优先队列（最小堆）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (57, '关于链表，描述正确的是？', 1, '数据结构', 2, 2.0, '[{\"key\": \"A\", \"value\": \"支持O(1)随机访问\"}, {\"key\": \"B\", \"value\": \"在已知位置插入必须O(n)\"}, {\"key\": \"C\", \"value\": \"不需要连续内存空间\"}, {\"key\": \"D\", \"value\": \"比数组更节省内存\"}]', 'C', '链表节点分散在内存中，通过指针连接，无需连续空间；随机访问O(n)；已知节点位置时插删O(1)。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (58, '快速排序在最坏情况下的时间复杂度是？', 1, '数据结构', 3, 3.0, '[{\"key\": \"A\", \"value\": \"O(n)\"}, {\"key\": \"B\", \"value\": \"O(n log n)\"}, {\"key\": \"C\", \"value\": \"O(n²)\"}, {\"key\": \"D\", \"value\": \"O(log n)\"}]', 'C', '最坏情况：已排序数组+每次选首元素为pivot，每次只分出1个元素，复杂度O(n²)。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (59, '二分查找的前提条件是？', 1, '数据结构', 2, 2.0, '[{\"key\": \"A\", \"value\": \"数据在链表中\"}, {\"key\": \"B\", \"value\": \"数据有序且支持随机访问\"}, {\"key\": \"C\", \"value\": \"数据全是数字\"}, {\"key\": \"D\", \"value\": \"数据量>100\"}]', 'B', '二分查找要求：数据有序+支持随机访问（数组）；链表不适合二分查找。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (60, '以下哪种排序是稳定排序？', 1, '数据结构', 3, 3.0, '[{\"key\": \"A\", \"value\": \"快速排序\"}, {\"key\": \"B\", \"value\": \"堆排序\"}, {\"key\": \"C\", \"value\": \"选择排序\"}, {\"key\": \"D\", \"value\": \"归并排序\"}]', 'D', '稳定排序（相同元素相对顺序不变）：冒泡、插入、归并；不稳定：快速、堆、选择。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (61, 'n个顶点的连通图，最少需要多少条边？', 1, '数据结构', 2, 2.0, '[{\"key\": \"A\", \"value\": \"n\"}, {\"key\": \"B\", \"value\": \"n-1\"}, {\"key\": \"C\", \"value\": \"n+1\"}, {\"key\": \"D\", \"value\": \"2n\"}]', 'B', 'n个顶点的连通图最少n-1条边（即树，无环连通图）；加任意一条边就产生环。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (62, '以下哪种数据结构最适合实现LRU缓存？', 1, '数据结构', 2, 2.0, '[{\"key\": \"A\", \"value\": \"数组\"}, {\"key\": \"B\", \"value\": \"哈希表+双向链表\"}, {\"key\": \"C\", \"value\": \"二叉搜索树\"}, {\"key\": \"D\", \"value\": \"栈\"}]', 'B', 'LRU：哈希表O(1)查找 + 双向链表O(1)调整顺序；Java的LinkedHashMap可直接实现LRU。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (63, '最小生成树算法有哪些？', 1, '数据结构', 3, 3.0, '[{\"key\": \"A\", \"value\": \"Dijkstra和Floyd\"}, {\"key\": \"B\", \"value\": \"Prim和Kruskal\"}, {\"key\": \"C\", \"value\": \"BFS和DFS\"}, {\"key\": \"D\", \"value\": \"快排和归并\"}]', 'B', '最小生成树：Prim算法（贪心，从顶点出发）、Kruskal算法（贪心，从边出发，用并查集）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (64, '以下哪些排序算法时间复杂度为O(n log n)？（多选）', 2, '数据结构', 2, 4.0, '[{\"key\": \"A\", \"value\": \"归并排序\"}, {\"key\": \"B\", \"value\": \"快速排序（平均）\"}, {\"key\": \"C\", \"value\": \"堆排序\"}, {\"key\": \"D\", \"value\": \"冒泡排序\"}]', 'ABC', '归并排序（稳定）、快速排序（平均最优）、堆排序均为O(nlogn)；冒泡O(n²)。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (65, '关于二叉搜索树（BST），以下描述正确的是？（多选）', 2, '数据结构', 2, 4.0, '[{\"key\": \"A\", \"value\": \"左子树所有节点<根节点\"}, {\"key\": \"B\", \"value\": \"右子树所有节点>根节点\"}, {\"key\": \"C\", \"value\": \"中序遍历结果有序\"}, {\"key\": \"D\", \"value\": \"最坏查找O(n)\"}]', 'ABCD', 'BST性质：左<根<右；中序遍历升序；最坏情况（退化链表）查找O(n)，故使用AVL树/红黑树。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (66, '链表相比数组具有优势的操作是？（多选）', 2, '数据结构', 3, 4.0, '[{\"key\": \"A\", \"value\": \"在已知位置插入元素\"}, {\"key\": \"B\", \"value\": \"随机访问指定下标\"}, {\"key\": \"C\", \"value\": \"在头部插入元素\"}, {\"key\": \"D\", \"value\": \"删除已知节点\"}]', 'ACD', '链表在已知位置插删O(1)；数组随机访问O(1)，链表O(n)；头部插入链表O(1)，数组O(n)。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (67, '以下哪些结构可用于实现深度优先搜索？（多选）', 2, '数据结构', 2, 4.0, '[{\"key\": \"A\", \"value\": \"递归（调用栈）\"}, {\"key\": \"B\", \"value\": \"显式栈\"}, {\"key\": \"C\", \"value\": \"队列\"}, {\"key\": \"D\", \"value\": \"优先队列\"}]', 'AB', 'DFS可用递归（隐式调用栈）或显式栈实现；BFS用队列；Dijkstra用优先队列。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (68, '关于AVL树，正确的描述是？（多选）', 2, '数据结构', 3, 5.0, '[{\"key\": \"A\", \"value\": \"任意节点平衡因子绝对值≤1\"}, {\"key\": \"B\", \"value\": \"查找复杂度O(log n)\"}, {\"key\": \"C\", \"value\": \"插入后可能需旋转调整\"}, {\"key\": \"D\", \"value\": \"比普通BST更适合频繁查找\"}]', 'ABCD', 'AVL树严格平衡：|h左-h右|≤1；查找O(logn)；插入/删除通过LL/RR/LR/RL旋转保持平衡。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (69, '栈的典型应用场景包括？（多选）', 2, '数据结构', 2, 4.0, '[{\"key\": \"A\", \"value\": \"函数调用/递归\"}, {\"key\": \"B\", \"value\": \"表达式求值（后缀）\"}, {\"key\": \"C\", \"value\": \"括号匹配检测\"}, {\"key\": \"D\", \"value\": \"实现撤销操作（Undo）\"}]', 'ABCD', '栈的经典应用：函数调用栈、中缀转后缀表达式/后缀求值、括号匹配、Undo/Redo操作。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (70, '关于图的描述，正确的是？（多选）', 2, '数据结构', 3, 4.0, '[{\"key\": \"A\", \"value\": \"有向图的边有方向\"}, {\"key\": \"B\", \"value\": \"BFS可求无权图最短路径\"}, {\"key\": \"C\", \"value\": \"DFS可检测图中的环\"}, {\"key\": \"D\", \"value\": \"稀疏图宜用邻接表存储\"}]', 'ABCD', '图的基础：有向/无向；BFS求无权图最短路径；DFS检测环；稀疏图邻接表节省空间。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (71, '以下哪些是原地排序（额外空间O(1)或O(logn)）？（多选）', 2, '数据结构', 2, 4.0, '[{\"key\": \"A\", \"value\": \"冒泡排序\"}, {\"key\": \"B\", \"value\": \"归并排序\"}, {\"key\": \"C\", \"value\": \"快速排序\"}, {\"key\": \"D\", \"value\": \"堆排序\"}]', 'ACD', '原地排序：冒泡O(1)、快速O(logn递归栈）、堆O(1)；归并排序需O(n)额外空间，非原地。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (72, '栈是一种先进先出的数据结构。', 3, '数据结构', 1, 1.0, NULL, 'false', '栈是后进先出（LIFO）；先进先出（FIFO）是队列。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (73, '二叉树中每个节点最多有两个子节点。', 3, '数据结构', 1, 1.0, NULL, 'true', '二叉树定义：每个节点最多两个子节点（左子节点、右子节点）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (74, '不同的键可能映射到哈希表的同一位置，这叫哈希碰撞（冲突）。', 3, '数据结构', 2, 1.0, NULL, 'true', '哈希冲突是哈希表的常见问题，解决方法：链地址法（Java HashMap）、开放地址法等。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (75, '二叉搜索树的中序遍历结果一定是升序排列的。', 3, '数据结构', 2, 1.0, NULL, 'true', 'BST：左<根<右，中序遍历（左→根→右）得到从小到大的有序序列，是验证BST的常用方法。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (76, '归并排序是稳定的排序算法。', 3, '数据结构', 2, 1.0, NULL, 'true', '归并排序在合并时保持相等元素的相对顺序，是稳定排序；时间O(nlogn)，空间O(n)。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (77, '链表支持O(1)时间复杂度的随机访问。', 3, '数据结构', 2, 1.0, NULL, 'false', '链表随机访问需要从头遍历，时间复杂度O(n)；数组通过下标计算地址，随机访问O(1)。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (78, '堆排序在最坏情况下时间复杂度也是O(n log n)。', 3, '数据结构', 3, 1.0, NULL, 'true', '堆排序：最好/最坏/平均均为O(nlogn)，空间O(1)；这是其相对快排的优势（快排最坏O(n²)）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (79, '图中DFS一定比BFS找到更短的路径。', 3, '数据结构', 3, 1.0, NULL, 'false', 'BFS按层次遍历，能保证找到无权图的最短路径（最少边数）；DFS不保证最短路径。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (80, '完全二叉树最后一层节点必须从左到右连续排列。', 3, '数据结构', 2, 1.0, NULL, 'true', '完全二叉树：除最后一层外全满，最后一层节点从左到右紧密排列；可用数组高效存储（父子下标关系）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (81, '快速排序是一种稳定的排序算法。', 3, '数据结构', 3, 1.0, NULL, 'false', '快速排序不稳定：分区时可能打乱相等元素的相对顺序。不稳定排序：快速、堆、选择。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (82, '数组随机访问第i个元素的时间复杂度是______。', 4, '数据结构', 1, 3.0, NULL, 'O(1)', '数组通过首地址+偏移量直接计算元素地址，随机访问O(1)。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (83, '二叉树的三种深度优先遍历方式是______、______、______。', 4, '数据结构', 1, 3.0, NULL, '前序遍历；中序遍历；后序遍历', '前序（根左右）、中序（左根右）、后序（左右根）；另有层序遍历（BFS）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (84, '对n个元素冒泡排序，最坏情况下比较______次。', 4, '数据结构', 2, 3.0, NULL, 'n(n-1)/2', '冒泡最坏（逆序）：(n-1)+(n-2)+...+1 = n(n-1)/2次比较；时间复杂度O(n²)。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (85, '在二叉搜索树中，查找最小值需要一直向______子树走。', 4, '数据结构', 2, 3.0, NULL, '左', 'BST：左<根<右，最小值在最左叶节点，最大值在最右叶节点。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (86, '图的两种常见存储结构是______和______。', 4, '数据结构', 3, 4.0, NULL, '邻接矩阵；邻接表', '邻接矩阵：O(n²)空间，稠密图适用；邻接表：O(V+E)空间，稀疏图适用。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:55', '2026-03-27 10:58:55');
INSERT INTO `question` VALUES (87, '堆（最大堆）中，父节点的值______子节点的值，堆顶存放______值。', 4, '数据结构', 3, 4.0, NULL, '大于等于；最大', '最大堆：任意父节点值>=子节点值，堆顶为最大值；最小堆相反，堆顶为最小值。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:56', '2026-03-27 10:58:56');
INSERT INTO `question` VALUES (88, '队列的两种基本操作是在队尾______和在队头______。', 4, '数据结构', 2, 3.0, NULL, '入队（enqueue）；出队（dequeue）', '队列FIFO：队尾enqueue（push_back），队头dequeue（pop_front）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:56', '2026-03-27 10:58:56');
INSERT INTO `question` VALUES (89, 'n个节点的二叉树，共有______个空指针域。', 4, '数据结构', 3, 4.0, NULL, 'n+1', 'n个节点的二叉树有2n个指针域，其中n-1个指向子节点，故空指针数=2n-(n-1)=n+1。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:56', '2026-03-27 10:58:56');
INSERT INTO `question` VALUES (90, '简述栈和队列的区别及各自的应用场景。', 5, '数据结构', 2, 10.0, NULL, '栈（Stack）：\n- 特点：后进先出（LIFO），只在栈顶进行插入（push）和删除（pop）\n- 应用：函数调用栈、括号匹配、表达式求值、DFS、撤销操作\n\n队列（Queue）：\n- 特点：先进先出（FIFO），队尾插入（enqueue），队头删除（dequeue）\n- 应用：BFS、任务调度、消息队列、打印队列、生产者-消费者模型\n\n核心区别：栈LIFO，队列FIFO；栈单端操作，队列两端操作。', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:56', '2026-03-27 10:58:56');
INSERT INTO `question` VALUES (91, '简述快速排序的基本思想及时间复杂度分析。', 5, '数据结构', 2, 10.0, NULL, '基本思想（分治法）：\n1. 选取基准元素（pivot）\n2. 分区：将数组分成左（≤pivot）和右（≥pivot）两部分\n3. 递归地对左右两部分进行快速排序\n\n时间复杂度：\n- 平均：O(n log n)——每次分区较均匀\n- 最好：O(n log n)——每次恰好选中中值\n- 最坏：O(n²)——每次选到极值（如已排序数组选首元素）\n\n空间复杂度：O(log n)（递归调用栈）\n\n优化：三数取中法选pivot、随机化pivot、小数组用插入排序', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:56', '2026-03-27 10:58:56');
INSERT INTO `question` VALUES (92, '什么是AVL树？与普通BST相比有何优势？', 5, '数据结构', 3, 10.0, NULL, 'AVL树（自平衡二叉搜索树）：\n- 定义：任意节点左右子树高度差（平衡因子）的绝对值不超过1\n- 通过旋转操作（左旋、右旋、左右旋、右左旋）维持平衡\n\n与普通BST比较：\n普通BST缺点：\n- 有序插入时退化为链表（高度O(n)）\n- 查找最坏情况O(n)\n\nAVL树优势：\n- 严格平衡，高度O(log n)\n- 查找/插入/删除均保证O(log n)\n- 适合查找远多于修改的场景\n\n注：频繁插删场景用红黑树（平衡条件更宽松，旋转次数少）。', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:56', '2026-03-27 10:58:56');
INSERT INTO `question` VALUES (93, '简述图的BFS和DFS的思路、实现及主要应用。', 5, '数据结构', 2, 10.0, NULL, 'BFS（广度优先搜索）：\n- 思路：按层次遍历，先访问距起点近的节点\n- 实现：队列（将起点入队，出队时将未访问邻居入队）\n- 应用：无权图最短路径、层次遍历、网络爬虫的广度扩展\n- 时间复杂度：O(V+E)\n\nDFS（深度优先搜索）：\n- 思路：沿一条路径尽可能深地探索，无路可走时回溯\n- 实现：递归（隐式栈）或显式栈\n- 应用：检测环、拓扑排序、求强连通分量、迷宫/全排列\n- 时间复杂度：O(V+E)', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:56', '2026-03-27 10:58:56');
INSERT INTO `question` VALUES (94, '比较常见排序算法的时间复杂度、空间复杂度和稳定性。', 5, '数据结构', 3, 15.0, NULL, '常见排序算法对比：\n\n| 算法   | 平均       | 最坏       | 空间     | 稳定 |\n|--------|------------|------------|----------|------|\n| 冒泡   | O(n²)      | O(n²)      | O(1)     | ✓    |\n| 选择   | O(n²)      | O(n²)      | O(1)     | ✗    |\n| 插入   | O(n²)      | O(n²)      | O(1)     | ✓    |\n| 希尔   | O(n^1.3)   | O(n²)      | O(1)     | ✗    |\n| 归并   | O(n log n) | O(n log n) | O(n)     | ✓    |\n| 快速   | O(n log n) | O(n²)      | O(log n) | ✗    |\n| 堆     | O(n log n) | O(n log n) | O(1)     | ✗    |\n| 计数   | O(n+k)     | O(n+k)     | O(k)     | ✓    |\n\n稳定排序口诀：冒插归计（冒泡、插入、归并、计数/基数）\n实际工程：Arrays.sort()对基本类型用双轴快排，对对象用TimSort（归并+插入）', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-27 10:58:56', '2026-03-27 10:58:56');
INSERT INTO `question` VALUES (95, 'OSI参考模型共有几层？', 1, '计算机网络', 1, 2.0, '[{\"key\": \"A\", \"value\": \"5层\"}, {\"key\": \"B\", \"value\": \"6层\"}, {\"key\": \"C\", \"value\": \"7层\"}, {\"key\": \"D\", \"value\": \"4层\"}]', 'C', 'OSI七层模型从下到上：物理层、数据链路层、网络层、传输层、会话层、表示层、应用层。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (96, 'IP协议工作在OSI模型的哪一层？', 1, '计算机网络', 1, 2.0, '[{\"key\": \"A\", \"value\": \"物理层\"}, {\"key\": \"B\", \"value\": \"数据链路层\"}, {\"key\": \"C\", \"value\": \"网络层\"}, {\"key\": \"D\", \"value\": \"传输层\"}]', 'C', 'IP协议属于网络层，负责逻辑寻址和路由；以太网在数据链路层；TCP/UDP在传输层。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (97, 'HTTP协议默认使用的端口号是？', 1, '计算机网络', 1, 2.0, '[{\"key\": \"A\", \"value\": \"21\"}, {\"key\": \"B\", \"value\": \"443\"}, {\"key\": \"C\", \"value\": \"80\"}, {\"key\": \"D\", \"value\": \"8080\"}]', 'C', 'HTTP默认端口80；HTTPS默认443；FTP默认21；Telnet默认23。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (98, 'TCP连接建立需要几次握手？', 1, '计算机网络', 1, 2.0, '[{\"key\": \"A\", \"value\": \"1次\"}, {\"key\": \"B\", \"value\": \"2次\"}, {\"key\": \"C\", \"value\": \"3次\"}, {\"key\": \"D\", \"value\": \"4次\"}]', 'C', 'TCP三次握手：SYN → SYN+ACK → ACK；确保双方均能正常收发，防止历史连接干扰。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (99, 'DNS协议的主要作用是？', 1, '计算机网络', 1, 2.0, '[{\"key\": \"A\", \"value\": \"加密传输数据\"}, {\"key\": \"B\", \"value\": \"将域名解析为IP地址\"}, {\"key\": \"C\", \"value\": \"分配IP地址\"}, {\"key\": \"D\", \"value\": \"检测网络故障\"}]', 'B', 'DNS（域名系统）将人类可读的域名（如www.example.com）解析为对应的IP地址。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (100, 'ARP协议用于完成什么转换？', 1, '计算机网络', 2, 2.0, '[{\"key\": \"A\", \"value\": \"域名→IP\"}, {\"key\": \"B\", \"value\": \"IP→MAC\"}, {\"key\": \"C\", \"value\": \"MAC→IP\"}, {\"key\": \"D\", \"value\": \"IP→端口\"}]', 'B', 'ARP（地址解析协议）通过广播已知IP地址，获取对应的MAC（物理）地址，工作在数据链路层与网络层之间。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (101, '路由器工作在OSI模型的哪一层？', 1, '计算机网络', 2, 2.0, '[{\"key\": \"A\", \"value\": \"物理层\"}, {\"key\": \"B\", \"value\": \"数据链路层\"}, {\"key\": \"C\", \"value\": \"网络层\"}, {\"key\": \"D\", \"value\": \"传输层\"}]', 'C', '路由器工作在网络层，根据IP地址进行路由转发；交换机在数据链路层；集线器在物理层。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (102, 'TCP四次挥手中，主动关闭方在发送FIN后进入的状态是？', 1, '计算机网络', 2, 2.0, '[{\"key\": \"A\", \"value\": \"CLOSE_WAIT\"}, {\"key\": \"B\", \"value\": \"TIME_WAIT\"}, {\"key\": \"C\", \"value\": \"FIN_WAIT_2\"}, {\"key\": \"D\", \"value\": \"FIN_WAIT_1\"}]', 'D', '主动关闭方流程：发FIN→FIN_WAIT_1→收ACK→FIN_WAIT_2→收FIN→TIME_WAIT→2MSL后→CLOSED。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (103, 'HTTPS相比HTTP增加了什么？', 1, '计算机网络', 2, 2.0, '[{\"key\": \"A\", \"value\": \"更快的传输速度\"}, {\"key\": \"B\", \"value\": \"基于SSL/TLS的加密\"}, {\"key\": \"C\", \"value\": \"压缩算法\"}, {\"key\": \"D\", \"value\": \"更多HTTP方法\"}]', 'B', 'HTTPS = HTTP + SSL/TLS，提供数据加密、身份认证和数据完整性校验，默认使用443端口。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (104, '子网掩码255.255.255.0对应的网络前缀长度是？', 1, '计算机网络', 2, 2.0, '[{\"key\": \"A\", \"value\": \"/8\"}, {\"key\": \"B\", \"value\": \"/16\"}, {\"key\": \"C\", \"value\": \"/24\"}, {\"key\": \"D\", \"value\": \"/32\"}]', 'C', '255.255.255.0 = 11111111.11111111.11111111.00000000，共24个1，即/24，主机位8位，最多254个主机。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (105, 'TCP协议中，用于保证数据不重复的机制是？', 1, '计算机网络', 2, 2.0, '[{\"key\": \"A\", \"value\": \"校验和\"}, {\"key\": \"B\", \"value\": \"流量控制\"}, {\"key\": \"C\", \"value\": \"序列号与确认号\"}, {\"key\": \"D\", \"value\": \"拥塞控制\"}]', 'C', 'TCP通过序列号（seq）标识每个字节，确认号（ack）表示期望收到的下一个字节序号，确保数据不重不漏。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (106, 'UDP协议的特点不包括？', 1, '计算机网络', 2, 2.0, '[{\"key\": \"A\", \"value\": \"面向无连接\"}, {\"key\": \"B\", \"value\": \"速度快\"}, {\"key\": \"C\", \"value\": \"数据传输不可靠\"}, {\"key\": \"D\", \"value\": \"提供流量控制\"}]', 'D', 'UDP无连接、无可靠性保证、无流量控制和拥塞控制，开销小、速度快；适用于视频、DNS等对实时性要求高的场景。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (107, 'TCP慢启动阶段，拥塞窗口每经过一个RTT如何变化？', 1, '计算机网络', 3, 3.0, '[{\"key\": \"A\", \"value\": \"线性增加1\"}, {\"key\": \"B\", \"value\": \"增加到ssthresh\"}, {\"key\": \"C\", \"value\": \"指数翻倍\"}, {\"key\": \"D\", \"value\": \"保持不变\"}]', 'C', '慢启动：cwnd从1开始，每收到一个ACK加1（指数增长）；达到ssthresh后进入拥塞避免（线性增长）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (108, 'HTTP/2相比HTTP/1.1的核心改进是？', 1, '计算机网络', 3, 3.0, '[{\"key\": \"A\", \"value\": \"使用UDP传输\"}, {\"key\": \"B\", \"value\": \"多路复用（Multiplexing）\"}, {\"key\": \"C\", \"value\": \"去除了请求头\"}, {\"key\": \"D\", \"value\": \"不支持HTTPS\"}]', 'B', 'HTTP/2核心改进：多路复用（一个连接并发多个请求）、头部压缩（HPACK）、服务端推送、二进制帧。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (109, '以下哪个协议用于可靠的邮件接收？', 1, '计算机网络', 3, 3.0, '[{\"key\": \"A\", \"value\": \"SMTP\"}, {\"key\": \"B\", \"value\": \"POP3\"}, {\"key\": \"C\", \"value\": \"FTP\"}, {\"key\": \"D\", \"value\": \"SNMP\"}]', 'B', 'SMTP用于发送邮件（25/465端口）；POP3（110）和IMAP（143）用于接收邮件；IMAP支持在服务器管理邮件。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (110, 'TIME_WAIT状态需要等待2MSL的原因是？', 1, '计算机网络', 3, 4.0, '[{\"key\": \"A\", \"value\": \"等待服务端响应\"}, {\"key\": \"B\", \"value\": \"确保最后一个ACK能到达对方、旧连接报文消散\"}, {\"key\": \"C\", \"value\": \"释放端口资源\"}, {\"key\": \"D\", \"value\": \"防止SYN攻击\"}]', 'B', '2MSL（两倍最大段生命期）：①保证最后的ACK能重传（若对方未收FIN会重发）；②使本次连接所有报文消散，防止影响新连接。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (111, 'TCP协议提供的服务包括？（多选）', 2, '计算机网络', 2, 4.0, '[{\"key\": \"A\", \"value\": \"面向连接\"}, {\"key\": \"B\", \"value\": \"可靠传输\"}, {\"key\": \"C\", \"value\": \"流量控制\"}, {\"key\": \"D\", \"value\": \"拥塞控制\"}]', 'ABCD', 'TCP特性：面向连接（三次握手）、可靠（序号/确认/重传）、流量控制（滑动窗口）、拥塞控制（慢启动等）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (112, '以下哪些属于应用层协议？（多选）', 2, '计算机网络', 2, 4.0, '[{\"key\": \"A\", \"value\": \"HTTP\"}, {\"key\": \"B\", \"value\": \"FTP\"}, {\"key\": \"C\", \"value\": \"DNS\"}, {\"key\": \"D\", \"value\": \"SMTP\"}]', 'ABCD', '应用层协议：HTTP(网页)、FTP(文件)、DNS(域名)、SMTP/POP3(邮件)、SSH、Telnet等。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (113, 'IP地址按类别分，以下哪些是合法的A类地址特征？（多选）', 2, '计算机网络', 2, 4.0, '[{\"key\": \"A\", \"value\": \"首位bit为0\"}, {\"key\": \"B\", \"value\": \"网络号占8位\"}, {\"key\": \"C\", \"value\": \"可支持1600多万台主机\"}, {\"key\": \"D\", \"value\": \"私有范围10.0.0.0~10.255.255.255\"}]', 'ABCD', 'A类地址：首位0，网络号8位（0-127），主机号24位（支持1677万主机），私有：10.0.0.0/8。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (114, 'HTTP状态码中，以下哪些表示客户端错误？（多选）', 2, '计算机网络', 3, 4.0, '[{\"key\": \"A\", \"value\": \"400 Bad Request\"}, {\"key\": \"B\", \"value\": \"401 Unauthorized\"}, {\"key\": \"C\", \"value\": \"403 Forbidden\"}, {\"key\": \"D\", \"value\": \"404 Not Found\"}]', 'ABCD', '4xx客户端错误：400(请求格式错)、401(未认证)、403(无权限)、404(资源不存在)、405(方法不允许)。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (115, 'TCP拥塞控制包含哪些阶段？（多选）', 2, '计算机网络', 3, 4.0, '[{\"key\": \"A\", \"value\": \"慢启动\"}, {\"key\": \"B\", \"value\": \"拥塞避免\"}, {\"key\": \"C\", \"value\": \"快速重传\"}, {\"key\": \"D\", \"value\": \"快速恢复\"}]', 'ABCD', 'TCP拥塞控制四阶段：慢启动（指数增）→拥塞避免（线性增）→快速重传（3个重复ACK触发）→快速恢复。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (116, '以下哪些是无线局域网（Wi-Fi）使用的协议标准？（多选）', 2, '计算机网络', 2, 4.0, '[{\"key\": \"A\", \"value\": \"IEEE 802.11a\"}, {\"key\": \"B\", \"value\": \"IEEE 802.11n\"}, {\"key\": \"C\", \"value\": \"IEEE 802.11ac\"}, {\"key\": \"D\", \"value\": \"IEEE 802.3\"}]', 'ABC', 'Wi-Fi标准：802.11a/b/g/n/ac/ax（Wi-Fi 6）；802.3是有线以太网标准。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (117, 'NAT（网络地址转换）的作用包括？（多选）', 2, '计算机网络', 2, 4.0, '[{\"key\": \"A\", \"value\": \"节约IPv4地址\"}, {\"key\": \"B\", \"value\": \"隐藏内网IP提高安全性\"}, {\"key\": \"C\", \"value\": \"允许内网多台主机共享一个公网IP\"}, {\"key\": \"D\", \"value\": \"替代IPv6\"}]', 'ABC', 'NAT用途：①缓解IPv4地址短缺（内网私有IP共享公网IP）；②隐藏内网结构提高安全性；NAT不能替代IPv6。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (118, '以下关于HTTPS描述正确的是？（多选）', 2, '计算机网络', 3, 5.0, '[{\"key\": \"A\", \"value\": \"使用TLS/SSL加密\"}, {\"key\": \"B\", \"value\": \"默认端口443\"}, {\"key\": \"C\", \"value\": \"需要CA证书\"}, {\"key\": \"D\", \"value\": \"完全防止中间人攻击\"}]', 'ABC', 'HTTPS：使用TLS（Transport Layer Security）加密、端口443、需要受信任的CA颁发证书；但配置不当仍可能被中间人攻击。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (119, 'UDP是面向连接的传输层协议。', 3, '计算机网络', 1, 1.0, NULL, 'false', 'UDP是无连接的传输层协议，发送前不需要建立连接；TCP才是面向连接的（三次握手）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (120, 'HTTP/1.1默认支持持久连接（keep-alive）。', 3, '计算机网络', 1, 1.0, NULL, 'true', 'HTTP/1.1默认Connection: keep-alive，同一TCP连接可发送多个HTTP请求，减少连接建立开销。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (121, 'IP协议能保证数据包的可靠有序传输。', 3, '计算机网络', 2, 1.0, NULL, 'false', 'IP协议是无连接、不可靠的，不保证数据包的到达、顺序和不重复；可靠传输由上层TCP负责。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (122, 'TCP三次握手可以防止历史连接的建立。', 3, '计算机网络', 2, 1.0, NULL, 'true', '三次握手的核心原因之一：防止已失效的连接请求突然到达服务端，导致服务端错误开启连接等待客户端数据。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (123, 'DNS只使用UDP协议进行域名解析。', 3, '计算机网络', 2, 1.0, NULL, 'false', 'DNS通常使用UDP（53端口）进行查询（速度快）；当响应数据超过512字节（如区域传输）时改用TCP。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (124, '路由器能隔离广播域，交换机能隔离冲突域。', 3, '计算机网络', 2, 1.0, NULL, 'true', '路由器每个接口是一个广播域；交换机每个端口是一个冲突域；集线器所有端口同属一个冲突域和广播域。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (125, 'HTTPS能完全防止网络中的数据被窃取。', 3, '计算机网络', 3, 1.0, NULL, 'false', 'HTTPS加密传输中的数据，但若客户端信任了恶意CA证书，中间人仍可解密数据；另有实现漏洞等风险。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (126, 'TCP四次挥手中，TIME_WAIT状态出现在主动关闭方。', 3, '计算机网络', 2, 1.0, NULL, 'true', 'TIME_WAIT由主动发起关闭的一方（发送第一个FIN的一方）进入，等待2MSL后才真正关闭。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (127, 'IPv6地址长度为128位。', 3, '计算机网络', 3, 1.0, NULL, 'true', 'IPv4地址32位（约43亿），IPv6地址128位（3.4×10³⁸），彻底解决地址耗尽问题，用冒号十六进制表示。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (128, '子网掩码255.255.0.0的网络中最多可以有65534台主机。', 3, '计算机网络', 2, 1.0, NULL, 'true', '主机位16位，2^16-2=65534（减去全0网络地址和全1广播地址）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (129, 'TCP三次握手中，客户端发送的第一个报文段标志位是______。', 4, '计算机网络', 1, 3.0, NULL, 'SYN', '第一次握手：客户端发SYN（同步序列号），进入SYN_SENT状态；服务端回SYN+ACK；客户端再回ACK完成建立。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (130, 'HTTP响应状态码______表示请求成功，______表示资源未找到。', 4, '计算机网络', 1, 3.0, NULL, '200；404', '常用状态码：200 OK、301重定向、400错误请求、401未认证、403禁止、404未找到、500服务器错误。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (131, 'IPv4地址共______位，IPv6地址共______位。', 4, '计算机网络', 2, 3.0, NULL, '32；128', 'IPv4：32位，点分十进制表示；IPv6：128位，冒号十六进制，约3.4×10³⁸个地址。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (132, 'TCP四次挥手中，主动关闭方在发送最后一个ACK后进入______状态，等待______后关闭。', 4, '计算机网络', 2, 3.0, NULL, 'TIME_WAIT；2MSL', 'TIME_WAIT（2MSL）原因：①保证最后ACK能到达；②让旧连接报文在网络中消散，防止影响新连接。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (133, '将域名解析为IP地址的协议称为______，它默认使用______端口。', 4, '计算机网络', 2, 3.0, NULL, 'DNS；53', 'DNS（Domain Name System）使用UDP 53端口（查询），区域传输时使用TCP 53；根服务器→顶级域服务器→权威服务器。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (134, 'TCP拥塞控制中，当发生超时重传时，ssthresh设置为当前拥塞窗口的______，cwnd重置为______。', 4, '计算机网络', 3, 4.0, NULL, '一半；1', '超时触发：ssthresh=cwnd/2，cwnd=1，重新进入慢启动；而快速恢复触发：ssthresh=cwnd/2，cwnd=ssthresh+3。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (135, 'HTTP/1.1中，请求头______字段用于实现持久连接。', 4, '计算机网络', 2, 3.0, NULL, 'Connection: keep-alive', 'HTTP/1.1默认持久连接；Connection: keep-alive保持连接；Connection: close关闭连接。HTTP/2默认多路复用。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (136, 'OSI模型中，负责数据加密和格式转换的层是______层，负责建立和维护会话的是______层。', 4, '计算机网络', 3, 4.0, NULL, '表示；会话', '表示层（第6层）：数据格式转换、加密解密；会话层（第5层）：建立/管理/终止会话；实际TCP/IP模型合并这些为应用层。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (137, '简述TCP三次握手的过程及每次握手的目的。', 5, '计算机网络', 2, 10.0, NULL, '三次握手过程：\n第一次（SYN）：\n- 客户端发送SYN报文，序列号seq=x\n- 客户端进入SYN_SENT状态\n- 目的：客户端表明要建立连接，告知初始序列号\n\n第二次（SYN+ACK）：\n- 服务端回复SYN+ACK，seq=y，ack=x+1\n- 服务端进入SYN_RCVD状态\n- 目的：服务端确认收到请求，告知自己的初始序列号\n\n第三次（ACK）：\n- 客户端发送ACK，ack=y+1\n- 双方进入ESTABLISHED状态\n- 目的：客户端确认收到服务端的SYN，防止历史连接干扰\n\n为什么是三次：两次不能确认服务端→客户端方向可达；四次冗余（第二次可合并SYN和ACK）。', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (138, '比较TCP和UDP的区别及各自适用场景。', 5, '计算机网络', 2, 10.0, NULL, 'TCP（传输控制协议）：\n- 面向连接（三次握手）\n- 可靠传输（序号+确认+重传）\n- 流量控制（滑动窗口）\n- 拥塞控制（慢启动/拥塞避免）\n- 传输效率相对低，开销大\n适用：HTTP/HTTPS、FTP、SSH、数据库连接（对可靠性要求高）\n\nUDP（用户数据报协议）：\n- 无连接，发送前不建立连接\n- 不保证可靠（无重传）\n- 无流量/拥塞控制\n- 传输效率高，开销小\n适用：DNS查询、视频直播、在线游戏、VoIP（对实时性要求高）\n\n核心区别：可靠性 vs 性能，选择取决于应用对可靠性和实时性的权衡。', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (139, '简述HTTP和HTTPS的区别，以及HTTPS的工作原理。', 5, '计算机网络', 3, 10.0, NULL, 'HTTP vs HTTPS：\n| 特性 | HTTP | HTTPS |\n|------|------|-------|\n| 端口 | 80 | 443 |\n| 加密 | 无 | TLS/SSL |\n| 证书 | 不需要 | 需要CA证书 |\n| 安全性 | 明文传输，易被截获 | 加密传输 |\n\nHTTPS工作原理（TLS握手）：\n1. 客户端Hello：发送支持的TLS版本、加密套件\n2. 服务端Hello：选择加密套件，发送CA证书\n3. 客户端验证证书有效性（CA链、有效期）\n4. 密钥交换：生成会话密钥（对称密钥）\n5. 之后使用对称加密进行数据传输\n\nHTTPS保障：机密性（加密）、完整性（MAC校验）、身份认证（证书）。', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (140, '简述DNS域名解析的完整过程。', 5, '计算机网络', 2, 10.0, NULL, 'DNS解析过程（以www.example.com为例）：\n1. 浏览器缓存查询：先检查本地浏览器DNS缓存\n2. 操作系统缓存：查询本地hosts文件和OS缓存\n3. 本地DNS服务器：向ISP提供的递归DNS服务器查询\n4. 根域名服务器：返回.com顶级域名服务器地址\n5. 顶级域名服务器（.com）：返回example.com权威服务器地址\n6. 权威域名服务器：返回www.example.com的IP地址\n7. 本地DNS缓存并返回给客户端\n\n递归查询：客户端→本地DNS（本地DNS代为查询，返回最终结果）\n迭代查询：本地DNS→根→顶级→权威（每次返回下一步地址）', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (141, '简述TCP的流量控制和拥塞控制的原理与区别。', 5, '计算机网络', 3, 12.0, NULL, '流量控制（端到端）：\n- 目的：防止发送方发送过快，压垮接收方缓冲区\n- 机制：滑动窗口（Sliding Window）\n- 接收方通过ACK中的窗口大小字段（rwnd）通知发送方可接收的数据量\n- 发送方发送数据量不超过min(cwnd, rwnd)\n\n拥塞控制（端到网络）：\n- 目的：防止过多数据注入网络，导致网络拥塞崩溃\n- 机制：\n  ①慢启动（Slow Start）：cwnd指数增长\n  ②拥塞避免（Congestion Avoidance）：cwnd线性增长\n  ③快速重传（Fast Retransmit）：收到3个重复ACK立即重传\n  ④快速恢复（Fast Recovery）：cwnd减半，线性增\n\n区别：流量控制是发送方与接收方之间的协调；拥塞控制是发送方感知并适应网络状态。', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (142, '操作系统中，进程是？', 1, '操作系统', 1, 2.0, '[{\"key\": \"A\", \"value\": \"程序的静态描述\"}, {\"key\": \"B\", \"value\": \"程序的一次动态执行过程\"}, {\"key\": \"C\", \"value\": \"CPU的调度单位\"}, {\"key\": \"D\", \"value\": \"内存的分配单位\"}]', 'B', '进程是程序的一次动态执行过程，是系统资源分配的基本单位；线程是CPU调度的基本单位。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (143, '死锁产生的必要条件有几个？', 1, '操作系统', 1, 2.0, '[{\"key\": \"A\", \"value\": \"2个\"}, {\"key\": \"B\", \"value\": \"3个\"}, {\"key\": \"C\", \"value\": \"4个\"}, {\"key\": \"D\", \"value\": \"5个\"}]', 'C', '死锁四个必要条件（缺一不可）：互斥、不可剥夺、请求并保持、循环等待。破坏任一条件可预防死锁。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (144, '先来先服务（FCFS）调度算法属于？', 1, '操作系统', 1, 2.0, '[{\"key\": \"A\", \"value\": \"抢占式\"}, {\"key\": \"B\", \"value\": \"非抢占式\"}, {\"key\": \"C\", \"value\": \"短作业优先\"}, {\"key\": \"D\", \"value\": \"高响应比\"}]', 'B', 'FCFS是非抢占式调度，按进程到达顺序调度，实现简单但对短作业不公平，会产生饥饿问题（长作业阻塞短作业）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (145, '最近最久未使用（LRU）是哪种算法？', 1, '操作系统', 2, 2.0, '[{\"key\": \"A\", \"value\": \"进程调度算法\"}, {\"key\": \"B\", \"value\": \"内存分配算法\"}, {\"key\": \"C\", \"value\": \"页面置换算法\"}, {\"key\": \"D\", \"value\": \"磁盘调度算法\"}]', 'C', 'LRU（Least Recently Used）是页面置换算法，淘汰最近最久未被使用的页面；其他常见算法有OPT（最优）、FIFO、时钟算法。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (146, '虚拟内存的主要目的是？', 1, '操作系统', 2, 2.0, '[{\"key\": \"A\", \"value\": \"加快CPU运算速度\"}, {\"key\": \"B\", \"value\": \"使程序可以使用超过物理内存的地址空间\"}, {\"key\": \"C\", \"value\": \"提高磁盘I/O速度\"}, {\"key\": \"D\", \"value\": \"实现进程隔离\"}]', 'B', '虚拟内存：给进程提供远超物理内存大小的虚拟地址空间，通过按需调页（缺页中断）和页面置换实现。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (147, '信号量的P操作（wait操作）的含义是？', 1, '操作系统', 2, 2.0, '[{\"key\": \"A\", \"value\": \"释放一个资源\"}, {\"key\": \"B\", \"value\": \"申请一个资源，信号量减1\"}, {\"key\": \"C\", \"value\": \"唤醒一个等待进程\"}, {\"key\": \"D\", \"value\": \"信号量加1\"}]', 'B', 'P操作（荷兰语Proberen，测试）：信号量S减1，若S<0则进程阻塞等待资源；V操作：S加1，若S<=0则唤醒等待进程。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (148, '以下哪种调度算法可能导致进程饥饿？', 1, '操作系统', 2, 2.0, '[{\"key\": \"A\", \"value\": \"时间片轮转（RR）\"}, {\"key\": \"B\", \"value\": \"先来先服务（FCFS）\"}, {\"key\": \"C\", \"value\": \"优先级调度（静态）\"}, {\"key\": \"D\", \"value\": \"多级反馈队列\"}]', 'C', '静态优先级调度中，低优先级进程可能永远得不到CPU（被高优先级进程持续抢占），产生饥饿。动态优先级（老化）可解决此问题。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (149, '分页存储管理中，逻辑地址的组成是？', 1, '操作系统', 2, 2.0, '[{\"key\": \"A\", \"value\": \"段号+段内偏移\"}, {\"key\": \"B\", \"value\": \"页号+页内偏移\"}, {\"key\": \"C\", \"value\": \"块号+块内偏移\"}, {\"key\": \"D\", \"value\": \"区号+区内偏移\"}]', 'B', '分页：逻辑地址=页号（P）+页内偏移（d）；通过页表将页号映射到物理页框号；物理地址=页框号×页大小+d。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (150, '银行家算法用于解决死锁的哪个环节？', 1, '操作系统', 3, 3.0, '[{\"key\": \"A\", \"value\": \"死锁的检测\"}, {\"key\": \"B\", \"value\": \"死锁的恢复\"}, {\"key\": \"C\", \"value\": \"死锁的预防\"}, {\"key\": \"D\", \"value\": \"死锁的避免\"}]', 'D', '银行家算法（Dijkstra）是死锁避免算法，通过安全性检查判断是否处于安全状态，只允许不导致不安全状态的资源分配。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (151, '以下哪种内存分配方式会产生外部碎片？', 1, '操作系统', 3, 3.0, '[{\"key\": \"A\", \"value\": \"分页存储\"}, {\"key\": \"B\", \"value\": \"分段存储\"}, {\"key\": \"C\", \"value\": \"固定分区\"}, {\"key\": \"D\", \"value\": \"以上都不会\"}]', 'B', '分段存储按逻辑结构分配，段大小不固定，会产生外部碎片（段间空隙）；分页大小固定，无外部碎片但有内部碎片（最后一页未充满）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (152, '以下哪种进程间通信（IPC）方式速度最快？', 1, '操作系统', 2, 2.0, '[{\"key\": \"A\", \"value\": \"管道（pipe）\"}, {\"key\": \"B\", \"value\": \"消息队列\"}, {\"key\": \"C\", \"value\": \"信号（signal）\"}, {\"key\": \"D\", \"value\": \"共享内存\"}]', 'D', '共享内存：进程直接读写共同映射的内存区域，无需数据拷贝，是最快的IPC方式；需配合信号量做同步。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (153, '线程相比进程的主要优点是？', 1, '操作系统', 2, 2.0, '[{\"key\": \"A\", \"value\": \"拥有独立的内存空间\"}, {\"key\": \"B\", \"value\": \"切换开销小、创建销毁快\"}, {\"key\": \"C\", \"value\": \"安全性更高\"}, {\"key\": \"D\", \"value\": \"错误不会影响其他线程\"}]', 'B', '线程共享进程地址空间，切换无需切换内存映射，开销小；但线程崩溃可能导致整个进程崩溃。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (154, '磁盘调度中，SCAN（电梯）算法的特点是？', 1, '操作系统', 3, 3.0, '[{\"key\": \"A\", \"value\": \"先来先服务\"}, {\"key\": \"B\", \"value\": \"每次选最近磁道\"}, {\"key\": \"C\", \"value\": \"磁头单向移动到尽头再折返\"}, {\"key\": \"D\", \"value\": \"完全随机访问\"}]', 'C', 'SCAN（电梯算法）：磁头向一个方向移动，服务沿途所有请求，到达尽头后折返；减少了SSTF的饥饿问题，性能均衡。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (155, '缺页中断（Page Fault）发生在？', 1, '操作系统', 3, 3.0, '[{\"key\": \"A\", \"value\": \"页面在内存中但无权访问\"}, {\"key\": \"B\", \"value\": \"所请求页面不在物理内存中\"}, {\"key\": \"C\", \"value\": \"磁盘读写错误\"}, {\"key\": \"D\", \"value\": \"内存溢出时\"}]', 'B', '缺页中断：CPU访问虚拟地址时，所需页面不在物理内存（未装入或被置换），触发中断，OS将该页从磁盘调入内存。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (156, '管程（Monitor）是什么？', 1, '操作系统', 2, 2.0, '[{\"key\": \"A\", \"value\": \"一种进程调度算法\"}, {\"key\": \"B\", \"value\": \"一种进程同步机制\"}, {\"key\": \"C\", \"value\": \"一种内存管理策略\"}, {\"key\": \"D\", \"value\": \"一种文件系统类型\"}]', 'B', '管程：一种高级同步机制，将共享资源及其操作封装为一个模块，保证每次只有一个进程在管程内活动，简化了同步编程。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (157, '时间片轮转（RR）调度算法最适合？', 1, '操作系统', 1, 2.0, '[{\"key\": \"A\", \"value\": \"批处理系统\"}, {\"key\": \"B\", \"value\": \"实时系统\"}, {\"key\": \"C\", \"value\": \"分时系统\"}, {\"key\": \"D\", \"value\": \"单道程序系统\"}]', 'C', '时间片轮转适用于分时系统（如Linux），保证每个进程在有限时间内得到CPU，提供较好的交互响应性。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:02', '2026-03-28 16:24:02');
INSERT INTO `question` VALUES (158, '死锁产生的四个必要条件是？（多选）', 2, '操作系统', 2, 4.0, '[{\"key\": \"A\", \"value\": \"互斥条件\"}, {\"key\": \"B\", \"value\": \"请求并保持条件\"}, {\"key\": \"C\", \"value\": \"不可剥夺条件\"}, {\"key\": \"D\", \"value\": \"循环等待条件\"}]', 'ABCD', 'Coffman死锁条件（1971）：互斥（资源独占）、请求并保持（已持有资源再请求新资源）、不可剥夺（资源只能主动释放）、循环等待（进程资源环路）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (159, '进程的三种基本状态包括？（多选）', 2, '操作系统', 2, 4.0, '[{\"key\": \"A\", \"value\": \"就绪（Ready）\"}, {\"key\": \"B\", \"value\": \"运行（Running）\"}, {\"key\": \"C\", \"value\": \"阻塞（Blocked）\"}, {\"key\": \"D\", \"value\": \"挂起（Suspended）\"}]', 'ABC', '进程三基本状态：就绪（等待CPU）、运行（占有CPU执行）、阻塞（等待I/O或资源）；挂起是扩展状态，需要OS特别支持。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (160, '以下哪些是常见的页面置换算法？（多选）', 2, '操作系统', 2, 4.0, '[{\"key\": \"A\", \"value\": \"OPT（最优置换）\"}, {\"key\": \"B\", \"value\": \"FIFO\"}, {\"key\": \"C\", \"value\": \"LRU（最近最久未使用）\"}, {\"key\": \"D\", \"value\": \"LFU（最近最少使用频率）\"}]', 'ABCD', '页面置换算法：OPT（理论最优，需预知未来）、FIFO（简单易实现，有Belady异常）、LRU（近似最优，实现较复杂）、LFU（按访问频率）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (161, '线程的实现方式有哪些？（多选）', 2, '操作系统', 3, 4.0, '[{\"key\": \"A\", \"value\": \"用户级线程（ULT）\"}, {\"key\": \"B\", \"value\": \"内核级线程（KLT）\"}, {\"key\": \"C\", \"value\": \"混合实现\"}, {\"key\": \"D\", \"value\": \"协程\"}]', 'ABC', '线程实现：用户级（线程库管理，OS不感知，切换快但无法利用多核）；内核级（OS感知，可多核，切换慢）；混合（多对多模型）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (162, '以下哪些是进程间通信（IPC）方式？（多选）', 2, '操作系统', 2, 4.0, '[{\"key\": \"A\", \"value\": \"管道（Pipe）\"}, {\"key\": \"B\", \"value\": \"共享内存\"}, {\"key\": \"C\", \"value\": \"消息队列\"}, {\"key\": \"D\", \"value\": \"套接字（Socket）\"}]', 'ABCD', 'IPC方式：管道（父子进程，半双工）、命名管道（任意进程）、共享内存（最快）、消息队列、信号量、信号、套接字（跨网络）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (163, '防止死锁的方法有哪些？（多选）', 2, '操作系统', 3, 4.0, '[{\"key\": \"A\", \"value\": \"破坏互斥条件\"}, {\"key\": \"B\", \"value\": \"资源有序分配（破坏循环等待）\"}, {\"key\": \"C\", \"value\": \"银行家算法（死锁避免）\"}, {\"key\": \"D\", \"value\": \"资源剥夺（死锁恢复）\"}]', 'ABCD', '死锁处理策略：预防（破坏四个条件之一）、避免（银行家算法）、检测+恢复（允许死锁，发现后解除）、忽略（鸵鸟策略）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (164, '操作系统的主要功能包括？（多选）', 2, '操作系统', 2, 4.0, '[{\"key\": \"A\", \"value\": \"进程管理\"}, {\"key\": \"B\", \"value\": \"内存管理\"}, {\"key\": \"C\", \"value\": \"文件系统管理\"}, {\"key\": \"D\", \"value\": \"设备（I/O）管理\"}]', 'ABCD', 'OS四大功能：进程管理（调度/同步/通信）、内存管理（分配/虚存/保护）、文件系统（存储/目录/权限）、设备管理（驱动/DMA）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (165, '以下哪些关于虚拟内存的描述是正确的？（多选）', 2, '操作系统', 3, 4.0, '[{\"key\": \"A\", \"value\": \"程序可以使用超过物理内存的地址空间\"}, {\"key\": \"B\", \"value\": \"通过缺页中断实现按需调页\"}, {\"key\": \"C\", \"value\": \"页面置换算法影响系统性能\"}, {\"key\": \"D\", \"value\": \"完全消除了对物理内存容量的限制\"}]', 'ABC', '虚拟内存：①地址空间可超物理内存；②缺页中断触发按需调页；③置换算法影响缺页率；④物理内存仍有限制（过多缺页→抖动/Thrashing）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (166, '线程拥有独立的堆内存空间。', 3, '操作系统', 1, 1.0, NULL, 'false', '同一进程的线程共享堆内存（全局变量、动态分配内存）；线程独有的只有栈、寄存器和程序计数器。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (167, 'LRU页面置换算法是理论上最优的置换算法。', 3, '操作系统', 2, 1.0, NULL, 'false', 'OPT（最优置换）才是理论最优（替换未来最久不用的页面）；LRU是对OPT的近似，实际可实现且性能好，但不是最优。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (168, '死锁可以通过资源有序分配法来预防。', 3, '操作系统', 2, 1.0, NULL, 'true', '资源有序分配法破坏循环等待条件：给所有资源编号，进程必须按编号从小到大请求资源，不能产生循环等待。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (169, '分页存储不会产生外部碎片，但会产生内部碎片。', 3, '操作系统', 1, 1.0, NULL, 'true', '分页：页大小固定，进程占用整数个页，最后一页可能未充满（内部碎片）；不会有外部碎片（段间空隙）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (170, '同一进程的多个线程可以同时在多个CPU核上并行执行。', 3, '操作系统', 2, 1.0, NULL, 'true', '多核CPU中，同一进程的多个内核级线程可以真正并行执行，充分利用多核性能；这是多线程的核心优势之一。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (171, '多级反馈队列调度算法是一种非抢占式算法。', 3, '操作系统', 3, 1.0, NULL, 'false', '多级反馈队列是抢占式调度：高优先级队列的进程可以抢占低优先级队列中正在运行的进程；Linux的CFS调度器借鉴了此思想。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (172, '信号量既可以用于互斥（mutual exclusion），也可以用于同步（synchronization）。', 3, '操作系统', 2, 1.0, NULL, 'true', '互斥信号量（初值1）：保证临界区互斥访问；同步信号量（初值0）：协调进程执行顺序（如生产者-消费者模型）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (173, '银行家算法能完全消除死锁的发生。', 3, '操作系统', 3, 1.0, NULL, 'false', '银行家算法是死锁避免算法，仅在允许的分配不导致不安全状态时才分配，能避免死锁；但会降低资源利用率，且需预知最大需求量。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (174, '进程切换时需要保存和恢复进程的上下文（Context）。', 3, '操作系统', 2, 1.0, NULL, 'true', '进程上下文包括：CPU寄存器（PC、PSW等）、内存映射（页表基址）、打开文件等；切换时保存至PCB，恢复时从PCB读取。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (175, '文件系统中，inode存储的是文件的实际内容。', 3, '操作系统', 1, 1.0, NULL, 'false', 'inode（索引节点）存储文件的元数据（大小、权限、时间戳、数据块指针等），不存储文件名和实际内容；目录存储文件名→inode映射。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (176, '操作系统的四大核心功能是：进程管理、______管理、______管理、______管理。', 4, '操作系统', 1, 3.0, NULL, '内存；文件系统；设备（I/O）', 'OS四大功能：进程（调度/同步/通信）、内存（分配/虚存）、文件（存储/目录）、设备（驱动/中断/DMA）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (177, '进程的三种基本状态是：就绪、______和______。', 4, '操作系统', 1, 3.0, NULL, '运行；阻塞', '进程状态转换：就绪→运行（调度）；运行→就绪（时间片到/抢占）；运行→阻塞（等待I/O/资源）；阻塞→就绪（I/O完成）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (178, '死锁的四个必要条件是：互斥条件、请求并保持条件、______条件和______条件。', 4, '操作系统', 2, 3.0, NULL, '不可剥夺；循环等待', '缺一不可：破坏任一条件即可预防死锁；实际中常通过资源有序分配（破循环等待）或银行家算法（避免死锁）。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (179, '分页存储中，逻辑地址由______和______两部分组成。', 4, '操作系统', 2, 4.0, NULL, '页号（P）；页内偏移（d）', '页表将页号映射到物理页框号f；物理地址=f×页大小+d；TLB（快表）缓存常用页表项，加速地址转换。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (180, '信号量PV操作中，P操作使信号量______，若信号量<0则进程______。', 4, '操作系统', 3, 4.0, NULL, '减1；阻塞（进入等待队列）', 'P（wait/down）：S-=1，若S<0则阻塞；V（signal/up）：S+=1，若S<=0则唤醒一个等待进程。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (181, '当进程访问的虚拟页面不在物理内存中时，会触发______中断，由OS进行______操作。', 4, '操作系统', 2, 3.0, NULL, '缺页；调页（页面置换）', '缺页中断处理：①OS选择被置换页面（脏页写回磁盘）；②将所需页面从磁盘调入内存；③更新页表；④重新执行触发缺页的指令。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (182, '在生产者-消费者问题中，使用信号量解决时，互斥信号量初值为______，资源信号量初值为______。', 4, '操作系统', 3, 4.0, NULL, '1；0（空缓冲区数量）', '生产者-消费者：mutex=1（互斥访问缓冲区）；empty=n（空槽数初值n）；full=0（满槽数）。P操作顺序很重要，先P资源再P互斥，否则可能死锁。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (183, '操作系统中，描述进程状态的数据结构叫______，简称______。', 4, '操作系统', 2, 3.0, NULL, '进程控制块；PCB', 'PCB（Process Control Block）：存储进程ID、状态、寄存器上下文、内存映射、打开文件、优先级等；是进程存在的唯一标志。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (184, '简述死锁产生的四个必要条件及预防方法。', 5, '操作系统', 2, 10.0, NULL, '死锁四个必要条件：\n1. 互斥条件：资源同时只能被一个进程使用\n2. 请求并保持条件：进程已持有资源，还请求新资源\n3. 不可剥夺条件：资源只能由持有者主动释放\n4. 循环等待条件：存在进程-资源的等待环路\n\n预防方法（破坏必要条件）：\n1. 破坏互斥：将独占资源改为共享资源（如只读文件）\n2. 破坏请求并保持：进程一次性申请所有资源（资源利用率低）\n3. 破坏不可剥夺：允许强制剥夺资源（适合CPU、内存等可恢复资源）\n4. 破坏循环等待：资源有序分配法，进程按固定顺序申请资源\n\n死锁避免：银行家算法（检查安全状态）\n死锁检测+恢复：定期检测，发现后杀死进程或资源剥夺', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (185, '比较进程和线程的区别，并说明多线程编程的优缺点。', 5, '操作系统', 2, 10.0, NULL, '进程 vs 线程：\n| 特性 | 进程 | 线程 |\n|------|------|------|\n| 定义 | 程序的一次执行实例 | 进程内的执行流 |\n| 资源 | 独立地址空间、文件等 | 共享进程资源 |\n| 调度 | OS调度单位（重型） | CPU调度单位（轻型） |\n| 切换开销 | 大（需切换内存映射） | 小（共享内存，无需切换） |\n| 通信 | 需IPC机制（管道/共享内存等） | 直接读写共享内存（需同步） |\n| 独立性 | 崩溃不影响其他进程 | 崩溃可能影响整个进程 |\n\n多线程优点：\n- 并发执行，利用多核CPU\n- 线程切换开销小，响应速度快\n- 共享数据方便，无需IPC\n\n多线程缺点：\n- 线程安全问题（竞态条件、死锁）\n- 调试困难（非确定性行为）\n- 一个线程崩溃可能影响整个进程', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (186, '简述虚拟内存的工作原理及缺页中断的处理过程。', 5, '操作系统', 3, 10.0, NULL, '虚拟内存工作原理：\n- 每个进程拥有独立的虚拟地址空间（远超物理内存）\n- 实际只有当前需要的页面装入物理内存（工作集）\n- 通过页表完成虚拟地址→物理地址的映射\n- MMU（内存管理单元）硬件加速地址转换\n\n缺页中断处理过程：\n1. CPU访问虚拟地址，MMU查页表发现该页不在内存（Present位=0）\n2. 硬件触发缺页中断，CPU切换到内核态\n3. OS检查虚拟地址合法性（是否超出进程地址空间）\n4. 若物理内存有空闲页框：直接将磁盘页调入\n5. 若无空闲页框：按置换算法（LRU等）选择被置换页\n   - 若被置换页是脏页（修改过），先写回磁盘\n6. 将所需页面从磁盘（swap分区）读入物理内存\n7. 更新页表项（物理页框号、Present位=1）\n8. 恢复触发缺页的进程，重新执行引发中断的指令', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (187, '比较常见的进程调度算法及其优缺点。', 5, '操作系统', 2, 10.0, NULL, '常见调度算法：\n\n1. FCFS（先来先服务）：\n   - 优：实现简单，公平（时间维度）\n   - 缺：平均等待时间长（护航效应），对短作业不友好\n\n2. SJF（最短作业优先）：\n   - 优：平均等待时间最短（非抢占版）\n   - 缺：需预知执行时间，长作业可能饥饿\n\n3. 优先级调度：\n   - 优：重要进程优先执行\n   - 缺：低优先级进程饥饿（解决：老化Aging机制）\n\n4. 时间片轮转（RR）：\n   - 优：响应时间短，公平，适合分时系统\n   - 缺：时间片太短则切换开销大，太长退化为FCFS\n\n5. 多级反馈队列：\n   - 多个队列，优先级不同，时间片不同\n   - 综合RR和优先级优点，是Linux等OS实际使用的策略', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (188, '简述分页和分段存储管理的区别。', 5, '操作系统', 3, 12.0, NULL, '分页存储管理：\n- 划分：将物理内存和逻辑地址空间均按固定大小划分（页/页框）\n- 地址：页号+页内偏移\n- 碎片：有内部碎片（最后一页未充满），无外部碎片\n- 目的：解决外部碎片，实现虚拟内存\n- 用户感知：透明，程序无需关心分页\n\n分段存储管理：\n- 划分：按程序逻辑结构划分（代码段、数据段、栈段），段大小不固定\n- 地址：段号+段内偏移\n- 碎片：有外部碎片（段间空隙），无内部碎片\n- 目的：满足程序员的逻辑分段需求，便于共享和保护\n- 用户感知：程序员可以感知段\n\n段页式存储：\n- 结合两者：先分段，再对每段分页\n- 优点：逻辑分段（共享/保护）+ 物理分页（解决外部碎片）\n- 地址：段号+段内页号+页内偏移（三次内存访问，需TLB加速）', NULL, 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-28 16:24:03', '2026-03-28 16:24:03');
INSERT INTO `question` VALUES (189, '在Java中，以下关于ArrayList和LinkedList的描述，哪一项是正确的？', 1, 'Java程序设计', 2, 5.0, '[{\"key\": \"A\", \"value\": \"ArrayList基于动态数组实现，插入和删除元素的时间复杂度均为O(1)\"}, {\"key\": \"B\", \"value\": \"LinkedList基于双向链表实现，随机访问元素的时间复杂度为O(1)\"}, {\"key\": \"C\", \"value\": \"ArrayList在末尾添加元素通常为O(1)均摊时间，而LinkedList在任意位置插入元素为O(1)（给定节点引用时）\"}, {\"key\": \"D\", \"value\": \"LinkedList的内存占用比ArrayList小，因为不需要存储容量字段\"}]', 'C', 'ArrayList底层是动态数组，末尾添加元素平均时间复杂度为O(1)，但中间插入/删除为O(n)；LinkedList是双向链表，给定节点引用时插入/删除为O(1)，但随机访问（get(index)）需遍历，时间复杂度为O(n)；LinkedList每个节点需额外存储前后指针，内存开销更大；ArrayList需维护elementData数组及size、capacity等字段。因此只有C项准确：LinkedList在已知节点引用时插入为O(1)，且ArrayList末尾add是O(1)均摊。', 2, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-29 12:43:22', '2026-03-29 12:43:22');
INSERT INTO `question` VALUES (190, '执行以下代码后，list2的最终内容是什么？\\nList<String> list1 = new ArrayList<>(Arrays.asList(\"a\", \"b\", \"c\"));\\nList<String> list2 = list1.subList(0, 2);\\nlist2.add(\"x\");', 1, 'Java程序设计', 2, 5.0, '[{\"key\": \"A\", \"value\": \"[\\\"a\\\", \\\"b\\\"]\"}, {\"key\": \"B\", \"value\": \"[\\\"a\\\", \\\"b\\\", \\\"x\\\"]\"}, {\"key\": \"C\", \"value\": \"[\\\"a\\\", \\\"b\\\", \\\"c\\\", \\\"x\\\"]\"}, {\"key\": \"D\", \"value\": \"运行时抛出UnsupportedOperationException\"}]', 'D', 'subList()返回的是原列表的视图（View），其add()、remove()等结构性修改操作会抛出UnsupportedOperationException（除非底层列表本身支持，但ArrayList的subList不支持add）。此处list2.add(\"x\")会触发该异常，程序在运行时抛出UnsupportedOperationException。因此正确答案为D。', 2, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-03-29 12:43:22', '2026-03-29 12:43:22');
INSERT INTO `question` VALUES (191, '下列代码中，哪一项能正确地将一个ArrayList<String>安全地转换为不可修改的列表（即任何修改操作均抛出UnsupportedOperationException）？', 1, 'Java程序设计', 2, 5.0, '[{\"key\": \"A\", \"value\": \"Collections.unmodifiableList(new ArrayList<>(Arrays.asList(\\\"x\\\", \\\"y\\\")))\"}, {\"key\": \"B\", \"value\": \"new ArrayList<>(Arrays.asList(\\\"x\\\", \\\"y\\\")).unmodifiable()\"}, {\"key\": \"C\", \"value\": \"List.of(\\\"x\\\", \\\"y\\\")\"}, {\"key\": \"D\", \"value\": \"Collections.synchronizedList(new ArrayList<>(Arrays.asList(\\\"x\\\", \\\"y\\\")))\"}]', 'A', 'Collections.unmodifiableList()返回一个不可修改的包装视图，对返回列表的任何修改操作（如add、set、clear）都会抛出UnsupportedOperationException；选项B错误，ArrayList没有unmodifiable()实例方法；选项C中List.of()返回的是不可修改列表，但它是Java 9引入的immutable factory方法，语义正确，但注意List.of()创建的列表在null元素上更严格（不允许null），而题目未限定元素是否为null；然而题干要求‘将一个ArrayList<String>安全地转换’，强调‘转换已有ArrayList’的过程，List.of()是新建而非转换；选项D返回的是线程安全但可修改的列表。综合来看，A最符合‘转换已有ArrayList为不可修改列表’的要求，且语义和行为完全正确。', 2, NULL, 2, 0, NULL, 1, 2, '2026-04-09 17:13:17', 'test', 0, '2026-03-29 12:43:22', '2026-03-29 12:43:22');
INSERT INTO `question` VALUES (192, '数据库设计中，以下哪个范式要求消除非主属性对候选键的部分函数依赖？', 1, '数据库原理', 2, 3.0, '[{\"key\": \"A\", \"value\": \"第一范式（1NF）\"}, {\"key\": \"B\", \"value\": \"第二范式（2NF）\"}, {\"key\": \"C\", \"value\": \"第三范式（3NF）\"}, {\"key\": \"D\", \"value\": \"BCNF\"}]', 'B', '第二范式要求在满足1NF的基础上，消除非主属性对候选键的部分函数依赖，常用于拆分联合主键表。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-04-09 18:10:00', '2026-04-09 18:10:00');
INSERT INTO `question` VALUES (193, '在SQL中，用于返回两个表中满足连接条件的匹配行，且只返回匹配结果的连接方式是？', 1, '数据库原理', 1, 3.0, '[{\"key\": \"A\", \"value\": \"LEFT JOIN\"}, {\"key\": \"B\", \"value\": \"RIGHT JOIN\"}, {\"key\": \"C\", \"value\": \"INNER JOIN\"}, {\"key\": \"D\", \"value\": \"FULL JOIN\"}]', 'C', 'INNER JOIN只返回两张表中满足连接条件的记录；LEFT/RIGHT JOIN会保留某一侧未匹配行。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-04-09 18:10:00', '2026-04-09 18:10:00');
INSERT INTO `question` VALUES (194, 'MySQL中，InnoDB索引底层主要采用的数据结构是？', 1, '数据库原理', 2, 3.0, '[{\"key\": \"A\", \"value\": \"哈希表\"}, {\"key\": \"B\", \"value\": \"B+树\"}, {\"key\": \"C\", \"value\": \"红黑树\"}, {\"key\": \"D\", \"value\": \"跳表\"}]', 'B', 'InnoDB的聚簇索引和大多数二级索引底层都基于B+树实现，适合范围查询与磁盘存储。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-04-09 18:10:00', '2026-04-09 18:10:00');
INSERT INTO `question` VALUES (195, '事务的ACID特性包括？（多选）', 2, '数据库原理', 2, 4.0, '[{\"key\": \"A\", \"value\": \"原子性\"}, {\"key\": \"B\", \"value\": \"一致性\"}, {\"key\": \"C\", \"value\": \"隔离性\"}, {\"key\": \"D\", \"value\": \"持久性\"}]', 'ABCD', '事务四大特性：Atomicity、Consistency、Isolation、Durability，是数据库事务的基础。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-04-09 18:10:00', '2026-04-09 18:10:00');
INSERT INTO `question` VALUES (196, '建立普通索引一定能够显著提升所有查询语句的性能。', 3, '数据库原理', 2, 1.0, NULL, 'false', '索引并非越多越好。低选择性字段、频繁更新场景或未命中索引条件的查询，索引可能无明显收益甚至带来写入开销。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-04-09 18:10:00', '2026-04-09 18:10:00');
INSERT INTO `question` VALUES (197, '简述聚簇索引和非聚簇索引的区别。', 5, '数据库原理', 3, 10.0, NULL, '聚簇索引：\\n- 数据行本身按索引键顺序存储\\n- 一张表通常只能有一个聚簇索引\\n- InnoDB主键索引通常是聚簇索引\\n\\n非聚簇索引：\\n- 索引结构与数据行分离存储\\n- 叶子节点保存主键或行地址，再通过回表定位数据\\n- 一张表可以有多个非聚簇索引\\n\\n核心区别：聚簇索引决定数据物理组织方式，非聚簇索引是附加的查询加速结构。', '从物理存储方式、叶子节点内容和回表成本三个角度比较聚簇索引与非聚簇索引，是理解MySQL索引设计的基础。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-04-09 18:10:00', '2026-04-09 18:10:00');
INSERT INTO `question` VALUES (198, 'Python中，以下关于list和tuple的描述正确的是？', 1, 'Python程序设计', 1, 3.0, '[{\"key\": \"A\", \"value\": \"list不可变，tuple可变\"}, {\"key\": \"B\", \"value\": \"list可变，tuple不可变\"}, {\"key\": \"C\", \"value\": \"两者都不可变\"}, {\"key\": \"D\", \"value\": \"两者都只能存储相同类型元素\"}]', 'B', 'list是可变序列，支持append、pop等修改操作；tuple是不可变序列，适合作为只读数据结构或字典键。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-04-09 18:10:00', '2026-04-09 18:10:00');
INSERT INTO `question` VALUES (199, 'Python中字典（dict）按键查找元素的平均时间复杂度是？', 1, 'Python程序设计', 1, 3.0, '[{\"key\": \"A\", \"value\": \"O(n)\"}, {\"key\": \"B\", \"value\": \"O(log n)\"}, {\"key\": \"C\", \"value\": \"O(1)\"}, {\"key\": \"D\", \"value\": \"O(n log n)\"}]', 'C', 'Python dict基于哈希表实现，平均情况下按键查找、插入、删除的时间复杂度都是O(1)。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-04-09 18:10:00', '2026-04-09 21:41:45');
INSERT INTO `question` VALUES (200, 'Python中定义函数使用的关键字是______。', 4, 'Python程序设计', 1, 3.0, NULL, 'def', 'Python使用def关键字定义函数，例如：def add(a, b): return a + b。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-04-09 18:10:00', '2026-04-09 18:10:00');
INSERT INTO `question` VALUES (201, 'Python支持多继承。', 3, 'Python程序设计', 1, 1.0, NULL, 'true', 'Python类支持多继承，一个子类可以同时继承多个父类，但应注意MRO方法解析顺序。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-04-09 18:10:00', '2026-04-09 18:10:00');
INSERT INTO `question` VALUES (202, 'Python类中，构造方法名称通常为______。', 4, 'Python程序设计', 1, 3.0, NULL, '__init__', '__init__是Python实例初始化方法，创建对象后会自动调用，用于初始化实例属性。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-04-09 18:10:00', '2026-04-09 18:10:00');
INSERT INTO `question` VALUES (203, '简述Python生成器（generator）的特点及典型使用场景。', 5, 'Python程序设计', 2, 10.0, NULL, '生成器的特点：\\n- 使用yield逐个产生数据，按需计算\\n- 不会一次性把所有结果加载到内存，节省空间\\n- 可用于惰性求值和流式处理\\n\\n典型场景：\\n- 处理大文件逐行读取\\n- 构建数据流管道\\n- 实现斐波那契数列等按需生成序列\\n- 与for循环配合进行高效迭代\\n\\n核心优势：用时间换空间，适合大规模数据处理。', '生成器适合大数据量、惰性求值和流式处理场景，是Python中非常重要的性能优化手段。', 1, NULL, 2, 0, NULL, 1, NULL, NULL, NULL, 0, '2026-04-09 18:10:00', '2026-04-09 18:10:00');
INSERT INTO `question` VALUES (204, '在Java中，以下哪个接口是有序且允许重复元素的集合？', 1, 'Java程序设计', 1, 5.0, '[{\"key\": \"A\", \"value\": \"A. Set\"}, {\"key\": \"B\", \"value\": \"B. List\"}, {\"key\": \"C\", \"value\": \"C. Map\"}, {\"key\": \"D\", \"value\": \"D. Queue\"}]', 'B', 'List接口继承自Collection，是有序（按插入顺序）且允许重复元素的集合；Set不允许重复，Map存储键值对，Queue主要用于队列操作，不强调元素唯一性或严格有序性。', 2, NULL, 2, 0, NULL, 1, 2, '2026-04-09 22:00:59', NULL, 0, '2026-04-09 21:52:00', '2026-04-09 22:02:20');
INSERT INTO `question` VALUES (205, '下列Java类中，哪一个实现了List接口且底层基于动态数组？', 1, 'Java程序设计', 1, 5.0, '[{\"key\": \"A\", \"value\": \"A. LinkedList\"}, {\"key\": \"B\", \"value\": \"B. HashSet\"}, {\"key\": \"C\", \"value\": \"C. ArrayList\"}, {\"key\": \"D\", \"value\": \"D. TreeMap\"}]', 'C', 'ArrayList是List接口的常用实现类，底层使用动态数组；LinkedList也实现List，但底层是双向链表；HashSet实现Set接口，TreeMap实现Map接口。', 2, NULL, 2, 0, NULL, 1, 2, '2026-04-09 22:00:58', NULL, 0, '2026-04-09 21:52:00', '2026-04-09 22:01:18');
INSERT INTO `question` VALUES (206, '执行以下代码后，list的大小是多少？\\nList<String> list = new ArrayList<>();\\nlist.add(\"Java\");\\nlist.add(\"Python\");\\nlist.add(0, \"C++\");', 1, 'Java程序设计', 1, 5.0, '[{\"key\": \"A\", \"value\": \"A. 2\"}, {\"key\": \"B\", \"value\": \"B. 3\"}, {\"key\": \"C\", \"value\": \"C. 4\"}, {\"key\": \"D\", \"value\": \"D. 运行时异常\"}]', 'B', '代码共调用add()三次：前两次在末尾添加\'Java\'和\'Python\'（size=2），第三次在索引0处插入\'C++\'（size=3）。ArrayList支持在指定位置插入，不会抛出异常。', 2, NULL, 2, 0, NULL, 1, 2, '2026-04-09 22:00:56', NULL, 0, '2026-04-09 21:52:00', '2026-04-09 22:01:11');

-- ----------------------------
-- Table structure for question_knowledge_point
-- ----------------------------
DROP TABLE IF EXISTS `question_knowledge_point`;
CREATE TABLE `question_knowledge_point`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `question_id` bigint NOT NULL COMMENT '题目ID',
  `knowledge_point_id` bigint NOT NULL COMMENT '知识点ID',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_q_k`(`question_id` ASC, `knowledge_point_id` ASC) USING BTREE,
  INDEX `idx_knowledge_id`(`knowledge_point_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 208 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '题目知识点关联表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question_knowledge_point
-- ----------------------------
INSERT INTO `question_knowledge_point` VALUES (1, 1, 7);
INSERT INTO `question_knowledge_point` VALUES (2, 2, 7);
INSERT INTO `question_knowledge_point` VALUES (3, 3, 7);
INSERT INTO `question_knowledge_point` VALUES (4, 4, 8);
INSERT INTO `question_knowledge_point` VALUES (5, 5, 8);
INSERT INTO `question_knowledge_point` VALUES (6, 6, 8);
INSERT INTO `question_knowledge_point` VALUES (7, 7, 9);
INSERT INTO `question_knowledge_point` VALUES (8, 8, 9);
INSERT INTO `question_knowledge_point` VALUES (9, 9, 9);
INSERT INTO `question_knowledge_point` VALUES (10, 10, 10);
INSERT INTO `question_knowledge_point` VALUES (11, 11, 8);
INSERT INTO `question_knowledge_point` VALUES (12, 12, 12);
INSERT INTO `question_knowledge_point` VALUES (13, 13, 12);
INSERT INTO `question_knowledge_point` VALUES (14, 14, 7);
INSERT INTO `question_knowledge_point` VALUES (15, 15, 11);
INSERT INTO `question_knowledge_point` VALUES (16, 16, 7);
INSERT INTO `question_knowledge_point` VALUES (17, 17, 8);
INSERT INTO `question_knowledge_point` VALUES (18, 18, 9);
INSERT INTO `question_knowledge_point` VALUES (19, 19, 8);
INSERT INTO `question_knowledge_point` VALUES (20, 20, 12);
INSERT INTO `question_knowledge_point` VALUES (21, 21, 9);
INSERT INTO `question_knowledge_point` VALUES (22, 22, 11);
INSERT INTO `question_knowledge_point` VALUES (23, 23, 9);
INSERT INTO `question_knowledge_point` VALUES (24, 24, 10);
INSERT INTO `question_knowledge_point` VALUES (25, 25, 7);
INSERT INTO `question_knowledge_point` VALUES (26, 26, 8);
INSERT INTO `question_knowledge_point` VALUES (27, 27, 8);
INSERT INTO `question_knowledge_point` VALUES (28, 28, 12);
INSERT INTO `question_knowledge_point` VALUES (29, 29, 8);
INSERT INTO `question_knowledge_point` VALUES (30, 30, 9);
INSERT INTO `question_knowledge_point` VALUES (31, 31, 10);
INSERT INTO `question_knowledge_point` VALUES (32, 32, 9);
INSERT INTO `question_knowledge_point` VALUES (33, 33, 8);
INSERT INTO `question_knowledge_point` VALUES (34, 34, 11);
INSERT INTO `question_knowledge_point` VALUES (35, 35, 7);
INSERT INTO `question_knowledge_point` VALUES (36, 36, 7);
INSERT INTO `question_knowledge_point` VALUES (37, 37, 9);
INSERT INTO `question_knowledge_point` VALUES (38, 38, 9);
INSERT INTO `question_knowledge_point` VALUES (39, 39, 9);
INSERT INTO `question_knowledge_point` VALUES (40, 40, 11);
INSERT INTO `question_knowledge_point` VALUES (41, 41, 8);
INSERT INTO `question_knowledge_point` VALUES (42, 42, 11);
INSERT INTO `question_knowledge_point` VALUES (43, 43, 8);
INSERT INTO `question_knowledge_point` VALUES (44, 44, 9);
INSERT INTO `question_knowledge_point` VALUES (45, 45, 12);
INSERT INTO `question_knowledge_point` VALUES (46, 46, 12);
INSERT INTO `question_knowledge_point` VALUES (47, 47, 12);
INSERT INTO `question_knowledge_point` VALUES (48, 48, 14);
INSERT INTO `question_knowledge_point` VALUES (49, 49, 14);
INSERT INTO `question_knowledge_point` VALUES (50, 50, 13);
INSERT INTO `question_knowledge_point` VALUES (51, 51, 15);
INSERT INTO `question_knowledge_point` VALUES (52, 52, 15);
INSERT INTO `question_knowledge_point` VALUES (53, 53, 16);
INSERT INTO `question_knowledge_point` VALUES (54, 54, 18);
INSERT INTO `question_knowledge_point` VALUES (55, 55, 15);
INSERT INTO `question_knowledge_point` VALUES (56, 56, 17);
INSERT INTO `question_knowledge_point` VALUES (57, 57, 13);
INSERT INTO `question_knowledge_point` VALUES (58, 58, 16);
INSERT INTO `question_knowledge_point` VALUES (59, 59, 18);
INSERT INTO `question_knowledge_point` VALUES (60, 60, 16);
INSERT INTO `question_knowledge_point` VALUES (61, 61, 17);
INSERT INTO `question_knowledge_point` VALUES (62, 62, 18);
INSERT INTO `question_knowledge_point` VALUES (63, 63, 17);
INSERT INTO `question_knowledge_point` VALUES (64, 64, 16);
INSERT INTO `question_knowledge_point` VALUES (65, 65, 15);
INSERT INTO `question_knowledge_point` VALUES (66, 66, 13);
INSERT INTO `question_knowledge_point` VALUES (67, 67, 17);
INSERT INTO `question_knowledge_point` VALUES (68, 68, 15);
INSERT INTO `question_knowledge_point` VALUES (69, 69, 14);
INSERT INTO `question_knowledge_point` VALUES (70, 70, 17);
INSERT INTO `question_knowledge_point` VALUES (71, 71, 16);
INSERT INTO `question_knowledge_point` VALUES (72, 72, 14);
INSERT INTO `question_knowledge_point` VALUES (73, 73, 15);
INSERT INTO `question_knowledge_point` VALUES (74, 74, 18);
INSERT INTO `question_knowledge_point` VALUES (75, 75, 15);
INSERT INTO `question_knowledge_point` VALUES (76, 76, 16);
INSERT INTO `question_knowledge_point` VALUES (77, 77, 13);
INSERT INTO `question_knowledge_point` VALUES (78, 78, 16);
INSERT INTO `question_knowledge_point` VALUES (79, 79, 17);
INSERT INTO `question_knowledge_point` VALUES (80, 80, 15);
INSERT INTO `question_knowledge_point` VALUES (81, 81, 16);
INSERT INTO `question_knowledge_point` VALUES (82, 82, 13);
INSERT INTO `question_knowledge_point` VALUES (83, 83, 15);
INSERT INTO `question_knowledge_point` VALUES (84, 84, 16);
INSERT INTO `question_knowledge_point` VALUES (85, 85, 15);
INSERT INTO `question_knowledge_point` VALUES (86, 86, 17);
INSERT INTO `question_knowledge_point` VALUES (87, 87, 15);
INSERT INTO `question_knowledge_point` VALUES (88, 88, 14);
INSERT INTO `question_knowledge_point` VALUES (89, 89, 15);
INSERT INTO `question_knowledge_point` VALUES (90, 90, 14);
INSERT INTO `question_knowledge_point` VALUES (91, 91, 16);
INSERT INTO `question_knowledge_point` VALUES (92, 92, 15);
INSERT INTO `question_knowledge_point` VALUES (93, 93, 17);
INSERT INTO `question_knowledge_point` VALUES (94, 94, 16);
INSERT INTO `question_knowledge_point` VALUES (95, 95, 19);
INSERT INTO `question_knowledge_point` VALUES (96, 96, 19);
INSERT INTO `question_knowledge_point` VALUES (97, 97, 22);
INSERT INTO `question_knowledge_point` VALUES (98, 98, 20);
INSERT INTO `question_knowledge_point` VALUES (99, 99, 24);
INSERT INTO `question_knowledge_point` VALUES (100, 100, 23);
INSERT INTO `question_knowledge_point` VALUES (101, 101, 19);
INSERT INTO `question_knowledge_point` VALUES (102, 102, 20);
INSERT INTO `question_knowledge_point` VALUES (103, 103, 22);
INSERT INTO `question_knowledge_point` VALUES (104, 104, 23);
INSERT INTO `question_knowledge_point` VALUES (105, 105, 21);
INSERT INTO `question_knowledge_point` VALUES (106, 106, 21);
INSERT INTO `question_knowledge_point` VALUES (107, 107, 21);
INSERT INTO `question_knowledge_point` VALUES (108, 108, 22);
INSERT INTO `question_knowledge_point` VALUES (109, 109, 24);
INSERT INTO `question_knowledge_point` VALUES (110, 110, 20);
INSERT INTO `question_knowledge_point` VALUES (111, 111, 21);
INSERT INTO `question_knowledge_point` VALUES (112, 112, 19);
INSERT INTO `question_knowledge_point` VALUES (113, 113, 23);
INSERT INTO `question_knowledge_point` VALUES (114, 114, 22);
INSERT INTO `question_knowledge_point` VALUES (115, 115, 21);
INSERT INTO `question_knowledge_point` VALUES (116, 116, 19);
INSERT INTO `question_knowledge_point` VALUES (117, 117, 23);
INSERT INTO `question_knowledge_point` VALUES (118, 118, 22);
INSERT INTO `question_knowledge_point` VALUES (119, 119, 21);
INSERT INTO `question_knowledge_point` VALUES (120, 120, 22);
INSERT INTO `question_knowledge_point` VALUES (121, 121, 21);
INSERT INTO `question_knowledge_point` VALUES (122, 122, 20);
INSERT INTO `question_knowledge_point` VALUES (123, 123, 24);
INSERT INTO `question_knowledge_point` VALUES (124, 124, 23);
INSERT INTO `question_knowledge_point` VALUES (125, 125, 22);
INSERT INTO `question_knowledge_point` VALUES (126, 126, 20);
INSERT INTO `question_knowledge_point` VALUES (127, 127, 23);
INSERT INTO `question_knowledge_point` VALUES (128, 128, 23);
INSERT INTO `question_knowledge_point` VALUES (129, 129, 20);
INSERT INTO `question_knowledge_point` VALUES (130, 130, 22);
INSERT INTO `question_knowledge_point` VALUES (131, 131, 23);
INSERT INTO `question_knowledge_point` VALUES (132, 132, 20);
INSERT INTO `question_knowledge_point` VALUES (133, 133, 24);
INSERT INTO `question_knowledge_point` VALUES (134, 134, 21);
INSERT INTO `question_knowledge_point` VALUES (135, 135, 22);
INSERT INTO `question_knowledge_point` VALUES (136, 136, 19);
INSERT INTO `question_knowledge_point` VALUES (137, 137, 20);
INSERT INTO `question_knowledge_point` VALUES (138, 138, 21);
INSERT INTO `question_knowledge_point` VALUES (139, 139, 22);
INSERT INTO `question_knowledge_point` VALUES (140, 140, 24);
INSERT INTO `question_knowledge_point` VALUES (141, 141, 21);
INSERT INTO `question_knowledge_point` VALUES (142, 142, 25);
INSERT INTO `question_knowledge_point` VALUES (143, 143, 30);
INSERT INTO `question_knowledge_point` VALUES (144, 144, 26);
INSERT INTO `question_knowledge_point` VALUES (145, 145, 27);
INSERT INTO `question_knowledge_point` VALUES (146, 146, 25);
INSERT INTO `question_knowledge_point` VALUES (147, 147, 25);
INSERT INTO `question_knowledge_point` VALUES (148, 148, 27);
INSERT INTO `question_knowledge_point` VALUES (149, 149, 26);
INSERT INTO `question_knowledge_point` VALUES (150, 150, 27);
INSERT INTO `question_knowledge_point` VALUES (151, 151, 25);
INSERT INTO `question_knowledge_point` VALUES (152, 152, 28);
INSERT INTO `question_knowledge_point` VALUES (153, 153, 29);
INSERT INTO `question_knowledge_point` VALUES (154, 154, 26);
INSERT INTO `question_knowledge_point` VALUES (155, 155, 25);
INSERT INTO `question_knowledge_point` VALUES (156, 156, 27);
INSERT INTO `question_knowledge_point` VALUES (157, 157, 26);
INSERT INTO `question_knowledge_point` VALUES (158, 158, 28);
INSERT INTO `question_knowledge_point` VALUES (159, 159, 29);
INSERT INTO `question_knowledge_point` VALUES (160, 160, 27);
INSERT INTO `question_knowledge_point` VALUES (161, 161, 25);
INSERT INTO `question_knowledge_point` VALUES (162, 162, 29);
INSERT INTO `question_knowledge_point` VALUES (163, 163, 30);
INSERT INTO `question_knowledge_point` VALUES (164, 164, 28);
INSERT INTO `question_knowledge_point` VALUES (165, 165, 27);
INSERT INTO `question_knowledge_point` VALUES (166, 166, 25);
INSERT INTO `question_knowledge_point` VALUES (167, 167, 27);
INSERT INTO `question_knowledge_point` VALUES (168, 168, 30);
INSERT INTO `question_knowledge_point` VALUES (169, 169, 27);
INSERT INTO `question_knowledge_point` VALUES (170, 170, 25);
INSERT INTO `question_knowledge_point` VALUES (171, 171, 26);
INSERT INTO `question_knowledge_point` VALUES (172, 172, 29);
INSERT INTO `question_knowledge_point` VALUES (173, 173, 30);
INSERT INTO `question_knowledge_point` VALUES (174, 174, 25);
INSERT INTO `question_knowledge_point` VALUES (175, 175, 28);
INSERT INTO `question_knowledge_point` VALUES (176, 176, 27);
INSERT INTO `question_knowledge_point` VALUES (177, 177, 25);
INSERT INTO `question_knowledge_point` VALUES (178, 178, 30);
INSERT INTO `question_knowledge_point` VALUES (179, 179, 27);
INSERT INTO `question_knowledge_point` VALUES (180, 180, 29);
INSERT INTO `question_knowledge_point` VALUES (181, 181, 27);
INSERT INTO `question_knowledge_point` VALUES (182, 182, 29);
INSERT INTO `question_knowledge_point` VALUES (183, 183, 25);
INSERT INTO `question_knowledge_point` VALUES (184, 184, 30);
INSERT INTO `question_knowledge_point` VALUES (185, 185, 25);
INSERT INTO `question_knowledge_point` VALUES (186, 186, 27);
INSERT INTO `question_knowledge_point` VALUES (187, 187, 26);
INSERT INTO `question_knowledge_point` VALUES (188, 188, 27);
INSERT INTO `question_knowledge_point` VALUES (189, 189, 9);
INSERT INTO `question_knowledge_point` VALUES (190, 190, 9);
INSERT INTO `question_knowledge_point` VALUES (191, 191, 9);
INSERT INTO `question_knowledge_point` VALUES (192, 192, 31);
INSERT INTO `question_knowledge_point` VALUES (193, 193, 32);
INSERT INTO `question_knowledge_point` VALUES (194, 194, 33);
INSERT INTO `question_knowledge_point` VALUES (195, 195, 33);
INSERT INTO `question_knowledge_point` VALUES (196, 196, 33);
INSERT INTO `question_knowledge_point` VALUES (197, 197, 33);
INSERT INTO `question_knowledge_point` VALUES (198, 198, 35);
INSERT INTO `question_knowledge_point` VALUES (204, 199, 35);
INSERT INTO `question_knowledge_point` VALUES (200, 200, 34);
INSERT INTO `question_knowledge_point` VALUES (201, 201, 36);
INSERT INTO `question_knowledge_point` VALUES (202, 202, 36);
INSERT INTO `question_knowledge_point` VALUES (203, 203, 35);
INSERT INTO `question_knowledge_point` VALUES (207, 204, 9);
INSERT INTO `question_knowledge_point` VALUES (206, 205, 9);
INSERT INTO `question_knowledge_point` VALUES (205, 206, 9);

-- ----------------------------
-- Table structure for sys_operation_log
-- ----------------------------
DROP TABLE IF EXISTS `sys_operation_log`;
CREATE TABLE `sys_operation_log`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NULL DEFAULT NULL COMMENT '操作用户ID',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '用户名',
  `operation` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '操作描述',
  `method` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '请求方法',
  `params` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '请求参数',
  `ip` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT 'IP地址',
  `cost_time` bigint NULL DEFAULT NULL COMMENT '耗时(ms)',
  `status` tinyint NULL DEFAULT 1 COMMENT '状态 1-成功 0-失败',
  `error_msg` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '错误信息',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_create_time`(`create_time` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '系统操作日志' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_operation_log
-- ----------------------------

-- ----------------------------
-- Table structure for sys_user
-- ----------------------------
DROP TABLE IF EXISTS `sys_user`;
CREATE TABLE `sys_user`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '用户名',
  `password` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '密码(BCrypt)',
  `real_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '真实姓名',
  `email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '邮箱',
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '手机号',
  `avatar` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '头像URL',
  `gender` tinyint NULL DEFAULT 0 COMMENT '性别 0-未知 1-男 2-女',
  `role` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'STUDENT' COMMENT '角色: ADMIN/TEACHER/STUDENT',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态 0-禁用 1-正常',
  `last_login` datetime NULL DEFAULT NULL COMMENT '最后登录时间',
  `deleted` tinyint NOT NULL DEFAULT 0 COMMENT '逻辑删除 0-正常 1-删除',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `username`(`username` ASC) USING BTREE,
  INDEX `idx_username`(`username` ASC) USING BTREE,
  INDEX `idx_role`(`role` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 16 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '系统用户表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_user
-- ----------------------------
INSERT INTO `sys_user` VALUES (1, 'admin', '$2a$10$og0lP8a4aS1Cb.uT1D1nkOT9Py3pzKrF9i9XFa68X76ZCDX1rB0i2', '系统管理员', NULL, NULL, NULL, 0, 'ADMIN', 1, '2026-04-09 23:31:57', 0, '2026-03-24 19:32:47', '2026-04-09 23:31:57');
INSERT INTO `sys_user` VALUES (2, 'teacher01', '$2a$10$og0lP8a4aS1Cb.uT1D1nkOT9Py3pzKrF9i9XFa68X76ZCDX1rB0i2', '张老师', 'teacher01@example.com', NULL, NULL, 0, 'TEACHER', 1, '2026-04-10 00:05:55', 0, '2026-03-24 19:32:47', '2026-04-10 00:05:55');
INSERT INTO `sys_user` VALUES (3, 'student01', '$2a$10$og0lP8a4aS1Cb.uT1D1nkOT9Py3pzKrF9i9XFa68X76ZCDX1rB0i2', '李同学', 'student01@example.com', '19812458874', '', 0, 'STUDENT', 1, '2026-04-10 00:04:43', 0, '2026-03-24 19:32:47', '2026-04-10 00:04:43');
INSERT INTO `sys_user` VALUES (4, 'simon', '$2a$10$og0lP8a4aS1Cb.uT1D1nkOT9Py3pzKrF9i9XFa68X76ZCDX1rB0i2', 'ssss', 'suzhiyang99@gmail.com', NULL, NULL, 0, 'STUDENT', 1, '2026-03-25 19:47:19', 0, '2026-03-25 19:47:09', '2026-03-28 12:33:54');
INSERT INTO `sys_user` VALUES (5, 'simon2', '$2a$10$og0lP8a4aS1Cb.uT1D1nkOT9Py3pzKrF9i9XFa68X76ZCDX1rB0i2', 'suz', NULL, NULL, NULL, 0, 'STUDENT', 1, '2026-03-28 12:32:21', 0, '2026-03-28 12:32:14', '2026-03-28 12:32:21');
INSERT INTO `sys_user` VALUES (6, 'student02', '$2a$10$og0lP8a4aS1Cb.uT1D1nkOT9Py3pzKrF9i9XFa68X76ZCDX1rB0i2', '王晨', 'student02@example.com', NULL, NULL, 1, 'STUDENT', 1, NULL, 0, '2026-04-09 18:20:00', '2026-04-09 18:20:00');
INSERT INTO `sys_user` VALUES (7, 'student03', '$2a$10$og0lP8a4aS1Cb.uT1D1nkOT9Py3pzKrF9i9XFa68X76ZCDX1rB0i2', '赵晴', 'student03@example.com', NULL, NULL, 2, 'STUDENT', 1, NULL, 0, '2026-04-09 18:20:00', '2026-04-09 18:20:00');
INSERT INTO `sys_user` VALUES (8, 'student04', '$2a$10$og0lP8a4aS1Cb.uT1D1nkOT9Py3pzKrF9i9XFa68X76ZCDX1rB0i2', '陈浩', 'student04@example.com', NULL, NULL, 1, 'STUDENT', 1, NULL, 0, '2026-04-09 18:20:00', '2026-04-09 18:20:00');
INSERT INTO `sys_user` VALUES (9, 'student05', '$2a$10$og0lP8a4aS1Cb.uT1D1nkOT9Py3pzKrF9i9XFa68X76ZCDX1rB0i2', '刘敏', 'student05@example.com', NULL, NULL, 2, 'STUDENT', 1, NULL, 0, '2026-04-09 18:20:00', '2026-04-09 18:20:00');
INSERT INTO `sys_user` VALUES (10, 'student06', '$2a$10$og0lP8a4aS1Cb.uT1D1nkOT9Py3pzKrF9i9XFa68X76ZCDX1rB0i2', '周凯', 'student06@example.com', NULL, NULL, 1, 'STUDENT', 1, NULL, 0, '2026-04-09 18:20:00', '2026-04-09 18:20:00');
INSERT INTO `sys_user` VALUES (11, 'student07', '$2a$10$og0lP8a4aS1Cb.uT1D1nkOT9Py3pzKrF9i9XFa68X76ZCDX1rB0i2', '吴彤', 'student07@example.com', NULL, NULL, 2, 'STUDENT', 1, NULL, 0, '2026-04-09 18:20:00', '2026-04-09 18:20:00');
INSERT INTO `sys_user` VALUES (12, 'student08', '$2a$10$og0lP8a4aS1Cb.uT1D1nkOT9Py3pzKrF9i9XFa68X76ZCDX1rB0i2', '郑宇', 'student08@example.com', NULL, NULL, 1, 'STUDENT', 1, NULL, 0, '2026-04-09 18:20:00', '2026-04-09 18:20:00');
INSERT INTO `sys_user` VALUES (13, 'student09', '$2a$10$og0lP8a4aS1Cb.uT1D1nkOT9Py3pzKrF9i9XFa68X76ZCDX1rB0i2', '孙悦', 'student09@example.com', NULL, NULL, 2, 'STUDENT', 1, NULL, 0, '2026-04-09 18:20:00', '2026-04-09 18:20:00');
INSERT INTO `sys_user` VALUES (14, 'student10', '$2a$10$og0lP8a4aS1Cb.uT1D1nkOT9Py3pzKrF9i9XFa68X76ZCDX1rB0i2', '马俊', 'student10@example.com', NULL, NULL, 1, 'STUDENT', 1, NULL, 0, '2026-04-09 18:20:00', '2026-04-09 18:20:00');
INSERT INTO `sys_user` VALUES (15, 'student11', '$2a$10$og0lP8a4aS1Cb.uT1D1nkOT9Py3pzKrF9i9XFa68X76ZCDX1rB0i2', '何琳', 'student11@example.com', NULL, NULL, 2, 'STUDENT', 1, NULL, 0, '2026-04-09 18:20:00', '2026-04-09 18:20:00');

SET FOREIGN_KEY_CHECKS = 1;
