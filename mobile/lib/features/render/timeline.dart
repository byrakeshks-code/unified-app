/// Models for the template bundle's timeline.json. Mirrors the schema
/// described in Section 4 of the plan. Audio, font, and text overlays are
/// ALL optional — the bundle is allowed to ship without them.
class Timeline {
  Timeline({
    required this.output,
    required this.photoSlots,
    this.audio,
    this.font,
    this.textOverlays = const [],
    this.ffmpegSegments = const FFmpegSegments(),
  });

  final TimelineOutput output;
  final List<PhotoSlot> photoSlots;
  final AudioSpec? audio;
  final FontSpec? font;
  final List<TextOverlay> textOverlays;
  final FFmpegSegments ffmpegSegments;

  factory Timeline.fromJson(Map<String, dynamic> j) {
    return Timeline(
      output: TimelineOutput.fromJson(Map<String, dynamic>.from(j['output'] as Map)),
      photoSlots: ((j['photo_slots'] as List?) ?? const [])
          .map((s) => PhotoSlot.fromJson(Map<String, dynamic>.from(s as Map)))
          .toList(),
      audio: j['audio'] == null ? null : AudioSpec.fromJson(Map<String, dynamic>.from(j['audio'] as Map)),
      font: j['font'] == null ? null : FontSpec.fromJson(Map<String, dynamic>.from(j['font'] as Map)),
      textOverlays: ((j['text_overlays'] as List?) ?? const [])
          .map((o) => TextOverlay.fromJson(Map<String, dynamic>.from(o as Map)))
          .toList(),
      ffmpegSegments: j['ffmpeg_segments'] == null
          ? const FFmpegSegments()
          : FFmpegSegments.fromJson(Map<String, dynamic>.from(j['ffmpeg_segments'] as Map)),
    );
  }

  bool get hasAudio => audio != null;
  bool get hasText => textOverlays.isNotEmpty;
}

class TimelineOutput {
  TimelineOutput({required this.width, required this.height, required this.fps, required this.duration});
  final int width;
  final int height;
  final int fps;
  final double duration;
  factory TimelineOutput.fromJson(Map<String, dynamic> j) => TimelineOutput(
        width: (j['width'] as num).toInt(),
        height: (j['height'] as num).toInt(),
        fps: (j['fps'] as num?)?.toInt() ?? 30,
        duration: (j['duration'] as num).toDouble(),
      );
}

class PhotoSlot {
  PhotoSlot({required this.id, required this.start, required this.end, required this.box, this.fit = 'cover'});
  final String id;
  final double start;
  final double end;
  final List<int> box;
  final String fit;
  factory PhotoSlot.fromJson(Map<String, dynamic> j) => PhotoSlot(
        id: j['id'] as String,
        start: (j['start'] as num).toDouble(),
        end: (j['end'] as num).toDouble(),
        box: ((j['box'] as List?) ?? const []).map((e) => (e as num).toInt()).toList(),
        fit: (j['fit'] as String?) ?? 'cover',
      );
  double get aspect => box.length == 4 ? box[2] / box[3] : 1.0;
}

class AudioSpec {
  AudioSpec({required this.file, this.volume = 1.0});
  final String file;
  final double volume;
  factory AudioSpec.fromJson(Map<String, dynamic> j) => AudioSpec(
        file: j['file'] as String,
        volume: (j['volume'] as num?)?.toDouble() ?? 1.0,
      );
}

class FontSpec {
  FontSpec({required this.file});
  final String file;
  factory FontSpec.fromJson(Map<String, dynamic> j) => FontSpec(file: j['file'] as String);
}

class TextOverlay {
  TextOverlay({required this.text, required this.start, required this.end, this.x = 0, this.y = 0, this.fontSize = 48, this.color = 'white'});
  final String text;
  final double start;
  final double end;
  final int x;
  final int y;
  final int fontSize;
  final String color;
  factory TextOverlay.fromJson(Map<String, dynamic> j) => TextOverlay(
        text: j['text'] as String,
        start: (j['start'] as num).toDouble(),
        end: (j['end'] as num).toDouble(),
        x: (j['x'] as num?)?.toInt() ?? 0,
        y: (j['y'] as num?)?.toInt() ?? 0,
        fontSize: (j['font_size'] as num?)?.toInt() ?? 48,
        color: (j['color'] as String?) ?? 'white',
      );
}

class FFmpegSegments {
  const FFmpegSegments({
    this.inputs = const [],
    this.audioInputs = const [],
    this.filterComplex = '',
    this.maps = const ['[v]'],
  });
  final List<String> inputs;
  final List<String> audioInputs;
  final String filterComplex;
  final List<String> maps;

  factory FFmpegSegments.fromJson(Map<String, dynamic> j) => FFmpegSegments(
        inputs: ((j['inputs'] as List?) ?? const []).map((e) => e.toString()).toList(),
        audioInputs: ((j['audio_inputs'] as List?) ?? const []).map((e) => e.toString()).toList(),
        filterComplex: (j['filter_complex'] as String?) ?? '',
        maps: ((j['maps'] as List?) ?? const ['[v]']).map((e) => e.toString()).toList(),
      );
}
