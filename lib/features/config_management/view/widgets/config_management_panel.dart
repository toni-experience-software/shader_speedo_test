import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shader_speedo_test/features/config_management/domain/models/config_item.dart';
import 'package:shader_speedo_test/features/config_management/domain/providers/config_list_notifier.dart';

class ConfigManagementPanel extends ConsumerStatefulWidget {
  final bool isVisible;

  const ConfigManagementPanel({super.key, this.isVisible = true});

  @override
  ConsumerState<ConfigManagementPanel> createState() => _ConfigManagementPanelState();
}

class _ConfigManagementPanelState extends ConsumerState<ConfigManagementPanel> {
  bool _isExpanded = true;

  Widget _buildConfigItem(ConfigItem config, int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: InkWell(
        onTap: () {
          ref.read(configListProvider.notifier).selectConfig(index);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: config.isActive ? Colors.white.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              Icon(
                config.isActive ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                color: config.isActive ? Colors.white : Colors.white70,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  config.name,
                  style: TextStyle(
                    fontSize: 12,
                    color: config.isActive ? Colors.white : Colors.white70,
                    fontWeight: config.isActive ? FontWeight.w500 : FontWeight.normal,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  ref.read(configListProvider.notifier).copyConfigToClipboard(index);
                  _showCopyFeedback(context);
                },
                icon: const Icon(
                  Icons.copy,
                  size: 16,
                  color: Colors.white54,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 24,
                  minHeight: 24,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                ref.read(configListProvider.notifier).addNewConfig();
              },
              icon: const Icon(Icons.add, size: 16),
              label: const Text('New', style: TextStyle(fontSize: 11)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.1),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: const Size(0, 32),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                _showDeleteConfirmation();
              },
              icon: const Icon(Icons.delete, size: 16),
              label: const Text('Delete', style: TextStyle(fontSize: 11)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.withOpacity(0.2),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: const Size(0, 32),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation() {
    final configs = ref.read(configListProvider);
    final activeConfig = configs.firstWhere((config) => config.isActive);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black87,
        title: const Text('Delete Config', style: TextStyle(color: Colors.white)),
        content: Text(
          'Are you sure you want to delete "${activeConfig.name}"?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(configListProvider.notifier).deleteCurrentConfig();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showCopyFeedback(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Config JSON copied to clipboard',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black87,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildConfigList() {
    final configs = ref.watch(configListProvider);
    
    return Column(
      children: [
        // Config list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: configs.length,
            itemBuilder: (context, index) {
              return _buildConfigItem(configs[index], index);
            },
          ),
        ),
        // Action buttons
        _buildActionButtons(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isVisible) return const SizedBox.shrink();

    return Positioned(
      top: 40,
      left: 10,
      child: Container(
        width: 250,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height - 100,
        ),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.8),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white30),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: Row(
                children: [
                  const Text(
                    'Config Management',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    },
                    icon: Icon(
                      _isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            if (_isExpanded) ...[
              // Config list and actions
              Expanded(
                child: _buildConfigList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}