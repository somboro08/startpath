import 'dart:convert';

import '../../domain/enums/enums.dart';

/// Serializable description of a window route.
/// Key for uniqueness = type + entityId (if any).
class WindowRoute {
  const WindowRoute({
    required this.type,
    this.entityType,
    this.entityId,
    this.arguments = const {},
  });

  final WindowType type;
  final String? entityType;
  final String? entityId;
  final Map<String, dynamic> arguments;

  /// Unique key: one window per type+entity.
  String get key {
    final parts = [type.name];
    if (entityType != null) parts.add(entityType!);
    if (entityId != null) parts.add(entityId!);
    return parts.join(':');
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        if (entityType != null) 'entityType': entityType,
        if (entityId != null) 'entityId': entityId,
        if (arguments.isNotEmpty) 'arguments': arguments,
      };

  factory WindowRoute.fromJson(Map<String, dynamic> json) {
    return WindowRoute(
      type: WindowType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => WindowType.form,
      ),
      entityType: json['entityType'] as String?,
      entityId: json['entityId'] as String?,
      arguments: (json['arguments'] as Map<String, dynamic>?) ?? const {},
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory WindowRoute.fromJsonString(String source) =>
      WindowRoute.fromJson(jsonDecode(source) as Map<String, dynamic>);

  // --- Factories ---

  static WindowRoute main() => const WindowRoute(type: WindowType.main);

  static WindowRoute document(String entityType, String entityId,
          [Map<String, dynamic> args = const {}]) =>
      WindowRoute(
        type: WindowType.document,
        entityType: entityType,
        entityId: entityId,
        arguments: args,
      );

  static WindowRoute form(String entityType,
          {String? entityId, Map<String, dynamic> args = const {}}) =>
      WindowRoute(
        type: WindowType.form,
        entityType: entityType,
        entityId: entityId,
        arguments: args,
      );

  static WindowRoute assistant([Map<String, dynamic> args = const {}]) =>
      WindowRoute(type: WindowType.assistant, arguments: args);

  static WindowRoute settings() =>
      const WindowRoute(type: WindowType.settings);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WindowRoute &&
          runtimeType == other.runtimeType &&
          key == other.key;

  @override
  int get hashCode => key.hashCode;

  @override
  String toString() => 'WindowRoute($key)';
}
