class ProjectModel {
  String? id;
  String subCategory;
  String projectName;
  String clientName;
  String siteAddress;
  String cityState;
  String firmName;
  String registrationNo;
  String drawingNo;
  String revision;
  String units;
  DateTime createdAt;
  DateTime updatedAt;

  ProjectModel({
    this.id,
    required this.subCategory,
    this.projectName = '',
    this.clientName = '',
    this.siteAddress = '',
    this.cityState = '',
    this.firmName = '',
    this.registrationNo = '',
    this.drawingNo = 'A-01',
    this.revision = 'R0',
    this.units = 'ft-in',
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'subCategory': subCategory,
        'projectName': projectName,
        'clientName': clientName,
        'siteAddress': siteAddress,
        'cityState': cityState,
        'firmName': firmName,
        'registrationNo': registrationNo,
        'drawingNo': drawingNo,
        'revision': revision,
        'units': units,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ProjectModel.fromJson(Map<String, dynamic> json) => ProjectModel(
        id: json['id'],
        subCategory: json['subCategory'] ?? '',
        projectName: json['projectName'] ?? '',
        clientName: json['clientName'] ?? '',
        siteAddress: json['siteAddress'] ?? '',
        cityState: json['cityState'] ?? '',
        firmName: json['firmName'] ?? '',
        registrationNo: json['registrationNo'] ?? '',
        drawingNo: json['drawingNo'] ?? 'A-01',
        revision: json['revision'] ?? 'R0',
        units: json['units'] ?? 'ft-in',
        createdAt: DateTime.parse(json['createdAt']),
        updatedAt: DateTime.parse(json['updatedAt']),
      );

  ProjectModel copyWith({
    String? id,
    String? subCategory,
    String? projectName,
    String? clientName,
    String? siteAddress,
    String? cityState,
    String? firmName,
    String? registrationNo,
    String? drawingNo,
    String? revision,
    String? units,
  }) =>
      ProjectModel(
        id: id ?? this.id,
        subCategory: subCategory ?? this.subCategory,
        projectName: projectName ?? this.projectName,
        clientName: clientName ?? this.clientName,
        siteAddress: siteAddress ?? this.siteAddress,
        cityState: cityState ?? this.cityState,
        firmName: firmName ?? this.firmName,
        registrationNo: registrationNo ?? this.registrationNo,
        drawingNo: drawingNo ?? this.drawingNo,
        revision: revision ?? this.revision,
        units: units ?? this.units,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
      );
}
