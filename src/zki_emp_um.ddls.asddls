@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Employee'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZKI_EMP_UM as select from zki_employee
//composition of target_data_source_name as _association_name
{
    key id as Id,
    name as Name,
    location as Location,
    department as Department,
    status as Status,
    lastchangedat as Lastchangedat,
    locallastchangedat as Locallastchangedat
   
}
