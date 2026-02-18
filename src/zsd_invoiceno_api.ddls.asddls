@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Invoice API cds'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSD_INVOICENO_API
  as select from    I_BillingDocument              as a
    left outer join I_BillingDocumentItem          as b    on(
         b.BillingDocument               = a.BillingDocument
         and b.SalesDocumentItemCategory = 'TAN'
       )
    left outer join I_SalesDocument                as c    on(
         c.SalesDocument = b.SalesDocument
       )
    left outer join I_BillingDocumentItemPrcgElmnt as d    on(
         d.BillingDocument         = b.BillingDocument
         and d.BillingDocumentItem = b.BillingDocumentItem
         and d.ConditionType       = 'Z100'
       )
    left outer join I_BillingDocumentItemPrcgElmnt as JOIG on  b.BillingDocument               =  JOIG.BillingDocument
                                                           and b.BillingDocumentItem           =  JOIG.BillingDocumentItem
                                                           and JOIG.ConditionType              =  'JOIG'
                                                           and (
                                                              JOIG.ConditionInactiveReason     != 'X'
                                                              and JOIG.ConditionInactiveReason != 'M'
                                                              and JOIG.ConditionInactiveReason != 'T'
                                                              and JOIG.ConditionInactiveReason != 'K'
                                                              and JOIG.ConditionInactiveReason != 'Y'
                                                            )

    left outer join I_BillingDocumentItemPrcgElmnt as JOSG on  b.BillingDocument               =  JOSG.BillingDocument
                                                           and b.BillingDocumentItem           =  JOSG.BillingDocumentItem
                                                           and JOSG.ConditionType              =  'JOSG'
                                                           and (
                                                              JOSG.ConditionInactiveReason     != 'X'
                                                              and JOSG.ConditionInactiveReason != 'M'
                                                              and JOSG.ConditionInactiveReason != 'T'
                                                              and JOSG.ConditionInactiveReason != 'K'
                                                              and JOSG.ConditionInactiveReason != 'Y'
                                                            )

    left outer join I_BillingDocumentItemPrcgElmnt as JOCG on  b.BillingDocument               =  JOCG.BillingDocument
                                                           and b.BillingDocumentItem           =  JOCG.BillingDocumentItem
                                                           and JOCG.ConditionType              =  'JOCG'
                                                           and (
                                                              JOCG.ConditionInactiveReason     != 'X'
                                                              and JOCG.ConditionInactiveReason != 'M'
                                                              and JOCG.ConditionInactiveReason != 'T'
                                                              and JOCG.ConditionInactiveReason != 'K'
                                                              and JOCG.ConditionInactiveReason != 'Y'
                                                            )
    left outer join I_Customer                     as e    on(
         e.Customer = b.ShipToParty
       )

    left outer join I_IN_ElectronicDocInvoice      as f    on a.BillingDocument = f.ElectronicDocSourceKey
    left outer join I_SalesOrderItem as g on ( g.SalesOrder = b.SalesDocument and g.SalesOrderItem = b.SalesDocumentItem 
                              and g.Material = b.Material )

{
  key a.BillingDocument                    as Invoiceno,
  key b.Plant,
      //   key b.BillingDocumentItem,
  key c.PurchaseOrderByCustomer            as PO_reference,
      g.UnderlyingPurchaseOrderItem as srno,
//      cast('10' as abap.char( 3 ) )        as srno,
      @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
      sum(b.BillingQuantity)               as BillingQuantity,
      b.BillingQuantityUnit,
      a.BillingDocumentDate,
      d.ConditionRateValue                 as Unitprice,
      d.ConditionRateValue                 as NetUnitPrice,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      a.TotalNetAmount,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      a.TotalNetAmount                     as Assessiblevalue,
      a.TransactionCurrency,
      JOIG.ConditionRateRatio              as IGSTRATE,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      sum(JOIG.ConditionAmount)            as IGST,
      JOSG.ConditionRateRatio              as SGSTRATE,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      sum(JOSG.ConditionAmount)            as SGST,
      JOCG.ConditionRateRatio              as CGSTRATE,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      sum(JOCG.ConditionAmount)            as CGST,
      cast('INR' as abap.cuky( 5 ))        as Currency,
      a.YY1_VehicleNumber_BDH,
      cast( 'SQ' as abap.char( 2 ))        as Partrevision,
      e.TaxNumber3                         as BuyerGSTIN,
      case when b.Plant = '1001' then '27AAACH7381L1Z6'
      when b.Plant = '1002' or b.Plant = '1003'
      then '29AAACH7381L1Z2' else null end as Supplier_Gstno,

      f.IN_ElectronicDocInvcRefNmbr        as IRN











}
where
  a.CustomerGroup = 'Z3'
group by
  a.BillingDocument,
  c.PurchaseOrderByCustomer,
  b.BillingQuantity,
  b.BillingQuantityUnit,
  a.BillingDocumentDate,
  a.TotalNetAmount,
  a.TransactionCurrency,
  JOIG.ConditionRateRatio,
  JOSG.ConditionRateRatio,
  JOCG.ConditionRateRatio,
  a.YY1_VehicleNumber_BDH,
  e.TaxNumber3,
  b.BillingDocumentItem,
  d.ConditionRateValue,
  b.Plant,
  f.IN_ElectronicDocInvcRefNmbr,
    g.UnderlyingPurchaseOrderItem
