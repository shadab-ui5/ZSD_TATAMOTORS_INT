@AbapCatalog.sqlViewName: 'ZSD_INVOICENO_AP'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZSD_INVOICENO_API'
@Metadata.ignorePropagatedAnnotations: true
define view ZSD_INVOICENO_API2
  as select from ZSD_INVOICENO_API as a
{
  key Invoiceno,
  key PO_reference,
  key Plant,
      srno,
      sum(BillingQuantity) as BillingQuantity,
      BillingQuantityUnit,
      BillingDocumentDate,
      Unitprice,
      NetUnitPrice,
      TotalNetAmount,
      Assessiblevalue,
      TransactionCurrency,
      IGSTRATE,
      sum(IGST)            as IGST,
      SGSTRATE,
      sum(SGST)            as SGST,
      CGSTRATE,
      sum(CGST)            as CGST,
      Currency,
      YY1_VehicleNumber_BDH,
      Partrevision,
      BuyerGSTIN,
      Supplier_Gstno,
      IRN
}
group by
  Invoiceno,
  PO_reference,
  srno,
  //    BillingQuantity,
  BillingQuantityUnit,
  BillingDocumentDate,
  Unitprice,
  NetUnitPrice,
  TotalNetAmount,
  Assessiblevalue,
  TransactionCurrency,
  IGSTRATE,
  SGSTRATE,
  CGSTRATE,
  Currency,
  YY1_VehicleNumber_BDH,
  Partrevision,
  BuyerGSTIN,
  Supplier_Gstno,
  Plant,
  IRN
