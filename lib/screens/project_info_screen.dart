import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../utils/theme.dart';

class ProjectInfoScreen extends StatefulWidget {
  const ProjectInfoScreen({super.key});

  @override
  State<ProjectInfoScreen> createState() => _ProjectInfoScreenState();
}

class _ProjectInfoScreenState extends State<ProjectInfoScreen> {
  late TextEditingController _projectNameCtrl;
  late TextEditingController _clientNameCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _cityStateCtrl;
  late TextEditingController _firmNameCtrl;
  late TextEditingController _regNoCtrl;
  late TextEditingController _drawingNoCtrl;
  late TextEditingController _revisionCtrl;
  String _units = 'ft-in';

  @override
  void initState() {
    super.initState();
    final project = context.read<AppState>().project;
    _projectNameCtrl = TextEditingController(text: project?.projectName ?? '');
    _clientNameCtrl = TextEditingController(text: project?.clientName ?? '');
    _addressCtrl = TextEditingController(text: project?.siteAddress ?? '');
    _cityStateCtrl = TextEditingController(text: project?.cityState ?? '');
    _firmNameCtrl = TextEditingController(text: project?.firmName ?? '');
    _regNoCtrl = TextEditingController(text: project?.registrationNo ?? '');
    _drawingNoCtrl = TextEditingController(text: project?.drawingNo ?? 'A-01');
    _revisionCtrl = TextEditingController(text: project?.revision ?? 'R0');
    _units = project?.units ?? 'ft-in';
  }

  @override
  void dispose() {
    _projectNameCtrl.dispose();
    _clientNameCtrl.dispose();
    _addressCtrl.dispose();
    _cityStateCtrl.dispose();
    _firmNameCtrl.dispose();
    _regNoCtrl.dispose();
    _drawingNoCtrl.dispose();
    _revisionCtrl.dispose();
    super.dispose();
  }

  void _saveData() {
    final state = context.read<AppState>();
    if (state.project != null) {
      state.updateProject(
        state.project!.copyWith(
          projectName: _projectNameCtrl.text,
          clientName: _clientNameCtrl.text,
          siteAddress: _addressCtrl.text,
          cityState: _cityStateCtrl.text,
          firmName: _firmNameCtrl.text,
          registrationNo: _regNoCtrl.text,
          drawingNo: _drawingNoCtrl.text,
          revision: _revisionCtrl.text,
          units: _units,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _saveData();
        return true;
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Consumer<AppState>(
          builder: (context, state, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Project info',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    style: Theme.of(context).textTheme.bodyMedium,
                    children: [
                      const TextSpan(text: 'Ye title block me jata hai. Sub-category: '),
                      TextSpan(
                        text: state.project?.subCategory ?? '',
                        style: const TextStyle(
                          color: AppTheme.success,
                          fontSize: 11,
                          backgroundColor: Color(0xFF132417),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionHeader('Client & professional'),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _projectNameCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Project name',
                                ),
                                onChanged: (_) => _saveData(),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _clientNameCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Client name',
                                ),
                                onChanged: (_) => _saveData(),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _addressCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Site address',
                                ),
                                onChanged: (_) => _saveData(),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _cityStateCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'City / State',
                                ),
                                onChanged: (_) => _saveData(),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _firmNameCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Firm / Professional name',
                                ),
                                onChanged: (_) => _saveData(),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _regNoCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Registration no.',
                                ),
                                onChanged: (_) => _saveData(),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _drawingNoCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Drawing no.',
                                ),
                                onChanged: (_) => _saveData(),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _revisionCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Revision',
                                ),
                                onChanged: (_) => _saveData(),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: _units,
                                decoration: const InputDecoration(
                                  labelText: 'Units',
                                ),
                                items: const [
                                  DropdownMenuItem(value: 'ft-in', child: Text('ft-in')),
                                  DropdownMenuItem(value: 'mm', child: Text('mm')),
                                  DropdownMenuItem(value: 'm', child: Text('m')),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _units = val);
                                    _saveData();
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 90),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        fontSize: 13,
        letterSpacing: 0.6,
        color: AppTheme.textSecondary,
      ),
    );
  }
}
