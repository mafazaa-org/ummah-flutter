// Helper utility for safe ID conversion
class IdHelper {
  // تحويل _id بأمان إلى String
  static String safeIdToString(dynamic id) {
    if (id == null) return '';
    if (id is String) return id;
    if (id is int) return id.toString();
    if (id is Map) {
      if (id.containsKey('\$oid')) {
        return id['\$oid'].toString();
      }
      if (id.containsKey('_id')) {
        return safeIdToString(id['_id']);
      }
      if (id.containsKey('id')) {
        return safeIdToString(id['id']);
      }
    }
    try {
      return id.toString();
    } catch (e) {
      return '';
    }
  }

  // تحويل Map بأمان
  static Map<String, dynamic> safeMap(dynamic data) {
    if (data == null) return {};
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return {};
  }

  // تحويل List بأمان
  static List<dynamic> safeList(dynamic data) {
    if (data == null) return [];
    if (data is List) {
      return List<dynamic>.from(data);
    }
    return [];
  }
}
