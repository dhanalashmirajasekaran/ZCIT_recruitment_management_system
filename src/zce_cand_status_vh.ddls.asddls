@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Candidate Status'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
@Search.searchable: true
define view entity ZCE_CAND_STATUS_VH
  as select from I_Language
{
      @Search.defaultSearchElement: true
      @EndUserText.label: 'Candidate Status'
  key cast( 'Selected' as abap.char(15) ) as CandidateStatus
}
where Language = $session.system_language
union select from I_Language
{ key cast( 'Rejected' as abap.char(15) ) as CandidateStatus }
where Language = $session.system_language
union select from I_Language
{ key cast( 'Waiting' as abap.char(15) ) as CandidateStatus }
where Language = $session.system_language
union select from I_Language
{ key cast( 'On Hold' as abap.char(15) ) as CandidateStatus }
where Language = $session.system_language
