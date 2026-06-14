# Flutter 鸿蒙跨端开发 Skill

## 项目概述

AI智能面试助手 Flutter 跨端应用，支持鸿蒙（HarmonyOS）、Android 平台。后端 Spring Boot + PostgreSQL + Redis + MinIO。

---

## 一、项目结构

```
flutter_app/
├── lib/
│   ├── main.dart                    # 入口 + 路由注册
│   ├── config/app_config.dart       # 配置（baseUrl、超时、文件类型）
│   ├── models/                      # 数据模型
│   │   ├── api_result.dart          # 通用 API 响应
│   │   ├── interview.dart           # 面试相关
│   │   ├── knowledge_base.dart      # 知识库
│   │   ├── rag_chat.dart            # RAG 对话
│   │   └── resume.dart              # 简历
│   ├── pages/                       # 页面
│   │   ├── index_page.dart          # 首页（上传、侧边栏、聊天入口）
│   │   ├── interview_list_page.dart # 面试记录列表
│   │   ├── interview_page.dart      # 模拟面试
│   │   ├── interview_report_page.dart # 面试报告
│   │   ├── knowledge_base_page.dart # 知识库管理
│   │   ├── rag_chat_page.dart       # RAG 对话
│   │   ├── resume_detail_page.dart  # 简历详情
│   │   └── resume_list_page.dart    # 简历列表
│   ├── providers/app_state.dart     # 状态管理
│   ├── services/                    # API 服务
│   │   ├── file_picker_service.dart # 文件选择（含鸿蒙适配）
│   │   ├── http_client.dart         # Dio HTTP 客户端
│   │   ├── interview_service.dart
│   │   ├── kb_service.dart
│   │   ├── rag_chat_service.dart
│   │   └── resume_service.dart
│   ├── utils/                       # 工具类
│   │   ├── date_utils.dart
│   │   ├── score_utils.dart
│   │   └── uri_utils.dart           # 安全 URI 解码
│   └── widgets/                     # 通用组件
│       ├── empty_widget.dart
│       ├── loading_widget.dart
│       └── score_card.dart
├── ohos/                            # 鸿蒙平台目录
│   └── entry/src/main/ets/
│       ├── entryability/EntryAbility.ets
│       ├── pages/Index.ets
│       └── plugins/
│           ├── FilePickerPlugin.ets        # 自研：文件选择器原生插件
│           └── GeneratedPluginRegistrant.ets
├── android/                         # Android 平台目录
├── pubspec.yaml
└── .gitignore
```

---

## 二、路由注册（main.dart）

```dart
routes: {
  '/': (context) => const IndexPage(),
  '/resume-list': (context) => const ResumeListPage(),
  '/resume-detail': (context) => const ResumeDetailPage(),
  '/interview-list': (context) => const InterviewListPage(),
  '/interview': (context) => const InterviewPage(),
  '/interview-report': (context) => const InterviewReportPage(),
  '/rag-chat': (context) => const RagChatPage(),
  '/knowledge-base': (context) => const KnowledgeBasePage(),
},
```

---

## 三、核心问题与解决方案

### 3.1 鸿蒙文件选择器 MissingPluginException

**问题**：Flutter 通过 MethodChannel 调用鸿蒙原生文件选择器，但无原生处理器。

**日志**：
```
MissingPluginException(No implementation found for method pickDocument
on channel com.example.ai_interview_assistant/file_picker)
```

**解决**：创建鸿蒙原生插件 `FilePickerPlugin.ets`：

```typescript
// ohos/entry/src/main/ets/plugins/FilePickerPlugin.ets
import { FlutterEngine, Log } from '@ohos/flutter_ohos';
import MethodChannel, { MethodCallHandler, MethodResult }
  from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodChannel';
import MethodCall from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodCall';
import { picker } from '@kit.CoreFileKit';

const CHANNEL_NAME = "com.example.ai_interview_assistant/file_picker";

export default class FilePickerPlugin {
  registerWith(flutterEngine: FlutterEngine): void {
    const messenger = flutterEngine.getDartExecutor().getBinaryMessenger();
    const channel = new MethodChannel(messenger, CHANNEL_NAME);
    channel.setMethodCallHandler(new FilePickerMethodCallHandler());
  }
}

class FilePickerMethodCallHandler implements MethodCallHandler {
  onMethodCall(call: MethodCall, result: MethodResult): void {
    switch (call.method) {
      case 'pickDocument':
        this.handlePickDocument(result);
        break;
      case 'pickMultipleDocuments':
        this.handlePickMultipleDocuments(call, result);
        break;
      default:
        result.notImplemented();
    }
  }

  async handlePickDocument(result: MethodResult): Promise<void> {
    const docPicker = new picker.DocumentViewPicker();
    const uris = await docPicker.select({ maxSelectNumber: 1 });
    result.success(uris && uris.length > 0 ? uris[0] : null);
  }

  async handlePickMultipleDocuments(call: MethodCall, result: MethodResult): Promise<void> {
    const maxCount = call.args?.['maxCount'] ?? 999;
    const docPicker = new picker.DocumentViewPicker();
    const uris = await docPicker.select({ maxSelectNumber: maxCount });
    result.success(uris && uris.length > 0 ? uris : []);
  }
}
```

注册到 `GeneratedPluginRegistrant.ets`：
```typescript
import FilePickerPlugin from './FilePickerPlugin';

export class GeneratedPluginRegistrant {
  static registerWith(flutterEngine: FlutterEngine) {
    new FilePickerPlugin().registerWith(flutterEngine);
  }
}
```

### 3.2 URI 解码崩溃

**问题**：`Uri.decodeComponent()` 遇到非法 `%` 编码时抛异常。

**解决**：创建 `utils/uri_utils.dart`：
```dart
class UriUtils {
  static String safeDecode(String encoded) {
    if (encoded.isEmpty) return encoded;
    try {
      return Uri.decodeComponent(encoded);
    } catch (_) {
      try {
        final fixed = encoded.replaceAll(RegExp(r'%(?![0-9a-fA-F]{2})'), '%25');
        return Uri.decodeComponent(fixed);
      } catch (_) {
        return encoded;
      }
    }
  }
}
```

**使用**：所有 `Uri.decodeComponent()` 替换为 `UriUtils.safeDecode()`。

### 3.3 Android Gradle 版本不兼容

**问题**：Java 21 + Gradle 7.5 → `Unsupported class file major version 65`。

**解决**：
1. `android/gradle/wrapper/gradle-wrapper.properties`：
```properties
distributionUrl=https\://mirrors.cloud.tencent.com/gradle/gradle-8.4-all.zip
```

2. `android/build.gradle`：
```groovy
buildscript {
    dependencies {
        classpath 'com.android.tools.build:gradle:8.2.1'
    }
}
repositories {
    maven { url 'https://maven.aliyun.com/repository/google' }
    maven { url 'https://maven.aliyun.com/repository/public' }
    mavenCentral()
}
```

3. `android/gradle.properties`：
```properties
android.useAndroidX=true
android.enableJetifier=true
```

### 3.4 Android 图标缺失

**问题**：`resource mipmap/ic_launcher not found`。

**解决**：创建 `android/app/src/main/res/drawable/ic_launcher.xml`（矢量图标），AndroidManifest 中 `android:icon="@drawable/ic_launcher"`。

---

## 四、后端连接配置

`lib/config/app_config.dart`：
```dart
static String baseUrl = 'http://<本机IP>:8080';  // 根据实际网络修改
```

**查看本机 IP**：`ipconfig` → 选择实际网卡的 IPv4 地址。

---

## 五、构建命令

### 鸿蒙 HAP
```powershell
$env:DEVECO_SDK_HOME = "D:\DevEco studio\sdk"
$env:PATH = "$env:PATH;D:\DevEco studio\tools\ohpm\bin"
flutter build hap --debug
```
输出：`build/ohos/hap/entry-default-signed.hap`

### Android APK
```bash
flutter clean
flutter pub get
flutter build apk --debug
```
输出：`build/app/outputs/flutter-apk/app-debug.apk`

---

## 六、Docker 后端启动

```bash
cd D:/projects/AIIntAss/1/interview-guide
docker compose up -d postgres redis minio createbuckets app
```

**注意**：若宿主机已有 Redis 占用 6379，删除 docker-compose.yml 中 Redis 的 `ports` 映射。

---

## 七、侧边栏设计规范（对齐鸿蒙原生）

| 元素 | 样式 |
|---|---|
| 面试记录卡片背景 | `#F0F7FF` |
| 对话历史卡片背景 | `#F9F0FF` |
| 简历卡片背景 | `#F6FFED` |
| 底部按钮背景 | `#F0F7FF`，文字 `#0A59F7`，圆角 6 |
| KB 选择器药丸背景 | `#EBEDF0` |
| 编辑模式删除按钮 | 红色 `✕`，`#FF4D4F` |

---

## 八、注意事项

1. `file_picker` 桌面端警告可忽略，不影响移动端
2. Android x86 弃用提示可忽略
3. 构建时不要加 `--target-platform` 参数
4. 鸿蒙构建需 DevEco Studio 环境变量正确配置
5. 后端 baseUrl 需与实际网络环境匹配
