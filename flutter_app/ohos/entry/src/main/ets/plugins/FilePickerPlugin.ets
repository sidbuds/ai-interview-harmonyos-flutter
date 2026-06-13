import { FlutterEngine, Log } from '@ohos/flutter_ohos';
import MethodChannel, { MethodCallHandler, MethodResult } from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodChannel';
import MethodCall from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodCall';
import { picker } from '@kit.CoreFileKit';

const TAG = "FilePickerPlugin";
const CHANNEL_NAME = "com.example.ai_interview_assistant/file_picker";

export default class FilePickerPlugin {
  private channel: MethodChannel | null = null;

  registerWith(flutterEngine: FlutterEngine): void {
    const messenger = flutterEngine.getDartExecutor().getBinaryMessenger();
    this.channel = new MethodChannel(messenger, CHANNEL_NAME);
    this.channel.setMethodCallHandler(new FilePickerMethodCallHandler());
    Log.i(TAG, "FilePickerPlugin registered on channel: " + CHANNEL_NAME);
  }
}

class FilePickerMethodCallHandler implements MethodCallHandler {
  onMethodCall(call: MethodCall, result: MethodResult): void {
    Log.i(TAG, "onMethodCall: " + call.method);
    switch (call.method) {
      case 'pickDocument':
        this.handlePickDocument(result);
        break;
      case 'pickMultipleDocuments':
        this.handlePickMultipleDocuments(call, result);
        break;
      default:
        result.notImplemented();
        break;
    }
  }

  async handlePickDocument(result: MethodResult): Promise<void> {
    try {
      const docPicker = new picker.DocumentViewPicker();
      const options: picker.DocumentSelectOptions = { maxSelectNumber: 1 };
      const uris = await docPicker.select(options);

      if (uris && uris.length > 0) {
        Log.i(TAG, "pickDocument result: " + uris[0]);
        result.success(uris[0]);
      } else {
        Log.i(TAG, "pickDocument: no file selected");
        result.success(null);
      }
    } catch (e) {
      Log.e(TAG, "pickDocument error: " + JSON.stringify(e));
      result.error("PICKER_ERROR", "文件选择失败: " + JSON.stringify(e), null);
    }
  }

  async handlePickMultipleDocuments(call: MethodCall, result: MethodResult): Promise<void> {
    try {
      let maxCount = 0;
      if (call.args && typeof call.args === 'object') {
        maxCount = call.args['maxCount'] ?? 0;
      }

      const docPicker = new picker.DocumentViewPicker();
      const options: picker.DocumentSelectOptions = {
        maxSelectNumber: maxCount > 0 ? maxCount : 999
      };
      const uris = await docPicker.select(options);

      if (uris && uris.length > 0) {
        Log.i(TAG, "pickMultipleDocuments result: " + uris.length + " files");
        result.success(uris);
      } else {
        Log.i(TAG, "pickMultipleDocuments: no files selected");
        result.success([]);
      }
    } catch (e) {
      Log.e(TAG, "pickMultipleDocuments error: " + JSON.stringify(e));
      result.error("PICKER_ERROR", "文件选择失败: " + JSON.stringify(e), null);
    }
  }
}
