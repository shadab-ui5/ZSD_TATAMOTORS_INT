@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Billing Document Details'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_BillDocWithStatus
  as select from    I_BillingDocument as Billing
    left outer join zbilldoc_status   as CustStatus on Billing.BillingDocument = CustStatus.billingdocument
    inner join      I_Customer        as Customer   on Billing.SoldToParty = Customer.Customer
{
  key Billing.BillingDocument,
      Billing.CreatedByUser,
      Billing.CreationDate,
      Billing.BillingDocumentDate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Billing.TotalNetAmount,
      Billing.TransactionCurrency,
      Billing.PurchaseOrderByCustomer,
      Billing.AssignmentReference,
      Billing.DocumentReferenceID,
      @Consumption.filter: { selectionType: #RANGE }
      @Consumption.valueHelpDefinition: [{
          entity: { name: 'I_Customer', element: 'Customer' }
      }]
      Billing.SoldToParty,
      Billing.PayerParty,
      Customer.CustomerName,

      case
        when CustStatus.billingdocument is not null
        then 'Completed'
        else 'New'
      end as Status
}
where
      Billing.BillingDocumentIsCancelled <>   'X'
      and Billing.CustomerGroup = 'Z3'
//  and Customer.CustomerName              like '%TATA MOTORS%'
