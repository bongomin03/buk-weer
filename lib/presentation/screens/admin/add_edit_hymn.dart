import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/di/dependency_injection.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/hymn_model.dart';
import '../../../domain/entities/hymn.dart';

class AddEditHymnScreen extends StatefulWidget {
  const AddEditHymnScreen({super.key, this.hymn});

  final Hymn? hymn; // Null if adding, non-null if editing

  @override
  State<AddEditHymnScreen> createState() => _AddEditHymnScreenState();
}

class _AddEditHymnScreenState extends State<AddEditHymnScreen> {
  final _formKey = GlobalKey<FormState>();
  final _numberController = TextEditingController();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _categoryController = TextEditingController();
  final _subtitleController = TextEditingController();
  final _keyController = TextEditingController();
  final _timeSignatureController = TextEditingController();
  final _chorusController = TextEditingController();
  final _sdaRefController = TextEditingController();

  final List<TextEditingController> _verseControllers = [];
  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.hymn != null;

    if (_isEditing) {
      _loadHymnData();
    } else {
      // Start with 3 empty verses
      _addVerse();
      _addVerse();
      _addVerse();
    }
  }

  void _loadHymnData() {
    final hymn = widget.hymn!;
    _numberController.text = hymn.number.toString();
    _titleController.text = hymn.title;
    _authorController.text = hymn.author;
    _categoryController.text = hymn.category;
    _subtitleController.text = hymn.subtitle ?? '';
    _keyController.text = hymn.key ?? '';
    _timeSignatureController.text = hymn.timeSignature ?? '';
    _chorusController.text = hymn.chorus ?? '';
    _sdaRefController.text = hymn.sdaRef ?? '';

    // Load verses
    for (final verse in hymn.lyrics) {
      final controller = TextEditingController(text: verse);
      _verseControllers.add(controller);
    }

    // Ensure at least one verse
    if (_verseControllers.isEmpty) {
      _addVerse();
    }
  }

  void _addVerse() {
    setState(() {
      _verseControllers.add(TextEditingController());
    });
  }

  void _removeVerse(int index) {
    if (_verseControllers.length > 1) {
      setState(() {
        _verseControllers[index].dispose();
        _verseControllers.removeAt(index);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('At least one verse is required')),
      );
    }
  }

  @override
  void dispose() {
    _numberController.dispose();
    _titleController.dispose();
    _authorController.dispose();
    _categoryController.dispose();
    _subtitleController.dispose();
    _keyController.dispose();
    _timeSignatureController.dispose();
    _chorusController.dispose();
    _sdaRefController.dispose();
    for (final controller in _verseControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _saveHymn(bool isDark) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Filter out empty verses
    final lyrics = _verseControllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    if (lyrics.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one verse')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final hymn = HymnModel(
        id: widget.hymn?.id ?? '',
        number: int.parse(_numberController.text),
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        category: _categoryController.text.trim(),
        lyrics: lyrics,
        subtitle: _subtitleController.text.trim().isEmpty
            ? null
            : _subtitleController.text.trim(),
        key: _keyController.text.trim().isEmpty
            ? null
            : _keyController.text.trim(),
        timeSignature: _timeSignatureController.text.trim().isEmpty
            ? null
            : _timeSignatureController.text.trim(),
        chorus: _chorusController.text.trim().isEmpty
            ? null
            : _chorusController.text.trim(),
        sdaRef: _sdaRefController.text.trim().isEmpty
            ? null
            : _sdaRefController.text.trim(),
        isFavorite: widget.hymn?.isFavorite ?? false,
      );

      if (_isEditing) {
        await DependencyInjection.hymnRepository
            .updateHymn(widget.hymn!.id, hymn);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Hymn updated successfully'),
              backgroundColor: AppTheme.tertiary(isDark),
            ),
          );
        }
      } else {
        await DependencyInjection.hymnRepository.addHymn(hymn);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Hymn added successfully'),
              backgroundColor: AppTheme.tertiary(isDark),
            ),
          );
        }
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppTheme.error(isDark),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppTheme.background(isDark),
      appBar: AppBar(
        backgroundColor: AppTheme.background(isDark),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close_rounded, color: AppTheme.textPrimary(isDark)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEditing ? 'Edit Hymn' : 'Add New Hymn',
          style: TextStyle(
            color: AppTheme.textPrimary(isDark),
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          if (_isLoading)
            Center(
              child: Padding(
                padding: EdgeInsets.only(right: 20.w),
                child: SizedBox(
                  width: 20.w,
                  height: 20.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppTheme.primary(isDark),
                  ),
                ),
              ),
            )
          else
            TextButton(
              onPressed: () => _saveHymn(isDark),
              child: Text(
                'Save',
                style: TextStyle(
                  color: AppTheme.primary(isDark),
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(24.w),
          children: [
            // Basic Information Section
            _buildSectionTitle('Basic Information', isDark),
            SizedBox(height: 16.h),

            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    context,
                    isDark,
                    controller: _numberController,
                    label: 'Number',
                    hint: '1',
                    required: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  flex: 3,
                  child: _buildTextField(
                    context,
                    isDark,
                    controller: _titleController,
                    label: 'Title',
                    hint: 'Amazing Grace',
                    required: true,
                  ),
                ),
              ],
            ),

            SizedBox(height: 16.h),
            _buildTextField(
              context,
              isDark,
              controller: _subtitleController,
              label: 'Subtitle (Optional)',
              hint: 'How sweet the sound',
            ),

            SizedBox(height: 16.h),
            _buildTextField(
              context,
              isDark,
              controller: _authorController,
              label: 'Author',
              hint: 'John Newton',
              required: true,
            ),

            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    context,
                    isDark,
                    controller: _categoryController,
                    label: 'Category',
                    hint: 'Grace',
                    required: true,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _buildTextField(
                    context,
                    isDark,
                    controller: _sdaRefController,
                    label: 'SDA Ref (Optional)',
                    hint: '308',
                  ),
                ),
              ],
            ),

            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    context,
                    isDark,
                    controller: _keyController,
                    label: 'Key (Optional)',
                    hint: 'G Major',
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _buildTextField(
                    context,
                    isDark,
                    controller: _timeSignatureController,
                    label: 'Time Signature (Optional)',
                    hint: '4/4',
                  ),
                ),
              ],
            ),

            SizedBox(height: 32.h),

            // Chorus Section
            _buildSectionTitle('Chorus (Optional)', isDark),
            SizedBox(height: 16.h),
            _buildTextField(
              context,
              isDark,
              controller: _chorusController,
              label: 'Chorus',
              hint: 'Enter chorus lyrics...',
              maxLines: 5,
            ),

            SizedBox(height: 32.h),

            // Verses Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionTitle('Verses', isDark),
                TextButton.icon(
                  onPressed: _addVerse,
                  icon:
                      Icon(Icons.add_rounded, color: AppTheme.primary(isDark)),
                  label: Text(
                    'Add Verse',
                    style: TextStyle(
                      color: AppTheme.primary(isDark),
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),

            ..._buildVerseFields(isDark),

            SizedBox(height: 100.h), // Extra space at bottom
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        color: AppTheme.textPrimary(isDark),
        fontSize: 18.sp,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
    );
  }

  Widget _buildTextField(
    BuildContext context,
    bool isDark, {
    required TextEditingController controller,
    required String label,
    String? hint,
    bool required = false,
    int maxLines = 1,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppTheme.textSecondary(isDark),
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          style: TextStyle(
            color: AppTheme.textPrimary(isDark),
            fontSize: 15.sp,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: AppTheme.textTertiary(isDark),
            ),
            filled: true,
            fillColor: AppTheme.secondaryBg(isDark),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: AppTheme.separator(isDark),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: AppTheme.separator(isDark),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: AppTheme.primary(isDark),
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: AppTheme.error(isDark),
              ),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 14.h,
            ),
          ),
          validator: required
              ? (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'This field is required';
                  }
                  return null;
                }
              : null,
        ),
      ],
    );
  }

  List<Widget> _buildVerseFields(bool isDark) {
    return List.generate(_verseControllers.length, (index) {
      return Padding(
        padding: EdgeInsets.only(bottom: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Verse ${index + 1}',
                  style: TextStyle(
                    color: AppTheme.textSecondary(isDark),
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (_verseControllers.length > 1)
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: AppTheme.accent(isDark),
                    ),
                    iconSize: 20.sp,
                    onPressed: () => _removeVerse(index),
                  ),
              ],
            ),
            SizedBox(height: 8.h),
            TextFormField(
              controller: _verseControllers[index],
              maxLines: 5,
              style: TextStyle(
                color: AppTheme.textPrimary(isDark),
                fontSize: 15.sp,
              ),
              decoration: InputDecoration(
                hintText: 'Enter verse lyrics...',
                hintStyle: TextStyle(
                  color: AppTheme.textTertiary(isDark),
                ),
                filled: true,
                fillColor: AppTheme.secondaryBg(isDark),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(
                    color: AppTheme.separator(isDark),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(
                    color: AppTheme.separator(isDark),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(
                    color: AppTheme.primary(isDark),
                    width: 2,
                  ),
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 14.h,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
