import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/host_entity.dart';
import '../bloc/discovery_bloc.dart';

class HostProfileEditScreen extends StatefulWidget {
  final HostEntity host;

  const HostProfileEditScreen({super.key, required this.host});

  @override
  State<HostProfileEditScreen> createState() => _HostProfileEditScreenState();
}

class _HostProfileEditScreenState extends State<HostProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  late final TextEditingController _audioRateController;
  late final TextEditingController _videoRateController;
  late final TextEditingController _messageRateController;
  late HostAvailability _availability;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.host.name);
    _bioController = TextEditingController(text: widget.host.bio);
    _audioRateController = TextEditingController(text: widget.host.audioRate.toStringAsFixed(0));
    _videoRateController = TextEditingController(text: widget.host.videoRate.toStringAsFixed(0));
    _messageRateController = TextEditingController(text: widget.host.messageRate.toStringAsFixed(0));
    _availability = widget.host.availability;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _audioRateController.dispose();
    _videoRateController.dispose();
    _messageRateController.dispose();
    super.dispose();
  }

  void _onSaveProfile() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<DiscoveryBloc>().add(
            UpdateHostProfileEvent(
              name: _nameController.text.trim(),
              bio: _bioController.text.trim(),
            ),
          );
    }
  }

  void _onSaveRates() {
    if (_formKey.currentState?.validate() ?? false) {
      final audio = double.parse(_audioRateController.text);
      final video = double.parse(_videoRateController.text);

      if (video <= audio) {
        AppSnackbar.showError(context, 'Video rate must be higher than audio rate.');
        return;
      }

      context.read<DiscoveryBloc>().add(
            UpdateRatesEvent(
              audioRate: audio,
              videoRate: video,
              messageRate: double.parse(_messageRateController.text),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DiscoveryBloc, DiscoveryState>(
      listener: (context, state) {
        if (state is HostProfileLoaded) {
          AppSnackbar.showSuccess(context, 'Profile updated successfully.');
        } else if (state is DiscoveryError) {
          AppSnackbar.showError(context, state.message);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Edit Profile & Rates'),
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSectionHeader('Availability'),
                const SizedBox(height: 12),
                _buildAvailabilityToggle(),
                const SizedBox(height: 32),
                _buildSectionHeader('Profile Information'),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Display Name'),
                  validator: (v) => AppValidators.required(v, fieldName: 'Name'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _bioController,
                  decoration: const InputDecoration(labelText: 'Bio'),
                  maxLines: 4,
                  validator: (v) => AppValidators.required(v, fieldName: 'Bio'),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _onSaveProfile,
                  child: const Text('Update Profile'),
                ),
                const SizedBox(height: 32),
                _buildSectionHeader('Rates (credits)'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _audioRateController,
                        decoration: const InputDecoration(labelText: 'Audio (min)'),
                        keyboardType: TextInputType.number,
                        validator: (v) => AppValidators.positiveNumber(v, fieldName: 'Rate'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _videoRateController,
                        decoration: const InputDecoration(labelText: 'Video (min)'),
                        keyboardType: TextInputType.number,
                        validator: (v) => AppValidators.positiveNumber(v, fieldName: 'Rate'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _messageRateController,
                  decoration: const InputDecoration(labelText: 'Message (per msg)'),
                  keyboardType: TextInputType.number,
                  validator: (v) => AppValidators.positiveNumber(v, fieldName: 'Rate'),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _onSaveRates,
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary),
                  child: const Text('Update Rates'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTextStyles.titleLarge.copyWith(color: AppColors.primary),
    );
  }

  Widget _buildAvailabilityToggle() {
    return SegmentedButton<HostAvailability>(
      segments: const [
        ButtonSegment(value: HostAvailability.online, label: Text('Online'), icon: Icon(Icons.check_circle_outline)),
        ButtonSegment(value: HostAvailability.busy, label: Text('Busy'), icon: Icon(Icons.access_time)),
        ButtonSegment(value: HostAvailability.offline, label: Text('Offline'), icon: Icon(Icons.power_settings_new)),
      ],
      selected: {_availability},
      onSelectionChanged: (newSelection) {
        setState(() {
          _availability = newSelection.first;
        });
        context.read<DiscoveryBloc>().add(UpdateAvailabilityEvent(availability: _availability));
      },
    );
  }
}
