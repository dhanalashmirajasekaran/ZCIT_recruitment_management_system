@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Degree Courses'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
@Search.searchable: true
define view entity ZCE_DEGREE_VH
  as select from I_Language
{
      @Search.defaultSearchElement: true
      @EndUserText.label: 'Degree Course'
  key cast( 'Biomedical Engineering' as abap.char(40) ) as DegreeCourse
}
where
  Language = $session.system_language
union select from I_Language
{
  key cast( 'Computer Science' as abap.char(40) ) as DegreeCourse
}
where
  Language = $session.system_language
union select from I_Language
{
  key cast( 'ECE' as abap.char(40) ) as DegreeCourse
}
where
  Language = $session.system_language
union select from I_Language
{
  key cast( 'EEE' as abap.char(40) ) as DegreeCourse
}
where
  Language = $session.system_language
union select from I_Language
{
  key cast( 'Mechanical Engineering' as abap.char(40) ) as DegreeCourse
}
where
  Language = $session.system_language
union select from I_Language
{
  key cast( 'Information Technology' as abap.char(40) ) as DegreeCourse
}
where
  Language = $session.system_language
union select from I_Language
{
  key cast( 'Civil Engineering' as abap.char(40) ) as DegreeCourse
}
where
  Language = $session.system_language
union select from I_Language
{
  key cast( 'Chemical Engineering' as abap.char(40) ) as DegreeCourse
}
where
  Language = $session.system_language
union select from I_Language
{
  key cast( 'Cyber Security' as abap.char(40) ) as DegreeCourse
}
where
  Language = $session.system_language
union select from I_Language
{
  key cast( 'Data Science' as abap.char(40) ) as DegreeCourse
}
where
  Language = $session.system_language
