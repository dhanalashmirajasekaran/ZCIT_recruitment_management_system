@EndUserText.label: 'Job Header Projection View'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@Search.searchable: true

define root view entity ZC_CIT_JOB_HDR
  provider contract transactional_query
  as projection on ZI_CIT_JOB_HDR
{
    key JobUuid,
    @Search.defaultSearchElement: true
    JobId,
    
    @Consumption.valueHelpDefinition: [{ entity: { name: 'ZCE_JOB_VH', element: 'JobTitle' } }]
    JobTitle,
    
    Department,
    Location,
    JobStatus,
    LocalCreatedBy,
    LocalCreatedAt,
    LocalLastChangedBy,
    LocalLastChangedAt,
    LastChangedAt,
    
    /* Associations */
    _Candidate : redirected to composition child ZC_CIT_CAND_DET
}
