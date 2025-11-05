// Utilities for building imageUrl URLs used across the app
String buildImageUrl(String imageUrl) {
  if (imageUrl.isEmpty) return imageUrl;
  if (imageUrl.startsWith('http')) return imageUrl;
  const base = 'http://10.0.2.2:8000';
  if (imageUrl.startsWith('/')) return '$base$imageUrl';
  return '$base/$imageUrl';
}

String mimeFromPath(String path) {
  final lower = path.toLowerCase();
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
  if (lower.endsWith('.gif')) return 'image/gif';
  if (lower.endsWith('.webp')) return 'image/webp';
  return 'application/octet-stream';
}
