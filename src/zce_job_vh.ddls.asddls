@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Job Titles'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
@Search.searchable: true
define view entity ZCE_JOB_VH
  as select from I_Language
{
      @Search.defaultSearchElement: true
      @EndUserText.label: 'Job Title'
  key cast( 'IT' as abap.char(40) ) as JobTitle
}
where
  Language = $session.system_language
union select from I_Language
{
  key cast( 'HR' as abap.char(40) ) as JobTitle
}
where
  Language = $session.system_language
union select from I_Language
{
  key cast( 'Developer' as abap.char(40) ) as JobTitle
}
where
  Language = $session.system_language
union select from I_Language
{
  key cast( 'Manager' as abap.char(40) ) as JobTitle
}
where
  Language = $session.system_language
union select from I_Language
{
  key cast( 'Analyst' as abap.char(40) ) as JobTitle
}
where
  Language = $session.system_language
