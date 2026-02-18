@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Billing Document Status'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZI_BillDocStatus
  as select from zbilldoc_status
{

  key billingdocument as Billingdocument,
      status          as Status,
      asn             as Asn,
      createdby       as CreatedBy,
      createdon       as CreatedOn,
      createdat       as CreatedAt
}
