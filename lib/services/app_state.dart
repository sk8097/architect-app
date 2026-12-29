import 'package:flutter/material.dart';
import '../models/project_model.dart';
import '../models/site_model.dart';
import '../models/building_model.dart';
import '../models/program_model.dart';
import '../models/bye_laws_model.dart';
import '../utils/room_defaults.dart';

class AppState extends ChangeNotifier {
  ProjectModel? _project;
  SiteModel? _site;
  BuildingModel? _building;
  ProgramModel? _program;
  ByeLawsModel? _byeLaws;

  int _currentStep = 0;

  // Getters
  ProjectModel? get project => _project;
  SiteModel? get site => _site;
  BuildingModel? get building => _building;
  ProgramModel? get program => _program;
  ByeLawsModel? get byeLaws => _byeLaws;
  int get currentStep => _currentStep;

  bool get canGeneratePlan =>
      _project != null &&
      _site != null &&
      _building != null &&
      _program != null;

  // Initialize new project
  void initializeProject(String subCategory) {
    _project = ProjectModel(subCategory: subCategory);
    _site = SiteModel();
    _building = BuildingModel();
    _program = ProgramModel();

    // Initialize bye-laws with generic defaults
    _byeLaws = ByeLawsModel.getGenericDefaults(
      subCategory,
      _site!.plotArea,
    );

    // Load default rooms for house types
    if (!['Apartment Building', 'Hostel / PG'].contains(subCategory)) {
      _program!.rooms = RoomDefaults.getRoomsForSubCategory(subCategory);
    }

    notifyListeners();
  }

  // Update project
  void updateProject(ProjectModel project) {
    _project = project;
    notifyListeners();
  }

  // Update site
  void updateSite(SiteModel site) {
    _site = site;
    // Regenerate bye-law defaults if not manually set
    if (_byeLaws?.groundCoverage == null) {
      _byeLaws = ByeLawsModel.getGenericDefaults(
        _project?.subCategory ?? '3BHK',
        site.plotArea,
      );
    }
    notifyListeners();
  }

  // Update building
  void updateBuilding(BuildingModel building) {
    _building = building;
    notifyListeners();
  }

  // Update program
  void updateProgram(ProgramModel program) {
    _program = program;
    notifyListeners();
  }

  // Update bye-laws
  void updateByeLaws(ByeLawsModel byeLaws) {
    _byeLaws = byeLaws;
    notifyListeners();
  }

  // Navigation
  void setStep(int step) {
    _currentStep = step;
    notifyListeners();
  }

  void nextStep() {
    if (_currentStep < 5) {
      _currentStep++;
      notifyListeners();
    }
  }

  void previousStep() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  // Reset
  void reset() {
    _project = null;
    _site = null;
    _building = null;
    _program = null;
    _byeLaws = null;
    _currentStep = 0;
    notifyListeners();
  }

  // Load from JSON (for draft loading)
  void loadFromJson(Map<String, dynamic> json) {
    _project = ProjectModel.fromJson(json['project']);
    _site = SiteModel.fromJson(json['site']);
    _building = BuildingModel.fromJson(json['building']);
    _program = ProgramModel.fromJson(json['program']);
    _byeLaws = ByeLawsModel.fromJson(json['byeLaws']);
    _currentStep = json['currentStep'] ?? 0;
    notifyListeners();
  }

  // Export to JSON (for draft saving)
  Map<String, dynamic> toJson() => {
        'project': _project?.toJson(),
        'site': _site?.toJson(),
        'building': _building?.toJson(),
        'program': _program?.toJson(),
        'byeLaws': _byeLaws?.toJson(),
        'currentStep': _currentStep,
      };
}
