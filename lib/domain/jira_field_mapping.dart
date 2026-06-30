/// Mapping from well-known WBS roles to Jira custom field IDs.
///
/// Defaults are common Jira Software IDs but organisations vary — Setup UI
/// is expected to overwrite these via `GET /rest/api/2/field` search.
class JiraFieldMapping {
  final String startDateField; // e.g. customfield_10015
  final String epicLinkField; // e.g. customfield_10008
  final String sprintField; // e.g. customfield_10020
  final String storyPointsField; // e.g. customfield_10016

  const JiraFieldMapping({
    this.startDateField = 'customfield_10015',
    this.epicLinkField = 'customfield_10008',
    this.sprintField = 'customfield_10020',
    this.storyPointsField = 'customfield_10016',
  });

  String get startDate => startDateField;
  String get epicLink => epicLinkField;
  String get sprint => sprintField;
  String get storyPoints => storyPointsField;

  Map<String, String> toJson() => {
        'startDate': startDateField,
        'epicLink': epicLinkField,
        'sprint': sprintField,
        'storyPoints': storyPointsField,
      };

  factory JiraFieldMapping.fromJson(Map<String, dynamic> j) => JiraFieldMapping(
        startDateField: (j['startDate'] as String?) ?? 'customfield_10015',
        epicLinkField: (j['epicLink'] as String?) ?? 'customfield_10008',
        sprintField: (j['sprint'] as String?) ?? 'customfield_10020',
        storyPointsField: (j['storyPoints'] as String?) ?? 'customfield_10016',
      );
}

/// User-defined WBS column pointing at a Jira custom field.
class CustomColumnSpec {
  final String displayName;
  final String jiraFieldId;
  const CustomColumnSpec({required this.displayName, required this.jiraFieldId});

  Map<String, String> toJson() => {
        'displayName': displayName,
        'jiraFieldId': jiraFieldId,
      };

  factory CustomColumnSpec.fromJson(Map<String, dynamic> j) => CustomColumnSpec(
        displayName: (j['displayName'] as String?) ?? '',
        jiraFieldId: (j['jiraFieldId'] as String?) ?? '',
      );
}
