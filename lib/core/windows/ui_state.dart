import 'package:equatable/equatable.dart';

/// Persisted UI preferences shared across windows.
class UiState extends Equatable {
  const UiState({
    this.zoom = 1.0,
    this.density = UiDensity.comfortable,
    this.reduceAnimations = false,
    this.navPaneWidth = 260,
    this.previewPaneWidth = 320,
    this.navPaneVisible = true,
    this.previewPaneVisible = false,
    this.statusBarVisible = true,
    this.openTabs = const [],
    this.windowBounds = const {},
  });

  final double zoom; // 0.8 – 1.5
  final UiDensity density;
  final bool reduceAnimations;
  final double navPaneWidth;
  final double previewPaneWidth;
  final bool navPaneVisible;
  final bool previewPaneVisible;
  final bool statusBarVisible;
  final List<String> openTabs;

  /// Per window-type: "x,y,w,h" or similar serializable bounds.
  final Map<String, String> windowBounds;

  UiState copyWith({
    double? zoom,
    UiDensity? density,
    bool? reduceAnimations,
    double? navPaneWidth,
    double? previewPaneWidth,
    bool? navPaneVisible,
    bool? previewPaneVisible,
    bool? statusBarVisible,
    List<String>? openTabs,
    Map<String, String>? windowBounds,
  }) {
    return UiState(
      zoom: zoom ?? this.zoom,
      density: density ?? this.density,
      reduceAnimations: reduceAnimations ?? this.reduceAnimations,
      navPaneWidth: navPaneWidth ?? this.navPaneWidth,
      previewPaneWidth: previewPaneWidth ?? this.previewPaneWidth,
      navPaneVisible: navPaneVisible ?? this.navPaneVisible,
      previewPaneVisible: previewPaneVisible ?? this.previewPaneVisible,
      statusBarVisible: statusBarVisible ?? this.statusBarVisible,
      openTabs: openTabs ?? this.openTabs,
      windowBounds: windowBounds ?? this.windowBounds,
    );
  }

  Map<String, dynamic> toJson() => {
        'zoom': zoom,
        'density': density.name,
        'reduceAnimations': reduceAnimations,
        'navPaneWidth': navPaneWidth,
        'previewPaneWidth': previewPaneWidth,
        'navPaneVisible': navPaneVisible,
        'previewPaneVisible': previewPaneVisible,
        'statusBarVisible': statusBarVisible,
        'openTabs': openTabs,
        'windowBounds': windowBounds,
      };

  factory UiState.fromJson(Map<String, dynamic> json) {
    return UiState(
      zoom: (json['zoom'] as num?)?.toDouble() ?? 1.0,
      density: UiDensity.values.firstWhere(
        (e) => e.name == json['density'],
        orElse: () => UiDensity.comfortable,
      ),
      reduceAnimations: json['reduceAnimations'] as bool? ?? false,
      navPaneWidth: (json['navPaneWidth'] as num?)?.toDouble() ?? 260,
      previewPaneWidth: (json['previewPaneWidth'] as num?)?.toDouble() ?? 320,
      navPaneVisible: json['navPaneVisible'] as bool? ?? true,
      previewPaneVisible: json['previewPaneVisible'] as bool? ?? false,
      statusBarVisible: json['statusBarVisible'] as bool? ?? true,
      openTabs: (json['openTabs'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      windowBounds: (json['windowBounds'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, v.toString())) ??
          const {},
    );
  }

  @override
  List<Object?> get props => [
        zoom,
        density,
        reduceAnimations,
        navPaneWidth,
        previewPaneWidth,
        navPaneVisible,
        previewPaneVisible,
        statusBarVisible,
        openTabs,
        windowBounds,
      ];
}

enum UiDensity { comfortable, compact }
