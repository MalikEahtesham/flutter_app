// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fhir_bundle.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FhirBundle _$FhirBundleFromJson(Map<String, dynamic> json) => FhirBundle(
      resourceType: json['resourceType'] as String? ?? 'Bundle',
      id: json['id'] as String,
      type: json['type'] as String,
      total: (json['total'] as num?)?.toInt(),
      entry: (json['entry'] as List<dynamic>?)
          ?.map((e) => BundleEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      link: (json['link'] as List<dynamic>?)
          ?.map((e) => BundleLink.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$FhirBundleToJson(FhirBundle instance) =>
    <String, dynamic>{
      'resourceType': instance.resourceType,
      'id': instance.id,
      'type': instance.type,
      'total': instance.total,
      'entry': instance.entry,
      'link': instance.link,
    };

BundleEntry _$BundleEntryFromJson(Map<String, dynamic> json) => BundleEntry(
      fullUrl: json['fullUrl'] as String?,
      resource: json['resource'] as Map<String, dynamic>?,
      search: json['search'] == null
          ? null
          : BundleEntrySearch.fromJson(json['search'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$BundleEntryToJson(BundleEntry instance) =>
    <String, dynamic>{
      'fullUrl': instance.fullUrl,
      'resource': instance.resource,
      'search': instance.search,
    };

BundleEntrySearch _$BundleEntrySearchFromJson(Map<String, dynamic> json) =>
    BundleEntrySearch(
      mode: json['mode'] as String?,
      score: (json['score'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$BundleEntrySearchToJson(BundleEntrySearch instance) =>
    <String, dynamic>{
      'mode': instance.mode,
      'score': instance.score,
    };

BundleLink _$BundleLinkFromJson(Map<String, dynamic> json) => BundleLink(
      relation: json['relation'] as String,
      url: json['url'] as String,
    );

Map<String, dynamic> _$BundleLinkToJson(BundleLink instance) =>
    <String, dynamic>{
      'relation': instance.relation,
      'url': instance.url,
    };

FhirResource _$FhirResourceFromJson(Map<String, dynamic> json) => FhirResource(
      resourceType: json['resourceType'] as String,
      id: json['id'] as String,
      data: json['data'] as Map<String, dynamic>,
    );

Map<String, dynamic> _$FhirResourceToJson(FhirResource instance) =>
    <String, dynamic>{
      'resourceType': instance.resourceType,
      'id': instance.id,
      'data': instance.data,
    };

FhirOperationOutcome _$FhirOperationOutcomeFromJson(
        Map<String, dynamic> json) =>
    FhirOperationOutcome(
      resourceType: json['resourceType'] as String? ?? 'OperationOutcome',
      issue: (json['issue'] as List<dynamic>)
          .map((e) => OperationOutcomeIssue.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$FhirOperationOutcomeToJson(
        FhirOperationOutcome instance) =>
    <String, dynamic>{
      'resourceType': instance.resourceType,
      'issue': instance.issue,
    };

OperationOutcomeIssue _$OperationOutcomeIssueFromJson(
        Map<String, dynamic> json) =>
    OperationOutcomeIssue(
      severity: json['severity'] as String,
      code: json['code'] as String,
      diagnostics: json['diagnostics'] as String?,
      details: json['details'] as String?,
    );

Map<String, dynamic> _$OperationOutcomeIssueToJson(
        OperationOutcomeIssue instance) =>
    <String, dynamic>{
      'severity': instance.severity,
      'code': instance.code,
      'diagnostics': instance.diagnostics,
      'details': instance.details,
    };
