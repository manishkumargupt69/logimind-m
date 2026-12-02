import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import '../models/orm_models.dart';
import '../repositories/orm_repository.dart';

export '../models/orm_models.dart' show OrmRemarkItem, OrmRemarkAttachment;

class OrmRemarkChatController extends GetxController {
  final String ormId;
  final String ormNumber;
  final String vehicleNumber;

  OrmRemarkChatController({
    required this.ormId,
    required this.ormNumber,
    required this.vehicleNumber,
  });

  final OrmRepository _repository = Get.isRegistered<OrmRepository>()
      ? Get.find<OrmRepository>()
      : Get.put(OrmRepository());
  final ImagePicker _imagePicker = ImagePicker();

  final remarks = <OrmRemarkItem>[].obs;
  final isLoading = false.obs;
  final isSending = false.obs;
  final selectedFiles = <File>[].obs;

  final messageCtrl = TextEditingController();
  final scrollCtrl = ScrollController();

  final currentUserId = ''.obs;
  final currentUserName = ''.obs;

  // --- Audio Playback State ---
  final AudioPlayer audioPlayer = AudioPlayer();
  final RxString currentlyPlayingSource = ''.obs;
  final Rx<PlayerState> audioPlayerState = PlayerState.stopped.obs;
  final Rx<Duration> audioDuration = Duration.zero.obs;
  final Rx<Duration> audioPosition = Duration.zero.obs;
  final RxMap<String, Duration> cachedDurations = <String, Duration>{}.obs;

  bool _isDisposed = false;
  bool _isProbingDurations = false;
  AudioPlayer? _probePlayer;
  static const String _durationCacheStorageKey = 'orm_chat_audio_durations';

  // --- Voice Recording State ---
  final AudioRecorder _audioRecorder = AudioRecorder();
  final RxBool isRecording = false.obs;
  final RxInt recordingSeconds = 0.obs;
  Timer? _recordingTimer;
  String? _currentRecordingPath;

  @override
  void onInit() {
    super.onInit();
    _initAudioPlayer();
    _loadCachedDurations();
    _loadUserInfo();
    fetchRemarks();
  }

  void _initAudioPlayer() {
    audioPlayer.onPlayerStateChanged.listen((state) {
      audioPlayerState.value = state;
    });
    audioPlayer.onDurationChanged.listen((d) {
      audioDuration.value = d;
      if (currentlyPlayingSource.value.isNotEmpty && d.inMilliseconds > 0) {
        _saveCachedDuration(currentlyPlayingSource.value, d);
      }
    });
    audioPlayer.onPositionChanged.listen((p) {
      audioPosition.value = p;
    });
    audioPlayer.onPlayerComplete.listen((_) {
      audioPosition.value = Duration.zero;
      audioPlayerState.value = PlayerState.stopped;
    });
  }

  @override
  void onClose() {
    _recordingTimer?.cancel();
    _audioRecorder.dispose();
    _isDisposed = true;
    audioPlayer.dispose();
    _probePlayer?.dispose();
    messageCtrl.dispose();
    scrollCtrl.dispose();
    super.onClose();
  }

  Future<void> _loadUserInfo() async {
    try {
      final user = await StorageHelper.getUserData();
      if (user != null) {
        currentUserId.value = user.id ?? '';
        currentUserName.value = user.name ?? '';
      }
    } catch (e) {
      debugPrint('Error loading user info in OrmRemarkChatController: $e');
    }
  }

  bool isSelfMessage(OrmRemarkItem item) {
    if (currentUserId.value.isNotEmpty &&
        item.createdById != null &&
        item.createdById!.trim().toLowerCase() ==
            currentUserId.value.trim().toLowerCase()) {
      return true;
    }
    if (currentUserName.value.isNotEmpty &&
        item.createdBy != null &&
        item.createdBy!.trim().toLowerCase() ==
            currentUserName.value.trim().toLowerCase()) {
      return true;
    }
    return false;
  }

  // --- Persistent Audio Duration Cache & Background Probing ---

  String _normalizeSourceKey(String source) {
    if (source.isEmpty) return '';
    final noQuery = source.split('?').first;
    final segments = noQuery.split(RegExp(r'[/\\]'));
    if (segments.isNotEmpty && segments.last.isNotEmpty) {
      return segments.last;
    }
    return noQuery;
  }

  Duration? getDurationForSource(String source) {
    if (source.isEmpty) return null;
    if (cachedDurations.containsKey(source) &&
        cachedDurations[source]!.inMilliseconds > 0) {
      return cachedDurations[source];
    }
    final key = _normalizeSourceKey(source);
    if (key.isNotEmpty &&
        cachedDurations.containsKey(key) &&
        cachedDurations[key]!.inMilliseconds > 0) {
      return cachedDurations[key];
    }
    return null;
  }

  Future<void> _loadCachedDurations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_durationCacheStorageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          decoded.forEach((key, val) {
            final ms = int.tryParse(val.toString()) ?? 0;
            if (ms > 0) {
              cachedDurations[key.toString()] = Duration(milliseconds: ms);
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading cached audio durations: $e');
    }
  }

  Future<void> _saveCachedDuration(String source, Duration duration) async {
    if (source.isEmpty || duration.inMilliseconds <= 0) return;
    cachedDurations[source] = duration;
    final normKey = _normalizeSourceKey(source);
    if (normKey.isNotEmpty) {
      cachedDurations[normKey] = duration;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_durationCacheStorageKey);
      Map<String, dynamic> map = {};
      if (raw != null && raw.isNotEmpty) {
        try {
          map = Map<String, dynamic>.from(jsonDecode(raw));
        } catch (_) {}
      }
      map[source] = duration.inMilliseconds;
      if (normKey.isNotEmpty) {
        map[normKey] = duration.inMilliseconds;
      }
      await prefs.setString(_durationCacheStorageKey, jsonEncode(map));
    } catch (e) {
      debugPrint('Error saving cached audio duration: $e');
    }
  }

  int? _tryParseDurationSeconds(String text) {
    if (text.isEmpty) return null;
    final matchSec =
        RegExp(r'(\d+)\s*s\b', caseSensitive: false).firstMatch(text);
    if (matchSec != null) {
      return int.tryParse(matchSec.group(1)!);
    }
    final matchMinSec = RegExp(r'\b(\d+):(\d{2})\b').firstMatch(text);
    if (matchMinSec != null) {
      final mins = int.tryParse(matchMinSec.group(1)!) ?? 0;
      final secs = int.tryParse(matchMinSec.group(2)!) ?? 0;
      return mins * 60 + secs;
    }
    return null;
  }

  Future<Duration?> _extractDurationFromSource(
      AudioPlayer player, Source source) async {
    try {
      final completer = Completer<Duration?>();
      late final StreamSubscription sub;
      sub = player.onDurationChanged.listen((d) {
        if (!completer.isCompleted && d.inMilliseconds > 0) {
          completer.complete(d);
        }
      });

      await player.setSource(source);
      final direct = await player.getDuration();
      if (direct != null && direct.inMilliseconds > 0) {
        if (!completer.isCompleted) {
          completer.complete(direct);
        }
      }

      final result = await completer.future.timeout(
        const Duration(seconds: 4),
        onTimeout: () => direct,
      );
      await sub.cancel();
      return result;
    } catch (e) {
      return null;
    }
  }

  void _probeUncachedDurations(List<OrmRemarkItem> items) async {
    if (_isProbingDurations || _isDisposed) return;
    _isProbingDurations = true;

    try {
      final sourcesToProbe = <String>[];

      for (final item in items) {
        if (!item.isVoiceNote) continue;

        OrmRemarkAttachment? audioAtt;
        for (final a in item.attachments) {
          if (a.isAudio) {
            audioAtt = a;
            break;
          }
        }
        audioAtt ??=
            item.attachments.isNotEmpty ? item.attachments.first : null;
        if (audioAtt == null) continue;

        final hasLocal = audioAtt.localFilePath != null &&
            audioAtt.localFilePath!.isNotEmpty &&
            File(audioAtt.localFilePath!).existsSync();
        final source =
            hasLocal ? audioAtt.localFilePath! : audioAtt.effectiveUrl;
        if (source.isEmpty) continue;

        if (getDurationForSource(source) != null) {
          continue;
        }

        final desc = audioAtt.description ?? item.remark;
        final parsedSec = _tryParseDurationSeconds(desc);
        if (parsedSec != null && parsedSec > 0) {
          _saveCachedDuration(source, Duration(seconds: parsedSec));
          continue;
        }

        if (!sourcesToProbe.contains(source)) {
          sourcesToProbe.add(source);
        }
      }

      if (sourcesToProbe.isEmpty || _isDisposed) {
        _isProbingDurations = false;
        return;
      }

      _probePlayer ??= AudioPlayer();

      for (final src in sourcesToProbe) {
        if (_isDisposed) break;
        if (getDurationForSource(src) != null) continue;

        try {
          final isHttp =
              src.startsWith('http://') || src.startsWith('https://');
          final Source audioSrc =
              isHttp ? UrlSource(src) : DeviceFileSource(src);

          final dur =
              await _extractDurationFromSource(_probePlayer!, audioSrc);
          if (dur != null && dur.inMilliseconds > 0 && !_isDisposed) {
            await _saveCachedDuration(src, dur);
          }
        } catch (e) {
          debugPrint('Error probing audio duration for $src: $e');
        }
      }
    } catch (e) {
      debugPrint('Error in _probeUncachedDurations: $e');
    } finally {
      _isProbingDurations = false;
    }
  }

  // --- Local Attachment Cache ---
  static final Map<String, List<OrmRemarkAttachment>> _localAttachmentCache =
      {};

  static String _cacheKey(String ormId) => 'orm_chat_attachments_$ormId';

  Future<void> _saveLocalAttachmentsToCache(
      String remarkId, List<OrmRemarkAttachment> attachments) async {
    try {
      if (remarkId.isNotEmpty) {
        _localAttachmentCache[remarkId] = attachments;
      }
      final prefs = await SharedPreferences.getInstance();
      final key = _cacheKey(ormId);
      final raw = prefs.getString(key);
      Map<String, dynamic> cachedMap = {};
      if (raw != null) {
        try {
          cachedMap = Map<String, dynamic>.from(jsonDecode(raw));
        } catch (_) {}
      }
      cachedMap[remarkId] = attachments.map((e) => e.toJson()).toList();
      await prefs.setString(key, jsonEncode(cachedMap));
    } catch (e) {
      debugPrint('Error saving local attachments cache: $e');
    }
  }

  Future<void> _loadLocalAttachmentsCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _cacheKey(ormId);
      final raw = prefs.getString(key);
      if (raw != null) {
        final cachedMap = Map<String, dynamic>.from(jsonDecode(raw));
        cachedMap.forEach((remarkId, list) {
          if (list is List) {
            final atts = list
                .whereType<Map>()
                .map((e) =>
                    OrmRemarkAttachment.fromJson(Map<String, dynamic>.from(e)))
                .toList();
            _localAttachmentCache[remarkId] = atts;
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading local attachments cache: $e');
    }
  }

  String _guessMimeType(String filename) {
    final n = filename.toLowerCase();
    if (n.endsWith('.jpg') || n.endsWith('.jpeg')) return 'image/jpeg';
    if (n.endsWith('.png')) return 'image/png';
    if (n.endsWith('.webp')) return 'image/webp';
    if (n.endsWith('.gif')) return 'image/gif';
    if (n.endsWith('.pdf')) return 'application/pdf';
    if (n.endsWith('.webm')) return 'audio/webm';
    if (n.endsWith('.mp3')) return 'audio/mpeg';
    if (n.endsWith('.wav')) return 'audio/wav';
    if (n.endsWith('.m4a')) return 'audio/mp4';
    if (n.endsWith('.aac')) return 'audio/aac';
    if (n.endsWith('.ogg') || n.endsWith('.opus')) return 'audio/ogg';
    return 'application/octet-stream';
  }

  MediaType _toMediaType(String mime) {
    final parts = mime.split('/');
    if (parts.length == 2) return MediaType(parts[0], parts[1]);
    return MediaType('application', 'octet-stream');
  }

  Future<void> fetchRemarks() async {
    if (ormId.isEmpty) return;
    isLoading.value = true;
    try {
      await _loadLocalAttachmentsCache();
      final res = await _repository.fetchRemarkHistory(ormId);

      if (res is Map && res['data'] is List) {
        final list = <OrmRemarkItem>[];
        for (final raw in (res['data'] as List).whereType<Map>()) {
          final item = OrmRemarkItem.fromJson(Map<String, dynamic>.from(raw));
          final cachedAtts = _localAttachmentCache[item.id];
          if (cachedAtts != null && cachedAtts.isNotEmpty) {
            if (item.attachments.isEmpty) {
              list.add(item.copyWith(attachments: cachedAtts));
              continue;
            } else {
              final merged = <OrmRemarkAttachment>[];
              for (int i = 0; i < item.attachments.length; i++) {
                final att = item.attachments[i];
                String? localPath = att.localFilePath;
                if (localPath == null || localPath.isEmpty) {
                  if (i < cachedAtts.length) {
                    localPath = cachedAtts[i].localFilePath;
                  }
                }
                merged.add(
                  OrmRemarkAttachment(
                    id: att.id.isNotEmpty
                        ? att.id
                        : (i < cachedAtts.length ? cachedAtts[i].id : ''),
                    moduleName: att.moduleName,
                    documentType: att.documentType,
                    documentNumber: att.documentNumber,
                    description: att.description,
                    attachmentUrl: att.attachmentUrl,
                    signedUrl: att.signedUrl,
                    localFilePath: localPath,
                  ),
                );
              }
              list.add(item.copyWith(attachments: merged));
              continue;
            }
          }
          list.add(item);
        }

        // Sort ascending by createdAt so oldest messages are at top, latest at bottom
        list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        remarks.assignAll(list);
        _probeUncachedDurations(list);
        _scrollToBottom();
      }
    } catch (e) {
      debugPrint('Error fetching ORM remarks: $e');
      Get.snackbar(
        'Remark History',
        'Could not load remarks: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }

  // --- Attachment Pickers ---

  Future<void> pickFromCamera() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (picked != null) {
        selectedFiles.add(File(picked.path));
      }
    } catch (e) {
      debugPrint('Error picking from camera: $e');
    }
  }

  Future<void> pickFromGallery() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (picked != null) {
        selectedFiles.add(File(picked.path));
      }
    } catch (e) {
      debugPrint('Error picking from gallery: $e');
    }
  }

  Future<void> pickDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.any,
      );
      if (result != null) {
        for (final file in result.files) {
          if (file.path != null) {
            selectedFiles.add(File(file.path!));
          }
        }
      }
    } catch (e) {
      debugPrint('Error picking documents: $e');
    }
  }

  void removeSelectedFile(int index) {
    if (index >= 0 && index < selectedFiles.length) {
      selectedFiles.removeAt(index);
    }
  }

  String _generateUniqueId() {
    final tsBase36 = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    const chars = '0123456789abcdefghijklmnopqrstuvwxyz';
    final rand = Random();
    final suffix =
        List.generate(11, (_) => chars[rand.nextInt(chars.length)]).join();
    return '$tsBase36$suffix';
  }

  // --- Send Remark ---

  Future<void> sendRemark() async {
    final text = messageCtrl.text.trim();
    if (text.isEmpty && selectedFiles.isEmpty) {
      return;
    }

    isSending.value = true;
    try {
      dynamic res;
      if (selectedFiles.isNotEmpty) {
        // Multipart upload with files and filesMeta
        final uploadFiles = <MultipartFilePath>[];
        final filesMetaList = <Map<String, dynamic>>[];
        final localAttachments = <OrmRemarkAttachment>[];

        for (int i = 0; i < selectedFiles.length; i++) {
          final file = selectedFiles[i];
          String cleanPath = file.path;
          if (cleanPath.startsWith('file://')) {
            cleanPath = cleanPath.replaceFirst('file://', '');
          }
          final f = File(cleanPath);
          if (!await f.exists()) {
            debugPrint('Attachment file does not exist, skipping: $cleanPath');
            continue;
          }
          final fileName = cleanPath.split(RegExp(r'[/\\]')).last;
          final uniqueId = _generateUniqueId();
          final mime = _guessMimeType(fileName);
          final fileSize = await f.length();
          final nowMs = DateTime.now().millisecondsSinceEpoch;

          uploadFiles.add(
            MultipartFilePath(
              field: 'files',
              path: cleanPath,
              filename: '${uniqueId}_$fileName',
              contentType: _toMediaType(mime),
            ),
          );

          final docNumber = 'BILL-$nowMs';
          final docDesc = text.isNotEmpty ? text : 'On road repair invoice';

          filesMetaList.add({
            'id': uniqueId,
            'name': fileName,
            'size': fileSize,
            'type': mime,
            'lastModified': nowMs,
            'objectURL': '',
            'originalFile': <String, dynamic>{},
            'documentType': 'Repair Bill',
            'documentNumber': docNumber,
            'description': docDesc,
            'uniqueId': uniqueId,
          });

          localAttachments.add(
            OrmRemarkAttachment(
              id: uniqueId,
              documentType: 'Repair Bill',
              documentNumber: docNumber,
              description: docDesc,
              localFilePath: cleanPath,
            ),
          );
        }

        if (uploadFiles.isEmpty && selectedFiles.isNotEmpty) {
          Get.snackbar(
            'Error',
            'Selected file(s) could not be found on device',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade700,
            colorText: Colors.white,
            margin: const EdgeInsets.all(12),
          );
          return;
        }

        final String remarkText =
            text.isNotEmpty ? text : 'Attached document(s)';

        final fields = <String, String>{
          'data': jsonEncode({'remark': remarkText}),
          'remark': remarkText,
          'filesMeta': jsonEncode(
            filesMetaList.length == 1 ? filesMetaList.first : filesMetaList,
          ),
        };

        res = await _repository.updateRemarkMultipart(
          ormId: ormId,
          fields: fields,
          files: uploadFiles,
        );

        if (res is Map && res['status'] == 'success') {
          messageCtrl.clear();
          selectedFiles.clear();

          final rawHistory = res['data']?['remarkHistory'];
          if (rawHistory is Map<String, dynamic>) {
            final parsedItem = OrmRemarkItem.fromJson(rawHistory);
            List<OrmRemarkAttachment> finalAttachments = [];

            if (parsedItem.attachments.isEmpty) {
              finalAttachments = localAttachments;
            } else {
              for (int i = 0; i < parsedItem.attachments.length; i++) {
                final att = parsedItem.attachments[i];
                final localPath = i < localAttachments.length
                    ? localAttachments[i].localFilePath
                    : null;
                finalAttachments.add(
                  OrmRemarkAttachment(
                    id: att.id,
                    moduleName: att.moduleName,
                    documentType: att.documentType,
                    documentNumber: att.documentNumber,
                    description: att.description,
                    attachmentUrl: att.attachmentUrl,
                    signedUrl: att.signedUrl,
                    localFilePath: localPath,
                  ),
                );
              }
            }

            final itemWithLocal =
                parsedItem.copyWith(attachments: finalAttachments);
            if (parsedItem.id.isNotEmpty) {
              await _saveLocalAttachmentsToCache(
                  parsedItem.id, finalAttachments);
            }
            remarks.add(itemWithLocal);
            _scrollToBottom();
          } else {
            await fetchRemarks();
          }
        } else {
          final msg = res is Map ? res['message']?.toString() : null;
          Get.snackbar(
            'Failed',
            msg ?? 'Failed to send remark',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade700,
            colorText: Colors.white,
            margin: const EdgeInsets.all(12),
          );
        }
      } else {
        // Plain JSON PUT
        res = await _repository.updateRemarkJson(
          ormId: ormId,
          remark: text,
        );

        if (res is Map && res['status'] == 'success') {
          messageCtrl.clear();
          selectedFiles.clear();

          final rawHistory = res['data']?['remarkHistory'];
          if (rawHistory is Map<String, dynamic>) {
            remarks.add(OrmRemarkItem.fromJson(rawHistory));
            _scrollToBottom();
          } else {
            await fetchRemarks();
          }
        } else {
          final msg = res is Map ? res['message']?.toString() : null;
          Get.snackbar(
            'Failed',
            msg ?? 'Failed to send remark',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade700,
            colorText: Colors.white,
            margin: const EdgeInsets.all(12),
          );
        }
      }
    } catch (e) {
      debugPrint('Error sending ORM remark: $e');
      Get.snackbar(
        'Error',
        'Could not send remark: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } finally {
      isSending.value = false;
    }
  }

  // --- Audio Playback ---

  Future<void> togglePlayAudio(String source, {bool isLocal = false}) async {
    if (source.isEmpty) return;
    try {
      if (currentlyPlayingSource.value == source &&
          audioPlayerState.value == PlayerState.playing) {
        await audioPlayer.pause();
        return;
      }

      if (currentlyPlayingSource.value == source &&
          audioPlayerState.value == PlayerState.paused) {
        await audioPlayer.resume();
        return;
      }

      await audioPlayer.stop();
      currentlyPlayingSource.value = source;
      audioPosition.value = Duration.zero;
      audioDuration.value = getDurationForSource(source) ?? Duration.zero;

      if (isLocal) {
        await audioPlayer.play(DeviceFileSource(source));
      } else {
        await audioPlayer.play(UrlSource(source));
      }
    } catch (e) {
      debugPrint('Error playing audio ($source): $e');
      Get.snackbar(
        'Audio Playback',
        'Unable to play audio file',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 2),
      );
    }
  }

  Future<void> seekAudio(String source, Duration position) async {
    if (currentlyPlayingSource.value == source) {
      await audioPlayer.seek(position);
    }
  }

  // --- Voice Note Recording ---

  Future<void> startRecording() async {
    if (isSending.value || isRecording.value) return;
    try {
      var status = await Permission.microphone.status;
      if (!status.isGranted) {
        status = await Permission.microphone.request();
      }
      final hasPerm = await _audioRecorder.hasPermission();
      if (!status.isGranted && !hasPerm) {
        Get.snackbar(
          'Microphone Permission',
          'Microphone permission is required to record voice notes.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.shade800,
          colorText: Colors.white,
          margin: const EdgeInsets.all(12),
        );
        return;
      }

      if (audioPlayerState.value == PlayerState.playing) {
        await audioPlayer.pause();
      }

      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${tempDir.path}/Voice_Note_$timestamp.webm';
      _currentRecordingPath = filePath;

      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: filePath,
      );

      recordingSeconds.value = 0;
      isRecording.value = true;

      _recordingTimer?.cancel();
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        recordingSeconds.value++;
      });
    } catch (e) {
      debugPrint('Error starting voice recording: $e');
      isRecording.value = false;
      _recordingTimer?.cancel();
      Get.snackbar(
        'Recording Error',
        'Could not start voice recording: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    }
  }

  Future<void> cancelRecording() async {
    _recordingTimer?.cancel();
    try {
      if (await _audioRecorder.isRecording()) {
        await _audioRecorder.stop();
      }
      if (_currentRecordingPath != null) {
        final f = File(_currentRecordingPath!);
        if (await f.exists()) {
          await f.delete();
        }
      }
    } catch (e) {
      debugPrint('Error cancelling recording: $e');
    } finally {
      _currentRecordingPath = null;
      isRecording.value = false;
      recordingSeconds.value = 0;
    }
  }

  Future<void> stopAndSendRecording() async {
    if (!isRecording.value) return;
    _recordingTimer?.cancel();
    final recordedDurationSec = recordingSeconds.value;
    try {
      final path = await _audioRecorder.stop();
      isRecording.value = false;
      recordingSeconds.value = 0;

      final effectivePath = path ?? _currentRecordingPath;
      _currentRecordingPath = null;

      if (effectivePath != null && effectivePath.isNotEmpty) {
        final file = File(effectivePath);
        if (await file.exists()) {
          if (recordedDurationSec > 0) {
            _saveCachedDuration(effectivePath,
                Duration(seconds: recordedDurationSec));
          }
          await sendVoiceNote(file, durationSec: recordedDurationSec);
        }
      }
    } catch (e) {
      debugPrint('Error stopping voice recording: $e');
      isRecording.value = false;
      recordingSeconds.value = 0;
    }
  }

  Future<void> sendVoiceNote(File audioFile, {int durationSec = 0}) async {
    isSending.value = true;
    try {
      final cleanPath = audioFile.path;
      final fileName = cleanPath.split(RegExp(r'[/\\]')).last;
      final ts = DateTime.now().millisecondsSinceEpoch;
      final uniqueId = _generateUniqueId();
      final fileSize = await audioFile.length();
      const mime = 'audio/webm';

      final uploadFiles = <MultipartFilePath>[
        MultipartFilePath(
          field: 'files',
          path: cleanPath,
          filename: '${uniqueId}_$fileName',
          contentType: _toMediaType(mime),
        ),
      ];

      final fileMeta = <String, dynamic>{
        'id': uniqueId,
        'name': fileName,
        'size': fileSize,
        'type': mime,
        'lastModified': ts,
        'objectURL': '',
        'originalFile': <String, dynamic>{},
        'documentType': 'ORM',
        'documentNumber': '',
        'description':
            durationSec > 0 ? 'Voice Note • ${durationSec}s' : '',
        'uniqueId': uniqueId,
      };

      final localAttachments = <OrmRemarkAttachment>[
        OrmRemarkAttachment(
          id: uniqueId,
          moduleName: 'ORM',
          documentType: 'ORM',
          documentNumber: '',
          description:
              durationSec > 0 ? 'Voice Note • ${durationSec}s' : '',
          localFilePath: cleanPath,
        ),
      ];

      final fields = <String, String>{
        'data': jsonEncode({'remark': fileName}),
        'filesMeta': jsonEncode(fileMeta),
      };

      final res = await _repository.updateRemarkMultipart(
        ormId: ormId,
        fields: fields,
        files: uploadFiles,
      );

      if (res is Map && res['status'] == 'success') {
        final rawHistory = res['data']?['remarkHistory'];
        if (rawHistory is Map<String, dynamic>) {
          final parsedItem = OrmRemarkItem.fromJson(rawHistory);
          List<OrmRemarkAttachment> finalAttachments = [];

          if (parsedItem.attachments.isEmpty) {
            finalAttachments = localAttachments;
          } else {
            for (int i = 0; i < parsedItem.attachments.length; i++) {
              final att = parsedItem.attachments[i];
              final localPath = i < localAttachments.length
                  ? localAttachments[i].localFilePath
                  : null;
              if (att.effectiveUrl.isNotEmpty &&
                  localPath != null &&
                  cachedDurations.containsKey(localPath)) {
                _saveCachedDuration(
                    att.effectiveUrl, cachedDurations[localPath]!);
              } else if (att.effectiveUrl.isNotEmpty && durationSec > 0) {
                _saveCachedDuration(
                    att.effectiveUrl, Duration(seconds: durationSec));
              }
              finalAttachments.add(
                OrmRemarkAttachment(
                  id: att.id,
                  moduleName: att.moduleName,
                  documentType: att.documentType,
                  documentNumber: att.documentNumber,
                  description: att.description,
                  attachmentUrl: att.attachmentUrl,
                  signedUrl: att.signedUrl,
                  localFilePath: localPath,
                ),
              );
            }
          }

          final itemWithLocal =
              parsedItem.copyWith(attachments: finalAttachments);
          if (parsedItem.id.isNotEmpty) {
            await _saveLocalAttachmentsToCache(parsedItem.id, finalAttachments);
          }
          remarks.add(itemWithLocal);
          _scrollToBottom();
        } else {
          await fetchRemarks();
        }
      } else {
        final msg = res is Map ? res['message']?.toString() : null;
        Get.snackbar(
          'Failed',
          msg ?? 'Failed to send voice note',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
          margin: const EdgeInsets.all(12),
        );
      }
    } catch (e) {
      debugPrint('Error sending voice note: $e');
      Get.snackbar(
        'Error',
        'Could not send voice note: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } finally {
      isSending.value = false;
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 150), () {
      if (scrollCtrl.hasClients) {
        scrollCtrl.animateTo(
          scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
}
