# AI智能面试助手 - Flutter for HarmonyOS

## 项目概述

这是 AI智能面试助手的 Flutter 版本，目标平台为 HarmonyOS/OpenHarmony，同时保留 Android 支持。

## 项目结构

```
flutter_app/
├── lib/
│   ├── main.dart                 # 应用入口
│   ├── config/
│   │   └── app_config.dart       # 应用配置
│   ├── models/                   # 数据模型
│   │   ├── api_result.dart
│   │   ├── interview.dart
│   │   ├── knowledge_base.dart
│   │   ├── rag_chat.dart
│   │   └── resume.dart
│   ├── services/                 # 服务层
│   │   ├── http_client.dart
│   │   ├── interview_service.dart
│   │   ├── kb_service.dart
│   │   ├── rag_chat_service.dart
│   │   └── resume_service.dart
│   ├── pages/                    # 页面
│   │   ├── index_page.dart
│   │   ├── resume_list_page.dart
│   │   ├── resume_detail_page.dart
│   │   ├── interview_page.dart
│   │   ├── interview_report_page.dart
│   │   ├── rag_chat_page.dart
│   │   └── knowledge_base_page.dart
│   ├── widgets/                  # 通用组件
│   │   ├── empty_widget.dart
│   │   ├── loading_widget.dart
│   │   └── score_card.dart
│   ├── providers/                # 状态管理
│   │   └── app_state.dart
│   └── utils/                    # 工具类
│       ├── date_utils.dart
│       └── score_utils.dart
├── assets/                       # 资源文件
├── ohos/                         # 鸿蒙平台工程（由 SDK 生成）
├── android/                      # Android 平台工程
├── pubspec.yaml                  # 依赖配置
└── analysis_options.yaml         # 代码分析配置
```

## 环境要求

1. **Flutter SDK** - 使用 OpenHarmony-SIG 的 `flutter_flutter` 工具链
2. **DevEco Studio** - 鸿蒙开发 IDE
3. **OpenHarmony SDK** - 鸿蒙 SDK
4. **JDK 17** - Java 开发工具包
5. **ohpm** - 鸿蒙包管理器
6. **hvigor** - 鸿蒙构建工具
7. **Node.js** - JavaScript 运行时

## 安装步骤

### 1. 安装 Flutter (OpenHarmony 版本)

```bash
# 克隆 OpenHarmony Flutter SDK
git clone https://gitee.com/openharmony-sig/flutter_flutter.git

# 配置环境变量
export PATH="$PATH:/path/to/flutter/bin"

# 验证安装
flutter doctor -v
```

### 2. 配置 DevEco Studio

- 安装 DevEco Studio
- 配置 OpenHarmony SDK 路径
- 设置 `DEVECO_SDK_HOME` 环境变量

### 3. 创建 Flutter 项目

```bash
# 在项目目录下创建 Flutter 项目
flutter create --platforms ohos,android flutter_app

# 进入项目目录
cd flutter_app

# 添加依赖
flutter pub get
```

### 4. 构建和运行

```bash
# 代码分析
flutter analyze

# 运行测试
flutter test

# 构建 HAP（调试版）
flutter build hap --debug

# 构建 HAP（发布版）
flutter build hap --release

# 在鸿蒙设备上运行
flutter run
```

## 依赖说明

### 核心依赖
- `dio` - HTTP 客户端
- `provider` - 状态管理
- `go_router` - 路由管理
- `intl` - 国际化

### 平台能力
- `file_picker` - 文件选择
- `path_provider` - 路径获取
- `permission_handler` - 权限管理

### UI 组件
- `fluttertoast` - Toast 提示
- `pull_to_refresh` - 下拉刷新
- `flutter_slidable` - 滑动操作
- `shimmer` - 加载动画
- `percent_indicator` - 进度指示器

## 配置说明

### 后端地址配置

在 `lib/config/app_config.dart` 中修改 `baseUrl`：

```dart
static String baseUrl = 'http://192.168.1.100:8080';
```

- 鸿蒙真机：使用局域网后端地址
- Android 模拟器：使用 `http://10.0.2.2:8080`

## 功能特性

1. **简历管理**
   - 上传简历（PDF/DOCX/TXT）
   - 查看简历列表和详情
   - AI 分析简历
   - 删除简历

2. **模拟面试**
   - 创建面试会话
   - 回答面试问题
   - 暂存答案
   - 提交并查看下一题
   - 提前交卷

3. **面试报告**
   - 查看综合评分
   - 查看题目详情
   - 查看参考答案
   - 分类评分统计

4. **知识库管理**
   - 上传知识库文档
   - 查看知识库列表
   - 向量化状态管理
   - 删除知识库

5. **RAG 智能问答**
   - 基于知识库的问答
   - 多知识库选择
   - 对话历史记录
   - 实时轮询回复

## 平台适配

### 文件选择

文件选择功能需要根据平台进行适配：

- **HarmonyOS**: 使用 `DocumentViewPicker` API
- **Android**: 使用 `file_picker` 插件

### 文件下载

文件下载保存功能需要平台特定实现：

- **HarmonyOS**: 使用文件 API
- **Android**: 使用 `path_provider` + 文件操作

## 注意事项

1. **编码问题**：确保源代码文件使用 UTF-8 编码
2. **网络权限**：鸿蒙应用需要在 `module.json5` 中声明网络权限
3. **插件兼容**：部分 Flutter 插件可能没有 ohos 适配，需要创建本地插件
4. **构建路径**：Windows 下保持项目在同一磁盘，避免路径问题

## 开发建议

1. 优先使用纯 Dart 包，减少平台依赖
2. 平台特定功能通过抽象接口实现
3. 使用 Provider 进行状态管理
4. 遵循 Flutter 官方最佳实践

## 相关链接

- [Flutter 官方文档](https://flutter.dev/docs)
- [OpenHarmony Flutter](https://gitee.com/openharmony-sig/flutter_flutter)
- [DevEco Studio](https://developer.huawei.com/consumer/cn/deveco-studio/)
