import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

class ChatMediaService {
  final ImagePicker _imagePicker = ImagePicker();

  Future<XFile?> pickImage(ImageSource source) async {
    return await _imagePicker.pickImage(source: source);
  }

  Future<PlatformFile?> pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.isNotEmpty) {
      return result.files.single;
    }
    return null;
  }
}
