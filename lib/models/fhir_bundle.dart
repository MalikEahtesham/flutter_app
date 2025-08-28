import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'fhir_bundle.g.dart';

/// FHIR Bundle Resource Model
/// Used for API responses containing multiple resources
@JsonSerializable()
class FhirBundle extends Equatable {
  final String resourceType;
  final String id;
  final String type;
  final int? total;
  final List<BundleEntry>? entry;
  final List<BundleLink>? link;

  const FhirBundle({
    this.resourceType = 'Bundle',
    required this.id,
    required this.type,
    this.total,
    this.entry,
    this.link,
  });

  factory FhirBundle.fromJson(Map<String, dynamic> json) =>
      _$FhirBundleFromJson(json);

  Map<String, dynamic> toJson() => _$FhirBundleToJson(this);

  @override
  List<Object?> get props => [resourceType, id, type, total, entry, link];
}

@JsonSerializable()
class BundleEntry extends Equatable {
  final String? fullUrl;
  final Map<String, dynamic>? resource;
  final BundleEntrySearch? search;

  const BundleEntry({
    this.fullUrl,
    this.resource,
    this.search,
  });

  factory BundleEntry.fromJson(Map<String, dynamic> json) =>
      _$BundleEntryFromJson(json);

  Map<String, dynamic> toJson() => _$BundleEntryToJson(this);

  @override
  List<Object?> get props => [fullUrl, resource, search];
}

@JsonSerializable()
class BundleEntrySearch extends Equatable {
  final String? mode;
  final double? score;

  const BundleEntrySearch({
    this.mode,
    this.score,
  });

  factory BundleEntrySearch.fromJson(Map<String, dynamic> json) =>
      _$BundleEntrySearchFromJson(json);

  Map<String, dynamic> toJson() => _$BundleEntrySearchToJson(this);

  @override
  List<Object?> get props => [mode, score];
}

@JsonSerializable()
class BundleLink extends Equatable {
  final String relation;
  final String url;

  const BundleLink({
    required this.relation,
    required this.url,
  });

  factory BundleLink.fromJson(Map<String, dynamic> json) =>
      _$BundleLinkFromJson(json);

  Map<String, dynamic> toJson() => _$BundleLinkToJson(this);

  @override
  List<Object?> get props => [relation, url];
}

/// Generic FHIR Resource wrapper
@JsonSerializable()
class FhirResource extends Equatable {
  final String resourceType;
  final String id;
  final Map<String, dynamic> data;

  const FhirResource({
    required this.resourceType,
    required this.id,
    required this.data,
  });

  factory FhirResource.fromJson(Map<String, dynamic> json) =>
      _$FhirResourceFromJson(json);

  Map<String, dynamic> toJson() => _$FhirResourceToJson(this);

  @override
  List<Object?> get props => [resourceType, id, data];
}

/// FHIR Operation Outcome for error responses
@JsonSerializable()
class FhirOperationOutcome extends Equatable {
  final String resourceType;
  final List<OperationOutcomeIssue> issue;

  const FhirOperationOutcome({
    this.resourceType = 'OperationOutcome',
    required this.issue,
  });

  factory FhirOperationOutcome.fromJson(Map<String, dynamic> json) =>
      _$FhirOperationOutcomeFromJson(json);

  Map<String, dynamic> toJson() => _$FhirOperationOutcomeToJson(this);

  @override
  List<Object?> get props => [resourceType, issue];
}

@JsonSerializable()
class OperationOutcomeIssue extends Equatable {
  final String severity;
  final String code;
  final String? diagnostics;
  final String? details;

  const OperationOutcomeIssue({
    required this.severity,
    required this.code,
    this.diagnostics,
    this.details,
  });

  factory OperationOutcomeIssue.fromJson(Map<String, dynamic> json) =>
      _$OperationOutcomeIssueFromJson(json);

  Map<String, dynamic> toJson() => _$OperationOutcomeIssueToJson(this);

  @override
  List<Object?> get props => [severity, code, diagnostics, details];
}
