import 'dart:async';
import 'dart:io' as io;
import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/utils/camera/camera_service.dart';
import 'package:transportation/core/utils/permissions/permission_handler.dart';
import '../models/task_model.dart';
import '../repositories/task_repository.dart';

class TaskController extends GetxController with PaginationMixin<MechanicTask> {
  final TaskRepository _repository = Get.isRegistered<TaskRepository>()
      ? Get.find<TaskRepository>()
      : Get.put(TaskRepository());

  RxList<MechanicTask> get tasks => items;
  final RxBool isActionLoading = false.obs;

  final RxString searchQuery = ''.obs;

  final Rxn<Map<String, dynamic>> selectedTaskFile = Rxn<Map<String, dynamic>>();

  // Audio Playback Tracking State Variables
  final AudioPlayer _audioPlayer = AudioPlayer();
  final List<StreamSubscription> _audioSubscriptions = [];
  final Rx<Duration> audioDuration = Duration.zero.obs;
  final Rx<Duration> audioPosition = Duration.zero.obs;
  final Rx<PlayerState> audioPlayerState = PlayerState.stopped.obs;
  final RxString currentlyPlayingPath = ''.obs;

  // Audio paths for the details dialog
  final RxString instructionAudioPath = ''.obs;
  final RxString driverComplaintAudioPath = ''.obs;
  final RxBool isLoadingAudioDetails = false.obs;

  @override
  void onInit() {
    super.onInit();
    refreshTasks();

    // Force audio playback to route to the speaker
    try {
      final audioContext = AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: true,
          stayAwake: true,
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.media,
          audioFocus: AndroidAudioFocus.gain,
        ),
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playAndRecord,
          options: {
            AVAudioSessionOptions.defaultToSpeaker,
            AVAudioSessionOptions.mixWithOthers,
          },
        ),
      );
      AudioPlayer.global.setAudioContext(audioContext);
    } catch (e) {
      debugPrint('Error setting global audio context: $e');
    }

    // Listen to audio player streams
    _audioSubscriptions.add(
      _audioPlayer.onDurationChanged.listen((time) {
        debugPrint('Audio Duration Received: ${time.inSeconds} seconds');
        audioDuration.value = time;
      }),
    );
    _audioSubscriptions.add(
      _audioPlayer.onPositionChanged.listen((position) {
        audioPosition.value = position;
      }),
    );
    _audioSubscriptions.add(
      _audioPlayer.onPlayerStateChanged.listen((state) {
        audioPlayerState.value = state;
        debugPrint('Audio Player State Changed: $state');
        if (state == PlayerState.completed) {
          audioPosition.value = Duration.zero;
        }
      }),
    );

    // Handle audio player errors
    _audioSubscriptions.add(
      _audioPlayer.onLog.listen((msg) => debugPrint('AudioPlayer Log: $msg')),
    );
  }

  @override
  void onClose() {
    for (final sub in _audioSubscriptions) {
      sub.cancel();
    }
    _audioSubscriptions.clear();
    _audioPlayer.dispose();
    super.onClose();
  }

  @override
  Future<PaginationResult<MechanicTask>> fetchPage({
    required int page,
    required int limit,
  }) async {
    return await _repository.fetchTasks(
      page: page,
      limit: limit,
      searchQuery: searchQuery.value,
    );
  }

  Future<void> refreshTasks() async {
    await refreshList();
  }

  Future<void> pickTaskDocument(bool fromCamera) async {
    try {
      if (fromCamera) {
        if (!await AppPermissionHandler().requestCameraPermission()) return;
        final file = await CameraService.openCustomCamera(Get.context!);
        if (file != null) {
          selectedTaskFile.value = {
            'name': 'Camera_Capture_${DateTime.now().millisecondsSinceEpoch}.jpg',
            'path': file.path,
            'size': await file.length(),
          };
        }
      } else {
        FilePickerResult? result = await FilePicker.platform.pickFiles(
          allowMultiple: false,
        );
        if (result != null && result.files.isNotEmpty) {
          final file = result.files.first;
          if (file.path != null) {
            selectedTaskFile.value = {
              'name': file.name,
              'path': file.path!,
              'size': file.size,
            };
          }
        }
      }
    } catch (e) {
      dev.log("Error picking document: $e");
      SnackbarHelper.clearAll();
      SnackbarHelper.showError("Error picking document: $e");
    }
  }

  void removeTaskDocument() {
    selectedTaskFile.value = null;
  }

  Future<String?> handleStart(String id, String? dateTime, String remarks) async {
    return await _handleTaskAction(
      id: id,
      endpoint: Endpoints.startMechanicTask(id),
      dateKey: 'startDate',
      dateValue: dateTime,
      remarks: remarks,
    );
  }

  Future<String?> _handleTaskAction({
    required String id,
    required Uri endpoint,
    String? dateKey,
    String? dateValue,
    required String remarks,
  }) async {
    if (isActionLoading.value) return null;
    try {
      isActionLoading.value = true;
      final Map<String, String> fields = {'remarks': remarks};
      if (dateKey != null && dateValue != null) {
        fields[dateKey] = dateValue;
      }

      final res = await _repository.executeTaskAction(
        endpoint: endpoint,
        fields: fields,
        selectedFile: selectedTaskFile.value,
      );

      if (res != null && res['status'] == 'success') {
        removeTaskDocument();
        refreshTasks(); // Background refresh, don't await here to pop dialog fast
        return res['message'] ?? "Action successful";
      } else {
        throw (res?['message'] ?? "Failed to process task action");
      }
    } catch (e) {
      rethrow;
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<String?> handleHold(String id, String? dateTime, String remarks) async {
    return await _handleTaskAction(
      id: id,
      endpoint: Endpoints.holdMechanicTask(id),
      remarks: remarks,
    );
  }

  Future<String?> handleResume(String id, String? dateTime, String remarks) async {
    return await _handleTaskAction(
      id: id,
      endpoint: Endpoints.resumeMechanicTask(id),
      remarks: remarks,
    );
  }

  Future<void> fetchJobSheetAudioDetails(MechanicTask task) async {
    isLoadingAudioDetails.value = true;
    instructionAudioPath.value = '';
    driverComplaintAudioPath.value = '';

    try {
      final audioDetails = await _repository.fetchJobSheetAudioDetails(
        jobSheetId: task.jobSheetId,
        workItemId: task.workItemId ?? '',
        jobSheetNumber: task.jobSheet?.jobSheetNumber,
      );

      instructionAudioPath.value = audioDetails.instructionAudioPath;
      driverComplaintAudioPath.value = audioDetails.driverComplaintAudioPath;
    } catch (e) {
      dev.log("Error fetching audio details: $e");
      SnackbarHelper.clearAll();
      SnackbarHelper.showError("Error fetching audio details: $e");
    } finally {
      isLoadingAudioDetails.value = false;
    }
  }

  Future<void> _playSource(String path) async {
    final localFile = io.File(path);
    if (localFile.existsSync()) {
      debugPrint('Playing local audio file: $path');
      await _audioPlayer.play(DeviceFileSource(path));
    } else {
      final fullUrl = _getFullAudioUrl(path);
      debugPrint('Playing remote audio URL: $fullUrl');
      await _audioPlayer.play(UrlSource(fullUrl));
    }
  }

  Future<void> playAudio(String path) async {
    try {
      if (path.isEmpty) return;

      if (currentlyPlayingPath.value == path) {
        if (audioPlayerState.value == PlayerState.playing) {
          await _audioPlayer.pause();
        } else {
          if (audioPlayerState.value == PlayerState.completed ||
              audioPlayerState.value == PlayerState.stopped) {
            await _playSource(path);
          } else {
            await _audioPlayer.resume();
          }
        }
        return;
      }

      await _audioPlayer.stop();
      currentlyPlayingPath.value = path;
      audioPosition.value = Duration.zero;
      audioDuration.value = Duration.zero;

      await _playSource(path);
    } catch (e) {
      debugPrint('Play audio error: $e');
    }
  }

  String _getFullAudioUrl(String path) {
    if (path.startsWith('http')) return path;
    final String rootUrl = Endpoints.baseUrl.replaceAll('/api', '');
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return '$rootUrl/$cleanPath';
  }

  Future<void> seekAudio(Duration pos) async {
    try {
      await _audioPlayer.seek(pos);
    } catch (e) {
      debugPrint('Seek audio error: $e');
    }
  }

  Future<void> stopAudio() async {
    try {
      await _audioPlayer.stop();
      currentlyPlayingPath.value = '';
      audioPosition.value = Duration.zero;
      audioDuration.value = Duration.zero;
    } catch (e) {
      debugPrint('Stop audio error: $e');
    }
  }

  Future<String?> handleEnd(String id, String? dateTime, String remarks) async {
    return await _handleTaskAction(
      id: id,
      endpoint: Endpoints.endMechanicTask(id),
      dateKey: 'endDate',
      dateValue: dateTime,
      remarks: remarks,
    );
  }
}
