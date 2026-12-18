import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_router.dart';
import '../../domain/entities/contact.dart';
import '../providers/contacts_list_controller.dart';
import '../providers/contacts_providers.dart';

/// Shared form screen for creating a new contact or editing an existing one.
class ContactFormPage extends ConsumerStatefulWidget {
  const ContactFormPage({
    super.key,
    this.localId,
  });

  /// Non-null when editing an existing contact; null when creating.
  final String? localId;

  bool get isEditing => localId != null;

  @override
  ConsumerState<ContactFormPage> createState() => _ContactFormPageState();
}

class _ContactFormPageState extends ConsumerState<ContactFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _companyController = TextEditingController();
  final _jobTitleController = TextEditingController();

  bool _isSaving = false;
  bool _didPopulate = false;

  static final RegExp _emailRegex = RegExp(
    r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
  );
  static final RegExp _phoneRegex = RegExp(
    r'^[+\d\s().-]{7,20}$',
  );

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _companyController.dispose();
    _jobTitleController.dispose();
    super.dispose();
  }

  void _populateFromContact(Contact contact) {
    if (_didPopulate) return;
    _didPopulate = true;
    _firstNameController.text = contact.firstName;
    _lastNameController.text = contact.lastName;
    _emailController.text = contact.email;
    _phoneController.text = contact.phone;
    _companyController.text = contact.company ?? '';
    _jobTitleController.text = contact.jobTitle ?? '';
  }

  Future<void> _submit(Contact? existingContact) async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    try {
      final repo = ref.read(contactsRepositoryProvider);
      final firstName = _firstNameController.text.trim();
      final lastName = _lastNameController.text.trim();
      final email = _emailController.text.trim();
      final phone = _phoneController.text.trim();
      final company = _companyController.text.trim();
      final jobTitle = _jobTitleController.text.trim();

      if (existingContact != null) {
        await repo.updateContact(
          existingContact.copyWith(
            firstName: firstName,
            lastName: lastName,
            email: email,
            phone: phone,
            company: company.isEmpty ? null : company,
            jobTitle: jobTitle.isEmpty ? null : jobTitle,
          ),
        );
      } else {
        await repo.createContact(
          firstName: firstName,
          lastName: lastName,
          email: email,
          phone: phone,
          company: company.isEmpty ? null : company,
          jobTitle: jobTitle.isEmpty ? null : jobTitle,
        );
      }

      if (mounted) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.contacts);
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isEditing) {
      return _buildFormScaffold(context, existingContact: null);
    }

    final contactAsync = ref.watch(contactByIdStreamProvider(widget.localId!));
    return contactAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Edit Contact')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Edit Contact')),
        body: Center(child: Text('Error loading contact: $error')),
      ),
      data: (contact) {
        if (contact == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Edit Contact')),
            body: const Center(child: Text('Contact not found')),
          );
        }
        _populateFromContact(contact);
        return _buildFormScaffold(context, existingContact: contact);
      },
    );
  }

  Widget _buildFormScaffold(
    BuildContext context, {
    required Contact? existingContact,
  }) {
    final title = widget.isEditing ? 'Edit Contact' : 'New Contact';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _firstNameController,
                  enabled: !_isSaving,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'First name *',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'First name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _lastNameController,
                  enabled: !_isSaving,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Last name',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _emailController,
                  enabled: !_isSaving,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Email *',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty || !_emailRegex.hasMatch(trimmed)) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phoneController,
                  enabled: !_isSaving,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Phone *',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    final digitsOnly = trimmed.replaceAll(RegExp(r'\D'), '');
                    if (!_phoneRegex.hasMatch(trimmed) ||
                        digitsOnly.length < 7) {
                      return 'Enter a valid phone number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _companyController,
                  enabled: !_isSaving,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Company',
                    prefixIcon: Icon(Icons.business_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _jobTitleController,
                  enabled: !_isSaving,
                  textInputAction: TextInputAction.done,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Job title',
                    prefixIcon: Icon(Icons.work_outline),
                  ),
                  onFieldSubmitted: (_) => _submit(existingContact),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _isSaving ? null : () => _submit(existingContact),
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_isSaving ? 'Saving...' : 'Save'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
