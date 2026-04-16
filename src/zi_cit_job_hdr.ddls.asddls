@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Job Header Interface View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZI_CIT_JOB_HDR
  as select from zcit_job_hdr
  composition [0..*] of ZI_CIT_CAND_DET as _Candidate
{
  key job_uuid          as JobUuid,
      job_id            as JobId,
      job_title         as JobTitle,
      department        as Department,
      location          as Location,
      job_status        as JobStatus,
      
      @Semantics.user.createdBy: true
      local_created_by  as LocalCreatedBy,
      @Semantics.systemDateTime.createdAt: true
      local_created_at  as LocalCreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at   as LastChangedAt,
      
      _Candidate // Exposure
}
