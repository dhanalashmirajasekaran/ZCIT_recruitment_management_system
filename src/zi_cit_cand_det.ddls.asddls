@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Candidate Details Interface View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_CIT_CAND_DET
  as select from zcit_cand_det
  association to parent ZI_CIT_JOB_HDR as _Job on $projection.ParentJobUuid = _Job.JobUuid
{
  key candidate_uuid    as CandidateUuid,
      parent_job_uuid   as ParentJobUuid,
      candidate_status  as CandidateStatus,
      first_name        as FirstName,
      last_name         as LastName,
      college_name      as CollegeName,
      degree_course     as DegreeCourse,
      cgpa              as Cgpa,
      experience_years  as ExperienceYears,

      /* File Semantics for Resume */
      @Semantics.largeObject: { mimeType: 'ResumeMimeType', fileName: 'ResumeFileName', contentDispositionPreference: #ATTACHMENT }
      resume_content    as ResumeContent,
      @Semantics.mimeType: true
      resume_mimetype   as ResumeMimeType,
      resume_filename   as ResumeFileName,

      /* File Semantics for Marksheet */
      @Semantics.largeObject: { mimeType: 'MarkSheetMimeType', fileName: 'MarkSheetFileName', contentDispositionPreference: #ATTACHMENT }
      marksheet_content as MarkSheetContent,
      @Semantics.mimeType: true
      marksheet_mimetype as MarkSheetMimeType,
      marksheet_filename as MarkSheetFileName,

      /* File Semantics for Photo */
      @Semantics.largeObject: { mimeType: 'PhotoMimeType', fileName: 'PhotoFileName', contentDispositionPreference: #INLINE }
      photo_content     as PhotoContent,
      @Semantics.mimeType: true
      photo_mimetype    as PhotoMimeType,
      photo_filename    as PhotoFileName,

      /* File Semantics for Signature */
      @Semantics.largeObject: { mimeType: 'SigMimeType', fileName: 'SigFileName', contentDispositionPreference: #INLINE }
      signature_content as SignatureContent,
      @Semantics.mimeType: true
      sig_mimetype      as SigMimeType,
      sig_filename      as SigFileName,

      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      
      _Job // Exposure
}
