import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../services/profile_photo_service.dart';

class FirestoreProfilePhoto extends StatefulWidget {
  const FirestoreProfilePhoto({
    super.key,
    required this.userId,
    required this.size,
    this.borderRadius = 16,
    this.iconSize = 28,
  });

  final String? userId;
  final double size;
  final double borderRadius;
  final double iconSize;

  @override
  State<FirestoreProfilePhoto> createState() =>
      _FirestoreProfilePhotoState();
}

class _FirestoreProfilePhotoState extends State<FirestoreProfilePhoto> {
  late Future<Uint8List?> _photoFuture;

  @override
  void initState() {
    super.initState();
    _loadPhoto();
  }

  @override
  void didUpdateWidget(covariant FirestoreProfilePhoto oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.userId != widget.userId) {
      _loadPhoto();
    }
  }

  void _loadPhoto() {
    final userId = widget.userId;

    _photoFuture = userId == null || userId.isEmpty
        ? Future<Uint8List?>.value(null)
        : ProfilePhotoService().getPhoto(userId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _photoFuture,
      builder: (context, snapshot) {
        final bytes = snapshot.data;

        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            image: bytes != null
                ? DecorationImage(
                    image: MemoryImage(bytes),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: bytes == null
              ? Icon(
                  Icons.person,
                  size: widget.iconSize,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                )
              : null,
        );
      },
    );
  }
}