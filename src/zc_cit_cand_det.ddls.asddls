@EndUserText.label: 'Candidate Details Projection View'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true

define view entity ZC_CIT_CAND_DET
  as projection on ZI_CIT_CAND_DET
{
    key CandidateUuid,
    ParentJobUuid,
    FirstName,
    LastName,
    CollegeName,

    @Consumption.valueHelpDefinition: [{ entity: { name: 'ZCE_DEGREE_VH', element: 'DegreeCourse' } }]
    DegreeCourse,

    Cgpa,
    ExperienceYears,

    @Consumption.valueHelpDefinition: [{ entity: { name: 'ZCE_CAND_STATUS_VH', element: 'CandidateStatus' } }]
    CandidateStatus,

    /* File Fields */
    ResumeContent,
    ResumeMimeType,
    ResumeFileName,
    MarkSheetContent,
    MarkSheetMimeType,
    MarkSheetFileName,
    PhotoContent,
    PhotoMimeType,
    PhotoFileName,
    SignatureContent,
    SigMimeType,
    SigFileName,

    LocalLastChangedBy,
    LocalLastChangedAt,

    /* Associations */
    _Job : redirected to parent ZC_CIT_JOB_HDR
}
